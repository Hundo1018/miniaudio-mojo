"""The mode parameters and flag sets of the API layer, one type each, so one is not accepted for another.

`code()` / `bits` give the C value; only the calls into the raw layer need it. Enums with other uses live with
their module: `SampleFormat` (decoder), `AttenuationModel`, `Positioning`, `PanMode` (_sound_types).
"""

from std.os import abort


enum DeviceType(Equatable, ImplicitlyCopyable, Writable):
    """What a device does. Codes match ma_device_type."""

    case PLAYBACK
    case CAPTURE
    case DUPLEX
    case LOOPBACK

    def code(self) -> Int:
        """The C value."""
        match self:
            case .PLAYBACK:
                return 1
            case .CAPTURE:
                return 2
            case .DUPLEX:
                return 3
            case .LOOPBACK:
                return 4

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 1:
                return .PLAYBACK
            case 2:
                return .CAPTURE
            case 3:
                return .DUPLEX
            case 4:
                return .LOOPBACK
            case _:
                abort(String("DeviceType: no case for the C value ", code))


enum DeviceState(Equatable, ImplicitlyCopyable, Writable):
    """Where a device is in its life. Codes match ma_device_state."""

    case UNINITIALIZED
    case STOPPED
    case STARTED
    case STARTING
    case STOPPING

    def code(self) -> Int:
        """The C value."""
        match self:
            case .UNINITIALIZED:
                return 0
            case .STOPPED:
                return 1
            case .STARTED:
                return 2
            case .STARTING:
                return 3
            case .STOPPING:
                return 4

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .UNINITIALIZED
            case 1:
                return .STOPPED
            case 2:
                return .STARTED
            case 3:
                return .STARTING
            case 4:
                return .STOPPING
            case _:
                abort(String("DeviceState: no case for the C value ", code))


enum Backend(Equatable, ImplicitlyCopyable, Writable):
    """The audio system a context runs on. Codes match ma_backend."""

    case WASAPI
    case DSOUND
    case WINMM
    case COREAUDIO
    case SNDIO
    case AUDIO4
    case OSS
    case PULSEAUDIO
    case ALSA
    case JACK
    case AAUDIO
    case OPENSL
    case WEBAUDIO
    case CUSTOM
    case NULL

    def code(self) -> Int:
        """The C value."""
        match self:
            case .WASAPI:
                return 0
            case .DSOUND:
                return 1
            case .WINMM:
                return 2
            case .COREAUDIO:
                return 3
            case .SNDIO:
                return 4
            case .AUDIO4:
                return 5
            case .OSS:
                return 6
            case .PULSEAUDIO:
                return 7
            case .ALSA:
                return 8
            case .JACK:
                return 9
            case .AAUDIO:
                return 10
            case .OPENSL:
                return 11
            case .WEBAUDIO:
                return 12
            case .CUSTOM:
                return 13
            case .NULL:
                return 14

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .WASAPI
            case 1:
                return .DSOUND
            case 2:
                return .WINMM
            case 3:
                return .COREAUDIO
            case 4:
                return .SNDIO
            case 5:
                return .AUDIO4
            case 6:
                return .OSS
            case 7:
                return .PULSEAUDIO
            case 8:
                return .ALSA
            case 9:
                return .JACK
            case 10:
                return .AAUDIO
            case 11:
                return .OPENSL
            case 12:
                return .WEBAUDIO
            case 13:
                return .CUSTOM
            case 14:
                return .NULL
            case _:
                abort(String("Backend: no case for the C value ", code))


enum PerformanceProfile(Equatable, ImplicitlyCopyable, Writable):
    """What the default buffer size favours. Codes match ma_performance_profile."""

    case LOW_LATENCY
    case CONSERVATIVE

    def code(self) -> Int:
        """The C value."""
        match self:
            case .LOW_LATENCY:
                return 0
            case .CONSERVATIVE:
                return 1

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .LOW_LATENCY
            case 1:
                return .CONSERVATIVE
            case _:
                abort(String("PerformanceProfile: no case for the C value ", code))


