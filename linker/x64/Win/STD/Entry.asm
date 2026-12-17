;
; Entry Wrapper Program for IRVM Code
; Owner: Codeleaded
;

bits 64

global argc
global argv
global argenv

extern __imp__environ
extern f.main
global main

section .bss
align 8
argc:   resq 1
argv:   resq 1
argenv: resq 1

section .text

main:
    mov ecx, ecx
    mov [rel argc], rcx
    mov [rel argv], rdx
    mov rax, [rel __imp__environ]
    mov rax, [rax]
    mov [rel argenv], rax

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