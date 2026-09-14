#!/vendor/bin/sh
# sript to find the rpmb block device path

RPMB_BLOCK_DEVICE_LIST="mmcblk0rpmb mmcblk1rpmb mmcblk2rpmb"

for item in ${RPMB_BLOCK_DEVICE_LIST}; do
  if [ -e "/dev/${item}" ]; then
    setprop vendor.rpmb.device ${item}
    echo "initrpmb: RPMB block device found : /dev/${item}" >>/dev/kmsg
    break
  fi
done
