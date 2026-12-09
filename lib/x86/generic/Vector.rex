import IO;
import Parser;
import Pointer;
import Memory;

namespace con {
    struct Vector[
        asize elementsize,
        asize size,
        asize memory_size,
        void* memory,
        pub mem::Allocator* alloc
    ];

    impl Vector{
        pub void init(Vector* self,mem::Allocator* alloc,asize elementsize,asize size){
            self->alloc = alloc;
            self->elementsize = elementsize;
            self->size = 0;
            self->memory_size = size;
            self->memory = alloc->alloc(size * elementsize);
        }
        pub void delete(Vector* self){
            void* mem = self->memory;
            self->alloc->free(mem);
            self->alloc = null;
            self->elementsize = 0;
            self->size = 0;
            self->memory_size = 0;
            self->memory = null;
        }
        pub Vector new(mem::Allocator* alloc,asize elementsize){
            Vector vec;
            vec.init(alloc,elementsize,5);
            return vec;
        }
        pub Vector make(mem::Allocator* alloc,asize elementsize,asize size){
            Vector vec;
            vec.init(alloc,elementsize,size);
            return vec;
        }

        pub void* get(Vector* self,asize i){
            if i>=self->size {
                return null;
            }
            return self->memory + i * self->elementsize;
        }
        pub void set(Vector* self,asize i,void* element){
            if i<self->size {
                ptr::cpy(self->memory + i * self->elementsize,element,self->elementsize);
            }
        }
        pub void set_c(Vector* self,asize i,void* elements,asize count){
            if elements != null && i+count<=self->size {
                ptr::cpy(self->memory + i * self->elementsize,elements,self->elementsize * count);
            }
        }
        pub void expand(Vector* self,asize count){
            asize length = self->size + count;
            if length > self->memory_size {
                asize newsize = self->memory_size;
                while length>newsize {
                    newsize *= 2;
                }

                asize elementsize = self->elementsize;
                void* block = self->alloc->alloc(newsize * elementsize);
                ptr::cpy(block,self->memory,self->size * elementsize);
                
                self->alloc->free(self->memory);
                self->memory = block;
                self->memory_size = newsize;
            }
        }
        pub void shrink(Vector* self,asize count){
            asize newsize = self->memory_size / 2;
            if self->size <= newsize && newsize>5 {
                asize elementsize = self->elementsize;
                void* block = self->alloc->alloc(newsize * elementsize);
                ptr::cpy(block,self->memory,self->size * elementsize);
                
                self->alloc->free(self->memory);
                self->memory = block;
                self->memory_size = newsize;
            }
        }

        pub void tozero(Vector* self){
            ptr::set(self->memory,0,self->size * self->elementsize);
        }
        pub void clear(Vector* self){
            asize elementsize = self->elementsize;
            void* block = self->alloc->alloc(5 * elementsize);
            self->alloc->free(self->memory);
            self->memory = block;
            self->size = 0;
            self->memory_size = 5;
        }

        pub void* get_data(Vector* self){
            return self->memory;
        }
        pub asize get_size(Vector* self){
            return self->size;
        }
        
        pub void push(Vector* self,void* element){
            self->expand(1);
            self->size+=1;
            self->set(self->size-1,element);
        }
        pub void pop(Vector* self){
            self->size-=1;
            self->shrink(1);
        }
        
        pub void push_c(Vector* self,void* elements,asize count){
            self->expand(count);
            self->size+=count;
            self->set_c(self->size-count,elements,count);
        }
        pub void pop_c(Vector* self,asize count){
            asize rcount = count;
            if self->size<count {
                rcount = self->size;
            }
            self->size -= rcount;
            self->shrink(rcount);
        }

        pub void print(Vector* self){
            io::print("------------------- Vector -------------------\n");
            i8[50] cstr;
            ptr::set(cstr,32,49);
            ptr::cpy(cstr+48,"\n",2);
            ptr::cpy(cstr,"| Header: ",10);
            parse::hex::get(cstr+12,(u32)self->memory);
            parse::uint::get(cstr+30,(u32)self->elementsize);
            parse::uint::get(cstr+36,(u32)self->memory_size);
            parse::uint::get(cstr+42,(u32)self->size);
            io::print(cstr);

            for asize i = 0,i<self->size,i+=1 {
                void* element = self->get(i);
                u32 visiual = 0;
                
                ptr::set(cstr,32,49);
                ptr::cpy(cstr,"| Element: ",11);
                parse::uint::get(cstr+14,(u32)i);
                
                if self->elementsize==1 {
                    visiual = *((u8*)element);
                    cstr[18] = visiual;
                }elif self->elementsize==2 {
                    visiual = (u16)(*((u16*)element));
                    parse::uint::get(cstr+18,visiual);
                }elif self->elementsize==4 {
                    visiual = (u32)(*((u32*)element));
                    parse::uint::get(cstr+18,visiual);
                }else {
                    visiual = (u32)(*((u32*)element));
                    parse::uint::get(cstr+18,visiual);
                }
                
                ptr::cpy(cstr+48,"\n",2);
                io::print(cstr);
            }
            io::print("----------------------------------------------\n");
        }
    }
}



