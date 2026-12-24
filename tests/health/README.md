# This phone's own health checks

The generic checks come with lab-tools' part `health/suite` (the package lpoco-health: storage, kernel, signal
processors, sound, radios, display and input). Put here only what is this phone's own - its amplifier, its quirk - as
small POSIX shell files:

    base/NAME.sh    the hardware and the system, no graphical shell in the way
    shell/NAME.sh   what a graphical shell adds on top

Each prints one line per test, `pass|fail|skip TEST COMPONENT detail` (COMPONENT: a linux-phone-oco/docs component id),
through the suite's words; a skip says what could not be measured and why. Captured text of a phone is what a check is
tested on, never typed stand-ins.

```sh
. "${LPOCO_HEALTH_LIB:-/usr/lib/lpoco-health/lib.sh}"
check amp-present audio-speaker "$([ -d /sys/bus/i2c/devices/9-004c ] && echo true)" "amplifier at 9-004c"
```

The lab writes a part of its own, `parts/lab/health.toml`, that carries them into the root with device.toml `[health]`
as `health.env`. A check in the root is a copy of the file here; a test of the lab holds the two equal.