enum NodeState(Equatable, ImplicitlyCopyable, Writable):
    """Whether a node produces output. Codes match ma_node_state."""

    case STARTED
    case STOPPED

    def code(self) -> Int:
        """The C value."""
        match self:
            case .STARTED:
                return 0
            case .STOPPED:
                return 1

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .STARTED
            case 1:
                return .STOPPED
            case _:
                abort(String("NodeState: no case for the C value ", code))


enum SeekOrigin(Equatable, ImplicitlyCopyable, Writable):
    """What a seek offset counts from. Codes match ma_seek_origin."""

    case START
    case CURRENT
    case END

    def code(self) -> Int:
        """The C value."""
        match self:
            case .START:
                return 0
            case .CURRENT:
                return 1
            case .END:
                return 2

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .START
            case 1:
                return .CURRENT
            case 2:
                return .END
            case _:
                abort(String("SeekOrigin: no case for the C value ", code))


enum DitherMode(Equatable, ImplicitlyCopyable, Writable):
    """The noise added when a conversion loses precision. Codes match ma_dither_mode."""

    case NONE
    case RECTANGLE
    case TRIANGLE

    def code(self) -> Int:
        """The C value."""
        match self:
            case .NONE:
                return 0
            case .RECTANGLE:
                return 1
            case .TRIANGLE:
                return 2

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .NONE
            case 1:
                return .RECTANGLE
            case 2:
                return .TRIANGLE
            case _:
                abort(String("DitherMode: no case for the C value ", code))


enum MonoExpansionMode(Equatable, ImplicitlyCopyable, Writable):
    """Which channels a mono source goes to. Codes match ma_mono_expansion_mode."""

    case DUPLICATE
    case AVERAGE
    case STEREO_ONLY

    def code(self) -> Int:
        """The C value."""
        match self:
            case .DUPLICATE:
                return 0
            case .AVERAGE:
                return 1
            case .STEREO_ONLY:
                return 2

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .DUPLICATE
            case 1:
                return .AVERAGE
            case 2:
                return .STEREO_ONLY
            case _:
                abort(String("MonoExpansionMode: no case for the C value ", code))


enum StandardChannelMap(Equatable, ImplicitlyCopyable, Writable):
    """A standard speaker layout. MICROSOFT is miniaudio's default. Codes match ma_standard_channel_map."""

    case MICROSOFT
    case ALSA
    case RFC3551
    case FLAC
    case VORBIS
    case SOUND4
    case SNDIO

    def code(self) -> Int:
        """The C value."""
        match self:
            case .MICROSOFT:
                return 0
            case .ALSA:
                return 1
            case .RFC3551:
                return 2
            case .FLAC:
                return 3
            case .VORBIS:
                return 4
            case .SOUND4:
                return 5
            case .SNDIO:
                return 6

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .MICROSOFT
            case 1:
                return .ALSA
            case 2:
                return .RFC3551
            case 3:
                return .FLAC
            case 4:
                return .VORBIS
            case 5:
                return .SOUND4
            case 6:
                return .SNDIO
            case _:
                abort(String("StandardChannelMap: no case for the C value ", code))


enum NoiseType(Equatable, ImplicitlyCopyable, Writable):
    """The spectrum of a noise source. Codes match ma_noise_type."""

    case WHITE
    case PINK
    case BROWNIAN

    def code(self) -> Int:
        """The C value."""
        match self:
            case .WHITE:
                return 0
            case .PINK:
                return 1
            case .BROWNIAN:
                return 2

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .WHITE
            case 1:
                return .PINK
            case 2:
                return .BROWNIAN
            case _:
                abort(String("NoiseType: no case for the C value ", code))


enum WaveformType(Equatable, ImplicitlyCopyable, Writable):
    """The shape of a waveform. Codes match ma_waveform_type."""

    case SINE
    case SQUARE
    case TRIANGLE
    case SAWTOOTH

    def code(self) -> Int:
        """The C value."""
        match self:
            case .SINE:
                return 0
            case .SQUARE:
                return 1
            case .TRIANGLE:
                return 2
            case .SAWTOOTH:
                return 3

    @staticmethod
    def from_code(code: Int) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 0:
                return .SINE
            case 1:
                return .SQUARE
            case 2:
                return .TRIANGLE
            case 3:
                return .SAWTOOTH
            case _:
                abort(String("WaveformType: no case for the C value ", code))


