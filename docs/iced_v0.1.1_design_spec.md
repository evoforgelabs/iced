# ICED v0.1.1 Schema Design Specification

**Status:** Design Proposal  
**Based on:** Cross-format analysis of SystemRDL, IP-XACT, CMSIS-SVD, DeviceTree  
**Date:** January 11, 2026

---

## Overview

ICED v0.1.1 introduces three major enhancements based on comprehensive research of existing register description formats:

1. **Register Overlay Support** - Mode-dependent register interpretation
2. **Enhanced Access Modeling** - Separate SW/HW access with overlapping field support
3. **Improved Validation** - Overlay-aware linting rules

---

## 1. Register Overlay Support

### Problem Statement

Many ICs have registers where the same address has different interpretations depending on device mode. Examples:
- TAC5212 Page 9: Biquad coefficients vs. Mixer configuration
- Bank-switched memory systems
- Debug vs. normal mode registers

SystemRDL lacks native support for this pattern. IP-XACT has `alternateRegisters` but no explicit mode selector link.

### ICED Solution

#### New Properties

| Property | Level | Type | Description |
|----------|-------|------|-------------|
| `overlay_group` | address_block | string | Groups blocks sharing address space |
| `overlay_selector` | address_block | object | Specifies what controls interpretation |

#### overlay_selector Object

```yaml
overlay_selector:
  register: string     # Required: Register controlling selection
  field: string        # Optional: Specific field (omit for whole register)
  value: int|string    # Required: Value that activates this overlay
```

### Example: TAC5212 Page 9

```yaml
register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 8
    page_based: true

  address_blocks:
    # Biquad interpretation of Page 9
    - name: "Page 9 Biquad Coefficients"
      page: 9
      base_address: 0x08
      size_bytes: 120
      overlay_group: "page9_dsp_space"
      overlay_selector:
        register: "DSP_CTRL"
        field: "BIQUAD_MODE"
        value: 1
      description: "Biquad filter coefficient registers (when BIQUAD_MODE=1)"
      
      registers:
        - name: "BIQUAD_B0_CH1"
          address: 0x08
          width_bits: 24
          access: "RW"
          description: "Biquad B0 coefficient for channel 1"
          fields:
            - name: "COEF"
              bit_range: "23:0"
              access: "RW"
              description: "24-bit signed coefficient"
              
        - name: "BIQUAD_B1_CH1"
          address: 0x0B
          width_bits: 24
          access: "RW"
        # ... more biquad registers

    # Mixer interpretation of Page 9 (same addresses!)
    - name: "Page 9 Mixer Configuration"
      page: 9
      base_address: 0x08
      size_bytes: 120
      overlay_group: "page9_dsp_space"    # Same group = allowed overlap
      overlay_selector:
        register: "DSP_CTRL"
        field: "BIQUAD_MODE"
        value: 0                           # Different value
      description: "Mixer configuration registers (when BIQUAD_MODE=0)"
      
      registers:
        - name: "MIXER_GAIN_CH1"
          address: 0x08
          width_bits: 16
          access: "RW"
          description: "Channel 1 mixer gain"
          fields:
            - name: "GAIN"
              bit_range: "15:0"
              access: "RW"
              
        - name: "MIXER_PAN_CH1"
          address: 0x0A
          width_bits: 8
          access: "RW"
        # ... more mixer registers
```

### Validation Rules

| Rule Code | Severity | Description |
|-----------|----------|-------------|
| E060 | Error | `overlay_group` requires `overlay_selector` |
| E061 | Error | `overlay_selector.value` must be unique within group |
| E062 | Error | `overlay_selector.register` must exist |
| E063 | Error | `overlay_selector.field` must exist in register |
| W080 | Warning | `overlay_group` defined but no address overlap found |
| H100 | Hint | Consider using overlay for address conflict |

---

## 2. Enhanced Access Modeling

### 2.1 Separate Software/Hardware Access

#### Problem
Current ICED has single `access` property. Real registers often have different SW and HW access.

#### Solution
Add optional `hw_access` property:

```yaml
fields:
  - name: "STATUS_FLAG"
    bit_range: "0"
    access: "RO"         # Software: read-only
    hw_access: "WO"      # Hardware: write-only (HW sets, SW reads)
    
  - name: "COMMAND"
    bit_range: "7:4"
    access: "WO"         # Software: write-only
    hw_access: "RO"      # Hardware: read-only (SW writes, HW reads)
```

