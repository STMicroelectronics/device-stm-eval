#!/vendor/bin/sh

# All modules are installed in /vendor/lib/modules (with modules.dep/alias/softdep).
# modprobe takes module NAMES (not paths) and resolves dependencies itself.
# The -d option is mandatory: by default modprobe only looks in /lib/modules
# (first stage ramdisk).
# Modules listed in the commented sections are installed but NOT loaded by
# default: uncomment the corresponding line to load them.
load_modules() {
    /vendor/bin/modprobe -a -d /vendor/lib/modules "$@"
}

# echo "BootAnalyze: load crypto start">>/dev/kmsg
load_modules libarc4
# echo "BootAnalyze: load crypto end">>/dev/kmsg

# echo "BootAnalyze: IIO driver start">>/dev/kmsg
load_modules kfifo_buf industrialio-triggered-buffer industrialio-hw-consumer \
    industrialio-buffer-cb industrialio-backend
# echo "BootAnalyze: IIO driver end">>/dev/kmsg

# echo "BootAnalyze: load audio start">>/dev/kmsg
# snd-soc-audio-graph-card is loaded LAST (end of MDF section) so all its DAI
# providers (i2s2/hdmi-codec + the two MDF dmic links) exist first; otherwise it
# fails with "parse error" (never retried) and card0 is never created.
load_modules snd-soc-simple-card-utils snd-soc-hdmi-codec snd-soc-dmic snd-soc-spdif-rx \
    snd-soc-spdif-tx snd-soc-stm32-i2s snd-soc-stm32-sai-sub snd-soc-stm32-sai \
    snd-soc-stm32-spdifrx snd-soc-wm-hubs snd-soc-wm8994 wm8994 snd-soc-wm8960
# echo "BootAnalyze: load audio end">>/dev/kmsg

# echo "BootAnalyze: net driver start">>/dev/kmsg
load_modules macsec mii
# echo "BootAnalyze: net driver end">>/dev/kmsg

# echo "BootAnalyze: Wireless driver start">>/dev/kmsg
load_modules rfkill cfg80211 mac80211 wwan
# echo "BootAnalyze: Wireless driver end">>/dev/kmsg

# echo "BootAnalyze: load 6LoWPAN network start">>/dev/kmsg
# load_modules 6lowpan nhc_dest nhc_fragment nhc_hop nhc_ipv6 nhc_mobility nhc_routing nhc_udp
# echo "BootAnalyze: load 6LoWPAN network end">>/dev/kmsg

# echo "BootAnalyze: load IEEE 802.15.4 network start">>/dev/kmsg
# load_modules ieee802154 ieee802154_6lowpan ieee802154_socket mac802154
# echo "BootAnalyze: load IEEE 802.15.4 network end">>/dev/kmsg

# echo "BootAnalyze: load NFC start">>/dev/kmsg
# load_modules nfc
# echo "BootAnalyze: load NFC end">>/dev/kmsg

# echo "BootAnalyze: load CAN start">>/dev/kmsg
load_modules can can-raw can-bcm can-gw can-dev m_can m_can_platform
# echo "BootAnalyze: load CAN end">>/dev/kmsg

# echo "BootAnalyze: load Point to Point Protocol start">>/dev/kmsg
# load_modules slhc ppp_generic bsd_comp ppp_deflate ppp_mppe pppox pptp
# echo "BootAnalyze: load Point to Point Protocol end">>/dev/kmsg

# echo "BootAnalyze: load Layer Two Tunneling Protocol start">>/dev/kmsg
# load_modules l2tp_core l2tp_ppp
# echo "BootAnalyze: load Layer Two Tunneling Protocol end">>/dev/kmsg

# echo "BootAnalyze: load IEEE 802.1Q protocol start">>/dev/kmsg
# load_modules 8021q
# echo "BootAnalyze: load IEEE 802.1Q protocol end">>/dev/kmsg

# echo "BootAnalyze: load Transparent Inter Process Communication protocol start">>/dev/kmsg
# load_modules tipc diag
# echo "BootAnalyze: load Transparent Inter Process Communication protocol end">>/dev/kmsg

# echo "BootAnalyze: load Bluetooth start">>/dev/kmsg
# load_modules bluetooth rfcomm hidp
# echo "BootAnalyze: load Bluetooth end">>/dev/kmsg

# echo "BootAnalyze: load Bluetooth (Broadcom or Qualcomm) start">>/dev/kmsg
# load_modules btbcm btqca hci_uart
# echo "BootAnalyze: load Bluetooth (Broadcom or Qualcomm) end">>/dev/kmsg

# echo "BootAnalyze: load USB monitor start">>/dev/kmsg
# load_modules usbmon
# echo "BootAnalyze: load USB monitor end">>/dev/kmsg

# echo "BootAnalyze: load USB serial start">>/dev/kmsg
load_modules usbserial ftdi_sio
# echo "BootAnalyze: load USB serial end">>/dev/kmsg

# echo "BootAnalyze: load USB Communication Device Class start">>/dev/kmsg
load_modules usbnet cdc_ether cdc_eem cdc_ncm cdc-acm
# echo "BootAnalyze: load USB Communication Device Class end">>/dev/kmsg

# echo "BootAnalyze: load USB Ethernet devices start">>/dev/kmsg
# load_modules smsc smsc75xx smsc95xx rtl8150 r8152 ax88179_178a aqc111 r8153_ecm asix
# echo "BootAnalyze: load USB Ethernet devices end">>/dev/kmsg

