pragma link "./build/Syscall.o";
pragma link "-lkernel32";
pragma link "-lntdll";
pragma link "-luser32";
pragma link "-lm";

extern u32 syscall(
    u32 number,
    asize a0, asize a1, asize a2, asize a3, asize a4, asize a5,
    asize a6, asize a7, asize a8, asize a9, asize a10
);

define CURRENT_PROCESS              0xFFFFFFFF;
define OBJ_CASE_INSENSITIVE         0x00000040;
define GENERIC_READ                 0x80000000;
define GENERIC_WRITE                0x40000000;
define FILE_SHARE_READ              0x00000001;
define FILE_SHARE_WRITE             0x00000002;
define FILE_SHARE_DELETE            0x00000004;
define FILE_OPEN                    1;
define FILE_CREATE                  2;
define FILE_OPEN_IF                 3;
define FILE_OVERWRITE               4;
define FILE_OVERWRITE_IF            5;
define FILE_DIRECTORY_FILE          0x00000001;
define FILE_SYNCHRONOUS_IO_NONALERT 0x00000020;
define MEM_COMMIT                   0x00001000;
define MEM_RESERVE                  0x00002000;
define MEM_RELEASE                  0x00008000;
define PAGE_NOACCESS                0x01;
define PAGE_READONLY                0x02;
define PAGE_READWRITE               0x04;
define PAGE_EXECUTE                 0x10;
define PAGE_EXECUTE_READ            0x20;
define PAGE_EXECUTE_READWRITE       0x40;
define PROT_READ                    1;
define PROT_WRITE                   2;
define PROT_EXEC                    4;
define ProcessBasicInformation      0;

namespace sys {
    extern asize stdin();
    extern asize stdout();
    extern asize stderr();

    struct LARGE_INTEGER [
        pub u32 LowPart,
        pub i32 HighPart
    ];

    struct IO_STATUS_BLOCK [
        pub u32 StatusOrPointer,
        pub asize Information
    ];

    struct UNICODE_STRING [
        pub u16 Length,
        pub u16 MaximumLength,
        pub asize Buffer
    ];

    struct OBJECT_ATTRIBUTES [
        pub u32 Length,
        pub asize RootDirectory,
        pub asize ObjectName,
        pub u32 Attributes,
        pub asize SecurityDescriptor,
        pub asize SecurityQualityOfService
    ];

    struct PROCESS_BASIC_INFORMATION [
        pub i32 ExitStatus,
        pub asize PebBaseAddress,
        pub asize AffinityMask,
        pub i32 BasePriority,
        pub asize UniqueProcessId,
        pub asize InheritedFromUniqueProcessId
    ];

    u32 page_protection(u32 prot) {
        if (prot & PROT_EXEC) != 0 {
            if (prot & PROT_WRITE) != 0 { return PAGE_EXECUTE_READWRITE; }
            if (prot & PROT_READ) != 0 { return PAGE_EXECUTE_READ; }
            return PAGE_EXECUTE;
        }
        if (prot & PROT_WRITE) != 0 { return PAGE_READWRITE; }
        if (prot & PROT_READ) != 0 { return PAGE_READONLY; }
        return PAGE_NOACCESS;
    }

    asize complete_io(asize handle,i32 status,IO_STATUS_BLOCK* iosb) {
        i32 final_status = status;
        if final_status == 259 {
            i32 wait_status = (i32)syscall(4,
                handle, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
            );
            if wait_status < 0 { return 0xFFFFFFFF; }
            final_status = (i32)iosb->StatusOrPointer;
        }

        if final_status >= 0 { return iosb->Information; }
        return 0xFFFFFFFF;
    }

    asize read(asize handle, i8* buffer, asize count) {
        IO_STATUS_BLOCK iosb;
        i32 status = (i32)syscall(6,
            handle, 0, 0, 0, (asize)&iosb,
            (asize)buffer, count, 0, 0, 0, 0
        );
        return sys::complete_io(handle,status,&iosb);
    }

    asize write(asize handle, i8* buffer, asize count) {
        IO_STATUS_BLOCK iosb;
        i32 status = (i32)syscall(8,
            handle, 0, 0, 0, (asize)&iosb,
            (asize)buffer, count, 0, 0, 0, 0
        );
        return sys::complete_io(handle,status,&iosb);
    }

