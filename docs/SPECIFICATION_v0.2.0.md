# ICED Specification v0.2.0

**Status:** Draft  
**Date:** January 12, 2026  
**Authors:** EvoForge Team

## Overview

ICED (IC Evaluation Description) v0.2.0 introduces a modular architecture with inheritance, references, and parameterization. This enables device families to share common definitions while cleanly expressing device-specific differences.

### Design Principles

1. **Additive Composition** - Devices are built by combining modules, not subtracting from a superset
2. **Explicit over Implicit** - Inheritance and references are explicit schema fields, not YAML syntax tricks
3. **Standard YAML** - Files are valid YAML 1.2, parseable by any standard parser
4. **Progressive Complexity** - Simple devices need simple files; complexity is opt-in

### What's New in v0.2.0

| Feature | Description |
|---------|-------------|
| `extends` | Device-level inheritance from multiple sources |
| `$ref` | Component-level references for reuse |
| `parameters` | Device parameters for conditional features |
| `when` | Conditional inclusion based on parameters |
| `specifications` | Electrical and timing specifications |
| `sequences` | Initialization and configuration sequences |
| `constraints` | Operating constraints and validation rules |
| `power_stages` | Separate section for power outputs (gate drivers, LDOs) |
| `register_map.address_width_bits` | Support for non-8-bit addressing (e.g., 15-bit for AD9152) |
| `address_blocks[].memory_type` | Volatile vs EEPROM/OTP memory (e.g., MCF8329A) |
| Unified protocol model | `interfaces` with `id`, `type`, `role`, `pins`, `parameters` |
| `board_requirements` | External BOM constraints and power supply definitions |
| `sequences` | Refined with `poll`, `loop`, `write_calculated` and `if` |

---

## Table of Contents

