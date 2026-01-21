# ICED Specification

**Version:** v0.1.2  
**Status:** Current implementation  
**Last Updated: 2026-01-11**

---

## Introduction

ICED (IC Evaluation Configuration & Description) is a declarative YAML-based format for describing integrated circuits. Used by the evoforge ecosystem for IC register maps and evaluation sequences.

## Design Goals

1. **Universal** - Support I2C, SPI, JESD204B, PDM, I2S/TDM, and custom protocols
2. **Declarative** - Describe "what" not "how"
3. **Template-based** - Parametric templates for device families
4. **Composable** - Protocol library and template inheritance
5. **Type-safe** - Strongly-typed template parameters
6. **Human-readable** - Engineers can write/edit without programming

---

## Architecture Overview

ICED uses a three-layer architecture:

```
┌─────────────────────────────────────────────────────────┐
│ LAYER 1: Protocol Library                               │
│ (ice:std/protocols/i2c, spi, jesd204b, etc.)            │
│ - I2C, SPI, JESD204B, I2S/TDM, PDM definitions          │
│ - Timing parameters, signal definitions                 │
│ - Reusable across all devices                           │
└─────────────────────────────────────────────────────────┘
                        ↑ imports
┌─────────────────────────────────────────────────────────┐
│ LAYER 2: Device Family Templates (Future)              │
│ (ice-registry:templates/ti/tac5xxx)             │
│ - Parametric templates with type checking              │
│ - Common register maps, interfaces                     │
│ - Template parameters (channels, features, etc.)       │
└─────────────────────────────────────────────────────────┘
                        ↑ imports
┌─────────────────────────────────────────────────────────┐
│ LAYER 3: Device-Specific Files                         │
│ (ice-registry:devices/adi/ad9152)               │
│ - Template instantiation with parameters               │
│ - Device-specific overrides and additions              │
│ - Concrete pin assignments                             │
└─────────────────────────────────────────────────────────┘
```

---

## File Structure

### Root Structure

```yaml
iced_version: "0.1.0" # Required: ICED version

imports: # Optional: Import protocol/template files
  - "ice:std/protocols/i2c"
  - "ice-registry:templates/ti/tac5xxx"

device: # Required: Device information
  metadata: { ... }
  classification: { ... }
  compatibility: { ... }
  template_instantiation: { ... }

interfaces: [...] # Optional: Communication interfaces

pins: { ... } # Optional: Pin definitions

register_map: { ... } # Optional: Register definitions

functional_blocks: [...] # Optional: Functional block descriptions

power_management: { ... } # Optional: Power supply requirements

sequences: [...] # Optional: Command sequences

constraints: [...] # Optional: Validation constraints

features: [...] # Optional: Feature descriptions
```

---

## Section Definitions

### 1. `iced_version` (Required)

Version of the ICED specification this file conforms to.

```yaml
iced_version: "0.1.0"
```

**Format**: Semantic versioning (major.minor.patch)  
**Current Version**: 0.1.0

---

### 2. `imports` (Optional)

List of ICED files to import. Imports are processed in order:

1. Protocol definitions
2. Templates
3. Device-specific overrides

```yaml
imports:
  - "../protocols/iced_protocols_v1.0.yaml"
  - "../templates/ti_tac5xxx_template_v1.0.yaml"
```

**Path Resolution**: Relative to the current ICED file

---

### 3. `device` (Required)

Core device information and classification.

```yaml
device:
  metadata:
    part_number: "TAC5212" # Required: Full part number
    vendor: "Texas Instruments" # Required: Manufacturer name
    vendor_id: "TI" # Optional: Short vendor code
    family: "TAC5xxx" # Optional: Device family
    variant: "High-Performance" # Optional: Device variant

    datasheet_reference: # Optional: Datasheet information
      document_id: "SLASF23A"
      title: "TAC5212 Ultra-High-Performance Stereo Audio Codec"
      revision: "January 2025"
      date: "2025-01-01"
      url: "https://www.ti.com/lit/ds/symlink/tac5212.pdf"
      pages_total: 156

    package: # Optional: Package information
      type: "VQFN" # Package type
      pins: 24 # Pin count
      pitch_mm: 0.5 # Pin pitch
      dimensions:
        length_mm: 4.0
        width_mm: 4.0
        height_mm: 0.9
      thermal_pad: true
      thermal_pad_connection: "GND"

    ordering_information: # Optional: Ordering codes
      - part: "TAC5212IRGZT"
        temp_range: "-40°C to 85°C"
        package: "VQFN-24"

  classification:
    category: "AUDIO_CODEC" # Required: Device category
    sub_category: "ADC_DAC_STEREO" # Optional: Subcategory
    application_domain: # Optional: Target applications
      - "PROFESSIONAL_AUDIO"
      - "INDUSTRIAL"

  compatibility: # Optional: Compatibility info
    pin_to_pin_with: ["TAC5112", "TAC5211"]
    drop_in_upgrade_from: ["TAC5112"]
    register_compatible: true

  template_instantiation: # Optional: Template usage
    base_template: "ti_tac5xxx_audio_codec"
    template_version: "0.1.0"
    parameters: # Template parameter values
      part_number: "TAC5212"
      adc_channels: 2
      dac_channels: 4
      adc_dynamic_range_db: 119.0
      has_pdm_interface: true
```

---

### 4. `interfaces` (Optional)

Communication interface definitions with protocol references.

```yaml
interfaces:
  - interface_id: "control_i2c" # Unique interface identifier
    interface_name: "I2C Control Interface"
    interface_type: "I2C" # Protocol type
    protocol_reference: "i2c_um10204" # References protocol library
    role: "TARGET" # CONTROLLER or TARGET

    protocol_configuration: # Protocol-specific config
      supported_modes: ["standard_mode", "fast_mode", "fast_mode_plus"]
      default_mode: "fast_mode"

    addressing: # Addressing scheme
      width: 7 # 7-bit or 10-bit
      base_addresses:
        addr_pin_low: 0x18
        addr_pin_high: 0x19
      address_select_pin: "ADDR"

    electrical: # Electrical characteristics
      supply_voltage_ref: "IOVDD"
      logic_levels:
        vil_formula: "0.3 × IOVDD"
        vih_formula: "0.7 × IOVDD"

    timing: # Timing parameters (overrides)
      spike_suppression_ns: 50

    pins: # Signal pins
      - signal_name: "SCL"
        direction: "INPUT"
        description: "I2C clock input"
      - signal_name: "SDA"
        direction: "BIDIRECTIONAL"
```

