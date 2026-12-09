;
; Entry Wrapper Program for IRVM Code
; Owner: Codeleaded
;

bits 64

extern f.main
global main

section .text

main:
    push rbp
    mov rbp, rsp
    sub rsp, 0x30
    mov [rbp - 8], rbx
    call f.main
    mov eax, ebx
    mov rbx, [rbp - 8]
    mov rsp, rbp
    pop rbp
    ret