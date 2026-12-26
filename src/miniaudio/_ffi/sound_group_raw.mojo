"""Binding layer: raw 1:1 wrappers over the sound_group shim functions.

Mirrors sound_raw.mojo for a mixing-bus group (no file init / seek / cursor).
A group is initialised against an engine handle (resolved C-side). Policy-free.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.sound_raw import Vec3, MaCone


def sound_group_alloc(lib: MaLib) -> Optional[Handle["sound_group"]]:
    return live["sound_group"](lib.call[
        "ma_shim_sound_group_alloc", COpaquePtr
    ]())


def sound_group_free(lib: MaLib, grp: HandleArg["sound_group"]):
    lib.call["ma_shim_sound_group_free", NoneType](grp.raw)


def sound_group_init(
    lib: MaLib,
    grp: HandleArg["sound_group"],
    engine: HandleArg["engine"],
    flags: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_init", Int32](grp.raw, engine.raw, flags)
    )


def sound_group_uninit(lib: MaLib, grp: HandleArg["sound_group"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_uninit", Int32](grp.raw))


def sound_group_start(lib: MaLib, grp: HandleArg["sound_group"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_start", Int32](grp.raw))


def sound_group_stop(lib: MaLib, grp: HandleArg["sound_group"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_stop", Int32](grp.raw))


def sound_group_set_volume(lib: MaLib, grp: HandleArg["sound_group"], volume: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_set_volume", Int32](grp.raw, volume))


def sound_group_get_volume(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_volume", Float32](grp.raw)


def sound_group_set_pan(lib: MaLib, grp: HandleArg["sound_group"], pan: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_set_pan", Int32](grp.raw, pan))


def sound_group_get_pan(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_pan", Float32](grp.raw)


def sound_group_set_pitch(lib: MaLib, grp: HandleArg["sound_group"], pitch: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_set_pitch", Int32](grp.raw, pitch))


def sound_group_get_pitch(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_pitch", Float32](grp.raw)


def sound_group_set_spatialization_enabled(
    lib: MaLib, grp: HandleArg["sound_group"], enabled: Bool
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_set_spatialization_enabled", Int32](
            grp.raw, Int32(1) if enabled else Int32(0)
        )
    )


def sound_group_is_spatialization_enabled(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Int:
    return Int(lib.call["ma_shim_sound_group_is_spatialization_enabled", Int32](grp.raw))


def sound_group_is_playing(lib: MaLib, grp: HandleArg["sound_group"]) -> Int:
    return Int(lib.call["ma_shim_sound_group_is_playing", Int32](grp.raw))


def sound_group_get_time_in_pcm_frames(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> UInt64:
    return lib.call["ma_shim_sound_group_get_time_in_pcm_frames", UInt64](grp.raw)


# ---- spatialization property accessors ----


def sound_group_set_position(
    lib: MaLib, grp: HandleArg["sound_group"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_group_set_position", NoneType](grp.raw, x, y, z)


def sound_group_get_position(lib: MaLib, grp: HandleArg["sound_group"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_group_get_position", NoneType](
        grp.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_group_set_direction(
    lib: MaLib, grp: HandleArg["sound_group"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_group_set_direction", NoneType](grp.raw, x, y, z)


def sound_group_get_direction(lib: MaLib, grp: HandleArg["sound_group"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_group_get_direction", NoneType](
        grp.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_group_get_direction_to_listener(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_group_get_direction_to_listener", NoneType](
        grp.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_group_set_velocity(
    lib: MaLib, grp: HandleArg["sound_group"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_group_set_velocity", NoneType](grp.raw, x, y, z)


def sound_group_get_velocity(lib: MaLib, grp: HandleArg["sound_group"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_group_get_velocity", NoneType](
        grp.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_group_set_attenuation_model(
    lib: MaLib, grp: HandleArg["sound_group"], model: UInt32
):
    lib.call["ma_shim_sound_group_set_attenuation_model", NoneType](grp.raw, model)


def sound_group_get_attenuation_model(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> UInt32:
    return lib.call["ma_shim_sound_group_get_attenuation_model", UInt32](grp.raw)


def sound_group_set_positioning(
    lib: MaLib, grp: HandleArg["sound_group"], positioning: UInt32
):
    lib.call["ma_shim_sound_group_set_positioning", NoneType](grp.raw, positioning)


def sound_group_get_positioning(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> UInt32:
    return lib.call["ma_shim_sound_group_get_positioning", UInt32](grp.raw)


def sound_group_set_rolloff(
    lib: MaLib, grp: HandleArg["sound_group"], rolloff: Float32
):
    lib.call["ma_shim_sound_group_set_rolloff", NoneType](grp.raw, rolloff)


def sound_group_get_rolloff(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_rolloff", Float32](grp.raw)


def sound_group_set_min_gain(
    lib: MaLib, grp: HandleArg["sound_group"], min_gain: Float32
):
    lib.call["ma_shim_sound_group_set_min_gain", NoneType](grp.raw, min_gain)


def sound_group_get_min_gain(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_min_gain", Float32](grp.raw)


def sound_group_set_max_gain(
    lib: MaLib, grp: HandleArg["sound_group"], max_gain: Float32
):
    lib.call["ma_shim_sound_group_set_max_gain", NoneType](grp.raw, max_gain)


def sound_group_get_max_gain(lib: MaLib, grp: HandleArg["sound_group"]) -> Float32:
    return lib.call["ma_shim_sound_group_get_max_gain", Float32](grp.raw)


def sound_group_set_min_distance(
    lib: MaLib, grp: HandleArg["sound_group"], min_distance: Float32
):
    lib.call["ma_shim_sound_group_set_min_distance", NoneType](grp.raw, min_distance)


def sound_group_get_min_distance(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Float32:
    return lib.call["ma_shim_sound_group_get_min_distance", Float32](grp.raw)


def sound_group_set_max_distance(
    lib: MaLib, grp: HandleArg["sound_group"], max_distance: Float32
):
    lib.call["ma_shim_sound_group_set_max_distance", NoneType](grp.raw, max_distance)


def sound_group_get_max_distance(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Float32:
    return lib.call["ma_shim_sound_group_get_max_distance", Float32](grp.raw)


def sound_group_set_cone(
    lib: MaLib,
    grp: HandleArg["sound_group"],
    inner_angle: Float32,
    outer_angle: Float32,
    outer_gain: Float32,
):
    lib.call["ma_shim_sound_group_set_cone", NoneType](
        grp.raw, inner_angle, outer_angle, outer_gain
    )


def sound_group_get_cone(lib: MaLib, grp: HandleArg["sound_group"]) -> MaCone:
    var inner = [Float32(0)]
    var outer = [Float32(0)]
    var gain = [Float32(0)]
    lib.call["ma_shim_sound_group_get_cone", NoneType](
        grp.raw, nullable(inner.unsafe_ptr()), nullable(outer.unsafe_ptr()), nullable(gain.unsafe_ptr())
    )
    return MaCone(inner[0], outer[0], gain[0])


def sound_group_set_doppler_factor(
    lib: MaLib, grp: HandleArg["sound_group"], factor: Float32
):
    lib.call["ma_shim_sound_group_set_doppler_factor", NoneType](grp.raw, factor)


def sound_group_get_doppler_factor(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Float32:
    return lib.call["ma_shim_sound_group_get_doppler_factor", Float32](grp.raw)


def sound_group_set_directional_attenuation_factor(
    lib: MaLib, grp: HandleArg["sound_group"], factor: Float32
):
    lib.call["ma_shim_sound_group_set_directional_attenuation_factor", NoneType](
        grp.raw, factor
    )


def sound_group_get_directional_attenuation_factor(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Float32:
    return lib.call[
        "ma_shim_sound_group_get_directional_attenuation_factor", Float32
    ](grp.raw)


def sound_group_set_pan_mode(
    lib: MaLib, grp: HandleArg["sound_group"], pan_mode: UInt32
):
    lib.call["ma_shim_sound_group_set_pan_mode", NoneType](grp.raw, pan_mode)


def sound_group_get_pan_mode(lib: MaLib, grp: HandleArg["sound_group"]) -> UInt32:
    return lib.call["ma_shim_sound_group_get_pan_mode", UInt32](grp.raw)


def sound_group_set_pinned_listener_index(
    lib: MaLib, grp: HandleArg["sound_group"], index: UInt32
):
    lib.call["ma_shim_sound_group_set_pinned_listener_index", NoneType](grp.raw, index)


def sound_group_get_pinned_listener_index(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> UInt32:
    return lib.call["ma_shim_sound_group_get_pinned_listener_index", UInt32](grp.raw)


def sound_group_get_listener_index(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> UInt32:
    return lib.call["ma_shim_sound_group_get_listener_index", UInt32](grp.raw)


# ---- fade ----


def sound_group_set_fade_in_pcm_frames(
    lib: MaLib,
    grp: HandleArg["sound_group"],
    vol_beg: Float32,
    vol_end: Float32,
    len_frames: UInt64,
):
    lib.call["ma_shim_sound_group_set_fade_in_pcm_frames", NoneType](
        grp.raw, vol_beg, vol_end, len_frames
    )


def sound_group_set_fade_in_milliseconds(
    lib: MaLib,
    grp: HandleArg["sound_group"],
    vol_beg: Float32,
    vol_end: Float32,
    len_ms: UInt64,
):
    lib.call["ma_shim_sound_group_set_fade_in_milliseconds", NoneType](
        grp.raw, vol_beg, vol_end, len_ms
    )


def sound_group_get_current_fade_volume(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Float32:
    return lib.call["ma_shim_sound_group_get_current_fade_volume", Float32](grp.raw)


# ---- start/stop time scheduling ----


def sound_group_set_start_time_in_pcm_frames(
    lib: MaLib, grp: HandleArg["sound_group"], abs_time: UInt64
):
    lib.call["ma_shim_sound_group_set_start_time_in_pcm_frames", NoneType](
        grp.raw, abs_time
    )


def sound_group_set_start_time_in_milliseconds(
    lib: MaLib, grp: HandleArg["sound_group"], abs_time: UInt64
):
    lib.call["ma_shim_sound_group_set_start_time_in_milliseconds", NoneType](
        grp.raw, abs_time
    )


def sound_group_set_stop_time_in_pcm_frames(
    lib: MaLib, grp: HandleArg["sound_group"], abs_time: UInt64
):
    lib.call["ma_shim_sound_group_set_stop_time_in_pcm_frames", NoneType](
        grp.raw, abs_time
    )


def sound_group_set_stop_time_in_milliseconds(
    lib: MaLib, grp: HandleArg["sound_group"], abs_time: UInt64
):
    lib.call["ma_shim_sound_group_set_stop_time_in_milliseconds", NoneType](
        grp.raw, abs_time
    )


# ---- engine back-reference, config, init_ex ----


def sound_group_get_engine(
    lib: MaLib, grp: HandleArg["sound_group"]
) -> Optional[Handle["engine"]]:
    """The shim handle of the engine the group belongs to (null if not initialised)."""
    return live["engine"](lib.call[
        "ma_shim_sound_group_get_engine", COpaquePtr
    ](grp.raw))


def sound_group_config_alloc(lib: MaLib) -> Optional[Handle["sound_group_config"]]:
    return live["sound_group_config"](lib.call[
        "ma_shim_sound_group_config_alloc", COpaquePtr
    ]())


def sound_group_config_free(lib: MaLib, cfg: HandleArg["sound_group_config"]):
    lib.call["ma_shim_sound_group_config_free", NoneType](cfg.raw)


def sound_group_config_init(
    lib: MaLib, cfg: HandleArg["sound_group_config"]
) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_group_config_init", Int32](cfg.raw))


def sound_group_config_init_for_engine(
    lib: MaLib,
    cfg: HandleArg["sound_group_config"],
    engine: HandleArg["engine"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_config_init_for_engine", Int32](
            cfg.raw, engine.raw
        )
    )


def sound_group_config_set_flags(
    lib: MaLib, cfg: HandleArg["sound_group_config"], flags: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_config_set_flags", Int32](cfg.raw, flags)
    )


def sound_group_config_set_parent(
    lib: MaLib,
    cfg: HandleArg["sound_group_config"],
    parent: HandleArg["sound_group"],
    input_bus: UInt32,
) -> MaResult:
    """Attach the new group to a parent group's input bus (null parent clears)."""
    return MaResult(
        lib.call["ma_shim_sound_group_config_set_parent", Int32](
            cfg.raw, parent.raw, input_bus
        )
    )


def sound_group_config_set_channels(
    lib: MaLib,
    cfg: HandleArg["sound_group_config"],
    channels_in: UInt32,
    channels_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_config_set_channels", Int32](
            cfg.raw, channels_in, channels_out
        )
    )


def sound_group_config_set_volume_smooth_time(
    lib: MaLib, cfg: HandleArg["sound_group_config"], frames: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_config_set_volume_smooth_time", Int32](
            cfg.raw, frames
        )
    )


def sound_group_init_ex(
    lib: MaLib,
    grp: HandleArg["sound_group"],
    engine: HandleArg["engine"],
    cfg: HandleArg["sound_group_config"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_group_init_ex", Int32](grp.raw, engine.raw, cfg.raw)
    )
