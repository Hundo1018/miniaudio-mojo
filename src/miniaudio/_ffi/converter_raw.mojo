"""Binding layer: raw 1:1 wrappers over the converter shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or Ma* out-param pairs. No lifecycle / error policy; that lives in
converter.mojo.

Three families share this module because they share a shape — `ma_resampler`
(rate), `ma_channel_converter` (channel count / map) and `ma_data_converter`
(all of it in one pipeline). Each has an `init` path where miniaudio owns its
working heap and an `init_preallocated` path where the shim owns it.

`process` passes the input and output frame counts by reference on the
resampler and the data converter: they go in as requests and come back as the
amounts actually consumed and produced. The channel converter converts a fixed
frame count instead.

Frames are f32 here, matching the format the tests use; the shim takes a
ma_format code and is format-agnostic.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount


@fieldwise_init
struct MaProcess(Copyable, Movable):
    """Raw (result_code, frames consumed, frames produced) triple for process."""

    var result: MaResult
    var frames_in: UInt64
    var frames_out: UInt64


@fieldwise_init
struct MaChannelMap(Movable):
    """Raw (result_code, channel map) pair for the channel-map getters."""

    var result: MaResult
    var value: List[UInt8]


# ================= ma_resampler =================


def resampler_alloc(lib: MaLib) -> Optional[Handle["resampler"]]:
    return live["resampler"](lib.call[
        "ma_shim_resampler_alloc", COpaquePtr
    ]())


def resampler_free(lib: MaLib, rs: HandleArg["resampler"]):
    lib.call["ma_shim_resampler_free", NoneType](rs.raw)


def resampler_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
    algorithm: Int,
) -> MaCount:
    """Working-heap size for this configuration, without initialising anything."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_resampler_get_heap_size", Int32](
            Int32(format),
            channels,
            sample_rate_in,
            sample_rate_out,
            Int32(algorithm),
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def resampler_init(
    lib: MaLib,
    rs: HandleArg["resampler"],
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
    algorithm: Int,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_resampler_init", Int32](
            rs.raw,
            Int32(format),
            channels,
            sample_rate_in,
            sample_rate_out,
            Int32(algorithm),
        )
    )


def resampler_init_preallocated(
    lib: MaLib,
    rs: HandleArg["resampler"],
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
    algorithm: Int,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_resampler_init_preallocated", Int32](
            rs.raw,
            Int32(format),
            channels,
            sample_rate_in,
            sample_rate_out,
            Int32(algorithm),
        )
    )


def resampler_uninit(lib: MaLib, rs: HandleArg["resampler"]) -> MaResult:
    return MaResult(lib.call["ma_shim_resampler_uninit", Int32](rs.raw))


def resampler_process(
    lib: MaLib,
    rs: HandleArg["resampler"],
    src: List[Float32],
    frame_count_in: UInt64,
    mut dst: List[Float32],
    frame_count_out: UInt64,
) -> MaProcess:
    """Converts up to frame_count_in frames into at most frame_count_out frames."""
    var in_holder = [frame_count_in]
    var out_holder = [frame_count_out]
    var code = MaResult(
        lib.call["ma_shim_resampler_process", Int32](
            rs.raw,
            nullable(src.unsafe_ptr()),
            nullable(in_holder.unsafe_ptr()),
            nullable(dst.unsafe_ptr()),
            nullable(out_holder.unsafe_ptr()),
        )
    )
    return MaProcess(code, in_holder[0], out_holder[0])


def resampler_set_rate(
    lib: MaLib,
    rs: HandleArg["resampler"],
    rate_in: UInt32,
    rate_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_resampler_set_rate", Int32](rs.raw, rate_in, rate_out)
    )


def resampler_set_rate_ratio(
    lib: MaLib, rs: HandleArg["resampler"], ratio: Float32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_resampler_set_rate_ratio", Int32](rs.raw, ratio)
    )


