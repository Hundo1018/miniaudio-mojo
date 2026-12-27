"""A sound has its own shim struct, so the generic node calls refuse it (a comptime assert in AnyNodeArg)."""

from miniaudio._cptr import Handle
from miniaudio._lib import MaLib
import miniaudio._ffi.node_raw as node


def takes_sound(lib: MaLib, snd: Handle["sound"]):
    _ = node.node_get_input_bus_count(lib, snd)  # expect-error


def main() raises:
    var lib = MaLib("")
    var byte = UInt8(0)
    takes_sound(lib, Handle["sound"](raw=Pointer(to=byte).unsafe_bitcast[NoneType]().unsafe_origin_cast[MutUnsafeUntrackedOrigin]()))
