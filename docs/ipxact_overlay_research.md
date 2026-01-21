# IP-XACT (IEEE 1685) Register Overlay and Banking Mechanisms Research

**Date:** January 11, 2025  
**Research Focus:** Register description format for mode-dependent register behavior and alternate register groups

## 1. IP-XACT Overlay and Banking Mechanisms

### 1.1 Key Schema Elements

IP-XACT (IEEE 1685-2014 and 1685-2022) provides specific XML schema elements for handling register banking, overlays, and alternate register interpretations:

**Core Elements Found in memoryMap.xsd:**

| Element | Purpose | Max Occurrence |
|---------|---------|----------------|
| `dim` | Dimensions a register array | unbounded |
| `alternateRegisters` | Container for alternate register definitions | 1 per register |
| `alternateRegister` | Individual alternate register definition | unbounded |
| `alternateGroups` | Groups alternate registers by mode/usage | unbounded |
| `alternateGroup` | Named group identifier | unbounded |

### 1.2 XML Syntax Examples

**Register Array with Dimensions:**
```xml
<ipxact:register>
  <ipxact:name>channel_config</ipxact:name>
  <ipxact:addressOffset>0x100</ipxact:addressOffset>
  <ipxact:dim>16</ipxact:dim>
  <ipxact:registerDefinition>
    <!-- register fields -->
  </ipxact:registerDefinition>
</ipxact:register>
```

**Alternate Registers (Same Address, Different Interpretations):**
```xml
<ipxact:register>
  <ipxact:name>page_select</ipxact:name>
  <ipxact:addressOffset>0x200</ipxact:addressOffset>
  
  <ipxact:alternateRegisters>
    <ipxact:alternateRegister>
      <ipxact:name>page9_biquad_config</ipxact:name>
      <ipxact:alternateGroups>
        <ipxact:alternateGroup>page9_biquad</ipxact:alternateGroup>
      </ipxact:alternateGroups>
      <ipxact:registerDefinition>
        <!-- biquad-specific fields -->
      </ipxact:registerDefinition>
    </ipxact:alternateRegister>
    
    <ipxact:alternateRegister>
      <ipxact:name>page9_mixer_config</ipxact:name>
      <ipxact:alternateGroups>
        <ipxact:alternateGroup>page9_mixer</ipxact:alternateGroup>
      </ipxact:alternateGroups>
      <ipxact:registerDefinition>
        <!-- mixer-specific fields -->
      </ipxact:registerDefinition>
    </ipxact:alternateRegister>
  </ipxact:alternateRegisters>
</ipxact:register>
```

**Alternate Groups for Mode Selection:**
```xml
<ipxact:alternateGroup>
  <ipxact:name>bypass_mode</ipxact:name>
  <ipxact:mode>bypass</ipxact:mode>
</ipxact:alternateGroup>

<ipxact:alternateGroup>
  <ipxact:name>processing_mode</ipxact:name>
  <ipxact:mode>process</ipxact:mode>
</ipxact:alternateGroup>
```

## 2. Mode-Dependent Register Behavior

### 2.1 How Mode Selection Works

IP-XACT handles mode-dependent registers through the `alternateGroups` mechanism:

1. **Group Identification:** Each alternate register can belong to one or more named groups using `alternateGroup` elements
2. **Mode Association:** Groups can be associated with specific operational modes via attributes
3. **Selection Mechanism:** Tools interpret the group membership to determine which register interpretation is active

### 2.2 Schema Documentation

From the IP-XACT 1685-2014 memoryMap.xsd schema:

```
<xs:documentation>
Identifier name used to indicate that multiple register elements 
contain the exact same address and overlapping fields when the 
alternateGroups are not used.
</xs:documentation>
```

### 2.3 Key Constraints

- **Address Space Sharing:** Alternate registers at the same address share the physical register space
- **Field Overlap Rules:** Multiple registers at same address with different interpretations must use alternateGroups
- **Validation:** IP-XACT defines semantic consistency rules (SCR) for overlay validation

## 3. Comparison with SystemRDL

### 3.1 SystemRDL Overlay Handling

SystemRDL (Accellera 2.0) handles similar concepts differently:

| Feature | SystemRDL | IP-XACT |
|---------|-----------|---------|
| Register Arrays | `reg` with `incaddr` property | `dim` element |
| Alternate Interpretations | `alias` registers | `alternateRegisters` |
| Mode Selection | `component` properties | `alternateGroups` |
| Overlap Resolution | Address map constraints | SCR validation rules |

### 3.2 SystemRDL Example Patterns

**SystemRDL Register with Aliasing:**
```systemrdl
reg my_reg {
  field A { bits = 8; };
  field B { bits = 8; };
};

// Alternate interpretation via alias
reg my_reg_alt = my_reg @ {
  field A { bits = 4; reset = 0x5; };
  field B { bits = 4; };
};
```

### 3.3 Key Differences

1. **Syntax Approach:**
   - **IP-XACT:** Declarative XML with explicit `alternateRegisters` container
   - **SystemRDL:** Procedural aliasing with reference-based definitions

2. **Validation:**
   - **IP-XACT:** Uses Semantic Consistency Rules (SCR) for overlap validation
   - **SystemRDL:** Uses compiler-time address map validation

3. **Mode Handling:**
   - **IP-XACT:** Group-based with tool-specific interpretation
   - **SystemRDL:** Property-based with explicit `usage` constraints

### 3.4 Conversion Considerations

When converting between formats:
- IP-XACT `alternateGroups` → SystemRDL `component` properties
- IP-XACT `alternateRegisters` → SystemRDL `alias` declarations
- Both support register arrays via different mechanisms

## 4. Validation Mechanisms

### 4.1 IP-XACT Semantic Consistency Rules (SCR)

