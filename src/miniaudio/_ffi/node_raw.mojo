"""Binding layer: raw 1:1 wrappers over the node graph shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or Ma* out-param pairs. No lifecycle / error policy; that lives in node.mojo.

The graph is created standalone — no device and no engine — so everything here
is deterministic. `ma_node_init` takes a caller-supplied vtable, which a Mojo
function cannot cross the FFI boundary as, so the shim owns a concrete node: an
offset node that adds a constant to its input. With nothing attached it emits
that constant, which makes graph reads observable.

`ma_node_get_node_graph` and `ma_node_graph_get_endpoint` hand out raw pointers
with no safe Mojo home; they are bound as the questions Mojo can ask —
`node_belongs_to_graph` and `node_attach_to_endpoint`.
"""

from miniaudio._cptr import AnyNodeArg, COpaquePtr, fn_ptr, Handle, HandleArg, live, NULL, nullable, OpaquePtr
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._ffi.device_raw import MaUInt, MaBool
from miniaudio._ffi.stream_raw import StreamPtr, stream_destroy
from miniaudio.processor import NodeProcessor


@fieldwise_init
struct MaFloat(Copyable, Movable):
    """Raw (result_code, value) pair for shim calls with a float out-param."""

    var result: MaResult
    var value: Float32


@fieldwise_init
struct MaState(Copyable, Movable):
    """Raw (result_code, ma_node_state code) pair. started=0, stopped=1."""

    var result: MaResult
    var value: Int


# ================= ma_node_graph =================


def node_graph_alloc(lib: MaLib) -> Optional[Handle["node_graph"]]:
    return live["node_graph"](lib.call[
        "ma_shim_node_graph_alloc", COpaquePtr
    ]())


def node_graph_free(lib: MaLib, g: HandleArg["node_graph"]):
    lib.call["ma_shim_node_graph_free", NoneType](g.raw)


def node_graph_init(
    lib: MaLib, g: HandleArg["node_graph"], channels: UInt32
) -> MaResult:
    return MaResult(lib.call["ma_shim_node_graph_init", Int32](g.raw, channels))


def node_graph_uninit(lib: MaLib, g: HandleArg["node_graph"]) -> MaResult:
    return MaResult(lib.call["ma_shim_node_graph_uninit", Int32](g.raw))


def node_graph_read(
    lib: MaLib,
    g: HandleArg["node_graph"],
    mut dst: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Pulls frame_count frames through the graph. Returns (code, frames_read)."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_node_graph_read", Int32](
            g.raw, nullable(dst.unsafe_ptr()), frame_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def node_graph_get_channels(
    lib: MaLib, g: HandleArg["node_graph"]
) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_graph_get_channels", Int32](
            g.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_graph_get_time(lib: MaLib, g: HandleArg["node_graph"]) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_node_graph_get_time", Int32](g.raw, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def node_graph_set_time(
    lib: MaLib, g: HandleArg["node_graph"], global_time: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_graph_set_time", Int32](g.raw, global_time)
    )


def node_graph_get_processing_size(
    lib: MaLib, g: HandleArg["node_graph"]
) -> MaUInt:
    """Frames the graph processes per internal pass."""
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_graph_get_processing_size", Int32](
            g.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_graph_endpoint_input_bus_count(
    lib: MaLib, g: HandleArg["node_graph"]
) -> MaUInt:
    """The endpoint's input bus count — what the endpoint pointer can safely say."""
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_graph_endpoint_input_bus_count", Int32](
            g.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


# ================= the shim's offset node =================


def node_alloc(lib: MaLib) -> Optional[Handle["node"]]:
    return live["node"](lib.call["ma_shim_node_alloc", COpaquePtr]())


def node_free(lib: MaLib, n: HandleArg["node"]):
    lib.call["ma_shim_node_free", NoneType](n.raw)


