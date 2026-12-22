#
# Copyright 2016 The Android Open-Source Project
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

$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

PRODUCT_CHARACTERISTICS := nosdcard
PRODUCT_SHIPPING_API_LEVEL := 36

# Uncomment if a forbidden kernel config shall be set for debug purpose
# PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

PRODUCT_USE_DYNAMIC_PARTITIONS := true

PRODUCT_SOONG_NAMESPACES += \
	device/stm/stm32mp2 \
	device/stm/stm32mp2-bootloader/source/tools \
	trusty/device/st/stm32mp2 \
	trusty/hardware/st \
	vendor/stm/app

# set 16K page if required
ifeq ($(BOARD_PAGE_SIZE),16384)
PRODUCT_16K_DEVELOPER_OPTION := true
endif

# Configure Virtual A/B OTA
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := gz
PRODUCT_VIRTUAL_AB_COMPRESSION_FACTOR := 65536

# added only for compatibility (not used)
PRODUCT_SOONG_NAMESPACES += external/mesa3d

# added for v4l2 codec2
PRODUCT_SOONG_NAMESPACES += external/v4l2_codec2

PRODUCT_MANIFEST_FILES += device/stm/stm32mp2/$(BOARD_NAME)/product_manifest.xml
SYSTEM_EXT_MANIFEST_FILES += device/stm/stm32mp2/$(BOARD_NAME)/system_ext_manifest.xml

# Enable DM file pre-opting to reduce first boot time
PRODUCT_DEX_PREOPT_GENERATE_DM_FILES := true
PRODUCT_DEX_PREOPT_DEFAULT_COMPILER_FILTER := verify

DONT_UNCOMPRESS_PRIV_APPS_DEXS := true

PRODUCT_PROPERTY_OVERRIDES += ro.control_privapp_permissions=enforce

# Call deleteAllKeys if vold detects a factory reset
PRODUCT_VENDOR_PROPERTIES += ro.crypto.metadata_init_delete_all_keys.enabled=true

# Reduces GC frequency of foreground apps by 50%
PRODUCT_PROPERTY_OVERRIDES += dalvik.vm.foreground-heap-growth-multiplier=2.0

# Setting Overlay (Runtime Resource Overlays, see overlay/*/Android.bp)
PRODUCT_PACKAGES += \
        Stm32mp2EvalFrameworkResOverlay \
        Stm32mp2EvalSystemUIOverlay \
        Stm32mp2EvalSettingsProviderOverlay \
        Stm32mp2EvalTetheringOverlay

# Settings app overlay cannot be an RRO (it replaces XML files referencing
# Settings-only resources/attributes), so it stays a build-time overlay:
# overlay/packages/apps/Settings
DEVICE_PACKAGE_OVERLAYS := device/stm/stm32mp2/$(BOARD_NAME)/overlay

# ZRAM writeback (default values)
PRODUCT_PROPERTY_OVERRIDES += \
	ro.zram.mark_idle_delay_mins=60 \
	ro.zram.first_wb_delay_mins=180 \
	ro.zram.periodic_wb_delay_hours=24

# Use /product/etc/fstab.postinstall to mount system_other
PRODUCT_PRODUCT_PROPERTIES += \
	ro.postinstall.fstab.prefix=/product

PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab.postinstall:$(TARGET_COPY_OUT_PRODUCT)/etc/fstab.postinstall

PRODUCT_PACKAGES += \
	watchdogd

PRODUCT_PROPERTY_OVERRIDES += /
	android.flash.info.available=false

#### INIT BEGIN ####

PRODUCT_PROPERTY_OVERRIDES += /
	persist.sys.bootanim.play_sound=0

# Init
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2-kernel/prebuilt/kernel-$(SOC_FAMILY):kernel \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.stm.rc \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.network.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.stm.network.rc \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.stm.usb.rc

PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/ueventd.stm.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc

# Recovery
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/init.recovery.stm.rc:${TARGET_COPY_OUT_RECOVERY}/root/init.recovery.stm.rc \
	device/stm/stm32mp2/$(BOARD_NAME)/ueventd.stm.rc:$(TARGET_COPY_OUT_RECOVERY)/root/ueventd.rc

PRODUCT_PACKAGES += \
	android.hardware.boot-service.default_recovery \
	android.hardware.health-service.example_recovery \
	android.hardware.fastboot-service.example_recovery

# Fastboot hardware service
PRODUCT_PACKAGES += \
	fastbootd

