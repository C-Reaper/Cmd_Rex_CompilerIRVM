#include "../src/RexLang.h"
#include "/home/codeleaded/System/Static/Library/IRVM_Comp.h"
//#include "/home/codeleaded/System/Static/Library/IRVM_Exe.h"

#include <stdio.h>
#include <string.h>

#define PATH_SRC        "./code/Main.rex"
#define PATH_IRVM       "./asm/Main.iralx"
#define PATH_OPT_IRVM   "./asm/Opt.iralx"
#define PATH_ASM        "./asm/Output.asm"
#define PATH_LINKER     "./build/linker.rsp"

int main(int argc,char** argv){
    char* arch = argc > 1 ? argv[1] : "x64";
    char* os = argc > 2 ? argv[2] : "Linux";
    char* path_src = argc > 3 ? argv[3] : PATH_SRC;
    
    if(argc > 4
        || (strcmp(arch,"x86") != 0 && strcmp(arch,"x64") != 0)
        || (strcmp(os,"Linux") != 0 && strcmp(os,"Win") != 0)){
        fprintf(stderr,"Usage: %s [x86|x64] [Linux|Win] [source.rex]\n",argv[0]);
        return 2;
    }
    
    CStr path_os = CStr_Format("./lib/%s/%s",arch,os);
    CStr path_generic = CStr_Format("./lib/%s/generic",arch);
    uint32_t arch_bytes = strcmp(arch,"x86") == 0 ? IRVM_ARCH_32 : IRVM_ARCH_64;
    RexLang ll = RexLang_New(IRVM_New(arch_bytes),path_os,path_generic,PATH_LINKER,path_src,PATH_IRVM);
    CStr_Free(&path_os);
    CStr_Free(&path_generic);

    RexLang_Build(&ll);
    RexLang_ExportLinker(&ll);
    RexLang_SaveIRVM(&ll);
    int status = ll.ev.error ? 1 : 0;
    
    if(!ll.ev.error){
        IRVM vm = ll.vm;
        ll.vm = IRVM_Null();

        //IRVM vm = IRVM_New();
        //IRVM_AddScript(&vm,PATH_IRVM);
        
        IRVM_Build_Split(&vm);
        
        if(!vm.error_state)
            IRVM_Build(&vm);

        if(vm.error_state)
            status = 1;

        if(!status){
            IRVM_Optimiser_Exe(&vm,0U,(
                IRVM_OPTIMISATION_AS    |
                IRVM_OPTIMISATION_SR    |
                IRVM_OPTIMISATION_CF    |
                IRVM_OPTIMISATION_CP    |
                IRVM_OPTIMISATION_CPP   |
                IRVM_OPTIMISATION_DCE   |
                IRVM_OPTIMISATION_UFE   |
                IRVM_OPTIMISATION_CSE   |
                IRVM_OPTIMISATION_BBS   |
                IRVM_OPTIMISATION_BS    |
                IRVM_OPTIMISATION_UCE   |
                IRVM_OPTIMISATION_COR   |
                IRVM_OPTIMISATION_INC   |
                IRVM_OPTIMISATION_M2R   |
                IRVM_OPTIMISATION_PR    |
                0
            ));
            if(vm.error_state)
                status = 1;
        }

        /*
        .l, .f
        brc und jmp übergang
        union, enum
        */
        
        //IRVM_PrintFnInfo(&vm);
        if(!status){
            IRVM_Save(&vm,PATH_OPT_IRVM);

            IRVM_Comp exe = IRVM_Comp_New(vm,PATH_ASM);
            IRVM_Comp_Build(&exe);
            if(!exe.state)
                IRVM_Comp_CreateOutput(&exe);

            if(exe.state) status = 1;
            IRVM_Comp_Free(&exe);
        }else{
            IRVM_Free(&vm);
        }
    }

    RexLang_Free(&ll);
    return status;
}
