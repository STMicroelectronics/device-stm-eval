/*
 * Copyright (C) 2019 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#include <recovery_ui/device.h>
#include <recovery_ui/screen_ui.h>

#include <dirent.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>

namespace android {
namespace device {
namespace stm {
namespace eval {

constexpr const char* BRIGHTNESS_FILE_STM =
    "/sys/class/backlight/panel-lvds-backlight/brightness";
constexpr const char* MAX_BRIGHTNESS_FILE_STM =
    "/sys/class/backlight/panel-lvds-backlight/max_brightness";

constexpr const char* RPMSG_CTRL_DEV = "/dev/rpmsg_ctrl0";
constexpr const char* RPMSG_CLASS_DIR = "/sys/class/rpmsg";
constexpr const char* RPMSG_DEV_PREFIX = "/dev/rpmsg";
constexpr const char* RPMSG_ENDPOINT_NAME = "display";
constexpr uint32_t RPMSG_ENDPOINT_ADDR = 0x59;
constexpr int RPMSG_TIMEOUT_SECONDS = 10;

struct rpmsg_endpoint_info {
    char name[32];
    uint32_t src;
    uint32_t dst;
};

#define RPMSG_CREATE_EPT_IOCTL _IOW(0xb5, 0x1, struct rpmsg_endpoint_info)

static bool PathExists(const std::string& path) {
    return access(path.c_str(), F_OK) == 0;
}

static bool ReadSmallFile(const std::string& path, std::string* out) {
    out->clear();
    int fd = open(path.c_str(), O_RDONLY | O_CLOEXEC);
    if (fd < 0) {
        return false;
    }

    char buf[256];
    ssize_t len = TEMP_FAILURE_RETRY(read(fd, buf, sizeof(buf) - 1));
    close(fd);
    if (len <= 0) {
        return false;
    }
    buf[len] = '\0';
    *out = buf;
    return true;
}

static bool WaitForPath(const std::string& path, int tries, useconds_t sleep_us) {
    for (int i = 0; i <= tries; ++i) {
        if (PathExists(path)) {
            return true;
        }
        usleep(sleep_us);
    }
    return false;
}

static bool FindExistingRpmsgDev(uint32_t endpoint_addr, std::string* rpmsg_dev) {
    rpmsg_dev->clear();
    DIR* dir = opendir(RPMSG_CLASS_DIR);
    if (dir == nullptr) {
        return false;
    }

    dirent* ent = nullptr;
    while ((ent = readdir(dir)) != nullptr) {
        if (strncmp(ent->d_name, "rpmsg", 5) != 0) {
            continue;
        }

        std::string sysfs_entry = std::string(RPMSG_CLASS_DIR) + "/" + ent->d_name;
        struct stat st = {};
        if (stat(sysfs_entry.c_str(), &st) != 0 || !S_ISDIR(st.st_mode)) {
            continue;
        }

        std::string src_file = sysfs_entry + "/src";
        std::string src_value;
        if (!ReadSmallFile(src_file, &src_value)) {
            continue;
        }

        char* end = nullptr;
        unsigned long val = strtoul(src_value.c_str(), &end, 10);
        if (end == src_value.c_str()) {
            continue;
        }
        if (val == endpoint_addr) {
            *rpmsg_dev = std::string(RPMSG_DEV_PREFIX) + (ent->d_name + 5);
            closedir(dir);
            return true;
        }
    }

    closedir(dir);
    return false;
}

static bool CreateRpmsgEndpoint() {
    int fd = open(RPMSG_CTRL_DEV, O_RDWR | O_CLOEXEC);
    if (fd < 0) {
        return false;
    }

    struct rpmsg_endpoint_info ept = {};
    strncpy(ept.name, RPMSG_ENDPOINT_NAME, sizeof(ept.name) - 1);
    ept.src = RPMSG_ENDPOINT_ADDR;
    ept.dst = RPMSG_ENDPOINT_ADDR;

    int ret = ioctl(fd, RPMSG_CREATE_EPT_IOCTL, &ept);
    close(fd);
    return ret == 0;
}

static bool IsDrmAvailable() {
    if (!PathExists("/proc/device-tree") || !PathExists("/proc/device-tree/compatible")) {
        return false;
    }

    std::string compatible;
    if (!ReadSmallFile("/proc/device-tree/compatible", &compatible)) {
        return false;
    }
    if (compatible.find("stm32mp2") == std::string::npos) {
        return false;
    }

    return PathExists("/sys/class/drm/card0-LVDS-1") ||
           PathExists("/sys/class/drm/card0-DPI-1") ||
           PathExists("/sys/class/drm/card0-HDMI-A-1");
}

static void StopSplashScreenOverRpmsg() {
    if (!WaitForPath(RPMSG_CTRL_DEV, 10, 500000)) {
        return;
    }

    std::string rpmsg_dev;
    if (!FindExistingRpmsgDev(RPMSG_ENDPOINT_ADDR, &rpmsg_dev)) {
        if (!CreateRpmsgEndpoint()) {
            return;
        }

        for (int i = 0; i < RPMSG_TIMEOUT_SECONDS; ++i) {
            if (FindExistingRpmsgDev(RPMSG_ENDPOINT_ADDR, &rpmsg_dev) && PathExists(rpmsg_dev)) {
                break;
            }
            usleep(1000000);
        }
    }

    if (!IsDrmAvailable() || rpmsg_dev.empty() || !PathExists(rpmsg_dev)) {
        return;
    }

    int fd = open(rpmsg_dev.c_str(), O_WRONLY | O_CLOEXEC);
    if (fd < 0) {
        return;
    }

    static constexpr char kStopSplashMsg[] = "STOP_SPLASH_SCREEN\n";
    TEMP_FAILURE_RETRY(write(fd, kStopSplashMsg, sizeof(kStopSplashMsg) - 1));
    close(fd);
}

class ValidUI : public ::ScreenRecoveryUI
{

    bool Init(const std::string& locale) {
        // Basic brightness mechanism = only 1 (100%) or 0
        brightness_normal_ = 100.0;
        brightness_dimmed_ = 100.0;

        brightness_file_ = BRIGHTNESS_FILE_STM;
        max_brightness_file_ = MAX_BRIGHTNESS_FILE_STM;

        StopSplashScreenOverRpmsg();

        return ScreenRecoveryUI::Init(locale);
    }

    ScreenRecoveryUI::KeyAction CheckKey(int key, bool is_long_press) {
        // Recovery core can't tolerate using KEY_POWER as an alias for
        // KEY_DOWN, and a reboot is always triggered. Remap any power
        // key press to KEY_DOWN to allow us to use the power key as
        // a regular key.
        if (key == KEY_POWER && !is_long_press) {
            ScreenRecoveryUI::EnqueueKey(KEY_DOWN);
            return ScreenRecoveryUI::IGNORE;
        }

        return ScreenRecoveryUI::CheckKey(key, is_long_press);
    }
};

} // namespace eval
} // namespace stm
} // namespace device
} // namespace android

Device *make_device()
{
    return new Device(new ::android::device::stm::eval::ValidUI());
}
