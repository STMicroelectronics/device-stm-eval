#
# Copyright (C) 2019 The Android Open-Source Project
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

include device/stm/stm32mp2/BoardConfigCommon.mk

TARGET_BOARD_PLATFORM := $(SOC_FAMILY)
TARGET_BOOTLOADER_BOARD_NAME := $(BOARD_NAME)
TARGET_BOARD_INFO_FILE := device/stm/stm32mp2/$(BOARD_NAME)/board-info.txt

# =========================================================== #
# Enable dex pre-opt to speed up initial boot                 #
# =========================================================== #
ifeq ($(WITH_DEXPREOPT),)
  WITH_DEXPREOPT := true
  ifneq ($(TARGET_BUILD_VARIANT),user)
    # Retain classes.dex in APK's for non-user builds
    DEX_PREOPT_DEFAULT := nostripping
  endif
endif

# =========================================================== #
# Images and partitions                                       #
# =========================================================== #
TARGET_FS_CONFIG_GEN := device/stm/stm32mp2/$(BOARD_NAME)/config.fs

TARGET_NO_BOOTLOADER := true
TARGET_NO_FSBLIMAGE := false
TARGET_NO_SSBLIMAGE := false

TARGET_NO_KERNEL := false
TARGET_NO_RECOVERY := true
TARGET_NO_RADIOIMAGE := true
TARGET_NO_DTIMAGE := false
TARGET_NO_MISCIMAGE := false
TARGET_NO_SPLASHIMAGE := false
TARGET_NO_TEEFSIMAGE := true
TARGET_NO_FIPIMAGE := false

# set 16K page if required
ifeq ($(BOARD_PAGE_SIZE),16384)
TARGET_BOOTS_16K := true
endif

ifeq ($(BOARD_DISK_HYBRID),false)
BOARD_SUPER_PARTITION_SIZE := ${STM32MP2_SUPER_PART_SIZE}
BOARD_STM32MP2_DYNAMIC_PARTITIONS_SIZE := ${STM32MP2_DYNAMIC_PART_SIZE}
else
BOARD_SUPER_PARTITION_SIZE := ${STM32MP2_HYBRID_SUPER_PART_SIZE}
BOARD_STM32MP2_DYNAMIC_PARTITIONS_SIZE := ${STM32MP2_HYBRID_DYNAMIC_PART_SIZE}
endif

BOARD_SUPER_PARTITION_GROUPS := stm32mp2_dynamic_partitions
BOARD_STM32MP2_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext vendor product
# BOARD_SUPER_PARTITION_METADATA_DEVICE := system
# BOARD_SUPER_PARTITION_SYSTEM_DEVICE_SIZE := ${STM32MP2_SYSTEM_PART_SIZE}
# BOARD_SUPER_PARTITION_VENDOR_DEVICE_SIZE := ${STM32MP2_VENDOR_PART_SIZE}
BOARD_BUILD_SUPER_IMAGE_BY_DEFAULT := true
BOARD_SUPER_IMAGE_IN_UPDATE_PACKAGE := true

# enable AVB
BOARD_AVB_ENABLE := true
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_ALGORITHM := SHA256_RSA4096

# Use sha256 hashtree
BOARD_AVB_SYSTEM_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_SYSTEM_EXT_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_PRODUCT_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_VENDOR_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256

# block size (4096 or 16384)
BOARD_EROFS_BLOCKSIZE := $(BOARD_PAGE_SIZE)
BOARD_F2FS_BLOCKSIZE := $(BOARD_PAGE_SIZE)

STM32MP2_FILE_SYSTEM_TYPE := erofs
BOARD_EROFS_COMPRESS_HINTS := device/stm/stm32mp2/$(BOARD_NAME)/erofs_compress_hints.txt

# system.img
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ${STM32MP2_FILE_SYSTEM_TYPE}
BOARD_SYSTEMIMAGE_EROFS_BLOCKSIZE := ${BOARD_EROFS_BLOCKSIZE}

