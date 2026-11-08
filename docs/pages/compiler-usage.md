# Compiler usage

```apl
#include <stdio_h.apl>

start() {
  printf(ref "Hello from CPLC!\n");
  exit;
}
```

## In a few words

An explicit build command looks like this:

```bash
aplc                 \
  --arch x86_64      \
  --sys-type linux64 \
  --asm-format elf64 \
  --linker gcc       \
  --linker-no-pie    \
  --output hello     \
  hello.apl &&       \
./hello
```

> Hello from CPLC!

The shortest command is:

```bash
aplc hello.apl && ./a.out
```

> Hello from CPLC!

## Include paths

Use `-I <dir>` to add an include directory:

```bash
./builds/<platform>/aplc -I examples --output app main.apl
```

Quoted includes first search relative to the current file. System-style includes search the include directory passed by `-I`, then the standard library found by the compiler. The standard-library lookup checks `APL_INCLUDE_PATH`, adjacent package/install locations, the compiled-in install prefix, and finally a local `CCClib` directory.

```apl
#include "local_header.apl"
#include <library_header.apl>
```

Useful preprocessor-related flags:

```bash
-E
-DNAME=value
--print-stdlib-path
```

## Output modes

By default the compiler assembles and links an executable. These flags also write intermediate output files:

| Flag              | Output                | Note         |
|-------------------|-----------------------|--------------|
| `--emit-ast`      | `output.ast`          |              |
| `--emit-ir`       | `output.ir`           |              |
| `--emit-lir`      | `output.lir`          |              |
| `--emit-asm`      | `output.s`            |              |
| `--emit-symtable` | `output.<smt>.symtab` | var, fn, sec |
| `--emit-hir-cfg`  | `output.dot`          |              |
| `--emit-lir-cfg`  | `output.dot`          |              |

These emit flags write dumps in addition to the selected build mode.

Build modes:

| Flag | Behavior |
|---|---|
| `-E` | preprocess input and stop |
| `--CSA` | run Ady Static Analyzer |
| `-c`, `--compile-only` | build an object file and skip linking |
| no build-mode flag | assemble and link an executable |

## Optimization flags

Profiles:

| Flag | Current behavior |
|---|---|
| `-O0` | disables optimization flags |
| `-O1` | --- |
| `-O2` | enables LICM, constant propagation/folding, and peephole optimization |
| `-O3` | enables `-O2` plus copy propagation, tail recursion elimination, and function inlining |

Individual flags:

```bash
--tre      / --no-tre
--unroll   / --no-unroll
--finline  / --no-finline
--licm     / --no-licm
--constant / --no-constant
--copyprop / --no-copyprop
--peephole / --no-peephole
```

## Target and section options

Common target options:

```bash
--arch x86_64
--sys-type linux64
--asm-compiler nasm
--asm-format elf64
--linker gcc
--linker-mode c
--entry-name _main
--full-bytness 8
--half-bytness 4
--quart-bytness 2
--eight-bytness 1
```

Section names can also be configured:

```bash
--ro-section .rodata
--glob-section .data
--code-section .text
```

Linker-related switches:

```bash
--linker-pie / --linker-no-pie
--linker-m32 / --linker-no-m32
-L<dir> / -L <dir>
-l<name> / -l <name>
-Wl,<arg>
-Xlinker <arg> / --linker-arg <arg>
```

## Analysis flags

The compiler has optional static analysis passes:

```bash
--ast-analysis
--ir-analysis
--CSA
```

AST analysis checks source-level semantic issues. IR analysis runs after HIR and CFG construction and can report lower-level problems such as suspicious control flow and invalid memory patterns. `--CSA` enables both analysis passes and stops before code generation.
