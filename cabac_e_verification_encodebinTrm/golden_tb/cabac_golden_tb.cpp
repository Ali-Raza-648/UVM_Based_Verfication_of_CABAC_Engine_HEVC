#include <iostream>
#include <vector>
#include <iomanip>
#include <fstream>


#include "cabac_golden.h"

// --------------------------------------------------
// Golden model implementation
// --------------------------------------------------
void encodeBinTrm_golden(CabacState &st,
                         UInt binValue,
                         UInt binCountIncrement)
{
    // m_uiBinsCoded += m_binCountIncrement;
    st.binsCoded += binCountIncrement;

    // m_uiRange -= 2;
    st.range -= 2;

    if (binValue)
    {
        st.low += st.range;
        st.low <<= 7;
        st.range = (2 << 7);   // 256
        st.bitsLeft -= 7;
    }
    else if (st.range >= 256)
    {
        // Early return (no writeout)
        return;
    }
    else
    {
        st.low <<= 1;
        st.range <<= 1;
        st.bitsLeft -= 1;
    }

    // testAndWriteOut() intentionally NOT modeled
}

// --------------------------------------------------
// Dump utility
// --------------------------------------------------
void dump_state(const std::string &tag,
                UInt binValue,
                const CabacState &st)
{
    std::cout << tag
              << " | BIN=" << binValue
              << " | low=" << st.low
              << " range=" << st.range
              << " bitsLeft=" << st.bitsLeft
              << " bufferedByte=" << static_cast<UInt>(st.bufferedByte)
              << " numBufferedBytes=" << static_cast<UInt>(st.numBufferedBytes)
              << " binsCoded=" << st.binsCoded
              << std::endl;
}

// --------------------------------------------------
// Testbench
// --------------------------------------------------
int main()
{
    std::cout << "--------------------------------------------\n";
    std::cout << "Starting encodeBinTrm Golden Model Test\n";
    std::cout << "--------------------------------------------\n";

    std::ofstream dump("encodebinTrm_cpp_dump.csv");
    if (!dump.is_open()) {
        std::cerr << "ERROR: Cannot open dump file\n";
        return 1;
    }

    dump << "BIN,low,range,bitsLeft,bufferedByte,numBufferedBytes,binsCoded\n";

    // Initial CABAC state (match RTL reset or seed)
    CabacState st;
    st.low              = 0;
    st.range            = 510;
    st.bitsLeft         = 23;
    st.bufferedByte     = 0xFF;
    st.numBufferedBytes = 0;
    st.binsCoded        = 0;

    UInt binCountIncrement = 1;

    // Input bin sequence (can be random later)
    std::vector<UInt> binSeq = {
        0, 1, 0
    };

    for (size_t i = 0; i < binSeq.size(); i++)
    {
        UInt binValue = binSeq[i];

        //dump_state("BEFORE", binValue, st);

        encodeBinTrm_golden(st, binValue, binCountIncrement);

        dump_state("AFTER ", binValue, st);

        dump << binValue << ","
        << st.low << ","
        << st.range << ","
        << st.bitsLeft << ","
        << static_cast<UInt>(st.bufferedByte) << ","
        << static_cast<UInt>(st.numBufferedBytes) << ","
        << st.binsCoded
        << "\n";

        std::cout << "--------------------------------------------\n";
    }

    return 0;
}