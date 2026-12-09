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
        bool by(i8* cstr){
            if cstr::cmp(cstr,"false") || cstr::cmp(cstr,"0") {
                return false;
            }
            if cstr::cmp(cstr,"true") || cstr::cmp(cstr,"1") {
                return true;
            }
            return false;
        }
        bool by_s(i8* cstr,bool* ptr){
            if ptr==null {
                return false;
            }
            if cstr::cmp(cstr,"false") || cstr::cmp(cstr,"0") {
                *ptr = false;
                return true;
            }
            if cstr::cmp(cstr,"true") || cstr::cmp(cstr,"1") {
                *ptr = true;
                return true;
            }
            return false;
        }
    }

    namespace uint {
        void get(i8* out,u64 num){
            if num == 0 {
                *out = 48;
            }else{
                u64 size = math::uint::log10(num);
                u64 value = num;

                for i64 i = size,i >= 0,i -= 1 {
                    u64 dig = value % 10;
                    out[i] = (dig + 48);
                    value /= 10;
                }
            }
        }
        u64 by(i8* cstr){
            i64 size = cstr::len(cstr);
            u64 out = 0;

            for i64 i = 0,i<size,i+=1 {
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
        bool by_s(i8* cstr,u64* ptr){
            if ptr==null {
                return false;
            }
            
            i64 size = cstr::len(cstr);
            if size == 0 {
                return false;
            }
            u64 out = 0;

            for i64 i = 0,i<size,i+=1 {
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
        void get(i8* out,i64 num){
            if num==0 {
                *out = 48;
            }else{
                i64 minus = 0;
                i64 value = num;
                
                if num<0 {
                    minus = 1;
                    out[0] = '-';
                    value = -value;
                }
                u64 size = math::uint::log10(value);
            
                for i64 i = minus+size,i>=minus,i-=1 {
                    u64 dig = value % 10;
                    *(out+i) = (dig + 48);
                    value /= 10;
                }
            }
        }
        i64 by(i8* cstr){
            i64 size = cstr::len(cstr);
            i64 sign = 0;
            if cstr[0]=='-' {
                sign = 1;
            }

            if size <= sign {
                return 0;
            }

            u64 magnitude = 0;
            for i64 i = sign,i<size,i+=1 {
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
            i64 out = (i64)magnitude;
            if sign > 0 {
                out = -out;
            }
            return out;
        }
        bool by_s(i8* cstr,i64* ptr){
            if ptr==null {
                return false;
            }
            
            i64 size = cstr::len(cstr);
            if size == 0 {
                return false;
            }
            i64 sign = 0;
            if cstr[0]=='-' {
                sign = 1;
            }

            if size <= sign {
                return false;
            }

            u64 magnitude = 0;
            for i64 i = sign,i<size,i+=1 {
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
            i64 out = (i64)magnitude;
            if sign > 0 {
                out = -out;
            }
            *ptr = out;
            return true;
        }
    }
    /*
    namespace float {
        void get(i8* out,f64 n,u64 postdigits){ // f32 -> 7-9  |  f64 -> 15-17
            if n<0.0 && (i64)n==0 {
                *out = '-';
                out = out + 1;
            }
            parse::int::get(out,(i64)n);
            u64 len = cstr::len(out);
            *(out+len) = '.';
            len+=1;

            u64 max = 15 - math::uint::min(15,len-1);
            postdigits = math::uint::min(postdigits,max);

            n = n - (f64)((i64)n);
            if n<0.0 {
                n = -n;
            }
            n *= math::float::powi(10.0,postdigits);
            parse::uint::get(out + len,(i64)n);
        }
        f64 by(i8* cstr){
            u64 len = cstr::len(cstr);
            i64 dot = cstr::find(cstr,'.');
            if dot>=0 {
                *(cstr+dot) = '\0';
            }

            f64 out = (f64)parse::int::by(cstr);

            u64 max = math::uint::min(15,len) - dot; // MAXIMUS otherwise errors because of precision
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
            
            u64 len = cstr::len(cstr);
            i64 dot = cstr::find(cstr,'.');
            if dot>=0 {
                *(cstr+dot) = '\0';
            }

            i64 n;
            if parse::int::by_s(cstr,&n)!=true {
                return false;
            }
            f64 out = (f64)n;

            u64 max = math::uint::min(15,len) - dot; // MAXIMUS otherwise errors because of precision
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
        void get(i8* out,u64 num){
            *(out) = '0';
            *(out+1) = 'x';
            if num==0 {
                out[2] = 48;
            }else{
                u64 size = math::uint::logb(16,num);
                u64 value = num;
                
                for i64 i = size,i >= 0,i -= 1 {
                    u64 dig = value % 16;
                    *(out+i+2) = char::to::hex(dig);
                    value /= 16;
                }
            }
        }
        u64 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'x') {
                return 0;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if (c<48 || c>57) && (c<65 || c>70) && (c<97 || c>102) {
                    return 0;
                }
                i64 num = char::by::hex(c);
                out = out * 16 + (u64)num;
            }
            return out;
        }
        bool by_s(i8* cstr,u64* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'x') {
                return false;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if (c<48 || c>57) && (c<65 || c>70) && (c<97 || c>102) {
                    return false;
                }
                i64 num = char::by::hex(c);
                out = out * 16 + (u64)num;
            }
            *ptr = out;
            return true;
        }
    }

    namespace oct {
        void get(i8* out,u64 num){
            *(out) = '0';
            *(out+1) = 'o';
            if num==0 {
                out[2] = 48;
            }else{
                u64 size = math::uint::logb(8,num);
                u64 value = num;

                for i64 i = size,i>=0,i-=1 {
                    u64 dig = value % 8;
                    *(out+i+2) = char::to::oct(dig);
                    value /= 8;
                }
            }
        }
        u64 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'o') {
                return 0;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>55 {
                    return 0;
                }
                i64 num = char::by::oct(c);
                out = out * 8 + (u64)num;
            }
            return out;
        }
        bool by_s(i8* cstr,u64* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'o') {
                return false;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>55 {
                    return false;
                }
                i64 num = char::by::oct(c);
                out = out * 8 + (u64)num;
            }
            *ptr = out;
            return true;
        }
    }

    namespace bin {
        void get(i8* out,u64 num){
            *(out) = '0';
            *(out+1) = 'b';
            if num==0 {
                out[2] = 48;
            }else{
                u64 size = math::uint::logb(2,num);
                u64 value = num;

                for i64 i = size,i>=0,i-=1 {
                    u64 dig = value % 2;
                    *(out+i+2) = char::to::bin(dig);
                    value /= 2;
                }
            }
        }
        u64 by(i8* cstr){
            if (*cstr != '0' || *(cstr+1) != 'b') {
                return 0;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return 0;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>49 {
                    return 0;
                }
                i64 num = char::by::bin(c);
                out = out * 2 + (u64)num;
            }
            return out;
        }
        bool by_s(i8* cstr,u64* ptr){
            if ptr==null {
                return false;
            }
            if (*cstr != '0' || *(cstr+1) != 'b') {
                return false;
            }
            
            i64 size = cstr::len(cstr);
            if size <= 2 {
                return false;
            }
            u64 out = 0;

            for i64 i = 2,i<size,i+=1 {
                i8 c = *(cstr+i);
                if c<48 || c>49 {
                    return false;
                }
                i64 num = char::by::bin(c);
                out = out * 2 + (u64)num;
            }
            *ptr = out;
            return true;
        }
    }
}