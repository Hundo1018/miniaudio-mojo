"""Idiomatic encoder API (Layer 3).

`Encoder` is an RAII wrapper around ma_encoder (WAV output): it owns the
underlying handle, cleans up in `__deinit__` (which flushes/finalises the file),
raises `Error` on failure, and writes interleaved `List[Float32]` frames. The
loaded library is shared via `ArcPointer[MaLib]` — no `bridge` argument is
threaded through. Mirrors the decoder slice (decoder.mojo).
"""

from miniaudio._cptr import Handle, NULL
from std.os import abort
from std.memory import ArcPointer

from miniaudio._lib import MaLib
from miniaudio.result import MaResult, MaError, MA_SUCCESS
from miniaudio.decoder import SampleFormat, SAMPLE_FORMAT_F32
import miniaudio._ffi.encoder_raw as raw
from miniaudio.stream import WriteSeekStream
from miniaudio._ffi.stream_raw import stream_leak, stream_reclaim, stream_tag


enum EncodingFormat(Equatable, ImplicitlyCopyable, Writable):
    """Container encoding format. Codes match miniaudio's ma_encoding_format.

    Every ma_encoding_format value is a case, but ma_encoder only writes WAV:
    `Encoder` raises for any other format.
    """

    case UNKNOWN
    case WAV
    case FLAC
    case MP3
    case VORBIS

    def code(self) -> Int:
        """The C value."""
        match self:
            case .UNKNOWN:
                return 0
            case .WAV:
                return 1
            case .FLAC:
                return 2
            case .MP3:
                return 3
            case .VORBIS:
                return 4

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .UNKNOWN
            case 1:
                return .WAV
            case 2:
                return .FLAC
            case 3:
                return .MP3
            case 4:
                return .VORBIS
            case _:
                abort(String("EncodingFormat: no case for the C value ", code))


comptime ENCODING_FORMAT_UNKNOWN = EncodingFormat.UNKNOWN
comptime ENCODING_FORMAT_WAV = EncodingFormat.WAV


struct Encoder(Movable):
    var _lib: ArcPointer[MaLib]
    var _ptr: Handle
    var _channels: UInt32  # needed to derive frame_count from interleaved input

    def __init__(
        out self,
        var lib: ArcPointer[MaLib],
        ptr: Handle,
        channels: UInt32,
    ):
        self._lib = lib^
        self._ptr = ptr
        self._channels = channels

    @staticmethod
    def to_file(
        lib: ArcPointer[MaLib],
        path: String,
        *,
        channels: UInt32,
        sample_rate: UInt32,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        encoding_format: EncodingFormat = ENCODING_FORMAT_WAV,
    ) raises MaError -> Self:
        guard case .some(ptr) = raw.encoder_alloc(lib[]) else:
            raise MaError(MaResult.OUT_OF_MEMORY, "encoder_alloc failed (out of memory)")
        var code = raw.encoder_init_file(
            lib[], ptr, path, encoding_format.code(), format.code(), channels, sample_rate
        )
        if code != MA_SUCCESS:
            raw.encoder_free(lib[], ptr)
            raise lib[].error("encoder init to file failed", code)
        return Self(lib.copy(), ptr, channels)

    @staticmethod
    def to_file_vfs(
        lib: ArcPointer[MaLib],
        path: String,
        *,
        channels: UInt32,
        sample_rate: UInt32,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        encoding_format: EncodingFormat = ENCODING_FORMAT_WAV,
    ) raises MaError -> Self:
        """Open an output file through miniaudio's default (stdio) VFS.

        Behaves like `to_file` but routes I/O through the VFS abstraction with a
        NULL ma_vfs (default filesystem). The dedicated VFS family is not yet
        modeled; this is the bindable slice of ma_encoder_init_vfs.
        """
        guard case .some(ptr) = raw.encoder_alloc(lib[]) else:
            raise MaError(MaResult.OUT_OF_MEMORY, "encoder_alloc failed (out of memory)")
        var code = raw.encoder_init_file_vfs(
            lib[], ptr, path, encoding_format.code(), format.code(), channels, sample_rate
        )
        if code != MA_SUCCESS:
            raw.encoder_free(lib[], ptr)
            raise lib[].error("encoder init to file (vfs) failed", code)
        return Self(lib.copy(), ptr, channels)

    @staticmethod
    def to_stream[
        S: WriteSeekStream
    ](
        lib: ArcPointer[MaLib],
        var sink: S,
        *,
        channels: UInt32,
        sample_rate: UInt32,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        encoding_format: EncodingFormat = ENCODING_FORMAT_WAV,
    ) raises MaError -> Self:
        """Encode into a sink you implement (ma_encoder_init with your own I/O).

        `sink` moves into the encoder, which keeps it alive on the heap and
        destroys it exactly once, after the encoder has been finished and
        dropped (at once if this raises). The WAV header is written up front
        and patched with the final sizes when the encoder finishes, by seeking
        back in the sink: call `finish()` (dropping the encoder does it too,
        but destroys the sink right after), then read the result with
        `stream[S]()`.
        """
        var user = stream_leak(sink^)
        guard case .some(ptr) = raw.encoder_alloc(lib[]) else:
            stream_reclaim(user)
            raise MaError(MaResult.OUT_OF_MEMORY, "encoder_alloc failed (out of memory)")
        # The shim takes the sink over whether or not init succeeds.
        var code = raw.encoder_init_stream(
            lib[], ptr, user, encoding_format.code(), format.code(), channels, sample_rate
        )
        if code != MA_SUCCESS:
            raw.encoder_free(lib[], ptr)
            raise lib[].error("encoder init to stream failed", code)
        return Self(lib.copy(), ptr, channels)

    def finish(mut self) raises MaError:
        """Finalise the output (the WAV header gets its final sizes) and stop
        accepting frames. A sink from `to_stream` stays reachable through
        `stream[S]()` until the encoder is dropped; the handle itself stays
        valid but unusable. Calling it again is harmless."""
        var code = raw.encoder_uninit(self._lib[], self._ptr)
        if code != MA_SUCCESS:
            raise self._lib[].error("encoder finish failed", code)

    def stream[S: WriteSeekStream](mut self) raises MaError -> ref[self] S:
        """The sink this encoder was built from with `to_stream`.

        Raises if the encoder has no sink (it writes to a file), or `S` is not
        its type. Its contents are complete only after `finish()`.
        """
        guard case .some(user) = raw.encoder_stream_user(self._lib[], self._ptr, stream_tag[S]()) else:
            raise MaError(MaResult.INVALID_ARGS, "encoder has no sink of the requested type")
        return user.unsafe_bitcast[S]().unsafe_origin_cast[origin_of(self)]()[]

    def channels(self) -> UInt32:
        return self._channels

    def write(mut self, frames: List[Float32]) raises MaError -> UInt64:
        """Writes interleaved frames; returns the number of frames written.

        `frames` is interleaved (len == frame_count * channels). The frame
        count is derived from the channel count fixed at `to_file`.
        """
        var ch = Int(self._channels)
        if ch == 0:
            raise MaError(MaResult.INVALID_DATA, "encoder has unknown channel count")
        var frame_count = UInt64(len(frames) // ch)
        var c = raw.encoder_write_pcm_frames(self._lib[], self._ptr, frames, frame_count)
        if c.result != MA_SUCCESS:
            raise self._lib[].error("encoder write failed", c.result)
        return c.value

    def __deinit__(deinit self):
        raw.encoder_free(self._lib[], self._ptr)
