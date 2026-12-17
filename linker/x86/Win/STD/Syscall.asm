;
; 32-bit Windows NT API adapter.
;

bits 32

global f.syscall
global f.sys.get_monotonic
global f.sys.stdin
global f.sys.stdout
global f.sys.stderr

extern _NtAllocateVirtualMemory@24
extern _NtClose@4
extern _NtCreateFile@44
extern _NtDelayExecution@8
extern _NtDeviceIoControlFile@40
extern _NtFreeVirtualMemory@16
extern _NtProtectVirtualMemory@20
extern _NtQueryInformationProcess@20
extern _NtQueryPerformanceCounter@8
extern _NtQuerySystemTime@4
extern _GetTickCount64@0
extern _RtlUTF8ToUnicodeN@20
extern _RtlDosPathNameToNtPathName_U@16
extern _RtlFreeUnicodeString@4
extern _NtReadFile@36
extern _NtTerminateProcess@8
extern _NtWaitForSingleObject@12
extern _NtWriteFile@36
extern _ExitProcess@4

section .text

f.sys.get_monotonic:
    push ebp
    mov ebp, esp
    sub esp, 24
    mov [ebp - 4], esi
    mov [ebp - 8], edi
    mov [ebp - 12], ebx
    mov [ebp - 16], esi
    mov [ebp - 20], edi
    and esp, -16
    call _GetTickCount64@0

    mov esi, eax
    mov eax, edx
    xor edx, edx
    mov ecx, 1000
    div ecx
    mov ebx, eax
    mov eax, esi
    div ecx

    mov esi, [ebp - 4]
    mov [esi], eax
    mov esi, [ebp - 8]
    imul edx, edx, 1000000
    mov [esi], edx

    mov ebx, [ebp - 12]
    mov esi, [ebp - 16]
    mov edi, [ebp - 20]
    mov esp, ebp
    pop ebp
    ret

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

; REX arguments: number in esi, arg1 in edi, arg2 in ecx, remaining args on stack.
f.sys.stdin:
    mov eax, fs:[0x30]
    mov eax, [eax + 0x10]
    mov ebx, [eax + 0x18]
    ret

f.sys.stdout:
    mov eax, fs:[0x30]
    mov eax, [eax + 0x10]
    mov ebx, [eax + 0x1C]
    ret

f.sys.stderr:
    mov eax, fs:[0x30]
    mov eax, [eax + 0x10]
    mov ebx, [eax + 0x20]
    ret

f.syscall:
    push ebp
    mov ebp, esp

    mov eax, esi
    cmp eax, 4
    je .wait
    cmp eax, 6
    je .read
    cmp eax, 7
    je .ioctl
    cmp eax, 8
    je .write
    cmp eax, 15
    je .close
    cmp eax, 24
    je .alloc
    cmp eax, 25
    je .query_process
    cmp eax, 30
    je .free
    cmp eax, 44
    je .terminate
    cmp eax, 49
    je .performance
    cmp eax, 52
    je .delay
    cmp eax, 80
    je .protect
    cmp eax, 85
    je .create
    cmp eax, 90
    je .system_time
    cmp eax, 91
    je .utf8_to_unicode
    cmp eax, 92
    je .dos_path_to_nt_path
    cmp eax, 93
    je .free_unicode_string
    mov ebx, 0xC0000002
    jmp .done

.wait:
    CALL_NT _NtWaitForSingleObject@12, 3
.read:
    CALL_NT _NtReadFile@36, 9
.ioctl:
    CALL_NT _NtDeviceIoControlFile@40, 10
.write:
    CALL_NT _NtWriteFile@36, 9
.close:
    CALL_NT _NtClose@4, 1
.alloc:
    CALL_NT _NtAllocateVirtualMemory@24, 6
.query_process:
    CALL_NT _NtQueryInformationProcess@20, 5
.free:
    CALL_NT _NtFreeVirtualMemory@16, 4
.terminate:
    CALL_NT _NtTerminateProcess@8, 2
.performance:
    CALL_NT _NtQueryPerformanceCounter@8, 2
.delay:
    CALL_NT _NtDelayExecution@8, 2
.protect:
    CALL_NT _NtProtectVirtualMemory@20, 5
.create:
    CALL_NT _NtCreateFile@44, 11
.system_time:
    CALL_NT _NtQuerySystemTime@4, 1
.utf8_to_unicode:
    CALL_NT _RtlUTF8ToUnicodeN@20, 5
.dos_path_to_nt_path:
    CALL_NT _RtlDosPathNameToNtPathName_U@16, 4
.free_unicode_string:
    CALL_NT _RtlFreeUnicodeString@4, 1

.done:
    mov eax, ebx
    mov esp, ebp
    pop ebp
    ret