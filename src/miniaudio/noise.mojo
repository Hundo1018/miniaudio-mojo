"""Idiomatic noise API (Layer 3).

`Noise` is an RAII wrapper around ma_noise — a PCM generator that produces
white, pink, or Brownian noise in-memory without any audio device or engine.
Useful for synthesis, testing, and procedural audio. `__deinit__` uninits the
noise generator automatically.
"""

from miniaudio._cptr import Handle
from std.memory import ArcPointer

from miniaudio._lib import MaLib
from miniaudio._modes import NoiseType
from miniaudio.decoder import SampleFormat, SAMPLE_FORMAT_F32
from miniaudio.result import MaResult, MaError, MA_SUCCESS
import miniaudio._ffi.noise_raw as raw

comptime NoiseTypeWhite = NoiseType.WHITE
comptime NoiseTypePink = NoiseType.PINK
comptime NoiseTypeBrownian = NoiseType.BROWNIAN


struct Noise(Movable):
    """PCM noise generator (RAII). Owns its shim handle; uninits on drop."""

    var _lib: ArcPointer[MaLib]
    var _ptr: Handle["noise"]
    var _channels: UInt32

    def __init__(
        out self,
        var lib: ArcPointer[MaLib],
        ptr: Handle["noise"],
        channels: UInt32,
    ):
        self._lib = lib^
        self._ptr = ptr
        self._channels = channels

    @staticmethod
    def heap_size(
        lib: ArcPointer[MaLib],
        *,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        channels: UInt32 = 1,
        noise_type: NoiseType = NoiseType.WHITE,
    ) raises MaError -> UInt64:
        """Working-heap bytes a generator of this shape needs, without building one.

        White noise keeps no per-channel state, so its heap is 0; pink and
        brownian noise scale with the channel count.
        """
        var rc = raw.noise_get_heap_size(lib[], format.code(), channels, noise_type.code())
        lib[].check("noise heap_size failed", rc.result)
        return rc.value

    @staticmethod
    def create(
        lib: ArcPointer[MaLib],
        *,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        channels: UInt32 = 1,
        noise_type: NoiseType = NoiseType.WHITE,
        seed: Int32 = Int32(0),
        amplitude: Float64 = 1.0,
        preallocated: Bool = False,
    ) raises MaError -> Self:
        """Create and initialise a noise generator.

        format: sample format. channels: output channel count.
        noise_type: WHITE, PINK or BROWNIAN.
        seed: random seed (0 = default). amplitude: 0.0–1.0.
        preallocated: route init through miniaudio's get_heap_size +
        init_preallocated path with a shim-owned heap (same output either way).
        """
        guard case .some(ptr) = raw.noise_alloc(lib[]) else:
            raise MaError(MaResult.OUT_OF_MEMORY, "noise_alloc failed (out of memory)")
        var code: MaResult
        if preallocated:
            code = raw.noise_init_preallocated(
                lib[], ptr, format.code(), channels, noise_type.code(), seed, amplitude
            )
        else:
            code = raw.noise_init(
                lib[], ptr, format.code(), channels, noise_type.code(), seed, amplitude
            )
        if code != MA_SUCCESS:
            raw.noise_free(lib[], ptr)
            raise lib[].error("noise init failed", code)
        return Self(lib.copy(), ptr, channels)

    def read_frames(mut self, frame_count: UInt64) raises MaError -> List[Float32]:
        """Generate `frame_count` PCM frames as f32 samples (channels interleaved)."""
        var n = Int(frame_count) * Int(self._channels)
        var buf = List[Float32](capacity=n)
        buf.resize(n, Float32(0))
        var rc = raw.noise_read_pcm_frames(self._lib[], self._ptr, buf, frame_count)
        self._lib[].check("noise read_frames failed", rc.result)
        return buf^

    def set_amplitude(mut self, amplitude: Float64) raises MaError:
        if raw.noise_set_amplitude(self._lib[], self._ptr, amplitude) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "noise set_amplitude on uninitialized noise")

    def set_seed(mut self, seed: Int32) raises MaError:
        if raw.noise_set_seed(self._lib[], self._ptr, seed) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "noise set_seed on uninitialized noise")

    def __deinit__(deinit self):
        raw.noise_free(self._lib[], self._ptr)
