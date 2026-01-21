# Cross-Format Analysis: Register Description Languages

## Executive Summary

This comprehensive analysis examines how different register description formats handle the three critical concepts that SystemRDL lacks native support for:

1. **Mode-Dependent Overlays** - Same address, different interpretation based on mode
2. **Mode Context Signaling** - Explicit modeling of which register controls interpretation
3. **Overlay Validation** - Ensuring overlay consistency

The analysis covers: SystemRDL, IP-XACT (IEEE 1685), CMSIS-SVD, DeviceTree, Cheby, hdl-registers, and OpenTitan reggen.

---

## Comparative Matrix: Overlay/Banking Support

| Format | Overlay Mechanism | Mode Selector | Validation | Complexity |
|--------|-------------------|---------------|------------|------------|
| **SystemRDL 2.0** | None (use `external`) | None | Rejects conflicts | N/A |
| **IP-XACT** | `alternateRegisters` + `alternateGroups` | Group names (implicit) | SCR rules | High |
| **CMSIS-SVD** | `alternateRegister` + `alternateGroup` | Group names (implicit) | XSD schema | Medium |
| **DeviceTree** | Fragment overlays | Runtime application | dtc compiler | High |
| **Cheby** | None documented | None | Basic | Low |
| **hdl-registers** | None (out of scope) | None | TOML parsing | Low |
| **OpenTitan reggen** | None documented | None | Hjson validation | Low |

---

## Detailed Format Analysis

### 1. IP-XACT (IEEE 1685) - Best Practice for Overlays

**Key Strength:** Most comprehensive overlay support through standardized schema elements.

#### Mechanism

```xml
<ipxact:register>
  <ipxact:name>PAGE9_REGISTER</ipxact:name>
  <ipxact:addressOffset>0x200</ipxact:addressOffset>
  
  <ipxact:alternateRegisters>
    <ipxact:alternateRegister>
      <ipxact:name>BIQUAD_COEFFICIENTS</ipxact:name>
      <ipxact:alternateGroups>
        <ipxact:alternateGroup>page9_biquad_mode</ipxact:alternateGroup>
      </ipxact:alternateGroups>
      <ipxact:field>...</ipxact:field>
    </ipxact:alternateRegister>
    
    <ipxact:alternateRegister>
      <ipxact:name>MIXER_CONFIGURATION</ipxact:name>
      <ipxact:alternateGroups>
        <ipxact:alternateGroup>page9_mixer_mode</ipxact:alternateGroup>
      </ipxact:alternateGroups>
      <ipxact:field>...</ipxact:field>
    </ipxact:alternateRegister>
  </ipxact:alternateRegisters>
</ipxact:register>
```

#### Strengths
- **Standardized**: IEEE 1685 provides formal semantics
- **Hierarchical**: `alternateRegisters` container with multiple `alternateRegister` children
- **Named groups**: `alternateGroups` allows tool-specific mode selection
- **Validation**: Semantic Consistency Rules (SCR) enforce proper usage

#### Weaknesses
- **Mode selector implicit**: No explicit link to control register
- **XML verbosity**: Complex nesting for simple patterns
- **Tool interpretation varies**: Group semantics are tool-defined

#### Adoption for ICED
- Use similar grouping concept (`overlay_group`)
- Add explicit mode selector reference (`overlay_selector`)
- Simplify YAML syntax while preserving semantics

---

### 2. CMSIS-SVD - ARM Ecosystem Standard

**Key Strength:** Wide adoption in embedded tooling with simpler syntax than IP-XACT.

#### Mechanism

```xml
<register>
  <name>CONFIG</name>
  <addressOffset>0x100</addressOffset>
  <alternateGroup>NORMAL_MODE</alternateGroup>
  <access>read-write</access>
  <fields>...</fields>
</register>

<register>
  <name>CONFIG</name>
  <addressOffset>0x100</addressOffset>
  <alternateGroup>DEBUG_MODE</alternateGroup>
  <access>read-only</access>
  <fields>...</fields>
</register>
```

#### Two Distinct Mechanisms (Confusing)

| Element | Purpose | Introduced |
|---------|---------|------------|
| `alternateGroup` | Same name, different modes | Original |
| `alternateRegister` | Different name, same address | V1.1 |

