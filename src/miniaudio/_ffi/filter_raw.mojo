"""Binding layer: raw 1:1 wrappers over the filter shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or Ma* out-param pairs. No lifecycle / error policy; that lives in filter.mojo.

Every filter in miniaudio's biquad-derived family has the same lifecycle and
differs only in what its config takes, so these wrappers are uniform by
construction: alloc / free, get_heap_size, init, init_preallocated, reinit,
uninit, process, get_latency, and clear_cache where miniaudio has one.

Covered here: ma_biquad, the first- and second-order blocks ma_lpf1 / ma_lpf2 /
ma_hpf1 / ma_hpf2, the compound ma_lpf / ma_hpf, and the three node-graph
variants, which take an engine handle to find the graph they attach to.

Frames are f32 here, matching the format the tests use; the shim takes a
ma_format code and is format-agnostic.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._ffi.device_raw import MaUInt

# ---- ma_biquad — raw biquad, configured by its six coefficients ----


def biquad_alloc(lib: MaLib) -> Optional[Handle["biquad"]]:
    return live["biquad"](lib.call["ma_shim_biquad_alloc", COpaquePtr]())


def biquad_free(lib: MaLib, f: HandleArg["biquad"]):
    lib.call["ma_shim_biquad_free", NoneType](f.raw)


def biquad_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    b0: Float64,
    b1: Float64,
    b2: Float64,
    a0: Float64,
    a1: Float64,
    a2: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_biquad_get_heap_size", Int32](
            Int32(format), channels, b0, b1, b2, a0, a1, a2, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def biquad_init(
    lib: MaLib,
    f: HandleArg["biquad"],
    format: Int,
    channels: UInt32,
    b0: Float64,
    b1: Float64,
    b2: Float64,
    a0: Float64,
    a1: Float64,
    a2: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_biquad_init", Int32](f.raw, Int32(format), channels, b0, b1, b2, a0, a1, a2))


def biquad_init_preallocated(
    lib: MaLib,
    f: HandleArg["biquad"],
    format: Int,
    channels: UInt32,
    b0: Float64,
    b1: Float64,
    b2: Float64,
    a0: Float64,
    a1: Float64,
    a2: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_biquad_init_preallocated", Int32](f.raw, Int32(format), channels, b0, b1, b2, a0, a1, a2)
    )


def biquad_reinit(
    lib: MaLib,
    f: HandleArg["biquad"],
    format: Int,
    channels: UInt32,
    b0: Float64,
    b1: Float64,
    b2: Float64,
    a0: Float64,
    a1: Float64,
    a2: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_biquad_reinit", Int32](f.raw, Int32(format), channels, b0, b1, b2, a0, a1, a2))


def biquad_uninit(lib: MaLib, f: HandleArg["biquad"]) -> MaResult:
    return MaResult(lib.call["ma_shim_biquad_uninit", Int32](f.raw))


def biquad_process(
    lib: MaLib,
    f: HandleArg["biquad"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_biquad_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def biquad_get_latency(lib: MaLib, f: HandleArg["biquad"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_biquad_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])


def biquad_clear_cache(lib: MaLib, f: HandleArg["biquad"]) -> MaResult:
    """Drop the filter memory, leaving the tuning in place."""
    return MaResult(lib.call["ma_shim_biquad_clear_cache", Int32](f.raw))

# ---- ma_lpf1 — first-order low-pass building block ----


def lpf1_alloc(lib: MaLib) -> Optional[Handle["lpf1"]]:
    return live["lpf1"](lib.call["ma_shim_lpf1_alloc", COpaquePtr]())


def lpf1_free(lib: MaLib, f: HandleArg["lpf1"]):
    lib.call["ma_shim_lpf1_free", NoneType](f.raw)


def lpf1_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf1_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def lpf1_init(
    lib: MaLib,
    f: HandleArg["lpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf1_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff))


def lpf1_init_preallocated(
    lib: MaLib,
    f: HandleArg["lpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_lpf1_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff)
    )


def lpf1_reinit(
    lib: MaLib,
    f: HandleArg["lpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_lpf1_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff))


def lpf1_uninit(lib: MaLib, f: HandleArg["lpf1"]) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf1_uninit", Int32](f.raw))


def lpf1_process(
    lib: MaLib,
    f: HandleArg["lpf1"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_lpf1_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def lpf1_get_latency(lib: MaLib, f: HandleArg["lpf1"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf1_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])


def lpf1_clear_cache(lib: MaLib, f: HandleArg["lpf1"]) -> MaResult:
    """Drop the filter memory, leaving the tuning in place."""
    return MaResult(lib.call["ma_shim_lpf1_clear_cache", Int32](f.raw))

# ---- ma_hpf1 — first-order high-pass building block ----


def hpf1_alloc(lib: MaLib) -> Optional[Handle["hpf1"]]:
    return live["hpf1"](lib.call["ma_shim_hpf1_alloc", COpaquePtr]())


def hpf1_free(lib: MaLib, f: HandleArg["hpf1"]):
    lib.call["ma_shim_hpf1_free", NoneType](f.raw)


def hpf1_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf1_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def hpf1_init(
    lib: MaLib,
    f: HandleArg["hpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf1_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff))


def hpf1_init_preallocated(
    lib: MaLib,
    f: HandleArg["hpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_hpf1_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff)
    )


def hpf1_reinit(
    lib: MaLib,
    f: HandleArg["hpf1"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_hpf1_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff))


def hpf1_uninit(lib: MaLib, f: HandleArg["hpf1"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf1_uninit", Int32](f.raw))


def hpf1_process(
    lib: MaLib,
    f: HandleArg["hpf1"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_hpf1_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def hpf1_get_latency(lib: MaLib, f: HandleArg["hpf1"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf1_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_lpf2 — second-order low-pass building block ----


def lpf2_alloc(lib: MaLib) -> Optional[Handle["lpf2"]]:
    return live["lpf2"](lib.call["ma_shim_lpf2_alloc", COpaquePtr]())


def lpf2_free(lib: MaLib, f: HandleArg["lpf2"]):
    lib.call["ma_shim_lpf2_free", NoneType](f.raw)


def lpf2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, q, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def lpf2_init(
    lib: MaLib,
    f: HandleArg["lpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf2_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def lpf2_init_preallocated(
    lib: MaLib,
    f: HandleArg["lpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_lpf2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q)
    )


def lpf2_reinit(
    lib: MaLib,
    f: HandleArg["lpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_lpf2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def lpf2_uninit(lib: MaLib, f: HandleArg["lpf2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf2_uninit", Int32](f.raw))


def lpf2_process(
    lib: MaLib,
    f: HandleArg["lpf2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_lpf2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def lpf2_get_latency(lib: MaLib, f: HandleArg["lpf2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])


def lpf2_clear_cache(lib: MaLib, f: HandleArg["lpf2"]) -> MaResult:
    """Drop the filter memory, leaving the tuning in place."""
    return MaResult(lib.call["ma_shim_lpf2_clear_cache", Int32](f.raw))

# ---- ma_hpf2 — second-order high-pass building block ----


def hpf2_alloc(lib: MaLib) -> Optional[Handle["hpf2"]]:
    return live["hpf2"](lib.call["ma_shim_hpf2_alloc", COpaquePtr]())


def hpf2_free(lib: MaLib, f: HandleArg["hpf2"]):
    lib.call["ma_shim_hpf2_free", NoneType](f.raw)


def hpf2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, q, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def hpf2_init(
    lib: MaLib,
    f: HandleArg["hpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf2_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def hpf2_init_preallocated(
    lib: MaLib,
    f: HandleArg["hpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_hpf2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q)
    )


def hpf2_reinit(
    lib: MaLib,
    f: HandleArg["hpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_hpf2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def hpf2_uninit(lib: MaLib, f: HandleArg["hpf2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf2_uninit", Int32](f.raw))


def hpf2_process(
    lib: MaLib,
    f: HandleArg["hpf2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_hpf2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def hpf2_get_latency(lib: MaLib, f: HandleArg["hpf2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_lpf — compound low-pass: first- and second-order blocks stacked to `order` ----


def lpf_alloc(lib: MaLib) -> Optional[Handle["lpf"]]:
    return live["lpf"](lib.call["ma_shim_lpf_alloc", COpaquePtr]())


def lpf_free(lib: MaLib, f: HandleArg["lpf"]):
    lib.call["ma_shim_lpf_free", NoneType](f.raw)


def lpf_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, order, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def lpf_init(
    lib: MaLib,
    f: HandleArg["lpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def lpf_init_preallocated(
    lib: MaLib,
    f: HandleArg["lpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_lpf_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order)
    )


def lpf_reinit(
    lib: MaLib,
    f: HandleArg["lpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_lpf_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def lpf_uninit(lib: MaLib, f: HandleArg["lpf"]) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf_uninit", Int32](f.raw))


def lpf_process(
    lib: MaLib,
    f: HandleArg["lpf"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_lpf_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def lpf_get_latency(lib: MaLib, f: HandleArg["lpf"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_lpf_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])


def lpf_clear_cache(lib: MaLib, f: HandleArg["lpf"]) -> MaResult:
    """Drop the filter memory, leaving the tuning in place."""
    return MaResult(lib.call["ma_shim_lpf_clear_cache", Int32](f.raw))

# ---- ma_hpf — compound high-pass: first- and second-order blocks stacked to `order` ----


def hpf_alloc(lib: MaLib) -> Optional[Handle["hpf"]]:
    return live["hpf"](lib.call["ma_shim_hpf_alloc", COpaquePtr]())


def hpf_free(lib: MaLib, f: HandleArg["hpf"]):
    lib.call["ma_shim_hpf_free", NoneType](f.raw)


def hpf_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, order, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def hpf_init(
    lib: MaLib,
    f: HandleArg["hpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def hpf_init_preallocated(
    lib: MaLib,
    f: HandleArg["hpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_hpf_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order)
    )


def hpf_reinit(
    lib: MaLib,
    f: HandleArg["hpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_hpf_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def hpf_uninit(lib: MaLib, f: HandleArg["hpf"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf_uninit", Int32](f.raw))


def hpf_process(
    lib: MaLib,
    f: HandleArg["hpf"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_hpf_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def hpf_get_latency(lib: MaLib, f: HandleArg["hpf"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_hpf_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_biquad_node — biquad as a node-graph node ----


def biquad_node_alloc(lib: MaLib) -> Optional[Handle["biquad_node"]]:
    return live["biquad_node"](lib.call["ma_shim_biquad_node_alloc", COpaquePtr]())


def biquad_node_free(lib: MaLib, n: HandleArg["biquad_node"]):
    lib.call["ma_shim_biquad_node_free", NoneType](n.raw)


def biquad_node_init(
    lib: MaLib,
    n: HandleArg["biquad_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    b0: Float32,
    b1: Float32,
    b2: Float32,
    a0: Float32,
    a1: Float32,
    a2: Float32,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_biquad_node_init", Int32](n.raw, engine.raw, channels, b0, b1, b2, a0, a1, a2))


def biquad_node_reinit(
    lib: MaLib,
    n: HandleArg["biquad_node"],
    format: Int,
    channels: UInt32,
    b0: Float64,
    b1: Float64,
    b2: Float64,
    a0: Float64,
    a1: Float64,
    a2: Float64,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_biquad_node_reinit", Int32](n.raw, Int32(format), channels, b0, b1, b2, a0, a1, a2))


def biquad_node_uninit(lib: MaLib, n: HandleArg["biquad_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_biquad_node_uninit", Int32](n.raw))

# ---- ma_lpf_node — compound low-pass as a node-graph node ----


def lpf_node_alloc(lib: MaLib) -> Optional[Handle["lpf_node"]]:
    return live["lpf_node"](lib.call["ma_shim_lpf_node_alloc", COpaquePtr]())


def lpf_node_free(lib: MaLib, n: HandleArg["lpf_node"]):
    lib.call["ma_shim_lpf_node_free", NoneType](n.raw)


def lpf_node_init(
    lib: MaLib,
    n: HandleArg["lpf_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_lpf_node_init", Int32](n.raw, engine.raw, channels, sample_rate, cutoff, order))


def lpf_node_reinit(
    lib: MaLib,
    n: HandleArg["lpf_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_lpf_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, cutoff, order))


def lpf_node_uninit(lib: MaLib, n: HandleArg["lpf_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_lpf_node_uninit", Int32](n.raw))

# ---- ma_hpf_node — compound high-pass as a node-graph node ----


def hpf_node_alloc(lib: MaLib) -> Optional[Handle["hpf_node"]]:
    return live["hpf_node"](lib.call["ma_shim_hpf_node_alloc", COpaquePtr]())


def hpf_node_free(lib: MaLib, n: HandleArg["hpf_node"]):
    lib.call["ma_shim_hpf_node_free", NoneType](n.raw)


def hpf_node_init(
    lib: MaLib,
    n: HandleArg["hpf_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_hpf_node_init", Int32](n.raw, engine.raw, channels, sample_rate, cutoff, order))


def hpf_node_reinit(
    lib: MaLib,
    n: HandleArg["hpf_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_hpf_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, cutoff, order))


def hpf_node_uninit(lib: MaLib, n: HandleArg["hpf_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hpf_node_uninit", Int32](n.raw))

# ---- ma_bpf2 — second-order band-pass building block ----


def bpf2_alloc(lib: MaLib) -> Optional[Handle["bpf2"]]:
    return live["bpf2"](lib.call["ma_shim_bpf2_alloc", COpaquePtr]())


def bpf2_free(lib: MaLib, f: HandleArg["bpf2"]):
    lib.call["ma_shim_bpf2_free", NoneType](f.raw)


def bpf2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_bpf2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, q, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def bpf2_init(
    lib: MaLib,
    f: HandleArg["bpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_bpf2_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def bpf2_init_preallocated(
    lib: MaLib,
    f: HandleArg["bpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_bpf2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q)
    )


def bpf2_reinit(
    lib: MaLib,
    f: HandleArg["bpf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    q: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_bpf2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, q))


def bpf2_uninit(lib: MaLib, f: HandleArg["bpf2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_bpf2_uninit", Int32](f.raw))


def bpf2_process(
    lib: MaLib,
    f: HandleArg["bpf2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_bpf2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def bpf2_get_latency(lib: MaLib, f: HandleArg["bpf2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_bpf2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_bpf — compound band-pass, stacked to `order` ----


def bpf_alloc(lib: MaLib) -> Optional[Handle["bpf"]]:
    return live["bpf"](lib.call["ma_shim_bpf_alloc", COpaquePtr]())


def bpf_free(lib: MaLib, f: HandleArg["bpf"]):
    lib.call["ma_shim_bpf_free", NoneType](f.raw)


def bpf_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_bpf_get_heap_size", Int32](
            Int32(format), channels, sample_rate, cutoff, order, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def bpf_init(
    lib: MaLib,
    f: HandleArg["bpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    return MaResult(lib.call["ma_shim_bpf_init", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def bpf_init_preallocated(
    lib: MaLib,
    f: HandleArg["bpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_bpf_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order)
    )


def bpf_reinit(
    lib: MaLib,
    f: HandleArg["bpf"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_bpf_reinit", Int32](f.raw, Int32(format), channels, sample_rate, cutoff, order))


def bpf_uninit(lib: MaLib, f: HandleArg["bpf"]) -> MaResult:
    return MaResult(lib.call["ma_shim_bpf_uninit", Int32](f.raw))


def bpf_process(
    lib: MaLib,
    f: HandleArg["bpf"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_bpf_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def bpf_get_latency(lib: MaLib, f: HandleArg["bpf"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_bpf_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_notch2 — second-order notch at `frequency` ----


def notch2_alloc(lib: MaLib) -> Optional[Handle["notch2"]]:
    return live["notch2"](lib.call["ma_shim_notch2_alloc", COpaquePtr]())


def notch2_free(lib: MaLib, f: HandleArg["notch2"]):
    lib.call["ma_shim_notch2_free", NoneType](f.raw)


def notch2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_notch2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, q, frequency, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def notch2_init(
    lib: MaLib,
    f: HandleArg["notch2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_notch2_init", Int32](f.raw, Int32(format), channels, sample_rate, q, frequency))


def notch2_init_preallocated(
    lib: MaLib,
    f: HandleArg["notch2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_notch2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, q, frequency)
    )


def notch2_reinit(
    lib: MaLib,
    f: HandleArg["notch2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_notch2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, q, frequency))


def notch2_uninit(lib: MaLib, f: HandleArg["notch2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_notch2_uninit", Int32](f.raw))


def notch2_process(
    lib: MaLib,
    f: HandleArg["notch2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_notch2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def notch2_get_latency(lib: MaLib, f: HandleArg["notch2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_notch2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_peak2 — peaking eq band: `gain_db` at `frequency` ----


def peak2_alloc(lib: MaLib) -> Optional[Handle["peak2"]]:
    return live["peak2"](lib.call["ma_shim_peak2_alloc", COpaquePtr]())


def peak2_free(lib: MaLib, f: HandleArg["peak2"]):
    lib.call["ma_shim_peak2_free", NoneType](f.raw)


def peak2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_peak2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, gain_db, q, frequency, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def peak2_init(
    lib: MaLib,
    f: HandleArg["peak2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_peak2_init", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, q, frequency))


def peak2_init_preallocated(
    lib: MaLib,
    f: HandleArg["peak2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_peak2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, q, frequency)
    )


def peak2_reinit(
    lib: MaLib,
    f: HandleArg["peak2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_peak2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, q, frequency))


def peak2_uninit(lib: MaLib, f: HandleArg["peak2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_peak2_uninit", Int32](f.raw))


def peak2_process(
    lib: MaLib,
    f: HandleArg["peak2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_peak2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def peak2_get_latency(lib: MaLib, f: HandleArg["peak2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_peak2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_loshelf2 — low shelf: `gain_db` below `frequency` ----


def loshelf2_alloc(lib: MaLib) -> Optional[Handle["loshelf2"]]:
    return live["loshelf2"](lib.call["ma_shim_loshelf2_alloc", COpaquePtr]())


def loshelf2_free(lib: MaLib, f: HandleArg["loshelf2"]):
    lib.call["ma_shim_loshelf2_free", NoneType](f.raw)


def loshelf2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_loshelf2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def loshelf2_init(
    lib: MaLib,
    f: HandleArg["loshelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_loshelf2_init", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def loshelf2_init_preallocated(
    lib: MaLib,
    f: HandleArg["loshelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_loshelf2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency)
    )


def loshelf2_reinit(
    lib: MaLib,
    f: HandleArg["loshelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_loshelf2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def loshelf2_uninit(lib: MaLib, f: HandleArg["loshelf2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_loshelf2_uninit", Int32](f.raw))


def loshelf2_process(
    lib: MaLib,
    f: HandleArg["loshelf2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_loshelf2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def loshelf2_get_latency(lib: MaLib, f: HandleArg["loshelf2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_loshelf2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_hishelf2 — high shelf: `gain_db` above `frequency` ----


def hishelf2_alloc(lib: MaLib) -> Optional[Handle["hishelf2"]]:
    return live["hishelf2"](lib.call["ma_shim_hishelf2_alloc", COpaquePtr]())


def hishelf2_free(lib: MaLib, f: HandleArg["hishelf2"]):
    lib.call["ma_shim_hishelf2_free", NoneType](f.raw)


def hishelf2_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaCount:
    """Working-heap size for this configuration, without building the filter."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_hishelf2_get_heap_size", Int32](
            Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def hishelf2_init(
    lib: MaLib,
    f: HandleArg["hishelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(lib.call["ma_shim_hishelf2_init", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def hishelf2_init_preallocated(
    lib: MaLib,
    f: HandleArg["hishelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_hishelf2_init_preallocated", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency)
    )


def hishelf2_reinit(
    lib: MaLib,
    f: HandleArg["hishelf2"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune in place, keeping the filter's running state."""
    return MaResult(lib.call["ma_shim_hishelf2_reinit", Int32](f.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def hishelf2_uninit(lib: MaLib, f: HandleArg["hishelf2"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hishelf2_uninit", Int32](f.raw))


def hishelf2_process(
    lib: MaLib,
    f: HandleArg["hishelf2"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Filters frame_count frames out-of-place; the frame count is unchanged."""
    return MaResult(
        lib.call["ma_shim_hishelf2_process", Int32](
            f.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def hishelf2_get_latency(lib: MaLib, f: HandleArg["hishelf2"]) -> MaUInt:
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_hishelf2_get_latency", Int32](f.raw, nullable(holder.unsafe_ptr()))
    )
    return MaUInt(code, holder[0])

# ---- ma_bpf_node — compound band-pass as a node-graph node ----


def bpf_node_alloc(lib: MaLib) -> Optional[Handle["bpf_node"]]:
    return live["bpf_node"](lib.call["ma_shim_bpf_node_alloc", COpaquePtr]())


def bpf_node_free(lib: MaLib, n: HandleArg["bpf_node"]):
    lib.call["ma_shim_bpf_node_free", NoneType](n.raw)


def bpf_node_init(
    lib: MaLib,
    n: HandleArg["bpf_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_bpf_node_init", Int32](n.raw, engine.raw, channels, sample_rate, cutoff, order))


def bpf_node_reinit(
    lib: MaLib,
    n: HandleArg["bpf_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    cutoff: Float64,
    order: UInt32,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_bpf_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, cutoff, order))


def bpf_node_uninit(lib: MaLib, n: HandleArg["bpf_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_bpf_node_uninit", Int32](n.raw))

# ---- ma_notch_node — notch as a node-graph node ----


def notch_node_alloc(lib: MaLib) -> Optional[Handle["notch_node"]]:
    return live["notch_node"](lib.call["ma_shim_notch_node_alloc", COpaquePtr]())


def notch_node_free(lib: MaLib, n: HandleArg["notch_node"]):
    lib.call["ma_shim_notch_node_free", NoneType](n.raw)


def notch_node_init(
    lib: MaLib,
    n: HandleArg["notch_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_notch_node_init", Int32](n.raw, engine.raw, channels, sample_rate, q, frequency))


def notch_node_reinit(
    lib: MaLib,
    n: HandleArg["notch_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_notch_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, q, frequency))


def notch_node_uninit(lib: MaLib, n: HandleArg["notch_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_notch_node_uninit", Int32](n.raw))

# ---- ma_peak_node — peaking eq band as a node-graph node ----


def peak_node_alloc(lib: MaLib) -> Optional[Handle["peak_node"]]:
    return live["peak_node"](lib.call["ma_shim_peak_node_alloc", COpaquePtr]())


def peak_node_free(lib: MaLib, n: HandleArg["peak_node"]):
    lib.call["ma_shim_peak_node_free", NoneType](n.raw)


def peak_node_init(
    lib: MaLib,
    n: HandleArg["peak_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_peak_node_init", Int32](n.raw, engine.raw, channels, sample_rate, gain_db, q, frequency))


def peak_node_reinit(
    lib: MaLib,
    n: HandleArg["peak_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_peak_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, gain_db, q, frequency))


def peak_node_uninit(lib: MaLib, n: HandleArg["peak_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_peak_node_uninit", Int32](n.raw))

# ---- ma_loshelf_node — low shelf as a node-graph node — note it is tuned by q where the standalone filter takes a shelf slope ----


def loshelf_node_alloc(lib: MaLib) -> Optional[Handle["loshelf_node"]]:
    return live["loshelf_node"](lib.call["ma_shim_loshelf_node_alloc", COpaquePtr]())


def loshelf_node_free(lib: MaLib, n: HandleArg["loshelf_node"]):
    lib.call["ma_shim_loshelf_node_free", NoneType](n.raw)


def loshelf_node_init(
    lib: MaLib,
    n: HandleArg["loshelf_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_loshelf_node_init", Int32](n.raw, engine.raw, channels, sample_rate, gain_db, q, frequency))


def loshelf_node_reinit(
    lib: MaLib,
    n: HandleArg["loshelf_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_loshelf_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def loshelf_node_uninit(lib: MaLib, n: HandleArg["loshelf_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_loshelf_node_uninit", Int32](n.raw))

# ---- ma_hishelf_node — high shelf as a node-graph node — note it is tuned by q where the standalone filter takes a shelf slope ----


def hishelf_node_alloc(lib: MaLib) -> Optional[Handle["hishelf_node"]]:
    return live["hishelf_node"](lib.call["ma_shim_hishelf_node_alloc", COpaquePtr]())


def hishelf_node_free(lib: MaLib, n: HandleArg["hishelf_node"]):
    lib.call["ma_shim_hishelf_node_free", NoneType](n.raw)


def hishelf_node_init(
    lib: MaLib,
    n: HandleArg["hishelf_node"],
    engine: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    q: Float64,
    frequency: Float64,
) -> MaResult:
    """Attaches the node to the graph belonging to `engine`."""
    return MaResult(lib.call["ma_shim_hishelf_node_init", Int32](n.raw, engine.raw, channels, sample_rate, gain_db, q, frequency))


def hishelf_node_reinit(
    lib: MaLib,
    n: HandleArg["hishelf_node"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    gain_db: Float64,
    shelf_slope: Float64,
    frequency: Float64,
) -> MaResult:
    """Retune the node's filter in place, keeping it attached."""
    return MaResult(lib.call["ma_shim_hishelf_node_reinit", Int32](n.raw, Int32(format), channels, sample_rate, gain_db, shelf_slope, frequency))


def hishelf_node_uninit(lib: MaLib, n: HandleArg["hishelf_node"]) -> MaResult:
    return MaResult(lib.call["ma_shim_hishelf_node_uninit", Int32](n.raw))
