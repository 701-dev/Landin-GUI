# Trials

Code written to answer one question and decide it. Nothing here is part
of the library, and nothing in the library imports it.

Each trial is its own Landin package, with its own `landin.package`
beside its sources. Without one, the library's `refine build` and
`refine test` read the trial's directories as modules of the library's
own package `dev701/gui` and refuse what the trial imports. A trial that
uses a library module names the library in a `needs ../..` line and
imports the module as `dev701/gui/NAME`.

- `browser/`: two ways to run in the browser, compared on one form.
- `macos/`: a window on macOS driven from Landin alone, through the
  Objective-C runtime.
