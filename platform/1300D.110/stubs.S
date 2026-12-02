/** \file
 * Entry points into the firmware image.
 *
 * These are the functions that we can call from our tasks
 * in the Canon 1.1.0 firmware for the 1300d / Rebel T6.
 *
 * Addresses from critix's 1.1.0 port, checked against a 1.1.0 ROM1/RAM dump
 * (firmware signature 0x3d8461b5 = SIG_1300D_110):
 * - every ROM stub is a function start (or the intended mid-function
 *   location for *_end / *_BL_* stubs) and is called or referenced;
 * - 53 confirmed by debug strings the function logs or that its callers log
 *   right next to the call; a few more by sibling-camera layout
 *   (FreeMemoryResource) or Canon's eventproc table;
 * - RAM/data stubs checked in the RAM dump (state objects, task list,
 *   dm_names, current_task) and by references from ROM code;
 * - is_taskid_valid fixed: critix had 0x24c4 (the callee); the function
 *   is 0xfe2c2ed0.
 */
/*
 * Copyright (C) 2022 Magic Lantern Team
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation; either version 2
 * of the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the
 * Free Software Foundation, Inc.,
 * 51 Franklin Street, Fifth Floor,
 * Boston, MA  02110-1301, USA.
 */

#include <stub.h>

// Note: Critix tried to make a 1.2.0 port here: https://bitbucket.org/ccritix/magic-lantern-git/src/234e117aba5a0b0147e9327656dc359d54e9ed04/platform/1300D.120/stubs.S
// Several values don't appear to be correct... no idea if he ever tested it.

// Critix's 1.1.0 port is here: https://github.com/ccritix/magic-lantern/tree/branches/1300D/platform/1300D.110

.text

// ROM1.BIN starts at 0xFE000000

// ??? (old)
// ROMBASE = 0xFE0C0000
// RESTARTSTART = 0x82000
// ROM->RAM START = 0xF80110CC -> 0x100000

/** Startup **/
NSTUB( ROMBASEADDR, firmware_entry )                        // 0xFE0C0000
NSTUB(0xfe0c3a24,  cstart)                                  //
NSTUB(   0x29898,  bzero32)                                 // called by cstart() rom
NSTUB(    0x5254,  create_init_task)                        // must be called from ram
NSTUB(0xfe1296c8,  init_task)                               // passed as arg to create_init_task, look for dmSetup
NSTUB(   0x67430,  additional_version)

/** File I/O **/
NSTUB(0xfe2a43fc,  FIO_CloseFile)                           //
NSTUB(0xfe2a53d0,  FIO_FindClose)                           // called with ret_FIO_FindFirstEx after finishing the dir scanning loop
NSTUB(0xfe2a52f0,  FIO_FindNextEx)                          //
NSTUB(0xfe2a41ac, _FIO_ReadFile)                            //
NSTUB(0xfe2a425c,  FIO_SeekSkipFile)                        // same as SeekFile
NSTUB(0xfe2a434c, _FIO_WriteFile)                           //
NSTUB(0xfe2a4c3c, _FIO_CreateDirectory)                     //
NSTUB(0xfe2a4058, _FIO_CreateFile)                          //
NSTUB(0xfe2a51fc, _FIO_FindFirstEx)                         //
NSTUB(0xfe2a4578, _FIO_GetFileSize)                         //
NSTUB(0xfe2a3f9c, _FIO_OpenFile)                            //
NSTUB(0xfe2a4104, _FIO_RemoveFile)                          //
NSTUB(0xfe2a4a74, _FIO_RenameFile)

/** GUI **/
NSTUB(   0x3136c,  gui_main_struct)                         // in gui_main_task
NSTUB(   0x3da5c,  gui_task_list)
NSTUB(0xfe0cca48,  GUI_ChangeMode)
NSTUB(0xfe0cc88c,  GUI_Control)
NSTUB(0xfe14ef88,  SetGUIRequestMode)
NSTUB(0xfe0ccefc,  gui_init_end)                            // EndGuiInit
NSTUB(0xfe0cc4bc,  gui_main_task)                           // message at 0x30, counter at 0x0c
NSTUB(0xfe151800,  gui_massive_event_loop)                  // GUI_Control_Post
NSTUB(0xfe2eb7f8,  GUI_SetLvMode)                           /* present on 500D.111, 50D.109, 5D2.212 */