# system_ext.img
BOARD_USES_SYSTEM_EXTIMAGE := true
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ${STM32MP2_FILE_SYSTEM_TYPE}
BOARD_SYSTEM_EXTIMAGE_EROFS_BLOCKSIZE := ${BOARD_EROFS_BLOCKSIZE}
TARGET_COPY_OUT_SYSTEM_EXT := system_ext

# userdata.img
TARGET_USERIMAGES_USE_F2FS := true

ifeq ($(BOARD_DISK_HYBRID),false)
# use option 1 : 4GB
BOARD_USERDATAIMAGE_PARTITION_SIZE := ${STM32MP2_USERDATA_OPT1_PART_SIZE}
else
BOARD_USERDATAIMAGE_PARTITION_SIZE := ${STM32MP2_HYBRID_USERDATA_PART_SIZE}
endif
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_USERDATAIMAGE_F2FS_BLOCKSIZE := ${BOARD_F2FS_BLOCKSIZE}

# teefs.img
BOARD_TEEFSIMAGE_PARTITION_SIZE := ${STM32MP2_TEEFS_PART_SIZE}

# product.img
BOARD_USES_PRODUCTIMAGE := true
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ${STM32MP2_FILE_SYSTEM_TYPE}
BOARD_PRODUCTIMAGE_EROFS_BLOCKSIZE := ${BOARD_EROFS_BLOCKSIZE}
TARGET_COPY_OUT_PRODUCT := product

# vendor.img
BOARD_USES_VENDORIMAGE := true
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ${STM32MP2_FILE_SYSTEM_TYPE}
BOARD_VENDORIMAGE_EROFS_BLOCKSIZE := ${BOARD_EROFS_BLOCKSIZE}
TARGET_COPY_OUT_VENDOR := vendor

# metadata.img
BOARD_USES_METADATA_PARTITION := true
BOARD_METADATAIMAGE_PARTITION_SIZE := ${STM32MP2_METADATA_PART_SIZE}
BOARD_METADATAIMAGE_F2FS_BLOCKSIZE := ${BOARD_F2FS_BLOCKSIZE}

