; RUN: llc < %s -mtriple=msp430 -basic-block-address-map -o - | FileCheck %s --check-prefix=ASM
; RUN: llc < %s -mtriple=msp430 -basic-block-address-map -filetype=obj -o %t.o
; RUN: llvm-readobj --bb-addr-map %t.o | FileCheck %s --check-prefix=OBJ

; MSP430 uses 2-byte pointers, but ELF32 section metadata stores 4-byte addresses.

define void @func(i1 %c) {
entry:
  br i1 %c, label %then, label %else
then:
  ret void
else:
  ret void
}

; ASM: .section .llvm_bb_addr_map,"o",@llvm_bb_addr_map,.text
; ASM-NEXT: .byte 6
; ASM-NEXT: .short 0
; ASM-NEXT: .long .Lfunc_begin0
; ASM-NEXT: .byte 1

; OBJ: BBAddrMap [
; OBJ-NEXT: Function {
; OBJ-NEXT: At: 0x0
; OBJ-NEXT: Name: func
; OBJ-NEXT: BB Ranges [
; OBJ-NEXT: {
; OBJ-NEXT: Base Address: 0x0
; OBJ-NEXT: BB Entries [
; OBJ-NEXT: {
; OBJ-NEXT: ID: 0
