#!/usr/bin/env python3
"""C enum value guard — pixi run check-enum-values.

Every Mojo type that mirrors a miniaudio C enum is listed in C_ENUMS. The dense
ones are `enum`s with `code()` and `from_code()`; both must map every case to the
C enumerator of the same name. MaResult (sparse, and C may return codes it does
not declare) is a struct of `comptime NAME = Self(N)` cases, and must have every
enumerator of ma_result. This script reads the cases straight from the Mojo
source, writes one `_Static_assert` per case, and has the C compiler check them
against vendor/miniaudio/miniaudio.h (syntax-only, nothing is linked).

Exits non-zero when a case has no C enumerator or differs from it, when `code()`
or `from_code()` misses a case or disagrees with the other, when MaResult's match
and print tables disagree with its cases, and when an `enum` in src/miniaudio is
missing from C_ENUMS.
"""

import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).parent.parent
SRC_MOJO_DIR = ROOT / "src" / "miniaudio"

# Mojo struct -> C enumerator prefix (the C enum type name, minus `ma_` quirks).
C_ENUMS = {
    "AttenuationModel": "ma_attenuation_model",
    "Positioning": "ma_positioning",
    "PanMode": "ma_pan_mode",
    "ResampleAlgorithm": "ma_resample_algorithm",
    "ChannelMixMode": "ma_channel_mix_mode",
    "EncodingFormat": "ma_encoding_format",
    "SampleFormat": "ma_format",
    "DeviceType": "ma_device_type",
    "DeviceState": "ma_device_state",
    "Backend": "ma_backend",
    "PerformanceProfile": "ma_performance_profile",
    "NodeState": "ma_node_state",
    "SeekOrigin": "ma_seek_origin",
    "DitherMode": "ma_dither_mode",
    "MonoExpansionMode": "ma_mono_expansion_mode",
    "StandardChannelMap": "ma_standard_channel_map",
    "NoiseType": "ma_noise_type",
    "WaveformType": "ma_waveform_type",
    "LogLevel": "MA_LOG_LEVEL",
    "MaResult": "MA",
}

# Sparse enums: codes are not 0..N-1, C names are upper-case (`MA_<CASE>`), and the
# C enum is parsed from miniaudio.h so a case miniaudio adds can't be missed.
SPARSE = {"MaResult": "ma_result"}
HEADER = ROOT / "vendor" / "miniaudio" / "miniaudio.h"

STRUCT_RE = re.compile(r"^struct (\w+)\(([^)]*)\):\n(.*?)(?=^\S)", re.M | re.S)
CASE_RE = re.compile(r"^    comptime ([A-Z][A-Z0-9_]*) = Self\((-?\d+)\)$", re.M)
NAMES_RE = re.compile(r"_enum_case_names = ParameterList\.Of\[(.*?)\]\.values", re.S)


ENUM_RE = re.compile(r"^enum (\w+)\([^)]*\):\n(.*?)(?=^\S)", re.M | re.S)


def enum_types():
    """(path, name, [(case, code)], problems) for every C-mirroring type."""
    for path in sorted(SRC_MOJO_DIR.glob("*.mojo")):
        text, rel = path.read_text(), path.relative_to(ROOT)
        for m in ENUM_RE.finditer(text):
            declared = re.findall(r"^    case (\w+)$", m.group(2), re.M)
            to_c = [(n, int(v)) for n, v in re.findall(r"case \.(\w+):\s+return (-?\d+)$", m.group(2), re.M)]
            from_c = [(n, int(v)) for v, n in re.findall(r"case (-?\d+):\s+return \.(\w+)$", m.group(2), re.M)]
            problems = []
            if [n for n, _ in to_c] != declared:
                problems.append(f"code() maps {[n for n, _ in to_c]}, the cases are {declared}")
            if from_c != to_c:
                problems.append("from_code() is not the inverse of code()")
            yield rel, m.group(1), to_c, problems
        for m in STRUCT_RE.finditer(text):
            if m.group(1) in SPARSE:
                cases = [(n, int(v)) for n, v in CASE_RE.findall(m.group(3))]
                names = NAMES_RE.search(m.group(3))
                names = re.findall(r'"(\w+)"\.value', names.group(1)) if names else []
                yield rel, m.group(1), cases, [] if names == [c for c, _ in cases] else ["_enum_case_names != its cases in order"]


