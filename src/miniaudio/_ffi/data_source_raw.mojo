"""Binding layer: raw 1:1 wrappers over the data_source shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or Ma* out-param pairs. No lifecycle / error policy; that lives in
data_source.mojo.

The underlying data source is the shim-owned buffer implementation (a concrete
ma_data_source with a C vtable), so every generic ma_data_source_* entry point
is reachable from Mojo without a device, engine, or file.
"""

from miniaudio._cptr import COpaquePtr, fn_ptr, Handle, HandleArg, live, nullable, OpaquePtr
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._ffi.device_raw import MaFloat, MaBool
from miniaudio._ffi.stream_raw import StreamPtr, stream_destroy, stream_tag
from miniaudio.processor import UserDataSource


@fieldwise_init
struct MaRange(Copyable, Movable):
    """Raw (result_code, beg, end) triple for the range / loop-point getters."""

    var result: MaResult
    var beg: UInt64
    var end: UInt64


@fieldwise_init
struct MaDataFormat(Copyable, Movable):
    """Raw (result_code, format, channels, sample_rate) from get_data_format."""

    var result: MaResult
    var format: Int
    var channels: UInt32
    var sample_rate: UInt32


@fieldwise_init
struct MaFlag(Copyable, Movable):
    """Raw (result_code, flag) pair for shim calls with an int out-param."""

    var result: MaResult
    var value: Bool


# ---- lifecycle --------------------------------------------------------------


def data_source_alloc(lib: MaLib) -> Optional[Handle["data_source"]]:
    return live["data_source"](lib.call[
        "ma_shim_data_source_alloc", COpaquePtr
    ]())


def data_source_free(lib: MaLib, ds: HandleArg["data_source"]):
    lib.call["ma_shim_data_source_free", NoneType](ds.raw)