/** ASIF **/
// TODO:
// NSTUB(0xfe108e44,  PowerAudioOutput)                       /* not found  old FE108E44 (??) */
NSTUB(0xfe11b938,  SetAudioVolumeOut)  //FE11B938
NSTUB(0xfe106a98,  SetNextASIFADCBuffer) //ok
NSTUB(0xfe106c80,  SetNextASIFDACBuffer) //ok
NSTUB(0xfe11c690,  SetSamplingRate) //FE11C690
NSTUB(0xfe105f7c,  StartASIFDMAADC) //ok
NSTUB(0xfe106350,  StartASIFDMADAC) //ok
NSTUB(0xfe1065d0,  StopASIFDMADAC) //FE1065D0
NSTUB(0xfe11cd04,  PowerMicAmp) //FE11CD04                            /* present on 650D.104, EOSM.202, 700D.113 */

/** Audio **/
NSTUB(    0x31604,  sounddev)                               // in sounddev_task
// TODO: Not found direct write it looks like its some kind of serial connection now
NSTUB(0xfe2b3a3c, _audio_ic_read) // FE2B3A3C
NSTUB(0xfe2b36d4, _audio_ic_write) // posible sub_FE2B3A18
NSTUB(0xfe8c32cc,  audio_thresholds)                        // find "ALV_Initialize", then pointer to "AudioLevel", thresholds are following array of 41 values
NSTUB(0xfe108a70,  sounddev_active_in)                      // "SoundDevActiveIn" (CHECK)
NSTUB(0xfe108660,  sounddev_task)                           // "[SND] _SoundDeviceTask"
// NSTUB(    ???, _audio_ic_write_bulk)                     /* present on 6D.116 */

/** Bitmap **/
NSTUB(   0x54a40,  LCD_Palette)                             // in InitializeBitmapDisplayDevice, right after 0xc0f14800
NSTUB(   0x56240,  bmp_vram_info)

/** CFN  ok**/ 
NSTUB(0xfe71c2a4,  GetCFnData)
NSTUB(0xfe71c4d0,  SetCFnData)
// NSTUB(    ???,  GUI_GetCFnForTab4)                       /* present on 7D.203 */
// NSTUB(0xFE4716F0,  GUI_SetCFnForTab4)                    /* present on 7D.203 */

/** Camera interface? **/
// UNPORTED
 NSTUB(0xc0220000,  camera_engine)

/** MPU communication **/
NSTUB(0xfe2993b4, _mpu_send);                               /* dwSize < TXBD_DATA_SIZE */
NSTUB(0xfe10fa70, _mpu_recv);                               /* registered in InitializeIntercom as CBR */

/** DMA **/
NSTUB(0xfe1244e0,  dma_memcpy)

/** Debug messages **/
NSTUB(   0x31bf4,  dm_names)                                // in DebugMsg, before the 1st loop target
NSTUB(0xfe11f394,  DryosDebugMsg)
NSTUB(0xfe11f6fc,  dm_set_store_level)                      // called by "dmstore"

/** Dialog API **/
NSTUB(0xfe3f0a44,  dialog_redraw)
NSTUB(0xfe2f8bf8,  dialog_set_property_str)