#### Common Interface Types

| Type       | Description                 | Protocol Reference |
| ---------- | --------------------------- | ------------------ |
| `I2C`      | Inter-Integrated Circuit    | `i2c_um10204`      |
| `SPI`      | Serial Peripheral Interface | `spi_standard`     |
| `JESD204B` | JESD204B Serial Interface   | `jesd204b`         |
| `I2S_TDM`  | Audio Serial Interface      | `i2s_tdm`          |
| `PDM`      | Pulse Density Modulation    | `pdm_digital_mic`  |

---

### 5. `pins` (Optional)

Physical pin definitions and groupings.

```yaml
pins:
  total_count: 56
  package_type: "56-Lead LFCSP"

  pin_groups:
    - group_name: "DAC_OUTPUTS"
      pins:
        - pin: 53
          signal: "IOUT+"
          type: "ANALOG_OUTPUT"
          full_scale_current_ma: 4.04
        - pin: 52
          signal: "IOUT-"
          type: "ANALOG_OUTPUT"

    - group_name: "POWER"
      pins:
        - pin: 43
          signal: "AVDD33"
          voltage_v: 3.3
        - pin: 11
          signal: "DVDD12"
          voltage_v: 1.2
```

---

### 6. `register_map` (Optional)

Register address space and register definitions. ICED uses a hierarchical address block structure inspired by SystemRDL's component model (addrmap → regfile → reg → field).

#### Structure Overview

```yaml
register_map:
  addressing:
    address_width_bits: 8 # Register address width
    data_width_bits: 8 # Data width per register
    page_based: true # Enable paged addressing
    pages_total: 256 # Total number of pages
    default_page: 0 # Default page on reset
    access_method: "I2C_PAGED" # I2C_PAGED, I2C_DIRECT, SPI_DIRECT
    byte_order: "little_endian" # Optional: little_endian, big_endian
    bit_order: "lsb0" # Optional: lsb0, msb0

  page_select_register: # Page selection register (if paged)
    name: "PAGE"
    address: 0x00
    access: "RW"
    reset_value: 0x00
    description: "Page select register"

  address_blocks: # Standardized array of address blocks
    - name: "Device Control Block" # Human-readable block name
      page: 0 # Page number (if paged)
      base_address: 0x00 # Block starting address
      size_bytes: 16 # Optional: block size
      description: "Core device control registers"

      registers:
        - name: "SW_RESET"
          address: 0x01
          width_bits: 8 # Optional: register width override
          access: "RW" # Register-level access mode
          reset_value: 0x00
          reset_type: "ASYNC" # Optional: ASYNC, SYNC, POWER_ON
          description: "Software reset register"

          fields: # Bit field definitions
            - name: "SW_RESET"
              bit_range: "0" # Single bit or range "7:4"
              access: "RW" # Field-level access (overrides register)
              reset_value: 0
              description: "Software reset (self-clearing)"
              modifiers: ["SELF_CLEARING"]
              onwrite: "SELF_CLEAR" # Optional: behavior on write

            - name: "ADC_MODE"
              bit_range: "7:6"
              access: "RW"
              reset_value: 0
              description: "ADC operation mode"
              enums:
                - value: 0
                  name: "SHUTDOWN"
                  description: "ADC powered down"
                - value: 1
                  name: "SINGLE_ENDED"
                  description: "Single-ended mode"
                - value: 2
                  name: "DIFFERENTIAL"
                  description: "Differential mode"

    - name: "ADC Configuration Block"
      page: 1
      base_address: 0x00
      size_bytes: 32
      registers:
        # Additional registers...
```

#### SystemRDL Mapping

ICED's register map structure maps to SystemRDL 2.0 concepts as follows:

| ICED Concept                    | SystemRDL Equivalent       | Description                    |
| ------------------------------- | -------------------------- | ------------------------------ |
| `register_map`                  | `addrmap`                  | Top-level addressable space    |
| `address_blocks[]`              | `regfile`                  | Hierarchical register grouping |
| `registers[]`                   | `reg`                      | Register at single address     |
| `fields[]`                      | `field`                    | Bit field within register      |
| `addressing.address_width_bits` | `addressing` property      | Address space width            |
| `addressing.byte_order`         | `bigendian`/`littleendian` | Byte ordering                  |
| `addressing.bit_order`          | `msb0`/`lsb0`              | Bit numbering direction        |
| `register.width_bits`           | `regwidth`                 | Register width in bits         |
| `register.reset_type`           | Reset signal properties    | Reset behavior specification   |
| `field.onread`                  | `onread` property          | Read side-effect behavior      |
| `field.onwrite`                 | `onwrite` property         | Write side-effect behavior     |

#### Register Access Modes

Standard access modes (compatible with SystemRDL Annex E):

| Mode   | Description           | Software             | Hardware   | Can Read | Can Write |
| ------ | --------------------- | -------------------- | ---------- | -------- | --------- |
| `R`    | Read-only             | Read                 | Write      | ✅       | ❌        |
| `W`    | Write-only            | Write                | Read       | ❌       | ✅        |
| `RW`   | Read-write            | Read/Write           | Read/Write | ✅       | ✅        |
| `RC`   | Read-to-clear         | Read (clears)        | Write      | ✅       | ❌        |
| `WC`   | Write-to-clear        | Write (clears)       | Read       | ❌       | ✅        |
| `RW1C` | Write-1-to-clear      | Read, Write-1-clears | Write      | ✅       | ✅        |
| `RW1S` | Write-1-to-set        | Read, Write-1-sets   | Write      | ✅       | ✅        |
| `W1C`  | Write-1-to-clear only | Write-1-clears       | Read       | ❌       | ✅        |
| `W1S`  | Write-1-to-set only   | Write-1-sets         | Read       | ❌       | ✅        |
| `RO`   | Read-only (strict)    | Read                 | Write      | ✅       | ❌        |
| `WO`   | Write-only (strict)   | Write                | Read       | ❌       | ✅        |