The IP-XACT standard defines validation rules for overlay handling:

1. **Overlap Detection:** SCR requires that registers with overlapping addresses must use `alternateGroups`
2. **Group Uniqueness:** Each `alternateRegister` must have unique `alternateGroup` membership
3. **Address Conflict Resolution:** Explicit rules for handling same-address different-interpretation scenarios

### 4.2 Validation Examples

**Valid Overlay Structure:**
```xml
<!-- Same address, different groups, validated -->
<register address="0x100">
  <alternateGroups>
    <group>mode_a</group>
  </alternateGroups>
</register>

<register address="0x100">
  <alternateGroups>
    <group>mode_b</group>
  </alternateGroups>
</register>
```

**Invalid (No Grouping):**
```xml
<!-- Same address, no alternateGroups - SCR violation -->
<register address="0x100">
  <!-- interpretation A -->
</register>

<register address="0x100">
  <!-- interpretation B - CONFLICT -->
</register>
```

## 5. Practical Applications

### 5.1 Dual-Purpose Register Space

Common use case: Audio codec registers with page-based access (like TAC5212):

```xml
<!-- Page 9 - Biquad Configuration Mode -->
<register address="0x200">
  <alternateGroups>
    <group>page9_biquad</group>
  </alternateGroups>
  <fields>
    <field>
      <name>b0_coef</name>
      <bitRange>[15:0]</bitRange>
    </field>
  </fields>
</register>

<!-- Page 9 - Mixer Configuration Mode -->
<register address="0x200">
  <alternateGroups>
    <group>page9_mixer</group>
  </alternateGroups>
  <fields>
    <field>
      <name>mix_gain</name>
      <bitRange>[15:0]</bitRange>
    </field>
  </fields>
</register>
```

### 5.2 Mode-Based Register Banking

```xml
<!-- Bypass Mode Registers -->
<register address="0x300">
  <alternateGroups>
    <group>normal_operation</group>
  </alternateGroups>
  <!-- normal path fields -->
</register>

<!-- Test Mode Registers -->
<register address="0x300">
  <alternateGroups>
    <group>test_mode</group>
  </alternateGroups>
  <!-- test/debug fields -->
</register>
```

## 6. Source References

### 6.1 Standards Documents

1. **IEEE 1685-2022 Standard**
   - URL: https://ieeexplore.ieee.org/iel7/10054518/10054519/10054520.pdf
   - Description: Current IEEE standard for IP-XACT

2. **IEEE 1685-2014 Standard**
   - URL: https://ieeexplore.ieee.org/document/6898803/
   - Description: Previous version, widely implemented

### 6.2 Schema Files

3. **IP-XACT 1685-2014 Schema (memoryMap.xsd)**
   - URL: http://www.accellera.org/XMLSchema/IPXACT/1685-2014/memoryMap.xsd
   - Description: XML schema defining register and alternate register structures

4. **IP-XACT 1685-2022-VE-1.0 Schema**
   - URL: http://www.accellera.org/XMLSchema/IPXACT/1685-2022-VE-1.0/
   - Description: Vendor Extension schema for IP-XACT 2022

### 6.3 User Guides and Documentation

5. **IP-XACT User Guide (2022)**
   - URL: https://www.accellera.org/images/downloads/standards/ip-xact/IPXACT-2022_user_guide.pdf
   - Description: Official Accellera user guide with implementation guidance

6. **IP-XACT at DAC 2011 Presentation**
   - URL: https://accellera.org/images/activities/committees/ip-xact/IP-XACT-at-DAC2011-06072011.pdf
   - Description: Overview of standard features including alternate registers

### 6.4 Comparison Resources

7. **SystemRDL 2.0 Specification**
   - URL: https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf
   - Description: SystemRDL specification for comparison

8. **PeakRDL SystemRDL Compiler**
   - URL: https://github.com/SystemRDL/systemrdl-compiler
   - Description: Open-source SystemRDL compiler with documentation

### 6.5 Implementation Examples

9. **IP-XACT Sample Component**
   - URL: https://github.com/tudortimi/ipxact/blob/master/tests/ieee/xml/SampleComponent.xml
   - Description: Example IP-XACT component with register definitions

10. **IP-XACT vs SystemRDL Comparison (Agnisys)**
    - URL: https://www.agnisys.com/private/newsletter-2019-q1/
    - Description: Industry comparison of register description formats

## 7. Summary

### 7.1 Key Findings

1. **IP-XACT does have overlay support** through `alternateRegisters` and `alternateGroups` elements
2. **Mode selection works** via named group associations with explicit tool support
3. **Validation is standardized** through Semantic Consistency Rules in the IEEE specification
4. **SystemRDL handles similar patterns** but with different syntax (alias-based vs. group-based)

### 7.2 Element Reference Summary

| Element | Purpose | Schema Location |
|---------|---------|-----------------|
| `dim` | Register array dimensions | memoryMap.xsd |
| `alternateRegisters` | Container for alternate interpretations | memoryMap.xsd |
| `alternateRegister` | Individual alternate definition | memoryMap.xsd |
| `alternateGroups` | Mode/group association container | memoryMap.xsd |
| `alternateGroup` | Named mode identifier | memoryMap.xsd |

### 7.3 Recommendation for ICED Overlay Design

Based on this research, the ICED overlay design should:
- Use similar `overlay_group` naming pattern as IP-XACT `alternateGroups`
- Implement validation rules similar to IP-XACT SCR for overlap detection
- Consider SystemRDL alias patterns for inspiration on alternate interpretation syntax
- Design for compatibility with tools that may import/export IP-XACT format

---

**Document Version:** 1.0  
**Research Status:** Complete  
**Next Steps:** Review ICED v0.1.1 schema against IP-XACT patterns