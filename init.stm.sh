#!/vendor/bin/sh

# echo "BootAnalyze: load crypto start">>/dev/kmsg
insmod /vendor/lib/modules/libarc4.ko
# echo "BootAnalyze: load crypto end">>/dev/kmsg

# echo "BootAnalyze: IIO driver start">>/dev/kmsg
insmod /vendor/lib/modules/kfifo_buf.ko
insmod /vendor/lib/modules/industrialio-triggered-buffer.ko
insmod /vendor/lib/modules/industrialio-hw-consumer.ko
insmod /vendor/lib/modules/industrialio-buffer-cb.ko
insmod /vendor/lib/modules/industrialio-backend.ko
# echo "BootAnalyze: IIO driver end">>/dev/kmsg

# echo "BootAnalyze: load audio start">>/dev/kmsg
# insmod /vendor/lib/modules/snd-soc-simple-card-utils.ko
# insmod /vendor/lib/modules/snd-soc-audio-graph-card.ko
# insmod /vendor/lib/modules/snd-soc-hdmi-codec.ko
# insmod /vendor/lib/modules/snd-soc-dmic.ko
# insmod /vendor/lib/modules/snd-soc-spdif-rx.ko
# insmod /vendor/lib/modules/snd-soc-spdif-tx.ko
# insmod /vendor/lib/modules/snd-soc-stm32-i2s.ko
# insmod /vendor/lib/modules/snd-soc-stm32-sai-sub.ko
# insmod /vendor/lib/modules/snd-soc-stm32-sai.ko
# insmod /vendor/lib/modules/snd-soc-stm32-spdifrx.ko
# insmod /vendor/lib/modules/snd-soc-wm-hubs.ko
# insmod /vendor/lib/modules/snd-soc-wm8994.ko
# insmod /vendor/lib/modules/wm8994.ko
# echo "BootAnalyze: load audio end">>/dev/kmsg

# echo "BootAnalyze: net driver start">>/dev/kmsg
insmod /vendor/lib/modules/macsec.ko
insmod /vendor/lib/modules/tls.ko
insmod /vendor/lib/modules/mii.ko
# echo "BootAnalyze: net driver end">>/dev/kmsg

# echo "BootAnalyze: Wireless driver start">>/dev/kmsg
insmod /vendor/lib/modules/rfkill.ko
insmod /vendor/lib/modules/cfg80211.ko
insmod /vendor/lib/modules/mac80211.ko
insmod /vendor/lib/modules/wwan.ko
# echo "BootAnalyze: Wireless driver end">>/dev/kmsg

# echo "BootAnalyze: load 6LoWPAN network start">>/dev/kmsg
# insmod /vendor/lib/modules/6lowpan.ko
# insmod /vendor/lib/modules/nhc_dest.ko
# insmod /vendor/lib/modules/nhc_fragment.ko
# insmod /vendor/lib/modules/nhc_hop.ko
# insmod /vendor/lib/modules/nhc_ipv6.ko
# insmod /vendor/lib/modules/nhc_mobility.ko
# insmod /vendor/lib/modules/nhc_routing.ko
# insmod /vendor/lib/modules/nhc_udp.ko
# echo "BootAnalyze: load 6LoWPAN network end">>/dev/kmsg

# echo "BootAnalyze: load IEEE 802.15.4 network start">>/dev/kmsg
# insmod /vendor/lib/modules/ieee802154.ko
# insmod /vendor/lib/modules/ieee802154_6lowpan.ko
# insmod /vendor/lib/modules/ieee802154_socket.ko
# insmod /vendor/lib/modules/mac802154.ko
# echo "BootAnalyze: load IEEE 802.15.4 network end">>/dev/kmsg

# echo "BootAnalyze: load NFC start">>/dev/kmsg
# insmod /vendor/lib/modules/nfc.ko
# echo "BootAnalyze: load NFC end">>/dev/kmsg

# echo "BootAnalyze: load CAN start">>/dev/kmsg
insmod /vendor/lib/modules/can.ko
insmod /vendor/lib/modules/can-raw.ko
insmod /vendor/lib/modules/can-bcm.ko
insmod /vendor/lib/modules/can-gw.ko
insmod /vendor/lib/modules/can-dev.ko
insmod /vendor/lib/modules/m_can.ko
insmod /vendor/lib/modules/m_can_platform.ko
# echo "BootAnalyze: load CAN end">>/dev/kmsg

