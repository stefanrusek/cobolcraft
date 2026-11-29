/* Implementation test of the pass order (CC-0070; shim-abi section 9): the passes of a frame begin in the order shadow, main, final,
 * each at most once. Beginning the shadow pass after the main pass is fatal. */
#include "cc_internal.h"
#include "ccshim.h"

int main(void) {
    static const float BLACK[4] = {0, 0, 0, 1};
    cc_win_open(320, 240, "test_cc_vk_pass_order", 0);
    cc_vk_init();
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_MAIN, BLACK);
    cc_vk_pass_begin(CC_PASS_SHADOW, BLACK);
    return 0;
}
