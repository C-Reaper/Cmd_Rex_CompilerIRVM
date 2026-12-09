import Memory;
import Vector;
import List;
import "Support.rex";
import IO;

namespace container_tests {
    i32 run() {
        i32 failures = 0;
        i8[8192] arena;
        mem::Allocator alloc = mem::Allocator::by(arena,8192);

        con::Vector vector = con::Vector::new(&alloc,4);
        for u32 i = 0,i<16,i+=1 {
            vector.push(&i);
        }
        failures += test::check(vector.get_size() == 16,"vector grows and appends");
        failures += test::check(*(u32*)vector.get(0) == 0 && *(u32*)vector.get(15) == 15,"vector indexes values");
        failures += test::check(vector.get(16) == null,"vector rejects out-of-range get");

        u32 replacement = 99;
        vector.set(3,&replacement);
        failures += test::check(*(u32*)vector.get(3) == 99,"vector set");

        u8* batch_values = alloc.alloc(12);
        *((u32*)batch_values) = 20;
        *((u32*)(batch_values+4)) = 21;
        *((u32*)(batch_values+8)) = 22;
        u32 batch_0 = *((u32*)batch_values);
        u32 batch_1 = *((u32*)(batch_values+4));
        u32 batch_2 = *((u32*)(batch_values+8));
        vector.push_c(batch_values,3);
        alloc.free(batch_values);
        u32 vector_16 = *(u32*)vector.get(16);
        u32 vector_17 = *(u32*)vector.get(17);
        u32 vector_18 = *(u32*)vector.get(18);
        failures += test::check(vector.get_size() == 19 && *(u32*)vector.get(18) == 22,"vector bulk push");
        vector.pop();
        vector.pop_c(99);
        failures += test::check(vector.get_size() == 0 && vector.get(0) == null,"vector pop and bounded bulk pop");
        vector.push(&replacement);
        vector.tozero();
        failures += test::check(*(u32*)vector.get(0) == 0,"vector zeroes active elements");
        vector.clear();
        failures += test::check(vector.get_size() == 0,"vector clear");
        vector.delete();

        i8[1024] list_arena;
        mem::Allocator list_alloc = mem::Allocator::by(list_arena,1024);
        con::List list = con::List::new(&list_alloc);
        u32 one = 10;
        u32 two = 20;
        u32 three = 30;
        list.push(&one,4);
        list.push(&two,4);
        list.push(&three,4);
        failures += test::check(list.size() == 3,"list appends nodes");
        failures += test::check(*(u32*)list.get(0) == 30 && *(u32*)list.get(2) == 10,"list order");
        failures += test::check(list.find(3) == null && list.get(3) == null,"list rejects out-of-range access");

        u32 changed = 21;
        list.set(1,&changed,4);
        failures += test::check(*(u32*)list.get(1) == 21,"list replaces node data");
        list.pop();
        failures += test::check(list.size() == 2 && *(u32*)list.get(0) == 21,"list removes head");
        list.clear();
        failures += test::check(list.size() == 0 && list.get(0) == null,"list clear");
        list.push(&one,4);
        list.delete();
        list_alloc.delete();
        alloc.delete();
        return failures;
    }
}
