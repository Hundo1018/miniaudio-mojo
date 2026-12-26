"""Idiomatic waveform API (Layer 3).

`Waveform` is an RAII wrapper around ma_waveform — a PCM generator that
produces sine, square, triangle, or sawtooth audio frames in-memory without
any audio device or engine. Useful for synthesis, testing, and procedural audio.
`__deinit__` uninits the waveform automatically.
"""

from miniaudio._cptr import Handle
from std.memory import ArcPointer

from miniaudio._lib import MaLib
from miniaudio._modes import WaveformType
from miniaudio.decoder import SampleFormat, SAMPLE_FORMAT_F32
from miniaudio.result import MaResult, MaError, MA_SUCCESS
import miniaudio._ffi.waveform_raw as raw

comptime WaveformTypeSine = WaveformType.SINE
comptime WaveformTypeSquare = WaveformType.SQUARE
comptime WaveformTypeTriangle = WaveformType.TRIANGLE
comptime WaveformTypeSawtooth = WaveformType.SAWTOOTH


struct Waveform(Movable):
    """PCM waveform generator (RAII). Owns its shim handle; uninits on drop."""

    var _lib: ArcPointer[MaLib]
    var _ptr: Handle["waveform"]
    var _channels: UInt32

    def __init__(
        out self,
        var lib: ArcPointer[MaLib],
        ptr: Handle["waveform"],
        channels: UInt32,
    ):
        self._lib = lib^
        self._ptr = ptr
        self._channels = channels

    @staticmethod
    def create(
        lib: ArcPointer[MaLib],
        *,
        format: SampleFormat = SAMPLE_FORMAT_F32,
        channels: UInt32 = 1,
        sample_rate: UInt32 = 44100,
        waveform_type: WaveformType = WaveformType.SINE,
        amplitude: Float64 = 1.0,
        frequency: Float64 = 440.0,
    ) raises MaError -> Self:
        """Create and initialise a waveform generator.

        format: sample format. channels: output channel count.
        sample_rate: output sample rate in Hz. waveform_type: one of
        SINE, SQUARE, TRIANGLE or SAWTOOTH. amplitude: 0.0–1.0.
        frequency: pitch in Hz.
        """
        guard case .some(ptr) = raw.waveform_alloc(lib[]) else:
            raise MaError(MaResult.OUT_OF_MEMORY, "waveform_alloc failed (out of memory)")
        var code = raw.waveform_init(
            lib[], ptr, format.code(), channels, sample_rate, waveform_type.code(), amplitude, frequency
        )
        if code != MA_SUCCESS:
            raw.waveform_free(lib[], ptr)
            raise lib[].error("waveform init failed", code)
        return Self(lib.copy(), ptr, channels)

    def read_frames(mut self, frame_count: UInt64) raises MaError -> List[Float32]:
        """Generate `frame_count` PCM frames as f32 samples (channels interleaved)."""
        var n = Int(frame_count) * Int(self._channels)
        var buf = List[Float32](capacity=n)
        buf.resize(n, Float32(0))
        var rc = raw.waveform_read_pcm_frames(self._lib[], self._ptr, buf, frame_count)
        self._lib[].check("waveform read_frames failed", rc.result)
        return buf^

    def seek_to_frame(mut self, frame_index: UInt64) raises MaError:
        var code = raw.waveform_seek_to_pcm_frame(self._lib[], self._ptr, frame_index)
        self._lib[].check("waveform seek_to_frame failed", code)

    def set_amplitude(mut self, amplitude: Float64) raises MaError:
        if raw.waveform_set_amplitude(self._lib[], self._ptr, amplitude) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "waveform set_amplitude on uninitialized waveform")

    def set_frequency(mut self, frequency: Float64) raises MaError:
        if raw.waveform_set_frequency(self._lib[], self._ptr, frequency) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "waveform set_frequency on uninitialized waveform")

    def set_type(mut self, waveform_type: WaveformType) raises MaError:
        if raw.waveform_set_type(self._lib[], self._ptr, waveform_type.code()) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "waveform set_type on uninitialized waveform")

    def set_sample_rate(mut self, sample_rate: UInt32) raises MaError:
        if raw.waveform_set_sample_rate(self._lib[], self._ptr, sample_rate) != MA_SUCCESS:
            raise MaError(MaResult.INVALID_OPERATION, "waveform set_sample_rate on uninitialized waveform")

    def __deinit__(deinit self):
        raw.waveform_free(self._lib[], self._ptr)