def node_get_heap_size(
    lib: MaLib, g: HandleArg["node_graph"], channels: UInt32
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_heap_size", Int32](
            g.raw, channels, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


# ---- user node: processing written in Mojo ----


def user_node_process_tramp[
    P: NodeProcessor
](
    user: OpaquePtr,
    input: COpaquePtr,
    input_frames: UInt32,
    output: OpaquePtr,
    output_frames: UInt32,
    channels: UInt32,
):
    """The shim's process callback for a node whose processor is a `P`."""
    var ch = Int(channels)
    var in_span = Span[Float32, ImmAnyOrigin]()  # a node with no input gets NULL
    if case .some(samples) = input:
        in_span = Span[Float32, ImmAnyOrigin](
            unsafe_ptr=samples.unsafe_bitcast[Float32]().unsafe_origin_cast[MutAnyOrigin](),
            length=Int(input_frames) * ch,
        )
    var out_span = Span[Float32, MutAnyOrigin](
        unsafe_ptr=output.unsafe_bitcast[Float32]().unsafe_origin_cast[MutAnyOrigin](),
        length=Int(output_frames) * ch,
    )
    user.unsafe_bitcast[P]()[].process(in_span, out_span, Int(output_frames), ch)


def node_init_user[
    P: NodeProcessor
](
    lib: MaLib,
    n: HandleArg["node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
    input_bus_count: UInt32,
    user: StreamPtr[P],
) -> MaResult:
    """A node whose processing is `P.process` on the processor at `user` (a heap
    cell from `stream_leak`). The shim ALWAYS takes `user` over: it destroys it after
    the node is uninitialised, or at once if init fails."""
    return node_init_user_ptrs(
        lib,
        n,
        g,
        channels,
        input_bus_count,
        fn_ptr(user_node_process_tramp[P]),
        fn_ptr(stream_destroy[P]),
        nullable(user),
    )


def node_init_user_ptrs(
    lib: MaLib,
    n: HandleArg["node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
    input_bus_count: UInt32,
    process: COpaquePtr,
    drop: COpaquePtr,
    user: COpaquePtr,
) -> MaResult:
    """The same shim call with every pointer bare, NULLs included: only for the
    argument checks."""
    return MaResult(
        lib.call["ma_shim_node_init_user", Int32](n.raw, g.raw, channels, input_bus_count, process, drop, user)
    )


def node_user(
    lib: MaLib, n: HandleArg["node"]
) -> COpaquePtr:
    """The processor pointer of a user node, or NULL for any other node."""
    return lib.call["ma_shim_node_user", COpaquePtr](n.raw)


def node_init(
    lib: MaLib,
    n: HandleArg["node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
    offset: Float32,
) -> MaResult:
    """`offset` is the constant the shim's node adds to its input."""
    return MaResult(
        lib.call["ma_shim_node_init", Int32](n.raw, g.raw, channels, offset)
    )


def node_init_preallocated(
    lib: MaLib,
    n: HandleArg["node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
    offset: Float32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_init_preallocated", Int32](
            n.raw, g.raw, channels, offset
        )
    )


def node_uninit(lib: MaLib, n: HandleArg["node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_node_uninit", Int32](n.raw))


def node_attach_output_bus(
    lib: MaLib,
    n: AnyNodeArg,
    output_bus: UInt32,
    other: AnyNodeArg,
    other_input_bus: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_attach_output_bus", Int32](
            n.raw, output_bus, other.raw, other_input_bus
        )
    )


def node_attach_to_endpoint(
    lib: MaLib,
    n: AnyNodeArg,
    output_bus: UInt32,
    g: HandleArg["node_graph"],
    endpoint_input_bus: UInt32 = 0,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_attach_to_endpoint", Int32](
            n.raw, output_bus, g.raw, endpoint_input_bus
        )
    )


def node_detach_output_bus(
    lib: MaLib, n: AnyNodeArg, output_bus: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_detach_output_bus", Int32](n.raw, output_bus)
    )


def node_detach_all_output_buses(
    lib: MaLib, n: AnyNodeArg
) -> MaResult:
    return MaResult(lib.call["ma_shim_node_detach_all_output_buses", Int32](n.raw))


def node_set_output_bus_volume(
    lib: MaLib,
    n: AnyNodeArg,
    output_bus: UInt32,
    volume: Float32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_set_output_bus_volume", Int32](
            n.raw, output_bus, volume
        )
    )


def node_get_output_bus_volume(
    lib: MaLib, n: AnyNodeArg, output_bus: UInt32
) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_output_bus_volume", Int32](
            n.raw, output_bus, nullable(holder.unsafe_ptr())
        )
    )
    return MaFloat(code, holder[0])


