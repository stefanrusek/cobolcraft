/* Implementation test of the HDR pass without its targets (CC-0071; shim-abi section 9): the float targets exist only after
 * cc_vk_hdr_targets(1). Beginning the HDR pass without them is fatal. */
#include "cc_internal.h"
#include "ccshim.h"

int main(void) {
    static const float BLACK[4] = {0, 0, 0, 1};
    cc_win_open(320, 240, "test_cc_vk_hdr_off", 0);
    cc_vk_init();
    cc_vk_frame_begin(BLACK);
    cc_vk_pass_begin(CC_PASS_HDR, BLACK);
    return 0;
}
