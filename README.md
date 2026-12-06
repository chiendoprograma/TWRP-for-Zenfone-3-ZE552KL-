# TWRP for ASUS Zenfone 3 (ZE552KL / Z012D)

> [!NOTE]
> **Status: the stock TWRP is the working version.**
> I tried to update TWRP for this device, but the newer builds had problems, so the TWRP 3.1.0 image in this repository is the one that works and the one I recommend.
>
> What went wrong with the newer builds:
> - The `twrp-12.1` build was too large for the 32 MiB recovery partition.
> - `twrp-11` and `twrp-9.0` built with the stock 2017 kernel did not boot (the phone fell back to fastboot).
> - `twrp-9.0` built with the kernel from a running LineageOS 16 boot image does boot, and touch, brightness and partition mounting work, but it cannot decrypt an encrypted `/data` and ADB over USB does not work.
>
> The experimental files are kept only for reference. See "Experimental" at the bottom of this README.

A copy of a working **TWRP 3.1.0 recovery image for the ASUS Zenfone 3 (ZE552KL, codename Z012D)**, dumped unmodified from a device, plus an unfinished experiment to build a newer TWRP.

> **Use at your own risk.** Flashing a recovery can leave a device unbootable. Back up your data and your current recovery first.

## Download

Get the image from the **[Releases](../../releases)** page (`twrp-3.1.0-ze552kl.img`, 32 MiB).

Verify it after downloading:

```
sha256sum twrp-3.1.0-ze552kl.img
```

Expected SHA-256 (also in `SHA256SUMS.txt`):

```
0716bb1fa63676decd309c5b8e82d3cf3def76df760fa0c29bb4e20bbbb50832
```

## Image details

| | |
| --- | --- |
| Device | ASUS Zenfone 3 ZE552KL (`ASUS_Z012D`), Snapdragon 625 (msm8953) |
| Recovery | TWRP 3.1.0-0 |
| Android base | 6.0.1 (MOB31K), 64-bit userspace |
| Build date | 12 March 2017 |
| Build properties | user `shakalaca`, host `build` |
| Kernel | Linux 3.18.24 (built 12 March 2017), arm64, appended DTB |
| Image size | 33,554,432 bytes (raw dump of the 32 MiB recovery partition) |
| Boot parameters | page size 2048, header v0, cmdline `console=ttyHSL0,115200,n8 androidboot.console=ttyHSL0 androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 androidboot.bootdevice=7824900.sdhci earlycon=msm_hsl_uart,0x78af000 androidboot.selinux=permissive` |
| Encryption support | Ships the Qualcomm hardware-crypto pieces (`qseecomd`, `libcryptfs_hw.so`, `libQSEEComAPI.so`, `keystore.msm8953.so`) intended for decrypting FDE-encrypted `/data` |

The image was dumped as is and has not been modified. Decryption of `/data` depends on how your ROM encrypted it; please report your results in Issues.

## Requirements

- ASUS Zenfone 3 **ZE552KL**. Other Zenfone 3 variants are untested.
- Unlocked bootloader.
- [Android platform-tools](https://developer.android.com/tools/releases/platform-tools) (`adb` and `fastboot`) on your PC.

## Install

1. **Back up your current recovery** (while booted in the old recovery, which gives root over ADB):

   ```
   adb shell dd if=/dev/block/bootdevice/by-name/recovery of=/sdcard/recovery_backup.img
   adb pull /sdcard/recovery_backup.img
   ```

2. Reboot to the bootloader:

   ```
   adb reboot bootloader
   ```

3. (Optional) Try it without flashing:

   ```
   fastboot boot twrp-3.1.0-ze552kl.img
   ```

4. Flash it:

   ```
   fastboot flash recovery twrp-3.1.0-ze552kl.img
   fastboot reboot recovery
   ```

## Restore your previous recovery

```
fastboot flash recovery recovery_backup.img
```

## Troubleshooting

- **`fastboot` times out or the transfer fails:** use a short data cable on a direct USB 2.0 port (no hub), and try an older platform-tools release (for example r33.0.3).
- **Boots to fastboot instead of recovery:** flash your backup (see above) and make sure you used the image from this repository.
- **`adb` says `Permission denied` on the dump command:** you are in Android, not in recovery. Reboot to recovery first.

## Credits and licensing

- The build properties embedded in the image show it was built by **shakalaca** on 12 March 2017. All credit for this build goes to its original author(s); this repository only redistributes the image unmodified.
- **TWRP** is developed by [TeamWin](https://twrp.me) and is open source. The Linux kernel is licensed under GPLv2.
- The image contains proprietary Qualcomm components (for example `qseecomd`) that belong to their respective owners.

If you are the original author and would like the image credited differently or removed, please open an issue.

---

## Experimental: building a newer TWRP (unfinished)

This repository also contains a work-in-progress device tree and a GitHub Actions workflow that tries to build a newer TWRP (`twrp-9.0` branch) for the ZE552KL in the cloud. **It is not finished and not recommended for daily use.**

Status of the experimental build, as tested on a ZE552KL running LineageOS 16:

| Feature | Status |
| --- | --- |
| Boots (with the kernel from the ROM's `boot.img`) | Works |
| Touch and brightness | Work |
| Partitions listed and mountable | Work |
| Decrypting an encrypted `/data` | Fails (PIN is rejected) |
| ADB over USB | Not working |
| Builds with `twrp-11` / `twrp-12.1` | Do not boot with the stock TWRP kernel (it falls back to fastboot) |

Things learned while building it:

- The 2017 stock kernel was built for the old Android 6 TWRP and does not work with the newer TWRP userspace. Using the kernel from a running Android 9 ROM's `boot.img` makes it boot.
- Android 8+ `init` no longer creates `/dev/block/bootdevice`, so `recovery/root/init.recovery.qcom.rc` creates the link.
- Decryption needs the Qualcomm keymaster/`qseecomd` stack. The experimental tree tries `TW_CRYPTO_USE_SYSTEM_VOLD`, which is not confirmed to work.

### Layout

| Path | Purpose |
| --- | --- |
| `.github/workflows/build.yml` | Cloud build workflow (run it from the **Actions** tab) |
| `device/asus/Z012D/` | TWRP device tree (`BoardConfig.mk`, `recovery.fstab`, product makefiles, `recovery/root/` init scripts) |
| `tools/unpack_recovery.py` | Extracts kernel, dt and boot parameters from a boot/recovery image |
| `stock/` | Where you put `boot.zip` / `recovery.zip` for the build (see `stock/README.txt`) |

### Build it yourself

1. Dump your ROM's boot partition and zip it as `stock/boot.zip` (the zip must contain `boot.img`).
2. Open **Actions**, choose **Build TWRP (ZE552KL / Z012D)** and run the workflow.
3. Download `recovery.img` from the run's **Artifacts** and test it with `fastboot boot` before flashing.
