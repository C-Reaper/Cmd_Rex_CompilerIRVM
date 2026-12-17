;
; Long Jmp Program for IRVM Code
;

bits 32

global f.jmp.ptrs
global f.jmp.long

section .text

f.jmp.ptrs:
	mov eax,DWORD[esp + 4]
	test eax,eax
	jz .direct
	mov eax,DWORD[ebp]
	mov DWORD[esi],eax
	lea eax,[ebp + 8]
	mov DWORD[edi],eax
	mov eax,DWORD[ebp + 4]
	mov DWORD[ecx],eax
	jmp .done
.direct:
	mov DWORD[esi],ebp
	lea eax,[esp + 4]
	mov DWORD[edi],eax
	mov eax,DWORD[esp]
	mov DWORD[ecx],eax
.done:
	xor ebx,ebx
	ret

f.jmp.long:
	mov edx,ecx
	mov ebx,DWORD[esp + 4]
	mov ebp,esi
	mov esp,edi
	jmp edx

section .note.GNU-stack noalloc noexec nowrite progbits
