pragma link "./build/Parg.o";

namespace parg {
    extern asize argc();
    extern i8** argv();
    extern i8** argenv();
}
