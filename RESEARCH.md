# ICE Language Design Research

**Date:** 2025-10-21  
**Status:** Pre-alpha design phase  
**Goal:** Design a modern hardware description language for IC register maps and evaluation

---

## Executive Summary

ICE aims to be a Zig-inspired hardware description language that is:
- **Simpler** than SystemRDL (300-line grammar vs 3000+)
- **More explicit** than IP-XACT (code vs XML)
- **Better tooled** than existing solutions (LSP, tree-sitter, WASM)
- **Documentation-first** (generate datasheets from source)

**Key insight:** Hardware description is fundamentally different from programming - it's about describing static structure and generating documentation, not runtime execution.

---

## Problem Statement

### Current State (v0.1.0)

**Issues identified:**
1. **Syntax inconsistency** - Spec shows different syntax than examples
2. **YAML limitations** - Indentation-sensitive, poor error recovery
3. **Incomplete features** - Templates not implemented, protocols basic
4. **Unclear scope** - Three-layer architecture (protocols/templates/devices) adds complexity
5. **No tooling** - No LSP, no incremental parsing, no IDE support

### Existing Solutions Analysis

#### SystemRDL 2.0
- **Pros:** Industry standard, comprehensive, well-specified
- **Cons:** Complex grammar (3000+ lines), steep learning curve, limited tooling
- **Grammar complexity:** Verilog-style with extensive features

#### IP-XACT (IEEE 1685-2022)
- **Pros:** Extremely comprehensive, tool ecosystem, formal standard
- **Cons:** Verbose XML, difficult to hand-write, complex schemas (9 document types)
- **Use case:** Large-scale SoC integration, not hand-written

#### CMSIS-SVD
- **Pros:** Simple XML, ARM ecosystem
- **Cons:** Limited to ARM, basic features only, still XML

---

## Design Philosophy

### Zig Principles Applied to Hardware Description

#### 1. **Communication Intent Precisely**
- No hidden relationships or magic behavior
- Explicit structure matches hardware reality
- Type-safe references between components

```ice
// Explicit: bit ranges, types, values all clear
register CONFIG @ 0x01: u8 {
    MODE[7:6]: enum(u2) { sleep = 0, active = 1 },
}
```

#### 2. **Only One Obvious Way**
- Single syntax for each concept
- No syntactic alternatives that mean the same thing
- Reduce cognitive load

#### 3. **Favor Reading Over Writing**
- Hardware descriptions are read 100x more than written
- Optimize for parsing speed and clarity
- Verbose but explicit > terse but ambiguous

#### 4. **Compile Errors > Runtime Crashes > Bugs**
- ICE equivalent: Parse errors > Tool failures > Wrong documentation
- Validate everything at compile time:
  - Bit field overlap detection
  - Address collision checking
  - Type mismatches in sequences
  - Reference validity

#### 5. **No Hidden Allocations**
- ICE equivalent: No hidden imports, no implicit inheritance
- All dependencies explicit via `import` statements
- No magic protocol resolution

#### 6. **Minimal Syntax**
- Zig: 580-line PEG grammar
- ICE goal: ~300-line grammar (simpler domain)
- Core constructs: device, protocol, register, sequence, import

---

## Core Design Decisions

### 1. Static vs Dynamic Split

**95% Static, 5% Dynamic (Zig-style)**

#### Static (Compile-Time Known)
- Register map structure
- Bit field definitions
- Access permissions
- Address layout
- Protocol definitions

#### Dynamic (Runtime Parameters)
- Device address (I2C/SPI chip select)
- Clock speeds
- Enabled features
- Sequence parameter values

**Rationale:** Hardware is fundamentally static at synthesis time, but configuration needs runtime flexibility.

### 2. Intermediate Representation (IR)

**Two-stage compilation model:**

