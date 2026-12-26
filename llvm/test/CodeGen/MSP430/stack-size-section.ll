; RUN: llc < %s -mtriple=msp430 -stack-size-section -o - | FileCheck %s --check-prefix=ASM
; RUN: llc < %s -mtriple=msp430 -stack-size-section -filetype=obj -o %t.o
; RUN: llvm-readobj --stack-sizes %t.o | FileCheck %s --check-prefix=OBJ

; MSP430 uses 2-byte pointers, but ELF32 section metadata stores 4-byte addresses.

define void @func() #0 {
  %a = alloca i32
  ret void
}

attributes #0 = { "frame-pointer"="all" }

; ASM: .section .stack_sizes,"o",@progbits,.text
; ASM-NEXT: .long .Lfunc_begin0
; ASM-NEXT: .byte 6

; OBJ: StackSizes [
; OBJ-NEXT: Entry {
; OBJ-NEXT: Functions: [func]
; OBJ-NEXT: Size: 0x6
; OBJ-NEXT: }
; OBJ-NEXT: ]