def data_source_init_buffer(
    lib: MaLib,
    ds: HandleArg["data_source"],
    frames: List[Float32],
    frame_count: UInt64,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    """Initialises `ds` over a shim-owned copy of `frames` (interleaved f32)."""
    return MaResult(
        lib.call["ma_shim_data_source_init_buffer", Int32](
            ds.raw,
            nullable(frames.unsafe_ptr()),
            frame_count,
            channels,
            sample_rate,
        )
    )


def data_source_uninit(lib: MaLib, ds: HandleArg["data_source"]) -> MaResult:
    return MaResult(lib.call["ma_shim_data_source_uninit", Int32](ds.raw))


# ---- read / seek ------------------------------------------------------------


def data_source_read_pcm_frames(
    lib: MaLib,
    ds: HandleArg["data_source"],
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Reads up to frame_count frames into `out` (caller pre-sizes the buffer).

    Returns MaCount(result_code, frames_read).
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_read_pcm_frames", Int32](
            ds.raw,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def data_source_seek_pcm_frames(
    lib: MaLib, ds: HandleArg["data_source"], frame_count: UInt64
) -> MaCount:
    """Forward-only seek. Returns MaCount(result_code, frames_seeked)."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_seek_pcm_frames", Int32](
            ds.raw, frame_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def data_source_seek_to_pcm_frame(
    lib: MaLib, ds: HandleArg["data_source"], frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_seek_to_pcm_frame", Int32](
            ds.raw, frame_index
        )
    )


def data_source_seek_seconds(
    lib: MaLib, ds: HandleArg["data_source"], second_count: Float32
) -> MaFloat:
    """Forward-only seek in seconds. Returns MaFloat(result_code, seconds_seeked)."""
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_seek_seconds", Int32](
            ds.raw, second_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaFloat(code, holder[0])


def data_source_seek_to_second(
    lib: MaLib, ds: HandleArg["data_source"], seek_point: Float32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_seek_to_second", Int32](ds.raw, seek_point)
    )


# ---- queries ----------------------------------------------------------------


def data_source_get_data_format(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaDataFormat:
    var fmt = [Int32(0)]
    var channels = [UInt32(0)]
    var sample_rate = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_data_format", Int32](
            ds.raw,
            nullable(fmt.unsafe_ptr()),
            nullable(channels.unsafe_ptr()),
            nullable(sample_rate.unsafe_ptr()),
        )
    )
    return MaDataFormat(code, Int(fmt[0]), channels[0], sample_rate[0])


def data_source_get_cursor_in_pcm_frames(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_cursor_in_pcm_frames", Int32](
            ds.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def data_source_get_length_in_pcm_frames(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_length_in_pcm_frames", Int32](
            ds.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def data_source_get_cursor_in_seconds(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_cursor_in_seconds", Int32](
            ds.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFloat(code, holder[0])


def data_source_get_length_in_seconds(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaFloat:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_length_in_seconds", Int32](
            ds.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFloat(code, holder[0])


# ---- looping ----------------------------------------------------------------


def data_source_set_looping(
    lib: MaLib, ds: HandleArg["data_source"], is_looping: Bool
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_set_looping", Int32](
            ds.raw, Int32(1) if is_looping else Int32(0)
        )
    )


def data_source_is_looping(
    lib: MaLib, ds: HandleArg["data_source"]
) -> Bool:
    """Returns False for a null/uninitialised handle (documented sentinel)."""
    return Int(lib.call["ma_shim_data_source_is_looping", Int32](ds.raw)) != 0


# ---- range / loop point -----------------------------------------------------


def data_source_set_range_in_pcm_frames(
    lib: MaLib,
    ds: HandleArg["data_source"],
    range_beg: UInt64,
    range_end: UInt64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_set_range_in_pcm_frames", Int32](
            ds.raw, range_beg, range_end
        )
    )


def data_source_get_range_in_pcm_frames(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaRange:
    var beg = [UInt64(0)]
    var end = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_range_in_pcm_frames", Int32](
            ds.raw, nullable(beg.unsafe_ptr()), nullable(end.unsafe_ptr())
        )
    )
    return MaRange(code, beg[0], end[0])


def data_source_set_loop_point_in_pcm_frames(
    lib: MaLib,
    ds: HandleArg["data_source"],
    loop_beg: UInt64,
    loop_end: UInt64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_set_loop_point_in_pcm_frames", Int32](
            ds.raw, loop_beg, loop_end
        )
    )


def data_source_get_loop_point_in_pcm_frames(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaRange:
    var beg = [UInt64(0)]
    var end = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_get_loop_point_in_pcm_frames", Int32](
            ds.raw, nullable(beg.unsafe_ptr()), nullable(end.unsafe_ptr())
        )
    )
    return MaRange(code, beg[0], end[0])


# ---- chaining ---------------------------------------------------------------


def data_source_set_current(
    lib: MaLib,
    ds: HandleArg["data_source"],
    current: HandleArg["data_source"],
) -> MaResult:
    """Sets the source reads are routed through.

    A null `current` means "no current source" — it does NOT restore reading
    from self; pass `ds` itself for that.
    """
    return MaResult(
        lib.call["ma_shim_data_source_set_current", Int32](ds.raw, current.raw)
    )


def data_source_current_is(
    lib: MaLib,
    ds: HandleArg["data_source"],
    expected: HandleArg["data_source"],
) -> MaFlag:
    """Identity comparison against `expected` (the raw ptr is never exposed)."""
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_current_is", Int32](
            ds.raw, expected.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFlag(code, Int(holder[0]) != 0)


def data_source_set_next(
    lib: MaLib,
    ds: HandleArg["data_source"],
    next_ds: HandleArg["data_source"],
) -> MaResult:
    """A null `next` clears the chain."""
    return MaResult(
        lib.call["ma_shim_data_source_set_next", Int32](ds.raw, next_ds.raw)
    )


def data_source_next_is(
    lib: MaLib,
    ds: HandleArg["data_source"],
    expected: HandleArg["data_source"],
) -> MaFlag:
    """Identity comparison against `expected` (the raw ptr is never exposed)."""
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_next_is", Int32](
            ds.raw, expected.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFlag(code, Int(holder[0]) != 0)


def data_source_set_next_callback(
    lib: MaLib,
    ds: HandleArg["data_source"],
    next_ds: HandleArg["data_source"],
) -> MaResult:
    """Installs the shim-owned next-callback returning `next`; null clears it."""
    return MaResult(
        lib.call["ma_shim_data_source_set_next_callback", Int32](ds.raw, next_ds.raw)
    )


def data_source_has_next_callback(
    lib: MaLib, ds: HandleArg["data_source"]
) -> MaFlag:
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_has_next_callback", Int32](
            ds.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaFlag(code, Int(holder[0]) != 0)


# ---- data_source_node -------------------------------------------------------


def data_source_node_alloc(lib: MaLib) -> Optional[Handle["data_source_node"]]:
    return live["data_source_node"](lib.call[
        "ma_shim_data_source_node_alloc", COpaquePtr
    ]())


def data_source_node_free(lib: MaLib, node: HandleArg["data_source_node"]):
    lib.call["ma_shim_data_source_node_free", NoneType](node.raw)


def data_source_node_init(
    lib: MaLib,
    node: HandleArg["data_source_node"],
    engine: HandleArg["engine"],
    ds: HandleArg["data_source"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_node_init", Int32](node.raw, engine.raw, ds.raw)
    )


def data_source_node_uninit(
    lib: MaLib, node: HandleArg["data_source_node"]
) -> MaResult:
    return MaResult(lib.call["ma_shim_data_source_node_uninit", Int32](node.raw))


def data_source_node_set_looping(
    lib: MaLib, node: HandleArg["data_source_node"], is_looping: Bool
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_data_source_node_set_looping", Int32](
            node.raw, Int32(1) if is_looping else Int32(0)
        )
    )


def data_source_node_is_looping(
    lib: MaLib, node: HandleArg["data_source_node"]
) -> Bool:
    """Returns False for a null/uninitialised handle (documented sentinel)."""
    return (
        Int(lib.call["ma_shim_data_source_node_is_looping", Int32](node.raw)) != 0
    )

def data_source_borrow_sound(
    lib: MaLib,
    ds: HandleArg["data_source"],
    snd: HandleArg["sound"],
) -> MaResult:
    """Make `ds` a non-owning view of a sound's data source (ma_sound_get_data_source)."""
    return MaResult(lib.call["ma_shim_data_source_borrow_sound", Int32](ds.raw, snd.raw))


def data_source_is_same(
    lib: MaLib,
    ds: HandleArg["data_source"],
    other: HandleArg["data_source"],
) -> MaBool:
    """Identity: do the two handles resolve to the same underlying data source?"""
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_data_source_is_same", Int32](
            ds.raw, other.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaBool(code, holder[0] != Int32(0))


# ---- a data source implemented in Mojo ----


def user_source_read_tramp[
    S: UserDataSource
](
    user: OpaquePtr,
    output: OpaquePtr,
    frame_count: UInt64,
    channels: UInt32,
) -> UInt64:
    var out = Span[Float32, MutAnyOrigin](
        unsafe_ptr=output.unsafe_bitcast[Float32]().unsafe_origin_cast[MutAnyOrigin](),
        length=Int(frame_count) * Int(channels),
    )
    var got = user.unsafe_bitcast[S]()[].read(out, Int(frame_count), Int(channels))
    return UInt64(got) if got > 0 else UInt64(0)


def user_source_seek_tramp[S: UserDataSource](user: OpaquePtr, frame: UInt64) -> Int32:
    return Int32(1) if user.unsafe_bitcast[S]()[].seek(frame) else Int32(0)


def user_source_length_tramp[S: UserDataSource](user: OpaquePtr) -> UInt64:
    return user.unsafe_bitcast[S]()[].length()


def data_source_init_user[
    S: UserDataSource
](
    lib: MaLib,
    ds: HandleArg["data_source"],
    channels: UInt32,
    sample_rate: UInt32,
    user: StreamPtr[S],
) -> MaResult:
    """A data source over the `S` at `user` (a heap cell from `stream_leak`). The
    shim ALWAYS takes `user` over: destroyed after uninit, or at once on failure."""
    return data_source_init_user_ptrs(
        lib,
        ds,
        channels,
        sample_rate,
        fn_ptr(user_source_read_tramp[S]),
        fn_ptr(user_source_seek_tramp[S]),
        fn_ptr(user_source_length_tramp[S]),
        fn_ptr(stream_destroy[S]),
        nullable(user),
        stream_tag[S](),
    )


def data_source_init_user_ptrs(
    lib: MaLib,
    ds: HandleArg["data_source"],
    channels: UInt32,
    sample_rate: UInt32,
    on_read: COpaquePtr,
    on_seek: COpaquePtr,
    on_length: COpaquePtr,
    on_drop: COpaquePtr,
    user: COpaquePtr,
    tag: UInt64,
) -> MaResult:
    """The same shim call with every pointer bare: only for the argument checks."""
    return MaResult(
        lib.call["ma_shim_data_source_init_user", Int32](
            ds.raw, channels, sample_rate, on_read, on_seek, on_length, on_drop, user, tag
        )
    )


def data_source_user(
    lib: MaLib, ds: HandleArg["data_source"], tag: UInt64
) -> COpaquePtr:
    """The user source of `ds` if its type tag is `tag`, else NULL."""
    return lib.call["ma_shim_data_source_user", COpaquePtr](ds.raw, tag)
