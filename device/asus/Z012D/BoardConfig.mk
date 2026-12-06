DEVICE_PATH := device/asus/Z012D

ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Architecture (Snapdragon 625 / Cortex-A53)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Platform
TARGET_BOARD_PLATFORM := msm8953
TARGET_BOOTLOADER_BOARD_NAME := msm8953
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true
TARGET_USES_UEFI := false

# Device assert (adjust if your model differs)
TARGET_OTA_ASSERT_DEVICE := Z012D,Z012DA,Z012DE,ASUS_Z012D,ASUS_Z012DA,ASUS_Z012DE,zenfone3

# Kernel: extracted from a stock image by tools/unpack_recovery.py
# (generates prebuilt/Image.gz-dtb, prebuilt/dt.img and prebuilt/params.mk)
ifeq ($(wildcard $(DEVICE_PATH)/prebuilt/params.mk),)
$(error Run tools/unpack_recovery.py on your stock boot.img or recovery.img before building)
endif
include $(DEVICE_PATH)/prebuilt/params.mk

# Make sure the recovery gets the parameters it needs if the source image lacks them
ifeq (,$(findstring androidboot.bootdevice,$(BOARD_KERNEL_CMDLINE)))
BOARD_KERNEL_CMDLINE += androidboot.bootdevice=7824900.sdhci
endif
ifeq (,$(findstring androidboot.hardware,$(BOARD_KERNEL_CMDLINE)))
BOARD_KERNEL_CMDLINE += androidboot.hardware=qcom
endif
ifeq (,$(findstring androidboot.selinux,$(BOARD_KERNEL_CMDLINE)))
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
endif

BOARD_BOOT_HEADER_VERSION := 0
BOARD_MKBOOTIMG_ARGS := --kernel_offset $(BOARD_KERNEL_OFFSET) --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) --header_version $(BOARD_BOOT_HEADER_VERSION)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz-dtb
BOARD_KERNEL_IMAGE_NAME := Image.gz-dtb

ifneq ($(wildcard $(DEVICE_PATH)/prebuilt/dt.img),)
BOARD_MKBOOTIMG_ARGS += --dt $(DEVICE_PATH)/prebuilt/dt.img
endif

# Partitions (recovery = 32 MB, confirmed with dd on the device)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Recovery / TWRP
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
BOARD_HAS_NO_SELECT_BUTTON := true
RECOVERY_SDCARD_ON_DATA := true
TARGET_USES_MKE2FS := true

TW_THEME := portrait_hdpi
TW_EXCLUDE_TWRPAPP := true
TW_DEVICE_VERSION := ZE552KL
TW_USE_TOOLBOX := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 120
TW_HAS_DOWNLOAD_MODE := false
TW_NO_REBOOT_BOOTLOADER := false

# Encryption (FDE with a Qualcomm hardware-backed key)
TW_INCLUDE_CRYPTO := true
# Use the ROM's own vold/keymaster/qseecomd (from /system) to decrypt /data
TW_CRYPTO_USE_SYSTEM_VOLD := true
TW_CRYPTO_SYSTEM_VOLD_DEBUG := true
