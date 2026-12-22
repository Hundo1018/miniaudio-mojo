"""C pointer types for the binding layer.

A Mojo `Pointer` is never null, so a `T*` that C may return or accept as NULL is
`Optional[Pointer]`: `None` is NULL, with the size and the C ABI of a pointer.
The API layer unwraps once, where it allocates, and holds a `Handle`.
"""

from std.memory import OpaquePointer
from std.sys import size_of

comptime Handle = OpaquePointer[MutUnsafeUntrackedOrigin]
"""A live `ma_*` object behind the shim: never null."""

comptime CPtr[T: AnyType] = Optional[Pointer[T, MutUnsafeUntrackedOrigin]]
"""`T*` that may be NULL."""

comptime COpaquePtr = CPtr[NoneType]
"""`void*` that may be NULL."""

comptime NULL = COpaquePtr(None)
"""NULL as a C argument. A bare `None` has no bytes, so `lib.call` rejects it."""


def nullable[T: AnyType, origin: Origin, //](ptr: Pointer[T, origin]) -> Optional[Pointer[NoneType, origin]]:
    """`ptr` as a `void*` argument of a C function that another call site passes `NULL` to.

    One symbol has one declaration in a statically linked program, and a `Pointer` and an
    `Optional[Pointer]` give it different signatures: every call of such a function passes this type.
    The origin stays, so the value behind `ptr` lives until the call returns.
    """
    return ptr.unsafe_bitcast[NoneType]()


def fn_ptr[F: TrivialRegisterPassable, //](func: F) -> COpaquePtr:
    """The code address of the `thin abi("C")` function `func`, as the `void*` the shim takes."""
    comptime assert size_of[F]() == size_of[COpaquePtr](), "not a thin function"
    var f = func
    return Pointer(to=f).unsafe_bitcast[COpaquePtr]()[]