#### Access Type Combinations

| SW Access | HW Access | Meaning | Use Case |
|-----------|-----------|---------|----------|
| RO | WO | HW writes, SW reads | Status registers |
| WO | RO | SW writes, HW reads | Command registers |
| RW | RO | SW read/write, HW reads | Configuration |
| RO | RW | SW reads, HW read/write | HW-controlled status |
| RW | RW | Both can read/write | Shared registers |

### 2.2 Overlapping Field Support

#### Problem
Some registers have same bits with different interpretation for read vs write (FIFO data, SPI shift register).

#### Solution
Allow RO and WO fields at same bit positions:

```yaml
registers:
  - name: "SPI_DATA"
    address: 0x04
    width_bits: 8
    access: "RW"
    description: "SPI data register - write TX, read RX"
    
    fields:
      - name: "TX_DATA"
        bit_range: "7:0"
        access: "WO"
        hw_access: "RO"
        description: "Data to transmit"
        
      - name: "RX_DATA"
        bit_range: "7:0"      # Same bits - allowed for RO+WO
        access: "RO"
        hw_access: "WO"
        description: "Received data"
```

#### Validation Rules

| Rule Code | Severity | Description |
|-----------|----------|-------------|
| E010 | Error | Field overlap unless one is RO and other is WO |
| E011 | Error | Multiple RO fields at same bits |
| E012 | Error | Multiple WO fields at same bits |

---

## 3. Schema Updates

### JSON Schema Additions

```json
{
  "definitions": {
    "address_block": {
      "type": "object",
      "required": ["name", "base_address"],
      "properties": {
        "name": { "type": "string" },
        "page": { "type": "integer" },
        "base_address": {
          "oneOf": [
            { "type": "integer" },
            { "type": "string", "pattern": "^0x[0-9A-Fa-f]+$" }
          ]
        },
        "size_bytes": { "type": "integer" },
        "description": { "type": "string" },
        
        "overlay_group": {
          "type": "string",
          "description": "Groups address blocks that share the same physical address space. Blocks in the same overlay_group may have overlapping addresses.",
          "pattern": "^[a-z][a-z0-9_]*$"
        },
        
        "overlay_selector": {
          "type": "object",
          "description": "Specifies which register/field value activates this overlay interpretation",
          "required": ["register", "value"],
          "properties": {
            "register": {
              "type": "string",
              "description": "Name of register that controls overlay selection"
            },
            "field": {
              "type": "string",
              "description": "Name of field within register (optional, defaults to whole register)"
            },
            "value": {
              "oneOf": [
                { "type": "integer" },
                { "type": "string", "pattern": "^0x[0-9A-Fa-f]+$" }
              ],
              "description": "Value that activates this overlay"
            }
          }
        },
        
        "registers": {
          "type": "array",
          "items": { "$ref": "#/definitions/register" }
        }
      }
    },
    
    "field": {
      "type": "object",
      "required": ["name", "bit_range"],
      "properties": {
        "name": { "type": "string" },
        "bit_range": {
          "type": "string",
          "pattern": "^[0-9]+(:[0-9]+)?$"
        },
        "access": {
          "type": "string",
          "enum": ["R", "W", "RW", "RC", "RW1C", "RW1S", "W1C", "W1S", "RO", "WO"]
        },
        "hw_access": {
          "type": "string",
          "enum": ["R", "W", "RW", "RO", "WO", "NA"],
          "description": "Hardware access mode (how hardware can access this field)"
        },
        "reset_value": {
          "oneOf": [
            { "type": "integer" },
            { "type": "string" }
          ]
        },
        "description": { "type": "string" },
        "onread": {
          "type": "string",
          "enum": ["CLEAR", "SET", "NONE"]
        },
        "onwrite": {
          "type": "string",
          "enum": ["CLEAR", "SET", "TOGGLE", "SELF_CLEAR", "NONE"]
        },
        "modifiers": {
          "type": "array",
          "items": {
            "type": "string",
            "enum": ["SELF_CLEARING", "VOLATILE", "RESERVED", "STICKY"]
          }
        },
        "enum_values": {
          "type": "array",
          "items": {
            "type": "object",
            "properties": {
              "value": { "type": "integer" },
              "name": { "type": "string" },
              "description": { "type": "string" }
            }
          }
        }
      }
    }
  }
}
```

