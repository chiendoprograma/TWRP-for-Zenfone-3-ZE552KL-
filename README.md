# TWRP for Asus Zenfone 3 (ZE552KL / Z012D)

Device tree and GitHub Actions workflow to build a newer TWRP for the Asus Zenfone 3 (ZE552KL, Snapdragon 625 / msm8953) in the cloud, with no local Linux setup.

> **Status:** untested. The device tree was written without access to the device, so always test with `fastboot boot` before flashing.

## How it works

The workflow downloads the TWRP minimal manifest, extracts the kernel, cmdline and offsets from your stock `recovery.img` (via `tools/unpack_recovery.py`), builds `recovery.img`, and publishes it as a downloadable artifact.

## Usage

1. Pull your current recovery from the phone (while booted in TWRP):

   ```
   adb shell dd if=/dev/block/bootdevice/by-name/recovery of=/sdcard/recovery.img
   adb pull /sdcard/recovery.img
   ```

2. Compress it as `recovery.zip` (a zip containing `recovery.img`) and put it in `stock/`.
   The zip keeps it under GitHub's 25 MB browser upload limit.
3. Make sure `.github/workflows/build.yml` exists in the repository.
4. Go to **Actions** > **Build TWRP (ZE552KL / Z012D)** > **Run workflow**.
   The default branch is `twrp-12.1`. If the result does not boot, run again with `twrp-11` or `twrp-9.0`.
5. After the build finishes (about 1.5 to 3 hours), download `recovery.img` from **Artifacts**.

## Testing

Boot the image without flashing it:

```
adb reboot bootloader
fastboot boot recovery.img
```

If touch, display brightness and `/data` all work, flash it:

```
fastboot flash recovery recovery.img
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `.github/workflows/build.yml` | Cloud build workflow |
| `device/asus/Z012D/` | TWRP device tree (`BoardConfig.mk`, `recovery.fstab`, product makefiles) |
| `tools/unpack_recovery.py` | Extracts kernel, dt and boot parameters from the stock recovery |
| `stock/` | Put your stock `recovery.zip` here |

## Known uncertainties

These values are common for msm8953 devices and were not verified on the device:

- `TW_BRIGHTNESS_PATH` and `TW_INPUT_BLACKLIST` (display brightness, touch)
- Encryption flags (`TW_INCLUDE_CRYPTO`, `encryptable=footer` in `recovery.fstab`), so `/data` may not decrypt
- Whether the newer TWRP branches work with the stock kernel

Partition names and the recovery partition size (32 MB) were checked on a real device.

## Disclaimer

Flash at your own risk. Back up your data first.
