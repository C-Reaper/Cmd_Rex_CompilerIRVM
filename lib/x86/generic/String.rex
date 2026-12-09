import Memory;

namespace st {
    struct String[
        asize size,
        asize memory_size,
        i8* memory,
        pub mem::Allocator* alloc
    ];

    impl String {
        pub void init(String* self,mem::Allocator* alloc){
            self->alloc = alloc;
            self->size = 0;
            self->memory_size = 5;
            self->memory = alloc->alloc(5);
        }
        pub void delete(String* self){
            void* mem = self->memory;
            self->alloc->free(mem);
            self->alloc = null;
            self->size = 0;
            self->memory_size = 0;
            self->memory = null;
        }
        pub String new(mem::Allocator* alloc){
            String vec;
            vec.init(alloc);
            return vec;
        }
        pub void write(String* self,i32 file){
            sys::write(file,self->get_data(),self->get_size());
        }

        pub i8 get(String* self,asize i){
            if i>=self->size {
                return 0;
            }
            return self->memory[i];
        }
        pub void set_c(String* self,asize i,i8* cstr,asize count){
            if cstr != null && i+count<=self->size {
                ptr::cpy(self->memory + i,cstr,count);
            }
        }
        pub void expand(String* self,asize count){
            asize length = self->size + count;
            if length > self->memory_size {
                asize newsize = self->memory_size;
                while length>newsize {
                    newsize *= 2;
                }
                void* block = self->alloc->alloc(newsize);
                ptr::cpy(block,self->memory,self->size);

                self->alloc->free(self->memory);
                self->memory = block;
                self->memory_size = newsize;
            }
        }
        pub void shrink(String* self,asize count){
            asize newsize = self->memory_size / 2;
            if self->size <= newsize && newsize>5 {
                void* block = self->alloc->alloc(newsize);
                ptr::cpy(block,self->memory,self->size);

                self->alloc->free(self->memory);
                self->memory = block;
                self->memory_size = newsize;
            }
        }
        pub void tozero(String* self){
            ptr::set(self->memory,0,self->size);
        }
        pub void clear(String* self){
            void* block = self->alloc->alloc(5);
            self->alloc->free(self->memory);
            self->memory = block;
            self->size = 0;
            self->memory_size = 5;
        }
        pub i8* get_data(String* self){
            return self->memory;
        }
        pub asize get_size(String* self){
            return self->size;
        }

        pub void push_c(String* self,i8* cstr,asize count){
            self->expand(count);
            self->size += count;
            self->set_c(self->size - count,cstr,count);
        }
        pub void pop_c(String* self,asize count){
            asize rcount = count;
            if self->size < count {
                rcount = self->size;
            }
            
            self->size -= rcount;
            self->shrink(rcount);
        }

        pub i8* cpy(String* self){
            asize size = self->get_size();
            i8* out = self->alloc->alloc(size + 1);
            ptr::cpy(out,self->get_data(),size);
            out[size] = 0;
            return out;
        }

        pub String* string(String* self,String* ptr){
            self->push_c(ptr->get_data(),ptr->get_size());
            return self;
        }
        pub String* char(String* self,i8 ch){
            i8 st_ch = ch;
            self->push_c(&st_ch,1);
            return self;
        }
        pub String* cstr(String* self,i8* ptr){
            asize len = cstr::len(ptr);
            self->push_c(ptr,len);
            return self;
        }
        pub String* uint(String* self,u32 n){
            i8[48] block;
            ptr::set(block,0,48);
            parse::uint::get(block,n);
            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }
        pub String* int(String* self,i32 n){
            i8[48] block;
            ptr::set(block,0,48);
            parse::int::get(block,n);
            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }
        pub String* boolean(String* self,bool b){
            i8[8] block;
            ptr::set(block,0,8);
            parse::boolean::get(block,b);
            asize len = 4;
            if b == false {
                len = 5;
            }
            block[len] = 0;
            self->push_c(block,len);
            return self;
        }
        //pub String* float(String* self,f64 n,u32 postdigits){
        //    i8[48] block;
        //    ptr::set(block,0,48);
        //    parse::float::get(block,n,postdigits);
        //    asize len = cstr::len(block);
        //    self->push_c(block,len);
        //    return self;
        //}

        pub String* hex(String* self,i32 n){
            i8[48] block;
            ptr::set(block,0,48);
            parse::hex::get(block,n);
            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }
        pub String* oct(String* self,i32 n){
            i8[48] block;
            ptr::set(block,0,48);
            parse::oct::get(block,n);
            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }
        pub String* bin(String* self,i32 n){
            i8[48] block;
            ptr::set(block,0,48);
            parse::bin::get(block,n);
            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }

        pub String* address(String* self,void* n){
            i8[48] block;
            ptr::set(block,0,48);
            
            void* addr = n;
            u8* ptr = (u8*)&addr;

            for asize j = 0,j<4,j+=1 {
                u8 ch = ptr[j];
                *(block+j*2) = char::to::hex((u32)(ch & 0xF0) >> 4);
                *(block+j*2+1) = char::to::hex(ch & 0xF);
            }

            asize len = cstr::len(block);
            self->push_c(block,len);
            return self;
        }
        pub String* mem(String* self,void* n,asize bytes){
            asize count = bytes * 2;
            i8* block = self->alloc->alloc(count+1);
            
            ptr::set(block,0,count+1);
            
            for asize j = 0,j<bytes,j+=1 {
                u8 ch = *((u8*)(n+j));
                *(block+j*2) = char::to::hex((u32)(ch & 0xF0) >> 4);
                *(block+j*2+1) = char::to::hex(ch & 0xF);
            }

            self->push_c(block,count);
            self->alloc->free(block);
            return self;
        }
    }
}