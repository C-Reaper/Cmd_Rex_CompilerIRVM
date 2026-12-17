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
    time::DateTime dt;
    time::now(&dt);

    io::print("\nYear: ");
    io::print_uint(dt.year);
    io::print("\nMonth: ");
    io::print_uint(dt.month);
    io::print("\nDay: ");
    io::print_uint(dt.day);
    io::print("\nWeekday: ");
    io::print_uint(dt.weekday);
    io::print("\nYearday: ");
    io::print_uint(dt.yearday);
    io::print("\nHour: ");
    io::print_uint(dt.hour);
    io::print("\nMinute: ");
    io::print_uint(dt.minute);
    io::print("\nSecond: ");
    io::print_uint(dt.second);
    io::print("\nNanosecond: ");
    io::print_uint(dt.nanosecond);
    
    return 0;
}