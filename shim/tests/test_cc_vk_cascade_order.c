/* Implementation test of the place of the second shadow map in a frame (CC-0071; shim-abi section 9): cc_vk_shadow_cascade runs inside
 * the frame's shadow pass. Calling it in a frame whose pass is the main pass is fatal. */
#include "cc_internal.h"
#include "ccshim.h"

int main(void) {
    static const float BLACK[4] = {0, 0, 0, 1};
    cc_win_open(320, 240, "test_cc_vk_cascade_order", 0);
    cc_vk_init();
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_MAIN, BLACK);
    cc_vk_shadow_cascade();
    return 0;
}
