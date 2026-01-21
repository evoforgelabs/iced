# SystemRDL Overlay and Banking Research - Quick Reference

## Direct Answers to Research Questions

### Q1: How does SystemRDL handle registers at same address with mode-dependent behavior?

**Answer**: SystemRDL **does not natively support** mode-dependent register overlays at the same address. The language compiler actively rejects overlapping register addresses.

**Current mechanisms available:**
- **External Components**: Designer implements custom logic to handle mode interpretation
- **Software Banking**: Use bank selection registers to switch between different register sets at different addresses
- **Conditional Compilation**: `ispresent` property for compile-time mode selection (not runtime)

### Q2: Is there a built-in overlay mechanism?

**Answer**: **No**. SystemRDL 2.0 has no built-in "overlay" concept.

**What exists instead:**
- External component infrastructure for custom implementations
- Memory (`mem`) components for structured storage
- Register arrays for multiple instances
- Regfile groupings for logical organization

**Key limitation**: All mechanisms assume static address mapping.

### Q3: What is "mem" component used for?

**Purpose**: Memory arrays with optional internal register structure.

**Syntax example:**
```systemrdl
mem data_buffer[1024] @0x1000 {
    reg { field {} status[7:0]; } status_reg;
    reg { field {} data[31:0]; } data_reg;
};
```

**Use cases:**
- Large storage regions
- Structured memory with metadata
- Memory-mapped storage with register-like access

**Limitations:**
- Static structure
- Not designed for mode-dependent overlays
- Cannot dynamically change interpretation

### Q4: Any "bridge" or "external" mechanisms?

**Answer**: Yes, **External Components**.

**Syntax:**
```systemrdl
external reg my_overlay_reg @0x2000;
external mem my_ext_mem @0x3000;
external addrmap my_ext_block @0x4000;
```

**Hardware Interface Generated:**
- **Request signals**: `hwif_out.req`, `hwif_out.req_is_wr`, `hwif_out.wr_data`, `hwif_out.wr_biten`
- **Response signals**: `hwif_in.rd_ack`, `hwif_in.rd_data`, `hwif_in.wr_ack`

**Use for overlays:**
- Designer implements mode multiplexing in hardware
- Software sets mode via separate registers
- External register handles interpretation based on mode

## Mechanism Summary

| Mechanism | Same Address? | Dynamic? | Complexity | Recommendation |
|-----------|---------------|----------|------------|----------------|
| Built-in overlay | ❌ No | - | - | Not available |
| External component | ✅ Yes | Yes (hw) | High | Use with custom logic |
| Software banking | ❌ No | Yes (sw) | Medium | Different addresses |
| Conditional compile | ❌ No | No (build) | Low | Static modes only |
| Bit-field encoding | ✅ Yes | No | Low | Same register, different fields |

## Workaround Patterns

### Pattern 1: External Component with Mode Multiplexing
```systemrdl
// Define mode control
reg { field {} mode[1:0]; } mode_select @0x0;

// External register handles mode interpretation
external reg overlay_reg @0x100 {
    // Hardware monitors mode_select and routes accordingly
};
```

### Pattern 2: Software-Managed Banking (Recommended)
```systemrdl
// Bank selection
reg { field {} bank[1:0]; } bank_sel @0x0;

// Banked registers at different addresses
reg { field {} value[31:0]; } bank_0_reg @0x100;
reg { field {} value[31:0]; } bank_1_reg @0x200;
reg { field {} value[31:0]; } bank_2_reg @0x300;
reg { field {} value[31:0]; } bank_3_reg @0x400;

// Software: write bank_sel.bank, then access bank-specific address
```

### Pattern 3: Compile-Time Variants
```systemrdl
reg { field {} overlay[31:0]; } overlay_reg @0x500 {
    ispresent = (CHIP_MODE == MODE_OVERLAY);
};

reg { field {} standard[31:0]; } standard_reg @0x500 {
    ispresent = (CHIP_MODE == MODE_STANDARD);
};
```

## SystemRDL Specification References

- **Official Spec**: SystemRDL 2.0 (January 2018)
  - https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf

- **Compiler Docs**: https://systemrdl-compiler.readthedocs.io/

- **External Components**: https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html

- **Known Issues**: 
  - GitHub #99: Overlapping reg arrays rejected
  - GitHub #8: Regfile interleaving validation

## ICED Implementation Recommendations

For ICED v0.1.1 overlay support:

1. **Define custom properties** for overlay metadata:
   - `overlay_group` - groups related overlay registers
   - `overlay_selector` - specifies mode selection mechanism

2. **Implement validation rules** that:
   - Allow same addresses within overlay groups
   - Require overlay selector definition for overlay groups
   - Check for proper mode switching mechanisms

3. **Generate external components** for mode-dependent interpretation
4. **Document banking patterns** for same-address scenarios
5. **Create examples** showing overlay vs. banking approaches

## Key Takeaways

1. SystemRDL does not natively support mode-dependent overlays at same address
2. External components provide the most flexible mechanism for custom overlay logic
3. Software banking is the practical alternative for most use cases
4. Address conflicts are enforced by the compiler - no built-in exception
5. ICED must define its own overlay semantics on top of SystemRDL foundations

---

**Research Date**: 2026-01-11  
**Focus**: SystemRDL 2.0 overlay and banking mechanisms  
**Conclusion**: SystemRDL lacks built-in overlay support; use external components or software banking patterns