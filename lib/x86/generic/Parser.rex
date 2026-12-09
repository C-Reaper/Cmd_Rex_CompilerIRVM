import CStr;
import Char;
import Math;
import IO;

namespace parse {
    namespace boolean {
        void get(i8* out,bool b){
            if b==false {
                cstr::cpy(out,"false",5);
            }elif b==true {
                cstr::cpy(out,"true",4);
            }else{
                cstr::cpy(out,"none",4);
            }
        }
        bool by_s(i8* cstr,bool* ptr){
            if cstr==null {
                return false;
            }
            if ptr==null {
                return false;
            }
            asize size = cstr::len(cstr);
            if size == 1 {
                if cstr[0] == '0' {
                    *ptr = false;
                    return true;
                }
                if cstr[0] == '1' {
                    *ptr = true;
                    return true;
                }
                return false;
            }
            if size == 4 {
                if cstr[0] != 't' { return false; }
                if cstr[1] != 'r' { return false; }
                if cstr[2] != 'u' { return false; }
                if cstr[3] != 'e' { return false; }
                *ptr = true;
                return true;
            }
            if size == 5 {
                if cstr[0] != 'f' { return false; }
                if cstr[1] != 'a' { return false; }
                if cstr[2] != 'l' { return false; }
                if cstr[3] != 's' { return false; }
                if cstr[4] != 'e' { return false; }
                *ptr = false;
                return true;
            }
            return false;
        }
        bool by(i8* cstr){
            if cstr==null {
                return false;
            }
            asize size = cstr::len(cstr);
            if size == 1 {
                if cstr[0] == '1' {
                    return true;
                }
                return false;
            }
            if size == 4 {
                if cstr[0] != 't' { return false; }
                if cstr[1] != 'r' { return false; }
                if cstr[2] != 'u' { return false; }
                if cstr[3] != 'e' { return false; }
                return true;
            }
            return false;
        }
    }

