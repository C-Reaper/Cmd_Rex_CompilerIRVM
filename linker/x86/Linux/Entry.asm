;
; 32-bit Linux entry point
;

bits 32

global _start
extern f.main

section .text

_start:
    xor ebp, ebp
    call f.main
    mov eax, 1
    int 0x80