# echo "BootAnalyze: load Point to Point Protocol start">>/dev/kmsg
# insmod /vendor/lib/modules/slhc.ko
# insmod /vendor/lib/modules/ppp_generic.ko
# insmod /vendor/lib/modules/bsd_comp.ko
# insmod /vendor/lib/modules/ppp_deflate.ko
# insmod /vendor/lib/modules/ppp_mppe.ko
# insmod /vendor/lib/modules/pppox.ko
# insmod /vendor/lib/modules/pptp.ko
# echo "BootAnalyze: load Point to Point Protocol end">>/dev/kmsg

# echo "BootAnalyze: load Layer Two Tunneling Protocol start">>/dev/kmsg
# insmod /vendor/lib/modules/l2tp_core.ko
# insmod /vendor/lib/modules/l2tp_ppp.ko
# echo "BootAnalyze: load Layer Two Tunneling Protocol end">>/dev/kmsg

# echo "BootAnalyze: load IEEE 802.1Q protocol start">>/dev/kmsg
# insmod /vendor/lib/modules/8021q.ko
# echo "BootAnalyze: load IEEE 802.1Q protocol end">>/dev/kmsg

# echo "BootAnalyze: load Transparent Inter Process Communication protocol start">>/dev/kmsg
# insmod /vendor/lib/modules/tipc.ko
# insmod /vendor/lib/modules/diag.ko
# echo "BootAnalyze: load Transparent Inter Process Communication protocol end">>/dev/kmsg

# echo "BootAnalyze: load Bluetooth start">>/dev/kmsg
# insmod /vendor/lib/modules/bluetooth.ko
# insmod /vendor/lib/modules/rfcomm.ko
# insmod /vendor/lib/modules/hidp.ko
# echo "BootAnalyze: load Bluetooth end">>/dev/kmsg

# echo "BootAnalyze: load Bluetooth (Broadcom or Qualcomm) start">>/dev/kmsg
# insmod /vendor/lib/modules/btbcm.ko
# insmod /vendor/lib/modules/btqca.ko
# insmod /vendor/lib/modules/hci_uart.ko
# echo "BootAnalyze: load Bluetooth (Broadcom or Qualcomm) end">>/dev/kmsg

# echo "BootAnalyze: load USB monitor start">>/dev/kmsg
# insmod /vendor/lib/modules/usbmon.ko
# echo "BootAnalyze: load USB monitor end">>/dev/kmsg

# echo "BootAnalyze: load USB serial start">>/dev/kmsg
insmod /vendor/lib/modules/usbserial.ko
insmod /vendor/lib/modules/ftdi_sio.ko
# echo "BootAnalyze: load USB serial end">>/dev/kmsg

# echo "BootAnalyze: load USB Communication Device Class start">>/dev/kmsg
insmod /vendor/lib/modules/usbnet.ko
insmod /vendor/lib/modules/cdc_ether.ko
insmod /vendor/lib/modules/cdc_eem.ko
insmod /vendor/lib/modules/cdc_ncm.ko
insmod /vendor/lib/modules/cdc-acm.ko
# echo "BootAnalyze: load USB Communication Device Class end">>/dev/kmsg

# echo "BootAnalyze: load USB Ethernet devices start">>/dev/kmsg
# insmod /vendor/lib/modules/smsc.ko
# insmod /vendor/lib/modules/smsc75xx.ko
# insmod /vendor/lib/modules/smsc95xx.ko
# insmod /vendor/lib/modules/rtl8150.ko
# insmod /vendor/lib/modules/r8152.ko
# insmod /vendor/lib/modules/ax88179_178a.ko
# insmod /vendor/lib/modules/aqc111.ko
# insmod /vendor/lib/modules/r8153_ecm.ko
# insmod /vendor/lib/modules/asix.ko
# echo "BootAnalyze: load USB Ethernet devices end">>/dev/kmsg

# echo "BootAnalyze: load leds start">>/dev/kmsg
insmod /vendor/lib/modules/ledtrig-heartbeat.ko
insmod /vendor/lib/modules/ledtrig-default-on.ko
insmod /vendor/lib/modules/leds-gpio.ko
insmod /vendor/lib/modules/leds-pwm.ko
# echo "BootAnalyze: load leds end">>/dev/kmsg