struct PulseWave(Movable):
    """Square-wave generator with adjustable duty cycle (RAII over ma_pulsewave).

    The duty cycle is the fraction of each period spent at +amplitude (the rest
    is at -amplitude); 0.5 is a symmetric square wave.
    """

    var _lib: ArcPointer[MaLib]
    var _ptr: Handle["pulsewave"]
    var _channels: UInt32

    def __init__(
        out self,
        var lib: ArcPointer[MaLib],
        ptr: Handle["pulsewave"],
        channels: UInt32,
    ):
        self._lib = lib^
        self._ptr = ptr
        self._channels = channels

    @staticmethod
    def create(
        lib: ArcPointer[MaLib],
        *,
        channels: UInt32 = 1,
        sample_rate: UInt32 = 44100,
        duty_cycle: Float64 = 0.5,
        amplitude: Float64 = 1.0,
        frequency: Float64 = 440.0,
    ) raises MaError -> Self:
        """Create an f32 pulse-wave generator."""
        guard case .some(ptr) = raw.pulsewave_alloc(lib[]) else:
            raise MaError(MaResult.OUT_OF_MEMORY, "pulsewave_alloc failed (out of memory)")
        var code = raw.pulsewave_init(
            lib[], ptr, 5, channels, sample_rate, duty_cycle, amplitude, frequency
        )
        if code != MA_SUCCESS:
            raw.pulsewave_free(lib[], ptr)
            raise lib[].error("pulsewave init failed", code)
        return Self(lib.copy(), ptr, channels)

    def read_frames(mut self, frame_count: UInt64) raises MaError -> List[Float32]:
        """Generate `frame_count` frames as interleaved f32 samples."""
        var n = Int(frame_count) * Int(self._channels)
        var buf = List[Float32](capacity=n)
        buf.resize(n, Float32(0))
        var rc = raw.pulsewave_read_pcm_frames(self._lib[], self._ptr, buf, frame_count)
        self._lib[].check("pulsewave read_frames failed", rc.result)
        return buf^

    def seek_to_frame(mut self, frame_index: UInt64) raises MaError:
        var code = raw.pulsewave_seek_to_pcm_frame(self._lib[], self._ptr, frame_index)
        self._lib[].check("pulsewave seek_to_frame failed", code)

    def set_amplitude(mut self, amplitude: Float64) raises MaError:
        var code = raw.pulsewave_set_amplitude(self._lib[], self._ptr, amplitude)
        self._lib[].check("pulsewave set_amplitude failed", code)

    def set_frequency(mut self, frequency: Float64) raises MaError:
        var code = raw.pulsewave_set_frequency(self._lib[], self._ptr, frequency)
        self._lib[].check("pulsewave set_frequency failed", code)

    def set_sample_rate(mut self, sample_rate: UInt32) raises MaError:
        var code = raw.pulsewave_set_sample_rate(self._lib[], self._ptr, sample_rate)
        self._lib[].check("pulsewave set_sample_rate failed", code)

    def set_duty_cycle(mut self, duty_cycle: Float64) raises MaError:
        var code = raw.pulsewave_set_duty_cycle(self._lib[], self._ptr, duty_cycle)
        self._lib[].check("pulsewave set_duty_cycle failed", code)

    def __deinit__(deinit self):
        raw.pulsewave_free(self._lib[], self._ptr)