def node_get_input_bus_count(
    lib: MaLib, n: AnyNodeArg
) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_input_bus_count", Int32](
            n.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_get_output_bus_count(
    lib: MaLib, n: AnyNodeArg
) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_output_bus_count", Int32](
            n.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_get_input_channels(
    lib: MaLib, n: AnyNodeArg, bus: UInt32
) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_input_channels", Int32](
            n.raw, bus, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_get_output_channels(
    lib: MaLib, n: AnyNodeArg, bus: UInt32
) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_output_channels", Int32](
            n.raw, bus, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def node_set_state(
    lib: MaLib, n: AnyNodeArg, state: Int
) -> MaResult:
    return MaResult(lib.call["ma_shim_node_set_state", Int32](n.raw, Int32(state)))


def node_get_state(lib: MaLib, n: AnyNodeArg) -> MaState:
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_state", Int32](n.raw, nullable(holder.unsafe_ptr()))
    )
    return MaState(code, Int(holder[0]))


def node_set_state_time(
    lib: MaLib,
    n: HandleArg["node"],
    state: Int,
    global_time: UInt64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_node_set_state_time", Int32](
            n.raw, Int32(state), global_time
        )
    )


def node_get_state_time(
    lib: MaLib, n: HandleArg["node"], state: Int
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_state_time", Int32](
            n.raw, Int32(state), nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def node_get_state_by_time(
    lib: MaLib, n: HandleArg["node"], global_time: UInt64
) -> MaState:
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_state_by_time", Int32](
            n.raw, global_time, nullable(holder.unsafe_ptr())
        )
    )
    return MaState(code, Int(holder[0]))


def node_get_state_by_time_range(
    lib: MaLib,
    n: HandleArg["node"],
    begin: UInt64,
    end: UInt64,
) -> MaState:
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_state_by_time_range", Int32](
            n.raw, begin, end, nullable(holder.unsafe_ptr())
        )
    )
    return MaState(code, Int(holder[0]))


def node_get_time(lib: MaLib, n: HandleArg["node"]) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_node_get_time", Int32](n.raw, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def node_set_time(
    lib: MaLib, n: HandleArg["node"], local_time: UInt64
) -> MaResult:
    return MaResult(lib.call["ma_shim_node_set_time", Int32](n.raw, local_time))


def node_belongs_to_graph(
    lib: MaLib,
    n: AnyNodeArg,
    g: HandleArg["node_graph"],
) -> MaBool:
    """get_node_graph, asked as an identity question Mojo can hold."""
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_belongs_to_graph", Int32](
            n.raw, g.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaBool(code, holder[0] != Int32(0))


# ================= ma_delay_node =================


def delay_node_alloc(lib: MaLib) -> Optional[Handle["delay_node"]]:
    return live["delay_node"](lib.call[
        "ma_shim_delay_node_alloc", COpaquePtr
    ]())


def delay_node_free(lib: MaLib, n: HandleArg["delay_node"]):
    lib.call["ma_shim_delay_node_free", NoneType](n.raw)


def delay_node_init(
    lib: MaLib,
    n: HandleArg["delay_node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
    sample_rate: UInt32,
    delay_in_frames: UInt32,
    decay: Float32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_delay_node_init", Int32](
            n.raw, g.raw, channels, sample_rate, delay_in_frames, decay
        )
    )


def delay_node_uninit(lib: MaLib, n: HandleArg["delay_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_delay_node_uninit", Int32](n.raw))


def delay_node_attach_to_endpoint(
    lib: MaLib,
    n: HandleArg["delay_node"],
    g: HandleArg["node_graph"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_delay_node_attach_to_endpoint", Int32](n.raw, g.raw)
    )


def delay_node_set_wet(
    lib: MaLib, n: HandleArg["delay_node"], value: Float32
) -> MaResult:
    return MaResult(lib.call["ma_shim_delay_node_set_wet", Int32](n.raw, value))


def delay_node_get_wet(lib: MaLib, n: HandleArg["delay_node"]) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_delay_node_get_wet", Int32](n.raw, nullable(holder.unsafe_ptr()))
    )
    return MaFloat(code, holder[0])


def delay_node_set_dry(
    lib: MaLib, n: HandleArg["delay_node"], value: Float32
) -> MaResult:
    return MaResult(lib.call["ma_shim_delay_node_set_dry", Int32](n.raw, value))


def delay_node_get_dry(lib: MaLib, n: HandleArg["delay_node"]) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_delay_node_get_dry", Int32](n.raw, nullable(holder.unsafe_ptr()))
    )
    return MaFloat(code, holder[0])