#### Strengths
- **Simple syntax**: Single element per register
- **Field-level access**: Override register access at field level
- **Side effects**: `readAction` and `modifiedWriteValues`

#### Weaknesses
- **Unclear semantics**: When to use which mechanism?
- **No mode link**: No way to specify what controls mode
- **Limited conditionals**: No runtime interpretation rules

#### Adoption for ICED
- Use clear single mechanism (not two)
- Adopt `readAction`/`modifiedWriteValues` patterns for side effects
- Add explicit selector relationship

---

### 3. DeviceTree Overlays - Runtime Modification

**Key Strength:** Runtime application of hardware changes without recompilation.

#### Mechanism

```dts
/dts-v1/;
/plugin/;

&peripheral {
    mode = <1>;  /* Switch to alternate mode */
    
    alternate-register@0x100 {
        compatible = "vendor,alt-config";
        reg = <0x100 0x4>;
    };
};
```

#### Strengths
- **Runtime capable**: Can modify at boot or runtime
- **Fragment-based**: Target specific nodes
- **Symbol resolution**: Label-based targeting

#### Weaknesses
- **Device-level granularity**: Not register-level
- **No register semantics**: Just memory regions
- **Complexity**: Multiple file coordination

#### Adoption for ICED
- Concept of "overlay target" for specifying what to modify
- Fragment-based approach could inspire template overrides
- Symbol resolution for cross-file references

---

### 4. Other Formats (Cheby, hdl-registers, reggen)

#### Cheby (CERN)

**Focus:** HW/SW interface generation, not overlay modeling.

```yaml
# Cheby YAML format
memory-map:
  name: my_map
  children:
    - reg:
        name: CONTROL
        address: 0x00
        children:
          - field:
              name: ENABLE
              range: 0
```

**Key Features:**
- YAML-based (similar to ICED)
- Focused on HDL generation
- No overlay/banking support documented

#### hdl-registers (tsfpga)

**Focus:** Speed and simplicity for FPGA module registers.

```toml
# regs_.toml format
[register.CONTROL]
mode = "Read, Write"
description = "Control register"

[register.CONTROL.bit.ENABLE]
description = "Enable bit"
```

**Philosophy:**
- "Module-level only" - top-level addressing left to user
- Extremely fast (10ms for 20 registers vs 7s for PeakRDL)
- No overlay support (out of scope)

#### OpenTitan reggen

**Focus:** Verification-oriented register generation.

```hjson
{
  registers: [
    {
      name: "CTRL",
      swaccess: "rw",
      hwaccess: "hro",
      fields: [
        { bits: "0", name: "EN" }
      ]
    }
  ]
}
```

**Key Features:**
- Hjson format (JSON with comments)
- Verification-focused (`swaccess`/`hwaccess` distinction)
- `regwen` write-enable protection
- `multireg` array generation
- No overlay support documented

---

## Synthesis: Best Practices Across Formats

### 1. Overlay/Banking Support

| Best Practice | Source | Rationale |
|---------------|--------|-----------|
| Named groups for overlays | IP-XACT, SVD | Tools can identify which registers belong together |
| Explicit mode selector | Novel (ICED) | No format does this well - opportunity! |
| Container element | IP-XACT | Group alternate interpretations hierarchically |
| Mutual exclusivity | IP-XACT SCR | Only one interpretation active at a time |

### 2. Access Type Modeling

| Best Practice | Source | Adoption |
|---------------|--------|----------|
| Separate SW/HW access | SystemRDL, reggen | ICED: `access` + new `hw_access` |
| Side effect actions | SystemRDL, SVD | ICED: `onread`, `onwrite` (already have) |
| Modified write values | SVD | ICED: Map to existing `onwrite` values |
| Singlepulse/self-clear | SystemRDL | ICED: `SELF_CLEAR` (already have) |

### 3. Validation Rules

| Best Practice | Source | Adoption |
|---------------|--------|----------|
| Address uniqueness | All formats | Allow within overlay_group |
| Bit field overlap check | SystemRDL | Allow RO+WO overlap at same bits |
| Access mode consistency | SystemRDL | Validate access vs side effects |
| Reset value validation | All formats | Check against field width |