# Scripts for init
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.sh:$(TARGET_COPY_OUT_VENDOR)/bin/initdriver \
	device/stm/stm32mp2/$(BOARD_NAME)/init.rpmb.sh:$(TARGET_COPY_OUT_VENDOR)/bin/initrpmb \
	device/stm/stm32mp2/$(BOARD_NAME)/stop_splash.sh:$(TARGET_COPY_OUT_VENDOR)/bin/stopsplash \
	device/stm/stm32mp2/$(BOARD_NAME)/start_dynamic.sh:$(TARGET_COPY_OUT_VENDOR)/bin/startdynamic

# fstab
ifeq ($(BOARD_DISK_TYPE),emmc)
# eMMC AVB configuration (impact boot time)
ifeq ($(BOARD_DISK_HYBRID),false)
# case emmc AVB enabled
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE)_avb.stm:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.stm \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE)_avb.stm:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.stm
else
# case hybrid emmc/sd AVB enabled (sd for data) - test purpose
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_hybrid_avb.stm:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.stm \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_hybrid_avb.stm:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.stm
endif
else
# case micro sd
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE).stm:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.stm \
	device/stm/stm32mp2/$(BOARD_NAME)/fstab_$(BOARD_DISK_TYPE).stm:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.stm
endif

# create link to m33 non secure firware
PRODUCT_PACKAGES += \
	rpmsg_create_ept

#### INIT END ####

#### GRAPHICS BEGIN ####

# Display & Graphics configuration
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
	ro.surface_flinger.use_context_priority=false \
	ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
	ro.surface_flinger.has_HDR_display=false \
	ro.surface_flinger.ignore_hdr_camera_layers=true

# Dataspace : BT709
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
	ro.surface_flinger.default_composition_dataspace=281083904

PRODUCT_SYSTEM_PROPERTIES += \
	service.sf.prime_shader_cache=0

PRODUCT_DEFAULT_PROPERTY_OVERRIDES += debug.stagefright.c2inputsurface=3

TARGET_GRALLOC_HAL := stm

# Graphics HAL (legacy)
PRODUCT_PACKAGES += \
	libdrm \
	libdrm_vivante \
	gralloc.$(TARGET_GRALLOC_HAL)

# OpenGLES version = 3.1 (0x00030001 = 196609)
PRODUCT_PROPERTY_OVERRIDES += \
	ro.opengles.version=196609

# Vulkan
#TARGET_USES_VULKAN := true
PRODUCT_PROPERTY_OVERRIDES += \
	ro.hardware.vulkan=stm

# EGL loader property
PRODUCT_PROPERTY_OVERRIDES += \
	ro.hardware.egl=VIVANTE

# Graphics GPU libraries
PRODUCT_PACKAGES += \
	libGLESv2_VIVANTE \
	libEGL_VIVANTE \
	libGLESv1_CM_VIVANTE \
	libGAL \
	libGLSLC \
	libVSC \
	libvulkan_VIVANTE \
	libSPIRV_viv \
	libCLC \
	vulkan.stm

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml \
	frameworks/native/data/etc/android.software.opengles.deqp.level-2022-03-01.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.opengles.deqp.level.xml

# Vulkan
PRODUCT_COPY_FILES += frameworks/native/data/etc/android.hardware.vulkan.version-1_3.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml
PRODUCT_COPY_FILES += frameworks/native/data/etc/android.hardware.vulkan.compute-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.compute.xml
PRODUCT_COPY_FILES += frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level.xml
PRODUCT_COPY_FILES += frameworks/native/data/etc/android.software.vulkan.deqp.level-2022-03-01.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.vulkan.deqp.level.xml

PRODUCT_PROPERTY_OVERRIDES += \
	ro.hardware.gralloc=$(TARGET_GRALLOC_HAL)

# Enable gralloc trace (disabled by default)
# PRODUCT_PROPERTY_OVERRIDES += \
# 	vendor.gralloc.trace=1

# composer: disable overlay planes usage
PRODUCT_PROPERTY_OVERRIDES += \
	ro.vendor.hwc.use_overlay_planes=1

# Graphics hardware service
PRODUCT_PACKAGES += \
	android.hardware.graphics.allocator-service.stm \
	android.hardware.graphics.allocator-aidl-impl \
	mapper.stm

PRODUCT_PACKAGES += \
	android.hardware.composer.hwc3-service.drm

# Slow-hardware mitigation: scale framework timeouts globally.
# Notably, the "executing service" ANR timeout is 20s * ro.hw_timeout_multiplier.
PRODUCT_SYSTEM_PROPERTIES += \
	ro.hw_timeout_multiplier=3