    u32 open(i8* path,u32 flags,u32 mode) {
        if path == null { return 0xC000000D; }
        u32 path_length = 0;
        while path[path_length] != 0 {
            path_length += 1;
        }
        if path_length == 0 || path_length > 32760 { return 0xC000000D; }

        u32 buffer_size = path_length * 2 + 2;
        i8* utf16_path = (i8*)sys::alloc(buffer_size);
        if utf16_path == null { return 0xC0000017; }

        u32 utf16_bytes = 0;
        i32 status = (i32)syscall(91,
            (asize)utf16_path, path_length * 2, (asize)&utf16_bytes,
            (asize)path, path_length, 0, 0, 0, 0, 0, 0
        );
        if status < 0 {
            sys::free(utf16_path,buffer_size);
            return (u32)status;
        }
        utf16_path[utf16_bytes] = 0;
        utf16_path[utf16_bytes + 1] = 0;

        UNICODE_STRING nt_name;
        u32 path_status = (u32)syscall(92,
            (asize)utf16_path, (asize)&nt_name, 0, 0, 0, 0, 0, 0, 0, 0, 0
        );
        if path_status == 0 {
            sys::free(utf16_path,buffer_size);
            return 0xC0000033;
        }

        OBJECT_ATTRIBUTES oa;
        IO_STATUS_BLOCK iosb;
        u32 handle = 0;
        oa.Length = 24;
        oa.RootDirectory = 0;
        oa.ObjectName = (asize)&nt_name;
        oa.Attributes = OBJ_CASE_INSENSITIVE;
        oa.SecurityDescriptor = 0;
        oa.SecurityQualityOfService = 0;

        u32 access_mode = flags & 3;
        if access_mode > 2 {
            syscall(93,(asize)&nt_name,0,0,0,0,0,0,0,0,0,0);
            sys::free(utf16_path,buffer_size);
            return 0xC000000D;
        }

        u32 desired_access = 0x00100000;
        if flags & 1024 {
            desired_access = desired_access | 4;
            if access_mode == 0 || access_mode == 2 {
                desired_access = desired_access | 0x80000000;
            }
        } else {
            if access_mode == 0 || access_mode == 2 {
                desired_access = desired_access | 0x80000000;
            }
            if access_mode == 1 || access_mode == 2 {
                desired_access = desired_access | 0x40000000;
            }
        }

        u32 disposition = 1;
        if flags & 64 {
            if flags & 128 { disposition = 2; }
            elif flags & 512 { disposition = 5; }
            else { disposition = 3; }
        } elif flags & 512 {
            disposition = 4;
        }

        u32 options = 0x20;
        if flags & 65536 { options = options | 1; }
        if flags & 4096 || flags & 1048576 { options = options | 2; }

        status = (i32)syscall(85,
            (asize)&handle, desired_access, (asize)&oa, (asize)&iosb,
            0, 0, 7, disposition, options, 0, 0
        );
        syscall(93,(asize)&nt_name,0,0,0,0,0,0,0,0,0,0);
        sys::free(utf16_path,buffer_size);
        if status < 0 { return (u32)status; }
        return handle;
    }

    u32 close(u32 handle) {
        return syscall(15,handle,0,0,0,0,0,0,0,0,0,0);
    }

    u32 ioctrl(
        u32 handle, u32 control_code,
        void* input_buffer, asize input_length,
        void* output_buffer, asize output_length,
        IO_STATUS_BLOCK* iosb
    ) {
        return syscall(7,
            handle, 0, 0, 0, (asize)iosb,
            control_code, (asize)input_buffer, input_length,
            (asize)output_buffer, output_length, 0
        );
    }

    void* alloc(asize len) {
        void* base = null;
        asize region_size = len;
        i32 status = (i32)syscall(24,
            CURRENT_PROCESS, (asize)&base, 0, (asize)&region_size,
            MEM_RESERVE | MEM_COMMIT, PAGE_READWRITE,
            0, 0, 0, 0, 0
        );
        if status < 0 { return null; }
        return base;
    }