---

## ICED v0.1.1 Design Recommendations

### 1. Overlay Support (New)

Add to `address_block` definition:

```yaml
address_blocks:
  - name: "Page 9 Biquad Configuration"
    page: 9
    base_address: 0x00
    overlay_group: "page9_dsp"           # NEW: Groups overlapping blocks
    overlay_selector:                     # NEW: What controls interpretation
      register: "DSP_MODE_CTRL"
      field: "BIQUAD_MODE"
      value: 1
    registers: [...]
    
  - name: "Page 9 Mixer Configuration"
    page: 9
    base_address: 0x00                    # Same address - allowed!
    overlay_group: "page9_dsp"            # Same group
    overlay_selector:
      register: "DSP_MODE_CTRL"
      field: "BIQUAD_MODE"
      value: 0
    registers: [...]
```

### 2. Schema Additions

```json
{
  "address_block": {
    "properties": {
      "overlay_group": {
        "type": "string",
        "description": "Groups address blocks that share the same address space"
      },
      "overlay_selector": {
        "type": "object",
        "properties": {
          "register": {
            "type": "string",
            "description": "Register that controls overlay selection"
          },
          "field": {
            "type": "string",
            "description": "Field within register (optional if whole register)"
          },
          "value": {
            "oneOf": [{"type": "integer"}, {"type": "string"}],
            "description": "Value that activates this overlay"
          }
        },
        "required": ["register", "value"]
      }
    }
  }
}
```

### 3. Asymmetric Access Enhancement

Add separate hardware access (inspired by reggen):

```yaml
fields:
  - name: "STATUS"
    bit_range: "7:0"
    access: "RO"           # Software access
    hw_access: "WO"        # NEW: Hardware access (hw can write, sw can read)
    
  - name: "COMMAND"
    bit_range: "15:8"
    access: "WO"           # Software access
    hw_access: "RO"        # Hardware reads what software writes
```

### 4. Overlapping Fields (Adopt from SystemRDL)

Allow RO and WO fields at same bit positions:

```yaml
registers:
  - name: "SPI_DATA"
    address: 0x10
    fields:
      - name: "TX_DATA"
        bit_range: "7:0"
        access: "WO"        # Software write only
        description: "Data to transmit"
        
      - name: "RX_DATA"
        bit_range: "7:0"    # Same bits!
        access: "RO"        # Software read only
        description: "Received data"
```

### 5. Validation Rule Updates

#### Allow within overlay_group

```rust
// Linter rule modification
fn check_address_conflicts(blocks: &[AddressBlock]) -> Vec<LintIssue> {
    let mut issues = vec![];
    
    for (i, block_a) in blocks.iter().enumerate() {
        for block_b in blocks.iter().skip(i + 1) {
            if addresses_overlap(block_a, block_b) {
                // NEW: Check if same overlay_group
                if block_a.overlay_group == block_b.overlay_group 
                   && block_a.overlay_group.is_some() {
                    // Allowed - same overlay group
                    continue;
                }
                issues.push(LintIssue::error(
                    "E001", 
                    format!("Address conflict: {} and {}", block_a.name, block_b.name)
                ));
            }
        }
    }
    issues
}
```

#### Require overlay_selector when overlay_group used

```rust
fn validate_overlay_consistency(blocks: &[AddressBlock]) -> Vec<LintIssue> {
    let mut issues = vec![];
    
    // Group blocks by overlay_group
    let groups: HashMap<&str, Vec<&AddressBlock>> = ...;
    
    for (group_name, blocks) in groups {
        // Check all blocks in group have overlay_selector
        for block in &blocks {
            if block.overlay_selector.is_none() {
                issues.push(LintIssue::error(
                    "E060",
                    format!("Block {} in overlay_group {} must have overlay_selector",
                            block.name, group_name)
                ));
            }
        }
        
        // Check selector values are unique within group
        let mut values: HashSet<_> = HashSet::new();
        for block in &blocks {
            if let Some(sel) = &block.overlay_selector {
                if !values.insert(&sel.value) {
                    issues.push(LintIssue::error(
                        "E061",
                        format!("Duplicate overlay_selector value {} in group {}",
                                sel.value, group_name)
                    ));
                }
            }
        }
    }
    issues
}
```