def delay_node_set_decay(
    lib: MaLib, n: HandleArg["delay_node"], value: Float32
) -> MaResult:
    return MaResult(lib.call["ma_shim_delay_node_set_decay", Int32](n.raw, value))


def delay_node_get_decay(
    lib: MaLib, n: HandleArg["delay_node"]
) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_delay_node_get_decay", Int32](
            n.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFloat(code, holder[0])


# ================= ma_splitter_node =================


def splitter_node_alloc(lib: MaLib) -> Optional[Handle["splitter_node"]]:
    return live["splitter_node"](lib.call[
        "ma_shim_splitter_node_alloc", COpaquePtr
    ]())


def splitter_node_free(lib: MaLib, n: HandleArg["splitter_node"]):
    lib.call["ma_shim_splitter_node_free", NoneType](n.raw)


def splitter_node_init(
    lib: MaLib,
    n: HandleArg["splitter_node"],
    g: HandleArg["node_graph"],
    channels: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_splitter_node_init", Int32](n.raw, g.raw, channels)
    )


def splitter_node_uninit(lib: MaLib, n: HandleArg["splitter_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_splitter_node_uninit", Int32](n.raw))


def splitter_node_attach_to_endpoint(
    lib: MaLib,
    n: HandleArg["splitter_node"],
    output_bus: UInt32,
    g: HandleArg["node_graph"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_splitter_node_attach_to_endpoint", Int32](
            n.raw, output_bus, g.raw
        )
    )


# ================= borrowed views of an engine's graph =================


def node_graph_borrow_engine(
    lib: MaLib,
    g: HandleArg["node_graph"],
    engine: HandleArg["engine"],
) -> MaResult:
    """Make `g` a non-owning view of the engine's node graph (get_node_graph)."""
    return MaResult(
        lib.call["ma_shim_node_graph_borrow_engine", Int32](g.raw, engine.raw)
    )


def node_borrow_engine_endpoint(
    lib: MaLib,
    n: HandleArg["node"],
    engine: HandleArg["engine"],
) -> MaResult:
    """Make `n` a non-owning view of the engine's endpoint node (get_endpoint)."""
    return MaResult(
        lib.call["ma_shim_node_borrow_engine_endpoint", Int32](n.raw, engine.raw)
    )


def node_is_graph_endpoint(
    lib: MaLib,
    n: HandleArg["node"],
    g: HandleArg["node_graph"],
) -> MaBool:
    """get_endpoint, asked as an identity question Mojo can hold."""
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_node_is_graph_endpoint", Int32](
            n.raw, g.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaBool(code, holder[0] != Int32(0))


# ================= ma_engine_node (group flavour) =================


def engine_node_alloc(lib: MaLib) -> Optional[Handle["engine_node"]]:
    return live["engine_node"](lib.call[
        "ma_shim_engine_node_alloc", COpaquePtr
    ]())


def engine_node_free(lib: MaLib, n: HandleArg["engine_node"]):
    lib.call["ma_shim_engine_node_free", NoneType](n.raw)


def engine_node_get_heap_size(
    lib: MaLib,
    engine: HandleArg["engine"],
    flags: UInt32,
    channels_in: UInt32,
    channels_out: UInt32,
    volume_smooth_time: UInt32,
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_engine_node_get_heap_size", Int32](
            engine.raw,
            flags,
            channels_in,
            channels_out,
            volume_smooth_time,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def engine_node_init(
    lib: MaLib,
    n: HandleArg["engine_node"],
    engine: HandleArg["engine"],
    flags: UInt32,
    channels_in: UInt32,
    channels_out: UInt32,
    volume_smooth_time: UInt32,
    pinned_listener_index: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_engine_node_init", Int32](
            n.raw,
            engine.raw,
            flags,
            channels_in,
            channels_out,
            volume_smooth_time,
            pinned_listener_index,
        )
    )


def engine_node_init_preallocated(
    lib: MaLib,
    n: HandleArg["engine_node"],
    engine: HandleArg["engine"],
    flags: UInt32,
    channels_in: UInt32,
    channels_out: UInt32,
    volume_smooth_time: UInt32,
    pinned_listener_index: UInt32,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_engine_node_init_preallocated", Int32](
            n.raw,
            engine.raw,
            flags,
            channels_in,
            channels_out,
            volume_smooth_time,
            pinned_listener_index,
        )
    )


def engine_node_uninit(lib: MaLib, n: HandleArg["engine_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_node_uninit", Int32](n.raw))
