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
import Parg;

global i32 main(){
    asize argc = parg::argc();
    i8** argv = parg::argv();
    i8** environment = parg::argenv();

    io::print("argc: ");
    io::print_uint(argc);
    io::print_char(10);

    io::print("argv:");
    io::print_char(10);
    if argv != null {
        for asize i = 0,i<argc,i+=1 {
            io::print("  argv[");
            io::print_uint(i);
            io::print("]: ");
            i8* value = argv[i];
            io::print(value);
            io::print_char(10);
        }
    }

    io::print("environment (first 10 entries):");
    io::print_char(10);
    if environment != null {
        for asize i = 0,i<10 && environment[i] != null,i+=1 {
            io::print("  argenv[");
            io::print_uint(i);
            io::print("]: ");
            i8* value = environment[i];
            io::print(value);
            io::print_char(10);
        }
    }

    return 0;
}