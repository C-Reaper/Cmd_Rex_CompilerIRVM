;
; 32-bit Windows Entry Program
;

bits 32

extern _ExitProcess@4
global _start
extern f.main

section .text

%macro CALL_NT 2
    and esp, -16
    %assign %%padding ((16 - ((%2 * 4) & 15)) & 15)
    sub esp, %%padding
    %assign %%arg (%2 - 1)
    %rep %2
        %if %%arg == 0
            push edi
        %elif %%arg == 1
            push ecx
        %else
            %assign %%offset (48 - %%arg * 4)
            push dword [ebp + %%offset]
        %endif
        %assign %%arg (%%arg - 1)
    %endrep
    call %1
    mov ebx, eax
    jmp .done
%endmacro

_start:
    call f.main
    push ebx
    call _ExitProcess@4
    hlt
