; RUN: llc < %s -mtriple=mips64-unknown-linux-gnu -stack-size-section -o - | FileCheck %s --check-prefix=N64
; RUN: llc < %s -mtriple=mips64-unknown-linux-gnu -stack-size-section -filetype=obj -o %t.n64.o
; RUN: llvm-readobj --stack-sizes %t.n64.o | FileCheck %s --check-prefix=N64-OBJ
; RUN: llc < %s -mtriple=mips64-unknown-linux-gnuabin32 -stack-size-section -o - | FileCheck %s --check-prefix=N32
; RUN: llc < %s -mtriple=mips64-unknown-linux-gnuabin32 -stack-size-section -filetype=obj -o %t.n32.o
; RUN: llvm-readobj --stack-sizes %t.n32.o | FileCheck %s --check-prefix=N32-OBJ
; RUN: llc < %s -mtriple=mips64-unknown-linux-gnu -target-abi n32 -stack-size-section -o - | FileCheck %s --check-prefix=N32
; RUN: llc < %s -mtriple=mips64-unknown-linux-gnu -target-abi n32 -stack-size-section -filetype=obj -o %t.n32-abi.o
; RUN: llvm-readobj --stack-sizes %t.n32-abi.o | FileCheck %s --check-prefix=N32-OBJ

define void @func() #0 {
  %a = alloca i32
  ret void
}

attributes #0 = { "frame-pointer"="all" }

; N64: .section .stack_sizes,"o",@progbits,.text
; N64-NEXT: .8byte .Lfunc_begin0
; N64-OBJ: StackSizes [
; N64-OBJ-NEXT: Entry {
; N64-OBJ-NEXT: Functions: [func]
; N64-OBJ-NEXT: Size: 0x20
; N64-OBJ-NEXT: }
; N64-OBJ-NEXT: ]

; N32: .section .stack_sizes,"o",@progbits,.text
; N32-NEXT: .4byte .Lfunc_begin0
; N32-OBJ: Format: elf32-mips
; N32-OBJ: StackSizes [
; N32-OBJ-NEXT: Entry {
; N32-OBJ-NEXT: Functions: [func]
; N32-OBJ-NEXT: Size: 0x20
; N32-OBJ-NEXT: }
; N32-OBJ-NEXT: ]
