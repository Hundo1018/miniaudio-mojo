"""Spatialization enums and the end-handler trait shared by sounds and sound groups (Layer 3).

These live in their own module so `sound` and `sound_group` can depend on each
other's types without an import cycle (a `Sound` is built from a `SoundConfig`
that can route it into a `SoundGroup`, and a `SoundGroup` shares these enums).
`miniaudio.sound` re-exports every name here, so existing imports keep working.
"""

from std.os import abort


enum AttenuationModel(Equatable, ImplicitlyCopyable, Writable):
    """Spatial distance attenuation model. Codes match ma_attenuation_model."""

    case NONE
    case INVERSE
    case LINEAR
    case EXPONENTIAL

    def code(self) -> UInt32:
        """The C value."""
        match self:
            case .NONE:
                return 0
            case .INVERSE:
                return 1
            case .LINEAR:
                return 2
            case .EXPONENTIAL:
                return 3

    @staticmethod
    def from_code(code: UInt32) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .NONE
            case 1:
                return .INVERSE
            case 2:
                return .LINEAR
            case 3:
                return .EXPONENTIAL
            case _:
                abort(String("AttenuationModel: no case for the C value ", code))


comptime ATTENUATION_NONE = AttenuationModel.NONE
comptime ATTENUATION_INVERSE = AttenuationModel.INVERSE
comptime ATTENUATION_LINEAR = AttenuationModel.LINEAR
comptime ATTENUATION_EXPONENTIAL = AttenuationModel.EXPONENTIAL


enum Positioning(Equatable, ImplicitlyCopyable, Writable):
    """Spatial positioning mode. Codes match ma_positioning."""

    case ABSOLUTE
    case RELATIVE

    def code(self) -> UInt32:
        """The C value."""
        match self:
            case .ABSOLUTE:
                return 0
            case .RELATIVE:
                return 1

    @staticmethod
    def from_code(code: UInt32) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .ABSOLUTE
            case 1:
                return .RELATIVE
            case _:
                abort(String("Positioning: no case for the C value ", code))


comptime POSITIONING_ABSOLUTE = Positioning.ABSOLUTE
comptime POSITIONING_RELATIVE = Positioning.RELATIVE


enum PanMode(Equatable, ImplicitlyCopyable, Writable):
    """Stereo pan mode. Codes match ma_pan_mode."""

    case BALANCE
    case PAN

    def code(self) -> UInt32:
        """The C value."""
        match self:
            case .BALANCE:
                return 0
            case .PAN:
                return 1

    @staticmethod
    def from_code(code: UInt32) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .BALANCE
            case 1:
                return .PAN
            case _:
                abort(String("PanMode: no case for the C value ", code))


comptime PAN_MODE_BALANCE = PanMode.BALANCE
comptime PAN_MODE_PAN = PanMode.PAN


# ---- ma_sound_flags: OR them together for `flags=` ----
comptime SOUND_FLAG_STREAM = UInt32(0x00000001)
comptime SOUND_FLAG_DECODE = UInt32(0x00000002)
comptime SOUND_FLAG_ASYNC = UInt32(0x00000004)
comptime SOUND_FLAG_WAIT_INIT = UInt32(0x00000008)
comptime SOUND_FLAG_UNKNOWN_LENGTH = UInt32(0x00000010)
comptime SOUND_FLAG_LOOPING = UInt32(0x00000020)
comptime SOUND_FLAG_NO_DEFAULT_ATTACHMENT = UInt32(0x00001000)
comptime SOUND_FLAG_NO_PITCH = UInt32(0x00002000)
comptime SOUND_FLAG_NO_SPATIALIZATION = UInt32(0x00004000)

# ---- sentinels used by ma_sound_config ----
# `channels_out` value meaning "use the data source's channel count".
comptime SOUND_SOURCE_CHANNEL_COUNT = UInt32(0xFFFFFFFF)
# `end` of a range / loop point meaning "to the end of the source".
comptime FRAME_RANGE_END = UInt64(0xFFFFFFFFFFFFFFFF)


# ---- end handler (ma_sound_set_end_callback) ----


trait SoundEndHandler(Movable, Deinitable):
    """Your own code, run when a sound reaches its end (`Sound.set_end_callback`).

    The sound takes the handler (it lives on the heap) and calls `on_end` from the
    **audio thread**: the thread miniaudio mixes on, or whichever thread is pulling
    frames from the engine. So keep it short and non-blocking -- bump an atomic,
    push to a lock-free queue, set a flag -- and do not touch the sound it belongs
    to from inside it (restarting, uninitialising or re-attaching a handler there
    deadlocks or corrupts it). Have another thread act on what you signalled.

    `on_end` cannot raise: there is no one to catch it on the audio thread.
    The handler is destroyed exactly once, never while `on_end` runs: when it is
    replaced, cleared, or the sound is dropped.
    """

    def on_end(mut self):
        """The sound reached its end. Runs on the audio thread."""
        ...
