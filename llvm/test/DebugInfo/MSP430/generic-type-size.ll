; RUN: llc -mtriple=msp430 -filetype=obj %s -o %t
; RUN: llvm-dwarfdump --debug-info %t | FileCheck %s
; RUN: llvm-dwarfdump --debug-line %t | FileCheck %s --check-prefix=LINE
; RUN: llvm-dwarfdump --verify %t

; The DWARF address size on MSP430 is 4 bytes, matching MSP430-GCC, while the
; DWARF generic type is the size of an address in the default address space
; (2 bytes). A 32-bit constant does not fit in the generic type and is
; emitted with DW_OP_implicit_value, as is a 64-bit constant. A 4-byte memory
; dereference does not match the generic type size, so it uses
; DW_OP_deref_size.  Shifts for DW_OP_LLVM_extract_bits_{z,s}ext are also
; computed in the 16-bit generic type.

; CHECK: DW_TAG_variable
; CHECK:   DW_AT_location
; CHECK:     [{{.*}}): DW_OP_implicit_value 0x4 0x4e 0x61 0xbc 0x00)
; CHECK:   DW_AT_name    ("u32")
; CHECK: DW_TAG_variable
; CHECK:   DW_AT_location
; CHECK:     [{{.*}}): DW_OP_implicit_value 0x8 0x00 0x00 0x00 0x00 0x00 0x00 0x00 0x40)
; CHECK:   DW_AT_name    ("u64")
; CHECK: DW_TAG_variable
; CHECK:   DW_AT_location (DW_OP_fbreg +0, DW_OP_deref_size 0x4, DW_OP_stack_value)
; CHECK:   DW_AT_name ("x")
; CHECK: DW_TAG_variable
; CHECK:   DW_AT_location (DW_OP_fbreg +0, DW_OP_deref_size 0x1, DW_OP_constu 0x9, DW_OP_shl, DW_OP_constu 0xc, DW_OP_shra, DW_OP_stack_value)
; CHECK:   DW_AT_name ("y")
; CHECK: DW_TAG_variable
; CHECK:   DW_AT_location (DW_OP_fbreg +0, DW_OP_deref_size 0x1, DW_OP_constu 0x9, DW_OP_shl, DW_OP_constu 0xc, DW_OP_shr, DW_OP_stack_value)
; CHECK:   DW_AT_name ("z")

; LINE: .debug_line contents:
; LINE: Line table prologue:
; LINE: version: 5
; LINE: address_size: 4

target datalayout = "e-m:e-p:16:16-i32:16-i64:16-f32:16-f64:16-a:8-n8:16-S16"
target triple = "msp430"

define i16 @constants() !dbg !7 {
entry:
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
    #dbg_value(i32 0, !14, !DIExpression(), !16)
    #dbg_value(i64 0, !17, !DIExpression(), !18)
  store i32 0, ptr %1, align 4, !dbg !16
  store i64 0, ptr %2, align 8, !dbg !18
    #dbg_value(i32 12345678, !14, !DIExpression(), !19)
    #dbg_value(i64 4611686018427387904, !17, !DIExpression(), !20)
  ret i16 0, !dbg !21
}

define i16 @extract_bits() !dbg !30 {
entry:
  %0 = alloca i32, align 4
    #dbg_declare(ptr %0, !31, !32, !33)
    #dbg_declare(ptr %0, !34, !35, !33)
    #dbg_declare(ptr %0, !36, !37, !33)
  ret i16 0, !dbg !33
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = distinct !DICompileUnit(language: DW_LANG_C99, file: !1, producer: "clang", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, enums: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "generic-type-size.c", directory: "/tmp")
!2 = !{}
!3 = !{i32 7, !"Dwarf Version", i32 5}
!4 = !{i32 2, !"Debug Info Version", i32 3}
!5 = !{i32 1, !"wchar_size", i32 2}
!6 = !{!"clang"}
!7 = distinct !DISubprogram(name: "constants", scope: !1, file: !1, line: 1, type: !8, scopeLine: 1, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!8 = !DISubroutineType(types: !9)
!9 = !{!10}
!10 = !DIBasicType(name: "int", size: 16, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "u32", scope: !7, file: !1, line: 2, type: !11)
!11 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!16 = !DILocation(line: 2, scope: !7)
!17 = !DILocalVariable(name: "u64", scope: !7, file: !1, line: 3, type: !12)
!12 = !DIBasicType(name: "long long unsigned int", size: 64, encoding: DW_ATE_unsigned)
!18 = !DILocation(line: 3, scope: !7)
!19 = !DILocation(line: 4, scope: !7)
!20 = !DILocation(line: 5, scope: !7)
!21 = !DILocation(line: 6, scope: !7)
!30 = distinct !DISubprogram(name: "extract_bits", scope: !1, file: !1, line: 7, type: !8, scopeLine: 7, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!31 = !DILocalVariable(name: "x", scope: !30, file: !1, line: 8, type: !11)
!32 = !DIExpression(DW_OP_LLVM_extract_bits_zext, 0, 32)
!33 = !DILocation(line: 8, scope: !30)
!34 = !DILocalVariable(name: "y", scope: !30, file: !1, line: 9, type: !11)
!35 = !DIExpression(DW_OP_LLVM_extract_bits_sext, 3, 4)
!36 = !DILocalVariable(name: "z", scope: !30, file: !1, line: 10, type: !11)
!37 = !DIExpression(DW_OP_LLVM_extract_bits_zext, 3, 4)
