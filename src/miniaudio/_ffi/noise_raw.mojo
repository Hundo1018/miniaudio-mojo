"""Binding layer: raw 1:1 wrappers over the noise shim functions.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or MaCount pairs. No lifecycle / error policy; that lives in noise.mojo.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount


comptime NOISE_TYPE_WHITE: Int = 0
comptime NOISE_TYPE_PINK: Int = 1
comptime NOISE_TYPE_BROWNIAN: Int = 2


def noise_alloc(lib: MaLib) -> Optional[Handle["noise"]]:
    return live["noise"](lib.call[
        "ma_shim_noise_alloc", COpaquePtr
    ]())


def noise_free(lib: MaLib, ns: HandleArg["noise"]):
    lib.call["ma_shim_noise_free", NoneType](ns.raw)


def noise_init(
    lib: MaLib,
    ns: HandleArg["noise"],
    format: Int,
    channels: UInt32,
    noise_type: Int,
    seed: Int32,
    amplitude: Float64,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_noise_init", Int32](
            ns.raw,
            Int32(format),
            channels,
            Int32(noise_type),
            seed,
            amplitude,
        )
    )


def noise_get_heap_size(
    lib: MaLib, format: Int, channels: UInt32, noise_type: Int
) -> MaCount:
    """Heap miniaudio needs for this config (0 for white noise), without building one."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_noise_get_heap_size", Int32](
            Int32(format), channels, Int32(noise_type), nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def noise_init_preallocated(
    lib: MaLib,
    ns: HandleArg["noise"],
    format: Int,
    channels: UInt32,
    noise_type: Int,
    seed: Int32,
    amplitude: Float64,
) -> MaResult:
    """Init through miniaudio's preallocated-heap path with a shim-owned block."""
    return MaResult(
        lib.call["ma_shim_noise_init_preallocated", Int32](
            ns.raw,
            Int32(format),
            channels,
            Int32(noise_type),
            seed,
            amplitude,
        )
    )


def noise_uninit(lib: MaLib, ns: HandleArg["noise"]) -> MaResult:
    return MaResult(lib.call["ma_shim_noise_uninit", Int32](ns.raw))


def noise_read_pcm_frames(
    lib: MaLib,
    ns: HandleArg["noise"],
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_noise_read_pcm_frames", Int32](
            ns.raw,
            nullable(out.unsafe_ptr()),
            frame_count,
            nullable(holder.unsafe_ptr()),
        )
    )
    return MaCount(code, holder[0])


def noise_set_amplitude(
    lib: MaLib, ns: HandleArg["noise"], amplitude: Float64
) -> MaResult:
    return MaResult(lib.call["ma_shim_noise_set_amplitude", Int32](ns.raw, amplitude))


def noise_set_seed(
    lib: MaLib, ns: HandleArg["noise"], seed: Int32
) -> MaResult:
    return MaResult(lib.call["ma_shim_noise_set_seed", Int32](ns.raw, seed))


