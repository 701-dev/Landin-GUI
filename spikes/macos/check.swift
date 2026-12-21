// Drive the macOS trial's window and record what each of its six parts did.
//
//     spikes/macos/check.sh
//
// The checker is no part of the layer under trial: it is the hand and the
// eye of a tester. It starts the program, sends it key and pointer events
// addressed to its process alone, reads its accessibility tree as VoiceOver
// does, captures the window from the screen, composes text in it with the
// German layout's dead key and with Apple's Japanese input method, and
// writes evidence/results.json. Input sources it selects or enables are put
// back as they were. It fails when a part did not do what it should.

import AppKit
import ApplicationServices
import Carbon
import Foundation

let here = URL(fileURLWithPath: CommandLine.arguments[1])
let program = here.appendingPathComponent(".landin/build/default/window")
let evidence = here.appendingPathComponent("evidence")
let dumpPath = NSTemporaryDirectory() + "landin-window-trial-frame.ppm"

// MARK: the program and its log

// The pipe hands over chunks that may end inside a UTF-8 character, so the
// bytes are kept and only whole lines are decoded.
final class Log {
    private var bytes = Data()
    private var done: [String] = []
    private let lock = NSLock()
    func append(_ more: Data) {
        lock.lock(); defer { lock.unlock() }
        bytes.append(more)
        while let end = bytes.firstIndex(of: 0x0A) {
            done.append(String(decoding: bytes[bytes.startIndex..<end], as: UTF8.self))
            bytes = Data(bytes[(end + 1)...])
        }
    }
    var lines: [String] { lock.lock(); defer { lock.unlock() }; return done.filter { !$0.isEmpty } }
}

let log = Log()
let process = Process()
process.executableURL = program
var environment = ProcessInfo.processInfo.environment
environment["LG_DUMP"] = dumpPath
process.environment = environment
let pipe = Pipe()
process.standardOutput = pipe
process.standardError = pipe
pipe.fileHandleForReading.readabilityHandler = { handle in
    log.append(handle.availableData)
}

func spin(_ seconds: Double) {
    RunLoop.current.run(until: Date().addingTimeInterval(seconds))
}

// Wait until a log line after `from` satisfies `test`, or `timeout` passes.
@discardableResult
func waitFor(_ from: Int, timeout: Double = 5, _ test: (String) -> Bool) -> String? {
    let end = Date().addingTimeInterval(timeout)
    while Date() < end {
        let lines = log.lines
        if lines.count > from, let hit = lines[from...].first(where: test) { return hit }
        spin(0.05)
    }
    return nil
}

func field(_ line: String, _ key: String) -> String? {
    guard let range = (" " + line).range(of: " " + key + "=") else { return nil }
    let rest = (" " + line)[range.upperBound...]
    return String(rest.prefix(while: { $0 != " " }))
}

// The value after `key=` up to the next ` key2=` or the end, for values
// that may hold spaces.
func tail(_ line: String, _ key: String, until next: String? = nil) -> String? {
    guard let range = line.range(of: key + "=") else { return nil }
    var rest = String(line[range.upperBound...])
    if let next, let stop = rest.range(of: " " + next + "=") { rest = String(rest[..<stop.lowerBound]) }
    return rest
}

var results: [String: Any] = [:]
let session = CGSessionCopyCurrentDictionary() as? [String: Any] ?? [:]
let screenLocked = (session["CGSSessionScreenIsLocked"] as? Bool) ?? false
results["screen_locked"] = screenLocked
if screenLocked {
    print("note: the screen is locked: no window is accessible, no application activates, pointer events posted to a process are not delivered and secure input stops input methods")
}
var failures: [String] = []

func record(_ part: String, worked: Bool, how: String, detail: [String: Any]) {
    results[part] = ["worked": worked, "how": how, "detail": detail]
    if !worked { failures.append(part) }
    print("\(worked ? "ok  " : "FAIL") \(part): \(detail)")
}

// MARK: events sent to the program's process

var pid: pid_t = 0
let source = CGEventSource(stateID: .privateState)

