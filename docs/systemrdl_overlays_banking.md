# SystemRDL Mode-Dependent Register Overlays and Bank Switching Research

## Executive Summary

SystemRDL 2.0 provides several mechanisms for handling complex register scenarios, including mode-dependent behavior and bank switching, but lacks a built-in "overlay" mechanism in the traditional sense. The language offers external components, memory regions, and architectural workarounds for same-address different-interpretation scenarios.

## Available Mechanisms for Overlays/Banking

### 1. External Components

**Purpose**: Handle registers or blocks that cannot be easily expressed using standard SystemRDL semantics.

**Syntax**:
```systemrdl
// External register
external my_reg ext_reg;

// External block (addrmap, regfile, or mem)
external addrmap ext_block;
external mem ext_mem_region;
```

**Semantics**:
- Implementation is left to the designer
- Generated RTL presents a hardware interface (`hwif_in`/`hwif_out` signals)
- Follows the Internal CPUIF Protocol for request/response
- Supports read/write acknowledgment and data response signals

**Use Cases**:
- Unique access policies
- FIFO-like push/pop registers
- Mode-dependent register interpretations
- Hardware-accelerated functionality

**Limitations**:
- Designer must implement the actual behavior
- No automatic overlay management
- Requires manual coordination with software

### 2. Memory Components (`mem`)

**Purpose**: Represent arrays of storage elements with optional internal register structure.

**Syntax**:
```systemrdl
mem {
    // Optional internal register structure
    reg {
        field {} data[31:0];
    } data_reg;
} my_memory[1024] @0x1000;
```

**Semantics**:
- Creates a memory array with defined structure
- Can contain registers internally for structured memory regions
- Supports byte addressing with configurable element sizes
- Can be marked as `external` for custom implementation

**Use Cases**:
- Large storage regions
- Structured memory with register-like access patterns
- Virtual register implementations

**Limitations**:
- Primarily designed for data storage, not mode-dependent overlays
- Internal structure is static, not dynamic

### 3. Register Arrays with Strides

**Purpose**: Handle multiple register instances with controlled spacing.

**Syntax**:
```systemrdl
reg my_reg_type {
    field {} f1[31:0];
};

// Array with custom stride
my_reg_type reg_array[4] @0x1000 += 0x10;
```

**Semantics**:
- Creates multiple register instances at calculated addresses
- Stride (`+=`) controls spacing between elements
- Each instance is independent and has unique address

**Known Issue**: Overlapping arrays are rejected by the compiler:
```systemrdl
// This causes validation error - overlapping addresses
reg { regwidth=32; } FIRST_REG_ARRAY[2] @0x0 += 0x8;
reg { regwidth=32; } SECOND_REG_ARRAY[2] @0x4 += 0x8;
```

**GitHub Issue Reference**: SystemRDL/systemrdl-compiler#99

### 4. Register Files (`regfile`)

**Purpose**: Logical grouping of related registers.

**Syntax**:
```systemrdl
regfile my_regfile {
    reg { field {} ctrl[31:0]; } control_reg;
    reg { field {} status[31:0]; } status_reg;
} @0x2000;
```

**Semantics**:
- Groups registers for logical organization
- Can be nested (regfiles within regfiles)
- Address allocation is relative to parent component
- Does not change addressing behavior

**Use Cases**:
- Organize related registers by function
- Create hierarchical address maps
- Group mode-specific registers together

**Limitations**:
- Static grouping only - no dynamic mode switching
- All registers in a regfile are always accessible

### 5. Conditional Compilation (`ispresent`)

**Purpose**: Enable/disable components based on configuration.

**Syntax**:
```systemrdl
reg {
    field {} mode_specific[31:0];
} mode_a_reg @0x3000 {
    ispresent = (CONFIG_MODE == MODE_A);
};

reg {
    field {} mode_specific[31:0];
} mode_b_reg @0x3000 {
    ispresent = (CONFIG_MODE == MODE_B);
};
```

**Semantics**:
- Components are included/excluded at compile time
- Based on parameter values or configuration
- Creates different register maps for different modes

**Use Cases**:
- Build-time mode selection
- Hardware configuration variants
- Silicon revision handling

