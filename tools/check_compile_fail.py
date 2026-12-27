#!/usr/bin/env python3
"""Check that tests/compile_fail/*.mojo fail to compile exactly on their `# expect-error` lines.

    python3 tools/check_compile_fail.py            # pixi run check-compile-fail
"""

import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def check(path: Path) -> bool:
    lines = path.read_text().splitlines()
    want = {i for i, line in enumerate(lines, 1) if "# expect-error" in line}
    with tempfile.TemporaryDirectory() as tmp:
        cmd = ["mojo", "build", "-I", "src", str(path), "-o", f"{tmp}/out"]
        proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    at = rf"{re.escape(path.name)}:(\d+):\d+: "
    # A comptime assert reports the error at main(); the offending call is the note that names its parameters.
    text = proc.stdout + proc.stderr
    found = re.findall(at + r"note: call expansion failed with parameter value", text) or re.findall(at + "error:", text)
    got = {int(n) for n in found}
    print(f"{'ok  ' if got == want and want else 'FAIL'} {path.name}: errors on lines {sorted(got)}, expected {sorted(want)}")
    return got == want and bool(want)


if __name__ == "__main__":
    sys.exit(0 if all([check(p) for p in sorted((ROOT / "tests" / "compile_fail").glob("*.mojo"))]) else 1)