---

## Complete v0.1.1 Feature Set

### From SystemRDL (Adopt)

| Feature | ICED Property | Status |
|---------|---------------|--------|
| Read side effects | `onread: CLEAR/SET` | Already have |
| Write side effects | `onwrite: CLEAR/SET/TOGGLE/SELF_CLEAR` | Already have |
| Access types | `access: R/W/RW/RC/RW1C/...` | Already have |
| Singlepulse | `modifiers: [SELF_CLEARING]` | Already have |
| Overlapping RO+WO fields | Allow same bit_range | NEW |

### From IP-XACT (Adopt Concepts)

| Feature | ICED Property | Status |
|---------|---------------|--------|
| Alternate groups | `overlay_group` | NEW |
| Group validation | SCR-like rules in linter | NEW |

### From CMSIS-SVD (Adopt)

| Feature | ICED Property | Status |
|---------|---------------|--------|
| modifiedWriteValues | Map to `onwrite` | Implicit |
| readAction | Map to `onread` | Implicit |
| Field access override | `access` at field level | Already have |

### ICED Innovation (Novel)

| Feature | ICED Property | Rationale |
|---------|---------------|-----------|
| Explicit mode selector | `overlay_selector` | No format does this well |
| Selector register ref | `overlay_selector.register` | Links control to interpretation |
| Selector value | `overlay_selector.value` | Which value activates overlay |
| Validation rules | Linter E060-E069 | Ensure consistency |

---

## Implementation Roadmap

### Phase 1: Schema Extension

1. Add `overlay_group` and `overlay_selector` to `address_block` schema
2. Update JSON schema file (`iced_v0.1.1.json`)
3. Add new types to Rust parser

### Phase 2: Parser Update

1. Parse new overlay properties in `parser.rs`
2. Add `OverlaySelector` struct
3. Update `RegisterBlock` with overlay fields

### Phase 3: Linter Rules

1. Modify E001 to allow overlaps within same `overlay_group`
2. Add E060: overlay_group requires overlay_selector
3. Add E061: overlay_selector values must be unique in group
4. Add E062: overlay_selector must reference valid register/field
5. Add W080: overlay_group used but no overlapping addresses found

### Phase 4: Documentation

1. Update SPECIFICATION.md with overlay section
2. Add examples for TAC5212 Page 9 pattern
3. Document validation rules

---

## Conclusion

This analysis reveals that:

1. **IP-XACT has the most mature overlay support** but lacks explicit mode selection
2. **CMSIS-SVD has confusing dual mechanisms** but simpler syntax
3. **No format explicitly links mode register to overlay selection** - ICED opportunity
4. **Asymmetric access is well-solved** across formats - adopt patterns

The ICED v0.1.1 design should:
- Adopt IP-XACT's grouping concept with clearer YAML syntax
- Innovate with explicit `overlay_selector` linking control to interpretation
- Allow SystemRDL's overlapping RO+WO field pattern
- Add linter rules ensuring overlay consistency

This positions ICED as the first register description format with complete, explicit overlay support.

---

## References

### Primary Sources
- IP-XACT IEEE 1685-2022: https://ieeexplore.ieee.org/document/10054520
- CMSIS-SVD 1.3.9: https://arm-software.github.io/CMSIS_5/SVD/html/
- SystemRDL 2.0: https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf
- DeviceTree: https://www.kernel.org/doc/Documentation/devicetree/overlay-notes.txt

### Tool Documentation
- PeakRDL: https://peakrdl.readthedocs.io/
- Cheby: https://github.com/tgingold-cern/cheby
- hdl-registers: https://hdl-registers.com/
- OpenTitan reggen: https://opentitan.org/book/util/reggen/

### Research Documents (This Project)
- `docs/research/systemrdl_three_concepts_analysis.md`
- `docs/research/ipxact_overlay_research.md`
- `docs/research/cmsis_svd_research.md`
- `docs/research/devicetree_overlay_research.md`

---

**Document Version:** 1.0
**Research Date:** January 11, 2026
**Author:** EvoForge Research
