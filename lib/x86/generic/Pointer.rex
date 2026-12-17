namespace ptr {
    void set(void* ptr,u8 value,asize size){
        u32* words = (u32*)ptr;
        u8* bytes = (u8*)ptr;
        u32 word_count = size / 4;
        u32 rest = size % 4;

        u32 pattern = (u32)value & 0xFF;
        pattern += pattern << 8;
        pattern += pattern << 16;

        for u32 i = 0,i<word_count,i+=1 {
            words[i] = pattern;
        }
        for u32 i = 0,i<rest,i+=1 {
            bytes[word_count * 4 + i] = value;
        }
    }

    void cpy(void* dst,void* src,asize size){
        u32* destination_words = (u32*)dst;
        u32* source_words = (u32*)src;
        u8* destination_bytes = (u8*)dst;
        u8* source_bytes = (u8*)src;
        u32 word_count = size / 4;
        u32 rest = size % 4;

        for u32 i = 0,i<word_count,i+=1 {
            destination_words[i] = source_words[i];
        }
        for u32 i = 0,i<rest,i+=1 {
            destination_bytes[word_count * 4 + i] = source_bytes[word_count * 4 + i];
        }
    }

    void mov(void* dst,void* src,asize size){
        u32* destination_words = (u32*)dst;
        u32* source_words = (u32*)src;
        u8* destination_bytes = (u8*)dst;
        u8* source_bytes = (u8*)src;
        u32 word_count = size / 4;
        u32 rest = size % 4;
        asize destination_addr = (asize)dst;
        asize source_addr = (asize)src;

        if destination_addr > source_addr && destination_addr - source_addr < size {
            u32 i = rest;
            while i > 0 {
                i -= 1;
                destination_bytes[word_count * 4 + i] = source_bytes[word_count * 4 + i];
            }
            i = word_count;
            while i > 0 {
                i -= 1;
                destination_words[i] = source_words[i];
            }
        } else {
            for u32 i = 0,i<word_count,i+=1 {
                destination_words[i] = source_words[i];
            }
            for u32 i = 0,i<rest,i+=1 {
                destination_bytes[word_count * 4 + i] = source_bytes[word_count * 4 + i];
            }
        }
    }

    void shl(void* ptr,asize count,asize size){
        ptr::mov((u8*)ptr-count,ptr,size);
    }

    void shr(void* ptr,asize count,asize size){
        ptr::mov((u8*)ptr+count,ptr,size);
    }
}
