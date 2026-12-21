"""An independent computation of the ids ident/ident_test.ldn expects.

SPEC.md [0030] to [0050] give the algorithm.  Run it to print the values:

    python3 scripts/tests/ident_reference.py
"""

MASK = (1 << 64) - 1
OFFSET = 0xCBF29CE484222325
PRIME = 0x100000001B3
ROOT = OFFSET


def mix(state: int, byte: int) -> int:
    return ((state ^ byte) * PRIME) & MASK


def mix_word(state: int, word: int) -> int:
    for byte in word.to_bytes(8, "little"):
        state = mix(state, byte)
    return state


def finish(state: int) -> int:
    return state or 1


def child(parent: int, key: bytes) -> int:
    state = mix(mix_word(OFFSET, parent), 0x6B)
    for byte in key:
        state = mix(state, byte)
    return finish(state)


def indexed(parent: int, index: int) -> int:
    return finish(mix_word(mix(mix_word(OFFSET, parent), 0x69), index))


CASES = {
    "REF_OK": child(ROOT, b"ok"),
    "REF_EMPTY": child(ROOT, b""),
    "REF_FORM_OK": child(child(ROOT, b"form"), b"ok"),
    "REF_INDEX_0": indexed(ROOT, 0),
    "REF_INDEX_258": indexed(ROOT, 258),
    "REF_INDEX_WIDE": indexed(ROOT, 0x0102030405060708),
}

if __name__ == "__main__":
    for name, value in CASES.items():
        print(f"{name} = 0x{value:016x}")
