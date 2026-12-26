//===-- MCAsmInfoTest.cpp - Tests for MCAsmInfo ---------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCAsmInfoELF.h"
#include "llvm/MC/MCTargetOptions.h"
#include "llvm/TargetParser/Triple.h"
#include "gtest/gtest.h"

using namespace llvm;

namespace {

class TestMCAsmInfo : public MCAsmInfo {
public:
  explicit TestMCAsmInfo(const MCTargetOptions &Options)
      : MCAsmInfo(Options) {}

  void setABIPointerSize(unsigned Size) { ABIPointerSize = Size; }
  void setObjectFileAddressSize(unsigned Size) {
    ObjectFileAddressSize = Size;
  }
};

class Test16BitMCAsmInfoELF : public MCAsmInfoELF {
public:
  Test16BitMCAsmInfoELF(const Triple &TT, const MCTargetOptions &Options)
      : MCAsmInfoELF(TT, Options) {
    ABIPointerSize = 2;
  }
};

TEST(MCAsmInfo, ObjectFileAddressSizeFallbackAndOverride) {
  MCTargetOptions Options;
  TestMCAsmInfo MAI(Options);
  EXPECT_EQ(MAI.getObjectFileAddressSize(), MAI.getABIPointerSize());

  MAI.setABIPointerSize(2);
  EXPECT_EQ(MAI.getObjectFileAddressSize(), 2u);

  MAI.setObjectFileAddressSize(4);
  EXPECT_EQ(MAI.getObjectFileAddressSize(), 4u);
}

TEST(MCAsmInfo, ObjectFileAddressSizeFor16BitELF) {
  MCTargetOptions Options;
  Test16BitMCAsmInfoELF MAI(Triple("avr-unknown-unknown"), Options);
  EXPECT_EQ(MAI.getABIPointerSize(), 2u);
  EXPECT_EQ(MAI.getObjectFileAddressSize(), 4u);
}

} // end namespace
