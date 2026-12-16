import Memory;
import Pointer;
import CStr;
import Char;
import Parser;
import String;
import "Support.rex";
import IO;

namespace text_tests {
    i32 run() {
        i32 failures = 0;

        failures += test::check(cstr::len("abc") == 3,"C string length");
        failures += test::check(cstr::cmp("abc","abc") && !cstr::cmp("abc","abd"),"C string compare");
        failures += test::check(cstr::find("abc",'b') == 1,"C string find hit");
        failures += test::check(cstr::find("abc",'x') == 3,"C string find miss");
        failures += test::check(cstr::findc("abc","xz") == 3,"C string find character set");
        failures += test::check(cstr::findnot("123x","0123456789") == 3,"C string find outside set");
        failures += test::check(char::alpha('Q'),"alphabetic character classification");
        failures += test::check(char::num('7'),"numeric character classification");
        failures += test::check(char::alphanum('z'),"alphanumeric character classification");
        failures += test::check(char::to::hex(15) == 'F',"hex character output");
        failures += test::check(char::by::hex('a') == 10,"hex character input");

        i8[48] converted;
        i8* converted_text = (i8*)converted;
        ptr::set(converted_text,0,48);
        parse::uint::get(converted_text,12345);
        failures += test::check(cstr::cmp(converted_text,"12345"),"unsigned decimal formatting");
        failures += test::check(parse::uint::by(converted_text) == 12345,"unsigned decimal parsing");
        ptr::set(converted_text,0,48);
        parse::int::get(converted_text,-42);
        failures += test::check(cstr::cmp(converted_text,"-42"),"signed decimal formatting");
        failures += test::check(parse::int::by(converted_text) == -42,"signed decimal parsing");

        ptr::set(converted_text,0,48);
        parse::hex::get(converted_text,42);
        failures += test::check(cstr::cmp(converted_text,"0x2A"),"hexadecimal formatting");
        failures += test::check(parse::hex::by(converted_text) == 42,"hexadecimal parsing");
        ptr::set(converted_text,0,48);
        parse::oct::get(converted_text,42);
        failures += test::check(cstr::cmp(converted_text,"0o52"),"octal formatting");
        failures += test::check(parse::oct::by(converted_text) == 42,"octal parsing");
        ptr::set(converted_text,0,48);
        parse::bin::get(converted_text,42);
        failures += test::check(cstr::cmp(converted_text,"0b101010"),"binary formatting");
        failures += test::check(parse::bin::by(converted_text) == 42,"binary parsing");

        asize parsed_uint = 0;
        asize parsed_int = 0;
        bool parsed_bool = false;
        bool parsed_ok = parse::uint::by_s("123",&parsed_uint);
        failures += test::check(parsed_ok,"unsigned checked parse success");
        failures += test::check(parsed_uint == 123,"unsigned checked parse value");
        parsed_ok = parse::uint::by_s("12x",&parsed_uint);
        failures += test::check(!parsed_ok,"unsigned rejects malformed input");
        parsed_ok = parse::int::by_s("-321",&parsed_int);
        failures += test::check(parsed_ok,"signed checked parse success");
        failures += test::check((i32)parsed_int == -321,"signed checked parse value");
        failures += test::check(!parse::int::by_s("-x",&parsed_int),"signed rejects malformed input");
        parsed_ok = parse::boolean::by_s("true",&parsed_bool);
        failures += test::check(parsed_ok && parsed_bool,"boolean checked parse");
        failures += test::check(parse::boolean::by("true"),"boolean true parse");
        failures += test::check(parse::boolean::by("false") == false,"boolean false parse");
        failures += test::check(parse::boolean::by("1"),"boolean numeric true parse");
        failures += test::check(parse::boolean::by("0") == false,"boolean numeric false parse");
        failures += test::check(!parse::boolean::by_s("no",&parsed_bool),"boolean rejects malformed input");
        parsed_ok = parse::hex::by_s("0x2A",&parsed_uint);
        failures += test::check(parsed_ok,"hex checked parse success");
        failures += test::check(parsed_uint == 42,"hex checked parse value");
        failures += test::check(!parse::hex::by_s("0xG",&parsed_uint),"hex rejects malformed input");
        parsed_ok = parse::oct::by_s("0o52",&parsed_uint);
        failures += test::check(parsed_ok,"octal checked parse success");
        failures += test::check(parsed_uint == 42,"octal checked parse value");
        failures += test::check(!parse::oct::by_s("0o8",&parsed_uint),"octal rejects malformed input");
        parsed_ok = parse::bin::by_s("0b101010",&parsed_uint);
        failures += test::check(parsed_ok,"binary checked parse success");
        failures += test::check(parsed_uint == 42,"binary checked parse value");
        failures += test::check(!parse::bin::by_s("0b2",&parsed_uint),"binary rejects malformed input");

        i8[2048] arena;
        mem::Allocator alloc = mem::Allocator::by(arena,2048);
        st::String text;
        text.init(&alloc);
        text.cstr("v=");
        text.int(-42);
        text.char('|');
        text.boolean(true);
        text.char('|');
        text.hex(42);
        i8* copy = text.cpy();
        failures += test::check(cstr::cmp(copy,"v=-42|true|0x2A"),"string formatting and growth");
        alloc.free(copy);

        text.set_c(3,"99",2);
        copy = text.cpy();
        failures += test::check(cstr::cmp(copy,"v=-99|true|0x2A"),"string bounded replacement");
        alloc.free(copy);
        text.pop_c(2);
        copy = text.cpy();
        failures += test::check(cstr::cmp(copy,"v=-99|true|0x"),"string pop");
        alloc.free(copy);
        text.tozero();
        failures += test::check(text.get(0) == 0,"string zero active data");
        text.clear();
        text.cstr("done");
        copy = text.cpy();
        failures += test::check(cstr::cmp(copy,"done"),"string reuse after clear");
        alloc.free(copy);
        text.delete();
        alloc.delete();
        return failures;
    }
}