enum LogLevel(Equatable, ImplicitlyCopyable, Writable):
    """How serious a log message is. Codes match ma_log_level."""

    case ERROR
    case WARNING
    case INFO
    case DEBUG

    def code(self) -> UInt32:
        """The C value."""
        match self:
            case .ERROR:
                return 1
            case .WARNING:
                return 2
            case .INFO:
                return 3
            case .DEBUG:
                return 4

    @staticmethod
    def from_code(code: UInt32) -> Self:
        """The case for a value read back from C. Aborts on one miniaudio.h does not have."""
        match code:
            case 1:
                return .ERROR
            case 2:
                return .WARNING
            case 3:
                return .INFO
            case 4:
                return .DEBUG
            case _:
                abort(String("LogLevel: no case for the C value ", code))


struct Flags[kind: StaticString](TrivialRegisterPassable, Equatable, Writable):
    """A set of C flag bits of one `kind`: `|` joins two sets, `in` asks for all bits of one. Empty by default."""

    var bits: UInt32

    def __init__(out self, bits: UInt32 = 0):
        self.bits = bits

    def __or__(self, other: Self) -> Self:
        return Self(self.bits | other.bits)

    def __contains__(self, other: Self) -> Bool:
        return self.bits & other.bits == other.bits

    def __eq__(self, other: Self) -> Bool:
        return self.bits == other.bits

    def write_to(self, mut writer: Some[Writer]):
        writer.write(Self.kind, " flags ", self.bits)


comptime SoundFlags = Flags["sound"]
"""ma_sound_flags"""

comptime SOUND_FLAG_STREAM = SoundFlags(0x1)
comptime SOUND_FLAG_DECODE = SoundFlags(0x2)
comptime SOUND_FLAG_ASYNC = SoundFlags(0x4)
comptime SOUND_FLAG_WAIT_INIT = SoundFlags(0x8)
comptime SOUND_FLAG_UNKNOWN_LENGTH = SoundFlags(0x10)
comptime SOUND_FLAG_LOOPING = SoundFlags(0x20)
comptime SOUND_FLAG_NO_DEFAULT_ATTACHMENT = SoundFlags(0x1000)
comptime SOUND_FLAG_NO_PITCH = SoundFlags(0x2000)
comptime SOUND_FLAG_NO_SPATIALIZATION = SoundFlags(0x4000)


comptime ResourceFlags = Flags["resource"]
"""ma_resource_manager_data_source_flags"""

comptime RESOURCE_FLAG_STREAM = ResourceFlags(0x1)
comptime RESOURCE_FLAG_DECODE = ResourceFlags(0x2)
comptime RESOURCE_FLAG_ASYNC = ResourceFlags(0x4)
comptime RESOURCE_FLAG_WAIT_INIT = ResourceFlags(0x8)
comptime RESOURCE_FLAG_UNKNOWN_LENGTH = ResourceFlags(0x10)
comptime RESOURCE_FLAG_LOOPING = ResourceFlags(0x20)
"""miniaudio 0.11.25 honours it for streams and async buffers; call `set_looping` on a buffer loaded inline."""


comptime OpenMode = Flags["open_mode"]
"""ma_open_mode_flags"""

comptime OPEN_MODE_READ = OpenMode(0x1)
comptime OPEN_MODE_WRITE = OpenMode(0x2)


comptime JobQueueFlags = Flags["job_queue"]
"""ma_job_queue_flags"""

comptime JOB_QUEUE_FLAG_NON_BLOCKING = JobQueueFlags(0x1)


comptime DataFormatFlags = Flags["data_format"]
"""MA_DATA_FORMAT_FLAG_*"""

comptime DATA_FORMAT_FLAG_EXCLUSIVE_MODE = DataFormatFlags(0x2)
