;
; Long Jmp Program for IRVM Code
; Owner: Codeleaded
;

bits 64

global f.jmp.ptrs
global f.jmp.long

section .text

f.jmp.ptrs:
	test r9,r9
	jz .direct
	mov rax,QWORD[rbp]
	mov QWORD[rsi],rax
	lea rax,[rbp + 16]
	mov QWORD[rdi],rax
	mov rax,QWORD[rbp + 8]
	mov QWORD[r8],rax
	jmp .done
.direct:
	mov QWORD[rsi],rbp
	lea rax,[rsp + 8]
	mov QWORD[rdi],rax
	mov rax,QWORD[rsp]
	mov QWORD[r8],rax
.done:
	xor ebx,ebx
	ret

f.jmp.long:
	mov rax,r8
	mov rbp,rsi
	mov rsp,rdi
	mov rbx,r9
	jmp rax

section .note.GNU-stack noalloc noexec nowrite progbits
