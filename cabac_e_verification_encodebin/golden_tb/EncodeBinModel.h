#ifndef ENCODE_BIN_MODEL_H
#define ENCODE_BIN_MODEL_H

#include "CabacTables.h"
#include "ContextModel.h"
#include <iostream>

using Int = int32_t;

inline void encodeBin_golden(
    UInt binValue,
    ContextModel &ctx,
    UInt &uiLow,
    UInt &uiRange,
    Int  &bitsLeft
) {
    UInt uiLPS = LPSTable[ctx.getState()][(uiRange >> 6) & 3];
    uiRange -= uiLPS;

    if (binValue != ctx.getMps()) {
        //std::cout<<"uiLPS : "<<uiLPS<<"\n";
        UInt numBits = RenormTable[uiLPS >> 3];
        //std::cout<<"numBits : "<<numBits<<"\n";
        uiLow   = (uiLow + uiRange) << numBits;
        uiRange = uiLPS << numBits;
        bitsLeft -= numBits;
        ctx.updateLPS();

    } else {
        ctx.updateMPS();
        if (uiRange < 256) {
            uiLow <<= 1;
            uiRange <<= 1;
            bitsLeft -= 1;
        }
    }
}

#endif