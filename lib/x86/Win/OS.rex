extern u32 syscall(
    u32 number,
    asize a0, asize a1, asize a2, asize a3, asize a4, asize a5,
    asize a6, asize a7, asize a8, asize a9, asize a10
);

namespace sys {
    extern asize stdin();
    extern asize stdout();
    extern asize stderr();
}
