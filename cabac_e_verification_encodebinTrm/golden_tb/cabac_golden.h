#ifndef CABAC_GOLDEN_H
#define CABAC_GOLDEN_H

#include <cstdint>
#include <string>

// Match HEVC style types
using UInt  = uint32_t;
using UChar = uint8_t;

// Minimal CABAC state (RTL-visible only)
struct CabacState
{
    UInt   low;
    UInt   range;
    int    bitsLeft;
    UChar  bufferedByte;
    UChar  numBufferedBytes;
    UInt   binsCoded;
};

// Golden model for encodeBinTrm (NO testAndWriteOut)
void encodeBinTrm_golden(CabacState &st,
                         UInt binValue,
                         UInt binCountIncrement);

// Pretty printer (RTL comparison friendly)
void dump_state(const std::string &tag,
                UInt binValue,
                const CabacState &st);

#endif // CABAC_GOLDEN_H