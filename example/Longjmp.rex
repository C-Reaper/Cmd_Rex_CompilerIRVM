pragma link "./build/Program.o";
pragma link "./build/Entry.o";

import Parser;
import System;
import CStr;
import Char;
import Pointer;
import IO;
import Time;
import Memory;
import OStream;
import Vector;
import List;
import String;
import IStream;
import Jmp;

/*
void rec(u64 a,void* rbp,void* rsp,void* rip){
    io::print("[rec]: calling...\n");
    jmp::long(rbp,rsp,rip);
    io::print("[rec]: returning...\n");
}

global i32 main(){
    void* rbp = null;
    void* rsp = null;
    void* rip = null;
    u64 ret = jmp::ptrs(&rbp,&rsp,&rip,0);

    if ret == 0 {
        io::print("starting...\n");
        rec(0,rbp,rsp,rip);
    }else{
        io::print("ending...\n");
    }

    return 0;
}
*/

void rec(con::Vector* bt){
    io::print("[rec]: calling...\n");
    jmp::Point::load(bt);
    io::print("[rec]: returning...\n");
}

global i32 main(){
    i8[40000] buffer;
    mem::Allocator alloc = mem::Allocator::by(buffer,40000);

    con::Vector bt = con::Vector::new(&alloc,32);
    u64 count = jmp::Point::save(&bt);

    if count == 0 {
        io::print("1 starting...\n");
        rec(&bt);
    }elif count == 1 {
        io::print("2 starting...\n");
        rec(&bt);
    }else{
        io::print("ending...\n");
    }

    bt.delete();
    alloc.delete();
    return 0;
}