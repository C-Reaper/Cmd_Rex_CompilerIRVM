pragma link "./build/Program.o";
pragma link "./build/Entry.o";

import Parser;
import System;
import CStr;
import Char;
import Pointer;
import IO;
import Time;

global i32 main(){
    io::print("-- Start --\n");

    time::TimeValue unix_time;
    time::TimeValue round_trip;
    time::DateTime date;
    time::DateTime known_date;
    time::TimeValue known_time;

    if time::from_unix_time(&known_date,0,123) == false { return 8; }
    if known_date.year != 1970 { return 8; }
    if known_date.month != 1 { return 8; }
    if known_date.day != 1 { return 8; }
    if known_date.weekday != 4 { return 8; }
    if known_date.nanosecond != 123 { return 8; }
    if time::from_unix_time(&known_date,951782400,999999999) == false { return 9; }
    if known_date.year != 2000 { return 9; }
    if known_date.month != 2 { return 9; }
    if known_date.day != 29 { return 9; }
    if known_date.yearday != 60 { return 9; }
    if known_date.nanosecond != 999999999 { return 9; }
    if time::to_unix_time(&known_date,&known_time) == false { return 10; }
    if known_time.seconds != 951782400 { return 10; }
    if known_time.nanoseconds != 999999999 { return 10; }
    if time::from_unix_time(&known_date,0xFFFFFFFF,0) == false { return 11; }
    if known_date.year != 2106 { return 11; }
    if known_date.month != 2 { return 11; }
    if known_date.day != 7 { return 11; }
    if known_date.hour != 6 { return 11; }
    if known_date.minute != 28 { return 11; }
    if known_date.second != 15 { return 11; }

    if time::unix_time(&unix_time) == false { return 2; }
    if time::from_unix_time(&date,unix_time.seconds,unix_time.nanoseconds) == false { return 3; }
    if time::to_unix_time(&date,&round_trip) == false { return 4; }
    if round_trip.seconds != unix_time.seconds ||
       round_trip.nanoseconds != unix_time.nanoseconds { return 5; }
    if time::now(&date) == false { return 6; }
    if time::valid_date(&date) == false { return 7; }
    
    for i32 i = 0,i<5,++i {
        time::TimeValue tp;
        if time::monotonic(&tp) == false { return 1; }
        io::print_uint(tp.seconds);
        io::print("\n");
        if time::sleep(1,0) == false { return 1; }
    }
    
    io::print("-----------\n");
    if time::sleep(1,0) == false { return 1; }
    return 0;
}