    namespace uint {
        void get(i8* out,u32 num){
            if num == 0 {
                *out = 48;
            }else{
                asize size = math::uint::log10(num);
                u32 value = num;

                for i32 i = size,i >= 0,i -= 1 {
                    u32 dig = value % 10;
                    out[i] = (dig + 48);
                    value /= 10;
                }
            }
        }
        u32 by(i8* cstr){
            asize size = cstr::len(cstr);
            u32 out = 0;

            for asize i = 0,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c>=48 && c<=57 {
                    out = out * 10;
                    if c==49 { out = out + 1; }
                    elif c==50 { out = out + 2; }
                    elif c==51 { out = out + 3; }
                    elif c==52 { out = out + 4; }
                    elif c==53 { out = out + 5; }
                    elif c==54 { out = out + 6; }
                    elif c==55 { out = out + 7; }
                    elif c==56 { out = out + 8; }
                    elif c==57 { out = out + 9; }
                }else{
                    return 0;
                }
            }
            return out;
        }
        bool by_s(i8* cstr,u32* ptr){
            if ptr==null {
                return false;
            }
            
            asize size = cstr::len(cstr);
            if size == 0 {
                return false;
            }
            u32 out = 0;

            for asize i = 0,i<size,i+=1 {
                i8 c = *(cstr + i);
                if c>=48 && c<=57 {
                    out = out * 10;
                    if c==49 { out = out + 1; }
                    elif c==50 { out = out + 2; }
                    elif c==51 { out = out + 3; }
                    elif c==52 { out = out + 4; }
                    elif c==53 { out = out + 5; }
                    elif c==54 { out = out + 6; }
                    elif c==55 { out = out + 7; }
                    elif c==56 { out = out + 8; }
                    elif c==57 { out = out + 9; }
                }else{
                    return false;
                }
            }
            *ptr = out;
            return true;
        }
    }
    
    namespace int {
        void get(i8* out,i32 num){
            if num==0 {
                *out = 48;
            }else{
                i32 minus = 0;
                i32 value = num;
                
                if num<0 {
                    minus = 1;
                    out[0] = '-';
                    value = -value;
                }
                asize size = math::uint::log10(value);
            
                for i32 i = minus+size,i>=minus,i-=1 {
                    u32 dig = value % 10;
                    *(out+i) = (dig + 48);
                    value /= 10;
                }
            }
        }
        i32 by(i8* cstr){
            asize size = cstr::len(cstr);
            asize sign = 0;
            if cstr[0]=='-' {
                sign = 1;
            }
            if size <= sign {
                return 0;
            }

            u32 magnitude = 0;
            for asize i = sign,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c>=48 && c<=57 {
                    magnitude = magnitude * 10;
                    if c==49 { magnitude = magnitude + 1; }
                    elif c==50 { magnitude = magnitude + 2; }
                    elif c==51 { magnitude = magnitude + 3; }
                    elif c==52 { magnitude = magnitude + 4; }
                    elif c==53 { magnitude = magnitude + 5; }
                    elif c==54 { magnitude = magnitude + 6; }
                    elif c==55 { magnitude = magnitude + 7; }
                    elif c==56 { magnitude = magnitude + 8; }
                    elif c==57 { magnitude = magnitude + 9; }
                }else{
                    return 0;
                }
            }
            i32 out = (i32)magnitude;
            if sign > 0 {
                out = -out;
            }
            return out;
        }
        bool by_s(i8* cstr,i32* ptr){
            if ptr==null {
                return false;
            }
            
            asize size = cstr::len(cstr);
            if size == 0 {
                return false;
            }
            asize sign = 0;
            if cstr[0]=='-' {
                sign = 1;
            }
            if size <= sign {
                return false;
            }

            u32 magnitude = 0;
            for asize i = sign,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c>=48 && c<=57 {
                    magnitude = magnitude * 10;
                    if c==49 { magnitude = magnitude + 1; }
                    elif c==50 { magnitude = magnitude + 2; }
                    elif c==51 { magnitude = magnitude + 3; }
                    elif c==52 { magnitude = magnitude + 4; }
                    elif c==53 { magnitude = magnitude + 5; }
                    elif c==54 { magnitude = magnitude + 6; }
                    elif c==55 { magnitude = magnitude + 7; }
                    elif c==56 { magnitude = magnitude + 8; }
                    elif c==57 { magnitude = magnitude + 9; }
                }else{
                    return false;
                }
            }
            i32 out = (i32)magnitude;
            if sign > 0 {
                out = -out;
            }
            *ptr = out;
            return true;
        }
    }
    /*
    namespace float {
        void get(i8* out,f64 n,u32 postdigits){ // f32 -> 7-9  |  f64 -> 15-17
            if n<0.0 && (i32)n==0 {
                *out = '-';
                out = out + 1;
            }
            parse::int::get(out,(i32)n);
            u32 len = cstr::len(out);
            *(out+len) = '.';
            len+=1;

            u32 max = 15 - math::uint::min(15,len-1);
            postdigits = math::uint::min(postdigits,max);

            n = n - (f64)((i32)n);
            if n<0.0 {
                n = -n;
            }
            n *= math::float::powi(10.0,postdigits);
            parse::uint::get(out + len,(i32)n);
        }
        f64 by(i8* cstr){
            u32 len = cstr::len(cstr);
            i32 dot = cstr::find(cstr,'.');
            if dot>=0 {
                *(cstr+dot) = '\0';
            }

            f64 out = (f64)parse::int::by(cstr);

            u32 max = math::uint::min(15,len) - dot; // MAXIMUS otherwise errors because of precision
            *(cstr+dot+1+max) = '\0';
            if dot>=0 {
                f64 comma = (f64)parse::int::by(cstr+dot+1) * math::float::powi(0.1,max);
                if out != 0.0 {
                    comma *= math::float::sign(out);
                }elif (*cstr)=='-' {
                    comma = -comma;
                }
                out += comma;
            }
            return out;
        }
        bool by_s(i8* cstr,f64* ptr){
            if ptr==null {
                return false;
            }
            
            u32 len = cstr::len(cstr);
            i32 dot = cstr::find(cstr,'.');
            if dot>=0 {
                *(cstr+dot) = '\0';
            }

            i32 n;
            if parse::int::by_s(cstr,&n)!=true {
                return false;
            }
            f64 out = (f64)n;

            u32 max = math::uint::min(15,len) - dot; // MAXIMUS otherwise errors because of precision
            *(cstr+dot+1+max) = '\0';
            if dot>=0 {
                if parse::int::by_s(cstr+dot+1,&n)!=true {
                    return false;
                }
                f64 comma = (f64)n * math::float::powi(0.1,max);
                if out != 0.0 {
                    comma *= math::float::sign(out);
                }elif (*cstr)=='-' {
                    comma = -comma;
                }
                out += comma;
            }
            *ptr = out;
            return true;
        }
    }
    */
    namespace hex {
        void get(i8* out,u32 num){
            *(out) = '0';
            *(out+1) = 'x';
            if num==0 {
                out[2] = 48;
            }else{
                asize size = math::uint::logb(16,num);
                u32 value = num;
                
                for i32 i = size,i >= 0,i -= 1 {
                    u32 dig = value % 16;
                    *(out+i+2) = char::to::hex(dig);
                    value /= 16;
                }
            }
        }
        u32 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'x') {
                return 0;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if (c<48 || c>57) && (c<65 || c>70) && (c<97 || c>102) {
                    return 0;
                }
                u32 digit = 0;
                if c==49 { digit = 1; }
                elif c==50 { digit = 2; }
                elif c==51 { digit = 3; }
                elif c==52 { digit = 4; }
                elif c==53 { digit = 5; }
                elif c==54 { digit = 6; }
                elif c==55 { digit = 7; }
                elif c==56 { digit = 8; }
                elif c==57 { digit = 9; }
                elif c==65 || c==97 { digit = 10; }
                elif c==66 || c==98 { digit = 11; }
                elif c==67 || c==99 { digit = 12; }
                elif c==68 || c==100 { digit = 13; }
                elif c==69 || c==101 { digit = 14; }
                elif c==70 || c==102 { digit = 15; }
                out = out * 16 + digit;
            }
            return out;
        }
        bool by_s(i8* cstr,u32* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'x') {
                return false;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if (c<48 || c>57) && (c<65 || c>70) && (c<97 || c>102) {
                    return false;
                }
                u32 digit = 0;
                if c==49 { digit = 1; }
                elif c==50 { digit = 2; }
                elif c==51 { digit = 3; }
                elif c==52 { digit = 4; }
                elif c==53 { digit = 5; }
                elif c==54 { digit = 6; }
                elif c==55 { digit = 7; }
                elif c==56 { digit = 8; }
                elif c==57 { digit = 9; }
                elif c==65 || c==97 { digit = 10; }
                elif c==66 || c==98 { digit = 11; }
                elif c==67 || c==99 { digit = 12; }
                elif c==68 || c==100 { digit = 13; }
                elif c==69 || c==101 { digit = 14; }
                elif c==70 || c==102 { digit = 15; }
                out = out * 16 + digit;
            }
            *ptr = out;
            return true;
        }
    }

    namespace oct {
        void get(i8* out,u32 num){
            *(out) = '0';
            *(out+1) = 'o';
            if num==0 {
                out[2] = 48;
            }else{
                asize size = math::uint::logb(8,num);
                u32 value = num;

                for i32 i = size,i>=0,i-=1 {
                    u32 dig = value % 8;
                    *(out+i+2) = char::to::oct(dig);
                    value /= 8;
                }
            }
        }
        u32 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'o') {
                return 0;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>55 {
                    return 0;
                }
                out = out * 8;
                if c==49 { out = out + 1; }
                elif c==50 { out = out + 2; }
                elif c==51 { out = out + 3; }
                elif c==52 { out = out + 4; }
                elif c==53 { out = out + 5; }
                elif c==54 { out = out + 6; }
                elif c==55 { out = out + 7; }
            }
            return out;
        }
        bool by_s(i8* cstr,u32* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'o') {
                return false;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>55 {
                    return false;
                }
                out = out * 8;
                if c==49 { out = out + 1; }
                elif c==50 { out = out + 2; }
                elif c==51 { out = out + 3; }
                elif c==52 { out = out + 4; }
                elif c==53 { out = out + 5; }
                elif c==54 { out = out + 6; }
                elif c==55 { out = out + 7; }
            }
            *ptr = out;
            return true;
        }
    }

    namespace bin {
        void get(i8* out,u32 num){
            *(out) = '0';
            *(out+1) = 'b';
            if num==0 {
                out[2] = 48;
            }else{
                asize size = math::uint::logb(2,num);
                u32 value = num;

                for i32 i = size,i>=0,i-=1 {
                    u32 dig = value % 2;
                    *(out+i+2) = char::to::bin(dig);
                    value /= 2;
                }
            }
        }
        u32 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'b') {
                return 0;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>49 {
                    return 0;
                }
                out = out * 2;
                if c==49 { out = out + 1; }
            }
            return out;
        }
        bool by_s(i8* cstr,u32* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'b') {
                return false;
            }
            
            asize size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u32 out = 0;

            for asize i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>49 {
                    return false;
                }
                out = out * 2;
                if c==49 { out = out + 1; }
            }
            *ptr = out;
            return true;
        }
    }
}