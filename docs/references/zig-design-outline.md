## Compiler Architecture & Performance

**Self-Hosted Backends (Moving Away from LLVM)**

- x86_64 backend is now default in Debug mode, delivering **70% faster compilation** (275ms vs 918ms for hello world)[1]
- Achieves **65% fewer CPU cycles** and **86% fewer cache misses** compared to LLVM backend[1]
- Zig compiler itself builds in **20 seconds vs 75 seconds** with self-hosted backend[1]
- Incremental compilation support designed from the ground up for near-instant rebuilds[2]
- Work-in-progress aarch64 backend passes 84% of behavior tests and aims for better codegen than LLVM[2]

**Compilation Model**

- All Zig code lives in **one compilation unit**, optimized together[3]
- Robust caching system using `.d` files eliminates duplicate work[3]
- Advanced CPU features enabled by default unless cross-compiling[3]

## Language Simplicity

**Minimal Syntax**

- Entire syntax specified in **580-line PEG grammar**[3]
- No preprocessor, no macros, no hidden control flow[4][3]
- No operator overloading, no exceptions, no properties masquerading as fields[3]

**No Hidden Behavior**

- If code doesn't look like it calls a function, **it doesn't**[3]
- No hidden memory allocations - all allocations explicit[4]
- No garbage collection - manual memory management with explicit allocators[5][6]

**Single Obvious Way**

- Only one way to do things - reduces cognitive load[4]
- Favor reading code over writing code[4]

## Compile-Time Execution (comptime)

**Unrestricted Runtime Code at Compile Time**

- Execute arbitrary Zig code during compilation using `comptime` keyword[7][8]
- No host architecture leakage - comptime observes target architecture, not compilation host[7]
- Enables generics, conditional compilation, type reflection without special syntax[8]

**comptime Memory Model**

- comptime memory never freed - infinite "stack" available[9]
- No allocator needed for comptime operations[9]
- Results baked directly into binary[8]

**Type System Integration**

- Types are first-class values known at comptime[3]
- Generic data structures via functions returning `type`[3]
- Built-in reflection through `@typeInfo`[3]

## Memory Management

**Explicit Allocator Pattern**

- No global allocator - allocators passed as function parameters[6][4]
- Standard library accepts allocator parameter, works in freestanding environments[3]
- Multiple allocator strategies: page_allocator, arena, fixed buffer, etc.[6]

**Zero-Cost Abstractions**

- Manual control without runtime overhead[5]
- `defer` and `errdefer` for deterministic cleanup[3]
- No hidden performance costs from GC pauses[5]

**Data-Oriented Design**

- Untagged unions with separate tag arrays reduce cache pressure by **35%**[4]
- Rust can't do this safely - Zig adds safety checks on untagged unions[4]
- Less memory touched = less CPU pressure[4]

## Error Handling

**Explicit Error Values**

- Errors are values, not exceptions - **no hidden control flow**[10][3]
- Error unions (`!T`) represent fallible operations[11][10]
- Compiler enforces handling all errors - cannot be ignored[12][10]

**Zero-Cost at Runtime**

- No stack unwinding overhead[10]
- Error return traces separate from stack traces[3]
- `try` keyword shortcut for `catch |err| return err`[3]

**Compile-Time Error Checking**

- All possible errors must be handled via `try`, `catch`, or `switch`[10]
- Inferred error sets reduce boilerplate[13]

## Safety & Performance Trade-offs

**Four Build Modes**

- **Debug**: Runtime safety checks, no optimizations[3]
- **ReleaseSafe**: Optimizations + runtime safety[3]
- **ReleaseFast**: Maximum performance, minimal safety[3]
- **ReleaseSmall**: Optimize for binary size[3]
- Mix modes **down to scope granularity** using `@setRuntimeSafety`[3]

**Carefully Chosen Illegal Behavior**

- Both signed and unsigned integer overflow are illegal (C only checks signed)[3]
- Wrapping operators (`+%`, `-%`) and saturating operators (`+|`, `-|`) for intentional overflow[14]
- Arbitrary bit-width integers up to 65535 bits[14]

**Stack Traces Everywhere**

- Work on all Tier 1 targets, even freestanding (no OS)[3]
- Can capture and dump traces at any point[3]

## C Integration

**Seamless C Interop**

- `@cImport` directly imports C types, functions, variables, macros[3]
- Translates inline C functions to Zig[3]
- No FFI/bindings layer needed[3]

**Zig as C Compiler**

- Drop-in replacement for C compiler with `zig cc`[3]
- Ships with libc for **40+ platforms** - no system files needed[3]
- Cross-compile C code to any target instantly[1][3]
- Faster C compilation than traditional C compilers[3]

## Cross-Compilation

**First-Class Cross-Compilation**

- Build for any Tier 3+ target from any host[3]
- No cross-toolchain installation required[3]
- Ships with musl, glibc headers for all targets (22 MiB total)[3]
- Stub library generation for FreeBSD/NetBSD libc[1]

**Universal Build Artifacts**

- Same binary works across targets via `-target` flag[3]
- Integrated QEMU/Wine/Rosetta support for testing cross-compiled binaries[3]

## Build System

**Declarative User-Configurable System**

- Build scripts written in Zig (build.zig), not external DSL[3]
- Replaces make, cmake, autotools[3]
- Package manager integration (work in progress)[3]
- Incremental compilation support via `--watch` flag[3]

**Integrated Testing**

- Built-in test runner with `zig build test`[3]
- Test allocator detects memory leaks automatically[4]

## Performance Optimizations

**Faster Than C**

- Better optimizations due to unified compilation unit[3]
- SIMD vector types exposed directly for portable vectorization[3]
- Standard library provides optimized data structures (HashMap, ArrayList)[3]
- Reduced cache pressure through careful memory layout[4]

**Compiler Performance**

- Self-hosted backend **5x faster** than LLVM for debug builds[2]
- Parallel code generation in progress[1]
- Compilation speed is **key design goal**[2]

## Language Philosophy (Zen of Zig)

- Communicate intent precisely[4]
- Edge cases matter[4]
- Only one obvious way to do things[4]
- **Compile errors > runtime crashes > bugs**[4]
- Avoid local maximums - willing to break things for better design[4]
- Reduce what must be remembered[4]
- Memory is a resource[4]

This design creates a language that is **simple** (minimal syntax, explicit behavior), **intuitive** (no hidden control flow, obvious semantics), and **faster** (self-hosted backends, cache-friendly design, zero-cost abstractions, unified compilation).[2][1][4][3]
