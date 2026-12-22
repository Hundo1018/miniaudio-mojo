"""Binding layer: raw 1:1 wrappers over the waveform shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or MaCount pairs. No lifecycle / error policy; that lives in waveform.mojo.
"""

from miniaudio._cptr import COpaquePtr, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount


comptime WAVEFORM_TYPE_SINE: Int = 0
comptime WAVEFORM_TYPE_SQUARE: Int = 1
comptime WAVEFORM_TYPE_TRIANGLE: Int = 2
comptime WAVEFORM_TYPE_SAWTOOTH: Int = 3


def waveform_alloc(lib: MaLib) -> COpaquePtr:
    return lib.call[
        "ma_shim_waveform_alloc", COpaquePtr
    ]()


def waveform_free(lib: MaLib, wf: COpaquePtr):
    lib.call["ma_shim_waveform_free", NoneType](wf)


def waveform_init(
    lib: MaLib,
    wf: COpaquePtr,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    waveform_type: Int,
    amplitude: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_init", Int32](
            wf,
            Int32(format),
            channels,
            sample_rate,
            Int32(waveform_type),
            amplitude,
            frequency,
        )
    )


def waveform_uninit(lib: MaLib, wf: COpaquePtr) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_uninit", Int32](wf))


def waveform_read_pcm_frames(
    lib: MaLib,
    wf: COpaquePtr,
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Reads up to frame_count frames into `out` (caller pre-sizes the buffer).

    Returns MaCount(result_code, frames_read).
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_waveform_read_pcm_frames", Int32](
            wf,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def waveform_seek_to_pcm_frame(
    lib: MaLib, wf: COpaquePtr, frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_seek_to_pcm_frame", Int32](wf, frame_index)
    )


def waveform_set_amplitude(
    lib: MaLib, wf: COpaquePtr, amplitude: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_set_amplitude", Int32](wf, amplitude))


def waveform_set_frequency(
    lib: MaLib, wf: COpaquePtr, frequency: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_set_frequency", Int32](wf, frequency))


def waveform_set_type(
    lib: MaLib, wf: COpaquePtr, waveform_type: Int
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_set_type", Int32](wf, Int32(waveform_type))
    )


def waveform_set_sample_rate(
    lib: MaLib, wf: COpaquePtr, sample_rate: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_set_sample_rate", Int32](wf, sample_rate)
    )


# ---- ma_pulsewave (square wave with adjustable duty cycle) -----------------


def pulsewave_alloc(lib: MaLib) -> COpaquePtr:
    return lib.call[
        "ma_shim_pulsewave_alloc", COpaquePtr
    ]()


def pulsewave_free(lib: MaLib, pw: COpaquePtr):
    lib.call["ma_shim_pulsewave_free", NoneType](pw)


def pulsewave_init(
    lib: MaLib,
    pw: COpaquePtr,
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    duty_cycle: Float64,
    amplitude: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_init", Int32](
            pw,
            Int32(format),
            channels,
            sample_rate,
            duty_cycle,
            amplitude,
            frequency,
        )
    )


def pulsewave_uninit(lib: MaLib, pw: COpaquePtr) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_uninit", Int32](pw))


def pulsewave_read_pcm_frames(
    lib: MaLib,
    pw: COpaquePtr,
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Reads up to frame_count frames into `out` (caller pre-sizes the buffer).

    Returns MaCount(result_code, frames_read). miniaudio rejects
    frame_count == 0 with MA_INVALID_ARGS.
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_pulsewave_read_pcm_frames", Int32](
            pw,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def pulsewave_seek_to_pcm_frame(
    lib: MaLib, pw: COpaquePtr, frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_seek_to_pcm_frame", Int32](pw, frame_index)
    )


def pulsewave_set_amplitude(
    lib: MaLib, pw: COpaquePtr, amplitude: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_set_amplitude", Int32](pw, amplitude))


def pulsewave_set_frequency(
    lib: MaLib, pw: COpaquePtr, frequency: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_set_frequency", Int32](pw, frequency))


def pulsewave_set_sample_rate(
    lib: MaLib, pw: COpaquePtr, sample_rate: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_set_sample_rate", Int32](pw, sample_rate)
    )


def pulsewave_set_duty_cycle(
    lib: MaLib, pw: COpaquePtr, duty_cycle: Float64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_set_duty_cycle", Int32](pw, duty_cycle)
    )
