# Reserved Field and Bit Tracking: Comprehensive Research Report

## Executive Summary

This report analyzes how established register description languages handle reserved fields and bits, evaluating approaches for space efficiency, robustness, and intuitiveness. Based on this analysis, we propose an optimal strategy for ICED that balances these concerns.

**Key Finding:** The most effective approach combines **implicit gap detection** with **explicit reserved annotations** and **compact range notation**, avoiding the verbosity of fully-explicit definitions while maintaining complete verification capability.

---

## 1. Problem Statement

### 1.1 What Are Reserved Fields/Bits?

Reserved fields are register bits that:
- Are not currently used by documented functionality
- Must maintain specific values (usually 0) for correct operation
- May be repurposed in future hardware revisions
- Should be preserved during read-modify-write operations

### 1.2 ICED's Current Challenge

TAC5212 ICED file analysis reveals:
- **91 E021 errors**: Field reset values don't sum to register reset (missing RESERVED fields)
- **~175 W030 warnings**: Undocumented bits not covered by any field
- **~300 fields** would need explicit `reset_value` additions
- File size: ~8700 lines (would grow ~30% with verbose reserved definitions)

### 1.3 Design Goals

| Goal | Priority | Description |
|------|----------|-------------|
| **Correctness** | Critical | All 8 bits of each register must be accounted for |
| **Space Efficiency** | High | Minimize file size and repetition |
| **Intuitiveness** | High | Easy to read, write, and understand |
| **Validation** | High | Linter can detect incomplete definitions |
| **Code Generation** | Medium | Support driver/mask generation |

---

## 2. Industry Format Analysis

### 2.1 SystemRDL 2.0 (Accellera)

**Philosophy:** Implicit gaps with explicit override capability.

#### Mechanism
```systemrdl
reg my_reg {
    regwidth = 32;
    field { sw=rw; } data [7:0];  // Bits [31:8] implicitly reserved
};
```

#### Key Properties
| Property | Value | Effect |
|----------|-------|--------|
| `rsvdset` | false (default) | Implicit gaps read as 0 |
| `rsvdset` | true | Implicit gaps read as 1 |
| `rsvdsetX` | true | Implicit gaps read as X (undefined) |

#### Explicit Reserved (When Needed)
```systemrdl
field { sw=r; hw=na; reset=0; } _rsvd [31:8];  // Read-only, returns 0
```

#### Strengths
- Minimal verbosity for common case
- Clear semantics for read-back values
- No need to define every gap

#### Weaknesses
- No explicit documentation of reserved in output unless defined
- Implicit gaps harder to validate in some toolchains

**Source:** SystemRDL 2.0 Specification (Accellera, Jan 2018), GitHub SystemRDL discussions

---

### 2.2 IP-XACT (IEEE 1685-2014/2022)

**Philosophy:** Explicit reserved with semantic richness.

#### Mechanism (IEEE 1685-2014)
```xml
<ipxact:field>
  <ipxact:name>RESERVED</ipxact:name>
  <ipxact:bitOffset>8</ipxact:bitOffset>
  <ipxact:bitWidth>24</ipxact:bitWidth>
  <ipxact:access>read-only</ipxact:access>
  <ipxact:reserved>true</ipxact:reserved>
</ipxact:field>
```

#### Mechanism (IEEE 1685-2022)
```xml
<ipxact:field>
  <ipxact:name>RESERVED</ipxact:name>
  <ipxact:bitOffset>8</ipxact:bitOffset>
  <ipxact:bitWidth>24</ipxact:bitWidth>
  <ipxact:fieldAccessPolicies>
    <ipxact:fieldAccessPolicy>
      <ipxact:access>read-only</ipxact:access>
      <ipxact:reserved>1</ipxact:reserved>
    </ipxact:fieldAccessPolicy>
  </ipxact:fieldAccessPolicies>
</ipxact:field>
```

#### Key Features
- `<reserved>` is boolean (2014) or bit-expression (2022)
- `<testable>` attribute for verification tools
- Mode-dependent reservation in 2022 via `fieldAccessPolicy`

#### Strengths
- Full semantic information for tools
- Mode-dependent reserved (2022)
- Standardized IEEE semantics

#### Weaknesses
- Extremely verbose (10+ lines per reserved field)
- Must explicitly define every reserved region

**Source:** IEEE 1685-2014/2022 schema files (memoryMap.xsd)

---

### 2.3 CMSIS-SVD (ARM)

**Philosophy:** Explicit definition with simpler XML syntax.

#### Mechanism
```xml
<field>
  <name>RESERVED</name>
  <bitOffset>8</bitOffset>
  <bitWidth>24</bitWidth>
  <access>read-only</access>
</field>
```

#### Naming Conventions (De Facto Standards)
| Pattern | Meaning |
|---------|---------|
| `RESERVED` | Generic reserved field |
| `RESERVED0`, `RESERVED1` | Multiple reserved in same register |
| `RSVD` | Short form |
| `_reserved` | C-style naming |

