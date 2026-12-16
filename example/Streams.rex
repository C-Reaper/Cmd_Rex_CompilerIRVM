import System;
import IO;
import Memory;
import IStream;
import OStream;
import "Support.rex";

namespace stream_tests {
    i32 run() {
        i32 failures = 0;
        i8[4096] arena;
        mem::Allocator alloc = mem::Allocator::by(arena,4096);

        ios::IStream file = ios::IStream::open(&alloc,"./example/TimeSecOut.rex");
        i8* file_line = file.line();
        failures += test::check(cstr::len(file_line) > 0,"input stream opens and reads a file");
        alloc.free(file_line);
        file.delete();

        ios::IStream input;
        input.init(&alloc,sys::stdin());
        i8* line = input.line();
        bool line_matches = cstr::cmp(line,"line-value\n");
        failures += test::check(line_matches,"input stream line");
        alloc.free(line);
        asize read_uint = input.uint();
        failures += test::check(read_uint == 123,"input stream unsigned integer");
        asize read_int = (asize)input.int();
        failures += test::check((i32)read_int == -45,"input stream signed integer");
        failures += test::check(input.boolean(),"input stream boolean");
        failures += test::check(input.hex() == 42,"input stream hexadecimal");
        failures += test::check(input.oct() == 42,"input stream octal");
        failures += test::check(input.bin() == 42,"input stream binary");

        asize parsed_uint = 0;
        asize parsed_int = 0;
        bool parsed_bool = true;
        bool parsed_ok = input.uint_s(&parsed_uint);
        failures += test::check(parsed_ok && parsed_uint == 321,"input stream checked unsigned");
        parsed_ok = input.int_s(&parsed_int);
        failures += test::check(parsed_ok && (i32)parsed_int == -123,"input stream checked signed");
        parsed_ok = input.boolean_s(&parsed_bool);
        failures += test::check(parsed_ok && !parsed_bool,"input stream checked boolean");
        parsed_ok = input.hex_s(&parsed_uint);
        failures += test::check(parsed_ok && parsed_uint == 255,"input stream checked hex");
        parsed_ok = input.oct_s(&parsed_uint);
        failures += test::check(parsed_ok && parsed_uint == 63,"input stream checked octal");
        parsed_ok = input.bin_s(&parsed_uint);
        failures += test::check(parsed_ok && parsed_uint == 13,"input stream checked binary");

        i8[32] buffer;
        ptr::set(buffer,0,32);
        input.buff(buffer,32);
        failures += test::check(cstr::cmp(buffer,"buffer-text\n"),"input stream bounded buffer");
        line = input.cstr(32);
        failures += test::check(cstr::cmp(line,"string-text\n"),"input stream allocated string");
        alloc.free(line);
        failures += test::check(input.char() == 'Z',"input stream character");
        input.delete();

        ios::OStream output;
        output.init(&alloc,sys::stdout());
        output.cstr("STREAM=");
        output.uint(123);
        output.char(':');
        output.int(-45);
        output.char(':');
        output.boolean(true);
        output.char(':');
        output.hex(42);
        output.char('\n');
        output.set_c(7,"456",3);
        failures += test::check(output.get(0) == 'S' && output.get(7) == '4',"output stream buffer access");
        failures += test::check(output.get(19) == ':' && output.get(20) == '0',"output stream boolean formatting");
        output.flush();
        output.cstr("AGAIN\n");
        output.flush();

        u8[2] bytes;
        u8* byte_values = (u8*)bytes;
        byte_values[0] = 0xAB;
        byte_values[1] = 0xCD;
        output.mem(byte_values,2);
        output.flush();
        output.delete();
        alloc.delete();
        return failures;
    }
}
