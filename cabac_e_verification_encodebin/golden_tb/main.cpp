#include <iostream>
#include <iomanip>
#include <vector>
#include "EncodeBinModel.h"

int main() {
    UInt initLow   = 0;
    UInt initRange = 510;
    Int  initBits  = 23;

    struct Test {
        UInt bin;
        UInt ctx_state;
        UInt ctx_mps;
    };

    std::vector<Test> tests = {
        {0, 10, 1},
        {1, 10, 0},
        {0, 20, 1},
        {1, 30, 0},
        {1, 5 , 0}
    };

    std::cout << "bin ctx_s ctx_m | low_in range_in bits_in || low_out range_out bits_out ctx_s' ctx_m'\n";
    std::cout << "----------------------------------------------------------------------------------------\n";

    for (auto &t : tests) {
        UInt low = initLow;
        UInt range = initRange;
        Int  bits = initBits;

        ContextModel ctx(t.ctx_state, t.ctx_mps);

        encodeBin_golden(t.bin, ctx, low, range, bits);

        std::cout << t.bin << "   "
                  << t.ctx_state << "     "
                  << t.ctx_mps << "   | 0x"
                  << std::hex << std::setw(8) << std::setfill('0') << initLow
                  << std::dec << "   " << initRange << "   " << initBits
                  << "   || 0x"
                  << std::hex << std::setw(8) << low
                  << std::dec << "   " << range << "   " << bits
                  << "     " << ctx.getState()
                  << "      " << ctx.getMps()
                  << "\n";
    }

    return 0;
}
