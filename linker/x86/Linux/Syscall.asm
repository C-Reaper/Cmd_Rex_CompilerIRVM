;
; 32-bit Linux syscall adapter for Rex/IRVM.
;

bits 32

global f.syscall
global f.stdin
global f.stdout
global f.stderr

section .text

f.stdin:
    xor ebx, ebx
    ret

f.stdout:
    mov ebx, 1
    ret

f.stderr:
    mov ebx, 2
    ret

; REX arguments: number in esi, arg1 in edi, arg2 in ecx, remaining args on stack.
f.syscall:
    push ebp
    mov ebp, esp
    push esi
    push edi

    mov eax, esi
    mov ebx, edi
    mov edx, [ebp + 20]
    mov esi, [ebp + 16]
    mov edi, [ebp + 12]
    mov ebp, [ebp + 8]
    int 0x80

    mov ebp, [esp + 8]
    mov ebx, eax
    pop edi
    pop esi
    pop ebp
    ret