**Implementation Note**: The `evo` library's `RegisterValidator::can_read()` and `RegisterValidator::can_write()` functions implement these access mode rules for runtime validation.

#### Hardware Access Mode (v0.1.1)

ICED v0.1.1 introduces `hw_access` to model how hardware (not software) interacts with a field. This is separate from the `access` property which defines software access.

| hw_access | Description | Use Case |
|-----------|-------------|----------|
| `R` | Hardware can only read | Configuration registers |
| `W` | Hardware can only write | Status/interrupt flags |
| `RW` | Hardware can read and write | Shared control/status |
| `RO` | Read-only (alias for R) | Configuration |
| `WO` | Write-only (alias for W) | Status |
| `NA` | Not accessible by hardware | Software-only registers |

##### Common SW/HW Access Combinations

| SW Access | HW Access | Description | Example |
|-----------|-----------|-------------|---------|
| RO | WO | HW writes, SW reads | Status flags, interrupt pending |
| WO | RO | SW writes, HW reads | Command triggers, configuration |
| RW | RO | SW read/write, HW reads | Configuration registers |
| RO | RW | SW reads, HW read/write | HW-controlled status |
| RW | RW | Both can read/write | Shared registers |

##### Example: Hardware Access

```yaml
fields:
  - name: "STATUS_FLAG"
    bit_range: "0"
    access: "RO"           # Software: read-only
    hw_access: "WO"        # Hardware: write-only (HW sets, SW reads)
    description: "Interrupt status flag (set by hardware, cleared by SW read)"
    
  - name: "COMMAND"
    bit_range: "7:4"
    access: "WO"           # Software: write-only
    hw_access: "RO"        # Hardware: read-only (SW writes, HW reads)
    description: "Command register (written by SW, executed by HW)"
```

#### Register Overlays (v0.1.1)

ICED v0.1.1 introduces overlay support for registers where the same address has different interpretations depending on device mode. This is common in audio codecs, bank-switched memories, and debug/normal mode register spaces.

**No other register description format (SystemRDL, IP-XACT, CMSIS-SVD) provides explicit mode selector linking.**

##### Overlay Properties

| Property | Level | Type | Required | Description |
|----------|-------|------|----------|-------------|
| `overlay_group` | address_block | string | No | Groups blocks sharing address space |
| `overlay_selector` | address_block | object | If overlay_group set | What controls interpretation |

##### overlay_selector Object

```yaml
overlay_selector:
  register: string     # Required: Register controlling selection
  field: string        # Optional: Specific field (omit for whole register)
  value: int           # Required: Value that activates this overlay
```

##### Example: Mode-Dependent Registers

The TAC5212 audio codec Page 9 has registers that function as either biquad coefficients or mixer configuration depending on DSP_CTRL.BIQUAD_MODE:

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
      overlay_group: "page9_dsp_space"      # Same group = shared address space
      overlay_selector:
        register: "DSP_CTRL"
        field: "BIQUAD_MODE"
        value: 1                             # Active when BIQUAD_MODE=1
      description: "Biquad filter coefficients (when BIQUAD_MODE=1)"
      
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

    # Mixer interpretation of Page 9 (same addresses!)
    - name: "Page 9 Mixer Configuration"
      page: 9
      base_address: 0x08                     # Same base address - allowed!
      size_bytes: 120
      overlay_group: "page9_dsp_space"       # Same group
      overlay_selector:
        register: "DSP_CTRL"
        field: "BIQUAD_MODE"
        value: 0                             # Active when BIQUAD_MODE=0
      description: "Mixer configuration registers (when BIQUAD_MODE=0)"
      
      registers:
        - name: "MIXER_GAIN_CH1"
          address: 0x08
          width_bits: 16
          access: "RW"
          description: "Channel 1 mixer gain"
```

##### Overlay Validation Rules

| Code | Severity | Description |
|------|----------|-------------|
| E060 | Error | `overlay_group` requires `overlay_selector` |
| E061 | Error | `overlay_selector.value` must be unique within group |
| E062 | Error | `overlay_selector.register` must exist |
| E063 | Error | `overlay_selector.field` must exist in register |
| W082 | Warning | `overlay_group` defined but no address overlap found |

**Key Benefits:**
- **Explicit mode linking** - Tools know exactly which register/field controls overlay selection
- **Validated references** - Selector register and field references are validated
- **Address conflict resolution** - Linter allows address conflicts within same overlay_group
- **Code generation** - Drivers can generate mode-aware register access functions

#### Reserved Bits (v0.1.2)

ICED v0.1.2 introduces `reserved_bits` for compact notation of reserved/undocumented register bits. This is more concise than creating individual RESERVED fields.

##### reserved_bits Property

| Property | Level | Type | Required | Description |
|----------|-------|------|----------|-------------|
| `reserved_bits` | register | string or array | No | Bits that are reserved/undocumented |

##### Compact String Notation

```yaml
registers:
  - name: "CONFIG"
    address: 0x10
    reserved_bits: "7:4,2,0"  # bits 7,6,5,4,2,0 are reserved
    fields:
      - name: "ENABLE"
        bit_range: "3"
        access: "RW"
      - name: "MODE"
        bit_range: "1"
        access: "RW"
```

##### Format Rules

- **Range**: `"7:4"` means bits 7,6,5,4 (high:low notation)
- **Single bit**: `"2"` means just bit 2
- **Multiple**: `"7:4,2,0"` combines ranges and singles with commas
- **Whitespace**: Spaces around colons/commas are allowed

##### Alternative Array Notation

For programmatic generation, an array format is also supported:

```yaml
reserved_bits:
  - "7:4"
  - 2
  - 0
