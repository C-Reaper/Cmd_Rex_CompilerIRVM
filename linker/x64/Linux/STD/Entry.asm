;
; Entry Program for IRVM Code
; Owner: Codeleaded
;

bits 64

global main
extern f.main

section .text

main:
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