```
┌──────────┐
│ .ice src │  Human-written (optimized for reading/writing)
└─────┬────┘
      │ ice compile
      ▼
┌──────────┐
│ .ice.json│  Machine-readable IR (optimized for tools)
└─────┬────┘
      │
      ├──► ice-codegen-c    → .h files
      ├──► ice-codegen-rust → .rs files
      ├──► ice-codegen-py   → .py files
      ├──► ice-lsp          → LSP server
      └──► ice-docs         → HTML/PDF docs
```

**IR Format:**
- **v1:** JSON (universal, debuggable, human-readable)
- **v2:** CBOR (binary JSON, compact, same structure)

**IR Advantages:**
- Validated (all references resolved)
- Flat (imports inlined)
- Typed (explicit types everywhere)
- Cacheable (unchanged IR = skip recompile)
- Tool-friendly (standard format)

### 3. Syntax Design

**Zig-inspired with hardware semantics:**

#### Type System
- Explicit bit widths: `u8`, `u16`, `u24`, `i16` (hardware is precise)
- Boolean type: `bool` (single bit)
- Enums with explicit width: `enum(u2) { a = 0, b = 1 }`
- No implicit conversions

#### Bit Notation
- Verilog-style bit slices: `[7:6]` (range) or `[0]` (single bit)
- MSB:LSB ordering (hardware convention)

#### Syntax Patterns
- Dot notation for enums: `.ro`, `.rw`, `.fast` (Zig-style)
- @ for addresses: `@ 0x01` (explicit memory location)
- @ for numeric identifiers: `@"9bit"` (Zig-style escaping)
- Struct-like blocks: `{ }` (familiar to C/Rust/Zig developers)

### 4. Documentation-First Design

**Key insight:** Hardware descriptions ARE documentation

- Every element requires `desc:` field
- Multi-line string support for detailed descriptions
- Datasheet URL references built-in
- Automatic documentation generation from source
- Rich metadata (vendor, part number, revision)

### 5. Structure Follows Hardware

**No artificial abstractions - mirror physical reality:**

```
device           Physical chip/IC
  ├─ interface   Communication buses (I2C, SPI, JESD204B)
  ├─ registers   Memory-mapped registers
  │   └─ fields  Bit fields within registers
  ├─ sequences   Initialization and operation procedures
  └─ power       Power domains and requirements
```

---

## Minimal Grammar Design

### Core Constructs (5 total)

1. **`device`** - Device definition
2. **`protocol`** - Protocol specification
3. **`register`** - Register declaration (within device)
4. **`sequence`** - Operation sequence
5. **`import`** - File dependency

### Grammar Complexity Target

- **~300 production rules** (estimated)
- **PEG (Parsing Expression Grammar)** - unambiguous, no conflicts
- **Context-free** - easy to parse incrementally
- **Line-recoverable** - parser can restart from any line

### Example Production Rules

```peg
File ← (Import / Device / Protocol)+

Import ← 'import' ImportPath

Device ← 'device' Identifier '{' DeviceBody '}'

DeviceBody ← (Metadata / Interface / Registers / Sequence / Power)*

Register ← Identifier '@' Address ':' Type '{' RegisterBody '}'

Field ← Identifier '[' BitRange ']' ':' Type FieldBody?

Type ← IntType / BoolType / EnumType

IntType ← ('u' / 'i') Digits

EnumType ← 'enum' '(' IntType ')' '{' EnumValue+ '}'
```

---

## Line-by-Line Parsing (Zig-Inspired)

### Incremental Parsing Strategy

**Goal:** Parser can start from any line and recover from errors

**Recovery points:**
- Top level: `device`, `protocol`, `import`
- Device body: property assignments, `registers`, `sequences`
- Register block: register declarations
- Register body: field declarations, properties
- Field body: enum values, properties

**Example:**

```ice
device tmp102 {              // Line 1: Device start
    vendor: "TI",            // Line 2: Property (recoverable)
    SYNTAX ERROR!!!          // Line 3: ERROR - skip line
    registers {              // Line 4: RECOVER - valid device keyword
        CONFIG @ 0x01: u8 {  // Line 5: Continue parsing normally
            MODE[7:6]: u2,
        }
    }
}
```

