pragma link "./build/Program.o";
pragma link "./build/Entry.o";

import IO;
import "Support.rex";
import "MemoryPointer.rex";
import "Containers.rex";
import "Text.rex";
import "Streams.rex";
import "MathSystem.rex";

global i32 main() {
    memory_tests::run();
    container_tests::run();
    text_tests::run();
    math_system_tests::run();
    stream_tests::run();

    io::print("LIBRARY TESTS PASSED\n");
    return 0;
}
