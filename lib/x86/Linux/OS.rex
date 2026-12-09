extern i32 syscall(i32 nr,asize a0,asize a1,asize a2,asize a3,asize a4,asize a5);

namespace sys {
    extern asize stdin();
    extern asize stdout();
    extern asize stderr();

    struct Timeval [
        pub asize tv_sec,   // seconds
        pub asize tv_usec   // micro-seconds (0–999999)
    ];

    struct Timespec [
        pub asize tv_sec,   // seconds
        pub asize tv_nsec   // nano-seconds (0–999999999)
    ];

    struct RUsage [
        pub Timeval ru_utime,  // User CPU time
        pub Timeval ru_stime,  // System CPU time

        pub asize ru_maxrss,     // Maximum resident set size (KiB)
        pub asize ru_ixrss,      // Integral shared memory size
        pub asize ru_idrss,      // Integral unshared data size
        pub asize ru_isrss,      // Integral unshared stack size

        pub asize ru_minflt,     // Minor page faults
        pub asize ru_majflt,     // Major page faults
        pub asize ru_nswap,      // Swaps

        pub asize ru_inblock,    // Block input operations
        pub asize ru_oublock,    // Block output operations

        pub asize ru_msgsnd,     // Messages sent
        pub asize ru_msgrcv,     // Messages received

        pub asize ru_nsignals,   // Signals received
        pub asize ru_nvcsw,      // Voluntary context switches
        pub asize ru_nivcsw      // Involuntary context switches
    ];

    void read(asize fd,i8* buf,asize count){
        syscall(0,fd,(asize)buf,count,0,0);
    }
    void write(asize fd,i8* buf,asize count){
        syscall(1,fd,(asize)buf,count,0,0);
    }
    void open(asize fd,asize flags,asize mode){
        syscall(2,fd,flags,mode,0,0);
    }
    void close(asize fd){
        syscall(3,fd,0,0,0,0);
    }

    // PROT_READ, PROT_WRITE
    // MAP_PRIVATE, MAP_ANONYMOUS
    // 0,...,3,0x22,0,0
    void* mmap(void* addr,asize len,asize prot,asize flags,asize fd,asize offset){
        return (void*)syscall(9,(asize)addr,len,prot,flags,fd);
    }
    void mprotect(void* addr,asize len,asize prot){
        syscall(10,(asize)addr,len,prot,0,0);
    }
    void munmap(void* addr,asize len){
        syscall(11,(asize)addr,len,0,0,0);
    }
    void brk(asize start){
        syscall(12,start,0,0,0,0);
    }

    void ioctrl(asize fd,asize cmd,asize arg){
        syscall(16,fd,cmd,arg,0,0);
    }
    void pipe(i32* fildes){
        syscall(22,(asize)fildes,0,0,0,0);
    }
    void select(asize n,u32* inp,u32* outp,u32* exp,Timeval* tvp){
        syscall(23,n,(asize)inp,(asize)outp,(asize)exp,(asize)tvp);
    }
    void pause(){
        syscall(34,0,0,0,0,0);
    }
    void nanosleep(Timespec* rqtp,Timespec* rmtp){
        syscall(35,(asize)rqtp,(asize)rmtp,0,0,0);
    }
    void alarm(asize sec){
        syscall(37,sec,0,0,0,0);
    }
    void getpid(){
        syscall(39,0,0,0,0,0);
    }

    void clone(asize a0,asize a1,i32* a2,i32* a3,asize a4){
        syscall(56,a0,a1,(asize)a2,(asize)a3,a4);
    }
    void fork(){
        syscall(57,0,0,0,0,0);
    }
    void vfork(){
        syscall(58,0,0,0,0,0);
    }
    void execve(i8* filename,i8** argv,i8** envp){
        syscall(59,(asize)filename,(asize)argv,(asize)envp,0,0);
    }
    void exit(asize code){
        syscall(60,code,0,0,0,0);
    }
    void wait4(asize pid,i32* stat_addr,i32 options,RUsage* ru){
        syscall(61,pid,(asize)stat_addr,options,(asize)ru,0);
    }

    void fcntl(asize fd,asize cmd,asize arg){
        syscall(72,fd,cmd,arg,0,0);
    }

    void clock_gettime(asize clockid,Timespec* rmtp){
        syscall(228,clockid,(asize)rmtp,0,0,0);
    }
}