# echo "BootAnalyze: load leds start">>/dev/kmsg
load_modules ledtrig-heartbeat ledtrig-default-on leds-gpio leds-pwm
# echo "BootAnalyze: load leds end">>/dev/kmsg

# echo "BootAnalyze: load timers start">>/dev/kmsg
load_modules counter stm32-lptimer stm32-lptimer-cnt stm32-lptimer-trigger \
    stm32-timer-cnt stm32-timer-trigger stm32-timers
# echo "BootAnalyze: load timers end">>/dev/kmsg

# echo "BootAnalyze: load multi-function digital filter start">>/dev/kmsg
load_modules stm32-mdf-core stm32-mdf-serial stm32-mdf-adc stm32_amdf
# All DAI providers loaded now, so register the graph-card machine driver last
# -> card0 binds (pcm0p=i2s/HDMI, pcm1c/pcm2c=dmic), matching OSTL.
load_modules snd-soc-audio-graph-card
# echo "BootAnalyze: load multi-function digital end">>/dev/kmsg

# echo "BootAnalyze: load Ethernet start">>/dev/kmsg
load_modules pps_core ptp pcs_xpcs stmmac stmmac-platform dwmac-stm32
# echo "BootAnalyze: load Ethernet end">>/dev/kmsg

# echo "BootAnalyze: Touchscreen driver start">>/dev/kmsg
# load_modules edt-ft5x06
load_modules ili210x
# echo "BootAnalyze: Touchscreen driver end">>/dev/kmsg

# echo "BootAnalyze: Realtek dongle driver start">>/dev/kmsg
load_modules rtl8xxxu
# echo "BootAnalyze: Realtek dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Mediatek dongle driver start">>/dev/kmsg
load_modules mt76 mt76-usb mt76x02-lib mt76x02-usb mt76x2-common mt76x2u
# echo "BootAnalyze: Mediatek dongle driver end">>/dev/kmsg

# echo "BootAnalyze: TP-Link HTC TL WN722N Wi-Fi dongle driver start">>/dev/kmsg
load_modules ath ath9k_hw ath9k_common ath9k ath9k_htc
# echo "BootAnalyze: TP-Link HTC TL WN722N Wi-Fi dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Broadcom Wi-Fi dongle driver start">>/dev/kmsg
# load_modules brcmutil brcmfmac brcmfmac-wcc brcmfmac-cyw brcmfmac-bca
# echo "BootAnalyze: Broadcom Wi-Fi dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Video/Image driver start">>/dev/kmsg
load_modules v4l2-h264 v4l2-vp9 v4l2-jpeg hantro-vpu
# echo "BootAnalyze: Video/Image driver end">>/dev/kmsg

# echo "BootAnalyze: DCMI camera driver start">>/dev/kmsg
load_modules v4l2-cci imx335 stm32-csi stm32-dcmipp
# echo "BootAnalyze: DCMI camera driver end">>/dev/kmsg

# echo "BootAnalyze: ADC driver start">>/dev/kmsg
load_modules stm32-adc-core stm32-adc
# echo "BootAnalyze: ADC driver end">>/dev/kmsg

# echo "BootAnalyze: PWM driver start">>/dev/kmsg
# load_modules pwm-stm32 pwm-stm32-lp
# echo "BootAnalyze: PWM driver end">>/dev/kmsg

# echo "BootAnalyze: KHeaders module start">>/dev/kmsg
load_modules kheaders
# echo "BootAnalyze: KHeaders module end">>/dev/kmsg

# echo "BootAnalyze: Hypervisor and Virtualization module start">>/dev/kmsg
# load_modules gzvm ptp_kvm virtio_balloon virtio_console virtio_blk virtio_mmio \
#     vmw_vsock_virtio_transport vcpu_stall_detector failover net_failover virtio_net
# echo "BootAnalyze: Hypervisor and Virtualization module end">>/dev/kmsg

# echo "BootAnalyze: 9P protocol modules start">>/dev/kmsg
# load_modules 9pnet 9pnet_fd
# echo "BootAnalyze: 9P protocol modules start">>/dev/kmsg

# echo "BootAnalyze: Virtual IO for device connected through PCIe module start">>/dev/kmsg
# load_modules virtio_pci_modern_dev virtio_pci_legacy_dev virtio_pci
# echo "BootAnalyze: Virtual IO for device connected through PCIe module end">>/dev/kmsg

# echo "BootAnalyze: GKI Register Map modules start">>/dev/kmsg
# load_modules regmap-ram regmap-raw-ram
# echo "BootAnalyze: GKI Register Map modules end">>/dev/kmsg

# echo "BootAnalyze: DDR monitoring modules start">>/dev/kmsg
# load_modules stm32_ddr_pmu
# echo "BootAnalyze: DDR monitoring modules end">>/dev/kmsg

# echo "BootAnalyze: GKI Test modules start">>/dev/kmsg
# load_modules kunit kunit-test kunit-example-test iio-test-format time_test clk_test \
#     clk-gate_test input_test lib_test ext4-inode-test fat_test hid-uclogic-test \
#     soc-topology-test soc-utils-test dev_addr_lists_test regmap-kunit
# echo "BootAnalyze: Test modules end">>/dev/kmsg

setprop vendor.modules.ready 1
