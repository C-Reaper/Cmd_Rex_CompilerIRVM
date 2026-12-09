import System;
import IO;
import Memory;
import Vector;

namespace ios {
    struct IStream[
        asize file,
        mem::Allocator* alloc
    ];

    impl IStream {
        void trim_line_ending(IStream* self,i8* line){
            asize size = cstr::len(line);
            if size > 0 && line[size-1] == 10 {
                line[size-1] = 0;
                size -= 1;
            }
            if size > 0 && line[size-1] == 13 {
                line[size-1] = 0;
            }
        }

        pub void init(IStream* self,mem::Allocator* alloc,asize file){
            self->file = file;
            self->alloc = alloc;
        }
        pub IStream new(mem::Allocator* alloc,asize file){
            IStream stream;
            stream.init(alloc,file);
            return stream;
        }
        //pub IStream open(mem::Allocator* alloc,i8* path){
        //    return ios::IStream::new(alloc,sys::open(path,O_RDONLY));
        //}
        pub void delete(IStream* self){
            if self->file>2 {
                if self->file != sys::stdin() {
                    if self->file != sys::stdout() {
                        if self->file != sys::stderr() {
                            sys::close(self->file);
                        }
                    }
                }
            }
            self->file = -1;
        }

        //pub asize get_size(IStream* self){
        //    sys::Stat filestate;
        //    sys::fstat(self->file,&filestate);
        //    return filestate.st_size;
        //}
        //pub void set_pos_start(IStream* self,asize pos){
        //    sys::lseek(self->file,pos,SEEK_SET);
        //}
        //pub void set_pos_rel(IStream* self,asize pos){
        //    sys::lseek(self->file,pos,SEEK_CUR);
        //}
        //pub void set_pos_end(IStream* self,asize pos){
        //    sys::lseek(self->file,pos,SEEK_END);
        //}

        pub i8* line(IStream* self){
            con::Vector vline = con::Vector::new(self->alloc,1);

            i8 ch = 0;
            asize bytes_read = 1;
            bool line_done = false;
            while bytes_read == 1 && line_done == false {
                bytes_read = sys::read(self->file,&ch,1);
                if bytes_read == 1 {
                    vline.push_c(&ch,1);
                    if ch == 10 {
                        line_done = true;
                    }
                }
            }
        
            asize size = vline.get_size();
            i8* out = self->alloc->alloc(size + 1);
            ptr::cpy(out,vline.get_data(),size);
            out[size] = 0;

            vline.delete();
            return out;
        }

        pub i8 char(IStream* self){
            i8* line = self->line();
            i8 ch = line[0];
            self->alloc->free(line);
            return ch;
        }
        pub void buff(IStream* self,i8* cstr,asize size){
            i8* line = self->line();
            asize max = cstr::len(line);
            if max<size {
                ptr::cpy(cstr,line,max);
            }else{
                ptr::cpy(cstr,line,size);
            }
            self->alloc->free(line);
        }
        pub i8* cstr(IStream* self,asize size){
            i8* line = self->line();
            return line;
        }
        pub u32 uint(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);

            asize i = cstr::findnot(line,"0123456789");
            u32 num = parse::uint::by(line);
            self->alloc->free(line);
            return num;
        }
        pub i32 int(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            asize i = cstr::findnot(line,"-0123456789");
            i32 num = parse::int::by(line);
            self->alloc->free(line);
            return num;
        }
        pub bool boolean(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);

            bool b = parse::boolean::by(line);
            self->alloc->free(line);
            return b;
        }
        //pub f64 float(IStream* self){
        //    i8* line = self->line();
        //    asize size = cstr::len(line)-1;
        //    line[size] = 0;
        //
        //    i32 i = cstr::findnot(line,"-.0123456789");
        //    f64 num = parse::float::by(line);
        //    self->alloc->free(line);
        //    return num;
        //}
    
        pub u32 hex(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            asize i = cstr::findnot(line,"x0123456789ABCDEFabcdef");
            u32 num = parse::hex::by(line);
            self->alloc->free(line);
            return num;
        }
        pub u32 oct(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            asize i = cstr::findnot(line,"o01234567");
            u32 num = parse::oct::by(line);
            self->alloc->free(line);
            return num;
        }
        pub u32 bin(IStream* self){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            asize i = cstr::findnot(line,"b01");
            u32 num = parse::bin::by(line);
            self->alloc->free(line);
            return num;
        }


        pub bool uint_s(IStream* self,u32* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);

            bool ret = parse::uint::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
        pub bool int_s(IStream* self,i32* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            bool ret = parse::int::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
        pub bool boolean_s(IStream* self,bool* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);

            bool ret = parse::boolean::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
        //pub bool float_s(IStream* self,f64* ptr){
        //    i8* line = self->line();
        //    asize size = cstr::len(line)-1;
        //    line[size] = 0;
        //
        //    bool ret = parse::float::by_s(line,ptr);
        //    self->alloc->free(line);
        //    return ret;
        //}
    
        pub bool hex_s(IStream* self,u32* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            bool ret = parse::hex::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
        pub bool oct_s(IStream* self,u32* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            bool ret = parse::oct::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
        pub bool bin_s(IStream* self,u32* ptr){
            i8* line = self->line();
            self->trim_line_ending(line);
        
            bool ret = parse::bin::by_s(line,ptr);
            self->alloc->free(line);
            return ret;
        }
    }
}
