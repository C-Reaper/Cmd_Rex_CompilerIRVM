
namespace cstr {
    asize len(i8* str){
        asize size = 0;
        while str[size] != 0 {
            size = size + 1;
        }
        return size;
    }
    void set(i8* ptr,i8 value,asize size){
        asize i = 0;
        while i<size {
            ptr[i] = value;
            i = i + 1;
        }
    }
    void cpy(i8* dst,i8* src,asize size){
        asize i = 0;
        while i<size {
            dst[i] = src[i];
            i = i + 1;
        }
    }
    void mov(i8* dst,i8* src,asize size){
        for asize i = 0,i<size,i+=1 {
            dst[i] = src[i];
            src[i] = 0;
        }
    }

    i8 cmp(i8* cstr1,i8* cstr2){
        asize size1 = cstr::len(cstr1);
        asize size2 = cstr::len(cstr2);
        
        if size1 != size2 {
            return false;
        }
        for asize i = 0,i<size1,i+=1 {
            if cstr1[i]!=cstr2[i] {
                return false;
            }
        }
        return true;
    }
    
    asize find(i8* cstr,i8 ch){
        asize size1 = cstr::len(cstr);
        
        for asize i = 0,i<size1,i+=1 {
            if cstr[i] == ch {
                return i;
            }
        }
        
        return size1;
    }
    asize findc(i8* src,i8* paddern){
        asize psize = cstr::len(paddern);
        asize ssize = cstr::len(src);

        for asize i = 0,i<ssize,i+=1 {
            i8 ch = src[i];
            for asize j = 0,j<psize,j+=1 {
                if ch==paddern[j] {
                    return i;
                }
            }
        }
        return ssize;
    }
    asize findnot(i8* src,i8* paddern){
        asize psize = cstr::len(paddern);
        asize ssize = cstr::len(src);

        for asize i = 0,i<ssize,i+=1 {
            i8 ch = src[i];
            
            for asize j = 0,j<psize,j+=1 {
                if ch==paddern[j] {
                    j = psize;
                }
                if j==psize-1 {
                    return i;
                }
            }
        }
        return ssize;
    }
}