#### GRAPHICS END ####

#### NEURALNETWORKS BEGIN ####

PRODUCT_PACKAGES += \
    android.hardware.neuralnetworks-shell-service-sample

PRODUCT_PACKAGES += \
    libtim-vx \
    libVsiSupportLibrary \
    libNNVXCBinary \
    libNNGPUBinary \
    libNNArchPerf \
    libOpenVXU \
    libOpenVX \
    libOvx12VXCBinary

# Exclude NeuralNetworks APEX modules (use vendor services instead).
PRODUCT_PACKAGES_REMOVE += \
	com.android.hardware.neuralnetworks \
	com.android.neuralnetworks \
	android.hardware.neuralnetworks-service-sample-limited \
	android.hardware.neuralnetworks-shim-service-sample

#### NEURALNETWORKS END ####

#### AUDIO BEGIN ####

PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/media/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
	device/stm/stm32mp2/$(BOARD_NAME)/media/audio/primary_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/primary_audio_policy_configuration.xml \
	device/stm/stm32mp2/$(BOARD_NAME)/media/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
	frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
	frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
	frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
	frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

PRODUCT_COPY_FILES += \
	hardware/interfaces/audio/aidl/default/audio_effects_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects_config.xml

PRODUCT_PACKAGES += \
	android.hardware.audio.parameter_parser.example_service \
	com.android.hardware.audio

# Add 'tinycap', 'tinyplay', 'tinymix' and 'tinypcminfo" only for userdebug build
ifeq ($(TARGET_BUILD_VARIANT),userdebug)
	PRODUCT_PACKAGES += \
		tinycap \
		tinyplay \
		tinymix \
		tinypcminfo
endif

# audio feature declaration
PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.audio.output.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.output.xml

#### AUDIO END ####

#### CAMERA BEGIN ####

# optional
ifeq ($(BOARD_CAMERA), libcamera)

PRODUCT_PACKAGES += \
	android.hardware.camera.provider-service.libcamera

PRODUCT_PACKAGES += \
	libyaml \
	libcamera \
	ipa_dcmipp \
	ipa_dcmipp_signature \
	dcmipp_ipa_proxy \
	imx335.yaml \
	android.hardware.camera.provider-V1-libcamera-impl	 \
	camera.device-libcamera-impl \
	camera.stm \
	camera_hal

# Add 'cam' and 'media-ctl' only for userdebug build
ifeq ($(TARGET_BUILD_VARIANT),userdebug)
    PRODUCT_PACKAGES += \
		media-ctl \
		cam
endif

# camera init
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.libcamera.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.stm.camera.rc

# back camera feature declaration
PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
	frameworks/native/data/etc/android.hardware.camera.autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.autofocus.xml \

endif

#### CAMERA END ####

#### VIDEO BEGIN ####

# Media configuration
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
	device/stm/stm32mp2/$(BOARD_NAME)/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
	device/stm/stm32mp2/$(BOARD_NAME)/media/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
	device/stm/stm32mp2/$(BOARD_NAME)/media/video/media_codecs_google_c2_video_limited.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_c2_video_limited.xml \
	frameworks/av/media/libstagefright/data/media_codecs_google_c2_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_c2_audio.xml

# Media seccomp policy file
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/media/mediacodec.policy:$(TARGET_COPY_OUT_VENDOR)/etc/seccomp_policy/codec2.vendor.ext.policy

# Video codec2
PRODUCT_PACKAGES += \
	android.hardware.media.c2-service.v4l2 \
	libv4l2_codec2_vendor_allocator \
	libc2plugin_store

# Set the customized property of v4l2_codec2, including:
#   The maximum concurrent instances for decoder/encoder.
#   It should be the same as "concurrent-instances" at media_codec_c2.xml.
PRODUCT_PROPERTY_OVERRIDES += \
	ro.vendor.v4l2_codec2.decode_concurrent_instances=8 \
	ro.vendor.v4l2_codec2.encode_concurrent_instances=8

# Enable Codec 2.0
PRODUCT_PROPERTY_OVERRIDES += \
	debug.media.codec2=2 \
	debug.stagefright.ccodec=4 \
	debug.stagefright.omx_default_rank=512 \
	debug.c2.use_dmabufheaps=1

PRODUCT_PROPERTY_OVERRIDES += \
	ro.vendor.v4l2_codec2.decode.device=/dev/video0 \
	ro.vendor.v4l2_codec2.decode.media=/dev/media0

