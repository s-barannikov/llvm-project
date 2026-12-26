; RUN: llc < %s -mtriple=msp430 -emit-jump-table-sizes-section -o - | FileCheck %s --check-prefix=ASM
; RUN: llc < %s -mtriple=msp430 -emit-jump-table-sizes-section -filetype=obj -o %t.o
; RUN: llvm-readelf -x .llvm_jump_table_sizes %t.o | FileCheck %s --check-prefix=OBJ

; MSP430 uses 2-byte pointers, but ELF32 section metadata stores 4-byte addresses.

target datalayout = "e-p:16:16:16-i8:8:8-i16:16:16-i32:16:32-n8:16"

define i16 @test(i16 %i) {
entry:
  switch i16 %i, label %default [
    i16 0, label %bb0
    i16 1, label %bb1
    i16 2, label %bb2
    i16 3, label %bb3
  ]
bb0:
  ret i16 0
bb1:
  ret i16 1
bb2:
  ret i16 2
bb3:
  ret i16 3
default:
  ret i16 4
}

; ASM: .section .llvm_jump_table_sizes,"",@llvm_jt_sizes
; ASM-NEXT: .long .LJTI0_0
; ASM-NEXT: .long 4

; OBJ: Hex dump of section '.llvm_jump_table_sizes':
; OBJ-NEXT: 0x00000000 00000000 04000000