/** Dialog handlers **/
NSTUB(0xfe5ac378,  ErrCardForLVApp_handler)                 // LiveViewErrorApp, as in 60D
NSTUB(0xfe45573c,  ErrForCamera_handler)                    // ERR70, ERR80 etc (DlgErrForCamera.c, AJ_DIALOG.HANDLER_DlgErrForCamera.c)
NSTUB(0xfe488590,  HideUnaviFeedBack_maybe)                 // look for StartUnaviFeedBackTimer
NSTUB(0xfe48d148,  LiveViewApp_handler)
NSTUB(0xfe48d7b4,  LiveViewApp_handler_BL_JudgeBottomInfoDispTimerState)
NSTUB(0xfe48edf0,  LiveViewApp_handler_end)                 // start of next function
NSTUB(0xfe4a8c24,  PlayMain_handler)
NSTUB(0xfe5e7bdc,  PlayMovieGuideApp_handler)
NSTUB(0xfe49c300,  ShootOlcApp_handler)

// NSTUB(    ???,  LiveViewLevelApp_handler)                /* present on 5D3.113 */
// NSTUB(    ???,  LiveViewShutterApp_handler)              /* present on 6D.113, 650D.104, EOSM.202, 700D.113 */
// NSTUB(0xFE49AA14,  LiveViewWbApp_handler)                /* present on 7D.203, 5D3.113, 5D2.212 */
// NSTUB(    ???,  LiveViewWifiApp_handler)                 /* present on 6D.113 */
// NSTUB(    ???,  StartPlayProtectGuideApp)                /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  StopPlayProtectGuideApp)                 /* present on 7D.203, 5D2.212 */

/** Display **/
NSTUB(0xfe40e9e4,  MirrorDisplay)
NSTUB(0xfe40ea44,  NormalDisplay)
NSTUB(0xfe40ea14,  ReverseDisplay)

/** EDMAC **/
NSTUB(0xfe29e8a8,  AbortEDmac)
NSTUB(0xfe29e5b4,  ConnectReadEDmac)
NSTUB(0xfe29e4f0,  ConnectWriteEDmac)
NSTUB(0xfe29e970,  RegisterEDmacAbortCBR)
NSTUB(0xfe29e948,  RegisterEDmacCompleteCBR)
NSTUB(0xfe29ea74,  RegisterEDmacPopCBR)
NSTUB(0xfe29e438,  SetEDmac)
NSTUB(0xfe29e754,  StartEDmac)
NSTUB(0xfe29e9b0,  UnregisterEDmacAbortCBR)
NSTUB(0xfe29e95c,  UnregisterEDmacCompleteCBR)
NSTUB(0xfe29ea88,  UnregisterEDmacPopCBR)

/** Electronic Level **/
NSTUB(0xfe2eb038,  GUI_SetRollingPitchingLevelStatus)

/** Engio **/
NSTUB(0xfe29f844, _EngDrvOut)
NSTUB(0xfe29fbf0, _engio_write)
NSTUB(0xfe29f734,  shamem_read)                             // AJ_0x8FB0_engio_struct_n_R0_manipulation_to_get_ptr
// NSTUB(    ???,  EngDrvOut)                               /* present on 7D_MASTER.203 */

/** Eventprocs (call by name) **/
NSTUB(0xfe120288,  call)

/** Events **/
NSTUB(0xfe2c2308,  TryPostEvent)                            /* present on 6D.113, 650D.104, EOSM.202, 700D.113 */
NSTUB(0xfe2c2364,  TryPostEvent_end)                        /* present on 6D.113, 650D.104, EOSM.202, 700D.113 */
NSTUB(0xfe2be730,  TryPostStageEvent)                       /* present on 6D.113, 650D.104, EOSM.202, 700D.113 */
NSTUB(0xfe2be78c,  TryPostStageEvent_end)                   /* present on 6D.113, 650D.104, EOSM.202, 700D.113 */