# echo "BootAnalyze: load timers start">>/dev/kmsg
insmod /vendor/lib/modules/counter.ko
insmod /vendor/lib/modules/stm32-lptimer.ko
insmod /vendor/lib/modules/stm32-lptimer-cnt.ko
insmod /vendor/lib/modules/stm32-lptimer-trigger.ko
insmod /vendor/lib/modules/stm32-timer-cnt.ko
insmod /vendor/lib/modules/stm32-timer-trigger.ko
insmod /vendor/lib/modules/stm32-timers.ko
# echo "BootAnalyze: load timers end">>/dev/kmsg

# echo "BootAnalyze: load multi-function digital filter start">>/dev/kmsg
insmod /vendor/lib/modules/stm32-mdf-core.ko
insmod /vendor/lib/modules/stm32-mdf-serial.ko
insmod /vendor/lib/modules/stm32-mdf-adc.ko
# insmod /vendor/lib/modules/stm32_amdf.ko
# echo "BootAnalyze: load multi-function digital end">>/dev/kmsg

# echo "BootAnalyze: load Ethernet start">>/dev/kmsg
insmod /vendor/lib/modules/pps_core.ko
insmod /vendor/lib/modules/ptp.ko
insmod /vendor/lib/modules/pcs_xpcs.ko
insmod /vendor/lib/modules/stmmac.ko
insmod /vendor/lib/modules/stmmac-platform.ko
insmod /vendor/lib/modules/dwmac-stm32.ko
# echo "BootAnalyze: load Ethernet end">>/dev/kmsg

# echo "BootAnalyze: Touchscreen driver start">>/dev/kmsg
# insmod /vendor/lib/modules/edt-ft5x06.ko
insmod /vendor/lib/modules/ili210x.ko
# echo "BootAnalyze: Touchscreen driver end">>/dev/kmsg

# echo "BootAnalyze: Realtek dongle driver start">>/dev/kmsg
# insmod /vendor/lib/modules/rtl8xxxu.ko
# echo "BootAnalyze: Realtek dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Mediatek dongle driver start">>/dev/kmsg
insmod /vendor/lib/modules/mt76.ko
insmod /vendor/lib/modules/mt76-usb.ko
insmod /vendor/lib/modules/mt76x02-lib.ko
insmod /vendor/lib/modules/mt76x02-usb.ko
insmod /vendor/lib/modules/mt76x2-common.ko
insmod /vendor/lib/modules/mt76x2u.ko
# echo "BootAnalyze: Mediatek dongle driver end">>/dev/kmsg

# echo "BootAnalyze: TP-Link HTC TL WN722N Wi-Fi dongle driver start">>/dev/kmsg
# insmod /vendor/lib/modules/ath.ko
# insmod /vendor/lib/modules/ath9k_hw.ko
# insmod /vendor/lib/modules/ath9k_common.ko
# insmod /vendor/lib/modules/ath9k.ko
# insmod /vendor/lib/modules/ath9k_htc.ko
# echo "BootAnalyze: TP-Link HTC TL WN722N Wi-Fi dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Broadcom Wi-Fi dongle driver start">>/dev/kmsg
# insmod /vendor/lib/modules/brcmutil.ko
# insmod /vendor/lib/modules/brcmfmac.ko
# insmod /vendor/lib/modules/brcmfmac-wcc.ko
# insmod /vendor/lib/modules/brcmfmac-cyw.ko
# insmod /vendor/lib/modules/brcmfmac-bca.ko
# echo "BootAnalyze: Broadcom Wi-Fi dongle driver end">>/dev/kmsg

# echo "BootAnalyze: Video/Image driver start">>/dev/kmsg
insmod /vendor/lib/modules/v4l2-h264.ko
insmod /vendor/lib/modules/v4l2-vp9.ko
insmod /vendor/lib/modules/v4l2-jpeg.ko
insmod /vendor/lib/modules/hantro-vpu.ko
# echo "BootAnalyze: Video/Image driver end">>/dev/kmsg

# echo "BootAnalyze: DCMI camera driver start">>/dev/kmsg
insmod /vendor/lib/modules/v4l2-cci.ko
insmod /vendor/lib/modules/imx335.ko
insmod /vendor/lib/modules/stm32-csi.ko
insmod /vendor/lib/modules/stm32-dcmipp.ko
# echo "BootAnalyze: DCMI camera driver end">>/dev/kmsg

# echo "BootAnalyze: ADC driver start">>/dev/kmsg
insmod /vendor/lib/modules/stm32-adc-core.ko
insmod /vendor/lib/modules/stm32-adc.ko
# echo "BootAnalyze: ADC driver end">>/dev/kmsg

