import System;
import IO;

namespace test {
    i32 check(bool success,i8* name) {
        if success {
            return 0;
        }

        io::error("FAIL: ");
        io::error(name);
        io::error("\n");
        sys::exit(1);
        return 1;
    }
}