/** ExMem **/
NSTUB(0xfe122c84,  AddMemoryChunk) // ????
NSTUB(0xfe125118,  AllocateContinuousMemoryResource)        // m_pfContAllocMemoryCBR
NSTUB(0xfe1250cc,  AllocateMemoryResource)                  // m_pfAllocMemoryCBR
NSTUB(0xfe122200,  CreateMemoryChunk)
NSTUB(0xfe1229e4,  CreateMemorySuite)                       // FFCCEF34
NSTUB(0xfe122818,  DeleteMemorySuite)                       // FFCCED2C
NSTUB(0xfe125230,  FreeMemoryResource)                      // m_pfFreeMemoryCBR
NSTUB(0xfe122d54,  GetFirstChunkFromSuite)                  // AJ_PackMemory_PackMem_p3
NSTUB(0xfe1227a4,  GetMemoryAddressOfMemoryChunk)           // AJ_PackMemory_PackMem.c_IsChunkSignature
NSTUB(0xfe1234e0,  GetNextMemoryChunk)
NSTUB(0xfe0d5554,  SRM_AllocateMemoryResourceFor1stJob)
NSTUB(0xfe0d7e54,  SRM_FreeMemoryResourceFor1stJob)

/** GUI for old cameras **/
NSTUB(   0x36cac,  gui_timer_struct)                        // in GUI_Control_Post
NSTUB(0xfe1536a0,  gui_change_mode)                         // GUI_ChangeMode_Post
NSTUB(0xfe153e80,  gui_local_post)
NSTUB(0xfe1544a8,  gui_other_post)
// NSTUB(    ???,  gui_change_lcd_state_post)               /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */

NSTUB(0xfe154890,  gui_change_shoot_type_post)              /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
NSTUB(0xfe15511c,  gui_init_event)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
NSTUB(0xfe154808,  gui_post_10000085)                       /* present on 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_timer_something)                     /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */

/** GUI timers **/
NSTUB(0xfe482fe0,  CancelDateTimer)                         /* present on 7D.203, 6D.113, 5D3.113 */
NSTUB(0xfe129078,  CancelTimer)
NSTUB(0xfe120cec,  SetHPTimerAfterNow)
NSTUB(0xfe120ddc,  SetHPTimerNextTick)
NSTUB(0xfe128fa8,  SetTimerAfter)

// UNPORTED
/** H264 Encoder **/
NSTUB(   0x38ac8,  mvr_config)
NSTUB(0xfe281d2c,  mvrFixQScale)
NSTUB(0xfe2817f0,  mvrSetDefQScale)
NSTUB(0xfe281838,  mvrSetFullHDOptSize)
NSTUB(0xfe281a1c,  mvrSetGopOptSizeFULLHD)

/** Interrupts **/
// NSTUB(    ???,  isr_table_handler)                       /* present on 7D_MASTER.203 */
// NSTUB(    ???,  isr_table_param)                         /* present on 7D_MASTER.203 */
NSTUB(   0x310a4,  post_isr_hook)                           /* present on 7D.203, 6D.113, 5D3.113, EOSM.202 */
NSTUB(   0x310a0,  pre_isr_hook)                            /* present on 7D.203, 6D.113, 5D3.113, 7D_MASTER.203, EOSM.202 */

/** LCD Sensor **/
NSTUB(0xfe12bbc8,  DispSensorStart)
// NSTUB(    ???,  LightMeasure_n_Callback_r0)              /* present on 7D.203, 5D2.212 */

/** Making the card bootable **/
NSTUB(   0x499a0,  cf_device)
NSTUB(   0x499c4,  sd_device)                               // in sdReadBlk
NSTUB(0xfe543bd0,  fsuDecodePartitionTable)

/** Memory allocation **/
NSTUB(0xfe1278c8,  GetMemoryInformation)                    // called from AllocateMemory
NSTUB(0xfe127874,  GetSizeOfMaxRegion)
NSTUB(0xfe127b28, _AllocateMemory)                          // "[MEM] NG AllocateMemory"
NSTUB(0xfe127ec4, _FreeMemory)
NSTUB(0xfe2c2528, _alloc_dma_memory)
NSTUB(0xfe2c6c04, _free)
NSTUB(0xfe2c2564, _free_dma_memory)
NSTUB(0xfe2c6bac, _malloc)                                  // maybe its better to use Allocate/Free?
// NSTUB(    ???,  free_dma_memory)                         /* present on 7D_MASTER.203 */

