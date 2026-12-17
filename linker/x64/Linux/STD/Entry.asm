;
; Entry Program for IRVM Code
; Owner: Codeleaded
;

bits 64

global argc
global argv
global argenv
global main
extern f.main

section .bss
align 8
argc:   resq 1
argv:   resq 1
argenv: resq 1

section .text

main:
	mov edi,edi
	mov QWORD[argc],rdi
	mov QWORD[argv],rsi
	lea rax,[rsi + rdi*8 + 8]
	mov QWORD[argenv],rax

	push rbp
	mov rbp,rsp
	sub rsp,16
	mov [rbp - 8],rbx
	call f.main
	mov eax,ebx
	mov rbx,[rbp - 8]
	mov rsp,rbp
	pop rbp
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