```

##### Validation Rules

| Code | Severity | Description |
|------|----------|-------------|
| E033 | Error | reserved_bits overlap with field bit_range |
| E034 | Error | reserved_bits exceed register width |
| W030 | Warning | Bits not covered by fields or reserved_bits (reduced severity) |

##### Use Cases

1. **Undocumented bits** - Datasheet shows bits as "Reserved" without details
2. **Future expansion** - Bits reserved for future silicon revisions  
3. **Reducing lint noise** - Silence W030 warnings for intentionally undefined bits

##### Effect on Linting

- **E021 (reset mismatch)**: Only checked when fields + reserved_bits fully cover register
- **W030 (undocumented bits)**: Excludes reserved_bits from the uncovered check

#### Reserved Addresses (v0.1.2)

For address blocks with intentional gaps, use `reserved_addresses` to suppress W001 warnings:

```yaml
address_blocks:
  - name: "Control Block"
    page: 0
    base_address: 0x00
    reserved_addresses:
      - 0x05
      - { start: 0x10, end: 0x1F }
    registers:
      - name: "CONFIG"
        address: 0x00
      - name: "STATUS"  
        address: 0x20
```

##### Format

| Format | Example | Description |
|--------|---------|-------------|
| Single | `0x05` | Single reserved address |
| Range | `{ start: 0x10, end: 0x1F }` | Inclusive address range |

#### Address Range (v0.1.2)

Optionally specify expected contiguous address range for a block:

```yaml
address_blocks:
  - name: "Page 0 Registers"
    page: 0
    base_address: 0x00
    address_range:
      start: 0x00
      end: 0x7F
    registers: [...]
```

This helps tools validate that all expected addresses are covered.

#### Width Inheritance

ICED supports flexible width specification with a three-level inheritance model:

1. **Explicit width** - Directly specified `width_bits` on register or field
2. **Addressing width** - Inherited from `addressing.data_width_bits`
3. **Default width** - Falls back to 8 bits

##### Width Resolution Order

```rust
// Register width resolution (from evo/src/iced_loader/parser.rs)
impl Register {
    pub fn effective_width(&self, addressing: &RegisterAddressing) -> u8 {
        self.width_bits
            .or(addressing.data_width_bits)
            .unwrap_or(8)
    }
}
```

##### Example: Width Inheritance

```yaml
register_map:
  addressing:
    data_width_bits: 8 # Default for all registers

  address_blocks:
    - registers:
        - name: "CONTROL"
          address: 0x00
          # Uses data_width_bits: 8

        - name: "STATUS_WIDE"
          address: 0x10
          width_bits: 16 # Explicit override

        - name: "CONFIG"
          address: 0x20
          # Uses data_width_bits: 8
          fields:
            - name: "MODE"
              bit_range: "7:4" # 4 bits (calculated from range)
              width_bits: 4 # Optional explicit specification
```

**When to specify `width_bits`:**

- **Omit** for standard registers matching `data_width_bits`
- **Specify** for registers with non-standard widths (16-bit, 24-bit, 32-bit)
- **Optional** for fields (auto-calculated from `bit_range`)

#### Field Behavioral Properties

##### `onread` (Read Side Effects)

| Value   | Description       | SystemRDL Equivalent |
| ------- | ----------------- | -------------------- |
| `CLEAR` | Read clears field | `rclr`               |
| `SET`   | Read sets field   | `rset`               |
| `NONE`  | No side effect    | (default)            |

##### `onwrite` (Write Side Effects)

| Value        | Description         | SystemRDL Equivalent |
| ------------ | ------------------- | -------------------- |
| `CLEAR`      | Write clears field  | `woclr`              |
| `SET`        | Write sets field    | `woset`              |
| `TOGGLE`     | Write toggles field | `wot`                |
| `SELF_CLEAR` | Field auto-clears   | `singlepulse`        |
| `NONE`       | Normal write        | (default)            |

##### Example: Behavioral Properties

```yaml
registers:
  - name: "INTERRUPT_STATUS"
    address: 0x10
    access: "RW1C" # Write-1-to-clear access mode
    fields:
      - name: "OVERFLOW_FLAG"
        bit_range: "4"
        access: "RW1C"
        onread: "CLEAR" # Auto-clear on read
        description: "FIFO overflow flag (read-to-clear)"

      - name: "DATA_READY"
        bit_range: "0"
        access: "RC"
        onread: "CLEAR"
        description: "Data ready interrupt (read-clears)"

  - name: "COMMAND"
    address: 0x20
    access: "RW"
    fields:
      - name: "TRIGGER_CONV"
        bit_range: "0"
        access: "RW"
        onwrite: "SELF_CLEAR" # Auto-clears after write
        modifiers: ["SELF_CLEARING"]
        description: "Trigger conversion (self-clearing)"

      - name: "RESET_FIFO"
        bit_range: "1"
        access: "RW"
        onwrite: "SELF_CLEAR"
        description: "Reset FIFO (pulse bit)"

  - name: "GPIO_TOGGLE"
    address: 0x30
    access: "RW"
    fields:
      - name: "GPIO_BITS"
        bit_range: "7:0"
        access: "RW"
        onwrite: "TOGGLE" # Write-to-toggle
        description: "GPIO toggle register (write 1 to toggle)"
