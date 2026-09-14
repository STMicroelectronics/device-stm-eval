#
# Copyright 2017 The Android Open-Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Soc family used to define device/$(SOC_FAMILY)
SOC_FAMILY := stm32mp2

# Soc name and version used to define bootloader required configuration
SOC_NAME := stm32mp25
SOC_VERSION := stm32mp257f

# SoC revision
SOC_REV := REVB

# Board name used to define device/$(SOC_FAMILY)/$(BOARD_NAME)/
BOARD_NAME := eval

# Board config used to define required configuration (only aosp up to now)
BOARD_CONFIG := aosp

# Board flavour used to define required configuration (eval)
BOARD_FLAVOUR ?= ev1

# Board id and revision used to find associated dto during boot phase
BOARD_ID ?= 0x1936
BOARD_REV ?= 0xC
# keep two revision support
BOARD_REV_2 ?= 0xD

# Board option (normal, st)
BOARD_OPTION ?= st

# Board display option (default)
BOARD_DISPLAY_PANEL ?= default

# Board camera option (libcamera or no)
BOARD_CAMERA ?= libcamera

# Board HDMI option (default or no)
BOARD_HDMI ?= no

# Board first stage secure boot option (on or off)
# First stage = boot until U-Boot start
# Prerequisistes if enabled:
# - OTP must be provisioned on the tareted device
# - need to rebuild system in secure mode : $ load_system; build_system -si
# - need to rebuild first stage bootloader in secure mode : $ load_bootloader; build_bootloader -si
# Postrequisistes if enabled (while build is finalized):
# - execute the signature tasks : $ sign_firmware
# - use --signed option to flash : $ flash-device -s or provision-device -s
BOARD_SECURE_BOOT ?= off

# Board security option (trusty or sw)
BOARD_SECURITY ?= trusty

# page size by default (4096 or 16384)
# first rebuild Linux kernel using build_kernel with or without the option --16k
BOARD_PAGE_SIZE=4096

# Board disk type (sd, emmc)
ifdef STM32MP2_DISK_TYPE
BOARD_DISK_TYPE ?= $(STM32MP2_DISK_TYPE)
BOARD_DISK_HYBRID ?= false
else
$(error STM32MP2_DISK_TYPE not defined!!)
endif

# Inherit from the Android Open Source Product configuration
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)
$(call inherit-product, device/stm/stm32mp2/$(BOARD_NAME)/device.mk)
$(call inherit-product-if-exists, frameworks/base/data/sounds/AudioPackageGo.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_no_telephony.mk)

# Inherit from the Google Mobile Service configuration if available
$(call inherit-product-if-exists, vendor/google/products/gms.mk)

PRODUCT_NAME := $(BOARD_CONFIG)_$(BOARD_NAME)
PRODUCT_DEVICE := $(BOARD_NAME)
PRODUCT_BRAND := Android
PRODUCT_MODEL := Android $(BOARD_CONFIG) on $(SOC_VERSION)-${BOARD_FLAVOUR}
PRODUCT_MANUFACTURER := STMicroelectronics
PRODUCT_RESTRICT_VENDOR_FILES := false

# Enable large page size support
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := $(BOARD_PAGE_SIZE)
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true

# Verify all prebuilts are compatible with 16 KB mode as well
PRODUCT_CHECK_PREBUILT_MAX_PAGE_SIZE := true

# =========================================================== #
# Built partition images                                      #
# =========================================================== #

# boot partition and ramdisk image
PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_INIT_BOOT_IMAGE := false
PRODUCT_BUILD_RAMDISK_IMAGE := true

# vendor and vendor_boot partitions
PRODUCT_BUILD_VENDOR_IMAGE := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true
PRODUCT_BUILD_VENDOR_KERNEL_BOOT_IMAGE := false
PRODUCT_BUILD_VENDOR_DLKM_IMAGE := false

# system and system_ext partition
PRODUCT_BUILD_SYSTEM_IMAGE := true
PRODUCT_BUILD_SYSTEM_EXT_IMAGE := true
PRODUCT_BUILD_SYSTEM_OTHER_IMAGE := false
PRODUCT_BUILD_SYSTEM_DLKM_IMAGE := false

# no odm associated partitions
PRODUCT_BUILD_ODM_IMAGE := false
PRODUCT_BUILD_ODM_DLKM_IMAGE := false

# product partition
PRODUCT_BUILD_PRODUCT_IMAGE := true

# userdata and metadata partitions
PRODUCT_BUILD_USERDATA_IMAGE := true

# no pvmfw partition (virtualization off)
PRODUCT_BUILD_PVMFW_IMAGE := false

# no recovery image (part of vendor_boot)
PRODUCT_BUILD_RECOVERY_IMAGE := true

# update images - cache not used anymore
PRODUCT_BUILD_GENERIC_OTA_PACKAGE := false
PRODUCT_BUILD_CACHE_IMAGE := false
