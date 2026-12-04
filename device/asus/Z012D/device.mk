LOCAL_PATH := device/asus/Z012D

PRODUCT_PLATFORM := msm8953

# Usa o fstab do TWRP
PRODUCT_COPY_FILES += $(LOCAL_PATH)/recovery.fstab:$(TARGET_COPY_OUT_RECOVERY)/root/etc/recovery.fstab
