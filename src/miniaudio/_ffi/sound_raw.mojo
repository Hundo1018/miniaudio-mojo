"""Binding layer: raw 1:1 wrappers over the sound shim functions.

Mirrors decoder_raw.mojo. A sound is initialised against an engine handle
(resolved C-side via shimint_engine_ptr). Policy-free; all lifecycle/error
policy lives in the API layer (sound.mojo).
"""

from miniaudio._cptr import AnyNodeArg, COpaquePtr, Handle, HandleArg, live, NULL, nullable, OpaquePtr

from miniaudio._ffi.stream_raw import stream_leak, stream_reclaim
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._sound_types import SoundEndHandler


@fieldwise_init
struct Vec3(Copyable, Movable):
    """Raw (x, y, z) triple for shim getters returning an ma_vec3f."""

    var x: Float32
    var y: Float32
    var z: Float32


@fieldwise_init
struct MaSeconds(Copyable, Movable):
    """Raw (result_code, value) pair for shim calls with a float out-param."""

    var result: MaResult
    var value: Float32


@fieldwise_init
struct MaDataFormat(Copyable, Movable):
    """Raw (result_code, format, channels, sample_rate) tuple for get_data_format."""

    var result: MaResult
    var format: Int
    var channels: UInt32
    var sample_rate: UInt32


@fieldwise_init
struct MaCone(Copyable, Movable):
    """Raw (inner_angle, outer_angle, outer_gain) triple for get_cone."""

    var inner_angle: Float32
    var outer_angle: Float32
    var outer_gain: Float32


def sound_alloc(lib: MaLib) -> Optional[Handle["sound"]]:
    return live["sound"](lib.call[
        "ma_shim_sound_alloc", COpaquePtr
    ]())


def sound_free(lib: MaLib, snd: HandleArg["sound"]):
    lib.call["ma_shim_sound_free", NoneType](snd.raw)


def sound_init_from_file(
    lib: MaLib,
    snd: HandleArg["sound"],
    engine: HandleArg["engine"],
    path: String,
    flags: UInt32,
) -> MaResult:
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_sound_init_from_file", Int32](
            snd.raw, engine.raw, nullable(path_c.as_bytes().unsafe_ptr()), flags
        )
    )


