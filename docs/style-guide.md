# ICED Specification Style Guide

Conventions for IC device specifications in the ICED (IC Evaluation Description) format.

## File Structure

### Directory Layout

```
iced/
├── spec/               # Language specification
│   ├── SPECIFICATION.md
│   └── CHANGELOG.md
├── schema/             # JSON Schema for validation
│   └── iced_v0.1.0.json
├── devices/            # Device specifications
│   ├── tac5212.yml
│   ├── ad9152.yml
│   └── mcf8329a.yml
└── docs/               # Tutorials and references
```

### File Naming

| Type | Convention | Example |
|------|------------|---------|
| Device specs | `{vendor}{part}{variant}.yml` | `tac5212.yml`, `ad9152a.yml` |
| Schema files | `iced_v{version}.json` | `iced_v0.1.0.json` |
| Documentation | `{topic}.md` | `getting-started.md` |

- Lowercase alphanumeric only
- No hyphens or underscores in device names
- Version in schema filename matches spec version

## YAML Formatting

### Indentation

- 2 spaces per level
- No tabs
- Consistent throughout file

```yaml
device:
  metadata:
    name: TAC5212
    vendor: Texas Instruments
  registers:
    - name: CONFIG
      address: 0x00
```

### Line Length

- Max 100 characters
- Break long descriptions with YAML multiline

```yaml
description: |
  Configuration register for the analog front-end.
  Controls gain, filter settings, and power modes.
```

### Quoting

```yaml
# No quotes for simple strings
name: CONFIG
vendor: Texas Instruments

# Quotes for special characters or numeric-like strings
part_number: "TAC5212"
version: "1.0"

# Single quotes for strings with colons
description: 'Address: 0x00'
```

## Document Structure

### Required Sections

```yaml
iced_version: "0.1.0"

device:
  metadata:
    name: DEVICE_NAME
    vendor: Vendor Name
    category: codec | adc | dac | sensor | motor | power | memory | other
    
  interfaces:
    - type: i2c | spi | uart
      # interface-specific config
      
  registers:
    - name: REGISTER_NAME
      address: 0x00
      # register definition
```

### Section Order

1. `iced_version` - always first
2. `device.metadata` - identification
3. `device.interfaces` - communication
4. `device.pins` - optional, physical pinout
5. `device.registers` - register map
6. `device.sequences` - optional, initialization/test sequences

## Naming Conventions

### Registers

```yaml
registers:
  # SCREAMING_SNAKE_CASE for register names
  - name: CONFIG_REG
    address: 0x00
    
  - name: STATUS_FLAGS
    address: 0x01
    
  # Numbered registers use suffix
  - name: DATA_OUT_0
    address: 0x10
  - name: DATA_OUT_1
    address: 0x11
```

### Fields

```yaml
fields:
  # SCREAMING_SNAKE_CASE for field names
  - name: ENABLE
    bits: [7]
    
  - name: GAIN_CTRL
    bits: [6, 4]
    
  # Reserved fields explicitly named
  - name: RESERVED
    bits: [3, 0]
    access: R
```

### Enumerations

```yaml
fields:
  - name: MODE
    bits: [2, 0]
    values:
      # SCREAMING_SNAKE_CASE for enum names
      STANDBY: 0x0
      ACTIVE: 0x1
      LOW_POWER: 0x2
```

## Register Definitions

### Address Format

```yaml
# Hex with 0x prefix, lowercase letters
address: 0x00
address: 0x1a
address: 0xff

# NOT: 0X00, 0x1A, 00h
```

### Bit Ranges

```yaml
fields:
  # Single bit: array with one element
  - name: ENABLE
    bits: [7]
    
  # Bit range: [MSB, LSB] inclusive
  - name: VALUE
    bits: [6, 0]  # bits 6 down to 0 (7 bits)
    
  # NOT: bits: 7, bits: "7:0", bits: [0, 6]
```

### Access Types

