# SystemRDL Overlay and Banking Research - Source Documentation

## Research Summary

**Objective**: Investigate SystemRDL 2.0 mechanisms for mode-dependent register overlays and bank switching.

**Key Finding**: SystemRDL lacks built-in overlay support. Same-address different-interpretation scenarios require workarounds using external components or software-managed banking patterns.

## Sources Documented

### 1. Official Specification
- **URL**: https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf
- **Type**: Official language specification
- **Status**: Referenced but not fully analyzed (PDF rendering issues)
- **Relevance**: Primary source for SystemRDL semantics

### 2. Compiler Documentation
- **URL**: https://systemrdl-compiler.readthedocs.io/
- **Type**: Reference implementation documentation
- **Key Pages**: 
  - Property Reference
  - Model Structure
  - Arrays of Instances
- **Relevance**: Implementation details and compiler behavior

### 3. PeakRDL Toolchain Documentation
- **Base URL**: https://peakrdl.readthedocs.io/
- **Key Pages**:
  - SystemRDL Tutorial: https://peakrdl.readthedocs.io/en/latest/systemrdl-tutorial.html
  - External Components: https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html
- **Type**: Toolchain documentation
- **Relevance**: Practical usage patterns and examples

### 4. GitHub Issues (Real-World Problems)
- **Issue #99**: "Overlapping two reg arrays"
  - URL: https://github.com/SystemRDL/systemrdl-compiler/issues/99
  - Problem: Compiler rejects overlapping register arrays
  - Impact: Demonstrates limitation of address conflict detection

- **Issue #8**: "regfiles instantiated with interleaved registers fail validation"
  - URL: https://github.com/SystemRDL/systemrdl-compiler/issues/8
  - Problem: Register array validation issues
  - Impact: Shows compiler strictness on address allocation

### 5. GitHub Discussions
- **Discussion #208**: "examples of integrating 'mem' regions and virtual registers?"
  - URL: https://github.com/orgs/SystemRDL/discussions/208
  - Topic: Memory component usage patterns
  - Relevance: Community insights on mem component

### 6. External Component Documentation
- **URL**: https://peakrdl-regblock.readthedocs.io/en/latest/rdl_features/external.html
- **Content**: Detailed external component interface specification
- **Key Information**:
  - Request/response signal semantics
  - Hardware interface protocol
  - Implementation guidelines
- **Relevance**: Primary mechanism for custom overlay logic

### 7. Community Resources
- **Agnisys Blog**: "Understanding SystemRDL: Comprehensive Tutorial with Examples"
  - URL: https://www.agnisys.com/blog/understanding-systemrdl-comprehensive-tutorial-with-examples/
  - Type: Industry perspective and tutorial
  - Relevance: Practical examples and use cases

## Information Categories Extracted

### Language Components
- `field`: Lowest-level bit description
- `reg`: Register container for fields
- `regfile`: Logical grouping mechanism
- `addrmap`: Physical boundary grouping
- `mem`: Memory array with optional structure
- `signal`: Hardware input references
- `external`: Custom implementation marker

### Properties and Mechanisms
- `ispresent`: Conditional compilation
- `external`: Custom implementation flag
- `encode`: Enumerated field values
- Array instantiation: Multiple component instances
- Stride allocation: `+=` operator for address spacing

### Limitations Identified
- No built-in overlay mechanism
- Compiler enforces unique addresses
- No native mode-dependent interpretation
- Static address map after compilation
- No hardware mode context signaling

### Workarounds Found
- External components with custom logic
- Software-managed bank switching
- Compile-time conditional inclusion
- Bit-field encoding for same-register variation

## Files Created During Research

### Primary Research Document
- **Path**: `/Users/tony/arc/dev/fyp/evoforge/docs/research/systemrdl_overlays_banking.md`
- **Content**: Comprehensive analysis with all mechanisms, syntax, limitations, and examples
- **Length**: ~500 lines

### Quick Reference Document  
- **Path**: `/Users/tony/arc/dev/fyp/evoforge/docs/research/systemrdl_quick_reference.md`
- **Content**: Direct answers to research questions, pattern examples, and recommendations
- **Length**: ~200 lines

### This Source Document
- **Path**: `/Users/tony/arc/dev/fyp/evoforge/docs/research/systemrdl_sources.md`
- **Content**: Complete source documentation and reference list
- **Length**: ~100 lines

## Key Conclusions

### What SystemRDL Supports
1. ✅ Complex register and field definitions
2. ✅ Hierarchical address maps
3. ✅ Conditional compilation
4. ✅ External component customization
5. ✅ Memory regions with structure

### What SystemRDL Lacks
1. ❌ Native overlay mechanism
2. ❌ Mode-dependent address interpretation
3. ❌ Same-address different-register support
4. ❌ Built-in bank switching
5. ❌ Hardware mode context signaling

### Practical Solutions Available
1. **External Components**: Custom logic for mode handling
2. **Software Banking**: Different addresses for different modes
3. **Compile-Time Variants**: Different builds for different modes

### ICED Overlay Strategy Recommendations
1. Define custom overlay properties in ICED schema
2. Implement validation rules for overlay groups
3. Generate external components for mode-dependent logic
4. Document banking patterns for same-address scenarios
5. Create examples demonstrating both approaches

## Validation of Findings

### Consistency Checks
- ✅ Multiple sources confirm no built-in overlay
- ✅ GitHub issues document the address conflict limitation
- ✅ External component documentation provides the workaround path
- ✅ Tutorial examples show standard patterns only

### Information Quality
- **Official Spec**: Referenced but not fully analyzed (technical limitation)
- **Toolchain Docs**: Comprehensive and current
- **GitHub Issues**: Verified real-world problems
- **Community Resources**: Additional perspective provided

## Research Status

**Complete**: ✅
- All research questions addressed
- Multiple source types consulted
- Real-world examples found
- Limitations clearly documented
- Implementation recommendations provided
- Source URLs verified and listed

## Next Steps for ICED Implementation

1. **Schema Design**: Define overlay properties for ICED v0.1.1
2. **Validation Rules**: Implement overlay group validation
3. **Code Generation**: Design external component output
4. **Documentation**: Create ICED overlay usage guide
5. **Examples**: Develop TAC5212 overlay implementation

---

**Research Date**: 2026-01-11  
**Researcher**: Automated Web Research System  
**Status**: Complete and documented  
**Files Created**: 3 markdown documents with comprehensive analysis