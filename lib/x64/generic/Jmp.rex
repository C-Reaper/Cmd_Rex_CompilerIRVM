pragma link "./build/Longjmp.o";

import Vector;

namespace jmp {
    extern asize ptrs(void** rbp,void** rsp,void** rip,asize skip_wrapper);
    extern asize long(void* rbp,void* rsp,void* rip,asize value);


    struct Point [
        pub void* rbp,
        pub void* rsp,
        pub void* rip,
        pub asize count
    ];

    impl Point {
        pub asize element_size(){
            return 32;
        }
        asize save(con::Vector* v){
            Point point;

            asize ret = jmp::ptrs(&point.rbp,&point.rsp,&point.rip,1);
            if ret == 0 {
                point.count = 0;
                v->push(&point);
            }

            u64 size = v->get_size();
            Point* lj = (Point*)v->get(size - 1);
            lj->count += ret;
            
            return lj->count;
        }
        asize load(con::Vector* v){
            if v->get_size() > 0 {
                u64 size = v->get_size();
                Point* lj = (Point*)v->get(size - 1);
                lj->count += 1;
                asize count = lj->count;
                asize ret = jmp::long(lj->rbp,lj->rsp,lj->rip,count);
                return ret;
            }

            return 0;
        }
        asize count(con::Vector* v){
            u64 size = v->get_size();
            Point* lj = (Point*)v->get(size - 1);
            return lj->count;
        }
        void pop(con::Vector* v){
            v->pop();
        }
    }
}