```

**Common Patterns:**

- **Status registers**: `onread: "CLEAR"` for interrupt flags
- **Command bits**: `onwrite: "SELF_CLEAR"` for trigger/pulse operations
- **Toggle registers**: `onwrite: "TOGGLE"` for GPIO/LED control
- **Set/clear registers**: Separate registers with `onwrite: "SET"` and `onwrite: "CLEAR"`

#### Field Modifiers

State and behavioral modifiers:

| Modifier        | Description                       | SystemRDL Equivalent |
| --------------- | --------------------------------- | -------------------- |
| `SELF_CLEARING` | Bit auto-clears after operation   | `singlepulse=true`   |
| `VOLATILE`      | Value may change without SW write | `hw=rw`              |
| `RESERVED`      | Reserved for future use           | N/A (documentation)  |
| `STICKY`        | Retains value until cleared       | `sticky=true`        |

#### Reset Types

ICED supports three reset types inspired by SystemRDL reset signal properties:

| Type       | Description         | Timing                      | Use Case                  |
| ---------- | ------------------- | --------------------------- | ------------------------- |
| `ASYNC`    | Asynchronous reset  | Immediate on reset signal   | Safety-critical registers |
| `SYNC`     | Synchronous reset   | Next clock edge after reset | Synchronous logic blocks  |
| `POWER_ON` | Power-on reset only | Device power-up             | Configuration registers   |

##### Example: Reset Types

```yaml
registers:
  - name: "EMERGENCY_STOP"
    address: 0x00
    reset_type: "ASYNC" # Safety-critical: immediate reset
    reset_value: 0x00
    description: "Emergency stop register (async reset)"

  - name: "FIFO_CONTROL"
    address: 0x10
    reset_type: "SYNC" # Synchronous with clock domain
    reset_value: 0x00
    description: "FIFO control (sync reset)"

  - name: "CONFIG"
    address: 0x20
    reset_type: "POWER_ON" # Only reset on power-up
    reset_value: 0x12
    description: "Device configuration (retains through soft reset)"
```

**Selection Guidelines:**

- **ASYNC**: Use for safety-critical paths requiring immediate reset response
- **SYNC**: Use for most digital logic blocks synchronized to a clock
- **POWER_ON**: Use for configuration that should persist through soft resets

**Default Behavior**: If `reset_type` is omitted, the implementation may choose a safe default (typically `POWER_ON` for configuration registers, `SYNC` for others).

#### Register Map Structure

All devices use `address_blocks[]` for register organization. For simple devices, use a single unnamed block:

```yaml
# Simple device (no pages, flat address space)
register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 8
  address_blocks:
    - registers:
        - name: "CONFIG"
          address: 0x00
          access: "RW"
        - name: "STATUS"
          address: 0x01
          access: "R"
```

For complex devices, use named blocks with pages and reserved addresses:

```yaml
# Complex device (paged, multiple blocks)
register_map:
  addressing:
    page_based: true
    reserved_pages: "2, 4-7"
  address_blocks:
    - name: "Control Block"
      page: 0
      base_address: 0x00
      reserved_addresses: "0x08-0x0F"
      registers: [...]
    - name: "DSP Block"
      page: 1
      registers: [...]
```

---

### 7. `functional_blocks` (Optional)

High-level functional block descriptions.

```yaml
functional_blocks:
  - block_id: "adc_core"
    block_name: "ADC Core"
    block_type: "ANALOG_DIGITAL_CONVERTER"
    description: "Dual-channel stereo ADC with 119 dB dynamic range"

    specifications:
      channels: 2
      resolution_bits: 24
      sample_rate_max_khz: 768
      dynamic_range_db: 119.0
      snr_db: 119.0
      thd_n_db: -100

    features:
      - "Differential inputs"
      - "4VRMS high-swing mode"
      - "Channel summing mode (122 dB SNR)"
```

---

### 8. `power_management` (Optional)

Power supply requirements and modes.

```yaml
power_management:
  power_domains:
    - domain_name: "AVDD"
      voltage_nominal_v: 3.3
      voltage_min_v: 3.0
      voltage_max_v: 3.6
      current_typ_ma: 45
      current_max_ma: 50
      sequencing_order: 1

    - domain_name: "DVDD"
      voltage_nominal_v: 1.8
      voltage_min_v: 1.7
      voltage_max_v: 1.95
      current_typ_ma: 18
      current_max_ma: 20
      sequencing_order: 2

  power_modes:
    - mode_id: "ACTIVE"
      mode_type: "OPERATIONAL"
      mode_name: "Active Mode"
      total_power_typ_mw: 226
      transition_time_us: 0

    - mode_id: "SLEEP"
      mode_type: "LOW_POWER"
      mode_name: "Sleep Mode"
      total_power_typ_mw: 5
      transition_time_us: 1000
      wake_time_us: 5000
```

---

### 9. `sequences` (Optional)

Reusable command sequences for initialization and operation.

```yaml
sequences:
  - sequence_id: "initialize"
    sequence_name: "Power-On Initialization"
    description: "Complete initialization sequence from power-on"

    steps:
      - step_type: "WRITE_REGISTER"
        register: "PAGE"
        value: 0x00
        description: "Select page 0"

      - step_type: "WRITE_REGISTER"
        register: "SW_RESET"
        field: "SW_RESET"
        value: 0x01

      - step_type: "DELAY"
        duration_ms: 10
        description: "Wait for reset completion"

      - step_type: "READ_REGISTER"
        register: "DEVICE_STATUS"
        validate:
          field: "READY"
          expected_value: 0x01

      - step_type: "CALL_SEQUENCE"
        sequence_id: "configure_audio"
        parameters:
          sample_rate_khz: 48
```

#### Step Types

| Type             | Description             | Required Fields                |
| ---------------- | ----------------------- | ------------------------------ |
| `WRITE_REGISTER` | Write to register/field | `register`, `value`            |
| `READ_REGISTER`  | Read register/field     | `register`                     |
| `DELAY`          | Wait for duration       | `duration_ms` or `duration_us` |
| `CALL_SEQUENCE`  | Call another sequence   | `sequence_id`                  |
| `CONDITIONAL`    | Conditional execution   | `condition`, `then_steps`      |
| `LOOP`           | Repeat steps            | `count`, `steps`               |

---

### 10. `constraints` (Optional)

Validation rules and constraints.

```yaml
constraints:
  - constraint_id: "adc_before_dac"
    constraint_type: "SEQUENCE_ORDER"
    description: "ADC must be enabled before DAC"
    severity: "ERROR"

    condition:
      register: "MODE_CTRL"
      field: "DAC_EN"
      value: 0x01

    requires:
      register: "MODE_CTRL"
      field: "ADC_MODE"
      not_equals: 0x00 # Not SHUTDOWN

  - constraint_id: "sample_rate_limits"
    constraint_type: "VALUE_RANGE"
    description: "Sample rate must match clock configuration"
    severity: "WARNING"

    when:
      register: "AUDIO_CFG"
      field: "SAMPLE_RATE"
      greater_than: 192

    then:
      register: "CLOCK_CFG"
      field: "MCLK_SRC"
      equals: "EXTERNAL"
