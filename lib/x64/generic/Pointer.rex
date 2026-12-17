namespace ptr {
    void set(void* ptr,u8 value,asize size){
        u64* words = (u64*)ptr;
        u8* bytes = (u8*)ptr;
        u64 word_count = size / 8;
        u64 rest = size % 8;

        u64 pattern = value;
        pattern += pattern << 8;
        pattern += pattern << 16;
        pattern += pattern << 32;

        for u64 i = 0,i<word_count,i+=1 {
            words[i] = pattern;
        }
        for u64 i = 0,i<rest,i+=1 {
            bytes[word_count * 8 + i] = value;
        }
    }

    void cpy(void* dst,void* src,asize size){
        u64* destination_words = (u64*)dst;
        u64* source_words = (u64*)src;
        u8* destination_bytes = (u8*)dst;
        u8* source_bytes = (u8*)src;

        u64 word_count = size / 8;
        u64 rest = size % 8;

        for u64 i = 0,i<word_count,i+=1 {
            destination_words[i] = source_words[i];
        }
        for u64 i = 0,i<rest,i+=1 {
            destination_bytes[word_count * 8 + i] = source_bytes[word_count * 8 + i];
        }
    }


    void mov(void* dst,void* src,asize size){
        u64* destination_words = (u64*)dst;
        u64* source_words = (u64*)src;
        u8* destination_bytes = (u8*)dst;
        u8* source_bytes = (u8*)src;
        u64 word_count = size / 8;
        u64 rest = size % 8;
        asize destination_addr = (asize)dst;
        asize source_addr = (asize)src;

        if destination_addr > source_addr && destination_addr - source_addr < size {
            u64 i = rest;
            while i > 0 {
                i -= 1;
                destination_bytes[word_count * 8 + i] = source_bytes[word_count * 8 + i];
            }
            i = word_count;
            while i > 0 {
                i -= 1;
                destination_words[i] = source_words[i];
            }
        } else {
            for u64 i = 0,i<word_count,i+=1 {
                destination_words[i] = source_words[i];
            }
            for u64 i = 0,i<rest,i+=1 {
                destination_bytes[word_count * 8 + i] = source_bytes[word_count * 8 + i];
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