# echo "BootAnalyze: PWM driver start">>/dev/kmsg
# insmod /vendor/lib/modules/pwm-stm32.ko
# insmod /vendor/lib/modules/pwm-stm32-lp.ko
# echo "BootAnalyze: PWM driver end">>/dev/kmsg

# echo "BootAnalyze: Copro driver start">>/dev/kmsg
# insmod /vendor/lib/modules/stm32_rproc.ko
# insmod /vendor/lib/modules/stm32_m0_rproc.ko
insmod /vendor/lib/modules/rpmsg_ns.ko
insmod /vendor/lib/modules/virtio_rpmsg_bus.ko
insmod /vendor/lib/modules/rpmsg_tty
insmod /vendor/lib/modules/irq-rpmsg.ko
# echo "BootAnalyze: Copro driver end">>/dev/kmsg

# echo "BootAnalyze: KHeaders module start">>/dev/kmsg
insmod /vendor/lib/modules/kheaders.ko
# echo "BootAnalyze: KHeaders module end">>/dev/kmsg

# echo "BootAnalyze: Hypervisor and Virtualization module start">>/dev/kmsg
# insmod /vendor/lib/modules/gzvm.ko
# insmod /vendor/lib/modules/ptp_kvm.ko
# insmod /vendor/lib/modules/virtio_balloon.ko
# insmod /vendor/lib/modules/virtio_console.ko
# insmod /vendor/lib/modules/virtio_blk.ko
# insmod /vendor/lib/modules/virtio_mmio.ko
# insmod /vendor/lib/modules/vmw_vsock_virtio_transport.ko
# insmod /vendor/lib/modules/vcpu_stall_detector.ko
# insmod /vendor/lib/modules/failover.ko
# insmod /vendor/lib/modules/net_failover.ko
# insmod /vendor/lib/modules/virtio_net.ko
# echo "BootAnalyze: Hypervisor and Virtualization module end">>/dev/kmsg

# echo "BootAnalyze: 9P protocol modules start">>/dev/kmsg
# insmod /vendor/lib/modules/9pnet.ko
# insmod /vendor/lib/modules/9pnet_fd.ko
# echo "BootAnalyze: 9P protocol modules start">>/dev/kmsg

# echo "BootAnalyze: Virtual IO for device connected through PCIe module start">>/dev/kmsg
# insmod /vendor/lib/modules/virtio_pci_modern_dev.ko
# insmod /vendor/lib/modules/virtio_pci_legacy_dev.ko
# insmod /vendor/lib/modules/virtio_pci.ko
# echo "BootAnalyze: Virtual IO for device connected through PCIe module end">>/dev/kmsg

# echo "BootAnalyze: GKI Register Map modules start">>/dev/kmsg
# insmod /vendor/lib/modules/regmap-ram.ko
# insmod /vendor/lib/modules/regmap-raw-ram.ko
# echo "BootAnalyze: GKI Register Map modules end">>/dev/kmsg

# echo "BootAnalyze: DDR monitoring modules start">>/dev/kmsg
# insmod /vendor/lib/modules/stm32_ddr_pmu.ko
# echo "BootAnalyze: DDR monitoring modules end">>/dev/kmsg

# echo "BootAnalyze: GKI Test modules start">>/dev/kmsg
# insmod /vendor/lib/modules/kunit.ko
# insmod /vendor/lib/modules/kunit-test.ko
# insmod /vendor/lib/modules/kunit-example-test.ko
# insmod /vendor/lib/modules/iio-test-format.ko
# insmod /vendor/lib/modules/time_test.ko
# insmod /vendor/lib/modules/clk_test.ko
# insmod /vendor/lib/modules/clk-gate_test.ko
# insmod /vendor/lib/modules/input_test.ko
# insmod /vendor/lib/modules/lib_test.ko
# insmod /vendor/lib/modules/ext4-inode-test.ko
# insmod /vendor/lib/modules/fat_test.ko
# insmod /vendor/lib/modules/hid-uclogic-test.ko
# insmod /vendor/lib/modules/soc-topology-test.ko
# insmod /vendor/lib/modules/soc-utils-test.ko
# insmod /vendor/lib/modules/dev_addr_lists_test.ko
# insmod /vendor/lib/modules/regmap-kunit.ko
# echo "BootAnalyze: Test modules end">>/dev/kmsg

setprop vendor.modules.ready 1
