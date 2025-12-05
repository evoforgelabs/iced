# ICE Language Specification v0.2.0

**Version:** v0.2.0-alpha  
**Status:** FUTURE DESIGN - NOT IMPLEMENTED  
**Last Updated:** 2025-10-21

---

> **This document describes a FUTURE version of ICED that is NOT yet implemented.**
> 
> For the current implementation used by evoforge, see [SPECIFICATION.md](SPECIFICATION.md) (v1.0.0).
> 
> This v0.2.0 spec explores a Zig-inspired DSL syntax to potentially replace YAML in a future major version.

---

## Table of Contents

1. [Introduction](#introduction)
2. [Vision & Scope](#vision--scope)
3. [Component Taxonomy](#component-taxonomy)
4. [Two-Level Architecture](#two-level-architecture)
5. [Feature Matrix](#feature-matrix)
6. [Phased Implementation](#phased-implementation)
7. [Syntax Overview](#syntax-overview)
8. [Language Design](#language-design)
9. [IR Format](#ir-format)
10. [Future Directions](#future-directions)

---

## Introduction

ICE (Integrated Circuit Encoding) is a hardware description language for describing ALL electronic components in a structured, machine-readable format. Unlike existing solutions that focus solely on digital register maps (IP-XACT, SystemRDL) or analog simulation (SPICE), ICE aims to provide a unified format for describing components from simple passives to complex SoCs.

### Design Goals

1. **Universal** - Describe digital, mixed-signal, analog, and passive components
2. **Simple** - Human-writeable, not XML hell
3. **Structured** - Machine-readable for tooling
4. **Extensible** - Two-level architecture allows optional behavioral models
5. **First-principles** - Designed for future growth and multiple output formats

### The Vision

**Holy grail:** Describe ALL analog and digital components accurately in a structured format, then communicate with multiple intermediate representations based on use case.

```
ICE Source (Universal Description)
        ↓
   [ICE Compiler]
        ↓
    ┌───┴───┐
    ↓       ↓
C/Rust    Docs    SPICE    IP-XACT    SystemRDL    BOM
Code      Gen     Netlist  Export     Export       Gen
```

---

## Vision & Scope

### What ICE Does (and Doesn't Do)

**ICE IS:**
- A structured description format for component specifications
- A code generation target (C headers, Rust structs)
- A documentation source (datasheets, HTML, PDF)
- A communication format between tools

**ICE IS NOT:**
- A behavioral simulator (use SPICE, Verilog, VHDL)
- A hardware synthesis tool
- A PCB design tool
- A schematic capture tool

### Industry Gap Analysis

| Component Type | Existing Solutions | ICE Fills Gap |
|----------------|-------------------|---------------|
| **Digital with registers** | IP-XACT (XML hell), SystemRDL (complex) | ✅ Simpler syntax |
| **Mixed-signal** | Partial (no analog specs) | ✅ Unified digital + analog |
| **Simple analog** | None (datasheets only) | ✅ Structured specs |
| **Passives (R, L, C)** | **NO STANDARD FORMAT** | ✅ Universal coverage |

**Key insight:** No existing format describes resistors, op-amps, or simple analog ICs in a structured way. ICE will be the first.

---

## Component Taxonomy

ICE recognizes **6 component types** with varying levels of structural and behavioral complexity:

### Type 1: Passive Components
**Examples:** Resistors, capacitors, inductors, crystals

**Characteristics:**
- NO registers
- NO digital interface
- Electrical specs only (resistance, capacitance, tolerance)
- Package and pin definitions

**ICE Support:**
- Level 1: STRUCTURAL (specs, pins, package)
- Level 2: BEHAVIORAL (not applicable)

### Type 2: Simple Analog ICs
**Examples:** Op-amps, comparators, voltage references, analog switches

**Characteristics:**
- NO registers (no digital control)
- Analog electrical specifications (gain, bandwidth, offset)
- Pin definitions (inputs, outputs, power)
- Operating conditions (voltage, temperature)

**ICE Support:**
- Level 1: STRUCTURAL (specs, pins, electrical)
- Level 2: BEHAVIORAL (optional SPICE model reference)

### Type 3: Analog ICs with Pin-Strap Configuration
**Examples:** Variable Gain Amplifiers (VGAs), analog filters

**Characteristics:**
- NO traditional registers
- Configuration via external resistors/capacitors
- Analog + discrete configuration inputs
- Datasheets specify component value → behavior mapping

**ICE Support:**
- Level 1: STRUCTURAL (specs, pins, configuration tables)
- Level 2: BEHAVIORAL (optional configuration logic)

### Type 4: Mixed-Signal ICs
**Examples:** ADCs, DACs, PLLs, clock generators

**Characteristics:**
- Digital interface (I2C, SPI) with registers
- Analog specifications (SNR, THD, jitter)
- Both digital configuration AND analog performance
- Critical specs: sample rate, bit depth, dynamic range

**ICE Support:**
- Level 1: STRUCTURAL (pins, protocols, analog specs)
- Level 2: BEHAVIORAL (registers, sequences)

### Type 5: Digital ICs (Register-Heavy)
**Examples:** Sensors, digital isolators, GPIO expanders

**Characteristics:**
- Primarily digital interface
- Extensive register maps
- Some analog characteristics (input thresholds)
- Configuration via register writes

**ICE Support:**
- Level 1: STRUCTURAL (pins, protocols)
- Level 2: BEHAVIORAL (registers, fields, sequences)

### Type 6: Complex SoCs
**Examples:** MCUs, application processors, FPGAs

**Characteristics:**
- Hierarchical peripheral structure
- Hundreds to thousands of registers
- Multiple protocols and interfaces
- Complex power management

**ICE Support:**
- Level 1: STRUCTURAL (architecture, protocols)
- Level 2: BEHAVIORAL (hierarchical register maps)

---

## Two-Level Architecture

ICE uses a **two-level architecture** where Level 1 is always present, and Level 2 is optional and component-type dependent.

```
┌─────────────────────────────────────────────┐
│ LEVEL 1: STRUCTURAL (Always Present)        │
├─────────────────────────────────────────────┤
│ - Metadata (vendor, part number, datasheet) │
│ - Pins & Package (physical definition)      │
│ - Electrical Specs (static parameters)      │
│ - Protocols (communication interfaces)      │
└─────────────────────────────────────────────┘
              ↑ Required for ALL components

┌─────────────────────────────────────────────┐
│ LEVEL 2: BEHAVIORAL (Optional)              │
├─────────────────────────────────────────────┤
│ - Registers (digital interface)             │
│ - Fields (bit-level configuration)          │
│ - Analog Configuration (pin-strap tables)   │
│ - Sequences (initialization, operation)     │
│ - Constraints (validation rules)            │
└─────────────────────────────────────────────┘
      ↑ Only for components with digital control
```

### Design Rationale

1. **Universal applicability** - Level 1 works for ALL components
2. **Gradual complexity** - Simple components stay simple
3. **Extensibility** - Add Level 2 features as needed
4. **Future-proof** - New behavioral models don't break existing files
5. **Clear boundaries** - Structural vs behavioral separation

### Mapping to Component Types

| Component Type | Level 1 (Structural) | Level 2 (Behavioral) |
|----------------|---------------------|---------------------|
| Passive | ✅ Specs, pins, package | ❌ Not applicable |
| Simple Analog | ✅ Specs, pins, electrical | 🟡 Optional SPICE ref |
| Pin-Strap Analog | ✅ Specs, pins, config tables | 🟡 Optional logic |
| Mixed-Signal | ✅ Pins, protocols, analog specs | ✅ Registers required |
| Digital IC | ✅ Pins, protocols | ✅ Registers required |
| Complex SoC | ✅ Architecture, protocols | ✅ Hierarchical registers |

**Legend:** ✅ Required | 🟡 Optional | ❌ Not applicable

---

## Feature Matrix

Comprehensive feature support across component types:

| Feature | Passive | Simple Analog | Pin-Strap | Mixed-Signal | Digital | Complex SoC |
|---------|---------|--------------|-----------|--------------|---------|-------------|
| **Metadata** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Pins** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Package** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Electrical Specs** | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Protocols** | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Registers** | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Fields** | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Sequences** | ❌ | ❌ | 🟡 | ✅ | ✅ | ✅ |
| **Pin-Strap Config** | ❌ | ❌ | ✅ | 🟡 | ❌ | ❌ |
| **Analog Specs** | ✅ Basic | ✅ Detailed | ✅ Detailed | ✅ Critical | 🟡 Minimal | 🟡 Per-block |
| **SPICE Reference** | 🟡 | 🟡 | 🟡 | 🟡 | ❌ | ❌ |
| **Power Domains** | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Hierarchical Structure** | ❌ | ❌ | ❌ | 🟡 | 🟡 | ✅ |

**Legend:** ✅ Full support | 🟡 Optional/Partial | ❌ Not applicable

---

## Phased Implementation

ICE will be developed in **4 phases**, each delivering immediate value while building toward the comprehensive vision.

### Phase 1: Digital Core (MVP - 6 months)
**Goal:** Replace SystemRDL/IP-XACT for register-heavy digital ICs

**Scope:**
- Component types: Digital ICs, Mixed-Signal (digital portion)
- Level 1: Metadata, pins, protocols
- Level 2: Registers, fields, basic sequences
- Code generation: C headers, Rust structs
- Documentation: Markdown, HTML

**Success Metric:** Generate compilable firmware code from ICE

**Example Use Cases:**
- I2C/SPI sensors (accelerometers, gyros)
- GPIO expanders (PCA9555, MCP23017)
- Clock generators (Si5351, PCF8563)
- Digital isolators

### Phase 2: Mixed-Signal Extension (6-12 months)
**Goal:** Add analog specifications and mixed-signal support

**Scope:**
- Component types: ADCs, DACs, PLLs, mixed-signal
- Analog specification blocks (SNR, THD, bandwidth)
- Pin-strap configuration tables
- SPICE model references
- Extended documentation (analog specs)

**Success Metric:** Completely describe AD9152 (RF DAC) and TAC5212 (audio codec)

**Example Use Cases:**
- Audio codecs (TAC5212, WM8960)
- ADCs/DACs (AD7606, AD9152, MCP4725)
- Clock generators with jitter specs
- Analog front-ends

### Phase 3: Component Library (12-18 months)
**Goal:** Cover simple analog and passive components

**Scope:**
- Component types: Passives (R, L, C), simple analog ICs
- Electrical specs (resistance, capacitance, gain, bandwidth)
- Package definitions (0603, SOT-23, DIP-8)
- BOM generation tooling
- Component database/registry

**Success Metric:** 100+ components in registry, BOM tool adoption

**Example Use Cases:**
- Resistors, capacitors, inductors
- Op-amps (TL072, LM358, OPA1656)
- Voltage references (LM4040, REF3040)
- Comparators (LM311, MAX9021)
- Crystals and oscillators

### Phase 4: Ecosystem & Interoperability (18-24 months)
**Goal:** Industry adoption and ecosystem growth

**Scope:**
- Complex SoC support (hierarchical peripherals)
- IP-XACT export (interop with existing tools)
- SystemRDL export (migration path)
- CMSIS-SVD import (ARM ecosystem)
- Package manager and registry
- Web-based explorer (WASM playground)

**Success Metric:** Industry adoption by 3+ companies, 1000+ components

**Example Use Cases:**
- STM32 MCUs (complete peripheral definitions)
- Xilinx/Intel FPGAs (IP cores)
- Integration with EDA tools
- Hardware design automation

---

## Syntax Overview

ICE v0.2.0 will use a **Zig-inspired DSL** (not YAML) with explicit, simple syntax optimized for humans and tools.

### Core Principles

1. **Explicit over implicit** - No magic, all relationships clear
2. **One obvious way** - Single syntax per concept
3. **Favor reading** - Read 100x more than written
4. **Type safety** - Explicit bit widths, no implicit conversions
5. **Minimal grammar** - ~300 production rules (vs 3000+ in SystemRDL)

### Syntax Preview (Type 5: Digital IC)

```ice
import ice:std/protocols/i2c

device tmp102 {
    vendor: "Texas Instruments",
    part: "TMP102",
    family: "Temperature Sensors",
    datasheet: "https://ti.com/lit/ds/sbos397.pdf",
    
    desc: """
    Digital temperature sensor with I2C interface.
    Resolution: 12-bit (0.0625°C)
    Range: -40°C to +125°C
    """,
    
    interface control: i2c {
        desc: "I2C control interface",
        address: 0x48,
        modes: [.standard, .fast],
        speed_max: 400kHz,
    }
    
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
    
    sequence initialize {
        desc: "Power-on initialization",
        
        const id = read(.TEMP);
        expect(id != 0x0000, "Device not responding");
        
        write(.CONFIG, 0x60);
        delay(10ms);
    }
    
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

### Syntax Preview (Type 1: Passive Component)

```ice
component resistor_0603 {
    type: .passive,
    category: .resistor,
    
    vendor: "Yageo",
    series: "RC0603",
    
    desc: "0603 thick film resistor",
    
    package {
        type: "0603",
        dimensions: {
            length_mm: 1.6,
            width_mm: 0.8,
            height_mm: 0.45,
        },
        pad_pitch_mm: 1.2,
    }
    
    pins {
        1: { type: .terminal, desc: "Terminal 1" },
        2: { type: .terminal, desc: "Terminal 2" },
    }
    
    electrical {
        resistance_ohms: 10000,
        tolerance_percent: 1.0,
        power_rating_w: 0.1,
        temp_coeff_ppm_per_c: 100,
        voltage_rating_v: 75,
    }
    
    operating_conditions {
        temp_range_c: [-55, 155],
    }
}
```

### Syntax Preview (Type 4: Mixed-Signal IC)

```ice
import ice:std/protocols/i2c

device mcp4725 {
    vendor: "Microchip",
    part: "MCP4725",
    category: .dac,
    
    desc: "12-bit I2C DAC with EEPROM",
    
    interface control: i2c {
        address: 0x60,
        modes: [.standard, .fast],
    }
    
    analog {
        resolution_bits: 12,
        settling_time_us: 6,
        voltage_range_v: [0, "VDD"],
        output_impedance_ohms: 1.0,
        integral_nonlinearity_lsb: 2.0,
        differential_nonlinearity_lsb: 0.5,
    }
    
    registers {
        DAC @ 0x00: u16 {
            access: .wo,
            desc: "DAC input register",
            
            DAC_VALUE[15:4]: u12 {
                desc: "12-bit DAC value",
            },
        }
    }
    
    power {
        domains {
            VDD {
                voltage: 5.0V,
                range: [2.7V, 5.5V],
                typical_current: 210uA,
            }
        }
    }
}
```

---

## Language Design

### Compilation Model

**Two-stage compilation:**

```
ICE Source (.ice)
      ↓ ice compile
JSON IR (.ice.json)
      ↓ codegen tools
C Headers / Rust / Docs / SPICE / IP-XACT
```

### IR Format (JSON v1)

**Design goals:**
1. **Validated** - All references resolved
2. **Flat** - Imports inlined
3. **Typed** - Explicit types everywhere
4. **Complete** - All info for codegen
5. **Universal** - JSON Schema defined

**Example IR structure:**

```json
{
  "ice_version": "0.2.0",
  "ir_version": "1",
  "source_file": "devices/tmp102.ice",
  "component_type": "digital_ic",
  "structural": {
    "metadata": {
      "vendor": "Texas Instruments",
      "part_number": "TMP102",
      "family": "Temperature Sensors",
      "datasheet_url": "https://ti.com/lit/ds/sbos397.pdf"
    },
    "pins": [
      {"number": 1, "name": "SCL", "type": "input"},
      {"number": 2, "name": "SDA", "type": "bidirectional"}
    ],
    "package": {
      "type": "SOT563",
      "pin_count": 6
    },
    "protocols": [
      {
        "id": "control",
        "type": "i2c",
        "address": 72,
        "modes": ["standard", "fast"]
      }
    ]
  },
  "behavioral": {
    "registers": [
      {
        "name": "CONFIG",
        "address": 1,
        "width": 8,
        "access": "rw",
        "reset": 96,
        "fields": [
          {
            "name": "CONVERSION_RATE",
            "bits": {"start": 7, "end": 6},
            "width": 2,
            "type": "enum",
            "values": [
              {"name": "hz_0_25", "value": 0},
              {"name": "hz_1", "value": 1}
            ]
          }
        ]
      }
    ]
  }
}
```

### Tooling Architecture

```
ice CLI (Rust)
  ├─ ice compile    (ICE → JSON IR)
  ├─ ice validate   (syntax + semantic checks)
  ├─ ice fmt        (code formatter)
  └─ ice lsp        (Language Server Protocol)

ice-codegen-* (Multiple backends)
  ├─ ice-codegen-c      (IR → C headers)
  ├─ ice-codegen-rust   (IR → Rust structs)
  ├─ ice-codegen-py     (IR → Python dataclasses)
  └─ ice-docs           (IR → HTML/PDF docs)

ice-export-* (Interoperability)
  ├─ ice-export-ipxact   (IR → IP-XACT XML)
  ├─ ice-export-systemrdl (IR → SystemRDL)
  └─ ice-export-bom      (IR → BOM CSV)
```

---

## Future Directions

### Beyond v1.0

**Behavioral Simulation Coordination:**
- ICE describes structure, references external simulators
- SPICE netlists generated from ICE + analog models
- Verilog testbenches generated from sequences
- Co-simulation integration (analog + digital)

**AI/ML Training Data:**
- Structured component descriptions for LLM training
- Parametric search using embeddings
- Automated datasheet extraction
- Design recommendation systems

**Digital Twin Integration:**
- ICE as source of truth for component models
- Link to supply chain data (availability, pricing)
- Lifecycle management (obsolescence tracking)
- Test coverage tracking

**Formal Verification:**
- Register access pattern verification
- Timing constraint validation
- Protocol compliance checking
- Constraint satisfaction solving

---

## Validation & Cross-Review

**Status:** ⚠️ **Awaiting cross-validation and stakeholder feedback**

### Review Checklist

**Design Decisions:**
- [ ] Component taxonomy (6 types) - complete?
- [ ] Two-level architecture - appropriate?
- [ ] Feature matrix - missing anything?
- [ ] Phased roadmap - realistic?

**Scope Questions:**
- [ ] Phase 1 focus on digital core - correct priority?
- [ ] Mixed-signal in Phase 2 - too early? too late?
- [ ] Passives in Phase 3 - necessary?
- [ ] Interoperability in Phase 4 - industry needs?

**Syntax Direction:**
- [ ] Zig-inspired DSL over YAML - right call?
- [ ] Explicit types (u8, i12, bool) - appropriate?
- [ ] Dot notation (.ro, .rw) - readable?
- [ ] Register syntax (@-notation) - clear?

**IR Format:**
- [ ] JSON as v1 IR - sufficient?
- [ ] Two-stage compilation - necessary?
- [ ] Schema structure (structural/behavioral split) - clean?

### Next Actions

1. **Gather feedback** from hardware engineers, firmware developers, tool maintainers
2. **Iterate on design** based on comments
3. **Finalize scope** for Phase 1 (v1.0)
4. **Write formal grammar** (PEG specification)
5. **Create IR schema** (JSON Schema)
6. **Write syntax examples** for all 6 component types
7. **Begin implementation** (parser, validator, IR generator)

---

## References

### Internal
- `RESEARCH.md` - Zig-inspired DSL design rationale
- `spec/SPECIFICATION.md` - v0.1.0 YAML-based spec
- `docs/references/systemrdl-spec-outline.md` - SystemRDL analysis
- `docs/references/ieee-1685-2022-ip-xact-specification-outline.md` - IP-XACT analysis
- `docs/references/zig-design-outline.md` - Zig design principles

### External
- [SystemRDL 2.0](https://www.accellera.org/downloads/standards/systemrdl) - Register description standard
- [IEEE 1685-2022 IP-XACT](https://standards.ieee.org/standard/1685-2022.html) - IP packaging standard
- [CMSIS-SVD](https://arm-software.github.io/CMSIS_5/SVD/html/index.html) - ARM register descriptions
- [Zig Language](https://ziglang.org) - Design philosophy inspiration
- [SPICE](http://bwrcs.eecs.berkeley.edu/Classes/IcBook/SPICE/) - Analog simulation reference

---

**Document Status:** 🚧 Draft for Review  
**Target Version:** v0.2.0 (design phase)  
**Implementation Status:** Not started (awaiting validation)  
**Last Updated:** 2025-10-21  
**Author:** thuvasooriya