```

#### Constraint Types

- `SEQUENCE_ORDER` - Ordering dependencies
- `VALUE_RANGE` - Valid value ranges
- `MUTEX` - Mutually exclusive settings
- `DEPENDENCY` - Configuration dependencies

#### Severity Levels

- `ERROR` - Must be satisfied (blocks operation)
- `WARNING` - Should be satisfied (may cause issues)
- `INFO` - Informational only

---

### 11. `features` (Optional)

Feature flags and capabilities.

```yaml
features:
  - feature_id: "pdm_interface"
    feature_name: "PDM Digital Microphone Interface"
    feature_type: "HARDWARE_INTERFACE"
    enabled: true
    description: "Support for up to 4 PDM MEMS microphones"

    capabilities:
      max_channels: 4
      clock_range_mhz: [0.768, 6.144]
      decimation_ratios: [64, 128, 256]

  - feature_id: "channel_summing"
    feature_name: "ADC Channel Summing Mode"
    feature_type: "SIGNAL_PROCESSING"
    enabled: true
    description: "Sum both ADC channels for 122 dB SNR"
```

---

## Template System

### Template Definition

Templates are defined in separate ICED files with a `template:` section instead of `device:`.

```yaml
# ti_tac5xxx_template_v1.0.yaml
iced_version: "0.1.0"
namespace: "io.evoware.iced.templates.ti"

imports:
  - "iced_protocols_v1.0.yaml"

template:
  template_id: "ti_tac5xxx_audio_codec"
  template_name: "TI TAC5xxx Audio Codec Family Template"
  template_version: "0.1.0"
  vendor: "Texas Instruments"
  family: "TAC5xxx"

  description: |
    Base template for Texas Instruments TAC5xxx family of audio codecs.
    Provides common register map, interfaces, and power management.

  parameters:
    - name: "part_number"
      type: "string"
      required: true
      description: "Full part number (e.g., TAC5212)"

    - name: "adc_channels"
      type: "integer"
      default: 2
      range: [2, 2]
      description: "Number of ADC channels"

    - name: "dac_channels"
      type: "integer"
      default: 4
      range: [2, 4]
      description: "Number of DAC channels"

    - name: "has_pdm_interface"
      type: "boolean"
      default: false
      description: "PDM digital microphone interface support"

  common_interfaces: [...] # Inherited by all instances
  common_register_map: { ... } # Merged with device register_map
  common_sequences: [...] # Available to all instances
```

### Template Instantiation

Device ICED files instantiate templates by providing parameter values:

```yaml
# tac5212_iced_v1.0.yaml
iced_version: "0.1.0"

imports:
  - "../templates/ti_tac5xxx_template_v1.0.yaml"

device:
  template_instantiation:
    base_template: "ti_tac5xxx_audio_codec"
    template_version: "0.1.0"

    parameters:
      part_number: "TAC5212"
      adc_channels: 2
      dac_channels: 4
      adc_dynamic_range_db: 119.0
      has_pdm_interface: true

  # Device-specific additions/overrides
  metadata: {...}
  classification: {...}

interfaces:
  # Device-specific interfaces (merged with common_interfaces)
  - interface_id: "pdm_digital_mic"
    interface_name: "PDM Digital Microphone Interface"
    interface_type: "PDM"
    ...
```

### Template Merging Rules

1. **Protocol definitions** are loaded first (bottom layer)
2. **Template common\_\* sections** are merged next (middle layer)
3. **Device-specific sections** override/extend (top layer)
4. **Arrays are concatenated** (interfaces, registers, etc.)
5. **Objects are deep-merged** (register_map, power_management, etc.)
6. **Device values override template defaults**

---

## Protocol Library

The protocol library (`iced_protocols_v1.0.yaml`) defines standard communication protocols.

### Protocol Definition Structure

```yaml
protocols:
  - protocol_id: "i2c_um10204" # Unique protocol ID
    protocol_name: "I2C Bus Specification"
    protocol_version: "6.0"
    standard_reference: "UM10204" # Official standard
    standard_url: "https://..."

    description: "Two-wire bidirectional serial bus"

    electrical: # Electrical specs
      topology: "multi-master, multi-slave"
      bus_type: "open-drain with pull-up resistors"
      logic_levels:
        vil_formula: "0.3 × VDD"
        vih_formula: "0.7 × VDD"

    modes: # Protocol modes
      standard_mode:
        frequency_max_khz: 100
        timing:
          scl_low_min_us: 4.7
          scl_high_min_us: 4.0

      fast_mode:
        frequency_max_khz: 400
        timing:
          scl_low_min_us: 1.3
          scl_high_min_us: 0.6

    transaction_types: # Transaction templates
      write_byte:
        description: "Single byte write transaction"
        sequence:
          - signal: START
          - signal: ADDRESS
            width_bits: 7
          - signal: ACK
            direction: slave_to_master