def resampler_get_input_latency(
    lib: MaLib, rs: HandleArg["resampler"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_resampler_get_input_latency", Int32](
            rs.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def resampler_get_output_latency(
    lib: MaLib, rs: HandleArg["resampler"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_resampler_get_output_latency", Int32](
            rs.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def resampler_get_required_input_frame_count(
    lib: MaLib, rs: HandleArg["resampler"], output_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_resampler_get_required_input_frame_count", Int32](
            rs.raw, output_frame_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def resampler_get_expected_output_frame_count(
    lib: MaLib, rs: HandleArg["resampler"], input_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_resampler_get_expected_output_frame_count", Int32](
            rs.raw, input_frame_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def resampler_reset(lib: MaLib, rs: HandleArg["resampler"]) -> MaResult:
    return MaResult(lib.call["ma_shim_resampler_reset", Int32](rs.raw))


# ================= ma_channel_converter =================


def channel_converter_alloc(lib: MaLib) -> Optional[Handle["channel_converter"]]:
    return live["channel_converter"](lib.call[
        "ma_shim_channel_converter_alloc", COpaquePtr
    ]())


def channel_converter_free(lib: MaLib, cc: HandleArg["channel_converter"]):
    lib.call["ma_shim_channel_converter_free", NoneType](cc.raw)


def channel_converter_get_heap_size(
    lib: MaLib,
    format: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    mix_mode: Int,
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_channel_converter_get_heap_size", Int32](
            Int32(format), channels_in, channels_out, Int32(mix_mode),
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def channel_converter_init(
    lib: MaLib,
    cc: HandleArg["channel_converter"],
    format: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    mix_mode: Int,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_channel_converter_init", Int32](
            cc.raw, Int32(format), channels_in, channels_out, Int32(mix_mode)
        )
    )


def channel_converter_init_preallocated(
    lib: MaLib,
    cc: HandleArg["channel_converter"],
    format: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    mix_mode: Int,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_channel_converter_init_preallocated", Int32](
            cc.raw, Int32(format), channels_in, channels_out, Int32(mix_mode)
        )
    )


def channel_converter_uninit(
    lib: MaLib, cc: HandleArg["channel_converter"]
) -> MaResult:
    return MaResult(lib.call["ma_shim_channel_converter_uninit", Int32](cc.raw))


def channel_converter_process(
    lib: MaLib,
    cc: HandleArg["channel_converter"],
    mut dst: List[Float32],
    src: List[Float32],
    frame_count: UInt64,
) -> MaResult:
    """Converts exactly frame_count frames; the frame rate is unchanged."""
    return MaResult(
        lib.call["ma_shim_channel_converter_process", Int32](
            cc.raw, nullable(dst.unsafe_ptr()), nullable(src.unsafe_ptr()), frame_count
        )
    )


def channel_converter_get_input_channel_map(
    lib: MaLib, cc: HandleArg["channel_converter"], capacity: UInt32
) -> MaChannelMap:
    var buf = List[UInt8](capacity=Int(capacity))
    buf.resize(Int(capacity), UInt8(0))
    var code = MaResult(
        lib.call["ma_shim_channel_converter_get_input_channel_map", Int32](
            cc.raw, nullable(buf.unsafe_ptr()), capacity
        )
    )
    return MaChannelMap(code, buf^)


def channel_converter_get_output_channel_map(
    lib: MaLib, cc: HandleArg["channel_converter"], capacity: UInt32
) -> MaChannelMap:
    var buf = List[UInt8](capacity=Int(capacity))
    buf.resize(Int(capacity), UInt8(0))
    var code = MaResult(
        lib.call["ma_shim_channel_converter_get_output_channel_map", Int32](
            cc.raw, nullable(buf.unsafe_ptr()), capacity
        )
    )
    return MaChannelMap(code, buf^)


# ================= ma_data_converter =================


def data_converter_alloc(lib: MaLib) -> Optional[Handle["data_converter"]]:
    return live["data_converter"](lib.call[
        "ma_shim_data_converter_alloc", COpaquePtr
    ]())


def data_converter_free(lib: MaLib, dc: HandleArg["data_converter"]):
    lib.call["ma_shim_data_converter_free", NoneType](dc.raw)


def data_converter_get_heap_size(
    lib: MaLib,
    format_in: Int,
    format_out: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_converter_get_heap_size", Int32](
            Int32(format_in),
            Int32(format_out),
            channels_in,
            channels_out,
            sample_rate_in,
            sample_rate_out,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def data_converter_init(
    lib: MaLib,
    dc: HandleArg["data_converter"],
    format_in: Int,
    format_out: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_converter_init", Int32](
            dc.raw,
            Int32(format_in),
            Int32(format_out),
            channels_in,
            channels_out,
            sample_rate_in,
            sample_rate_out,
        )
    )


def data_converter_init_default(
    lib: MaLib,
    dc: HandleArg["data_converter"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    """Init from miniaudio's default config with only the pass-through shape set."""
    return MaResult(
        lib.call["ma_shim_data_converter_init_default", Int32](
            dc.raw, Int32(format), channels, sample_rate
        )
    )


def data_converter_init_preallocated(
    lib: MaLib,
    dc: HandleArg["data_converter"],
    format_in: Int,
    format_out: Int,
    channels_in: UInt32,
    channels_out: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_converter_init_preallocated", Int32](
            dc.raw,
            Int32(format_in),
            Int32(format_out),
            channels_in,
            channels_out,
            sample_rate_in,
            sample_rate_out,
        )
    )


def data_converter_uninit(lib: MaLib, dc: HandleArg["data_converter"]) -> MaResult:
    return MaResult(lib.call["ma_shim_data_converter_uninit", Int32](dc.raw))


def data_converter_process(
    lib: MaLib,
    dc: HandleArg["data_converter"],
    src: List[Float32],
    frame_count_in: UInt64,
    mut dst: List[Float32],
    frame_count_out: UInt64,
) -> MaProcess:
    var in_holder = [frame_count_in]
    var out_holder = [frame_count_out]
    var code = MaResult(
        lib.call["ma_shim_data_converter_process", Int32](
            dc.raw,
            nullable(src.unsafe_ptr()),
            nullable(in_holder.unsafe_ptr()),
            nullable(dst.unsafe_ptr()),
            nullable(out_holder.unsafe_ptr()),
        )
    )
    return MaProcess(code, in_holder[0], out_holder[0])


def data_converter_set_rate(
    lib: MaLib,
    dc: HandleArg["data_converter"],
    rate_in: UInt32,
    rate_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_converter_set_rate", Int32](
            dc.raw, rate_in, rate_out
        )
    )


def data_converter_set_rate_ratio(
    lib: MaLib, dc: HandleArg["data_converter"], ratio: Float32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_converter_set_rate_ratio", Int32](dc.raw, ratio)
    )


def data_converter_get_input_latency(
    lib: MaLib, dc: HandleArg["data_converter"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_converter_get_input_latency", Int32](
            dc.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def data_converter_get_output_latency(
    lib: MaLib, dc: HandleArg["data_converter"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_converter_get_output_latency", Int32](
            dc.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def data_converter_get_required_input_frame_count(
    lib: MaLib, dc: HandleArg["data_converter"], output_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call[
            "ma_shim_data_converter_get_required_input_frame_count", Int32
        ](dc.raw, output_frame_count, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def data_converter_get_expected_output_frame_count(
    lib: MaLib, dc: HandleArg["data_converter"], input_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call[
            "ma_shim_data_converter_get_expected_output_frame_count", Int32
        ](dc.raw, input_frame_count, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def data_converter_get_input_channel_map(
    lib: MaLib, dc: HandleArg["data_converter"], capacity: UInt32
) -> MaChannelMap:
    var buf = List[UInt8](capacity=Int(capacity))
    buf.resize(Int(capacity), UInt8(0))
    var code = MaResult(
        lib.call["ma_shim_data_converter_get_input_channel_map", Int32](
            dc.raw, nullable(buf.unsafe_ptr()), capacity
        )
    )
    return MaChannelMap(code, buf^)


def data_converter_get_output_channel_map(
    lib: MaLib, dc: HandleArg["data_converter"], capacity: UInt32
) -> MaChannelMap:
    var buf = List[UInt8](capacity=Int(capacity))
    buf.resize(Int(capacity), UInt8(0))
    var code = MaResult(
        lib.call["ma_shim_data_converter_get_output_channel_map", Int32](
            dc.raw, nullable(buf.unsafe_ptr()), capacity
        )
    )
    return MaChannelMap(code, buf^)


def data_converter_reset(lib: MaLib, dc: HandleArg["data_converter"]) -> MaResult:
    return MaResult(lib.call["ma_shim_data_converter_reset", Int32](dc.raw))


# ================= ma_linear_resampler =================

# The algorithm ma_resampler drives underneath when set to linear, bound in its
# own right too. Same shape as the resampler, minus the algorithm selector.


def linear_resampler_alloc(lib: MaLib) -> Optional[Handle["linear_resampler"]]:
    return live["linear_resampler"](lib.call[
        "ma_shim_linear_resampler_alloc", COpaquePtr
    ]())


def linear_resampler_free(lib: MaLib, rs: HandleArg["linear_resampler"]):
    lib.call["ma_shim_linear_resampler_free", NoneType](rs.raw)


def linear_resampler_get_heap_size(
    lib: MaLib,
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_linear_resampler_get_heap_size", Int32](
            Int32(format), channels, sample_rate_in, sample_rate_out,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def linear_resampler_init(
    lib: MaLib,
    rs: HandleArg["linear_resampler"],
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_linear_resampler_init", Int32](
            rs.raw, Int32(format), channels, sample_rate_in, sample_rate_out
        )
    )


def linear_resampler_init_preallocated(
    lib: MaLib,
    rs: HandleArg["linear_resampler"],
    format: Int,
    channels: UInt32,
    sample_rate_in: UInt32,
    sample_rate_out: UInt32,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_linear_resampler_init_preallocated", Int32](
            rs.raw, Int32(format), channels, sample_rate_in, sample_rate_out
        )
    )


def linear_resampler_uninit(lib: MaLib, rs: HandleArg["linear_resampler"]) -> MaResult:
    return MaResult(lib.call["ma_shim_linear_resampler_uninit", Int32](rs.raw))


def linear_resampler_process(
    lib: MaLib,
    rs: HandleArg["linear_resampler"],
    src: List[Float32],
    frame_count_in: UInt64,
    mut dst: List[Float32],
    frame_count_out: UInt64,
) -> MaProcess:
    var in_holder = [frame_count_in]
    var out_holder = [frame_count_out]
    var code = MaResult(
        lib.call["ma_shim_linear_resampler_process", Int32](
            rs.raw,
            nullable(src.unsafe_ptr()),
            nullable(in_holder.unsafe_ptr()),
            nullable(dst.unsafe_ptr()),
            nullable(out_holder.unsafe_ptr()),
        )
    )
    return MaProcess(code, in_holder[0], out_holder[0])


def linear_resampler_set_rate(
    lib: MaLib, rs: HandleArg["linear_resampler"], rate_in: UInt32, rate_out: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_linear_resampler_set_rate", Int32](
            rs.raw, rate_in, rate_out
        )
    )


def linear_resampler_set_rate_ratio(lib: MaLib, rs: HandleArg["linear_resampler"], ratio: Float32) -> MaResult:
    """miniaudio's ratio is input-over-output, so 2.0 halves the rate."""
    return MaResult(
        lib.call["ma_shim_linear_resampler_set_rate_ratio", Int32](rs.raw, ratio)
    )


def linear_resampler_get_input_latency(lib: MaLib, rs: HandleArg["linear_resampler"]) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_linear_resampler_get_input_latency", Int32](
            rs.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def linear_resampler_get_output_latency(lib: MaLib, rs: HandleArg["linear_resampler"]) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_linear_resampler_get_output_latency", Int32](
            rs.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def linear_resampler_get_required_input_frame_count(
    lib: MaLib, rs: HandleArg["linear_resampler"], output_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call[
            "ma_shim_linear_resampler_get_required_input_frame_count", Int32
        ](rs.raw, output_frame_count, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def linear_resampler_get_expected_output_frame_count(
    lib: MaLib, rs: HandleArg["linear_resampler"], input_frame_count: UInt64
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call[
            "ma_shim_linear_resampler_get_expected_output_frame_count", Int32
        ](rs.raw, input_frame_count, nullable(holder.unsafe_ptr()))
    )
    return MaCount(code, holder[0])


def linear_resampler_reset(lib: MaLib, rs: HandleArg["linear_resampler"]) -> MaResult:
    return MaResult(lib.call["ma_shim_linear_resampler_reset", Int32](rs.raw))
