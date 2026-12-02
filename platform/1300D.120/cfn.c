#include <dryos.h>
#include <property.h>
#include <cfn-generic.h>

// GetCFnData(0, n) takes the C.Fn number as shown in the camera menu (1-based).
// Checked on a 1300D (1.1.0): C.Fn 6 = Highlight tone priority.

int get_htp() { return GetCFnData(0, 6); }
void set_htp(int value) { SetCFnData(0, 6, value); }

// No MLU on the 1300D :(
int get_mlu() { return 0; }
void set_mlu(int value) { return; }

int cfn_get_af_button_assignment() { return GetCFnData(0, 8); } // C.Fn 8: Shutter/AE lock button
void cfn_set_af_button(int value) { SetCFnData(0, 8, value); }

GENERIC_GET_ALO
