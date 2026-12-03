#include "all_features.h"
/* Can't Be Implemented */
#undef FEATURE_FORCE_LIVEVIEW // Already Live View
#undef FEATURE_MLU // 1300D has no mirror lockup custom function; get_mlu/set_mlu are stubs (cfn.c)
#undef FEATURE_MLU_HANDHELD
#undef FEATURE_STICKY_DOF // No DOF button
#undef FEATURE_IMAGE_EFFECTS // DigicV new effects check "Art Filter"
#undef FEATURE_INTERMEDIATE_ISO_PHOTO_DISPLAY // Well.. it will work in 1 mode
#undef FEATURE_VOICE_TAGS // Just to be sure
//#undef FEATURE_SHUTTER_FINE_TUNING //It works! Timer values are not applied until you press record (this is normal for EOSM)

//#undef FEATURE_DIGITAL_ZOOM_SHORTCUT
//#undef FEATURE_LV_3RD_PARTY_FLASH
//#undef FEATURE_EYEFI_TRICKS
//#define FEATURE_DIGITAL_ZOOM_SHORTCUT
//#define FEATURE_LV_3RD_PARTY_FLASH
////#define FEATURE_FLASH_TWEAKS
//#define FEATURE_EYEFI_TRICKS

/* Working */
#define FEATURE_CROP_MODE_HACK
#define FEATURE_AUDIO_REMOTE_SHOT
//#undef FEATURE_CROP_MODE_HACK
//#undef FEATURE_AUDIO_REMOTE_SHOT


/* ////Working EOSM*/
//#define DEBUG_TASK_HOOK


#undef FEATURE_INTERMEDIATE_ISO_PHOTO_DISPLAY

//cristi
#define FEATURE_EXPO_OVERRIDE
//#undef FEATURE_EXPO_OVERRIDE
#undef FEATURE_LV_ZOOM_SETTINGS
//#undef FEATURE_EXPO_ISO // re-enabled: fits in the 576K reserved area



//#undef FEATURE_FLEXINFO
#define FEATURE_FLEXINFO
//#define FEATURE_FLEXINFO_FULL

//disable Show Task from Debug Menu
//#define FEATURE_SHOW_TASKS
//#undef FEATURE_SHOW_TASKS
//#undef FEATURE_SHOW_CPU_USAGE
//#undef FEATURE_SHOW_GUI_EVENTS

#undef FEATURE_SHOW_IMAGE_BUFFERS_INFO
#undef FEATURE_SHOW_EDMAC_INFO

#undef FEATURE_SHOW_SIGNATURE
#undef CONFIG_TSKMON
/* No automatic ROM backup at startup: copying ROM0 (0xF0000000) with memcpy
 * hangs on the 1300D, so ML/LOGS/ROM0.BIN stays at 0 KB and the copy is retried
 * at every power-on. In movie mode LiveView is already running then, and the
 * camera freezes. Use Debug -> Dump ROM and RAM instead (works). */
#undef CONFIG_AUTOBACKUP_ROM

//#define CONFIG_PTP


/* Some Hope Yet */
//#undef FEATURE_RACK_FOCUS
//#undef FEATURE_FOCUS_STACKING
#undef FEATURE_GHOST_IMAGE // No way to pick image but works.
//#undef FEATURE_SET_MAINDIAL // enabled: PLAY actions use Left/Right on 1300D (tweaks.c)
//#undef FEATURE_PLAY_EXPOSURE_FUSION // enabled
//#undef FEATURE_PLAY_COMPARE_IMAGES // enabled
//#undef FEATURE_PLAY_TIMELAPSE // enabled
//#undef FEATURE_PLAY_EXPOSURE_ADJUST // enabled
//#undef FEATURE_QUICK_ZOOM // enabled
#undef FEATURE_QUICK_ERASE // needs SET+Trash; 1300D has no Trash button event
//#undef FEATURE_LV_FOCUS_BOX_FAST // enabled
//#undef FEATURE_LV_FOCUS_BOX_SNAP // enabled
//#undef FEATURE_ARROW_SHORTCUTS // enabled
#undef FEATURE_MAGIC_ZOOM_FULL_SCREEN // https://bitbucket.org/hudson/magic-lantern/issue/2272/full-screen-magic-zoom-is-garbled-on-700d

//#define FEATURE_EYEFI_TRICKS
//#define FEATURE_JUNKIE_MENU

#undef FEATURE_HEADPHONE_MONITORING