#### svd2rust Handling
- Reserved fields generate `#[doc(hidden)]` in Rust
- Creates read-only accessor that returns the bits
- Mask generation excludes reserved from write masks

#### Strengths
- Wide tooling support (svd2rust, svdtools, etc.)
- Simpler than IP-XACT

#### Weaknesses
- No implicit gap detection in schema
- Must define every reserved field explicitly
- Tools vary in interpretation

**Source:** ARM CMSIS-SVD Schema 1.3.9, svd2rust documentation

---

### 2.4 Chisel/Rocket-Chip (regmap)

**Philosophy:** Hardware-centric with verification integration.

#### Mechanism
```scala
regmap(
  0x00 -> Seq(RegField(8, dataReg)),           // Bits [7:0]
  0x00 -> Seq(RegField.reserved(24)),          // Bits [31:8] explicitly reserved
)
```

#### RegField Types
| Type | Purpose |
|------|---------|
| `RegField(width, reg)` | R/W field backed by register |
| `RegField.r(width, value)` | Read-only field |
| `RegField.reserved(width)` | Reserved bits, read as 0 |

#### Strengths
- Concise DSL syntax
- Direct hardware generation
- Type-safe

#### Weaknesses
- Scala-only, not a data format
- No standalone description file

**Source:** Chipyard regmap documentation, rocket-chip source

---

### 2.5 probe-rs (Rust Embedded)

**Philosophy:** Preserve implementation-defined bits.

#### Mechanism
```rust
// CSW register definition
_reserved_bits: u32,  // Mask: 0x7FFF_FF08

// On read: capture reserved bits
_reserved_bits: value & 0x7FFF_FF08,

// On write: preserve reserved bits
(new_value & ~0x7FFF_FF08) | old._reserved_bits
```

#### Key Insight
Some reserved bits are **implementation-defined** and must be preserved during read-modify-write. This is distinct from "always zero" reserved.

**Source:** probe-rs ARM AP memory implementation

---

## 3. Comparative Analysis

### 3.1 Approach Comparison

| Approach | Space | Validation | Intuitive | Generation |
|----------|-------|------------|-----------|------------|
| **Fully Implicit** (gaps = reserved) | Excellent | Poor | Good | Poor |
| **Fully Explicit** (define every field) | Poor | Excellent | Poor | Excellent |
| **Hybrid** (implicit + explicit when needed) | Good | Good | Excellent | Good |
| **Range Notation** (compact explicit) | Excellent | Excellent | Good | Excellent |

### 3.2 Space Efficiency Analysis

For a register with 3 functional fields and 5 reserved bits:

| Approach | Lines | Bytes |
|----------|-------|-------|
| Fully Explicit (5 RESERVED fields) | 25+ | 600+ |
| Single RESERVED field with range | 5 | 120 |
| Implicit (no definition) | 0 | 0 |
| Compact Notation (`reserved_bits: "7:5,2"`) | 1 | 30 |

### 3.3 Real-World Patterns

**Pattern A: Contiguous Reserved Block**
```yaml
# Before (verbose)
- name: "RESERVED0"
  bit_range: "7"
  access: R
- name: "RESERVED1"
  bit_range: "6"
  access: R

# After (compact)
- name: "RESERVED"
  bit_range: "7:5"
  reserved: true
```

**Pattern B: Scattered Reserved Bits**
```yaml
# Before (multiple fields)
- name: "RSVD_7"
  bit_range: "7"
- name: "RSVD_4"
  bit_range: "4"
- name: "RSVD_2"
  bit_range: "2"

# After (single notation)
reserved_bits: [7, 4, 2]  # Or: "7,4,2"
```

---

## 4. ICED Design Recommendations

### 4.1 Proposed Hybrid Approach

ICED should adopt a **three-tier system**:

#### Tier 1: Implicit Gap Detection (Default)
- Linter warns about undocumented bits (W030)
- Allows quick prototyping without verbose definitions
- Gaps implicitly have reset_value = 0

#### Tier 2: Compact Reserved Declaration (Recommended)
```yaml
registers:
  - name: "CONTROL"
    address: 0x00
    reset_value: 0x80
    reserved_bits: "7,4:2"  # Bits 7, 4, 3, 2 are reserved
    fields:
      - name: "ENABLE"
        bit_range: "6:5"
        reset_value: 0
      - name: "MODE"
        bit_range: "1:0"
        reset_value: 0
```

#### Tier 3: Explicit Reserved Fields (Full Control)
```yaml
fields:
  - name: "RESERVED"
    bit_range: "7"
    reserved: true
    reset_value: 1
    description: "Must write 1 for compatibility"
```

### 4.2 Schema Extension (v0.1.2+)