# Codec2.0 poolMask:
#   DMABUFHEAP(16) (replacing ION)
#   BUFFERQUEUE(18)
#   BLOB(19)
#   V4L2_BUFFERQUEUE(20)
#   V4L2_BUFFERPOOL(21)
#   SECURE_LINEAR(22)
#   SECURE_GRAPHIC(23)
#
# For linear buffer allocation:
#   If DMABUFHEAP is chosen, then the mask should be 0xf50000
#   If BLOB is chosen, then the mask should be 0xfc0000
PRODUCT_PROPERTY_OVERRIDES += \
	debug.stagefright.c2-poolmask=0xf50000

# Disable OMX
PRODUCT_PROPERTY_OVERRIDES += \
	vendor.media.omx=0

# Select AIDL HAL
PRODUCT_PROPERTY_OVERRIDES += \
	media.c2.hal.selection=aidl

#### VIDEO END ####

#### SECURITY BEGIN ####

# set adiantum crypto (software)
PRODUCT_PROPERTY_OVERRIDES += \
	ro.crypto.volume.options=adiantum \
	ro.crypto.volume.metadata.encryption=adiantum

ifeq ($(BOARD_SECURITY),trusty)

# Configure Trusty Tee
TRUSTY_KEYMINT_IMPL=rust
$(call inherit-product, system/core/trusty/trusty-base.mk)

PRODUCT_PACKAGES += \
	storageproxyd

PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/init.stm.security.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.stm.security.rc

else

# Keymint software service
PRODUCT_PACKAGES += \
	android.hardware.security.keymint-service

# Gatekeeper software service
PRODUCT_PACKAGES += \
	com.android.hardware.gatekeeper.nonsecure

endif

# OEMLock software service
PRODUCT_PACKAGES += \
	android.hardware.oemlock-service.example

#### SECURITY END ####

#### NETWORK START ####

# install firmware (TP-Link HTC TL WN722N USB dongle)
PRODUCT_PACKAGES += \
	LICENCE.atheros \
	htc_9271.fw

# Set this value here as BoardConfig.mk is parsed later
BOARD_WLAN_INTERFACE := wlan0

# Wireless configuration
PRODUCT_COPY_FILES += \
	device/stm/stm32mp2/$(BOARD_NAME)/network/wifi/config/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf

# Wi-Fi hardware service
PRODUCT_PACKAGES += \
	com.android.hardware.wifi

# Control Flow Integrity enabled for Wi-Fi libraries
PRODUCT_CFI_INCLUDE_PATHS += \
	device/stm/stm32mp2/$(BOARD_NAME)/network/wifi/wpa_supplicant_8_lib

# Network
PRODUCT_PACKAGES += \
	libwpa_client

PRODUCT_PACKAGES += \
	com.android.hardware.wpa_supplicant \
	wpa_supplicant.conf

PRODUCT_PACKAGES += \
	wificond \
	wifilogd

# Set product properties
PRODUCT_PRODUCT_PROPERTIES += \
	ro.tether.denied=false

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.ethernet.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.ethernet.xml \
	frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml

#### NETWORK END ####

#### BLUETOOTH START ####

# No Bluetooth on the device : disable it

# remove Bluetooth audio
$(call soong_config_set_bool,hardware_interfaces_audio,no_bt_service_xml,true)

#### BLUETOOTH END ####

#### USB START ####

# USB hardware service
PRODUCT_PACKAGES += \
	android.hardware.usb-service.stm32mpu \
	android.hardware.usb.gadget-service.stm32mpu

PRODUCT_PROPERTY_OVERRIDES += \
	vendor.usb.rndis.config=rndis.0 \
	vendor.usb.ncm.config=ncm.0

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
	frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml

#### USB END ####

#### SYSTEM START ####

# Lights hardware service
PRODUCT_PACKAGES += \
	android.hardware.lights-service.stm32mpu

# Dumpstate hardware service
PRODUCT_PACKAGES += \
	android.hardware.dumpstate-service.stm32mpu.$(BOARD_NAME)

# Thermal hardware service - example
PRODUCT_PACKAGES += \
	com.android.hardware.thermal

# Power hardware service - example
PRODUCT_PACKAGES += \
	android.hardware.power-service.example \
	android.hardware.power.stats-service.example

# Memtrack hardware service
PRODUCT_PACKAGES += \
	android.hardware.memtrack-service.stm32mpu

# BootControl hardware service (apex package)
PRODUCT_PACKAGES += \
	com.android.hardware.boot

