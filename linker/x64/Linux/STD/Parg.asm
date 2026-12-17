;
; Entry Program for IRVM Code
; Owner: Codeleaded
;

bits 64

extern argc
extern argv
extern argenv

global f.parg.argc
global f.parg.argv
global f.parg.argenv

section .text

f.parg.argc:
	mov rbx,QWORD[rel argc]
	ret

f.parg.argv:
	mov rbx,QWORD[rel argv]
	ret

f.parg.argenv:
	mov rbx,QWORD[rel argenv]
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
