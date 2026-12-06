## TWRP 3.1.0 for ASUS Zenfone 3 (ZE552KL / Z012D)

Unmodified dump of a working TWRP 3.1.0-0 recovery (Android 6.0.1 base, kernel 3.18.24, built 12 March 2017 by `shakalaca` per the embedded build properties).

**File:** `twrp-3.1.0-ze552kl.img` (32 MiB)

**SHA-256:** `0716bb1fa63676decd309c5b8e82d3cf3def76df760fa0c29bb4e20bbbb50832`

### Install

```
adb reboot bootloader
fastboot flash recovery twrp-3.1.0-ze552kl.img
fastboot reboot recovery
```

To try it without flashing: `fastboot boot twrp-3.1.0-ze552kl.img`

Back up your current recovery before flashing (see the README). Bootloader must be unlocked.

### Notes

- Tested device: ZE552KL (`ASUS_Z012D`). Other Zenfone 3 variants are untested.
- Credit for the build belongs to its original author(s). This is a redistribution, not my own build.
- Flash at your own risk.