```

### Included Protocols

1. **I2C** (`i2c_um10204`) - UM10204 v6.0 specification
2. **SPI** (`spi_standard`) - 4-wire full-duplex
3. **JESD204B** (`jesd204b`) - High-speed serial for data converters
4. **I2S/TDM** (`i2s_tdm`) - Audio serial interface
5. **PDM** (`pdm_digital_mic`) - Digital MEMS microphone interface

---

## Data Types

### Supported Parameter Types

| Type      | Description    | Example         |
| --------- | -------------- | --------------- |
| `string`  | Text value     | `"TAC5212"`     |
| `integer` | Whole number   | `2`, `48000`    |
| `float`   | Decimal number | `3.3`, `119.0`  |
| `boolean` | True/false     | `true`, `false` |
| `array`   | List of values | `[1.8, 3.3]`    |

### Duration Format

Durations use numeric value + unit suffix:

```yaml
delay_ms: 10 # 10 milliseconds
delay_us: 500 # 500 microseconds
delay_ns: 1000 # 1000 nanoseconds
```

### Formula Syntax

Formulas support basic arithmetic and variable references:

```yaml
vil_formula: "0.3 × VDD" # Multiply
lane_rate: "M × Np × (10/8) × Fs / L" # Complex formula
```

---

## Validation Rules

The ICED parser enforces:

1. **Version Validation**
   - `iced_version` must be "1.x.x" format
   - Major version must match parser version

2. **Import Resolution**
   - All imported files must exist
   - Circular imports are not allowed
   - Imports must be valid ICED files

3. **Template Validation**
   - Required parameters must be provided
   - Parameter types must match
   - Parameter values must be in range

4. **Reference Validation**
   - `protocol_reference` must exist in protocol library
   - Register/field references must be defined
   - Sequence calls must reference existing sequences

5. **Structural Validation**
   - Required fields must be present
   - Field types must be correct
   - Register addresses must be unique
   - Bit fields must not overlap

6. **Constraint Validation**
   - Constraints must reference valid registers/fields
   - Constraint expressions must be valid

---

## Best Practices

### 1. File Organization

```
iced/v1/
├── protocols/
│   └── iced_protocols_v1.0.yaml      # Protocol library
├── templates/
│   ├── ti_tac5xxx_template_v1.0.yaml # Family templates
│   └── adi_dac_template_v1.0.yaml
└── devices/
    ├── tac5212_iced_v1.0.yaml        # Device ICED files
    ├── tac5112_iced_v1.0.yaml
    └── ad9152_iced_v1.0.yaml
```

### 2. Naming Conventions

- **File names**: `{part_number}_iced_v{version}.yaml`
- **IDs**: `snake_case` (e.g., `control_i2c`, `adc_core`)
- **Names**: Human-readable (e.g., "ADC Control Register")
- **Register names**: `UPPER_SNAKE_CASE` (e.g., `SW_RESET`, `MODE_CTRL`)
- **Field names**: `UPPER_SNAKE_CASE` or descriptive

### 3. Template Design

- Create templates for device families with >2 members
- Use required parameters for critical values
- Provide sensible defaults for optional parameters
- Document parameter meanings thoroughly
- Version templates independently from devices

### 4. Documentation

- Add descriptions to all registers and fields
- Reference datasheet sections in descriptions
- Document constraints and their rationale
- Include usage examples in sequences

### 5. Version Management

- Use semantic versioning for ICED files
- Increment major version for breaking changes
- Increment minor version for new features
- Increment patch version for bug fixes

---

## Examples

### Example 1: Simple I2C Device (No Template)

```yaml
iced_version: "0.1.0"

imports:
  - "../protocols/iced_protocols_v1.0.yaml"

device:
  metadata:
    part_number: "TMP102"
    vendor: "Texas Instruments"
    vendor_id: "TI"

  classification:
    category: "SENSOR"
    sub_category: "TEMPERATURE"

interfaces:
  - interface_id: "control_i2c"
    interface_name: "I2C Control"
    interface_type: "I2C"
    protocol_reference: "i2c_um10204"
    role: "TARGET"

    protocol_configuration:
      supported_modes: ["standard_mode", "fast_mode"]
      default_mode: "standard_mode"

    addressing:
      width: 7
      base_addresses:
        addr0_low: 0x48
        addr0_high: 0x49

register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 16
    page_based: false

  address_blocks:
    - block_name: "CONTROL"
      base_address: 0x00

      registers:
        - name: "TEMPERATURE"
          address: 0x00
          access: "R"
          reset_value: 0x0000
          description: "Temperature register (12-bit, 0.0625°C/LSB)"

          fields:
            - name: "TEMP"
              bit_range: "15:4"
              access: "R"
              description: "Temperature value (signed)"
```

### Example 2: SystemRDL Properties Showcase

Complete example demonstrating all SystemRDL-inspired properties:

```yaml
iced_version: "0.1.0"

imports:
  - "../protocols/iced_protocols_v1.0.yaml"

device:
  metadata:
    part_number: "EXAMPLE_ADC"
    vendor: "Example Corp"

  classification:
    category: "DATA_CONVERTER"
    sub_category: "ADC"

register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 8 # Default width for all registers
    byte_order: "little_endian" # SystemRDL: littleendian
    bit_order: "lsb_first" # SystemRDL: lsb0

  address_blocks:
    - name: "Control Block"
      base_address: 0x00
      size_bytes: 16 # SystemRDL: regfile size

      registers:
        # Example 1: Self-clearing command bit
        - name: "COMMAND"
          address: 0x00
          width_bits: 8 # Explicit (matches default)
          reset_type: "POWER_ON" # Only reset on power-up
          reset_value: 0x00
          access: "RW"

          fields:
            - name: "START_CONV"
              bit_range: "0" # Single bit (no brackets)
              access: "RW"
              onwrite: "SELF_CLEAR" # Auto-clears after write
              modifiers: ["SELF_CLEARING"]
              description: "Start conversion (self-clearing)"

            - name: "RESET_FIFO"
              bit_range: "1"
              access: "RW"
              onwrite: "SELF_CLEAR"
              description: "Reset FIFO (pulse)"

        # Example 2: Read-to-clear status register
        - name: "INTERRUPT_STATUS"
          address: 0x01
          reset_type: "SYNC" # Synchronous reset
          reset_value: 0x00
          access: "RC" # Read-to-clear mode

          fields:
            - name: "OVERFLOW"
              bit_range: "7"
              access: "RC"
              onread: "CLEAR" # Clear on read
              description: "FIFO overflow flag"

            - name: "DATA_READY"
              bit_range: "0"
              access: "RC"
              onread: "CLEAR"
              description: "Conversion complete flag"

        # Example 3: Enumerated multi-bit field
        - name: "CONFIG"
          address: 0x02
          reset_type: "POWER_ON"
          reset_value: 0x10
          access: "RW"

          fields:
            - name: "SAMPLE_RATE"
              bit_range: "7:4" # 4-bit field
              width_bits: 4 # Optional explicit width
              access: "RW"
              reset_value: 1
              enums:
                - { value: 0, name: "RATE_1KHZ", description: "1 kHz" }
                - {
                    value: 1,
                    name: "RATE_10KHZ",
                    description: "10 kHz (default)",
                  }
                - { value: 2, name: "RATE_100KHZ", description: "100 kHz" }
              description: "Sampling rate selection"

            - name: "RESOLUTION"
              bit_range: "1:0"
              access: "RW"
              reset_value: 0
              enums:
                - { value: 0, name: "RES_12BIT" }
                - { value: 1, name: "RES_14BIT" }
                - { value: 2, name: "RES_16BIT" }
                - { value: 3, name: "RES_18BIT" }

        # Example 4: Write-1-to-clear register
        - name: "ERROR_FLAGS"
          address: 0x03
          reset_type: "ASYNC" # Safety-critical: immediate reset
          reset_value: 0x00
          access: "RW1C" # Write-1-to-clear mode

          fields:
            - name: "CALIBRATION_ERROR"
              bit_range: "4"
              access: "RW1C"
              description: "Write 1 to clear"

            - name: "COMMUNICATION_ERROR"
              bit_range: "0"
              access: "RW1C"

        # Example 5: 16-bit register (width override)
        - name: "DATA_RESULT"
          address: 0x10
          width_bits: 16 # Override default 8-bit width
          reset_type: "SYNC"
          reset_value: 0x0000
          access: "R"

          fields:
            - name: "ADC_DATA"
              bit_range: "15:0" # Full 16-bit field
              access: "R"
              description: "ADC conversion result"