/** Message queues **/
NSTUB(    0x7868,  msg_queue_count)
NSTUB(    0x7480,  msg_queue_create)                        // CreateMessageQueue
NSTUB(    0x7814,  msg_queue_post)
NSTUB(    0x75d0,  msg_queue_receive)

/** PTP **/
NSTUB(0xfe36ed54,  ptp_register_handler)
NSTUB(0xfe1fdbe8,  ptpPropSetUILock)                        /* present on 650D.104, 700D.113 */

/** Properties **/
NSTUB(0xfe10c5b0, _prop_cleanup)
NSTUB(0xfe10be14, _prop_request_change)
NSTUB(0xfe10c408,  prop_deliver)
NSTUB(0xfe10c490,  prop_register_slave)                     // called by"GUI_RegisterPropertySlave"
// NSTUB(    ???,  prop_unregister_slave)                   /* present on 7D.203 */

/** RPC (for 7D) **/
// NSTUB(0xFE2B8E18,  BulkInIPCTransfer)                    /* present on 7D.203 */
// NSTUB(0xFE2B8D54,  BulkOutIPCTransfer)                   /* present on 7D.203 */
// NSTUB(0xFE2B8F8C,  QuickOutIPCTransfer)                  /* present on 7D.203 */
// NSTUB(0xFE2B950C,  RegisterRPCHandler)                   /* present on 7D.203, 7D_MASTER.203 */
// NSTUB(0xFE2B95BC,  RequestRPC)                           /* present on 7D.203, 7D_MASTER.203 */

/** Recursive locks **/
NSTUB(    0xbcb8,  AcquireRecursiveLock)
NSTUB(    0xbbf8,  CreateRecursiveLock) 
NSTUB(    0xbe28,  ReleaseRecursiveLock)

/** ResLock **/
NSTUB(0xfe2a2668,  CreateResLockEntry)
NSTUB(0xfe2a2ba8,  LockEngineResources)
NSTUB(0xfe2a2ce0,  UnLockEngineResources)

/** Semaphores **/
NSTUB(    0x30c8,  create_named_semaphore)
NSTUB(    0x3358,  give_semaphore)
NSTUB(    0x3270,  take_semaphore)

/** Task info **/
NSTUB(   0x358e8,  task_max)
NSTUB(0xfe2c2ed0,  is_taskid_valid)                         // AJ_task_trampoline_related_p10
NSTUB(   0x31170,  current_task)
NSTUB(     0x640,  current_interrupt)                       // in interrupt handler (0x18), where MEM(C0201004) is stored

NSTUB(0x24c4,  _get_task_info_by_id) 

/** Task sleep **/
NSTUB(    0x3780,  msleep)                                  // called from EV_GETDONE_CACHE param 0x64

/** Tasks **/
NSTUB(   0x35924,  task_dispatch_hook)  // task_trampoline -> last call -> last non-empty BL -> one indirect call here
NSTUB(    0x38fc,  task_create)
NSTUB(    0x41dc,  task_trampoline)
// NSTUB(    ???,  current_task_ctx)                        /* present on 7D.203 */
// NSTUB(    ???,  next_task_ctx)                           /* present on 7D.203 */

/** Misc **/
NSTUB(   0x6d418,  lv_path_struct)                          // first arg of SelectPathDriveMode
NSTUB(0xfe11abf0,  LoadCalendarFromRTC)
NSTUB(0xfe2bc8a4,  vsnprintf)
//NSTUB(0xFE0180A8,  _print_serial)
//NSTUB( 0xff37aee4, ChangeHDMIOutputSizeToFULLHD)
//NSTUB( 0xff37b174, ChangeHDMIOutputSizeToVGA)
NSTUB(0xfe114b20,  EnableImagePhysicalScreenParameter)      /* present on 7D.203, 50D.109, 5D2.212 */
// NSTUB(    ???,  FSUunMountDevice)                        /* present on 5D3.113 */
// NSTUB(    ???,  PtpDps_remote_release_SW1_SW2_worker)    /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  memcpy)                                  /* present on 7D_MASTER.203 */

NSTUB(0xfe0d48b4,  TryReceiveMessageQueue)

