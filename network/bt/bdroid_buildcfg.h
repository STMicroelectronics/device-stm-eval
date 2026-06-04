/*
 * Copyright (C) 2012 The Android Open Source Project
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

#ifndef _BDROID_BUILDCFG_H
#define _BDROID_BUILDCFG_H

#define BTM_DEF_LOCAL_NAME "Android Bluedroid"

/*
 * MAJOR SERVICE CLASS (0x5A): NETWORKING | CAPTURING | OBJECT TRANSFER | TELEPHONY
 * MAJOR DEVICE CLASS (0x01): COMPUTER
 * MINOR DEVICE CLASS (0x1C): TABLET */
#define BTA_DM_COD {0x5A, 0x01, 0x1C}

/* Disable CLOCK_BOOTTIME_ALARM usage waiting kernel configuration clarification */
#define KERNEL_MISSING_CLOCK_BOOTTIME_ALARM TRUE

/* Disable HFP profile */
#define BTIF_HF_SERVICES (BTA_HSP_SERVICE_MASK)
#define BTIF_HF_SERVICE_NAMES  { BTIF_HSAG_SERVICE_NAME, NULL }

/* Disable unecessary profiles (to be completed)
 * Personal Area Network Profile: Disable 
 * Bluetooth Network Encapsulation Protocol: Disable
 * Audio/Video Distribution Transport Protocol: Disable
 * A/V ​​Control Transport: Disable
 * Synchronous Connection Oriented link: Disable
 * */
#define BTA_PAN_INCLUDED FALSE
#define BNEP_INCLUDED FALSE
#define AVDT_INCLUDED FALSE
#define PAN_INCLUDED FALSE
#define AVCT_INCLUDED FALSE
#define SCO_INCLUDED FALSE

#endif