**Limitations**:
- Static - cannot change at runtime
- Requires recompilation for different modes
- Not suitable for software-controlled mode switching

## Handling Same-Address Different-Interpretation Scenarios

### Current SystemRDL Limitations

1. **No Built-in Overlay Mechanism**: SystemRDL does not have a native "overlay" concept where the same address maps to different registers based on mode.

2. **Address Conflict Detection**: The compiler actively rejects overlapping register addresses:
   - Multiple registers at the same address are flagged as errors
   - This applies even when they represent different modes

3. **Static Address Map**: The address map is fixed after compilation - no runtime remapping

### Architectural Workarounds

#### Workaround 1: External Registers with Mode Multiplexing

```systemrdl
// Define external register that handles mode interpretation
external reg mode_overlay_reg @0x4000;

// In generated hardware interface:
// hwif_out.req - request strobe
// hwif_out.req_is_wr - read/write indicator  
// hwif_out.wr_data - write data
// hwif_in.rd_data - read data with mode-dependent interpretation
// hwif_in.rd_ack - read acknowledgment
```

**Implementation**: Hardware must decode mode signals and route accesses appropriately.

#### Workaround 2: Software-Managed Banking

```systemrdl
// Bank selection register
reg {
    field {} bank_sel[1:0];
    field {} bank_status[1:0];
} bank_ctrl @0x5000;

// Banked registers - all at same logical address
// but implemented as separate physical registers
reg { field {} value[31:0]; } bank0_reg @0x5004;
reg { field {} value[31:0]; } bank1_reg @0x5104;
reg { field {} value[31:0]; } bank2_reg @0x5204;
reg { field {} value[31:0]; } bank3_reg @0x5304;
```

**Software Flow**:
1. Write bank selection to `bank_ctrl.bank_sel`
2. Access registers at bank-specific addresses
3. Bank selection determines which register is active

#### Workaround 3: Bit-Field Overlay via Encoding

```systemrdl
enum overlay_mode_e {
    MODE_A = 0;
    MODE_B = 1;
    MODE_C = 2;
};

reg {
    field { encode = overlay_mode_e; } mode[1:0];
    field {} data_a[31:2];  // Valid when mode=0
    field {} data_b[31:2];  // Valid when mode=1
    field {} data_c[31:2];  // Valid when mode=2
} overlay_reg @0x6000;
```

**Limitation**: All fields share the same address - cannot have truly different interpretations.

## Syntax Summary Table

| Mechanism | Syntax | Dynamic? | Built-in Overlay? | Use Case |
|-----------|--------|----------|-------------------|----------|
| External Component | `external reg/name` | Yes (hw) | No | Custom mode handling |
| Memory Region | `mem { ... }` | No | No | Storage with structure |
| Register Arrays | `reg[] @addr += stride` | No | No | Multiple instances |
| Regfile Grouping | `regfile name { ... }` | No | No | Logical organization |
| Conditional `ispresent` | `ispresent = (condition)` | No (compile) | No | Build-time variants |
| Software Banking | Bank selection register | Yes (sw) | No | Runtime mode switching |

## Limitations and Gaps in the Specification

### 1. Missing Overlay Specification
- No native mechanism for mode-dependent address interpretation
- No built-in overlay selector or overlay group concepts
- No specification for overlay activation/deactivation

### 2. Address Conflict Rules
- Compiler enforces unique addresses across all registers
- No provision for software-managed address aliasing
- No mechanism for hardware-based address remapping

### 3. Mode Signaling
- No standard way to communicate mode context to hardware
- External components require custom signal protocols
- No built-in mode multiplexing support