// Whether an event through the HID tap would reach the program: it is the
// active application and the topmost visible window at the point, at any
// layer (another application's floating panel included), is its own.
// Anything else would go to whatever the person at the Mac is using.  It is
// asked right before each key or button goes down, with nothing waited on
// between; the release follows unasked 60 to 80 ms later, since a release
// that strays does less harm than a key or button left held.
var withheldBecause = ""
func programInFront(at point: CGPoint) -> Bool {
    guard NSRunningApplication(processIdentifier: pid)?.isActive == true else {
        withheldBecause = "the program is not the active application"; return false
    }
    guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                kCGNullWindowID) as? [[String: Any]] else { return false }
    for info in list where ((info[kCGWindowAlpha as String] as? Double) ?? 1) > 0 {
        guard let b = info[kCGWindowBounds as String] as? [String: CGFloat] else { continue }
        if CGRect(x: b["X"]!, y: b["Y"]!, width: b["Width"]!, height: b["Height"]!).contains(point) {
            if (info[kCGWindowOwnerPID as String] as? Int32) == pid { return true }
            withheldBecause = "in front at \(point): \(info[kCGWindowOwnerName as String] ?? "?"), layer \(info[kCGWindowLayer as String] ?? "?")"
            return false
        }
    }
    withheldBecause = "no window at \(point)"
    return false
}

// A key posted to the program's pid, or with `hid` through the HID event
// tap, which goes to the active application's key window.  Through the tap
// the key goes down only while the program is in front at the field, and a
// key that went down is always released, so none is left held; false when
// it was withheld.
@discardableResult
func key(_ code: CGKeyCode, flags: CGEventFlags = [], pause: Double = 0.06, hid: Bool = false) -> Bool {
    for down in [true, false] {
        let event = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: down)!
        event.flags = flags
        if hid {
            if down { guard programInFront(at: onScreen(24, 46)) else { return false } }
            event.post(tap: .cghidEventTap)
        } else {
            event.postToPid(pid)
        }
        spin(pause)
    }
    return true
}

// A click posted to the program's pid, or with `hid` through the HID event
// tap, which moves the pointer and goes to the window under it.  Through the
// tap the button goes down only while the program's window is in front at
// the point, and a button that went down is always released, so none is
// left held; false when it was withheld.
@discardableResult
func click(at point: CGPoint, hid: Bool = false) -> Bool {
    for type in [CGEventType.leftMouseDown, .leftMouseUp] {
        let event = CGEvent(mouseEventSource: source, mouseType: type, mouseCursorPosition: point,
                            mouseButton: .left)!
        event.setIntegerValueField(.mouseEventClickState, value: 1)
        event.setIntegerValueField(.mouseEventWindowUnderMousePointer, value: Int64(windowNumber))
        event.setIntegerValueField(.mouseEventWindowUnderMousePointerThatCanHandleThisEvent,
                                   value: Int64(windowNumber))
        if hid {
            if type == .leftMouseDown { guard programInFront(at: point) else { return false } }
            event.post(tap: .cghidEventTap)
        } else {
            event.postToPid(pid)
        }
        spin(0.08)
    }
    return true
}

// MARK: the window on the screen

var windowNumber = 0

func windowBounds() -> CGRect? {
    guard let list = CGWindowListCopyWindowInfo([.optionIncludingWindow], CGWindowID(windowNumber))
            as? [[String: Any]],
          let info = list.first, let bounds = info[kCGWindowBounds as String] as? [String: CGFloat]
    else { return nil }
    return CGRect(x: bounds["X"]!, y: bounds["Y"]!, width: bounds["Width"]!, height: bounds["Height"]!)
}

// A point of the content, in points from its top left, on the screen.
let contentHeight: CGFloat = 160
func onScreen(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
    let bounds = windowBounds()!
    let titleBar = bounds.height - contentHeight
    return CGPoint(x: bounds.minX + x, y: bounds.minY + titleBar + y)
}

// MARK: the frame the program wrote

struct Frame {
    let width: Int, height: Int, rgb: [UInt8]
    func pixel(_ x: Int, _ y: Int) -> (Int, Int, Int) {
        let at = (y * width + x) * 3
        return (Int(rgb[at]), Int(rgb[at + 1]), Int(rgb[at + 2]))
    }
}