#### Register Level
```yaml
# New property on register
reserved_bits:
  oneOf:
    - type: string        # "7:4,2,0"
    - type: array         # [7, 6, 5, 4, 2, 0]
      items:
        oneOf:
          - type: integer
          - type: string  # "7:4" for ranges
```

#### Field Level (Already Added in v0.1.2)
```yaml
# Existing property
reserved: boolean  # Marks field as reserved
```

### 4.3 Parsing Logic

```rust
// Compact notation parsing
fn parse_reserved_bits(spec: &str) -> Vec<u8> {
    spec.split(',')
        .flat_map(|part| {
            if part.contains(':') {
                let (high, low) = parse_range(part);
                (low..=high).collect()
            } else {
                vec![part.parse().unwrap()]
            }
        })
        .collect()
}

// Example: "7:5,2,0" -> [7, 6, 5, 2, 0]
```

### 4.4 Linter Integration

| Rule | Code | Behavior with reserved_bits |
|------|------|----------------------------|
| Undocumented bits | W030 | Suppressed for bits in reserved_bits |
| Reset mismatch | E021 | Auto-includes reserved bits with reset=0 |
| Full coverage | (new) | Error if bits unaccounted after reserved |

### 4.5 Validation Priority

```
Priority Order for Bit Coverage:
1. Explicit fields with bit_range
2. reserved_bits compact notation
3. Fields with reserved: true
4. Remaining bits -> W030 warning
```

---

## 5. Implementation Plan

### Phase 1: Schema Extension
1. Add `reserved_bits` to register schema (string or array)
2. Add `reserved: true` to field schema (done in v0.1.2)
3. Update parser to handle compact notation

### Phase 2: Linter Updates
1. Parse `reserved_bits` in LintContext
2. Update W030 to exclude reserved_bits
3. Update E021 to include reserved in sum
4. Add new rule: E022 (bits not fully covered)

### Phase 3: TAC5212 Migration
1. Add `reserved_bits` to each register definition
2. Remove need for ~100 explicit RESERVED fields
3. Validate with linter (target: 0 errors)

### Phase 4: Documentation & Tooling
1. Update ICED specification
2. Add code generation support
3. Document migration guide

---

## 6. Novel Techniques

### 6.1 Inferred Reset from Fields
```yaml
# Instead of specifying register reset_value:
fields:
  - name: "EN"
    bit_range: "0"
    reset_value: 1  # Contributes to register reset
reserved_bits: "7:1"  # Implicitly reset=0
# Inferred register reset: 0x01
```

### 6.2 Behavior Specification
```yaml
reserved_bits:
  bits: "7:4"
  behavior: preserve  # Read-modify-write preserves these bits
```

Behaviors:
- `zero`: Always read 0, write ignored (default)
- `one`: Always read 1, write ignored
- `preserve`: Preserve on RMW (implementation-defined)
- `undefined`: Undefined read value

### 6.3 Inheritance from Address Block
```yaml
address_blocks:
  - name: "Control Registers"
    default_reserved_behavior: zero
    registers:
      - name: "REG1"
        reserved_bits: "7:4"  # Inherits zero behavior
```

---

## 7. Comparison with Current ICED

### Before (Current State)
```yaml
- name: "CONTROL"
  address: 0x00
  reset_value: 0x30
  fields:
    - name: "EN"
      bit_range: "5:4"
      reset_value: 0x3  # Must specify!
    # Missing: RESERVED for bits 7:6, 3:0
    # Results in: E021 error (field sum != register reset)
```

### After (Proposed)
```yaml
- name: "CONTROL"
  address: 0x00
  reset_value: 0x30
  reserved_bits: "7:6,3:0"
  fields:
    - name: "EN"
      bit_range: "5:4"
      # reset_value inferred from position in register reset
```

---

## 8. Conclusion

### Recommended Approach for ICED

1. **Primary mechanism**: `reserved_bits` compact notation at register level
2. **Secondary mechanism**: `reserved: true` on individual fields when metadata needed
3. **Tertiary mechanism**: Implicit gaps with linter warnings

### Key Benefits

| Benefit | Achieved By |
|---------|-------------|
| 70% size reduction | Compact notation vs explicit fields |
| Full validation | Linter accounts for all bits |
| Backward compatible | Existing explicit fields still work |
| Intuitive | Single line vs multiple field definitions |
| Tool-friendly | Easy to parse for code generation |

### Implementation Priority

1. **v0.1.2**: Add `reserved_bits` string property to register
2. **v0.1.3**: Add behavior specification support
3. **v0.2.0**: Add inheritance and inferred reset values

---

## References

1. SystemRDL 2.0 Specification, Accellera, January 2018
2. IEEE 1685-2014/2022 IP-XACT Standard
3. ARM CMSIS-SVD Schema v1.3.9
4. Chipyard Register Router Documentation
5. probe-rs ARM Memory AP Implementation
6. svd2rust Documentation and Source
7. GitHub SystemRDL Discussion #191: Reserved Fields
