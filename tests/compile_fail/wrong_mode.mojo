"""The API layer takes no bare integer, and no other enum or flag set, for a mode or flags parameter."""

from miniaudio import DeviceType, NodeState, RESOURCE_FLAG_STREAM, SeekOrigin, SOUND_FLAG_DECODE, SOUND_FLAG_STREAM
from miniaudio.context import Vfs
from miniaudio.effect import Panner
from miniaudio.device import Device
from miniaudio.sound import SoundConfig


def modes(mut vfs: Vfs, device: Device, mut panner: Panner, mut config: SoundConfig) raises:
    vfs.seek(0, origin=.END)
    vfs.seek(0, origin=2)  # expect-error
    vfs.seek(0, origin=NodeState.STOPPED)  # expect-error
    _ = device.name(DeviceType.CAPTURE)
    _ = device.name(2)  # expect-error
    panner.set_mode(9)  # expect-error
    config.set_flags(SOUND_FLAG_STREAM | SOUND_FLAG_DECODE)
    config.set_flags(3)  # expect-error
    config.set_flags(SOUND_FLAG_STREAM | RESOURCE_FLAG_STREAM)  # expect-error


def main():
    pass
