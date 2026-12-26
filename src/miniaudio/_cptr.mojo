"""C pointer types for the binding layer.

A Mojo `Pointer` is never null, so a `T*` that C may return or accept as NULL is
`Optional[Pointer]`: `None` is NULL, with the size and the C ABI of a pointer.
The API layer unwraps once, where it allocates, and holds a `Handle[kind]`.
"""

from std.memory import OpaquePointer
from std.sys import size_of

comptime OpaquePtr = OpaquePointer[MutUnsafeUntrackedOrigin]
"""`void*` that is never NULL and is not a shim object: a callback's user pointer, a malloc'ed block."""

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


struct Handle[kind: StaticString](RegisterPassable, ImplicitlyCopyable, Equatable):
    """A live `ma_shim_<kind>_alloc` object: never null, and not a handle of another kind."""

    var raw: OpaquePtr

    def __init__(out self, *, raw: OpaquePtr):
        """Nothing checks that `raw` is a `kind`."""
        self.raw = raw

    def __eq__(self, other: Self) -> Bool:
        """The same object."""
        return self.raw == other.raw


struct HandleArg[kind: StaticString](RegisterPassable, ImplicitlyCopyable):
    """A `kind` handle as the raw layer takes it: NULL (`None`) reaches C, which answers MA_INVALID_ARGS."""

    var raw: COpaquePtr

    @implicit
    def __init__(out self, handle: Handle[Self.kind]):
        self.raw = handle.raw

    @implicit
    def __init__(out self, handle: Optional[Handle[Self.kind]]):
        self.raw = NULL
        if case .some(h) = handle:
            self.raw = h.raw

    @implicit
    def __init__(out self, null: type_of(None)):
        self.raw = NULL


def _is_shim_node(kind: StaticString) -> Bool:
    return kind == "node" or kind == "engine_node" or kind == "delay_node" or kind == "splitter_node"


struct AnyNodeArg(RegisterPassable, ImplicitlyCopyable):
    """A handle of any kind that the shim keeps in its `ma_shim_any_node`, for the calls where it finds out which.

    The filter nodes and the data source node are other C structs: passing one is a compile error.
    """

    var raw: COpaquePtr

    @implicit
    def __init__[kind: StaticString, //](out self, node: Handle[kind]):
        comptime assert _is_shim_node(kind), "not a node this call accepts"
        self.raw = node.raw

    @implicit
    def __init__[kind: StaticString, //](out self, node: Optional[Handle[kind]]):
        comptime assert _is_shim_node(kind), "not a node this call accepts"
        self.raw = HandleArg[kind](node).raw

    @implicit
    def __init__(out self, null: type_of(None)):
        self.raw = NULL


def live[kind: StaticString](raw: COpaquePtr) -> Optional[Handle[kind]]:
    """What a `ma_shim_<kind>_alloc` returned; `None` when it was out of memory."""
    guard case .some(p) = raw else:
        return None
    return Handle[kind](raw=p)