```yaml
access: R      # Read-only
access: W      # Write-only
access: RW     # Read-write
access: RC     # Read to clear
access: W1C    # Write 1 to clear
access: W1S    # Write 1 to set
```

### Default Values

```yaml
# Hex for register defaults
default: 0x00

# Binary for single-bit fields in comments
fields:
  - name: ENABLE
    bits: [7]
    default: 0  # or 1
```

## Interface Definitions

### I2C

```yaml
interfaces:
  - type: i2c
    address: 0x48        # 7-bit address
    address_bits: 7      # 7 or 10
    speed: 400000        # Hz (standard: 100000, fast: 400000)
```

### SPI

```yaml
interfaces:
  - type: spi
    mode: 0              # CPOL=0, CPHA=0
    max_speed: 10000000  # Hz
    bit_order: msb       # msb or lsb
    word_size: 8         # bits
```

## Documentation in Specs

### Register Descriptions

```yaml
registers:
  - name: CONFIG
    address: 0x00
    description: Main configuration register
    
    fields:
      - name: ENABLE
        bits: [7]
        description: Device enable (1=on, 0=standby)
        
      - name: GAIN
        bits: [4, 2]
        description: Analog gain setting
        values:
          GAIN_0DB: 0x0
          GAIN_6DB: 0x1
          GAIN_12DB: 0x2
```

### Cross-References

```yaml
# Reference related registers
- name: STATUS
  address: 0x01
  description: |
    Status flags. Clear by writing to STATUS_CLR register.
    See also: STATUS_CLR (0x02)
```

### Datasheet References

```yaml
device:
  metadata:
    name: TAC5212
    datasheet: "https://www.ti.com/lit/ds/symlink/tac5212.pdf"
    datasheet_page: 42  # register map starts here
```

## Sequences

### Initialization

```yaml
sequences:
  - name: init
    description: Power-up initialization sequence
    steps:
      - register: CONFIG
        value: 0x00
        delay_ms: 10
        
      - register: ENABLE
        value: 0x01
```

### Conditional Steps

```yaml
sequences:
  - name: configure_gain
    parameters:
      - name: gain_db
        type: int
        range: [0, 24]
    steps:
      - register: GAIN_CTRL
        value: "{{ gain_db / 6 }}"
```

## Validation Rules

### Schema Validation

All specs must pass JSON Schema validation:

```bash
just validate devices/tac5212.yml
```

### Semantic Rules

1. Register addresses must be unique within a device
2. Field bit ranges must not overlap within a register
3. Field bit ranges must fit within register width
4. Enum values must fit within field bit width
5. Default values must be valid for access type (no defaults for W-only)

## Version Management

### Spec Version

```yaml
# Top of every device file
iced_version: "0.1.0"
```

### Changelog

Document spec changes in `spec/CHANGELOG.md`:

```markdown
## [0.1.0] - 2025-01-01

### Added
- Initial ICED specification
- JSON Schema validation
- I2C and SPI interface support
```

## Examples

### Minimal Device

```yaml
iced_version: "0.1.0"

device:
  metadata:
    name: EXAMPLE
    vendor: Example Corp
    category: sensor
    
  interfaces:
    - type: i2c
      address: 0x48
      
  registers:
    - name: DEVICE_ID
      address: 0x00
      access: R
      default: 0x42
      description: Device identification register
```

### Complete Register

```yaml
- name: CONFIG
  address: 0x01
  access: RW
  default: 0x00
  description: Main configuration register
  
  fields:
    - name: ENABLE
      bits: [7]
      access: RW
      default: 0
      description: Device enable
      values:
        DISABLED: 0
        ENABLED: 1
        
    - name: MODE
      bits: [5, 4]
      access: RW
      default: 0
      description: Operating mode
      values:
        STANDBY: 0x0
        NORMAL: 0x1
        LOW_POWER: 0x2
        
    - name: RESERVED
      bits: [3, 0]
      access: R
      description: Reserved, read as 0
```
