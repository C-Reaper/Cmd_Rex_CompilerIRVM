pragma link "./build/Syscall.o";

extern i32 syscall(i32 nr,asize a0,asize a1,asize a2,asize a3,asize a4,asize a5);

define CLOCK_REALTIME           0;
define CLOCK_MONOTONIC          1;
define CLOCK_PROCESS_CPUTIME_ID 2;
define CLOCK_THREAD_CPUTIME_ID  3;
define CLOCK_MONOTONIC_RAW      4;
define CLOCK_REALTIME_COARSE    5;
define CLOCK_MONOTONIC_COARSE   6;
define CLOCK_BOOTTIME           7;
define CLOCK_REALTIME_ALARM     8;
define CLOCK_BOOTTIME_ALARM     9;
define CLOCK_TAI               11;

namespace sys {
    extern asize stdin();
    extern asize stdout();
    extern asize stderr();

    struct Timeval [
        pub i32 tv_sec,
        pub i32 tv_usec
    ];

    struct Timespec [
        pub u32 tv_sec_low,
        pub i32 tv_sec_high,
        pub u32 tv_nsec_low,
        pub i32 tv_nsec_high
    ];

    struct RUsage [
        pub Timeval ru_utime,
        pub Timeval ru_stime,

        pub i32 ru_maxrss,
        pub i32 ru_ixrss,
        pub i32 ru_idrss,
        pub i32 ru_isrss,

        pub i32 ru_minflt,
        pub i32 ru_majflt,
        pub i32 ru_nswap,

        pub i32 ru_inblock,
        pub i32 ru_oublock,

        pub i32 ru_msgsnd,
        pub i32 ru_msgrcv,

        pub i32 ru_nsignals,
        pub i32 ru_nvcsw,
        pub i32 ru_nivcsw
    ];

    asize read(asize fd,i8* buf,asize count) {
        return syscall(3,fd,(asize)buf,count,0,0,0);
    }

    asize write(asize fd,i8* buf,asize count) {
        return syscall(4,fd,(asize)buf,count,0,0,0);
    }

    u32 open(i8* path,u32 flags,u32 mode) {
        return syscall(5,(asize)path,flags,mode,0,0,0);
    }

    void close(u32 fd) {
        syscall(6,fd,0,0,0,0,0);
    }

    void* alloc(asize len) {
        return (void*)syscall(192,0,len,3,34,-1,0);
    }

    void free(void* addr,asize len) {
        syscall(91,(asize)addr,len,0,0,0,0);
    }

    void ioctl(u32 fd,u32 cmd,u32 arg) {
        syscall(54,fd,cmd,arg,0,0,0);
    }

    void nanosleep(asize nanos) {
        Timespec rqtp;

        rqtp.tv_sec_low = nanos / 1000000000;
        rqtp.tv_sec_high = 0;
        rqtp.tv_nsec_low = nanos % 1000000000;
        rqtp.tv_nsec_high = 0;

        syscall(407,(asize)&rqtp,0,0,0,0,0);
    }

    void exit(u32 code) {
        syscall(252,code,0,0,0,0,0);
    }

    i32 clock_time(u32 clock_id,Timespec* result) {
        return syscall(403,clock_id,(asize)result,0,0,0,0);
    }

    u32 nanos(){
        Timespec sp;
        if sys::clock_time(CLOCK_MONOTONIC,&sp) < 0 { return 0; }
        return sp.tv_nsec_low;
    }
    u32 secs(){
        Timespec sp;
        if sys::clock_time(CLOCK_MONOTONIC,&sp) < 0 { return 0; }
        return sp.tv_sec_low;
    }
    u32 epoch_nanos(){
        Timespec sp;
        if sys::clock_time(CLOCK_REALTIME,&sp) < 0 { return 0; }
        return sp.tv_nsec_low;
    }
    u32 epoch_secs(){
        Timespec sp;
        if sys::clock_time(CLOCK_REALTIME,&sp) < 0 { return 0; }
        return sp.tv_sec_low;
    }

    u64 time_nano(){
        u64 seconds = sys::secs();
        u64 nanoseconds = sys::nanos();
        u64 billion = 1000000000;
        return seconds * billion + nanoseconds;
    }
    u64 time_micro(){
        return sys::time_nano() / 1000;
    }
    u64 time_milli(){
        return sys::time_nano() / 1000000;
    }
}
