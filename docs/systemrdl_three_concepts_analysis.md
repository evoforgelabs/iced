# SystemRDL Analysis: Three Distinct Address Concepts

## Executive Summary

This research analyzes how SystemRDL 2.0 handles three distinct register modeling concepts that involve address/storage relationships. The findings reveal that SystemRDL has strong support for some patterns but significant gaps for others.

| Concept | SystemRDL Support | Mechanism | Gaps |
|---------|-------------------|-----------|------|
| **True Alias** | Partial | `alias` keyword | Not fully implemented in tools |
| **Mode-Dependent Overlay** | None | Must use `external` workaround | No native support |
| **Asymmetric Access** | Excellent | `sw`/`hw` + `onread`/`onwrite` | Complete and mature |

## 1. True Alias: Multiple Names for Same Physical Storage

### Definition
Multiple software-visible names or addresses that access identical physical storage. Reading from one alias returns the same value as reading from any other alias.

### SystemRDL Mechanism: `alias` Keyword

**Syntax (Section 10.5.2):**
```systemrdl
alias <original_reg> <alias_instance_name>;
```

**Example:**
```systemrdl
addrmap security_block {
    reg status_reg {
        field { sw=r; hw=w; } status[31:0];
    } primary_status @ 0x100;
    
    alias primary_status debug_status @ 0x200;
    alias primary_status secure_status @ 0x300;
}
```

### Semantic Guarantee
- All aliases **share the same physical storage**
- Write to any alias updates the single storage element
- Read from any alias returns the current stored value
- This is NOT just address mapping - it's storage sharing

### Current Tool Status

| Tool | Status |
|------|--------|
| systemrdl-compiler | Parses syntax, partial support |
| PeakRDL-regblock | "Not supported yet" (explicit limitation) |
| PeakRDL-html | Renders aliases in documentation |

### Specification Errata
The SystemRDL 2.0 spec Section 10.5.2 contains errors:
- Example defines type `some_intr_r` but instantiates undefined `some_intr`
- Syntax examples are inconsistent

### Use Cases
1. **Security levels**: Different addresses for different privilege levels
2. **Debug access**: Verification paths bypassing normal access
3. **Legacy compatibility**: Maintaining old addresses after refactoring
4. **Multi-view access**: Same register seen from different subsystems

### Evidence-Based Assessment
**Confidence: HIGH** - Based on official specification and tool documentation.

**Sources:**
- SystemRDL 2.0 Specification Section 10.5.2
- https://peakrdl-regblock.readthedocs.io/en/stable/limitations.html
- https://systemrdl-compiler.readthedocs.io/en/stable/dev_notes/rdl_spec_errata.html

---

## 2. Mode-Dependent Overlay: Same Address, Different Interpretation

### Definition
A single address that maps to different registers or fields depending on a mode/context register. Common in:
- DSP devices (biquad vs. mixer modes)
- Bank-switched memory systems
- Power mode dependent registers

### SystemRDL Support: NONE NATIVE

**Critical Finding:** SystemRDL 2.0 has **no built-in mechanism** for mode-dependent overlays.

### Evidence from Compiler

The systemrdl-compiler actively **rejects overlapping addresses**:

```
GitHub Issue #99: "Overlapping two reg arrays"
User attempts interleaved arrays at @0x0 += 0x8 and @0x4 += 0x8
Result: ERROR - compiler rejects as overlapping
```

From compiler release notes (v1.31.0):
> Added `_overlaps` helper properties for exporters to query overlap information

This confirms overlaps are tracked but considered exceptional, not a first-class feature.

### Workaround: External Components

The only viable approach is using `external` components where the designer implements mode-dependent logic in custom RTL:

```systemrdl
addrmap dsp_block {
    reg {
        field {} mode[1:0];
    } mode_select @ 0x0;
    
    external reg {
        field {} data[31:0];
    } overlay_region @ 0x100;
}
```

**External Component Interface:**
```
hwif_out.overlay_region.req      // Request strobe
hwif_out.overlay_region.req_is_wr // Read vs write
hwif_out.overlay_region.wr_data  // Write data
hwif_in.overlay_region.rd_data   // Read data
hwif_in.overlay_region.rd_ack    // Read acknowledge
hwif_in.overlay_region.wr_ack    // Write acknowledge
```

Designer must implement mode-dependent muxing in custom RTL.

### Why No Native Support?

**Technical Challenges:**
1. Static address map assumption in SystemRDL model
2. No conditional compilation or elaboration
3. Validation complexity when addresses are mode-dependent
4. RTL generation becomes non-deterministic

### Comparison with Hardware Reality

Many real ICs use overlays extensively:
- **TI TAC5212**: Page 9 has biquad coefficients OR mixer controls at same addresses
- **x86 CPUs**: MSR registers with mode-dependent behavior
- **DSP chips**: Coefficient memory with multiple interpretations

