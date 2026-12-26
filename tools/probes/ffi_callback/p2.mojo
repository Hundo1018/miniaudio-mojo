from std.ffi import OwnedDLHandle
from std.memory import OpaquePointer

def fill7(user: OpaquePointer[MutUnsafeUntrackedOrigin], buf: OpaquePointer[MutUnsafeUntrackedOrigin], n: UInt, got: OpaquePointer[MutUnsafeUntrackedOrigin]) -> Int32:
    got.unsafe_bitcast[UInt]().unsafe_offset(0)[] = n
    return 0

def main() raises:
    var lib = OwnedDLHandle("build/probes/libprobe_cb.so")
    var f = fill7
    var got: List[UInt] = [0]
    var buf: List[UInt8] = [0]
    var rc = lib.call["call_now", Int32](f, Optional[OpaquePointer[MutUnsafeUntrackedOrigin]](None), buf.unsafe_ptr(), UInt(1), got.unsafe_ptr())
    print("P2 rc=", rc, "got=", got[0])