**LSP Benefits:**
- Fast incremental updates (only reparse changed blocks)
- Error recovery (don't break entire file on one error)
- Responsive autocomplete (parse partial expressions)

---

## Complete Syntax Example

```ice
// File: devices/tmp102.ice
import ice:std/protocols/i2c

device tmp102 {
    // Metadata (flat key-value pairs)
    vendor: "Texas Instruments",
    part: "TMP102",
    family: "Temperature Sensors",
    datasheet: "https://ti.com/lit/ds/sbos397.pdf",
    
    desc: """
    Digital temperature sensor with I2C interface.
    Resolution: 12-bit (0.0625°C)
    Range: -40°C to +125°C
    """,
    
    // Interface (protocol instance)
    interface control: i2c {
        desc: "I2C control interface",
        address: 0x48,
        modes: [.standard, .fast],
        speed_max: 400kHz,
    }
    
    // Register bank
    registers {
        TEMP @ 0x00: u16 {
            access: .ro,
            reset: 0x0000,
            desc: "Temperature register",
            
            TEMP_DATA[15:4]: i12 {
                scale: 0.0625,
                unit: "celsius",
            },
            RESERVED[3:0]: u4,
        }
        
        CONFIG @ 0x01: u8 {
            access: .rw,
            reset: 0x60,
            desc: "Configuration register",
            
            CONVERSION_RATE[7:6]: enum(u2) {
                hz_0_25 = 0,
                hz_1 = 1,
                hz_4 = 2,
                hz_8 = 3,
            },
            
            SHUTDOWN[0]: bool {
                desc: "Shutdown mode enable",
            },
            
            RESERVED[5:1]: u5,
        }
    }
    
    // Operation sequences
    sequence initialize {
        desc: "Power-on initialization",
        
        const id = read(.TEMP);
        expect(id != 0x0000, "Device not responding");
        
        write(.CONFIG, 0x60);
        delay(10ms);
    }
    
    sequence read_temperature -> i16 {
        desc: "Read temperature value",
        
        const raw = read(.TEMP);
        return (raw >> 4) as i12;
    }
    
    // Power management
    power {
        domains {
            VDD {
                voltage: 3.3V,
                range: [1.4V, 3.6V],
                typical_current: 10uA,
            }
        }
    }
}
```

---

## IR Schema Design

### JSON IR Structure (v1)

```json
{
  "ice_version": "0.2.0",
  "ir_version": "1",
  "source_file": "devices/tmp102.ice",
  "device": {
    "metadata": {
      "vendor": "Texas Instruments",
      "part_number": "TMP102",
      "family": "Temperature Sensors",
      "datasheet_url": "https://ti.com/lit/ds/sbos397.pdf",
      "description": "Digital temperature sensor..."
    },
    "interfaces": [{
      "id": "control",
      "protocol": "i2c",
      "description": "I2C control interface",
      "config": {
        "address": 72,
        "modes": ["standard", "fast"],
        "speed_max_hz": 400000
      }
    }],
    "registers": [{
      "name": "CONFIG",
      "address": 1,
      "width": 8,
      "access": "rw",
      "reset": 96,
      "description": "Configuration register",
      "fields": [{
        "name": "CONVERSION_RATE",
        "bits": {"start": 7, "end": 6},
        "width": 2,
        "type": "enum",
        "values": [
          {"name": "hz_0_25", "value": 0},
          {"name": "hz_1", "value": 1},
          {"name": "hz_4", "value": 2},
          {"name": "hz_8", "value": 3}
        ]
      }]
    }],
    "sequences": [{
      "name": "initialize",
      "description": "Power-on initialization",
      "steps": [
        {"type": "read", "register": "TEMP", "var": "id"},
        {"type": "expect", "condition": "id != 0x0000"},
        {"type": "write", "register": "CONFIG", "value": 96},
        {"type": "delay", "duration_ms": 10}
      ]
    }]
  }
}
```

### IR Design Goals

1. **Validated** - All references resolved at compile time
2. **Flat** - No nested imports, everything inlined
3. **Typed** - Explicit types for all values
4. **Complete** - All information needed for code generation
5. **Standard** - JSON Schema for validation

---

## Compilation Phases

### Phase 1: Tokenization
- **Input:** `.ice` source file
- **Output:** Token stream with source locations
- **Features:** Line-by-line, incremental, error recovery

### Phase 2: Parsing
- **Input:** Token stream
- **Output:** Abstract Syntax Tree (AST)
- **Features:** Recoverable errors, partial parsing for LSP

### Phase 3: Semantic Analysis
- **Input:** AST
- **Output:** Validated AST with resolved references
- **Checks:**
  - Type checking
  - Bit field overlap detection
  - Address collision detection
  - Reference validity (sequences → registers)
  - Import resolution

### Phase 4: IR Generation
- **Input:** Validated AST
- **Output:** JSON IR file
- **Features:** Flattened, resolved, optimized for tools

### Phase 5: Code Generation (External Tools)
- **Input:** JSON IR
- **Output:** Target code (C, Rust, Python, docs)
- **Tools:** `ice-codegen-*` (separate binaries)

---

## Advantages Over Alternatives

### vs SystemRDL

| Feature | SystemRDL | ICE |
|---------|-----------|-----|
| Grammar complexity | 3000+ lines | ~300 lines |
| Syntax style | Verilog-like | Zig-inspired (modern) |
| Incremental parsing | No | Yes (line-by-line) |
| LSP support | Limited | First-class |
| Documentation | External tools | Built-in, first-class |
| Learning curve | Steep | Gentle (familiar to Rust/Zig devs) |
| Error recovery | Poor | Excellent |
| IR format | Custom | JSON (universal) |

### vs IP-XACT

| Feature | IP-XACT | ICE |
|---------|---------|-----|
| Format | XML | Custom DSL |
| Hand-writeable | No (tool-generated) | Yes (optimized for humans) |
| Complexity | 9 document types | 1 file type |
| Schema | Complex XSD | Simple JSON Schema |
| Tooling | Heavy (TGI API) | Lightweight (JSON IR) |
| Use case | Large SoC integration | Device-level description |

### vs YAML (Current ICE v0.1.0)

| Feature | YAML | DSL |
|---------|------|-----|
| Indentation-sensitive | Yes (fragile) | No (explicit blocks) |
| Error recovery | Poor | Excellent |
| Type safety | Weak (strings) | Strong (explicit types) |
| Syntax clarity | Ambiguous | Explicit |
| Parser complexity | High | Low |
| LSP support | Difficult | Easy |

---

## Adoption Strategy

### Target Users

1. **Hardware engineers** - Familiar with Verilog/SystemVerilog
2. **Firmware engineers** - Write code against registers
3. **Tool developers** - Build automation on top of ICE
4. **Documentation writers** - Generate datasheets

### Migration Path

**From SystemRDL:**
- Provide `systemrdl2ice` converter
- Show side-by-side syntax comparison
- Highlight reduced complexity

**From IP-XACT:**
- Provide `ipxact2ice` converter
- Focus on hand-writeable advantage
- Show simplified workflow

**From YAML (v0.1.0):**
- Provide `ice-migrate` tool
- Auto-convert existing `.ice` files
- Clear upgrade guide

### Killer Features

1. **LSP support out-of-box** - Autocomplete, jump-to-definition, hover docs
2. **Instant documentation** - `ice docs device.ice` → HTML/PDF
3. **Fast compilation** - Incremental, cached, < 100ms for typical devices
4. **WASM playground** - Try ICE in browser (no install)
5. **Tree-sitter grammar** - Syntax highlighting in all editors
6. **Simple integration** - JSON IR consumed by any language

---

## Next Steps

### Immediate (v0.2.0 Design)

1. **Define formal grammar** (PEG specification)
2. **Write grammar tests** (example files that must parse)
3. **Design IR schema** (JSON Schema v1)
4. **Write syntax examples** (rewrite existing examples)
5. **Document design rationale** (this file + spec update)

### Short-term (v0.2.0 Implementation)

6. **Implement tokenizer** (Rust, line-by-line)
7. **Implement parser** (PEG-based, error recovery)
8. **Implement semantic analyzer** (type checking, validation)
9. **Implement IR generator** (AST → JSON)
10. **Write test suite** (parser, validator, IR)

### Medium-term (v0.3.0 Tooling)

11. **Build ice-lsp** (LSP server using IR)
12. **Write tree-sitter grammar** (editor support)
13. **Build ice-codegen-c** (IR → C headers)
14. **Build ice-docs** (IR → HTML docs)
15. **Create WASM playground** (web demo)

### Long-term (v1.0 Ecosystem)

16. **Migrate to CBOR IR** (binary format)
17. **Build standard library** (common protocols)
18. **Create package registry** (device library)
19. **Write comprehensive docs** (tutorials, guides)
20. **Community building** (examples, tutorials, blog posts)

---

## Open Questions

### Language Design

1. **Template system needed?** Current three-layer (protocols/templates/devices) - simplify to two?
2. **Sequence language completeness?** How much control flow (if/while/for)?
3. **Units system?** Built-in (10ms, 400kHz) or just integers with annotations?
4. **Physical units?** Support conversions (celsius ↔ fahrenheit)?

### Implementation

5. **Parser generator or hand-written?** PEG tool (pest) vs manual recursive descent?
6. **Error message quality?** Rust-style diagnostics with source snippets?
7. **Incremental compilation granularity?** File-level or finer?

### Tooling

8. **Package manager scope?** Just ICE files or also generated code?
9. **REPL needed?** Interactive device exploration?
10. **Debugger integration?** Link to hardware debuggers (J-Link, OpenOCD)?

---

## Design Rationale Summary

### Why Custom DSL?

**Not YAML:**
- Indentation-sensitive (fragile)
- Poor error recovery
- Weak type system
- Ambiguous syntax

**Not SystemRDL:**
- Too complex (3000+ line grammar)
- Steep learning curve
- Limited modern tooling

**Not IP-XACT:**
- XML (not hand-writeable)
- Tool-generated only
- Overly comprehensive (9 document types)

**Custom DSL wins:**
- Optimized for use case (hardware description)
- Simple grammar (~300 lines)
- Modern tooling (LSP, tree-sitter, WASM)
- Human-friendly (Zig-inspired syntax)
- Tool-friendly (JSON IR)

### Why Zig-Inspired?

1. **Proven philosophy** - Simple, explicit, fast
2. **Modern developer appeal** - Familiar to Rust/Zig community
3. **Excellent tooling** - LSP, incremental parsing patterns
4. **Clear syntax** - No ambiguity, easy to parse
5. **First-principles design** - Question everything, optimize for domain

---

## References

### Internal Documents
- `spec/SPECIFICATION.md` - Current v0.1.0 spec (YAML-based)
- `docs/references/systemrdl-spec-outline.md` - SystemRDL 2.0 analysis
- `docs/references/ieee-1685-2022-ip-xact-specification-outline.md` - IP-XACT analysis
- `docs/references/zig-design-outline.md` - Zig design principles

### External Resources
- [SystemRDL 2.0 Specification](https://www.accellera.org/downloads/standards/systemrdl) - Industry standard
- [IEEE 1685-2022 IP-XACT](https://standards.ieee.org/standard/1685-2022.html) - Comprehensive IP packaging
- [Zig Language](https://ziglang.org) - Design inspiration
- [CMSIS-SVD](https://arm-software.github.io/CMSIS_5/SVD/html/index.html) - ARM register descriptions

---

**Document Status:** Living document  
**Last Updated:** 2025-10-21  
**Author:** thuvasooriya
