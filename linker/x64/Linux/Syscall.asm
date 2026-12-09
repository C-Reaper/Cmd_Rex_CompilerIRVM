;
; Syscall Wrapper Program for IRVM Code
; Owner: Codeleaded
;

bits 64

global f.syscall

global f.sys.stdout
global f.sys.stderr
global f.sys.stdin

section .text

f.sys.stdout:
    mov rbx, 1
    ret

f.sys.stderr:
    mov rbx, 2
    ret

f.sys.stdin:
    mov rbx, 0
    ret

f.syscall:
	mov rax,rsi
	;mov	rdi,rdi
	mov rsi,r8
	mov rdx,r9
	;mov	r10,r10
	mov r8,r11
	xor r9,r9
	syscall
	mov rbx,rax
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
