;
; Program argument accessors for IRVM Code
;

bits 32

extern argc
extern argv
extern argenv

global f.parg.argc
global f.parg.argv
global f.parg.argenv

section .text

f.parg.argc:
	mov ebx,DWORD[argc]
	ret

f.parg.argv:
	mov ebx,DWORD[argv]
	ret

f.parg.argenv:
	mov ebx,DWORD[argenv]
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