# Health hardware service
PRODUCT_PACKAGES += \
	android.hardware.health-service.example

# Permissions
PRODUCT_COPY_FILES += device/stm/stm32mp2/$(BOARD_NAME)/st_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/st_core_hardware.xml

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.software.verified_boot.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.verified_boot.xml

# HDMI: HDMI, CEC and EARC AIDL HAL
ifeq ($(BOARD_HDMI), default)

PRODUCT_PACKAGES += \
	android.hardware.tv.hdmi.cec-service.stm32mpu \
	android.hardware.tv.hdmi.connection-service.stm32mpu

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.hdmi.cec.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.hdmi.cec.xml

PRODUCT_PROPERTY_OVERRIDES += \
	persist.vendor.hdmi.cec_device=cec0 \
	ro.hdmi.cec_device_types=playback_device \
	ro.hdmi.device_type=4

endif

# CAN
PRODUCT_PACKAGES += \
	android.hardware.automotive.can-service

#### SYSTEM END ####

# Memory
PRODUCT_PACKAGES += \
	libion

# VNDK libraries
PRODUCT_PACKAGES += vndk_package

# Update engine
PRODUCT_PACKAGES += \
	update_engine \
	update_verifier

PRODUCT_PACKAGES += \
	update_engine_sideload

# Set product properties
PRODUCT_PRODUCT_PROPERTIES += \
	ro.sys.sdcardfs=1 \
	ro.iorapd.enable=false

# Allows healthd to boot directly from charger mode rather than initiating a reboot.
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
	ro.enable_boot_charger_mode=1

# for off charging mode
PRODUCT_PACKAGES += \
	charger_res_images

# for systrace
# PRODUCT_PROPERTY_OVERRIDES += \
#	debug.atrace.tags.enableflags=802922 \
#	persist.traced.enable=0

PRODUCT_PACKAGES += \
	stagefright

PRODUCT_PROPERTY_OVERRIDES += \
	ro.radio.noril=yes

#### ST CUSTOM START ####

ifeq ($(BOARD_OPTION),st)

# remove unecessary system packages
PRODUCT_PACKAGES += \
	remove-BlockedNumberProvider \
	remove-Telecom \
	remove-TeleService \
	remove-MmsService \
	remove-NfcNci \
	remove-MusicFX \
	remove-Calendar \
	remove-DeskClock \
	remove-QuickSearchBox \
	remove-Contacts \
	remove-Gallery2 \
	remove-Camera2

PRODUCT_PACKAGES += \
	STLauncher \
	STVideo \
	STGraphics \
	STCamera \
	STAudio \
	STCom

PRODUCT_PACKAGES += \
	STVulkan

# ST applications compiled with the speed compiler filter
PRODUCT_DEXPREOPT_SPEED_APPS += \
	STLauncher \
	STVideo \
	STGraphics \
	STAudio

# Integrate STPerf only in debug build
ifneq ($(TARGET_BUILD_VARIANT),user)

PRODUCT_PACKAGES += \
	STPerf

# ST applications compiled with the speed compiler filter
PRODUCT_DEXPREOPT_SPEED_APPS += \
	STPerf

# Allow to skip waiting proper correction
PRODUCT_PROPERTY_OVERRIDES += \
	debug.skip_fgs_manifest_type_check=true

endif

# Updater Sample application
ifneq ($(TARGET_BUILD_VARIANT),user)
# TODO : validate update engine solution
# PRODUCT_PACKAGES += \
# 	SystemUpdaterSample
endif

endif

#### ST CUSTOM END ####

# Android Live-LocK Daemon (catch kernel deadlocks and mitigate). Useful for VTS
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_PACKAGES += \
	llkd

PRODUCT_SET_DEBUGFS_RESTRICTIONS := false
endif

# STM32 image wrapper. Useful for GDB/OpenOCD (debug)
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_HOST_PACKAGES += \
	stm32wrapper4dbg
endif

# temprorary, required for SystemUI logs
PRODUCT_PACKAGES += \
	wmshell.protolog.pb \
	wmshell.protolog.json.gz

# SDK add-on generation
ifneq ($(filter sdk win_sdk sdk_addon,$(MAKECMDGOALS)),)
# Generate SDK only in Eng build variant
ifneq ($(TARGET_BUILD_VARIANT),eng)
$(error Eng build variant must be set to generate SDK. Current build variant is $(TARGET_BUILD_VARIANT), please use lunch command to select eng build variant.)
endif
endif
