# SystemRDL 2.0 Specification Outline

## Core Purpose

Register description language enabling single-source specification for RTL generation, verification, documentation, and software development across chip lifecycle[1]

## **1. Foundation & Scope**

### Language Purpose

- Formal syntax for register/memory descriptions
- Eliminates multi-view inconsistencies via auto-generation
- Targets: RTL/SystemC generation, verification, documentation, software tools[1]

### Backward Compatibility

- Maintains SystemRDL 1.0 compatibility where possible
- Known incompatibilities documented in Annex C[1]

## **2. Lexical Structure**

### Character Encoding

- UTF-8 support (Unicode beyond ASCII restricted to comments/strings)
- Case-sensitive identifiers (ASCII letters, digits, underscore)[1]

### Tokens

- **Identifiers**: Simple (letter/underscore start) vs escaped (backslash prefix)
- **Keywords**: 50+ reserved terms (field, reg, mem, regfile, addrmap, signal, enum, constraint, etc.)
- **Comments**: Single-line (//) and block (/\* \*/)
- **Numbers**: Decimal, hex (0x), Verilog-style (width'format) - no ambiguous widths
- **Strings**: Double-quoted, RDLFormatCode formatting tags supported[1]

## **3. Type System**

### Primary Types

- **Numeric**: bit, longint (signed/unsigned)
- **Boolean**: true/false
- **String**: UTF-8 text
- **Enumerations**: Named value sets for field encodings
- **References**: Identifier references to component instances[1]

### Aggregate Types

- **Arrays**: Multidimensional (last subscript increments fastest)
- **Structs**: User-defined structures for properties[1]

### Type Rules

- Compatibility checking enforced
- Explicit casting supported[1]

## **4. Expression System**

### Operators

- Assignment (=, +=, etc.)
- Logical/comparison operators
- Bitwise operations[1]

### Evaluation Rules

- Type determination from operands
- Compile-time constant expression resolution[1]

## **5. Component Architecture**

### Structural Components (7 types)

1. **field**: Basic storage element abstraction
2. **reg**: Field collection at single address
3. **mem**: Contiguous memory array
4. **regfile**: Hierarchical register grouping
5. **addrmap**: Software-addressable space organization
6. **signal**: Interconnect wires
7. **enum/constraint**: Non-structural helpers[1]

### Definition Patterns

- **Definitive**: Named reusable type definitions
- **Anonymous**: Single-use inline definitions[1]

### Parameterization

- Verilog-style parameters with defaults
- Override via name during instantiation
- Generated type names for parameter variants (with MD5 hashing)[1]

### Instantiation Rules

- Arrays: Multidimensional support
- Address allocation operators: stride (+=), alignment (%), offset (@)
- Bit range specification for fields/signals[1]

## **6. Field Component (Clause 9)**

### Access Properties

- **Software access**: sw (r, w, rw, rw1, w1), onread/onwrite behaviors
- **Hardware access**: hw (r, w, rw, na), precedence rules
- Access modes: 20+ predefined combinations (e.g., write-1-to-clear, read-to-set)[1]

### Signal Properties

- Hardware interconnects: next, reset, resetsignal
- Signal type specification (activelow, activehigh)[1]

### Counter Features

- Increment/decrement triggers and values
- Saturation: overflow/underflow handling
- Threshold comparisons with interrupts[1]

### Interrupt Properties

- Interrupt types: level, posedge, negedge, bothedge
- Enable/mask/halt mechanisms
- Hierarchical interrupt aggregation
- Sticky vs non-sticky behavior[1]

### Miscellaneous

- Field encodings via enumerations
- Parity/ECC protection
- Volatile/non-volatile classification[1]

## **7. Register Component (Clause 10)**

### Instantiation Types

- **Internal**: Standard register implementation
- **External**: Reference to externally-defined registers
- **Alias**: Multiple access paths to same storage[1]

### Properties

- Register width (regwidth)
- Access width (accesswidth)
- Sharing between components (shared, sharedextbus)[1]

### Field Ordering

- Bit position assignment rules
- Explicit vs automatic positioning
- MSB0 vs LSB0 ordering[1]

## **8. Memory Component (Clause 11)**

### Definition

- Contiguous data element arrays
- Virtual registers/register files for structure
- Memory element size (mementries, memwidth)[1]

### Properties

- Address alignment
- Software/hardware access permissions[1]

## **9. Register File Component (Clause 12)**

### Purpose

- Hierarchical register grouping
- Address space partitioning[1]

### Properties

- Alignment constraints
- Address map organization
- Nested file support[1]

## **10. Address Map Component (Clause 13)**

### Functionality

- Top-level addressable space
- Component address allocation
- Bridge/multi-view support[1]

### Properties

- Address width (addressing)
- Byte/bit ordering (bigendian, littleendian, msb0, lsb0)
- Bridge interface definitions[1]

## **11. Signals (Clause 8)**

### Signal Types

- Input/output direction
- Width specification
- Active level (high/low)[1]

### Usage

- Component interconnect
- Reset/clock distribution
- External interface definition[1]

## **12. Properties System**

### Universal Properties

- name, desc: Identification/documentation
- dontcompare, donttest: Verification control[1]

### Component-Specific

- Each component type has specialized properties
- Property inheritance through hierarchy
- Default property assignments[1]

### User-Defined Properties

- Custom property declaration
- Type specification (primary/aggregate)
- Component type binding
- Value assignment semantics[1]

## **13. Advanced Features**

### Verification Constructs

- **HDL paths**: SystemVerilog/VHDL hierarchical paths
- **Constraints**: Runtime assertions for verification[1]

### Preprocessor

- **Verilog-style**: `include, `define macros
- **Embedded Perl**: Dynamic generation via <% %> syntax
- Nested inclusion limitations[1]

### Reset Handling

- Multiple reset domains
- Active level configuration
- Async/sync reset specification[1]

### Hierarchical Interrupts

- 11 code examples demonstrating patterns
- Enable cascade mechanisms
- Status/mask register coordination[1]

### Bit/Byte Ordering

- MSB0 vs LSB0 bit numbering
- Big-endian vs little-endian byte ordering
- Impact on field positioning[1]

## **14. Annexes**

### Normative

- **Annex B**: Complete BNF grammar (authoritative syntax)
- **Annex D**: Reserved words list
- **Annex E**: Access mode definitions (20+ modes with semantics)
- **Annex G**: Component-property relationship matrix[1]

### Informative

- **Annex A**: Bibliography
- **Annex C**: Backward compatibility notes
- **Annex F**: RDLFormatCode text formatting tags (HTML-like)
- **Annex G**: Property applicability by component type[1]

## **15. Key Design Patterns**

### Scoping Rules

- Hierarchical namespace management
- Property visibility and inheritance
- Parameter scope restrictions[1]

### Component Reuse

- Type definitions with parameters
- Instance arrays for replication
- Cross-component property references[1]

### Documentation Generation

- Embedded text formatting
- Automatic cross-referencing
- Multi-format output support[1]

[1](https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf)
