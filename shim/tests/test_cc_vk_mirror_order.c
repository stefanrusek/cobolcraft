/* Implementation test of the place of the mirror pass in a frame (CC-0071; shim-abi section 9): cc_vk_mirror needs the float targets
 * (cc_vk_hdr_targets). Calling it in a frame without them is fatal. */
#include "cc_internal.h"
#include "ccshim.h"

int main(void) {
    static const float BLACK[4] = {0, 0, 0, 1};
    cc_win_open(320, 240, "test_cc_vk_mirror_order", 0);
    cc_vk_init();
    cc_vk_frame_begin(BLACK);
    cc_vk_mirror(BLACK);
    return 0;
}