1. [File Structure](#1-file-structure)
2. [Extends (Inheritance)](#2-extends-inheritance)
3. [References ($ref)](#3-references-ref)
4. [Parameters and Conditionals](#4-parameters-and-conditionals)
5. [Merge Semantics](#5-merge-semantics)
6. [Interfaces (Unified Protocol Model)](#6-interfaces-unified-protocol-model)
7. [Power Stages Section](#7-power-stages-section)
8. [Functional Blocks Section](#8-functional-blocks-section)
9. [Power Management Section](#9-power-management-section)
10. [Specifications Section](#10-specifications-section)
11. [Sequences Section](#11-sequences-section)
12. [Constraints Section](#12-constraints-section)
13. [Resolution Process](#13-resolution-process)
14. [File Organization](#14-file-organization)
15. [Examples](#15-examples)
16. [Migration from v0.1.x](#16-migration-from-v01x)

---

## 1. File Structure

### 1.1 Top-Level Schema

```yaml
iced_version: "0.2.0"           # Required

extends:                         # Optional - inheritance
  - "path/to/base.yml"
  - "path/to/module.yml"

parameters:                      # Optional - device parameters
  param_name: value

board_requirements:              # Optional - external BOM/supply constraints (NEW)
  components: [ ... ]
  power_supplies: [ ... ]

device:                          # Required
  metadata: { ... }
  classification: { ... }

interfaces: [ ... ]              # Optional - communication protocols
power_stages: [ ... ]            # Optional - power outputs
pins: { ... }                    # Optional
register_map: { ... }            # Optional
functional_blocks: [ ... ]       # Optional
power_management: { ... }        # Optional
specifications: { ... }          # Optional
sequences: [ ... ]               # Optional
constraints: [ ... ]             # Optional
```

### 1.2 File Types

| Extension | Purpose | Example |
|-----------|---------|---------|
| `.iced.yml` | Complete device definition | `tac5212.iced.yml` |
| `.yml` | Partial/module definition | `adc_stereo.yml` |

Module files (partials) may omit required fields like `device.metadata` if they are meant to be composed via `extends`.

---

## 2. Extends (Inheritance)

### 2.1 Syntax

```yaml
extends:
  - "path/to/base.yml"           # Relative path
  - "../families/tac5xxx/adc.yml"
  - "common/interfaces.yml"
```

The `extends` field accepts:
- **String**: Single file path
- **Array**: Multiple file paths (applied in order)

### 2.2 Path Resolution

Paths are resolved relative to the file containing the `extends` directive.

```
iced/
├── devices/
│   └── tac5212.yml          # extends: ["../families/tac5xxx/base.yml"]
└── families/
    └── tac5xxx/
        └── base.yml         # Resolved from devices/tac5212.yml
```

### 2.3 Inheritance Order

When multiple files are extended, they are merged left-to-right:

```yaml
extends:
  - "base.yml"      # Applied first
  - "adc.yml"       # Merged on top
  - "dac.yml"       # Merged on top
```

The current file's content is merged last, giving it highest precedence.

**Resolution order:**
1. Load `base.yml`, use as starting point
2. Deep merge `adc.yml` into result
3. Deep merge `dac.yml` into result
4. Deep merge current file's content into result

### 2.4 Circular Reference Detection

Circular extends are an error:

```yaml
# a.yml
extends: "b.yml"

# b.yml  
extends: "a.yml"  # ERROR: Circular reference detected
```

The resolver tracks the inheritance chain and reports an error with the full cycle path.

---

## 3. References ($ref)

### 3.1 Syntax

```yaml
interfaces:
  - $ref: "common/i2c_interface.yml#/definitions/i2c_target"
  - $ref: "#/definitions/local_interface"   # Local reference
  - id: "custom"                   # Inline definition
    type: "spi"
```

### 3.2 Reference Format

References use JSON Pointer syntax (RFC 6901):

```
$ref: "<file_path>#<json_pointer>"
```

| Component | Description | Example |
|-----------|-------------|---------|
| `file_path` | Relative path to file (optional for local refs) | `common/types.yml` |
| `#` | Separator | |
| `json_pointer` | Path within file | `/definitions/i2c_target` |

### 3.3 Local Definitions

Files can define reusable components in a `definitions` section:

```yaml
definitions:
  standard_field:
    access: "rw"
    width_bits: 8
    
  status_register:
    name: "STATUS"
    address: 0x00
    fields:
      - name: "BUSY"
        bit_range: "7"
        access: "r"

register_map:
  address_blocks:
    - name: "Control"
      registers:
        - $ref: "#/definitions/status_register"
```

### 3.4 Reference with Override

References can be combined with local overrides:

```yaml
registers:
  - $ref: "common/registers.yml#/definitions/page_cfg"
    address: 0x00        # Override the address
    description: "Custom description"  # Override description
```

The referenced content is loaded first, then local keys are merged on top.

---

## 4. Parameters and Conditionals

### 4.1 Parameter Declaration

```yaml
parameters:
  adc_channels: 2
  dac_channels: 4
  has_pdm: true
  variant: "high_performance"
  max_sample_rate_khz: 768
```

Parameters can be:
- **Integers**: `adc_channels: 2`
- **Booleans**: `has_pdm: true`
- **Strings**: `variant: "high_performance"`
- **Floats**: `max_voltage: 3.3`

### 4.2 Parameter Inheritance

Parameters are inherited and can be overridden:

```yaml
# families/tac5xxx/base.yml
parameters:
  adc_channels: 2
  dac_channels: 4
  has_pdm: true

# devices/tac5112.yml
extends: "../families/tac5xxx/base.yml"
parameters:
  dac_channels: 0    # Override: no DAC
```

### 4.3 Conditional Inclusion (`when`)

The `when` field controls whether an element is included:

```yaml
pins:
  pin_mapping:
    - pin: 5
      signal: "DIN"
      type: "DIGITAL"
      when: "dac_channels > 0"
      
    - pin: 5
      signal: "NC"
      type: "NC"
      when: "dac_channels == 0"
```

### 4.4 Condition Expressions

Supported operators:

| Operator | Description | Example |
|----------|-------------|---------|
| `==` | Equals | `variant == "pro"` |
| `!=` | Not equals | `dac_channels != 0` |
| `>` | Greater than | `adc_channels > 1` |
| `>=` | Greater or equal | `max_sample_rate_khz >= 192` |
| `<` | Less than | `dac_channels < 4` |
| `<=` | Less or equal | `adc_channels <= 2` |
| `&&` | Logical AND | `has_pdm && adc_channels > 1` |
| `||` | Logical OR | `variant == "pro" || variant == "plus"` |
| `!` | Logical NOT | `!has_pdm` |

Parentheses are supported for grouping: `(a > 1) && (b < 2)`

### 4.5 Value Interpolation

Parameters can be interpolated into string values:

```yaml
parameters:
  part_number: "TAC5212"
  
device:
  metadata:
    description: "The ${part_number} is a high-performance codec"
```

---

## 5. Merge Semantics

### 5.1 Object Merge (Deep)

Objects are recursively merged. Later values override earlier:

```yaml
# base.yml
device:
  metadata:
    vendor: "Texas Instruments"
    family: "TAC5xxx"

# device.yml (extends base.yml)
device:
  metadata:
    part_number: "TAC5212"    # Added
    family: "TAC5xxx-Pro"     # Overridden

# Result:
device:
  metadata:
    vendor: "Texas Instruments"  # Inherited
    part_number: "TAC5212"       # Added
    family: "TAC5xxx-Pro"        # Overridden
```

### 5.2 Array Merge Strategies

Arrays support multiple merge strategies using explicit directive keys:

| Directive | Strategy | Description |
|-----------|----------|-------------|
| (none) | Replace | Array is completely replaced |
| `$append` | Append | Items are appended to existing array |
| `$prepend` | Prepend | Items are prepended to existing array |

```yaml
# base.yml
interfaces:
  - id: "i2c"
  - id: "spi"

# device.yml - Replace (default behavior)
interfaces:
  - id: "i2c_custom"
  
# Result: only i2c_custom

# device.yml - Append items
interfaces:
  $append:
    - id: "pdm"
  
# Result: i2c, spi, pdm

# device.yml - Prepend items
interfaces:
  $prepend:
    - id: "uart"
    
# Result: uart, i2c, spi
```

The `$append` and `$prepend` directives make the merge intent explicit and avoid ambiguity.

**Important:** `$append` and `$prepend` always add new items to the array. They do NOT trigger item matching. To modify an existing item by its identifier, use regular array syntax (without directives):

```yaml
# To modify existing item (uses item matching by id):
interfaces:
  - id: "i2c"                # Matches existing i2c, merges fields
    max_frequency_khz: 400   # Override this field

# To add new items (no matching):
interfaces:
  $append:
    - id: "uart"             # Always adds new item
```

The `$remove` directive only works in regular merge mode, not with `$append`/`$prepend`.

### 5.3 Array Item Matching

For arrays of objects with identifiers, items can be matched and merged:

```yaml
# base.yml
pins:
  pin_mapping:
    - pin: 5
      signal: "DIN"
      type: "DIGITAL"

# device.yml
pins:
  pin_mapping:
    - pin: 5              # Matches by 'pin' field
      signal: "NC"        # Override signal
      type: "NC"          # Override type

# Result: pin 5 is NC, not DIN
```

Match keys by element type:
- `pins.pin_mapping`: match by `pin`
- `interfaces`: match by `id`
- `registers`: match by `name` or `address`
- `fields`: match by `name` or `bit_range`
- `address_blocks`: match by `name` or `page`

### 5.4 Explicit Removal

To explicitly remove inherited content, use `$remove`:

```yaml
# base.yml
interfaces:
  - id: "i2c"
  - id: "spi"
  - id: "pdm"

# device.yml
interfaces:
  - id: "pdm"
    $remove: true          # Remove PDM interface

# Result: i2c, spi (pdm removed)
```

---

### 5.5 Register Map Structure

The `register_map` section defines the device's register interface.

#### Base Structure

```yaml
register_map:
  addressing:
    address_width_bits: 8           # Address bus width (default: 8)
    data_width_bits: 8              # Data bus width (default: 8)
    page_based: true                # Uses page/bank switching
    pages_total: 4                  # Number of pages
    default_page: 0                 # Page after reset
    access_method: "i2c"            # i2c, spi, i2c_spi
    byte_order: "big_endian"        # big_endian, little_endian
    
  page_select_register:             # Optional: register that switches pages
    name: "PAGE_CFG"
    address: 0x00
    
  address_blocks:                   # Register groups
    - name: "Control Registers"
      page: 0
      base_address: 0x00
      registers: [ ... ]
```

#### Register Structure

```yaml
registers:
  - name: "DEV_MISC_CFG"            # Required: unique name
    address: 0x02                   # Required: register address
    width_bits: 8                   # Optional: default from addressing
    access: "rw"                    # r, w, rw, ro, wo, rw1c, etc.
    reset_value: 0x00               # Value after reset
    description: "Device configuration"
    fields:                         # Optional: bit fields within register
      - name: "SLEEP_ENZ"
        bit_range: "0"              # Single bit
        access: "rw"
        description: "Sleep enable (active low)"
      - name: "VREF_QCHG"
        bit_range: "3"
        access: "rw"
        enums:                      # Optional: named values
          - value: 0
            name: "DISABLED"
          - value: 1
            name: "ENABLED"
      - name: "CURRENT_LIMIT"       # Example with board dependency
        bit_range: "7:4"
        access: "rw"
        board_dependency:           # Optional: Link to board requirements
          component: "r_sense"      # Reference to board_requirements.components[].id
          formula: "value / (component.value * 0.001)" # Expression to calculate register value
          unit: "A"
```

#### Field Access Types

| Access | Description |
|--------|-------------|
| `r` | Read only |
| `w` | Write only |
| `rw` | Read/write (default) |
| `ro` | Read only (hardware updates) |
| `wo` | Write only |
| `rw1c` | Read, write-1-to-clear |
| `rw1s` | Read, write-1-to-set |
| `w1c` | Write-1-to-clear |
| `w1s` | Write-1-to-set |

### 5.6 Register Map Extensions (NEW in v0.2.0)

#### Address Width

For devices with non-8-bit register addressing (e.g., AD9152 with 15-bit addresses):

```yaml
register_map:
  address_width_bits: 15          # Default: 8
  address_range:
    min: 0x000
    max: 0x7FF
```

### Memory Types

For devices with multiple memory types (e.g., MCF8329A with EEPROM + RAM):

```yaml
register_map:
  address_blocks:
    - name: "EEPROM Configuration"
      base_address: 0x80
      size: 48
      memory_type: "eeprom"       # Values: volatile, eeprom, otp
      persistence:
        write_time_ms: 300
        read_time_ms: 100
        requires_power_cycle: true
      registers: [...]
      
    - name: "RAM Status"
      base_address: 0x4CC
      size: 256
      memory_type: "volatile"
      access: "read_only"         # Runtime telemetry
      registers: [...]
```

| Memory Type | Description | Example Device |
|-------------|-------------|----------------|
| `volatile` | Lost on power cycle (default) | TAC5212, AD9152 |
| `eeprom` | Non-volatile, electrically erasable | MCF8329A |
| `otp` | One-time programmable | Factory trim registers |

### Command Registers

For registers that trigger actions rather than store values:

```yaml
registers:
  - name: "EEPROM_CMD"
    address: 0xEA
    register_type: "command"      # Values: data (default), command, status
    commands:
      - name: "SAVE_TO_EEPROM"
        value: 0x8A500000
        description: "Write shadow RAM to EEPROM"
        wait_time_ms: 300
      - name: "LOAD_FROM_EEPROM"
        value: 0x40000000
        description: "Load EEPROM to shadow RAM"
        wait_time_ms: 100
```

### 5.7 Common Types

#### RegisterRef

A `RegisterRef` identifies a specific register or field. It is used consistently across sequences, constraints, and other sections that reference registers.

**Short form** (when page is 0 or inferrable from context):
```yaml
register: "DEV_MISC_CFG"
```

**Long form** (explicit page and optional field):
```yaml
register:
  name: "CLK_CFG1"        # by name
  page: 0
  
register:
  address: 0x02           # or by address
  page: 0
  field: "PLL_EN"         # optional: specific field within register
```

**Usage in sequences:**
```yaml
steps:
  - type: "write"
    register: "DEV_MISC_CFG"    # short form
    page: 0                      # page at step level
    value: 0x09
```

**Usage in constraints:**
```yaml
constraints:
  - id: "pll_order"
    prerequisite:
      register: "CLK_CFG1"
      page: 0
    dependent:
      register: "CLK_CFG0"
      page: 0
      field: "PLL_EN"
```

#### ValueRange

A `ValueRange` specifies numeric bounds. The structure indicates whether it's a continuous range or discrete set:

```yaml
# Continuous range (min/max/typ)
clock_frequency_mhz:
  min: 0.768
  max: 6.144
  typ: 3.072              # optional typical value

# Discrete set (values array)
supply_voltage:
  values: [1.8, 3.3]
  unit: "V"
```

---

## 6. Interfaces (Unified Protocol Model)

ICED v0.2.0 introduces a unified model for all protocols. Whether simple (I2C, SPI) or complex (JESD204B), all interfaces use the same core structure with varying parameter depth.

### 6.1 Design Principle

All interfaces share a common structure:
- **Identity**: Protocol type and unique identifier
- **Role**: Controller or target perspective
- **Pins**: Physical layer mapping
- **Parameters**: Protocol-specific configuration

The difference between simple and complex protocols is parameter depth, not structure.

### 6.2 Base Structure

```yaml
interfaces:
  - id: "<unique_identifier>"
    type: "<protocol_type>"       # i2c, spi, audio_serial, jesd204b, etc.
    role: "<controller|target>"   # who initiates?
    pins:                         # physical layer mapping (optional)
      - signal: "<protocol_signal>"
        pin: "<device_pin_name>"
    parameters: {}                # protocol-specific config
```

**Parameter Placement:** Protocol parameters can be placed either:
- **Nested** under `parameters:` (recommended for complex protocols with many settings)
- **Flattened** at the interface level (acceptable for simple protocols with few settings)

```yaml
# Nested (recommended for complex protocols)
interfaces:
  - id: "jesd_data"
    type: "jesd204b"
    parameters:
      subclass: 1
      physical:
        lane_rate_gbps: { min: 1.44, max: 12.38 }

# Flattened (acceptable for simple protocols)
interfaces:
  - id: "i2c_control"
    type: "i2c"
    addresses: [0x50, 0x51]       # directly on interface
    max_frequency_khz: 1000
```

Both forms are valid; the parser accepts either. Nested `parameters:` is preferred when the interface has many settings or layered structure (physical/data_link/transport).

### 6.3 Protocol Types

#### 6.3.1 I2C Protocol

```yaml
interfaces:
  - id: "i2c_control"
    type: "i2c"
    role: "target"
    pins:
      - signal: "SCL"
        pin: "SCL_SCLK"
      - signal: "SDA"
        pin: "SDA_PICO"
    parameters:
      addresses: [0x50, 0x51, 0x52, 0x53]    # 7-bit addresses
      address_select_pin: "ADDR"
      speed_modes: ["standard", "fast", "fast_plus"]
      max_frequency_khz: 1000
```

#### 6.3.2 SPI Protocol

```yaml
interfaces:
  - id: "spi_control"
    type: "spi"
    role: "target"
    pins:
      - signal: "SCLK"
        pin: "SCL_SCLK"
      - signal: "MOSI"
        pin: "SDA_PICO"
      - signal: "MISO"
        pin: "GPI1_POCI"
      - signal: "CS"
        pin: "GPO1_SS"
    parameters:
      mode: 0                    # CPOL=0, CPHA=0
      word_bits: 8
      max_frequency_mhz: 25
      instruction_format:
        read_bit: 0x80           # MSB = 1 for read
        address_bits: 7
```

#### 6.3.3 Audio Serial Protocol (I2S/TDM/LJ)

```yaml
interfaces:
  - id: "primary_audio"
    type: "audio_serial"
    role: "target"               # or "controller" if providing clocks
    pins:
      - signal: "BCLK"
        pin: "BCLK"
      - signal: "FSYNC"
        pin: "FSYNC"
      - signal: "DOUT"
        pin: "DOUT"
      - signal: "DIN"
        pin: "DIN"
    parameters:
      formats: ["i2s", "left_justified", "tdm"]
      word_lengths: [16, 20, 24, 32]
      tdm_slots: 32
      sample_rates_hz: [8000, 16000, 44100, 48000, 96000, 192000]
      clock_source: "external"   # or "internal_pll"
```

#### 6.3.4 PDM Protocol

```yaml
interfaces:
  - id: "pdm_mic"
    type: "pdm"
    role: "controller"           # provides clock to microphones
    pins:
      - signal: "PDM_CLK"
        pin: "GPIO1"
      - signal: "PDM_DATA0"
        pin: "DIN"
      - signal: "PDM_DATA1"
        pin: "GPIO2"
    parameters:
      channels: 4                # 2 per data line
      clock_frequency_mhz:
        min: 0.768
        max: 6.144
      data_on_rising_edge: [0, 2]    # channel indices
      data_on_falling_edge: [1, 3]
```

#### 6.3.5 JESD204B Protocol (Multi-Layer)

Complex protocols use nested parameter groups for each layer, along with `valid_modes` and `derived_registers` for driver synthesis:

```yaml
interfaces:
  - id: "jesd_data"
    type: "jesd204b"
    role: "target"
    pins: [ ... ]
    
    # Register mapping: How abstract params map to physical registers
    parameter_map:
      L: { register: "JESD_L_CFG", mask: 0x1F, offset: 0 }
      M: { register: "JESD_M_CFG", mask: 0xFF, offset: 0 }
      F: { register: "JESD_F_CFG", mask: 0xFF, offset: 0 }
      K: { register: "JESD_K_CFG", mask: 0x1F, offset: 0 }
      
    # Valid Modes: Lookup table for supported configurations
    valid_modes:
      - id: "mode_4"
        description: "High Bandwidth, 4 Lane"
        parameters: { L: 4, M: 2, F: 1, S: 1 }
        constraints:
          lane_rate_gbps: { min: 1.44, max: 12.38 }
          
    # Derived Registers: Logic for registers depending on multiple params
    derived_registers:
      - register: "LANE_CROSSBAR"
        calculation: "user_lane_mapping" 
      - register: "SYSREF_COUNTER"
        calculation: "LMFC_period = (F * K) / lane_rate"

    parameters:
      version: "B"
      subclass: 1
      # ... (rest of parameters)
```

### 6.4 Protocol Taxonomy

| Category | Protocols | Layers | Characteristics |
|----------|-----------|--------|-----------------|
| **Control** | I2C, SPI, UART | 1 | Register access, low speed |
| **Audio Serial** | I2S, TDM, LJ, PDM | 1-2 | Continuous data stream, clock-synced |
| **High-Speed Serial** | JESD204B, LVDS | 3+ | Multi-Gbps, CDR, sync protocols |

Note: Power/drive interfaces (gate drivers, LDOs) belong in the `power_stages` section, not `interfaces`.

### 6.5 Role Semantics

| Role | Meaning | Examples |
|------|---------|----------|
| `controller` | Initiates transactions, provides clock | SPI controller, I2C controller, PDM clock source |
| `target` | Responds to controller | I2C target address, SPI chip-select response |

Note: Most evaluation ICs are `target` for control interfaces but may be `controller` for data interfaces (e.g., PDM clock to microphones).

### 6.6 Interface Templates

Common interface patterns can be defined as templates and reused:

```yaml
# common/interfaces/i2c_target.yml
definitions:
  i2c_target_template:
    type: "i2c"
    role: "target"
    pins:
      - signal: "SCL"
      - signal: "SDA"
    parameters:
      speed_modes: ["standard", "fast", "fast_plus"]

# Device file
interfaces:
  - $ref: "common/interfaces/i2c_target.yml#/definitions/i2c_target_template"
    id: "i2c_control"
    pins:
      - signal: "SCL"
        pin: "SCL_SCLK"
      - signal: "SDA"
        pin: "SDA_PICO"
    parameters:
      addresses: [0x50]          # device-specific
```

### 6.7 Validation Rules

| Protocol | Required Parameters |
|----------|---------------------|
| `i2c` | `addresses` (7-bit array) |
| `spi` | `mode` (0-3) |
| `audio_serial` | `formats` |
| `jesd204b` | `transport.L`, `transport.M`, `transport.F`, `transport.S`, `transport.K` |

The linter validates:
1. Required parameters are present for each protocol type
2. Pin signals match protocol expectations
3. JESD204B parameter relationships (e.g., `L*F*8/N == M*S`)

### 6.8 Pins Linkage

The `pins` field within an interface maps protocol-defined signals to device pins. These pin names must match entries in the top-level `pins.pin_mapping` section.

```yaml
# Top-level pin definitions (physical package)
pins:
  pin_mapping:
    - pin: 9
      signal: "SCL_SCLK"
      type: "DIGITAL"
      direction: "INPUT"
    - pin: 10
      signal: "SDA_PICO"
      type: "DIGITAL"
      direction: "BIDIR"

# Interface pin mapping (protocol to physical)
interfaces:
  - id: "i2c_control"
    type: "i2c"
    pins:
      - signal: "SCL"           # Protocol signal name
        pin: "SCL_SCLK"         # Must match pins.pin_mapping[].signal
      - signal: "SDA"
        pin: "SDA_PICO"
```

**Relationship:**
- `pins.pin_mapping[].signal` - Physical pin name on the device package
- `interfaces[].pins[].signal` - Protocol-defined signal name (e.g., "SCL", "MOSI")
- `interfaces[].pins[].pin` - References a `pins.pin_mapping[].signal` value

The linter validates that all `interfaces[].pins[].pin` values exist in `pins.pin_mapping[].signal`.

**Analog Paths:** Analog signals (ADC inputs, DAC outputs, reference voltages) are defined only in the top-level `pins` section, not in `interfaces`. The `interfaces` section is for digital communication protocols. Analog signal routing is device-internal and described via `functional_blocks` if needed.

---

## 7. Power Stages Section

The `power_stages` section defines power delivery interfaces - gate drivers, LDOs, and other current-sourcing outputs. These are separated from `interfaces` because they are unidirectional drive outputs, not bidirectional communication protocols.

### 7.1 Structure

```yaml
power_stages:
  - id: "<unique_identifier>"
    type: "<stage_type>"          # half_bridge, full_bridge, ldo, etc.
    pins:
      - signal: "<output_signal>"
        pin: "<device_pin_name>"
    parameters: {}                # type-specific configuration
```

### 7.2 Stage Types

#### 7.2.1 Half Bridge (Motor Driver)

```yaml
power_stages:
  - id: "gate_driver_a"
    type: "half_bridge"
    pins:
      - signal: "GH"              # Gate high
        pin: "GHA"
      - signal: "GL"              # Gate low
        pin: "GLA"
      - signal: "SH"              # Source high (for bootstrap)
        pin: "SHA"
    parameters:
      high_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_source_ohm: 4.5
        rds_on_sink_ohm: 1.1
      low_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_source_ohm: 4.5
        rds_on_sink_ohm: 1.1
      dead_time_ns:
        min: 50
        max: 5000
        configurable: true
```

#### 7.2.2 Full Bridge (H-Bridge)

```yaml
power_stages:
  - id: "motor_output"
    type: "full_bridge"
    pins:
      - signal: "OUTA"
        pin: "OUTA"
      - signal: "OUTB"
        pin: "OUTB"
    parameters:
      peak_current_a: 2.0
      continuous_current_a: 1.5
      pwm_frequency_khz:
        min: 10
        max: 100
```

### 7.3 Validation Rules

| Stage Type | Required Parameters |
|------------|---------------------|
| `half_bridge` | `high_side`, `low_side` |
| `full_bridge` | `peak_current_a` |
| `ldo` | `output_voltage` |

---

## 8. Functional Blocks Section

The `functional_blocks` section describes the internal signal processing architecture - ADCs, DACs, filters, PLLs, and other processing elements. This is optional but useful for understanding device capabilities.

### 8.1 Structure

```yaml
functional_blocks:
  - id: "<unique_identifier>"
    type: "<block_type>"            # adc, dac, pll, filter, amplifier, etc.
    channels: <number>              # optional: number of channels
    specifications: [ ... ]         # optional: block-specific specs
```

### 8.2 Block Types

| Type | Description | Example Parameters |
|------|-------------|-------------------|
| `adc` | Analog-to-digital converter | `resolution_bits`, `sample_rate_hz` |
| `dac` | Digital-to-analog converter | `resolution_bits`, `output_voltage` |
| `pll` | Phase-locked loop | `frequency_range_hz`, `lock_time_ms` |
| `filter` | Digital/analog filter | `type`, `cutoff_hz`, `order` |
| `amplifier` | Gain stage | `gain_db`, `input_impedance_ohm` |
| `mixer` | Signal mixer | `ports`, `frequency_range_hz` |

### 8.3 Example

```yaml
functional_blocks:
  - id: "adc_stereo"
    type: "adc"
    channels: 2
    specifications:
      - parameter: "resolution"
        typ: 24
        unit: "bit"
      - parameter: "sample_rate"
        max: 768000
        unit: "Hz"
        
  - id: "dac_quad"
    type: "dac"
    channels: 4
    specifications:
      - parameter: "resolution"
        typ: 24
        unit: "bit"
        
  - id: "pll_audio"
    type: "pll"
    specifications:
      - parameter: "input_frequency"
        min: 128000
        max: 49152000
        unit: "Hz"
```

---

## 9. Power Management Section

The `power_management` section describes power domains, supply requirements, and operating modes.

### 9.1 Structure

```yaml
power_management:
  supply_domains:
    - id: "<domain_id>"
      pins: ["<pin_name>", ...]
      voltage:
        typ: <number>
        min: <number>
        max: <number>
        unit: "V"
      sequence_order: <number>      # power-up sequence position
      
  power_modes:
    - id: "<mode_id>"
      name: "<display_name>"
      description: "<description>"
      current:
        typ: <number>
        unit: "<mA|uA>"
      wake_time_ms: <number>        # time to exit this mode
```

### 9.2 Example

```yaml
power_management:
  supply_domains:
    - id: "avdd"
      pins: ["AVDD"]
      voltage:
        typ: 3.3
        min: 3.0
        max: 3.6
        unit: "V"
      sequence_order: 1             # Apply first
      
    - id: "iovdd"
      pins: ["IOVDD"]
      voltage:
        typ: 3.3
        min: 1.65
        max: 3.6
        unit: "V"
      sequence_order: 1             # Can apply with AVDD
      
    - id: "dvdd"
      pins: ["DREG"]
      voltage:
        typ: 1.1
        unit: "V"
      internal: true                # Internally generated
      
  power_modes:
    - id: "active"
      name: "Active"
      description: "Normal operation, all blocks enabled"
      current:
        typ: 28.5
        unit: "mA"
        
    - id: "sleep"
      name: "Sleep"
      description: "Low power, registers retained"
      current:
        max: 10
        unit: "uA"
      wake_time_ms: 2
```

---

## 10. Board Requirements Section

The `board_requirements` section specifies external components and power supplies that the driver needs to know about to function correctly (e.g., shunt resistors for current calculation, capacitor values for timing).

### 10.1 Structure

```yaml
board_requirements:
  components:
    - id: "<component_id>"        # Referenced by registers/sequences
      type: "<type>"              # resistor, capacitor, crystal, etc.
      value: <number>             # Nominal value
      unit: "<unit>"              # ohm, uF, MHz
      tolerance_percent: <number> # Optional
      pins: ["<pin1>", "<pin2>"]  # Connected device pins
      description: "<text>"
      
  power_supplies:
    - id: "<supply_id>"
      voltage:
        min: <number>
        typ: <number>
        max: <number>
        unit: "V"
      pins: ["<pin1>", ...]
```

### 10.2 Example (MCF8329A)

```yaml
board_requirements:
  components:
    - id: "r_sense"
      type: "resistor"
      value: 0.010
      unit: "ohm"
      pins: ["SP", "SN"]
      description: "Low-side shunt resistor for current measurement"
      
    - id: "c_boot"
      type: "capacitor"
      value: 4.7
      unit: "uF"
      pins: ["BSTA", "SHA"]
      description: "Bootstrap capacitor"

  power_supplies:
    - id: "pvdd"
      voltage: { min: 4.5, max: 60, unit: "V" }
      pins: ["PVDD"]
```

---

## 11. Specifications Section

The `specifications` section captures electrical and timing characteristics.

### 8.1 Structure

The specifications section uses a unified structure with four standard categories that match datasheet organization:

```yaml
specifications:
  # Damage thresholds (absolute limits)
  absolute_maximum:
    - parameter: "<name>"
      pin: "<pin_name>"           # optional: specific pin
      min: <number>               # optional
      max: <number>
      unit: "<unit>"
      
  # Guaranteed operating envelope  
  recommended_operating:
    - parameter: "<name>"
      pin: "<pin_name>"           # optional
      min: <number>
      typ: <number>               # optional: nominal value
      max: <number>
      unit: "<unit>"
      
  # Electrical characteristics (grouped by functional block)
  electrical:
    <block_name>:                 # e.g., "adc", "dac", "power", "esd", "thermal"
      - parameter: "<name>"
        typ: <number>             # typical value (most common)
        min: <number>             # optional
        max: <number>             # optional
        unit: "<unit>"
        condition: "<test condition>"
        mode: "<operating mode>"
        
  # Timing specifications (grouped by interface)
  timing:
    <interface_id>:               # e.g., "i2c", "spi", "system"
      - parameter: "<name>"
        min: <number>
        max: <number>
        unit: "<unit>"
        mode: "<speed mode>"
```

**Design Notes:**
- ESD ratings and thermal specs go under `electrical.esd` and `electrical.thermal` respectively
- All categories use the same parameter structure for consistency
- The `electrical` section is grouped by functional block (adc, dac, power, etc.)
- The `timing` section is grouped by interface ID matching the `interfaces` section

**Value Pattern:** Instead of `value` + boolean flags (`typ: true`, `min: true`, `max: true`), use explicit named fields. This is clearer and allows specifying multiple limits for one parameter:

```yaml
# Old pattern (deprecated):
- parameter: "dynamic_range"
  value: 119
  typ: true              # Confusing: is this a flag?

# New pattern:
- parameter: "dynamic_range"
  typ: 119               # Clear: 119 is the typical value
  min: 115               # Optional: can specify min too
  unit: "dB"
```

**Range Pattern:** Ranges are inferred from structure:
- If `min`/`max`/`typ` present: continuous range
- If `values` array present: discrete set of allowed values

```yaml
# Continuous range
clock_frequency_mhz:
  min: 0.768
  max: 6.144

# Discrete values  
supply_voltage:
  values: [1.8, 3.3]
  unit: "V"
```

### 8.2 Absolute Maximum Ratings

```yaml
specifications:
  absolute_maximum:
    - parameter: "Supply Voltage"
      pin: "AVDD"
      max: 3.9
      unit: "V"
      
    - parameter: "Analog Input Voltage"
      pin: "IN1P"
      max: 5.656
      unit: "V"
      
    - parameter: "Junction Temperature"
      max: 150
      unit: "C"
      
    - parameter: "Storage Temperature"
      min: -65
      max: 150
      unit: "C"
```

### 8.3 Recommended Operating Conditions

```yaml
specifications:
  recommended_operating:
    - parameter: "Supply Voltage (3.3V mode)"
      pin: "AVDD"
      min: 3.0
      typ: 3.3
      max: 3.6
      unit: "V"
      
    - parameter: "Supply Voltage (1.8V mode)"
      pin: "AVDD"
      min: 1.65
      typ: 1.8
      max: 1.95
      unit: "V"
      
    - parameter: "Ambient Temperature"
      min: -40
      max: 125
      unit: "C"
      grade: "industrial"
```

### 8.4 Electrical Specifications

```yaml
specifications:
  electrical:
    adc:
      - parameter: "dynamic_range"
        typ: 119
        unit: "dB"
        condition: "A-weighted, differential input, 48kHz"
        
      - parameter: "thd_n"
        typ: -98
        unit: "dB"
        condition: "1kHz, 0dBFS input"
        
      - parameter: "snr"
        typ: 120
        unit: "dB"
        
    dac:
      - parameter: "dynamic_range"
        typ: 120
        unit: "dB"
        condition: "A-weighted, differential output"
        
      - parameter: "output_voltage"
        typ: 2.0
        unit: "Vrms"
        condition: "Differential, 0dBFS"
        
    power:
      - parameter: "supply_current"
        typ: 28.5
        unit: "mA"
        condition: "Active, stereo record + playback, 3.3V, 48kHz"
        mode: "active"
        
      - parameter: "supply_current"
        max: 10
        unit: "uA"
        condition: "Sleep mode"
        mode: "sleep"
```

### 8.5 Timing Specifications

```yaml
specifications:
  timing:
    i2c:
      - parameter: "scl_frequency"
        max: 400
        unit: "kHz"
        mode: "fast"
        
      - parameter: "scl_frequency"
        max: 1000
        unit: "kHz"
        mode: "fast_plus"
        
      - parameter: "setup_time"
        min: 100
        unit: "ns"
        mode: "fast"
        
      - parameter: "hold_time"
        min: 0
        unit: "ns"
        mode: "fast"
        
    spi:
      - parameter: "sclk_frequency"
        max: 25
        unit: "MHz"
        
      - parameter: "data_setup"
        min: 8
        unit: "ns"
        
    system:
      - parameter: "wake_delay"
        min: 2
        unit: "ms"
        description: "Delay after SLEEP_ENZ=1 before register access"
        
      - parameter: "coefficient_write_delay"
        min: 10
        unit: "ms"
        description: "Delay after wake before writing coefficients"
        
      - parameter: "vref_charge_time"
        typ: 3.5
        unit: "ms"
        condition: "1uF capacitor, quick-charge enabled"
```

---

## 12. Sequences Section

The `sequences` section defines initialization, configuration, and operational sequences.

### 12.1 Structure

```yaml
sequences:
  - id: "<unique_id>"
    name: "<human_readable_name>"
    description: "<description>"
    type: "<sequence_type>"
    timing_critical: <bool>
    arguments:                    # Optional arguments for calculated writes
      - name: "interpolation"
        type: int
    steps: [ ... ]
```

### 12.2 Sequence Types
(Same as v0.1.x)

### 12.3 Step Types

#### Poll Step (NEW)
Poll a register field until a condition is met or timeout occurs. Essential for PLL locks and calibration loops.

```yaml
- type: "poll"
  register: "STATUS_REG"
  field: "PLL_LOCK"           # Optional field name
  expect: 1                   # Expected value
  mask: 0x01                  # Optional mask (default: field mask or 0xFF..)
  interval_ms: 10             # Polling interval
  timeout_ms: 100             # Max time to wait
  on_timeout: "error"         # error (default), warning, continue
  description: "Wait for PLL lock"
```

#### Loop Step (Enhanced)
Supports iterations and break conditions.

```yaml
- type: "loop"
  count: 10                   # Explicit iteration count
  # OR
  max_iterations: 100         # Safety limit for break-based loops
  break_condition: "status == 1" # Optional expression
  steps: [ ... ]
```

#### Write Calculated Step (NEW)
Write a value derived from parameters, arguments, or board components using the Expression Language.

```yaml
- type: "write_calculated"
  register: "INTERPOLATION_CTRL"
  value_expression: "interpolation == 2 ? 0x01 : 0x00"
```

#### If Step (Enhanced)
Supports complex expressions.

```yaml
- type: "if"
  condition: "board.components.r_sense.value < 0.05"
  then: [ ... ]
  else: [ ... ]
```

#### Wait, Write, Read, Verify, Call
(Same as v0.1.x, but `verify` is essentially a single-shot `poll`).

### 12.4 Complete Example (AD9152 Startup)

```yaml
sequences:
  - id: "ad9152_startup"
    steps:
      - type: "write"
        register: "SPI_INTF_CONFIG_A"
        value: 0x81
        description: "Soft Reset"
      
      - type: "wait"
        duration_ms: 10
        
      # Loop with polling
      - type: "loop"
        max_iterations: 3
        steps:
          - type: "write"
            register: "DLL_RESET"
            value: 0x01
          - type: "poll"
            register: "DLL_STATUS"
            field: "LOCKED"
            expect: 1
            timeout_ms: 50
            on_timeout: "continue" # Retry loop
          - type: "if"
            condition: "last_poll.result == 'success'"
            then: [{ type: "break" }]
```

---

## 13. Constraints Section

The `constraints` section defines operating limits and validation rules.

### 12.1 Structure

```yaml
constraints:
  - id: "<unique_id>"
    type: "<constraint_type>"
    description: "<description>"
    severity: "<error|warning|info>"
    # Type-specific fields...
```

### 12.2 Constraint Types

Constraints define **runtime validation rules** - relationships and dependencies that tools can check. Static specifications (voltage ranges, temperature limits, frequency limits) belong in the `specifications` section, not here.

#### Power Sequence Constraint
```yaml
- id: "supply_sequence"
  type: "power_sequence"
  description: "AVDD must be applied before or with IOVDD"
  severity: "error"
  rule: "avdd.rise_time <= iovdd.rise_time"
```

#### Timing Constraint
```yaml
- id: "wake_timing"
  type: "timing"
  description: "Minimum delay after exiting sleep"
  severity: "error"
  after_event: "SLEEP_ENZ = 1"
  before_event: "register_write"
  min_delay_ms: 2
```

#### Register Dependency Constraint
```yaml
- id: "pll_config_order"
  type: "register_dependency"
  description: "PLL must be configured before enabling"
  severity: "error"
  prerequisite:
    register: "CLK_CFG1"
    page: 0
  dependent:
    register: "CLK_CFG0"
    page: 0
    field: "PLL_EN"
    value: 1
```

#### Mutual Exclusion Constraint
```yaml
- id: "clock_source"
  type: "mutual_exclusion"
  description: "Only one clock source can be active"
  severity: "error"
  fields:
    - { page: 0, register: "CLK_CFG0", field: "MCLK_EN" }
    - { page: 0, register: "CLK_CFG0", field: "BCLK_EN" }
    - { page: 0, register: "CLK_CFG0", field: "PLL_EN" }
  max_active: 1
```

---

## 14. Resolution Process

### 14.1 Overview

ICED files are processed in multiple phases:

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  Parse YAML │ -> │   Resolve   │ -> │  Evaluate   │ -> │ Deserialize │
│  (serde)    │    │   extends   │    │    when     │    │  to Types   │
└─────────────┘    │   + $ref    │    │ conditions  │    └─────────────┘
                   └─────────────┘    └─────────────┘
```

### 14.2 Phase 1: YAML Parse

Standard YAML parsing using `serde_yaml`. The result is a `serde_yaml::Value` tree.

### 14.3 Phase 2: Extends Resolution

1. Check for `extends` field
2. For each path in `extends` (in order):
   a. Resolve path relative to current file
   b. Recursively resolve that file (including its `extends`)
   c. Deep merge into accumulator
3. Deep merge current file content on top
4. Track inheritance chain for circular reference detection

### 14.4 Phase 3: Reference Resolution

1. Walk the entire tree looking for `$ref` fields
2. For each `$ref`:
   a. Parse the reference (file path + JSON pointer)
   b. Load and resolve the referenced file (if external)
   c. Navigate to the referenced location
   d. Replace `$ref` node with referenced content
   e. Merge any sibling keys on top
3. Detect circular references

### 14.5 Phase 4: Parameter Evaluation

1. Collect all `parameters` (inherited and local)
2. Walk the tree looking for `when` fields
3. For each `when`:
   a. Parse the condition expression
   b. Evaluate against parameters
   c. If false, remove the containing element
   d. If true, remove the `when` field
4. Perform string interpolation (`${param}`)

### 14.6 Phase 5: Deserialization

Deserialize the resolved `serde_yaml::Value` into typed Rust structures.

### 14.7 CLI Support

```bash
# Resolve and output final YAML (for debugging)
viced resolve device.yml

# Resolve and output as JSON
viced resolve device.yml --format json

# Lint the resolved file
viced lint device.yml

# Show inheritance tree
viced resolve device.yml --show-tree
```

---

## 15. File Organization

### 15.1 Recommended Structure

```
iced/
├── common/                      # Vendor-agnostic common definitions
│   ├── interfaces/
│   │   ├── i2c_target.yml
│   │   ├── spi_target.yml
│   │   └── audio_serial.yml
│   ├── timing/
│   │   ├── i2c_standard.yml
│   │   ├── i2c_fast.yml
│   │   └── i2c_fast_plus.yml
│   └── packages/
│       ├── vqfn24.yml
│       └── tssop24.yml
│
├── families/                    # Device family definitions
│   └── tac5xxx/
│       ├── base.yml             # Common to all TAC5xxx
│       ├── adc_stereo.yml       # 2-channel ADC module
│       ├── adc_mono.yml         # 1-channel ADC module
│       ├── dac_quad.yml         # 4-channel DAC module
│       ├── dac_stereo.yml       # 2-channel DAC module
│       ├── registers/
│       │   ├── page0_common.yml # Shared Page 0 registers
│       │   ├── page0_adc.yml    # ADC-specific Page 0
│       │   ├── page0_dac.yml    # DAC-specific Page 0
│       │   ├── adc_coefficients.yml
│       │   └── dac_coefficients.yml
│       ├── sequences/
│       │   ├── power_up.yml
│       │   ├── stereo_rec.yml
│       │   └── stereo_play.yml
│       └── specifications/
│           ├── high_performance.yml  # TAC5212/5211 specs
│           └── standard.yml          # TAC5112/5111 specs
│
├── devices/                     # Final device definitions
│   ├── tac5212.iced.yml
│   ├── tac5112.iced.yml
│   ├── tac5211.iced.yml
│   └── tac5111.iced.yml
│
└── schema/
    └── iced_v0.2.0.json         # JSON Schema
```

### 15.2 Module Guidelines

**Base Module (`base.yml`):**
- Package information
- Common interfaces (I2C, SPI, audio serial)
- Shared pin definitions (control pins, power pins)
- Common Page 0 registers (reset, sleep, clock)
- Common sequences (power up, sleep)

**Feature Modules (`adc_stereo.yml`, `dac_quad.yml`):**
- Feature-specific registers
- Feature-specific pin assignments
- Feature-specific sequences

**Specification Modules (`high_performance.yml`):**
- Electrical specifications
- Timing specifications
- Performance grades

### 15.3 Device File Guidelines

Device files should be concise, primarily composing modules:

```yaml
# devices/tac5212.iced.yml
iced_version: "0.2.0"

extends:
  - "../families/tac5xxx/base.yml"
  - "../families/tac5xxx/adc_stereo.yml"
  - "../families/tac5xxx/dac_quad.yml"
  - "../families/tac5xxx/registers/adc_coefficients.yml"
  - "../families/tac5xxx/registers/dac_coefficients.yml"
  - "../families/tac5xxx/specifications/high_performance.yml"

device:
  metadata:
    part_number: "TAC5212"
    vendor: "Texas Instruments"
    datasheet_reference:
      document_id: "SLASF23A"
      revision: "January 2025"
      url: "https://www.ti.com/lit/ds/symlink/tac5212.pdf"
      
  classification:
    category: "AUDIO_CODEC"
    sub_category: "ADC_DAC_STEREO"
```

---

## 16. Examples

### 16.1 TAC5xxx Family Base

```yaml
# families/tac5xxx/base.yml
iced_version: "0.2.0"

parameters:
  adc_channels: 2
  dac_channels: 4
  has_pdm: true

device:
  metadata:
    vendor: "Texas Instruments"
    vendor_id: "TI"
    family: "TAC5xxx"
    package:
      type: "VQFN"
      pins: 24
      pitch_mm: 0.5
      dimensions:
        length_mm: 4.0
        width_mm: 4.0
        
  classification:
    application_domain:
      - "Professional Audio"
      - "Industrial"
      - "Communications"

interfaces:
  - id: "i2c_control"
    type: "i2c"
    role: "target"
    addresses: [0x50, 0x51]
    speed_modes: ["standard", "fast", "fast_plus"]
    max_frequency_khz: 1000
    
  - id: "spi_control"
    type: "spi"
    role: "target"
    mode: 0
    max_frequency_mhz: 20
    
  - id: "primary_audio"
    type: "audio_serial"
    role: "target"
    formats: ["i2s", "left_justified", "tdm"]
    word_lengths: [16, 20, 24, 32]
    
  - id: "pdm_mic"
    type: "pdm"
    role: "controller"
    channels: 4
    when: "has_pdm"

pins:
  total_count: 24
  package_type: "VQFN-24"
  pin_mapping:
    # Power pins (always present)
    - { pin: 1, signal: "DREG", type: "POWER" }
    - { pin: 6, signal: "IOVDD", type: "POWER" }
    - { pin: 14, signal: "AVDD", type: "POWER" }
    
    # Digital control (always present)
    - { pin: 2, signal: "BCLK", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 3, signal: "FSYNC", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 4, signal: "DOUT", type: "DIGITAL", direction: "OUTPUT" }
    - { pin: 7, signal: "GPIO1", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 8, signal: "GPIO2", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 9, signal: "SCL_SCLK", type: "DIGITAL", direction: "INPUT" }
    - { pin: 10, signal: "SDA_PICO", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 11, signal: "GPO1_SS", type: "DIGITAL", direction: "INPUT" }
    - { pin: 12, signal: "GPI1_POCI", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 13, signal: "ADDR", type: "DIGITAL", direction: "INPUT" }
    
    # DAC input (conditional)
    - pin: 5
      signal: "DIN"
      type: "DIGITAL"
      direction: "INPUT"
      when: "dac_channels > 0"
    - pin: 5
      signal: "NC"
      type: "NC"
      when: "dac_channels == 0"
    
    # Analog common
    - { pin: 19, signal: "MICBIAS", type: "ANALOG" }
    - { pin: 20, signal: "VREF", type: "ANALOG" }

sequences:
  - $ref: "sequences/power_up.yml#/sequences/0"
```

### 16.2 TAC5112 (ADC-Only Device)

```yaml
# devices/tac5112.iced.yml
iced_version: "0.2.0"

extends:
  - "../families/tac5xxx/base.yml"
  - "../families/tac5xxx/adc_stereo.yml"
  - "../families/tac5xxx/registers/adc_coefficients.yml"
  - "../families/tac5xxx/specifications/standard.yml"

parameters:
  dac_channels: 0    # No DAC

device:
  metadata:
    part_number: "TAC5112"
    variant: "ADC-Only"
    datasheet_reference:
      document_id: "SLASF24"
      
  classification:
    category: "AUDIO_ADC"
    sub_category: "ADC_STEREO"

# Override ADC-only pins (21-24 are NC)
pins:
  pin_mapping:
    - { pin: 21, signal: "NC", type: "NC" }
    - { pin: 22, signal: "NC", type: "NC" }
    - { pin: 23, signal: "NC", type: "NC" }
    - { pin: 24, signal: "NC", type: "NC" }

# Override specifications for this variant
specifications:
  electrical:
    adc:
      - parameter: "dynamic_range"
        typ: 105
        unit: "dB"
```

### 16.3 Shared Sequence Module

```yaml
# families/tac5xxx/sequences/power_up.yml
sequences:
  - id: "tac5xxx_power_up"
    name: "TAC5xxx Power-Up"
    type: "power_up"
    timing_critical: true
    steps:
      - type: "wait"
        duration_ms: 2
        description: "Wait for supplies"
        
      - type: "write"
        page: 0
        register: "DEV_MISC_CFG"
        value: 0x09
        description: "Exit sleep, VREF quick-charge"
        
      - type: "wait"
        duration_ms: 2
        description: "Internal wake-up"
        
      - type: "verify"
        page: 0
        register: "AVDD_IOVDD_STS"
        mask: 0x02
        expected: 0x00
        timeout_ms: 50
        description: "Check no brownout"
```

---

## 17. Migration from v0.1.x

### 17.1 Compatibility

v0.1.x files are valid v0.2.0 files. New features are additive.

### 17.2 Recommended Migration Steps

1. **Update version**: Change `iced_version` to `"0.2.0"`

2. **Extract common content**: For device families, factor out shared content into module files

3. **Add extends**: Reference the new module files

4. **Add specifications**: Extract electrical/timing data from comments or external docs

5. **Add sequences**: Convert initialization procedures to sequence definitions

6. **Add board requirements**: Move board-specific components/supplies to `board_requirements`

7. **Refine sequences**: Replace polling loops in scripts with native `poll` sequence steps

### 17.3 Tooling Support

```bash
# Check compatibility
viced check-compat device.yml

# Suggest refactoring opportunities
viced analyze device.yml --suggest-modules

# Validate v0.2.0 features
viced lint device.yml --schema-version 0.2.0
```

---

## Appendix A: JSON Schema

The complete JSON Schema for v0.2.0 will be provided in:
`iced/schema/iced_v0.2.0.json`

## Appendix B: Expression Language

The Expression Language is used in `when` conditions, `if` step conditions, `write_calculated` values, and `board_dependency` formulas.

### B.1 Grammar

```ebnf
expression     = or_expr ;
or_expr        = and_expr { "||" and_expr } ;
and_expr       = bit_or_expr { "&&" bit_or_expr } ;
bit_or_expr    = bit_xor_expr { "|" bit_xor_expr } ;
bit_xor_expr   = bit_and_expr { "^" bit_and_expr } ;
bit_and_expr   = equality_expr { "&" equality_expr } ;
equality_expr  = relational_expr { ("==" | "!=") relational_expr } ;
relational_expr = shift_expr { ("<" | "<=" | ">" | ">=") shift_expr } ;
shift_expr     = additive_expr { ("<<" | ">>") additive_expr } ;
additive_expr  = multiplicative_expr { ("+" | "-") multiplicative_expr } ;
multiplicative_expr = unary_expr { ("*" | "/" | "%") unary_expr } ;
unary_expr     = [ "!" | "-" | "~" ] primary ;
primary        = identifier | number | string | "(" expression ")" | function_call ;
function_call  = identifier "(" [ expression { "," expression } ] ")" ;
identifier     = letter { letter | digit | "_" | "." } ;
number         = digit { digit } [ "." digit { digit } ] ;
string         = '"' { character } '"' ;
```

### B.2 Variables
*   `parameters.<name>`: Device parameters
*   `board.components.<id>.value`: Component value
*   `registers.<name>.<field>`: Current register field value
*   `args.<name>`: Sequence arguments

### B.3 Built-in Functions
*   `min(a, b)`
*   `max(a, b)`
*   `clamp(val, min, max)`

## Appendix C: Reference Implementations

- **Rust Parser**: `loadiced` crate
- **CLI Tool**: `viced`
- **VS Code Extension**: `iced-lang` (planned)

---

## Appendix D: Default Values

This appendix documents the default values for optional fields.

### Register Map Defaults

| Field | Default | Description |
|-------|---------|-------------|
| `register_map.address_width_bits` | `8` | Address width in bits |
| `address_blocks[].memory_type` | `"volatile"` | Memory persistence |
| `registers[].register_type` | `"data"` | Register purpose |
| `registers[].width_bits` | `8` | Register width |
| `fields[].access` | `"rw"` | Field access type |

### Interface Defaults

| Field | Default | Description |
|-------|---------|-------------|
| `interfaces[].role` | `"target"` | Protocol role |
| `spi.mode` | `0` | SPI clock polarity/phase |
| `spi.word_bits` | `8` | SPI word size |

### Power Stages Defaults

| Field | Default | Description |
|-------|---------|-------------|
| `dead_time_ns.configurable` | `false` | Whether dead time is programmable |

### Sequence Defaults

| Field | Default | Description |
|-------|---------|-------------|
| `sequences[].timing_critical` | `false` | Whether timing must be precise |
| `verify.timeout_ms` | `100` | Polling timeout |

### Constraint Defaults

| Field | Default | Description |
|-------|---------|-------------|
| `constraints[].severity` | `"error"` | Validation severity |

---

## Appendix E: Standard Units

This appendix defines canonical unit strings. The linter validates that all `unit` fields use these exact strings.

### Electrical Units

| Unit | Description | Example |
|------|-------------|---------|
| `"V"` | Volts | Supply voltage |
| `"mV"` | Millivolts | Offset voltage |
| `"uV"` | Microvolts | Noise |
| `"A"` | Amperes | Current |
| `"mA"` | Milliamperes | Supply current |
| `"uA"` | Microamperes | Sleep current |
| `"nA"` | Nanoamperes | Leakage current |
| `"ohm"` | Ohms | Resistance |
| `"kohm"` | Kilohms | Pull-up resistance |
| `"Mohm"` | Megohms | Input impedance |
| `"pF"` | Picofarads | Capacitance |
| `"nF"` | Nanofarads | Decoupling caps |
| `"uF"` | Microfarads | Bulk caps |

### Frequency Units

| Unit | Description | Example |
|------|-------------|---------|
| `"Hz"` | Hertz | Low frequency |
| `"kHz"` | Kilohertz | Audio sample rates |
| `"MHz"` | Megahertz | SPI clock |
| `"GHz"` | Gigahertz | SerDes lane rate |

### Time Units

| Unit | Description | Example |
|------|-------------|---------|
| `"s"` | Seconds | Long delays |
| `"ms"` | Milliseconds | Power-up delays |
| `"us"` | Microseconds | Register access |
| `"ns"` | Nanoseconds | Setup/hold times |
| `"ps"` | Picoseconds | Jitter |

### Temperature Units

| Unit | Description | Example |
|------|-------------|---------|
| `"C"` | Degrees Celsius | Operating temp |
| `"C/W"` | Degrees per Watt | Thermal resistance |

### Audio/Signal Units

| Unit | Description | Example |
|------|-------------|---------|
| `"dB"` | Decibels | SNR, THD, gain |
| `"dBFS"` | Decibels full scale | Digital level |
| `"dBm"` | Decibels milliwatt | RF power |
| `"Vrms"` | Volts RMS | Audio output |
| `"Vpp"` | Volts peak-to-peak | Signal swing |

### Percentage

| Unit | Description | Example |
|------|-------------|---------|
| `"%"` | Percent | Accuracy, tolerance |
| `"ppm"` | Parts per million | Clock accuracy |

### Data Units

| Unit | Description | Example |
|------|-------------|---------|
| `"bit"` | Bits | Resolution |
| `"byte"` | Bytes | Memory size |
| `"Gbps"` | Gigabits per second | Lane rate |
| `"Mbps"` | Megabits per second | Data rate |

---

## Revision History

| Version | Date | Changes |
|---------|------|---------|
| 0.2.0-draft | 2026-01-12 | Initial draft |