SystemRDL cannot describe these patterns natively.

### Evidence-Based Assessment
**Confidence: HIGH** - Based on compiler behavior, GitHub issues, and tool documentation.

**Sources:**
- https://github.com/SystemRDL/systemrdl-compiler/issues/99
- https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html
- Compiler source code behavior analysis

---

## 3. Asymmetric Access: Read vs Write Do Different Things

### Definition
A single address where:
- Reading performs one operation (e.g., get status, pop FIFO)
- Writing performs a different operation (e.g., send command, push FIFO)

### SystemRDL Support: EXCELLENT

This is a **first-class concept** in SystemRDL with multiple complementary mechanisms.

### Mechanism 1: Separate `sw` and `hw` Access Types

**Access Types:**
| Type | Meaning |
|------|---------|
| `na` | Not accessible |
| `r` | Read-only |
| `w` | Write-only |
| `rw` | Read-write |
| `rw1` | Read-write once (after reset) |
| `w1` | Write-once |

**Pattern: Status/Command Register**
```systemrdl
reg status_command {
    field { sw=r; hw=w; } status[15:0];   // SW reads, HW writes
    field { sw=w; hw=r; } command[31:16]; // SW writes, HW reads
};
```

### Mechanism 2: OnRead Actions

| Action | Meaning |
|--------|---------|
| `rclr` | Clear field after read |
| `rset` | Set field after read |
| `ruser` | User-defined side effect |

**Example: Clear-on-Read Status**
```systemrdl
field {
    sw = r; hw = w;
    onread = rclr;
} interrupt_status[7:0];
```

### Mechanism 3: OnWrite Actions

| Action | Meaning |
|--------|---------|
| `woset` | Write-1-to-set |
| `woclr` | Write-1-to-clear |
| `wot` | Write-1-to-toggle |
| `wzs` | Write-0-to-set |
| `wzc` | Write-0-to-clear |
| `wzt` | Write-0-to-toggle |
| `wclr` | Clear all on any write |
| `wset` | Set all on any write |
| `wuser` | User-defined behavior |

**Example: Self-Clearing Command**
```systemrdl
field {
    sw = w; hw = r;
    singlepulse;  // Asserts for one cycle then auto-clears
} start_transfer[0:0] = 0;
```

### Mechanism 4: Overlapping Fields with Complementary Access

SystemRDL allows read-only and write-only fields to overlap at the same bit positions:

```systemrdl
reg spi_data {
    field { sw=w; hw=r; } WDATA[7:0];  // Write path
    field { sw=r; hw=w; } RDATA[7:0];  // Read path (same bits!)
};
```

**Real Example from ATXmega SPI:**
```systemrdl
// From systemrdl-compiler/examples/atxmega_spi.rdl
reg {
    desc = "Writing the register will shift out on SPI.
            Reading returns last byte received.";
    
    field { sw = w; hw = r; } WDATA[7:0];
    field { sw = r; hw = w; } RDATA[7:0];
} DATA;
```

### FIFO Register Pattern

```systemrdl
addrmap fifo_block {
    reg {
        field { sw=w; hw=r; } push_data[31:0];
    } fifo_write @ 0x0;
    
    reg {
        field { sw=r; hw=w; onread=rclr; } pop_data[31:0];
    } fifo_read @ 0x4;
    
    reg {
        field { sw=r; hw=w; } count[7:0];
        field { sw=r; hw=w; } full[8:8];
        field { sw=r; hw=w; } empty[9:9];
        field { sw=r; hw=w; onread=rclr; } overflow[10:10];
    } fifo_status @ 0x8;
};
```

### Supporting Properties

| Property | Purpose |
|----------|---------|
| `swacc` | Generate signal on any software access |
| `swmod` | Generate signal on software modification |
| `singlepulse` | Auto-clear after one cycle (command registers) |
| `precedence` | Resolve hw/sw write conflicts |
| `swwe`/`swwel` | Software write enable (active high/low) |

### Evidence-Based Assessment
**Confidence: VERY HIGH** - Extensively documented, tested, and used in production.

**Sources:**
- https://systemrdl-compiler.readthedocs.io/en/stable/property_reference.html
- https://systemrdl-compiler.readthedocs.io/en/stable/api/types.html
- https://github.com/SystemRDL/systemrdl-compiler/blob/main/examples/atxmega_spi.rdl
- https://github.com/SystemRDL/systemrdl-compiler/blob/main/test/rdl_src/overlaps.rdl

---

## Comparative Analysis

### Feature Matrix

