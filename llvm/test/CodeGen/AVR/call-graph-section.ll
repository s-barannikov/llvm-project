; RUN: llc < %s -mtriple=avr --call-graph-section -o - | FileCheck %s --check-prefix=ASM
; RUN: llc < %s -mtriple=avr --call-graph-section -filetype=obj -o %t.o
; RUN: llvm-readobj --call-graph-info %t.o | FileCheck %s --check-prefix=OBJ

; AVR uses 2-byte pointers, but ELF32 section metadata stores 4-byte addresses.

define void @foo() !callgraph !0 {
  ret void
}

define void @main() !callgraph !0 {
entry:
  call void @foo()
  ret void
}

!0 = !{!"_ZTSFvE"}

; ASM: .section .llvm.callgraph,"o",@llvm_call_graph,.text
; ASM: .long foo
; ASM: .section .llvm.callgraph,"o",@llvm_call_graph,.text
; ASM: .long main
; ASM: .long foo

; OBJ: CallGraph [
; OBJ-NEXT: Function {
; OBJ-NEXT: Names: [foo]
; OBJ: TypeID: 0x5B6FB016E6A32FE4
; OBJ: Function {
; OBJ-NEXT: Names: [main]
; OBJ: TypeID: 0x5B6FB016E6A32FE4
; OBJ: DirectCallees [
; OBJ-NEXT: {
; OBJ-NEXT: Names: [foo]
