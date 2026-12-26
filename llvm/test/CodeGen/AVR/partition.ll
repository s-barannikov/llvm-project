; RUN: llc < %s -mtriple=avr -o - | FileCheck %s

; AVR uses 2-byte pointers, but ELF32 section metadata stores 4-byte addresses.

define void @f() partition "part1" {
  ret void
}

; CHECK: .section .llvm_sympart,"",@llvm_sympart,unique,1
; CHECK-NEXT: .ascii "part1"
; CHECK-NEXT: .zero 1
; CHECK-NEXT: .long f