| Feature | True Alias | Mode Overlay | Asymmetric Access |
|---------|------------|--------------|-------------------|
| **Physical storage** | Shared | Separate | Varies |
| **Address relationship** | Multiple → One | One → Context-dependent | One → One |
| **Read value** | Same from all | Depends on mode | May trigger side effect |
| **Write effect** | Same to all | Depends on mode | May differ from read |
| **SystemRDL keyword** | `alias` | None | `sw`, `onread`, `onwrite` |
| **Tool support** | Partial | None | Complete |

### When to Use Each

| Pattern | Use Case | SystemRDL Approach |
|---------|----------|-------------------|
| Security levels | Alias | Use `alias` keyword |
| Debug access | Alias | Use `alias` keyword |
| DSP mode switching | Overlay | Use `external` + custom RTL |
| Bank switching | Overlay | Use `external` + custom RTL |
| Interrupt status | Asymmetric | Use `onread = rclr` |
| Command register | Asymmetric | Use `sw=w; singlepulse` |
| FIFO push/pop | Asymmetric | Separate regs or overlapping fields |

---

## Implications for ICED v0.1.1

### What SystemRDL Does Well (Adopt)
1. **Asymmetric access semantics** - ICED should support equivalent `on_read`/`on_write` actions
2. **Field-level access control** - Separate `sw_access` and `hw_access` properties
3. **Overlapping field patterns** - Allow RO+WO fields at same bits

### What SystemRDL Lacks (Opportunity)
1. **Native overlay support** - ICED v0.1.1 `overlay_group` and `overlay_selector` fill this gap
2. **Mode context** - ICED can explicitly model which register controls interpretation
3. **Validation of overlays** - ICED linter can validate overlay consistency

### Recommended ICED Properties

```yaml
# Asymmetric access (adopt from SystemRDL)
fields:
  - name: STATUS
    bits: [7, 0]
    access: read_only
    on_read: clear  # Maps to SystemRDL rclr

  - name: COMMAND  
    bits: [7, 0]
    access: write_only
    on_write: pulse  # Maps to SystemRDL singlepulse

# Overlay (ICED innovation)
register_blocks:
  - name: BIQUAD_COEFFS
    overlay_group: page9_overlay
    overlay_selector:
      register: PAGE_SELECT
      field: BIQUAD_MODE
      value: 1
      
  - name: MIXER_CONFIG
    overlay_group: page9_overlay  
    overlay_selector:
      register: PAGE_SELECT
      field: BIQUAD_MODE
      value: 0
```

---

## Conclusions

### Key Findings

1. **SystemRDL's `alias` is true storage sharing**, not just address aliasing. However, tool support is incomplete.

2. **Mode-dependent overlays are a significant gap** in SystemRDL. The language assumes static address maps and provides no way to express context-dependent interpretation.

3. **Asymmetric access is SystemRDL's strength.** The combination of access types, onread/onwrite actions, and overlapping field patterns provides complete coverage.

### Recommendations

1. **For ICED v0.1.1**: Prioritize overlay support as the key differentiator from SystemRDL.

2. **For asymmetric access**: Adopt SystemRDL's proven patterns rather than inventing new ones.

3. **For validation**: The ICED linter should allow address conflicts within the same overlay group, but require overlay_selector to be defined.

### Confidence Assessment

| Finding | Confidence | Basis |
|---------|------------|-------|
| Alias semantics | HIGH | Official spec + tool docs |
| No overlay support | HIGH | Compiler behavior + GitHub issues |
| Asymmetric access complete | VERY HIGH | Extensive examples + test coverage |
| External workaround validity | HIGH | PeakRDL-regblock documentation |

---

## References

### Official Specification
- Accellera SystemRDL 2.0 Specification (January 2018)
  https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf

### Tool Documentation
- SystemRDL Compiler: https://systemrdl-compiler.readthedocs.io/
- PeakRDL-regblock: https://peakrdl-regblock.readthedocs.io/
- Property Reference: https://systemrdl-compiler.readthedocs.io/en/stable/property_reference.html
- Types API: https://systemrdl-compiler.readthedocs.io/en/stable/api/types.html

### GitHub Resources
- Overlapping arrays issue: https://github.com/SystemRDL/systemrdl-compiler/issues/99
- Spec errata: https://systemrdl-compiler.readthedocs.io/en/stable/dev_notes/rdl_spec_errata.html
- ATXmega SPI example: https://github.com/SystemRDL/systemrdl-compiler/blob/main/examples/atxmega_spi.rdl
- External components: https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html

### Code Examples Analyzed
- systemrdl-compiler/test/rdl_src/overlaps.rdl
- systemrdl-compiler/test/rdl_src/field_access_types.rdl
- systemrdl-compiler/test/rdl_src/property_side_effects.rdl
- PeakRDL-regblock/tests/test_onread_onwrite/regblock.rdl
- PeakRDL-regblock/tests/test_singlepulse/regblock.rdl