# Install modules
KERNEL_MODULE_DIR := device/stm/stm32mp2-kernel/prebuilt/modules
KERNEL_MODULES := $(wildcard $(KERNEL_MODULE_DIR)/*.ko)

# put all modules in /vendor/lib/modules
BOARD_VENDOR_KERNEL_MODULES := $(KERNEL_MODULES)

# Allow LZ4 compression
BOARD_RAMDISK_USE_LZ4 := true

# boot.img
BOARD_BOOTIMAGE_PARTITION_SIZE := ${STM32MP2_BOOT_PART_SIZE}
BOARD_USES_GENERIC_KERNEL_IMAGE := true

# vendor_boot.img (48MB for Kernel, 8MB for DT, 16MB for RAMDISK)
# take care that real kernel entry is kernel base + 0x10000
BOARD_KERNEL_BASE        := 0x87FF8000
BOARD_KERNEL_PAGESIZE    := $(BOARD_PAGE_SIZE)
BOARD_DTB_OFFSET         := 0x03000000
BOARD_RAMDISK_OFFSET     := 0x03800000

BOARD_BOOT_HEADER_VERSION    := 4
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

BOARD_MKBOOTIMG_ARGS := --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --dtb_offset $(BOARD_DTB_OFFSET) --header_version $(BOARD_BOOT_HEADER_VERSION)

BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := ${STM32MP2_VENDOR_BOOT_PART_SIZE}

# Specify BOOT_KERNEL_MODULES
#
# modules for first stage in vendor_boot.img (ramdisk), the remainder goes to vendor.img

# core required modules (pinctrl ,dma, ext irq, clock, cpufreq, thermal hardware monitoring, rtc)
BOOT_KERNEL_MODULES  := \
    pinctrl-stm32.ko \
    pinctrl-stm32mp257.ko \
    stm32-dma3.ko \
    irq-stm32mp-exti.ko \
    hwmon.ko \
    mr75203.ko \
    clk-stm32mp2-ca35ss.ko \
    cpufreq-dt.ko \
    rtc-stm32.ko \
    cpufreq-dt-platdev.ko

# CryptoCell hardware random generator - disabled, not functional
# BOOT_KERNEL_MODULES  := \
#    cctrng.ko

# mailbox to CM33 system (low-level)
BOOT_KERNEL_MODULES += \
    stm32-ipcc.ko

# firewall required modules
BOOT_KERNEL_MODULES  += \
    stm32_hog.ko \
    stm32_risab.ko \
    stm32_risaf.ko

# regulator required modules
BOOT_KERNEL_MODULES  += \
    scmi-regulator.ko \
    gpio-regulator.ko \
    pwm-regulator.ko \
    pwrseq_simple.ko

BOOT_KERNEL_MODULES  += \
    scmi-hwmon.ko

BOOT_KERNEL_MODULES  += \
    stm32mp-pm-domain.ko \
    scmi_pm_domain.ko \
    scmi_perf_domain.ko

BOOT_KERNEL_MODULES += \
    stm32-usart.ko

# watchdog modules (secure or non-secure)
BOOT_KERNEL_MODULES  += \
    arm_smc_wdt.ko \
    stm32_iwdg.ko

# debug port not required module by default (pinctrl)
# BOOT_KERNEL_MODULES  += \
#     pinctrl-stm32-hdp.ko

# base periperals required modules (spi, i2c, uart)
BOOT_KERNEL_MODULES  += \
    spi-stm32.ko \
    spidev.ko \
    i2c-dev.ko \
    i2c-mux.ko \
    i2c-smbus.ko \
    i2c-stm32f7-drv.ko

# base peripheral not required by default (i3c)
# BOOT_KERNEL_MODULES  += \
#     stm32-i3c-master.ko

# crypto required modules (rng, crc, hash, crypt)
BOOT_KERNEL_MODULES  += \
    stm32-rng.ko \
    stm32-crc32.ko \
    stm32-hash.ko \
    stm32-cryp.ko

# MMC module
BOOT_KERNEL_MODULES  += \
    armmmci.ko

# NAND/NOR/HYPERBUS modules not required by default

# BOOT_KERNEL_MODULES  += \
#     mtd.ko \
#     mtd_blkdevs.ko \
#     mtdblock.ko \
#     ofpart.ko \
#     jffs2.ko

# BOOT_KERNEL_MODULES  += \
#     nandcore.ko \
#     nand.ko \
#     stm32-fmc2-ebi.ko \
#     stm32_fmc2_nand.ko

# BOOT_KERNEL_MODULES  += \
#     stm32-omi.ko \
#     stm32_omm.ko \
#     spi-stm32-ospi.ko \
#     spi-nor.ko

# BOOT_KERNEL_MODULES  += \
#     map_funcs.ko \
#     cfi_util.ko \
#     chipreg.ko \
#     gen_probe.ko \
#     cfi_probe.ko \
#     cfi_cmdset_0002.ko \
#     hyperbus.ko \
#     hyperbus-stm32.ko

# generic modules (not really required at this stage, kept waiting init review)
BOOT_KERNEL_MODULES  += \
    virtio_blk.ko \
    zsmalloc.ko \
    zram.ko

# USB required modules (at this stage for recovery)
BOOT_KERNEL_MODULES  += \
    phy-stm32-combophy.ko \
    phy-stm32-usb2phy.ko \
    dwc3-stm32.ko \
    usbh-stm32.ko

# Ethernet phy
BOOT_KERNEL_MODULES  += \
    realtek.ko

# trusty
ifeq ($(BOARD_SECURITY),trusty)
BOOT_KERNEL_MODULES  += \
    trusty-core.ko \
    trusty-ipc.ko \
    trusty-virtio.ko \
    trusty-log.ko
endif

# NVMEM modules (kept waiting init review) 
BOOT_KERNEL_MODULES  += \
    nvmem_stm32_romem.ko \
    nvmem_stm32_tamp_nvram.ko

# reboot required modules
BOOT_KERNEL_MODULES  += \
    reboot-mode.ko \
    syscon-reboot-mode.ko \
    nvmem-reboot-mode.ko

# other system modules (kept waiting init review) 
BOOT_KERNEL_MODULES  += \
    system_heap.ko

# mailbox to CM33 system (control)
BOOT_KERNEL_MODULES  += \
    stm32_rproc.ko \
    rpmsg_ns.ko \
    virtio_rpmsg_bus.ko \
    rpmsg_ctrl.ko \
    rpmsg_tty.ko \
    irq-rpmsg.ko

# Display required modules (splash screen)
BOOT_KERNEL_MODULES  += \
    simpledrm.ko \
    gpio_backlight.ko \
    dw-mipi-dsi.ko \
    dw_mipi_dsi-stm.ko \
    drm_dma_helper.ko \
    stm-drm.ko \
    lvds.ko \
    panel-lvds.ko \
    panel-raydium-rm68200.ko \
    adv7511.ko \
    display-connector.ko


BOOT_KERNEL_MODULES_FILTER := $(foreach m,$(BOOT_KERNEL_MODULES),%/$(m))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(filter $(BOOT_KERNEL_MODULES_FILTER),$(KERNEL_MODULES))

# Use BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD to override
# the content of the generated modules.load file
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(BOOT_KERNEL_MODULES)

# dtbo.img
BOARD_DTBOIMG_PARTITION_SIZE := ${STM32MP2_DTBO_PART_SIZE}

# Enable A/B partitions mechanism for the update engine
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS += \
    boot \
    vendor_boot \
    dtbo \
    system \
    system_ext \
    vendor \
    product

ifneq ($(BOARD_AVB_ENABLE),false)
AB_OTA_PARTITIONS += vbmeta
endif

# =========================================================== #
# Kernel command line                                         #
# =========================================================== #
BOARD_KERNEL_CMDLINE := serdev_ttyport.pdev_tty_port=ttyXXX
BOARD_KERNEL_CMDLINE += root=/dev/ram rw rootfstype=ext4 rootwait
BOARD_KERNEL_CMDLINE += init=/init firmware_class.path=/vendor/firmware blk-crypto-fallback.num_keyslots=1

ifneq ($(TARGET_BUILD_VARIANT),user)

BOARD_KERNEL_CMDLINE += no_console_suspend
BOARD_KERNEL_CMDLINE += loglevel=8
BOARD_KERNEL_CMDLINE += printk.devkmsg=on
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
BOARD_KERNEL_CMDLINE += console=ttySTM0,115200
# BOARD_KERNEL_CMDLINE += earlycon=serial0

# Enable graphic trace (drm)
# BOARD_KERNEL_CMDLINE += drm.debug=0x3f

# Enable dynamic debug (for file) on boot (change <path_to_file> by required kernel file)
# BOARD_KERNEL_CMDLINE += dyndbg=\"file <path_to_file> +p\"

# Enable dynamic debug (for module) on boot (change <module_name> by required kernel module)
# BOARD_KERNEL_CMDLINE += dyndbg=\"module <module_name> +p\"

# useful for GDB
# BOARD_KERNEL_CMDLINE += dyndbg=\"func move_module +p\"
# BOARD_KERNEL_CMDLINE += initcall_blacklist=arch_hw_breakpoint_init

# Enable atrace on boot for task scheduling
# BOARD_KERNEL_CMDLINE +=trace_buf_size=64M
# BOARD_KERNEL_CMDLINE +=trace_event=sched_process_exit,sched_switch,sched_process_free,task_newtask,task_rename

# Enable atrace on boot for I/O analysis
# BOARD_KERNEL_CMDLINE +=trace_buf_size=64M
# BOARD_KERNEL_CMDLINE +=trace_event=block,ext4

endif

# =========================================================== #
# Kernel bootconfig                                           #
# =========================================================== #

BOARD_BOOTCONFIG += androidboot.console=ttySTM0
BOARD_BOOTCONFIG += androidboot.hardware=stm androidboot.fake_battery=1
BOARD_BOOTCONFIG += androidboot.ddr_size=4GB

# TODO : migrate in U-Boot
BOARD_BOOTCONFIG += androidboot.dtbo_idx=0
# Real audio output/input now that card0 (i2s2/HDMI + MDF dmic) is created on eval
# (see init.stm.sh). Keep tinyalsa on the real ALSA card instead of simulating, so
# HDMI audio is actually rendered. (EVAL does not set the simulate flags either)
ifeq ($(BOARD_HDMI),no)
BOARD_BOOTCONFIG += androidboot.audio.tinyalsa.ignore_output=true androidboot.audio.tinyalsa.simulate_input=true
endif

ifeq ($(BOARD_DISK_TYPE),emmc)
ifeq ($(BOARD_DISK_HYBRID),true)
BOARD_BOOTCONFIG += androidboot.boot_devices=soc@0/42080000.bus/48230000.mmc,soc@0/42080000.bus/48220000.mmc
else
BOARD_BOOTCONFIG += androidboot.boot_devices=soc@0/42080000.bus/48230000.mmc
endif
else
BOARD_BOOTCONFIG += androidboot.boot_devices=soc@0/42080000.bus/48220000.mmc
endif

BOARD_BOOTCONFIG += androidboot.load_modules_parallel=true

# =========================================================== #
# Sub-systems configuration                                   #
# =========================================================== #

# bluetooth configuration
BOARD_HAVE_BLUETOOTH := false
BOARD_HAVE_BLUETOOTH_LINUX := false
# BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR ?= device/stm/stm32mp2/$(BOARD_NAME)/network/bt
BOARD_VENDOR_SEPOLICY_DIRS += system/bt/vendor_libs/linux/sepolicy

# wi-fi configuration
ifeq ($(BOARD_WLAN_INTERFACE), wlan0)
BOARD_WLAN_DEVICE := stm
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WIFI_HAL_INTERFACE_COMBINATIONS := {{{STA}, 1}, {{AP}, 1}}
#WIFI_DRIVER_FW_PATH_AP := "/vendor/firmware/xxx.fw"
#WIFI_DRIVER_FW_PATH_STA := "/vendor/firmware/xxx.fw"
#WIFI_DRIVER_FW_PATH_P2P := "/vendor/firmware/xxx.fw"
else
error BOARD_WLAN_INTERFACE wrongly defined
endif

# graphics configuration
BOARD_GPU_DRIVERS := vivante

TARGET_USE_PRIVATE_LIBDRM := false
TARGET_USES_HWC2 := true
BOARD_USES_DRM_HWCOMPOSER_STM := true
BOARD_DRM_HWCOMPOSER_BUFFER_IMPORTER := stm32mpu

# =========================================================== #
# General configuration                                       #
# =========================================================== #
# Density > sqrt((wp * wp) + (hp * hp)) / di
# wp (width in pixels), hp (heaight in pixels), di (diagonal in inches)
# default panel : 1024x600 (7 inches)
TARGET_SCREEN_DENSITY := 240

# recovery configuration
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true

TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 165
TARGET_RECOVERY_UI_LIB := librecovery_ui_eval

ifeq ($(BOARD_DISK_TYPE),emmc)
ifeq ($(BOARD_DISK_HYBRID),false)
TARGET_RECOVERY_FSTAB := device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE)_avb.stm
else
TARGET_RECOVERY_FSTAB := device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE).stm
endif
else
TARGET_RECOVERY_FSTAB := device/stm/stm32mp2/$(BOARD_NAME)/fstab_hybrid_avb.stm
endif

# vendor manifest and compatibility matrix
DEVICE_MANIFEST_FILE := device/stm/stm32mp2/$(BOARD_NAME)/manifest.xml
DEVICE_MATRIX_FILE := device/stm/stm32mp2/$(BOARD_NAME)/compatibility_matrix.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := device/stm/stm32mp2/$(BOARD_NAME)/framework_compatibility_matrix.xml

# sepolicy
BOARD_VENDOR_SEPOLICY_DIRS += device/stm/stm32mp2/$(BOARD_NAME)/sepolicy

# properties
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true

# vndk
BOARD_VNDK_VERSION := current

#SDK
ifneq ($(filter sdk win_sdk sdk_addon,$(MAKECMDGOALS)),)
BUILD_BROKEN_DUP_RULES := true
endif
