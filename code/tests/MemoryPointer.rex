import Memory;
import Pointer;
import "Support.rex";

namespace memory_tests {
    i32 run() {
        i32 failures = 0;
        i8[512] arena;
        mem::Allocator alloc = mem::Allocator::by(arena,512);

        u8* first = alloc.alloc(16);
        failures += test::check(first != null,"allocator alloc");
        if first != null {
            for asize i = 0,i<16,i+=1 {
                first[i] = (u8)(i+1);
            }

            void* grown = alloc.realloc(first,32);
            failures += test::check(grown != null,"allocator realloc grow");
            if grown != null {
                u8* grown_bytes = (u8*)grown;
                u8 grown_first = grown_bytes[0];
                u8 grown_last = grown_bytes[15];
                failures += test::check(grown_first == 1 && grown_last == 16,"realloc preserves bytes");

                void* shrunk = alloc.realloc(grown,8);
                failures += test::check(shrunk != null,"allocator realloc shrink");
                if shrunk != null {
                    u8* shrunk_bytes = (u8*)shrunk;
                    u8 shrunk_first = shrunk_bytes[0];
                    u8 shrunk_last = shrunk_bytes[7];
                    failures += test::check(shrunk_first == 1 && shrunk_last == 8,"shrink preserves bytes");
                    alloc.free(shrunk);
                }
            }
        }

        alloc.delete();

        i8[64] calloc_arena;
        mem::Allocator calloc_alloc = mem::Allocator::by(calloc_arena,64);
        void* zeroed = calloc_alloc.calloc(4,4);
        failures += test::check(zeroed != null,"allocator calloc");
        if zeroed != null {
            u8* zeroed_bytes = (u8*)zeroed;
            u8 zeroed_first = zeroed_bytes[0];
            u8 zeroed_last = zeroed_bytes[15];
            failures += test::check(zeroed_first == 0 && zeroed_last == 0,"calloc clears memory");
            calloc_alloc.free(zeroed);
        }
        calloc_alloc.delete();

        i8[6] source;
        i8[6] destination;
        i8* source_bytes = (i8*)source;
        i8* destination_bytes = (i8*)destination;
        source_bytes[0] = 'A';
        source_bytes[1] = 'B';
        source_bytes[2] = 'C';
        source_bytes[3] = 'D';
        source_bytes[4] = 'E';
        source_bytes[5] = 'F';
        ptr::mov(destination_bytes,source_bytes,6);
        i8 destination_first = destination_bytes[0];
        i8 destination_last = destination_bytes[5];
        i8 source_first = source_bytes[0];
        i8 source_last = source_bytes[5];
        failures += test::check(destination_first == 'A' && destination_last == 'F',"pointer move copies bytes");
        failures += test::check(source_first == 0 && source_last == 0,"pointer move clears source");

        i8[512] coalesce_arena;
        mem::Allocator coalesce_alloc = mem::Allocator::by(coalesce_arena,512);
        void* first_block = coalesce_alloc.alloc(16);
        void* second_block = coalesce_alloc.alloc(16);
        coalesce_alloc.free(first_block);
        coalesce_alloc.free(second_block);
        void* large = coalesce_alloc.alloc(400);
        failures += test::check(large != null,"allocator coalesces freed blocks");
        if large != null {
            coalesce_alloc.free(large);
        }
        coalesce_alloc.delete();

        return failures;
    }
}
