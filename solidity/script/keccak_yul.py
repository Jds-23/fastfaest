import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TARGETS = [ROOT / "src" / "Keccak.sol", ROOT / "src" / "FAESTCore.sol"]
SIGNATURE = "function keccakF1600(state) {"
LANES = 25
WORD = 32
SCRATCH = LANES * WORD
CONSTANTS = 2 * LANES * WORD
ROUNDS = 24
ROUNDS_PER_ITERATION = 2
MASK = "0xffffffffffffffff"
ROTATION = [[0, 36, 3, 41, 18], [1, 44, 10, 45, 2], [62, 6, 43, 15, 61], [28, 55, 25, 21, 56], [27, 20, 39, 8, 14]]


def lane(base, x, y):
    offset = WORD * (x + 5 * y)
    if base == "state":
        return "state" if offset == 0 else f"add(state, {offset})"
    return f"add(state, {SCRATCH + offset})"


def rotl(value, bits):
    if bits == 0:
        return value
    return f"or(and(shl({bits}, {value}), {MASK}), shr({64 - bits}, {value}))"


def round_lines(source, target, constant):
    lines = ["{", "    let d0, d1, d2, d3, d4", "    {"]
    for x in range(5):
        terms = [f"mload({lane(source, x, y)})" for y in range(5)]
        lines.append(f"        let c{x} := xor(xor({terms[0]}, {terms[1]}), {terms[2]})")
        lines.append(f"        c{x} := xor(xor(c{x}, {terms[3]}), {terms[4]})")
    for x in range(5):
        lines.append(f"        d{x} := xor(c{(x + 4) % 5}, {rotl(f'c{(x + 1) % 5}', 1)})")
    lines.append("    }")
    for y_out in range(5):
        lines.append("    {")
        for x_out in range(5):
            x_in = (x_out + 3 * y_out) % 5
            y_in = x_out
            lines.append(f"        let b{x_out}")
            lines.append("        {")
            loaded = f"xor(mload({lane(source, x_in, y_in)}), d{x_in})"
            if ROTATION[x_in][y_in] == 0:
                lines.append(f"            b{x_out} := {loaded}")
            else:
                lines.append(f"            let v := {loaded}")
                lines.append(f"            b{x_out} := {rotl('v', ROTATION[x_in][y_in])}")
            lines.append("        }")
        for x_out in range(5):
            chi = f"xor(b{x_out}, and(not(b{(x_out + 1) % 5}), b{(x_out + 2) % 5}))"
            if x_out == 0 and y_out == 0:
                chi = f"xor({chi}, mload({constant}))"
            lines.append(f"        mstore({lane(target, x_out, y_out)}, {chi})")
        lines.append("    }")
    lines.append("}")
    return lines


def body(indent):
    lines = [
        f"let end := add(state, {CONSTANTS + ROUNDS * WORD})",
        f"for {{ let constant := add(state, {CONSTANTS}) }} lt(constant, end) "
        f"{{ constant := add(constant, {ROUNDS_PER_ITERATION * WORD}) }} {{",
    ]
    lines += ["    " + line for line in round_lines("state", "scratch", "constant")]
    lines += ["    " + line for line in round_lines("scratch", "state", f"add(constant, {WORD})")]
    lines.append("}")
    return [indent + line for line in lines]


def splice(source):
    start = source.index(SIGNATURE)
    line_start = source.rindex("\n", 0, start) + 1
    indent = source[line_start:start]
    body_start = start + len(SIGNATURE) + 1
    end = source.index("\n" + indent + "}\n", body_start - 1) + 1
    return source[:body_start] + "\n".join(body(indent + "    ")) + "\n" + source[end:]


def main():
    stale = []
    for target in TARGETS:
        if not target.exists():
            continue
        source = target.read_text()
        updated = splice(source)
        if "--check" in sys.argv:
            if updated != source:
                stale.append(str(target.relative_to(ROOT)))
        else:
            target.write_text(updated)
    if stale:
        sys.exit("stale: " + ", ".join(stale))


if __name__ == "__main__":
    main()