---

## 4. Rust Implementation

### New Types

```rust
// In parser.rs

/// Specifies what controls overlay selection
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct OverlaySelector {
    /// Register that controls overlay selection
    pub register: String,
    
    /// Field within register (optional)
    #[serde(skip_serializing_if = "Option::is_none")]
    pub field: Option<String>,
    
    /// Value that activates this overlay
    pub value: NumberOrHex,
}

/// Address block with overlay support
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RegisterBlock {
    pub name: String,
    
    #[serde(skip_serializing_if = "Option::is_none")]
    pub page: Option<u8>,
    
    pub base_address: NumberOrHex,
    
    #[serde(skip_serializing_if = "Option::is_none")]
    pub size_bytes: Option<u32>,
    
    #[serde(skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    
    /// Groups address blocks sharing the same address space
    #[serde(skip_serializing_if = "Option::is_none")]
    pub overlay_group: Option<String>,
    
    /// What controls this overlay's activation
    #[serde(skip_serializing_if = "Option::is_none")]
    pub overlay_selector: Option<OverlaySelector>,
    
    #[serde(default)]
    pub registers: Vec<Register>,
}

/// Field with hw_access support
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Field {
    pub name: String,
    pub bit_range: String,
    
    #[serde(skip_serializing_if = "Option::is_none")]
    pub access: Option<AccessType>,
    
    /// Hardware access mode
    #[serde(skip_serializing_if = "Option::is_none")]
    pub hw_access: Option<HwAccessType>,
    
    // ... rest of fields
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
pub enum HwAccessType {
    R,   // Read-only
    W,   // Write-only
    RW,  // Read-write
    RO,  // Read-only (alias)
    WO,  // Write-only (alias)
    NA,  // Not accessible
}
```

### Linter Updates

```rust
// In lint.rs

impl Linter {
    /// Check overlay group consistency
    fn check_overlay_groups(&mut self, blocks: &[RegisterBlock]) {
        // Group blocks by overlay_group
        let mut groups: HashMap<&str, Vec<&RegisterBlock>> = HashMap::new();
        
        for block in blocks {
            if let Some(ref group) = block.overlay_group {
                groups.entry(group.as_str()).or_default().push(block);
            }
        }
        
        for (group_name, group_blocks) in &groups {
            // E060: All blocks in group must have overlay_selector
            for block in group_blocks {
                if block.overlay_selector.is_none() {
                    self.emit(LintIssue::error(
                        "E060",
                        format!(
                            "Block '{}' in overlay_group '{}' must have overlay_selector",
                            block.name, group_name
                        ),
                    ));
                }
            }
            
            // E061: Selector values must be unique within group
            let mut values: HashSet<i64> = HashSet::new();
            for block in group_blocks {
                if let Some(ref selector) = block.overlay_selector {
                    let val = selector.value.as_i64();
                    if !values.insert(val) {
                        self.emit(LintIssue::error(
                            "E061",
                            format!(
                                "Duplicate overlay_selector value {} in group '{}'",
                                val, group_name
                            ),
                        ));
                    }
                }
            }
            
            // W080: Check if addresses actually overlap
            let has_overlap = self.check_address_overlap(group_blocks);
            if !has_overlap {
                self.emit(LintIssue::warning(
                    "W080",
                    format!(
                        "overlay_group '{}' defined but no address overlap found",
                        group_name
                    ),
                ));
            }
        }
    }
    
    /// Modified E001 check - allow overlap within overlay_group
    fn check_address_conflicts(&mut self, blocks: &[RegisterBlock]) {
        for (i, block_a) in blocks.iter().enumerate() {
            for block_b in blocks.iter().skip(i + 1) {
                if self.addresses_overlap(block_a, block_b) {
                    // Check if same overlay_group
                    let same_group = match (&block_a.overlay_group, &block_b.overlay_group) {
                        (Some(a), Some(b)) => a == b,
                        _ => false,
                    };
                    
                    if same_group {
                        // Allowed - same overlay group
                        continue;
                    }
                    
                    self.emit(LintIssue::error(
                        "E001",
                        format!(
                            "Address conflict between '{}' and '{}'",
                            block_a.name, block_b.name
                        ),
                    ));
                }
            }
        }
    }
    
    /// Check for valid overlapping fields (RO+WO only)
    fn check_field_overlap(&mut self, fields: &[Field]) {
        for (i, field_a) in fields.iter().enumerate() {
            for field_b in fields.iter().skip(i + 1) {
                if self.bit_ranges_overlap(&field_a.bit_range, &field_b.bit_range) {
                    let a_access = field_a.access.unwrap_or(AccessType::RW);
                    let b_access = field_b.access.unwrap_or(AccessType::RW);
                    
                    // Allow RO+WO overlap
                    let valid_overlap = 
                        (a_access.is_read_only() && b_access.is_write_only()) ||
                        (a_access.is_write_only() && b_access.is_read_only());
                    
                    if !valid_overlap {
                        self.emit(LintIssue::error(
                            "E010",
                            format!(
                                "Invalid field overlap: '{}' and '{}' (only RO+WO allowed)",
                                field_a.name, field_b.name
                            ),
                        ));
                    }
                }
            }
        }
    }
}
```