def sound_uninit(lib: MaLib, snd: HandleArg["sound"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_uninit", Int32](snd.raw))


def sound_start(lib: MaLib, snd: HandleArg["sound"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_start", Int32](snd.raw))


def sound_stop(lib: MaLib, snd: HandleArg["sound"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_stop", Int32](snd.raw))


def sound_set_volume(lib: MaLib, snd: HandleArg["sound"], volume: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_set_volume", Int32](snd.raw, volume))


def sound_get_volume(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_volume", Float32](snd.raw)


def sound_set_pan(lib: MaLib, snd: HandleArg["sound"], pan: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_set_pan", Int32](snd.raw, pan))


def sound_get_pan(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_pan", Float32](snd.raw)


def sound_set_pitch(lib: MaLib, snd: HandleArg["sound"], pitch: Float32) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_set_pitch", Int32](snd.raw, pitch))


def sound_get_pitch(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_pitch", Float32](snd.raw)


def sound_set_looping(lib: MaLib, snd: HandleArg["sound"], looping: Bool) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_set_looping", Int32](
            snd.raw, Int32(1) if looping else Int32(0)
        )
    )


def sound_is_looping(lib: MaLib, snd: HandleArg["sound"]) -> Int:
    return Int(lib.call["ma_shim_sound_is_looping", Int32](snd.raw))


def sound_is_playing(lib: MaLib, snd: HandleArg["sound"]) -> Int:
    return Int(lib.call["ma_shim_sound_is_playing", Int32](snd.raw))


def sound_at_end(lib: MaLib, snd: HandleArg["sound"]) -> Int:
    return Int(lib.call["ma_shim_sound_at_end", Int32](snd.raw))


def sound_set_spatialization_enabled(
    lib: MaLib, snd: HandleArg["sound"], enabled: Bool
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_set_spatialization_enabled", Int32](
            snd.raw, Int32(1) if enabled else Int32(0)
        )
    )


def sound_is_spatialization_enabled(
    lib: MaLib, snd: HandleArg["sound"]
) -> Int:
    return Int(lib.call["ma_shim_sound_is_spatialization_enabled", Int32](snd.raw))


def sound_seek_to_pcm_frame(
    lib: MaLib, snd: HandleArg["sound"], frame_index: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_seek_to_pcm_frame", Int32](snd.raw, frame_index)
    )


def sound_get_cursor_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_sound_get_cursor_in_pcm_frames", Int32](
            snd.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def sound_get_length_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"]
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_sound_get_length_in_pcm_frames", Int32](
            snd.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def sound_seek_to_second(
    lib: MaLib, snd: HandleArg["sound"], seek_point: Float32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_seek_to_second", Int32](snd.raw, seek_point)
    )


def sound_get_cursor_in_seconds(
    lib: MaLib, snd: HandleArg["sound"]
) -> MaSeconds:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_sound_get_cursor_in_seconds", Int32](
            snd.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaSeconds(code, holder[0])


def sound_get_length_in_seconds(
    lib: MaLib, snd: HandleArg["sound"]
) -> MaSeconds:
    var holder = [Float32(0)]
    var code = MaResult(
        lib.call["ma_shim_sound_get_length_in_seconds", Int32](
            snd.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaSeconds(code, holder[0])


def sound_get_data_format(
    lib: MaLib, snd: HandleArg["sound"]
) -> MaDataFormat:
    var fmt = [Int32(0)]
    var ch = [UInt32(0)]
    var sr = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_sound_get_data_format", Int32](
            snd.raw, nullable(fmt.unsafe_ptr()), nullable(ch.unsafe_ptr()), nullable(sr.unsafe_ptr())
        )
    )
    return MaDataFormat(code, Int(fmt[0]), ch[0], sr[0])


# ---- spatialization property accessors ----


def sound_set_position(
    lib: MaLib, snd: HandleArg["sound"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_set_position", NoneType](snd.raw, x, y, z)


def sound_get_position(lib: MaLib, snd: HandleArg["sound"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_get_position", NoneType](
        snd.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_set_direction(
    lib: MaLib, snd: HandleArg["sound"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_set_direction", NoneType](snd.raw, x, y, z)


def sound_get_direction(lib: MaLib, snd: HandleArg["sound"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_get_direction", NoneType](
        snd.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_get_direction_to_listener(
    lib: MaLib, snd: HandleArg["sound"]
) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_get_direction_to_listener", NoneType](
        snd.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_set_velocity(
    lib: MaLib, snd: HandleArg["sound"], x: Float32, y: Float32, z: Float32
):
    lib.call["ma_shim_sound_set_velocity", NoneType](snd.raw, x, y, z)


def sound_get_velocity(lib: MaLib, snd: HandleArg["sound"]) -> Vec3:
    var xs = [Float32(0)]
    var ys = [Float32(0)]
    var zs = [Float32(0)]
    lib.call["ma_shim_sound_get_velocity", NoneType](
        snd.raw, nullable(xs.unsafe_ptr()), nullable(ys.unsafe_ptr()), nullable(zs.unsafe_ptr())
    )
    return Vec3(xs[0], ys[0], zs[0])


def sound_set_attenuation_model(
    lib: MaLib, snd: HandleArg["sound"], model: UInt32
):
    lib.call["ma_shim_sound_set_attenuation_model", NoneType](snd.raw, model)


def sound_get_attenuation_model(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt32:
    return lib.call["ma_shim_sound_get_attenuation_model", UInt32](snd.raw)


def sound_set_positioning(
    lib: MaLib, snd: HandleArg["sound"], positioning: UInt32
):
    lib.call["ma_shim_sound_set_positioning", NoneType](snd.raw, positioning)


def sound_get_positioning(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt32:
    return lib.call["ma_shim_sound_get_positioning", UInt32](snd.raw)


def sound_set_rolloff(
    lib: MaLib, snd: HandleArg["sound"], rolloff: Float32
):
    lib.call["ma_shim_sound_set_rolloff", NoneType](snd.raw, rolloff)


def sound_get_rolloff(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_rolloff", Float32](snd.raw)


def sound_set_min_gain(
    lib: MaLib, snd: HandleArg["sound"], min_gain: Float32
):
    lib.call["ma_shim_sound_set_min_gain", NoneType](snd.raw, min_gain)


def sound_get_min_gain(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_min_gain", Float32](snd.raw)


def sound_set_max_gain(
    lib: MaLib, snd: HandleArg["sound"], max_gain: Float32
):
    lib.call["ma_shim_sound_set_max_gain", NoneType](snd.raw, max_gain)


def sound_get_max_gain(lib: MaLib, snd: HandleArg["sound"]) -> Float32:
    return lib.call["ma_shim_sound_get_max_gain", Float32](snd.raw)


def sound_set_min_distance(
    lib: MaLib, snd: HandleArg["sound"], min_distance: Float32
):
    lib.call["ma_shim_sound_set_min_distance", NoneType](snd.raw, min_distance)


def sound_get_min_distance(
    lib: MaLib, snd: HandleArg["sound"]
) -> Float32:
    return lib.call["ma_shim_sound_get_min_distance", Float32](snd.raw)


def sound_set_max_distance(
    lib: MaLib, snd: HandleArg["sound"], max_distance: Float32
):
    lib.call["ma_shim_sound_set_max_distance", NoneType](snd.raw, max_distance)


def sound_get_max_distance(
    lib: MaLib, snd: HandleArg["sound"]
) -> Float32:
    return lib.call["ma_shim_sound_get_max_distance", Float32](snd.raw)


def sound_set_cone(
    lib: MaLib,
    snd: HandleArg["sound"],
    inner_angle: Float32,
    outer_angle: Float32,
    outer_gain: Float32,
):
    lib.call["ma_shim_sound_set_cone", NoneType](
        snd.raw, inner_angle, outer_angle, outer_gain
    )


def sound_get_cone(lib: MaLib, snd: HandleArg["sound"]) -> MaCone:
    var inner = [Float32(0)]
    var outer = [Float32(0)]
    var gain = [Float32(0)]
    lib.call["ma_shim_sound_get_cone", NoneType](
        snd.raw, nullable(inner.unsafe_ptr()), nullable(outer.unsafe_ptr()), nullable(gain.unsafe_ptr())
    )
    return MaCone(inner[0], outer[0], gain[0])


def sound_set_doppler_factor(
    lib: MaLib, snd: HandleArg["sound"], factor: Float32
):
    lib.call["ma_shim_sound_set_doppler_factor", NoneType](snd.raw, factor)


def sound_get_doppler_factor(
    lib: MaLib, snd: HandleArg["sound"]
) -> Float32:
    return lib.call["ma_shim_sound_get_doppler_factor", Float32](snd.raw)


def sound_set_directional_attenuation_factor(
    lib: MaLib, snd: HandleArg["sound"], factor: Float32
):
    lib.call["ma_shim_sound_set_directional_attenuation_factor", NoneType](
        snd.raw, factor
    )


def sound_get_directional_attenuation_factor(
    lib: MaLib, snd: HandleArg["sound"]
) -> Float32:
    return lib.call[
        "ma_shim_sound_get_directional_attenuation_factor", Float32
    ](snd.raw)


def sound_set_pan_mode(
    lib: MaLib, snd: HandleArg["sound"], pan_mode: UInt32
):
    lib.call["ma_shim_sound_set_pan_mode", NoneType](snd.raw, pan_mode)


def sound_get_pan_mode(lib: MaLib, snd: HandleArg["sound"]) -> UInt32:
    return lib.call["ma_shim_sound_get_pan_mode", UInt32](snd.raw)


def sound_set_pinned_listener_index(
    lib: MaLib, snd: HandleArg["sound"], index: UInt32
):
    lib.call["ma_shim_sound_set_pinned_listener_index", NoneType](snd.raw, index)


def sound_get_pinned_listener_index(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt32:
    return lib.call["ma_shim_sound_get_pinned_listener_index", UInt32](snd.raw)


def sound_get_listener_index(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt32:
    return lib.call["ma_shim_sound_get_listener_index", UInt32](snd.raw)


# ---- fade ----


def sound_set_fade_in_pcm_frames(
    lib: MaLib,
    snd: HandleArg["sound"],
    vol_beg: Float32,
    vol_end: Float32,
    len_frames: UInt64,
):
    lib.call["ma_shim_sound_set_fade_in_pcm_frames", NoneType](
        snd.raw, vol_beg, vol_end, len_frames
    )


def sound_set_fade_in_milliseconds(
    lib: MaLib,
    snd: HandleArg["sound"],
    vol_beg: Float32,
    vol_end: Float32,
    len_ms: UInt64,
):
    lib.call["ma_shim_sound_set_fade_in_milliseconds", NoneType](
        snd.raw, vol_beg, vol_end, len_ms
    )


def sound_set_fade_start_in_pcm_frames(
    lib: MaLib,
    snd: HandleArg["sound"],
    vol_beg: Float32,
    vol_end: Float32,
    len_frames: UInt64,
    abs_time_frames: UInt64,
):
    lib.call["ma_shim_sound_set_fade_start_in_pcm_frames", NoneType](
        snd.raw, vol_beg, vol_end, len_frames, abs_time_frames
    )


def sound_set_fade_start_in_milliseconds(
    lib: MaLib,
    snd: HandleArg["sound"],
    vol_beg: Float32,
    vol_end: Float32,
    len_ms: UInt64,
    abs_time_ms: UInt64,
):
    lib.call["ma_shim_sound_set_fade_start_in_milliseconds", NoneType](
        snd.raw, vol_beg, vol_end, len_ms, abs_time_ms
    )


def sound_get_current_fade_volume(
    lib: MaLib, snd: HandleArg["sound"]
) -> Float32:
    return lib.call["ma_shim_sound_get_current_fade_volume", Float32](snd.raw)


def sound_reset_fade(lib: MaLib, snd: HandleArg["sound"]):
    lib.call["ma_shim_sound_reset_fade", NoneType](snd.raw)


# ---- start/stop time scheduling ----


def sound_set_start_time_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"], abs_time: UInt64
):
    lib.call["ma_shim_sound_set_start_time_in_pcm_frames", NoneType](
        snd.raw, abs_time
    )


def sound_set_start_time_in_milliseconds(
    lib: MaLib, snd: HandleArg["sound"], abs_time: UInt64
):
    lib.call["ma_shim_sound_set_start_time_in_milliseconds", NoneType](
        snd.raw, abs_time
    )


def sound_set_stop_time_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"], abs_time: UInt64
):
    lib.call["ma_shim_sound_set_stop_time_in_pcm_frames", NoneType](
        snd.raw, abs_time
    )


def sound_set_stop_time_in_milliseconds(
    lib: MaLib, snd: HandleArg["sound"], abs_time: UInt64
):
    lib.call["ma_shim_sound_set_stop_time_in_milliseconds", NoneType](
        snd.raw, abs_time
    )


def sound_set_stop_time_with_fade_in_pcm_frames(
    lib: MaLib,
    snd: HandleArg["sound"],
    stop_time: UInt64,
    fade_len: UInt64,
):
    lib.call["ma_shim_sound_set_stop_time_with_fade_in_pcm_frames", NoneType](
        snd.raw, stop_time, fade_len
    )


def sound_set_stop_time_with_fade_in_milliseconds(
    lib: MaLib,
    snd: HandleArg["sound"],
    stop_time: UInt64,
    fade_len: UInt64,
):
    lib.call[
        "ma_shim_sound_set_stop_time_with_fade_in_milliseconds", NoneType
    ](snd.raw, stop_time, fade_len)


def sound_stop_with_fade_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"], fade_len: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_stop_with_fade_in_pcm_frames", Int32](
            snd.raw, fade_len
        )
    )


def sound_stop_with_fade_in_milliseconds(
    lib: MaLib, snd: HandleArg["sound"], fade_len: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_stop_with_fade_in_milliseconds", Int32](
            snd.raw, fade_len
        )
    )


def sound_reset_start_time(lib: MaLib, snd: HandleArg["sound"]):
    lib.call["ma_shim_sound_reset_start_time", NoneType](snd.raw)


def sound_reset_stop_time(lib: MaLib, snd: HandleArg["sound"]):
    lib.call["ma_shim_sound_reset_stop_time", NoneType](snd.raw)


def sound_reset_stop_time_and_fade(
    lib: MaLib, snd: HandleArg["sound"]
):
    lib.call["ma_shim_sound_reset_stop_time_and_fade", NoneType](snd.raw)


def sound_get_time_in_pcm_frames(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt64:
    return lib.call["ma_shim_sound_get_time_in_pcm_frames", UInt64](snd.raw)


def sound_get_time_in_milliseconds(
    lib: MaLib, snd: HandleArg["sound"]
) -> UInt64:
    return lib.call["ma_shim_sound_get_time_in_milliseconds", UInt64](snd.raw)


def sound_init_copy(
    lib: MaLib,
    snd: HandleArg["sound"],
    engine: HandleArg["engine"],
    existing: HandleArg["sound"],
    flags: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_init_copy", Int32](
            snd.raw, engine.raw, existing.raw, flags
        )
    )


# ---- init from a data source, engine back-reference ----


def sound_init_from_data_source(
    lib: MaLib,
    snd: HandleArg["sound"],
    engine: HandleArg["engine"],
    data_source: HandleArg["data_source"],
    flags: UInt32,
) -> MaResult:
    """The data source must outlive the sound; a borrowed view is refused."""
    return MaResult(
        lib.call["ma_shim_sound_init_from_data_source", Int32](
            snd.raw, engine.raw, data_source.raw, flags
        )
    )


def sound_get_engine(
    lib: MaLib, snd: HandleArg["sound"]
) -> Optional[Handle["engine"]]:
    """The shim handle of the engine the sound belongs to (null if not initialised)."""
    return live["engine"](lib.call["ma_shim_sound_get_engine", COpaquePtr](snd.raw))


# ---- ma_sound_config behind a handle ----


def sound_config_alloc(lib: MaLib) -> Optional[Handle["sound_config"]]:
    return live["sound_config"](lib.call[
        "ma_shim_sound_config_alloc", COpaquePtr
    ]())


def sound_config_free(lib: MaLib, cfg: HandleArg["sound_config"]):
    lib.call["ma_shim_sound_config_free", NoneType](cfg.raw)


def sound_config_init(lib: MaLib, cfg: HandleArg["sound_config"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_config_init", Int32](cfg.raw))


def sound_config_init_for_engine(
    lib: MaLib,
    cfg: HandleArg["sound_config"],
    engine: HandleArg["engine"],
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_init_for_engine", Int32](cfg.raw, engine.raw)
    )


def sound_config_set_file_path(
    lib: MaLib, cfg: HandleArg["sound_config"], path: String
) -> MaResult:
    var path_c = path + "\x00"
    return MaResult(
        lib.call["ma_shim_sound_config_set_file_path", Int32](
            cfg.raw, nullable(path_c.as_bytes().unsafe_ptr())
        )
    )


def sound_config_clear_file_path(
    lib: MaLib, cfg: HandleArg["sound_config"]
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_file_path", Int32](
            cfg.raw, NULL
        )
    )


def sound_config_set_data_source(
    lib: MaLib,
    cfg: HandleArg["sound_config"],
    data_source: HandleArg["data_source"],
) -> MaResult:
    """A null data source clears it; a borrowed view is refused."""
    return MaResult(
        lib.call["ma_shim_sound_config_set_data_source", Int32](
            cfg.raw, data_source.raw
        )
    )


def sound_config_set_initial_attachment_group(
    lib: MaLib,
    cfg: HandleArg["sound_config"],
    group: HandleArg["sound_group"],
    input_bus: UInt32,
) -> MaResult:
    """Attach the new sound to a sound group's input bus (null group clears)."""
    return MaResult(
        lib.call["ma_shim_sound_config_set_initial_attachment_group", Int32](
            cfg.raw, group.raw, input_bus
        )
    )


def sound_config_set_initial_attachment_node(
    lib: MaLib,
    cfg: HandleArg["sound_config"],
    node: AnyNodeArg,
    input_bus: UInt32,
) -> MaResult:
    """Attach the new sound to any shim node's input bus (null node clears)."""
    return MaResult(
        lib.call["ma_shim_sound_config_set_initial_attachment_node", Int32](
            cfg.raw, node.raw, input_bus
        )
    )


def sound_config_set_flags(
    lib: MaLib, cfg: HandleArg["sound_config"], flags: UInt32
) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_config_set_flags", Int32](cfg.raw, flags))


def sound_config_set_channels(
    lib: MaLib,
    cfg: HandleArg["sound_config"],
    channels_in: UInt32,
    channels_out: UInt32,
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_channels", Int32](
            cfg.raw, channels_in, channels_out
        )
    )


def sound_config_set_volume_smooth_time(
    lib: MaLib, cfg: HandleArg["sound_config"], frames: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_volume_smooth_time", Int32](
            cfg.raw, frames
        )
    )


def sound_config_set_mono_expansion_mode(
    lib: MaLib, cfg: HandleArg["sound_config"], mode: Int
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_mono_expansion_mode", Int32](
            cfg.raw, Int32(mode)
        )
    )


def sound_config_set_initial_seek_point(
    lib: MaLib, cfg: HandleArg["sound_config"], frame: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_initial_seek_point", Int32](
            cfg.raw, frame
        )
    )


def sound_config_set_range(
    lib: MaLib, cfg: HandleArg["sound_config"], beg: UInt64, end: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_range", Int32](cfg.raw, beg, end)
    )


def sound_config_set_loop_point(
    lib: MaLib, cfg: HandleArg["sound_config"], beg: UInt64, end: UInt64
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_sound_config_set_loop_point", Int32](cfg.raw, beg, end)
    )


def sound_init_ex(
    lib: MaLib,
    snd: HandleArg["sound"],
    engine: HandleArg["engine"],
    cfg: HandleArg["sound_config"],
) -> MaResult:
    """Init from a config (file path, data source, or neither: a group-like sound)."""
    return MaResult(
        lib.call["ma_shim_sound_init_ex", Int32](snd.raw, engine.raw, cfg.raw)
    )


# ---- end callback (ma_sound_set_end_callback) ----
#
# miniaudio calls back with (void* user, ma_sound*); the shim keeps one C trampoline
# registered with miniaudio and forwards `user` to the function pointer handed over
# here. `end_tramp[H]` / `end_drop[H]` are generic instances: C stores their
# addresses and calls them later, from the audio thread, and each knows its own
# handler type `H`. Neither may raise.


def sound_end_tramp[H: SoundEndHandler](user: OpaquePtr):
    user.unsafe_bitcast[H]()[].on_end()


def sound_end_drop[H: SoundEndHandler](user: OpaquePtr):
    stream_reclaim(user.unsafe_bitcast[H]())


def sound_set_end_callback[H: SoundEndHandler](
    lib: MaLib, snd: HandleArg["sound"], var handler: H
) -> MaResult:
    """Moves `handler` to the heap and makes it the sound's end handler.

    On success the shim owns it (and destroys it, exactly once, when it is replaced
    or cleared or the sound goes away). On failure it is destroyed here.
    """
    var user: OpaquePtr = stream_leak(handler^).unsafe_bitcast[NoneType]()
    var code = MaResult(
        lib.call["ma_shim_sound_set_end_callback", Int32](
            snd.raw, sound_end_tramp[H], sound_end_drop[H], user
        )
    )
    if code != MaResult.SUCCESS:
        sound_end_drop[H](user)
    return code


def sound_clear_end_callback(lib: MaLib, snd: HandleArg["sound"]) -> MaResult:
    return MaResult(lib.call["ma_shim_sound_clear_end_callback", Int32](snd.raw))