```

**Key Features Demonstrated:**

1. **Width inheritance** - Default 8-bit with 16-bit override
2. **Behavioral properties** - `onwrite: SELF_CLEAR`, `onread: CLEAR`
3. **Reset types** - ASYNC, SYNC, POWER_ON
4. **Access modes** - RW, RC, RW1C, R
5. **Byte/bit ordering** - little_endian, lsb_first
6. **Enumerations** - Multi-bit field value mappings
7. **Block sizing** - `size_bytes` for address blocks

### Example 2: Complex Device with Template

See `iced/v1/templates/ti_tac5xxx_template_v1.0.yaml` for a complete template example demonstrating:

- SystemRDL properties (`width_bits`, `reset_type`, `onwrite`, byte/bit ordering)
- Template parameters with type validation
- Common register map inheritance
- Power sequencing and constraints

Device instantiation in `iced/v1/devices/tac5212_iced_v1.0.yaml` shows:

- Template parameter binding
- Register map merging with template
- Device-specific overrides

### Example 3: JESD204B High-Speed Interface

See `ad9152_iced_v1.0.yaml` in the repository for a complete example.

---

## Tools

### ICED Validator (evo-cli)

```bash
# Validate ICED file syntax and structure
evo-cli iced validate tac5212_iced_v1.0.yaml

# Validate with template resolution
evo-cli iced validate tac5212_iced_v1.0.yaml --resolve-templates

# Check all ICED files in directory
evo-cli iced validate-dir iced/v1/devices/
```

### ICED Inspector

```bash
# Display device information
evo-cli iced info tac5212_iced_v1.0.yaml

# List all registers
evo-cli iced registers tac5212_iced_v1.0.yaml

# Show specific register details
evo-cli iced register tac5212_iced_v1.0.yaml SW_RESET

# List all interfaces
evo-cli iced interfaces tac5212_iced_v1.0.yaml
```

### ICED Code Generator

```bash
# Generate Rust register structs
evo-cli iced codegen tac5212_iced_v1.0.yaml --lang rust --output tac5212.rs

# Generate C header file
evo-cli iced codegen tac5212_iced_v1.0.yaml --lang c --output tac5212.h
```

---

## Implementation Status

| Feature               | Status      | Notes                                            |
| --------------------- | ----------- | ------------------------------------------------ |
| YAML parsing          | ✅ Complete | Serde-based parser                               |
| Version validation    | ✅ Complete | Enforces v1.x.x                                  |
| Import loading        | ✅ Complete | Loads import list                                |
| SystemRDL properties  | ✅ Complete | Access modes, reset types, behavioral properties |
| Width inheritance     | ✅ Complete | Register::effective_width()                      |
| Byte/bit ordering     | ✅ Complete | little_endian/big_endian, lsb_first/msb_first    |
| Access validation     | ✅ Complete | RegisterValidator::can_read/can_write            |
| Enumerations          | ✅ Complete | Multi-value field mappings                       |
| Template merging      | ⏳ Planned  | Phase 3.2                                        |
| Protocol references   | ✅ Complete | Basic support                                    |
| Constraint validation | ⏳ Planned  | Phase 3.3                                        |
| Sequence execution    | ⏳ Planned  | Phase 3.4                                        |
| Code generation       | ⏳ Planned  | Phase 3.5                                        |

---

## References

- **I2C Specification**: [NXP UM10204](https://www.nxp.com/docs/en/user-guide/UM10204.pdf)
- **SPI Overview**: [Analog Devices Introduction to SPI](https://www.analog.com/en/analog-dialogue/articles/introduction-to-spi-interface.html)
- **JESD204B Standard**: [JEDEC JESD204B](https://www.jedec.org/standards-documents/docs/jesd204b)
- **YAML Specification**: [YAML 1.2](https://yaml.org/spec/1.2/spec.html)

---

## Changelog

| Date       | Version | Changes                                                                                          |
| ---------- | ------- | ------------------------------------------------------------------------------------------------ |
| 2026-01-11 | 0.1.2   | Added reserved_bits, reserved_addresses, address_range; improved E021 coverage check             |
| 2026-01-11 | 0.1.1   | Added overlay support (overlay_group, overlay_selector) and hw_access field                     |
| 2025-01-20 | 1.0.0   | Initial v1.0 specification documenting current implementation                                    |
| 2025-01-20 | 1.0.1   | Added SystemRDL properties documentation (width inheritance, behavioral properties, reset types) |

---

**Document Status**: Current with v0.1.2 implementation  
**Last Updated**: 2026-01-11  
**Maintainer**: thuvasooriya
