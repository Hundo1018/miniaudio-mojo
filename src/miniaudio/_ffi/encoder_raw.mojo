"""Binding layer: raw 1:1 wrappers over the encoder shim functions.

Mirrors decoder_raw.mojo: deliberately thin and policy-free — marshals Mojo
types to the C ABI and returns the raw ma_result code (or a MaCount carrying
result+value). All lifecycle/error policy lives in the API layer (encoder.mojo).
This is the layer the TDD contract tests target directly.
"""

from miniaudio._cptr import COpaquePtr, fn_ptr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio.stream import WriteSeekStream
from miniaudio._ffi.stream_raw import (
    StreamPtr,
    sink_write_tramp,
    sink_seek_tramp,
    stream_destroy,
    stream_tag,
)


def encoder_alloc(lib: MaLib) -> Optional[Handle["encoder"]]:
    return live["encoder"](lib.call[
        "ma_shim_encoder_alloc", COpaquePtr
    ]())


def encoder_free(lib: MaLib, enc: HandleArg["encoder"]):
    lib.call["ma_shim_encoder_free", NoneType](enc.raw)


def encoder_init_file(
    lib: MaLib,
    enc: HandleArg["encoder"],
    path: String,
    encoding_format: Int,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_encoder_init_file", Int32](
            enc.raw,
            nullable(path_c.as_bytes().unsafe_ptr()),
            Int32(encoding_format),
            Int32(format),
            channels,
            sample_rate,
        )
    )


def encoder_init_file_vfs(
    lib: MaLib,
    enc: HandleArg["encoder"],
    path: String,
    encoding_format: Int,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    """Init to a file path through the VFS API (default stdio VFS)."""
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_encoder_init_file_vfs", Int32](
            enc.raw,
            nullable(path_c.as_bytes().unsafe_ptr()),
            Int32(encoding_format),
            Int32(format),
            channels,
            sample_rate,
        )
    )


def encoder_uninit(lib: MaLib, enc: HandleArg["encoder"]) -> MaResult:
    return MaResult(lib.call["ma_shim_encoder_uninit", Int32](enc.raw))


def encoder_write_pcm_frames(
    lib: MaLib,
    enc: HandleArg["encoder"],
    input: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Writes frame_count frames from `input` (interleaved, caller-sized).

    Returns MaCount(result_code, frames_written).
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_encoder_write_pcm_frames", Int32](
            enc.raw,
            nullable(input.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def encoder_init_stream[
    S: WriteSeekStream
](
    lib: MaLib,
    enc: HandleArg["encoder"],
    user: StreamPtr[S],
    encoding_format: Int,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    """Init an encoder that writes through the sink at `user` (custom I/O).

    `user` is a heap cell from `stream_leak`. The shim ALWAYS takes it over,
    whether this succeeds or fails: it destroys the sink after the encoder is
    uninitialised (which is when the WAV header gets its final sizes), or
    straight away when init fails (invalid arguments included). The caller must
    not touch `user` afterwards.
    """
    return encoder_init_stream_ptrs(
        lib,
        enc,
        fn_ptr(sink_write_tramp[S]),
        fn_ptr(sink_seek_tramp[S]),
        fn_ptr(stream_destroy[S]),
        nullable(user),
        stream_tag[S](),
        encoding_format,
        format,
        channels,
        sample_rate,
    )


def encoder_init_stream_ptrs(
    lib: MaLib,
    enc: HandleArg["encoder"],
    on_write: COpaquePtr,
    on_seek: COpaquePtr,
    on_destroy: COpaquePtr,
    user: COpaquePtr,
    type_tag: UInt64,
    encoding_format: Int,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
) -> MaResult:
    """The same shim call with every pointer passed bare, NULLs included. Only
    for exercising the shim's argument checks: a real sink goes through
    `encoder_init_stream`."""
    return MaResult(
        lib.call["ma_shim_encoder_init_stream", Int32](
            enc.raw,
            on_write,
            on_seek,
            on_destroy,
            user,
            type_tag,
            Int32(encoding_format),
            Int32(format),
            channels,
            sample_rate,
        )
    )


def encoder_stream_user(
    lib: MaLib, enc: HandleArg["encoder"], type_tag: UInt64
) -> COpaquePtr:
    """The sink the encoder was initialised with, or NULL if it has none or
    `type_tag` (see `stream_tag`) is not the tag it was initialised with."""
    return lib.call[
        "ma_shim_encoder_stream_user", COpaquePtr
    ](enc.raw, type_tag)