    i32 protect(void* addr, asize len, u32 prot) {
        void* base = addr;
        asize region_size = len;
        u32 old_protection = 0;
        u32 new_protection = PAGE_NOACCESS;

        if (prot & PROT_EXEC) != 0 {
            if (prot & PROT_WRITE) != 0 {
                new_protection = PAGE_EXECUTE_READWRITE;
            } elif (prot & PROT_READ) != 0 {
                new_protection = PAGE_EXECUTE_READ;
            } else {
                new_protection = PAGE_EXECUTE;
            }
        } elif (prot & PROT_WRITE) != 0 {
            new_protection = PAGE_READWRITE;
        } elif (prot & PROT_READ) != 0 {
            new_protection = PAGE_READONLY;
        }
        
        return (i32)syscall(80,
            CURRENT_PROCESS, (asize)&base, (asize)&region_size,
            new_protection, (asize)&old_protection,
            0, 0, 0, 0, 0, 0
        );
    }

    i32 munmap(void* addr, asize len) {
        void* base = addr;
        asize region_size = 0;
        return (i32)syscall(30,
            CURRENT_PROCESS, (asize)&base, (asize)&region_size,
            MEM_RELEASE, 0, 0, 0, 0, 0, 0, 0
        );
    }

    void free(void* addr, asize len) {
        void* base = addr;
        asize region_size = 0;
        syscall(30,
            CURRENT_PROCESS, (asize)&base, (asize)&region_size,
            MEM_RELEASE, 0, 0, 0, 0, 0, 0, 0
        );
    }

    u32 getpid() {
        PROCESS_BASIC_INFORMATION pbi;
        asize returned_length = 0;
        i32 status = (i32)syscall(25,
            CURRENT_PROCESS, ProcessBasicInformation,
            (asize)&pbi, 24, (asize)&returned_length,
            0, 0, 0, 0, 0, 0
        );
        if status < 0 { return 0; }
        return pbi.UniqueProcessId;
    }

    void exit(u32 code) {
        syscall(44,CURRENT_PROCESS,code,0,0,0,0,0,0,0,0,0);
    }

    i32 wait_handle(asize handle, u32 alertable, LARGE_INTEGER* timeout) {
        return (i32)syscall(4,
            handle, alertable, (asize)timeout,
            0, 0, 0, 0, 0, 0, 0, 0
        );
    }

    bool nanosleep(u32 nanos) {
        if nanos == 0 { return true; }
        LARGE_INTEGER interval;
        u32 ticks = nanos / 100 + (nanos % 100 != 0);
        interval.LowPart = 0 - ticks;
        interval.HighPart = -1;
        return (i32)syscall(52,
            0, (asize)&interval, 0, 0, 0, 0, 0, 0, 0, 0, 0
        ) >= 0;
    }

    extern void get_monotonic(u32* seconds,u32* nanoseconds);

    bool monotonic(u32* seconds,u32* nanoseconds) {
        if seconds == null || nanoseconds == null { return false; }
        sys::get_monotonic(seconds,nanoseconds);
        return true;
    }

    u32 divide_pair(u32 low,u32 high,u32 divisor,u32* quotient_high,u32* remainder) {
        *quotient_high = high / divisor;
        u32 rest = high % divisor;
        u32 quotient = 0;
        u32 place = 2147483648;
        for i32 bit = 31,bit>=0,bit-=1 {
            u32 input_bit = (low / place) % 2;
            rest = rest * 2 + input_bit;
            quotient = quotient * 2;
            if rest >= divisor {
                rest -= divisor;
                quotient += 1;
            }
            place /= 2;
        }
        *remainder = rest;
        return quotient;
    }

    bool realtime(u32* seconds,u32* nanoseconds) {
        if seconds == null || nanoseconds == null { return false; }
        LARGE_INTEGER system_time;
        i32 status = (i32)syscall(90,
            (asize)&system_time, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        );
        if status < 0 { return false; }

        u32 low = system_time.LowPart;
        u32 high = (u32)system_time.HighPart;
        u32 epoch_low = 0xD53E8000;
        u32 epoch_high = 0x019DB1DE;
        if high < epoch_high || (high == epoch_high && low < epoch_low) {
            return false;
        }
        u32 borrow = low < epoch_low;
        low -= epoch_low;
        high -= epoch_high + borrow;

        u32 quotient_high = 0;
        u32 remainder = 0;
        u32 unix_seconds = sys::divide_pair(low,high,10000000,&quotient_high,&remainder);
        if quotient_high != 0 { return false; }
        *seconds = unix_seconds;
        *nanoseconds = remainder * 100;
        return true;
    }
}