---

## 5. Migration Guide

### From v0.1.0 to v0.1.1

**Backward Compatible:** v0.1.0 files work unchanged in v0.1.1.

**New Features:**
1. Add `overlay_group` and `overlay_selector` to address blocks with conflicting addresses
2. Add `hw_access` to fields where HW access differs from SW
3. Use overlapping RO+WO fields for asymmetric data registers

### TAC5212 Migration Example

Before (v0.1.0 - linter errors):
```yaml
address_blocks:
  - name: "Page 9 Registers"
    page: 9
    base_address: 0x08
    registers:
      # All registers, linter complains about duplicates
```

After (v0.1.1 - clean):
```yaml
address_blocks:
  - name: "Page 9 Biquad"
    page: 9
    base_address: 0x08
    overlay_group: "page9_dsp"
    overlay_selector:
      register: "DSP_CTRL"
      field: "BIQUAD_MODE"
      value: 1
    registers: [...]
    
  - name: "Page 9 Mixer"
    page: 9
    base_address: 0x08
    overlay_group: "page9_dsp"
    overlay_selector:
      register: "DSP_CTRL"
      field: "BIQUAD_MODE"
      value: 0
    registers: [...]
```

---

## 6. Comparison with Other Formats

| Feature | ICED v0.1.1 | IP-XACT | CMSIS-SVD | SystemRDL |
|---------|-------------|---------|-----------|-----------|
| Overlay grouping | `overlay_group` | `alternateGroups` | `alternateGroup` | None |
| Mode selector | `overlay_selector` (explicit) | Implicit | Implicit | None |
| Selector register ref | Yes | No | No | No |
| Selector value | Yes | No | No | No |
| Overlapping fields | RO+WO allowed | No | No | RO+WO allowed |
| Separate HW access | `hw_access` | No | No | `hw` property |
| Validation | Linter rules | SCR | XSD | Compiler |

**ICED Innovation:** First format with explicit, validated mode selector linking.

---

## 7. Future Considerations

### Potential v0.1.2 Additions

1. **Overlay inheritance**: Overlays that share common base registers
2. **Conditional fields**: Fields that exist only in certain overlays
3. **Runtime switching**: Sequence steps to switch overlays
4. **Code generation**: Generate overlay-aware driver code

### Not in Scope

1. **Runtime interpretation**: ICED is declarative, runtime is tool responsibility
2. **Dynamic addressing**: Address changes not supported
3. **Cross-device overlays**: Overlays are device-scoped

---

## Appendix: Complete Validation Rules

### Error Rules (Block Operation)

| Code | Description |
|------|-------------|
| E001 | Address conflict (unless same overlay_group) |
| E010 | Invalid field overlap (not RO+WO pair) |
| E011 | Multiple RO fields at same bits |
| E012 | Multiple WO fields at same bits |
| E060 | overlay_group requires overlay_selector |
| E061 | Duplicate overlay_selector.value in group |
| E062 | overlay_selector.register not found |
| E063 | overlay_selector.field not found in register |

### Warning Rules (May Cause Issues)

| Code | Description |
|------|-------------|
| W080 | overlay_group with no address overlap |
| W081 | overlay_selector references non-RW register |

### Hint Rules (Suggestions)

| Code | Description |
|------|-------------|
| H100 | Consider overlay_group for address conflict |
| H101 | Consider hw_access for asymmetric register |

---

**Document Version:** 1.0  
**Author:** EvoForge Research  
**Date:** January 11, 2026