func readFrame() -> Frame? {
    guard let data = FileManager.default.contents(atPath: dumpPath) else { return nil }
    let bytes = [UInt8](data)
    var fields: [String] = []
    var at = 0
    while fields.count < 4 {
        while at < bytes.count, bytes[at] == 0x20 || bytes[at] == 0x0a { at += 1 }
        var word = ""
        while at < bytes.count, bytes[at] != 0x20, bytes[at] != 0x0a { word.append(Character(UnicodeScalar(bytes[at]))); at += 1 }
        fields.append(word)
    }
    at += 1
    guard fields[0] == "P6", let w = Int(fields[1]), let h = Int(fields[2]), bytes.count - at == w * h * 3
    else { return nil }
    return Frame(width: w, height: h, rgb: Array(bytes[at...]))
}

// The tile's pattern, as window/frame.ldn's tile_pixel computes it.
func tilePixel(_ x: Int, _ y: Int) -> (Int, Int, Int) {
    let red = (x * 255) / (960 - 1)
    let green = (y * 255) / (320 - 1)
    let blue = ((x / 16) + (y / 16)) % 2 == 0 ? 0xff : 0x80
    return (red, green, blue)
}

func savePNG(_ frame: Frame, _ path: String) {
    var rgba = [UInt8]()
    rgba.reserveCapacity(frame.width * frame.height * 4)
    for i in 0..<(frame.width * frame.height) {
        rgba += [frame.rgb[i * 3], frame.rgb[i * 3 + 1], frame.rgb[i * 3 + 2], 255]
    }
    let provider = CGDataProvider(data: Data(rgba) as CFData)!
    let image = CGImage(width: frame.width, height: frame.height, bitsPerComponent: 8, bitsPerPixel: 32,
                        bytesPerRow: frame.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let rep = NSBitmapImageRep(cgImage: image)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

// Dark pixels in a box of the frame, in points.
func ink(_ frame: Frame, x: Int, y: Int, w: Int, h: Int) -> Int {
    var count = 0
    for py in (y * 2)..<((y + h) * 2) {
        for px in (x * 2)..<((x + w) * 2) {
            let (r, g, b) = frame.pixel(px, py)
            if r + g + b < 200 { count += 1 }
        }
    }
    return count
}

// MARK: accessibility, as VoiceOver reads it

func attribute(_ element: AXUIElement, _ name: String) -> AnyObject? {
    var value: AnyObject?
    return AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success ? value : nil
}

func findButtons(_ element: AXUIElement, depth: Int = 0) -> [AXUIElement] {
    if depth > 8 { return [] }
    var found: [AXUIElement] = []
    if (attribute(element, kAXRoleAttribute) as? String) == kAXButtonRole as String { found.append(element) }
    for child in (attribute(element, kAXChildrenAttribute) as? [AXUIElement]) ?? [] {
        found += findButtons(child, depth: depth + 1)
    }
    return found
}

// MARK: input sources

func inputSources(all: Bool) -> [TISInputSource] {
    (TISCreateInputSourceList(nil, all)?.takeRetainedValue() as? [TISInputSource]) ?? []
}

func sourceProperty(_ source: TISInputSource, _ key: CFString) -> String? {
    guard let raw = TISGetInputSourceProperty(source, key) else { return nil }
    return Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
}

func sourceNamed(_ id: String, all: Bool) -> TISInputSource? {
    inputSources(all: all).first { sourceProperty($0, kTISPropertyInputSourceID) == id }
}

// MARK: the run

try! FileManager.default.createDirectory(at: evidence, withIntermediateDirectories: true)
try? FileManager.default.removeItem(atPath: dumpPath)
try! process.run()
defer { if process.isRunning { process.terminate() } }

guard let ready = waitFor(0, timeout: 10, { $0.hasPrefix("ready ") }) else {
    print("FAIL: the program never said ready:\n" + log.lines.joined(separator: "\n"))
    exit(1)
}
pid = pid_t(field(ready, "pid")!)!
windowNumber = Int(field(ready, "window")!)!
NSRunningApplication(processIdentifier: pid)?.activate(options: [])
waitFor(0, { $0.hasPrefix("event frame") })
spin(0.5)

// 1. The loop and the window: AppKit called the program's drawRect:.
let frames = log.lines.filter { $0.hasPrefix("event frame") }.count
let app = NSRunningApplication(processIdentifier: pid)
record("window", worked: frames > 0 && windowBounds() != nil,
       how: "the program's log after [NSApp run]: drawRect: called by AppKit; the window listed by CGWindowListCopyWindowInfo",
       detail: ["frames": frames, "bounds": windowBounds().map { "\($0)" } ?? "none",
                "active": app?.isActive ?? false])

// 2. The software image: the dumped frame holds the tile exactly, and the
// window on the screen shows it.
var imageDetail: [String: Any] = [:]
var imageWorked = false
let firstFrame = readFrame()
if let frame = firstFrame {
    savePNG(frame, evidence.appendingPathComponent("frame.png").path)
    var exact = 0, total = 0
    for y in stride(from: 48, to: 264, by: 7) {
        for x in stride(from: 784, to: 928, by: 7) {
            total += 1
            let (r, g, b) = frame.pixel(x, y)
            if (r, g, b) == tilePixel(x, y) { exact += 1 }
        }
    }
    imageDetail["tile_pixels_exact"] = "\(exact)/\(total)"
    // A fresh file, so that a capture that failed cannot pass on an old one.
    let capture = NSTemporaryDirectory() + "landin-window-trial-capture-\(pid).png"
    try? FileManager.default.removeItem(atPath: capture)
    let shot = Process()
    shot.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    shot.arguments = ["-x", "-o", "-l", "\(windowNumber)", capture]
    try! shot.run(); shot.waitUntilExit()
    imageDetail["screencapture_status"] = Int(shot.terminationStatus)
    if shot.terminationStatus == 0,
       let image = NSImage(contentsOfFile: capture)?.cgImage(forProposedRect: nil, context: nil, hints: nil) {
        let kept = evidence.appendingPathComponent("window.png")
        try? FileManager.default.removeItem(at: kept)
        try! FileManager.default.copyItem(at: URL(fileURLWithPath: capture), to: kept)
        let rep = NSBitmapImageRep(cgImage: image)
        // The capture is at the display's scale, which need not be the image's 2.
        let captureScale = Double(image.width) / 480
        let titleBar = Double(image.height) - 160 * captureScale
        func captured(_ x: Int, _ y: Int) -> (Int, Int, Int)? {
            let cx = Int(Double(x) / 2 * captureScale), cy = Int(titleBar + Double(y) / 2 * captureScale)
            guard let c = rep.colorAt(x: cx, y: cy)?.usingColorSpace(.sRGB) else { return nil }
            return (Int(c.redComponent * 255), Int(c.greenComponent * 255), Int(c.blueComponent * 255))
        }
        // The window server's colour management moves each level along a
        // tone curve (the flat background is recorded to show it), and on a
        // wide-gamut display the capture is in the display's space, so the
        // capture is held to the tile's structure: the checker in every
        // square, and red rising to the right and green downwards, within a
        // bound.  Colour matching lets blue leak into the other channels, so
        // each square is compared with the one two squares back, which has
        // the same blue, and must be strictly brighter in its channel.  The bound allows the lift seen at the darkest
        // green: 41 on a capture tagged sRGB, 56 on one tagged Display P3.
        var worst = 0, samples = 0, parity = 0, rising = true
        var rows: [[(Int, Int)]] = []
        // The middle of each 16-pixel square of the tile, away from its edges,
        // which a capture at another scale blends.
        for y in stride(from: 56, to: 264, by: 16) {
            var row: [(Int, Int)] = []
            for x in stride(from: 792, to: 928, by: 16) {
                guard let (r, g, b) = captured(x, y) else { continue }
                let (er, eg, eb) = tilePixel(x, y)
                worst = max(worst, abs(r - er), abs(g - eg), abs(b - eb)); samples += 1
                if (b > 200) == (eb == 0xff) { parity += 1 }
                if row.count >= 2, r <= row[row.count - 2].0 { rising = false }
                row.append((r, g))
            }
            if rows.count >= 2, zip(rows[rows.count - 2], row).contains(where: { $0.1 >= $1.1 }) { rising = false }
            rows.append(row)
        }
        imageDetail["screen_capture_profile"] = image.colorSpace?.name.map { $0 as String } ?? "untagged"
        imageDetail["screen_capture"] = "\(image.width)x\(image.height)"
        imageDetail["screen_samples"] = samples
        imageDetail["screen_checker_squares_right"] = "\(parity)/\(samples)"
        imageDetail["screen_gradients_rising"] = rising
        imageDetail["screen_worst_channel_difference"] = worst
        if let flat = captured(20, 20) { imageDetail["background_0xdd_captured_as"] = "\(flat)" }
        imageWorked = exact == total && samples > 0 && parity == samples && rising && worst <= 64
    }
}
record("image", worked: imageWorked,
       how: "frame.ppm written from the program's pixels compared with the tile's formula; screencapture -l of the window sampled at the tile, allowing for colour management",
       detail: imageDetail)

// 3. Text: CoreText laid out the line with a right-to-left run, and drew it.
let runs = log.lines.filter { $0.hasPrefix("text run=") }
let rtlRun = runs.first { field($0, "direction") == "rtl" }
var offsets: [Int: Double] = [:]
for line in log.lines where line.hasPrefix("text offset") {
    offsets[Int(field(line, "index")!)!] = Double(field(line, "x")!)!
}
// Inside the Hebrew run, UTF-16 indexes 7 to 11, a later index lies further left.
let hebrewDescending = (offsets[8] ?? 0) > (offsets[9] ?? 0) && (offsets[9] ?? 0) > (offsets[10] ?? 0)
var textInk = 0, labelInk = 0
if let frame = readFrame() {
    textInk = ink(frame, x: 24, y: 30, w: 300, h: 30)
    labelInk = ink(frame, x: 40, y: 100, w: 60, h: 28)
}
record("text", worked: rtlRun != nil && hebrewDescending && textInk > 100 && labelInk > 20,
       how: "CTLineGetGlyphRuns and CTRunGetStatus logged by the program; CTLineGetOffsetForStringIndex at each index; dark pixels CTLineDraw left in the dumped frame",
       detail: ["runs": runs.map { $0.replacingOccurrences(of: "text ", with: "") },
                "offsets_8_9_10": [offsets[8] ?? -1, offsets[9] ?? -1, offsets[10] ?? -1],
                "field_ink_pixels": textInk, "label_ink_pixels": labelInk])

// 4. Keys and the pointer.
var mark = log.lines.count
key(0); key(1)                                  // a, s on both layouts
let typed = waitFor(mark) { $0.hasPrefix("event inserted") && ($0.hasSuffix("GUIas")) }
let keyLines = log.lines[mark...].filter { $0.hasPrefix("event key") }
mark = log.lines.count
key(51)                                         // delete
let deleted = waitFor(mark) { $0.hasPrefix("event deleted") && $0.hasSuffix("GUIa") }
mark = log.lines.count
key(48)                                         // tab to the button
let tabbed = waitFor(mark) { $0 == "event focus button" }
key(49)                                         // space presses it
let spacePress = waitFor(mark) { $0.hasPrefix("event press") && $0.hasSuffix("via=keys") }
key(48)                                         // tab back to the field
let tabbedBack = waitFor(mark) { $0 == "event focus field" }
// A click posted to the pid first; if AppKit delivers none, the same click
// through the HID tap, and the path that reached mouseDown: is recorded.
mark = log.lines.count
var clickPath = "pid"
click(at: onScreen(64, 114))                    // the button's middle
var notInFront: String { "; an HID event was withheld: \(withheldBecause)" }
if waitFor(mark, timeout: 1, { $0.hasPrefix("event pointer") }) == nil {
    clickPath = "hid"
    if !click(at: onScreen(64, 114), hid: true) { clickPath += notInFront }
}
let pointerPress = waitFor(mark) { $0.hasPrefix("event press") && $0.hasSuffix("via=pointer") }
let pointerLine = log.lines[mark...].first { $0.hasPrefix("event pointer") }
mark = log.lines.count
if !click(at: onScreen(24 + 80, 46), hid: clickPath.hasPrefix("hid")),   // inside the Hebrew run
   !clickPath.contains("withheld") { clickPath += notInFront }
let fieldClick = waitFor(mark) { $0.hasPrefix("event pointer") && $0.contains("target=field") }
let keysWorked = typed != nil && deleted != nil && tabbed != nil && spacePress != nil && tabbedBack != nil
let pointerWorked = pointerPress != nil && fieldClick != nil && !clickPath.contains("withheld")
record("keys_and_pointer", worked: keysWorked && pointerWorked,
       how: "CGEvent key events posted to the program's pid; mouse events posted to the pid, or through the HID tap when the pid delivers none (click_path); keyDown:, doCommandBySelector: and mouseDown: logged by the program",
       detail: ["keys_worked": keysWorked, "pointer_worked": pointerWorked, "keys": keyLines, "typed": typed ?? "none", "deleted": deleted ?? "none",
                "tab_space_tab": [tabbed ?? "none", spacePress ?? "none", tabbedBack ?? "none"],
                "button_click": [pointerLine ?? "none", pointerPress ?? "none"],
                "field_click": fieldClick ?? "none", "click_path": clickPath])

// 5. Composed text from input methods.
let original = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
var imeDetail: [String: Any] = ["source_before": sourceProperty(original, kTISPropertyInputSourceID) ?? "?"]
var deadKeyWorked = false, japaneseWorked = false
if let german = sourceNamed("com.apple.keylayout.German", all: false) {
    TISSelectInputSource(german)
    spin(0.5)
    mark = log.lines.count
    key(10)                                     // ^, a dead key on the German layout
    key(0)                                      // a
    let markedCaret = waitFor(mark) { $0.hasPrefix("event marked text=^") }
    let composed = waitFor(mark) { $0.hasPrefix("event inserted text=â") }
    // AppKit may show the pending accent as marked text or keep it inside
    // the layout until the second key; the composed character is the test.
    deadKeyWorked = composed != nil
    imeDetail["dead_key"] = [markedCaret ?? "none", composed ?? "none"]
} else {
    imeDetail["dead_key"] = "the German layout is not enabled"
}
let japaneseID = "com.apple.inputmethod.Kotoeri.RomajiTyping.Japanese"
let parentID = "com.apple.inputmethod.Kotoeri.RomajiTyping"
let wasEnabled = sourceNamed(japaneseID, all: false) != nil
let parentWasEnabled = sourceNamed(parentID, all: false) != nil
func currentSource() -> String {
    sourceProperty(TISCopyCurrentKeyboardInputSource().takeRetainedValue(), kTISPropertyInputSourceID) ?? "?"
}
if let japanese = sourceNamed(japaneseID, all: true) {
    // Each step's status, and the source that was current as the keys went,
    // so that a selection that failed is told from a composition that did not.
    // The input method, then its Japanese mode.
    if !parentWasEnabled, let parent = sourceNamed(parentID, all: true) {
        imeDetail["input_method_enable_status"] = Int(TISEnableInputSource(parent))
    }
    if !wasEnabled { imeDetail["japanese_enable_status"] = Int(TISEnableInputSource(japanese)) }
    spin(0.5)
    imeDetail["japanese_select_status"] = Int(TISSelectInputSource(japanese))
    spin(1.0)
    imeDetail["source_while_typing"] = currentSource()
    mark = log.lines.count
    for code: CGKeyCode in [45, 34, 4, 31, 45] { key(code) }    // n i h o n
    // Romaji n stays n until the next key decides it, so the kana are にほn.
    let kana = waitFor(mark, timeout: 3) { $0.hasPrefix("event marked text=にほ") }
    key(49)                                     // space: convert
    let converted = waitFor(mark, timeout: 3) { $0.hasPrefix("event marked") && $0.contains("日本") }
    // Return commits.  Posted to the pid it reaches keyDown: and the input
    // method takes it, but on macOS 26 nothing is committed until the source
    // is switched away; through the HID tap it commits at once.  The path
    // that committed is recorded.
    var commitPath = "pid"
    let isCommit: (String) -> Bool = { $0.hasPrefix("event inserted text=日本") }
    key(36)                                     // return: commit
    var committed = waitFor(mark, timeout: 1, isCommit)
    if committed == nil {
        commitPath = "hid"
        if key(36, hid: true) {
            committed = waitFor(mark, timeout: 3, isCommit)
        } else {
            commitPath += notInFront
        }
    }
    imeDetail["japanese_commit_path"] = commitPath
    japaneseWorked = kana != nil && converted != nil && committed != nil
    imeDetail["japanese"] = [kana ?? "none", converted ?? "none", committed ?? "none"]
    imeDetail["restore_status"] = Int(TISSelectInputSource(original))
    if !wasEnabled { imeDetail["japanese_disable_status"] = Int(TISDisableInputSource(japanese)) }
    if !parentWasEnabled, let parent = sourceNamed(parentID, all: true) {
        imeDetail["input_method_disable_status"] = Int(TISDisableInputSource(parent))
    }
} else {
    imeDetail["japanese"] = "Apple's Japanese input method is not installed"
}
TISSelectInputSource(original)
spin(0.3)
imeDetail["kotoeri_was_enabled"] = parentWasEnabled || wasEnabled
record("input_method", worked: deadKeyWorked && japaneseWorked,
       how: "the German layout's dead key and Apple's Japanese Romaji input method selected with TISSelectInputSource; keys posted to the pid, the committing Return through the HID tap when the pid's commits nothing (japanese_commit_path); setMarkedText: and insertText: logged by the program",
       detail: imeDetail)

// The field's room: 256 bytes of UTF-8.  Filled to 255 with `a`, a
// two-byte `â` composed by the dead key is refused whole; one `a` more fits
// exactly, and the next is refused.  The caret and text stay inside the
// field however long the line, which the last frame shows.
var roomDetail: [String: Any] = [:]
var roomWorked = false
let lastField = log.lines.last { $0.contains(" field=") }.flatMap { tail($0, "field") } ?? ""
let used = lastField.utf8.count
if used < 255, let german = sourceNamed("com.apple.keylayout.German", all: false) {
    TISSelectInputSource(german)
    spin(0.5)
    for _ in used..<255 { key(0, pause: 0.01) }
    _ = waitFor(0, timeout: 5) { $0.hasPrefix("event inserted") && (tail($0, "field")?.utf8.count ?? 0) == 255 }
    mark = log.lines.count
    key(10); key(0)                             // â, two bytes
    let overByOne = waitFor(mark) { $0 == "event refused insert" }
    mark = log.lines.count
    key(0)
    let exact = waitFor(mark) { $0.hasPrefix("event inserted") && (tail($0, "field")?.utf8.count ?? 0) == 256 }
    mark = log.lines.count
    key(0)
    let full = waitFor(mark) { $0 == "event refused insert" }
    TISSelectInputSource(original)
    spin(0.5)
    // Outside the field, every pixel as in the first frame; no frame read
    // counts as a failure, not as no stray pixel.
    var stray = -1
    if let frame = readFrame(), let first = firstFrame {
        savePNG(frame, evidence.appendingPathComponent("frame-full.png").path)
        stray = 0
        for y in 0..<320 {
            for x in 0..<960 where !(x >= 32 && x < 752 && y >= 48 && y < 136) {
                if frame.pixel(x, y) != first.pixel(x, y) { stray += 1 }
            }
        }
    }
    roomDetail = ["start_bytes": used, "two_bytes_over_by_one": overByOne ?? "none",
                  "exactly_full": exact != nil, "one_more": full ?? "none",
                  "pixels_changed_outside_field": stray]
    roomWorked = overByOne != nil && exact != nil && full != nil && stray == 0
} else {
    roomDetail = ["start_bytes": used, "skipped": "the German layout is not enabled or the field is full"]
}
results["field_room"] = ["worked": roomWorked, "detail": roomDetail]

// The input sources as the run leaves them, after its last switch.
imeDetail["final_restore_status"] = Int(TISSelectInputSource(original))
spin(0.3)
imeDetail["source_after"] = sourceProperty(TISCopyCurrentKeyboardInputSource().takeRetainedValue(),
                                           kTISPropertyInputSourceID) ?? "?"
// Read by another process: this one's list of sources is cached.
let enabledList = Process()
let enabledPipe = Pipe()
enabledList.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
enabledList.arguments = ["read", "com.apple.HIToolbox", "AppleEnabledInputSources"]
enabledList.standardOutput = enabledPipe
try! enabledList.run(); enabledList.waitUntilExit()
let enabledText = String(data: enabledPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
if enabledList.terminationStatus == 0, enabledText.contains("InputSourceKind") {
    imeDetail["kotoeri_enabled_after"] = enabledText.contains("Kotoeri")
} else {
    imeDetail["kotoeri_enabled_after"] = "unknown: defaults read failed"
    failures.append("input_sources_unread")
}

results["input_method"] = ["worked": deadKeyWorked && japaneseWorked,
                           "how": (results["input_method"] as! [String: Any])["how"]!, "detail": imeDetail]
if !roomWorked { failures.append("field_room") }
print("\(roomWorked ? "ok  " : "FAIL") field_room: \(roomDetail)")

// 6. The button, as VoiceOver reads it.
let axApp = AXUIElementCreateApplication(pid)
AXUIElementSetMessagingTimeout(axApp, 3)
let buttons = findButtons(axApp).filter { (attribute($0, kAXDescriptionAttribute) as? String) == "Send" }
var axDetail: [String: Any] = ["named_buttons": buttons.count]
axDetail["in_process"] = log.lines.first { $0.hasPrefix("access ") } ?? "none"
var axWorked = false
if let button = buttons.first {
    axDetail["role_description"] = attribute(button, kAXRoleDescriptionAttribute) as? String ?? "?"
    axDetail["title"] = attribute(button, kAXTitleAttribute) as? String ?? ""
    var position = CGPoint.zero, size = CGSize.zero
    if let value = attribute(button, kAXPositionAttribute) { AXValueGetValue(value as! AXValue, .cgPoint, &position) }
    if let value = attribute(button, kAXSizeAttribute) { AXValueGetValue(value as! AXValue, .cgSize, &size) }
    let expected = onScreen(16, 96)
    axDetail["frame"] = "\(position) \(size)"
    axDetail["frame_expected_origin"] = "\(expected)"
    let frameRight = abs(position.x - expected.x) < 2 && abs(position.y - expected.y) < 2
        && size == CGSize(width: 96, height: 36)
    var actions: CFArray?
    AXUIElementCopyActionNames(button, &actions)
    axDetail["actions"] = (actions as? [String]) ?? []
    mark = log.lines.count
    let pressed = AXUIElementPerformAction(button, kAXPressAction as CFString) == .success
    let axPress = waitFor(mark) { $0.hasPrefix("event press") && $0.hasSuffix("via=accessibility") }
    axDetail["press"] = axPress ?? "none"
    let focused = attribute(axApp, kAXFocusedUIElementAttribute)
    let focusIsButton = focused.map { (attribute($0 as! AXUIElement, kAXDescriptionAttribute) as? String) == "Send" } ?? false
    axDetail["focused_after_press_is_button"] = focusIsButton
    key(48)                                     // back to the field
    spin(0.3)
    let focusedAfter = attribute(axApp, kAXFocusedUIElementAttribute)
    let focusLeft = focusedAfter.map { (attribute($0 as! AXUIElement, kAXRoleAttribute) as? String) != kAXButtonRole as String } ?? true
    axDetail["focus_left_button_after_tab"] = focusLeft
    axWorked = frameRight && pressed && axPress != nil && focusIsButton && focusLeft
}
record("accessibility", worked: axWorked,
       how: "AXUIElement API, which VoiceOver reads: button found by role and name, its frame, AXPress, AXFocusedUIElement; VoiceOver itself not run",
       detail: axDetail)

// The program still draws after all this, and the last frame shows the edits.
if let frame = readFrame() { savePNG(frame, evidence.appendingPathComponent("frame-after.png").path) }
results["program_log_lines"] = log.lines.count
results["macos"] = ProcessInfo.processInfo.operatingSystemVersionString
let json = try! JSONSerialization.data(withJSONObject: results, options: [.prettyPrinted, .sortedKeys])
try! json.write(to: evidence.appendingPathComponent("results.json"))
try! log.lines.joined(separator: "\n").appending("\n").write(to: evidence.appendingPathComponent("program.log"),
                                                             atomically: true, encoding: .utf8)
process.terminate()
if failures.isEmpty { print("all six parts worked") } else {
    print("failed: \(failures)")
    if screenLocked { print("the screen was locked: unlock it and run again before reading these as failures of the program") }
    exit(1)
}
