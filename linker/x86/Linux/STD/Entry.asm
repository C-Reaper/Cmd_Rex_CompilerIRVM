;
; 32-bit Linux entry point
;

bits 32

global _start
global argc
global argv
global argenv
extern f.main

section .bss
align 4
argc:   resd 1
argv:   resd 1
argenv: resd 1

section .text

_start:
    xor ebp, ebp
    mov eax, DWORD[esp]
    mov DWORD[argc], eax
    lea edx, [esp + 4]
    mov DWORD[argv], edx
    lea edx, [edx + eax * 4 + 4]
    mov DWORD[argenv], edx
    call f.main
    mov eax, 1
    int 0x80