### 4. Validation Gaps
- Overlapping register arrays are rejected (GitHub issue #99)
- No validation for same-address different-field scenarios
- No linting for potential overlay requirements

## Real-World Examples Found

### Example 1: External Register with Mode Control (from GitHub discussions)

```systemrdl
// Mode-controlled external register
external reg fifo_control {
    // Request interface
    hwif_out.req;      // Transfer request
    hwif_out.req_is_wr; // Read/write indicator  
    hwif_out.wr_data;  // Write data
    hwif_out.wr_biten; // Write byte enable
    
    // Response interface  
    hwif_in.rd_ack;    // Read acknowledgment
    hwif_in.rd_data;   // Read data
    hwif_in.wr_ack;    // Write acknowledgment
} fifo_reg @0x7000;
```

### Example 2: Memory with Internal Structure

```systemrdl
mem data_memory[256] @0x8000 {
    // Internal register structure for metadata
    reg {
        field {} valid[7:0];
        field {} tag[23:0];
    } metadata;
    
    // Data storage (implicit - remaining space)
};
```

### Example 3: Software-Controlled Bank Switching

```systemrdl
addrmap banked_peripheral {
    // Bank selection and status
    reg {
        field { sw=rw; hw=r; } bank_sel[1:0];
        field { sw=r; hw=r; } bank_status[1:0];
    } bank_ctrl @0x0;
    
    // Bank 0 registers
    regfile bank_0 @0x100 {
        reg { field {} config[31:0]; } config_reg;
        reg { field {} data[31:0]; } data_reg;
    };
    
    // Bank 1 registers (same logical function, different address)
    regfile bank_1 @0x200 {
        reg { field {} config[31:0]; } config_reg;
        reg { field {} data[31:0]; } data_reg;
    };
    
    // Bank 2 registers
    regfile bank_2 @0x300 {
        reg { field {} config[31:0]; } config_reg;
        reg { field {} data[31:0]; } data_reg;
    };
    
    // Bank 3 registers
    regfile bank_3 @0x400 {
        reg { field {} config[31:0]; } config_reg;
        reg { field {} data[31:0]; } data_reg;
    };
};
```

## Source References

### Official Documentation
1. **SystemRDL 2.0 Specification (January 2018)**
   - URL: https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf
   - Purpose: Official language specification

2. **SystemRDL Compiler Documentation**
   - URL: https://systemrdl-compiler.readthedocs.io/
   - Purpose: Reference implementation documentation

3. **PeakRDL Documentation**
   - URL: https://peakrdl.readthedocs.io/
   - Purpose: Toolchain documentation and tutorials

### Component Reference
4. **PeakRDL-regblock External Components**
   - URL: https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html
   - Purpose: External component implementation details

### GitHub Issues and Discussions
5. **Overlapping Reg Arrays Issue #99**
   - URL: https://github.com/SystemRDL/systemrdl-compiler/issues/99
   - Purpose: Documented limitation of address overlap detection

6. **Regfiles with Interleaved Registers Issue #8**
   - URL: https://github.com/SystemRDL/systemrdl-compiler/issues/8
   - Purpose: Related to register array validation

7. **Memory and Virtual Registers Discussion #208**
   - URL: https://github.com/orgs/SystemRDL/discussions/208
   - Purpose: Community discussion on mem component usage

### Tutorials and Guides
8. **SystemRDL Tutorial**
   - URL: https://peakrdl.readthedocs.io/en/latest/systemrdl-tutorial.html
   - Purpose: Comprehensive language tutorial

9. **Understanding SystemRDL - Agnisys Blog**
   - URL: https://www.agnisys.com/blog/understanding-systemrdl-comprehensive-tutorial-with-examples/
   - Purpose: Industry perspective and examples

## Recommendations for ICED Overlay Implementation

Based on this research, for implementing ICED v0.1.1 overlay support:

1. **Do not rely on SystemRDL native overlay mechanisms** - they don't exist
2. **Use external components** for mode-dependent interpretation
3. **Implement overlay selector as software-managed banking** with hardware support
4. **Define overlay groups** as compile-time groupings for validation purposes
5. **Create custom properties** for overlay metadata (e.g., `overlay_group`, `overlay_selector`)
6. **Implement validation rules** to detect same-address conflicts within overlay groups
7. **Generate external component interfaces** that handle overlay multiplexing

The SystemRDL ecosystem expects users to handle mode-dependent behavior through:
- External component implementations
- Software-managed register banking
- Hardware design patterns outside the register description

ICED should define its own overlay semantics on top of this foundation.

---

**Research Date**: 2026-01-11  
**Scope**: SystemRDL 2.0 mode-dependent register overlays and bank switching mechanisms  
**Status**: Complete - Gaps identified and workarounds documented