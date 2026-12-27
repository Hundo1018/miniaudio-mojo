"""Binding layer: raw 1:1 wrappers over the waveform shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or MaCount pairs. No lifecycle / error policy; that lives in waveform.mojo.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount


comptime WAVEFORM_TYPE_SINE: Int = 0
comptime WAVEFORM_TYPE_SQUARE: Int = 1
comptime WAVEFORM_TYPE_TRIANGLE: Int = 2
comptime WAVEFORM_TYPE_SAWTOOTH: Int = 3


def waveform_alloc(lib: MaLib) -> Optional[Handle["waveform"]]:
    return live["waveform"](lib.call[
        "ma_shim_waveform_alloc", COpaquePtr
    ]())


def waveform_free(lib: MaLib, wf: HandleArg["waveform"]):
    lib.call["ma_shim_waveform_free", NoneType](wf.raw)


def waveform_init(
    lib: MaLib,
    wf: HandleArg["waveform"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    waveform_type: Int,
    amplitude: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_init", Int32](
            wf.raw,
            Int32(format),
            channels,
            sample_rate,
            Int32(waveform_type),
            amplitude,
            frequency,
        )
    )


def waveform_uninit(lib: MaLib, wf: HandleArg["waveform"]) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_uninit", Int32](wf.raw))


def waveform_read_pcm_frames(
    lib: MaLib,
    wf: HandleArg["waveform"],
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Reads up to frame_count frames into `out` (caller pre-sizes the buffer).

    Returns MaCount(result_code, frames_read).
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_waveform_read_pcm_frames", Int32](
            wf.raw,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def waveform_seek_to_pcm_frame(
    lib: MaLib, wf: HandleArg["waveform"], frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_seek_to_pcm_frame", Int32](wf.raw, frame_index)
    )


def waveform_set_amplitude(
    lib: MaLib, wf: HandleArg["waveform"], amplitude: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_set_amplitude", Int32](wf.raw, amplitude))


def waveform_set_frequency(
    lib: MaLib, wf: HandleArg["waveform"], frequency: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_waveform_set_frequency", Int32](wf.raw, frequency))


def waveform_set_type(
    lib: MaLib, wf: HandleArg["waveform"], waveform_type: Int
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_set_type", Int32](wf.raw, Int32(waveform_type))
    )


def waveform_set_sample_rate(
    lib: MaLib, wf: HandleArg["waveform"], sample_rate: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_waveform_set_sample_rate", Int32](wf.raw, sample_rate)
    )


# ---- ma_pulsewave (square wave with adjustable duty cycle) -----------------


def pulsewave_alloc(lib: MaLib) -> Optional[Handle["pulsewave"]]:
    return live["pulsewave"](lib.call[
        "ma_shim_pulsewave_alloc", COpaquePtr
    ]())


def pulsewave_free(lib: MaLib, pw: HandleArg["pulsewave"]):
    lib.call["ma_shim_pulsewave_free", NoneType](pw.raw)


def pulsewave_init(
    lib: MaLib,
    pw: HandleArg["pulsewave"],
    format: Int,
    channels: UInt32,
    sample_rate: UInt32,
    duty_cycle: Float64,
    amplitude: Float64,
    frequency: Float64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_init", Int32](
            pw.raw,
            Int32(format),
            channels,
            sample_rate,
            duty_cycle,
            amplitude,
            frequency,
        )
    )


def pulsewave_uninit(lib: MaLib, pw: HandleArg["pulsewave"]) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_uninit", Int32](pw.raw))


def pulsewave_read_pcm_frames(
    lib: MaLib,
    pw: HandleArg["pulsewave"],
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
            pw.raw,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def pulsewave_seek_to_pcm_frame(
    lib: MaLib, pw: HandleArg["pulsewave"], frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_seek_to_pcm_frame", Int32](pw.raw, frame_index)
    )


def pulsewave_set_amplitude(
    lib: MaLib, pw: HandleArg["pulsewave"], amplitude: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_set_amplitude", Int32](pw.raw, amplitude))


def pulsewave_set_frequency(
    lib: MaLib, pw: HandleArg["pulsewave"], frequency: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_pulsewave_set_frequency", Int32](pw.raw, frequency))


def pulsewave_set_sample_rate(
    lib: MaLib, pw: HandleArg["pulsewave"], sample_rate: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_set_sample_rate", Int32](pw.raw, sample_rate)
    )


def pulsewave_set_duty_cycle(
    lib: MaLib, pw: HandleArg["pulsewave"], duty_cycle: Float64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_pulsewave_set_duty_cycle", Int32](pw.raw, duty_cycle)
    )
