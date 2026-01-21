# ICED Authoring Guide

**Version**: v0.1.0  
**For**: ICED device file authors and contributors

## Quick Start

### 1. File Structure

```yaml
iced_version: "0.1.0"

imports:
  - "ice:std/protocols/i2c"

meta:
  name: "device_name"
  manufacturer: "Company"
  protocol: i2c

config:
  protocol:
    type: i2c
    address: 0x48

registers:
  - addr: 0x00
    name: "REG_NAME"
    width: 8
    access: rw
    reset_value: 0x00

sequences:
  - name: "initialize"
    steps:
      - type: write
        reg: "REG_NAME"
        value: 0x42
```

### 2. Naming Conventions

| Element  | Convention      | Example    |
|----------|-----------------|------------|
| Register | SCREAMING_SNAKE | MODE_CTRL  |
| Field    | SCREAMING_SNAKE | ADC_MODE   |
| Sequence | snake_case      | initialize |
| Template | snake_case      | set_mode   |

## Authoring Workflow

### Step 1: Prepare

1. Download IC datasheet
2. Identify protocol (I2C/SPI/JESD204B/I2S/PDM)
3. Extract register map table
4. Note reset values and initialization sequence

### Step 2: Create File

```bash
cd devices/
touch new_device.ice
```

### Step 3: Add Metadata

```yaml
iced_version: "0.1.0"

imports:
  - "ice:std/protocols/i2c"

meta:
  name: "new_device"
  version: "0.1.0"
  manufacturer: "Company Name"
  description: "Brief device description"
  datasheet: "https://link-to-datasheet.pdf"
  tags: ["audio", "i2c", "dac"]
  protocol: i2c
```

### Step 4: Configure Protocol

```yaml
config:
  protocol:
    type: i2c
    address: 0x48
    clock_speed: 400000
    address_mode: "7-bit"
```

### Step 5: Define Registers

```yaml
registers:
  - addr: 0x00
    name: "DEVICE_ID"
    width: 8
    access: ro
    reset_value: 0x52
    description: "Device ID register"
    
  - addr: 0x01
    name: "MODE_CTRL"
    width: 8
    access: rw
    reset_value: 0x00
    description: "Mode control"
    fields:
      - name: "MODE_CTRL"
        bit_range: "7:6"
        description: "ADC mode select"
        enums:
          - name: "Off"
            value: 0
          - name: "Single"
            value: 1
      - name: "DAC_EN"
        bit_range: "0"
```

### Step 6: Create Initialization Sequence

```yaml
sequences:
  - name: "initialize"
    description: "Power-on initialization"
    steps:
      - type: write
        reg: "POWER_CTRL"
        value: 0x80
      - type: delay
        duration: "10ms"
      - type: read
        reg: "STATUS"
        validate:
          field: "READY"
          expected: 1
```

### Step 7: Validate

```bash
litho validate devices/new_device.ice
```

## Common Patterns

### Multi-Step Init

```yaml
sequences:
  - name: "initialize"
    steps:
      - type: write
        reg: "POWER_CTRL"
        value: 0xFF
      - type: delay
        duration: "1ms"
      - type: read
        reg: "STATUS"
        validate:
          field: "READY"
          expected: 1
```

### Calibration Loop

```yaml
sequences:
  - name: "calibrate"
    steps:
      - type: write
        reg: "CAL_START"
        value: 1
      - type: loop
        count: 100
        steps:
          - type: read
            reg: "CAL_STATUS"
          - type: conditional
            condition: "CAL_STATUS.DONE == 1"
            then:
              - type: break
          - type: delay
            duration: "10ms"
```

## Best Practices

1. **Order registers by address** (ascending)
2. **Include reset_value** for all registers
3. **Document reserved bits** as separate fields
4. **Use datasheet terminology** for field names
5. **Add delays** after power/clock changes
6. **Validate critical status** in sequences

## Common Issues

| Issue | Cause | Fix |
|-------|-------|-----|
| Overlapping bits | Field bit ranges overlap | Check field bits, ensure no overlap |
| Sequence fails | Register not ready | Add delay before step |
| Template error | Parameter syntax wrong | Use `{{param_name}}` syntax |

## References

- **Spec**: `spec/SPECIFICATION.md`
- **Protocols**: `std/README.md`
- **Examples**: `examples/`

---

**Maintainer**: thuvasooriya  
**Last Updated**: 2025-10-21
