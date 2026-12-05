# Produto TWRP - Asus Zenfone 3 (ZE552KL / Z012D)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
ifneq ($(wildcard vendor/twrp/config/common.mk),)
$(call inherit-product, vendor/twrp/config/common.mk)
else
$(call inherit-product, vendor/omni/config/common.mk)
endif
$(call inherit-product, device/asus/Z012D/device.mk)

PRODUCT_DEVICE := Z012D
PRODUCT_NAME := twrp_Z012D
PRODUCT_BRAND := asus
PRODUCT_MODEL := ASUS_Z012D
PRODUCT_MANUFACTURER := asus
