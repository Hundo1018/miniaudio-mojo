"""Binding layer: raw 1:1 wrappers over the engine shim functions.

Mirrors decoder_raw.mojo: thin, policy-free marshalling over the shim. The
engine owns its device internally (no data callback to marshal). All
lifecycle/error policy lives in the API layer (engine.mojo).
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.sound_raw import Vec3, MaCone
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._ffi.spatializer_raw import MaU32


def engine_alloc(lib: MaLib) -> Optional[Handle["engine"]]:
    return live["engine"](lib.call[
        "ma_shim_engine_alloc", COpaquePtr
    ]())


def engine_free(lib: MaLib, eng: HandleArg["engine"]):
    lib.call["ma_shim_engine_free", NoneType](eng.raw)


def engine_init(
    lib: MaLib, eng: HandleArg["engine"], use_null_backend: Bool
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_engine_init", Int32](
            eng.raw, Int32(1) if use_null_backend else Int32(0)
        )
    )


def engine_init_offline(
    lib: MaLib,
    eng: HandleArg["engine"],
    channels: UInt32,
    sample_rate: UInt32,
    threaded: Bool,
) -> MaResult:
    """A device-less engine (noDevice); without `threaded` it gets a NO_THREADING resource manager."""
    return MaResult(
        lib.call["ma_shim_engine_init_offline", Int32](
            eng.raw, channels, sample_rate, Int32(1) if threaded else Int32(0)
        )
    )


def engine_process_jobs(
    lib: MaLib, eng: HandleArg["engine"], max_jobs: UInt32
) -> MaU32:
    """Runs up to `max_jobs` queued resource-manager jobs; `value` is how many ran."""
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_engine_process_jobs", Int32](eng.raw, max_jobs, nullable(holder.unsafe_ptr()))
    )
    return MaU32(code, holder[0])


def engine_uninit(lib: MaLib, eng: HandleArg["engine"]) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_uninit", Int32](eng.raw))


def engine_start(lib: MaLib, eng: HandleArg["engine"]) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_start", Int32](eng.raw))


def engine_stop(lib: MaLib, eng: HandleArg["engine"]) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_stop", Int32](eng.raw))


def engine_play_sound(
    lib: MaLib, eng: HandleArg["engine"], path: String
) -> MaResult:
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_engine_play_sound", Int32](
            eng.raw, nullable(path_c.as_bytes().unsafe_ptr())
        )
    )


def engine_get_sample_rate(
    lib: MaLib, eng: HandleArg["engine"]
) -> UInt32:
    return lib.call["ma_shim_engine_get_sample_rate", UInt32](eng.raw)


def engine_get_channels(
    lib: MaLib, eng: HandleArg["engine"]
) -> UInt32:
    return lib.call["ma_shim_engine_get_channels", UInt32](eng.raw)


def engine_set_volume(
    lib: MaLib, eng: HandleArg["engine"], volume: Float32
) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_set_volume", Int32](eng.raw, volume))


def engine_get_volume(
    lib: MaLib, eng: HandleArg["engine"]
) -> Float32:
    return lib.call["ma_shim_engine_get_volume", Float32](eng.raw)


def engine_set_gain_db(
    lib: MaLib, eng: HandleArg["engine"], gain_db: Float32
) -> MaResult:
    return MaResult(lib.call["ma_shim_engine_set_gain_db", Int32](eng.raw, gain_db))


def engine_get_gain_db(
    lib: MaLib, eng: HandleArg["engine"]
) -> Float32:
    return lib.call["ma_shim_engine_get_gain_db", Float32](eng.raw)


def engine_play_sound_ex(
    lib: MaLib, eng: HandleArg["engine"], path: String
) -> MaResult:
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_engine_play_sound_ex", Int32](
            eng.raw, nullable(path_c.as_bytes().unsafe_ptr())
        )
    )


def engine_read_pcm_frames(
    lib: MaLib,
    eng: HandleArg["engine"],
    mut out: List[Float32],
    frame_count: UInt64,
) -> MaCount:
    """Reads up to frame_count frames from the engine node graph into `out`.

    Caller pre-sizes `out` (frame_count * channels). Returns
    MaCount(result_code, frames_read).
    """
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_engine_read_pcm_frames", Int32](
            eng.raw, nullable(out.unsafe_ptr()), frame_count, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


# ---- global clock ----


def engine_get_time_in_pcm_frames(
    lib: MaLib, eng: HandleArg["engine"]
) -> UInt64:
    return lib.call["ma_shim_engine_get_time_in_pcm_frames", UInt64](eng.raw)


def engine_get_time_in_milliseconds(
    lib: MaLib, eng: HandleArg["engine"]
) -> UInt64:
    return lib.call["ma_shim_engine_get_time_in_milliseconds", UInt64](eng.raw)


def engine_set_time_in_pcm_frames(
    lib: MaLib, eng: HandleArg["engine"], global_time: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_engine_set_time_in_pcm_frames", Int32](
            eng.raw, global_time
        )
    )


def engine_set_time_in_milliseconds(
    lib: MaLib, eng: HandleArg["engine"], global_time: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_engine_set_time_in_milliseconds", Int32](
            eng.raw, global_time
        )
    )


# ---- listeners (index-based spatialization) ----


def engine_get_listener_count(
    lib: MaLib, eng: HandleArg["engine"]
) -> UInt32:
    return lib.call["ma_shim_engine_get_listener_count", UInt32](eng.raw)


def engine_find_closest_listener(
    lib: MaLib,
    eng: HandleArg["engine"],
    x: Float32,
    y: Float32,
    z: Float32,
) -> UInt32:
    return lib.call["ma_shim_engine_find_closest_listener", UInt32](
        eng.raw, x, y, z
    )


def engine_listener_set_position(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    x: Float32,
    y: Float32,
    z: Float32,
):
    lib.call["ma_shim_engine_listener_set_position", NoneType](
        eng.raw, index, x, y, z
    )


def engine_listener_get_position(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_engine_listener_get_position", NoneType](
        eng.raw, index, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def engine_listener_set_direction(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    x: Float32,
    y: Float32,
    z: Float32,
):
    lib.call["ma_shim_engine_listener_set_direction", NoneType](
        eng.raw, index, x, y, z
    )


def engine_listener_get_direction(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_engine_listener_get_direction", NoneType](
        eng.raw, index, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def engine_listener_set_velocity(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    x: Float32,
    y: Float32,
    z: Float32,
):
    lib.call["ma_shim_engine_listener_set_velocity", NoneType](
        eng.raw, index, x, y, z
    )


def engine_listener_get_velocity(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_engine_listener_get_velocity", NoneType](
        eng.raw, index, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def engine_listener_set_world_up(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    x: Float32,
    y: Float32,
    z: Float32,
):
    lib.call["ma_shim_engine_listener_set_world_up", NoneType](
        eng.raw, index, x, y, z
    )


def engine_listener_get_world_up(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_engine_listener_get_world_up", NoneType](
        eng.raw, index, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def engine_listener_set_cone(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    inner_angle: Float32,
    outer_angle: Float32,
    outer_gain: Float32,
):
    lib.call["ma_shim_engine_listener_set_cone", NoneType](
        eng.raw, index, inner_angle, outer_angle, outer_gain
    )


def engine_listener_get_cone(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> MaCone:
    var inner = [Float32(0)]
    var outer = [Float32(0)]
    var gain = [Float32(0)]
    lib.call["ma_shim_engine_listener_get_cone", NoneType](
        eng.raw, index, nullable(inner.unsafe_ptr()), nullable(outer.unsafe_ptr()), nullable(gain.unsafe_ptr())
    )
    return MaCone(inner[0], outer[0], gain[0])


def engine_listener_set_enabled(
    lib: MaLib,
    eng: HandleArg["engine"],
    index: UInt32,
    enabled: Bool,
):
    lib.call["ma_shim_engine_listener_set_enabled", NoneType](
        eng.raw, index, Int32(1) if enabled else Int32(0)
    )


def engine_listener_is_enabled(
    lib: MaLib, eng: HandleArg["engine"], index: UInt32
) -> Int:
    return Int(
        lib.call["ma_shim_engine_listener_is_enabled", Int32](eng.raw, index)
    )
