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

        i8[24] copy_source;
        i8[24] copy_destination;
        u8* copy_source_bytes = (u8*)copy_source;
        u8* copy_destination_bytes = (u8*)copy_destination;
        for asize i = 0,i<24,i+=1 {
            copy_source_bytes[i] = (u8)(i+10);
            copy_destination_bytes[i] = 99;
        }
        ptr::cpy(copy_destination_bytes,copy_source_bytes,19);
        bool copy_ok = copy_destination_bytes[0] == 10 && copy_destination_bytes[18] == 28 && copy_destination_bytes[19] == 99;
        failures += test::check(copy_ok,"pointer copy copies exactly the requested byte count");

        ptr::set(copy_destination_bytes,0xA5,19);
        bool set_ok = copy_destination_bytes[0] == 0xA5 && copy_destination_bytes[18] == 0xA5 && copy_destination_bytes[19] == 99;
        failures += test::check(set_ok,"pointer set fills exactly the requested byte count");

        i8[24] move_right;
        i8* move_right_bytes = (i8*)move_right;
        for asize i = 0,i<24,i+=1 {
            move_right_bytes[i] = (i8)('A'+i);
        }
        ptr::mov(move_right_bytes+3,move_right_bytes,19);
        bool move_right_ok = move_right_bytes[0] == 'A' && move_right_bytes[2] == 'C' && move_right_bytes[3] == 'A' && move_right_bytes[21] == 'S';
        failures += test::check(move_right_ok,"pointer move handles overlapping destination after source");

        i8[24] move_left;
        i8* move_left_bytes = (i8*)move_left;
        for asize i = 0,i<24,i+=1 {
            move_left_bytes[i] = (i8)('A'+i);
        }
        ptr::mov(move_left_bytes,move_left_bytes+3,19);
        bool move_left_ok = move_left_bytes[0] == 'D' && move_left_bytes[18] == 'V';
        failures += test::check(move_left_ok,"pointer move handles overlapping destination before source");

        i8[24] shift_left;
        i8* shift_left_bytes = (i8*)shift_left;
        for asize i = 0,i<24,i+=1 {
            shift_left_bytes[i] = (i8)('A'+i);
        }
        ptr::shl(shift_left_bytes+3,3,19);
        bool shift_left_ok = shift_left_bytes[0] == 'D' && shift_left_bytes[18] == 'V';
        failures += test::check(shift_left_ok,"pointer shift left copies toward lower addresses");

        i8[24] shift_right;
        i8* shift_right_bytes = (i8*)shift_right;
        for asize i = 0,i<24,i+=1 {
            shift_right_bytes[i] = (i8)('A'+i);
        }
        ptr::shr(shift_right_bytes,3,19);
        bool shift_right_ok = shift_right_bytes[3] == 'A' && shift_right_bytes[21] == 'S';
        failures += test::check(shift_right_ok,"pointer shift right copies toward higher addresses");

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
