# Rex Compiler / IRVM

This project contains a compiler for the Rex language and an IRVM-based
executable backend. The compiler loads Rex source files and platform libraries,
translates them to IRVM instructions, optimizes the resulting program, emits
NASM assembly, and links the program for the selected architecture and
operating system.

## Compiler workflow

The compiler executable is built from `src/Main.c`. Its command-line interface
is:

```text
build/Main [x86|x64] [Linux|Win] [source.rex]
```

Defaults are `x64`, `Linux`, and `./code/Main.rex`. For each compilation the
compiler:

1. Loads libraries from `lib/<architecture>/<OS>/` and
   `lib/<architecture>/generic/`.
2. Compiles the requested `.rex` source and its imports.
3. Writes the IRVM output and optimization artifacts under `asm/`.
4. Collects `pragma link` entries into `build/linker.rsp`.
5. Emits `asm/Output.asm`, which the Makefile assembles and links.

For example, build the compiler and compile the Window example for Linux x64:

```bash
make -f Makefile.linux all
make -f Makefile.linux comp_64_Linux REX_SOURCE=./example/Window.rex
```

`REX_SOURCE` is optional; when omitted, the compiler uses `./code/Main.rex`.

## Project layout

```text
src/                         Compiler and IRVM integration
code/                        Default Rex program
lib/<architecture>/generic/  Architecture-specific common Rex libraries
lib/<architecture>/<OS>/     Platform Rex libraries and linker directives
linker/<architecture>/<OS>/  Platform assembly and C linker sources
  STD/                       Entry point and system-call adapters
  <library>/                 Platform-specific library sources, e.g. Window/
asm/                         Generated IRVM and NASM assembly
example/                     Example Rex programs
```

Linker sources are discovered recursively by the Makefiles. Add a library's
`.asm`, `.c`, and local include files beneath its platform directory. Add the
corresponding `pragma link` entries to its Rex linker module and list any
external system libraries there as well. Assembly objects are written directly
to `build/<filename>.o`; C objects use `build/<filename>.c.o`. The build
directory stays flat for every target, so source basenames must be unique
within a platform's linker sources.

The Window bridge is currently implemented for x64 Linux and x64 Windows.
The `STD` runtime sources are present for both x86 and x64 on Linux and
Windows.

## Build targets

`Makefile.linux` builds the compiler and supports these executable targets:

```bash
make -f Makefile.linux all
make -f Makefile.linux comp_86_Linux
make -f Makefile.linux comp_64_Linux
make -f Makefile.linux comp_86_Win
make -f Makefile.linux comp_64_Win
make -f Makefile.linux clean
```

The Windows targets in `Makefile.linux` cross-compile and use Wine to run the
result. `Makefile.windows` provides the native x64 Windows target:

```bash
make -f Makefile.windows all
make -f Makefile.windows comp_64_Win
make -f Makefile.windows clean
```

`Makefile.wine` cross-compiles x64 Windows executables on Linux and runs them
with Wine:

```bash
make -f Makefile.wine all
make -f Makefile.wine comp_64_Win
make -f Makefile.wine clean
```

Switching target platforms reuses the flat object names in `build/`; each
target recompiles its linker objects before linking. Use `clean` to remove
build outputs.

## Requirements

- GNU Make and NASM.
- GCC for the compiler and Linux targets.
- MinGW-w64 for Windows cross-compilation; Wine is needed to run cross-built
  Windows outputs from Linux.
- 32-bit GCC/MinGW toolchain support for x86 targets.
- The project's external `System/Static/Library` headers, including the IRVM
  compiler integration used by `src/Main.c`. Set `ALXWINDOW_INCLUDE` if the
  AlxWindow headers are installed in a different location.