def main():
    errors = []
    asserts = []
    count = 0
    found = set()
    for path, name, cases, problems in enum_types():
        found.add(name)
        errors += [f"{path}: {name}: {p}" for p in problems]
        prefix = C_ENUMS.get(name)
        if prefix is None:
            errors.append(f"{path}: {name} has no entry in C_ENUMS")
            continue
        if not cases:
            errors.append(f"{path}: {name} has no cases")
        if name in SPARSE:
            c_enum = SPARSE[name]
            body = re.search(r"typedef enum\s*\{([^}]*)\}\s*" + c_enum + ";", HEADER.read_text())
            c_names = re.findall(r"\b(" + prefix + r"_[A-Z0-9_]+)\s*=", body.group(1)) if body else []
            missing = sorted(set(c_names) - {f"{prefix}_{case}" for case, _ in cases})
            if not c_names or missing:
                errors.append(f"{path}: {name} lacks {c_enum} values {missing or '(enum not found)'}")
            # The discriminant / print tables must list the cases in the same order.
            text = (ROOT / path).read_text()
            table = lambda t: re.findall(r"^    (\S+),$", re.search(t + r".*?= \[\n(.*?)^\]", text, re.M | re.S).group(1), re.M)
            if table("_RESULT_CODES") != [str(code) for _, code in cases]:
                errors.append(f"{path}: _RESULT_CODES is not {name}'s codes in case order")
            if table("_RESULT_NAMES") != [f'"{prefix}_{case}"' for case, _ in cases]:
                errors.append(f"{path}: _RESULT_NAMES is not {name}'s C names in case order")
        for case, code in cases:
            c_name = f"{prefix}_{case}" if prefix.isupper() else f"{prefix}_{case.lower()}"
            asserts.append(
                f'_Static_assert({c_name} == {code}, "{path}: {name}.{case} != {c_name}");'
            )
            count += 1

    # Flag bits: `comptime SOUND_FLAG_X = SoundFlags(0x..)` is MA_SOUND_FLAG_X.
    flags = re.findall(r"^comptime (\w+) = (?:SoundFlags|ResourceFlags|OpenMode|JobQueueFlags|DataFormatFlags)\((0x[0-9a-f]+)\)$",
                       (SRC_MOJO_DIR / "_modes.mojo").read_text(), re.M)
    if not flags:
        errors.append("_modes.mojo: no flag constants found")
    for flag, value in flags:
        c_name = "MA_" + flag.replace("RESOURCE_FLAG", "RESOURCE_MANAGER_DATA_SOURCE_FLAG")
        asserts.append(f'_Static_assert({c_name} == {value}, "_modes.mojo: {flag} != {c_name}");')
        count += 1

    errors += [f"{name}: in C_ENUMS but not found in {SRC_MOJO_DIR.name}" for name in C_ENUMS if name not in found]

    src = '#include "miniaudio.h"\n\n' + "\n".join(asserts) + "\n"
    with tempfile.NamedTemporaryFile("w", suffix=".c") as f:
        f.write(src)
        f.flush()
        proc = subprocess.run(
            ["cc", "-fsyntax-only", "-w", f.name, f"-I{ROOT / 'vendor' / 'miniaudio'}"],
            capture_output=True,
            text=True,
        )
    if proc.returncode != 0:
        errors.append("C compiler rejected the enum values:\n" + proc.stderr.strip())

    if errors:
        print("\n".join(errors))
        print(f"check-enum-values: FAIL ({len(errors)} problem(s))")
        return 1
    print(f"check-enum-values: PASS ({count} cases in {len(C_ENUMS)} types match miniaudio.h)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
