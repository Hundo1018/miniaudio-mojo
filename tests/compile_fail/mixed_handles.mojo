"""Each marked line passes a handle of the wrong kind; tools/check_compile_fail.py expects one error on each."""

from miniaudio._cptr import Handle
from miniaudio._lib import MaLib
import miniaudio._ffi.engine_raw as engine
import miniaudio._ffi.sound_raw as sound


def mixed(lib: MaLib, eng: Handle["engine"], snd: Handle["sound"]):
    engine.engine_free(lib, eng)
    engine.engine_free(lib, None)
    engine.engine_free(lib, snd)  # expect-error
    sound.sound_free(lib, eng)  # expect-error
    engine.engine_free(lib, eng.raw)  # expect-error


def main():
    pass
