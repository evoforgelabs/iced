# ICED Import/Template System Design Research

**Date:** January 12, 2026  
**Purpose:** Design inheritance and templating for ICED to support device families

## Problem Statement

TAC5212 and TAC5112 are pin-compatible, register-compatible devices that share ~95% of their definitions. Currently:
- TAC5212: 9,193 lines
- TAC5112: 505 lines (incomplete)

Without inheritance, maintaining both requires duplicating ~8,000+ lines of YAML. This is error-prone and unmaintainable. We need a system where:
1. Common definitions are shared
2. Device-specific differences are clearly expressed
3. The result is still valid, parseable YAML
4. Standard `serde_yaml` works (no custom parser extensions)

## Concrete Example: TAC5xxx Family

| Feature | TAC5212 | TAC5112 | TAC5211 | TAC5111 |
|---------|---------|---------|---------|---------|
| ADC Channels | 2 | 2 | 1 | 1 |
| DAC Channels | 4 | 0 | 2 | 0 |
| Dynamic Range (ADC) | 119dB | 105dB | 119dB | 105dB |
| Pin 5 (DIN) | DAC input | NC | DAC input | NC |
| Pins 21-24 | DAC outputs | NC | DAC outputs | NC |
| DAC Registers | Present | Absent | Present | Absent |

**What's Shared (~95%):**
- Package/pinout (24-pin VQFN)
- I2C/SPI control interface
- Audio serial interface (TDM/I2S)
- PDM microphone interface
- ADC signal chain registers
- Clocking/PLL registers
- GPIO configuration
- Most Page 0 configuration registers

**What's Different (~5%):**
- DAC-related registers (absent in TAC5112/5111)
- Pin 5 and pins 21-24 function
- Performance specifications (dynamic range, THD+N)
- Power consumption values

## Industry Approaches Analyzed

### 1. IP-XACT (IEEE 1685)

**Mechanism:** Composition + Parameterization (not inheritance)
- Define components in `typeDefinitions`
- Instantiate with parameters
- Use `isPresent` for conditional inclusion

**Pros:**
- Industry standard
- `isPresent` is powerful for variants

**Cons:**
- No true inheritance ("Device B = Device A + extras")
- Verbose XML
- Complex parameter resolution

### 2. SystemRDL

**Mechanism:** Named definitions + instantiation + `ispresent`
```systemrdl
reg my_reg #(boolean HAS_DMA = true) {
    field { ispresent = HAS_DMA; } dma_enable;
};
```

**Pros:**
- Clean parameterization
- `ispresent` for conditional features

**Cons:**
- No component inheritance (can't extend a reg)
- Complex spec to implement

### 3. DeviceTree (.dts/.dtsi)

**Mechanism:** Include + Merge + Override
```dts
// In soc.dtsi:
uart0: serial@1c28000 {
    compatible = "snps,dw-apb-uart";
    status = "disabled";
};

// In board.dts:
#include "soc.dtsi"
&uart0 {
    status = "okay";
    pinctrl-0 = <&uart0_pins>;
};
```

**Pros:**
- Simple mental model
- Label-based targeting
- Last-one-wins override

**Cons:**
- Implicit merging can obscure source of truth
- Requires custom compiler (dtc)

### 4. YAML Native Features

#### Anchors/Aliases (`&anchor`, `*alias`)
```yaml
defaults: &defaults
  timeout: 30s
  retries: 3

job1:
  <<: *defaults  # Merge
  name: "Job 1"
```

**Limitations:**
- Single-file only (cannot reference across files)
- Merge key `<<` removed from YAML 1.2 spec
- `serde_yaml` does NOT support `<<` natively

#### $ref (JSON Schema / OpenAPI convention)
```yaml
field:
  $ref: "/schemas/types.yaml#/definitions/uint32"
```

**Approach:**
- Not a YAML feature - requires resolver layer
- Used extensively in Linux kernel DT bindings
- Used in OpenAPI/Swagger

**Pros:**
- Works with standard YAML parsers
- Explicit about what's being referenced
- Cross-file by design

**Cons:**
- Requires custom resolution pass after parsing
- Sibling keys behavior varies by implementation

## Trade-off Analysis

| Approach | YAML Valid | serde_yaml | Cross-File | Override | Complexity |
|----------|------------|------------|------------|----------|------------|
| YAML `<<` merge | Yes* | NO | No | Yes | Low |
| `$ref` convention | Yes | Yes | Yes | Partial | Medium |
| `extends` field | Yes | Yes | Yes | Yes | Medium |
| External tool (CUE) | N/A | N/A | Yes | Yes | High |

*YAML 1.1 only, removed in 1.2

## Recommended Design: Explicit `extends` + `$ref`

### Approach Overview

Use explicit schema fields that are resolved by `loadiced` after initial YAML parse:

1. **`extends`** - Device-level inheritance (one device extends another)
2. **`$ref`** - Component-level references (reuse register definitions, sequences, etc.)
3. **`definitions`** - Local reusable components within a file
4. **`parameters`** + `when` - Conditional inclusion based on device parameters

### Syntax Design

#### Device-Level Inheritance (`extends`)

```yaml
# tac5112.yml
iced_version: "0.2.0"

extends: "./tac5212.yml"  # Inherit everything from TAC5212

device:
  metadata:
    part_number: "TAC5112"  # Override
    variant: "ADC-Only"
    datasheet_reference:
      document_id: "SLASF24"
      
  classification:
    category: "AUDIO_ADC"  # Override
    sub_category: "ADC_STEREO"

# Remove DAC-related content
remove:
  - "pins.pin_mapping[signal=DIN]"
  - "pins.pin_mapping[signal=OUT1P]"
  - "pins.pin_mapping[signal=OUT1M]"
  - "pins.pin_mapping[signal=OUT2P]"
  - "pins.pin_mapping[signal=OUT2M]"
  - "register_map.address_blocks[name~=DAC*]"
  - "register_map.address_blocks[page>=15 && page<=18]"

# Add TAC5112-specific content
pins:
  pin_mapping:
    - { pin: 5, signal: "NC", type: "NC", description: "No connection (no DAC)" }
    - { pin: 21, signal: "NC", type: "NC" }
    - { pin: 22, signal: "NC", type: "NC" }
    - { pin: 23, signal: "NC", type: "NC" }
    - { pin: 24, signal: "NC", type: "NC" }
```

#### Component References (`$ref`)

```yaml
# common/tac5xxx_interfaces.yml
definitions:
  i2c_control: &i2c_control
    interface_id: "i2c_control"
    interface_type: "I2C"
    role: "TARGET"
    address_7bit_low: 0x50
    address_7bit_high: 0x51
    speed_modes: ["standard", "fast", "fast_plus"]
    max_frequency_khz: 1000
    
  spi_control: &spi_control
    interface_id: "spi_control"
    interface_type: "SPI"
    role: "TARGET"
    mode: 0
    max_frequency_mhz: 20
```

```yaml
# tac5212.yml
interfaces:
  - $ref: "common/tac5xxx_interfaces.yml#/definitions/i2c_control"
  - $ref: "common/tac5xxx_interfaces.yml#/definitions/spi_control"
  - interface_id: "audio_serial"
    # ... device-specific
```

#### Parameterized Templates

```yaml
# templates/audio_codec.yml
parameters:
  adc_channels: 2
  dac_channels: 4
  has_pdm: true

pins:
  pin_mapping:
    - when: "dac_channels > 0"
      pin: 5
      signal: "DIN"
      type: "DIGITAL"
    - when: "dac_channels == 0"
      pin: 5
      signal: "NC"
      type: "NC"
```

```yaml
# tac5112.yml
extends: "templates/audio_codec.yml"
parameters:
  adc_channels: 2
  dac_channels: 0  # Removes DAC-related pins/registers
  has_pdm: true
```

### Merge Semantics

Following DeviceTree's proven model:

1. **Objects:** Deep merge, later values override earlier
2. **Arrays:** By default, replace entirely. Use `+` prefix to append:
   ```yaml
   pins:
     +pin_mapping:  # Append to existing array
       - { pin: 25, signal: "NEW" }
   ```
3. **Scalars:** Replace
4. **`remove`:** Explicit deletion using path expressions

### Resolution Order

1. Parse YAML into raw `serde_yaml::Value`
2. Resolve `extends` (load parent, deep merge)
3. Apply `remove` directives
4. Resolve `$ref` (load referenced definitions, splice in)
5. Evaluate `when` conditions based on `parameters`
6. Deserialize into typed Rust structs
7. Run linter on resolved structure

### File Organization

```
iced/
├── devices/
│   ├── tac5212.yml          # Full device definition
│   ├── tac5112.yml          # extends: tac5212.yml
│   ├── tac5211.yml          # extends: tac5212.yml
│   └── tac5111.yml          # extends: tac5112.yml
├── families/
│   └── tac5xxx/
│       ├── base.yml         # Common TAC5xxx definitions
│       ├── interfaces.yml   # Shared interface definitions
│       ├── registers/
│       │   ├── page0.yml    # Shared Page 0 registers
│       │   ├── adc.yml      # ADC registers
│       │   └── dac.yml      # DAC registers (not in TAC5112)
│       └── sequences/
│           ├── power_up.yml
│           └── stereo_rec.yml
├── common/
│   ├── i2c_interface.yml
│   ├── spi_interface.yml
│   └── timing/
│       └── i2c_fast_mode.yml
└── templates/
    └── audio_codec.yml
```

## Alternative: Pre-processing with CUE

For complex generation (100 identical channels), don't build templating into ICED. Use CUE to generate ICED YAML:

```cue
// tac5xxx.cue
package tac5xxx

#Device: {
    part_number: string
    adc_channels: int & >=1 & <=4
    dac_channels: int & >=0 & <=4
    ...
}

tac5212: #Device & {
    part_number: "TAC5212"
    adc_channels: 2
    dac_channels: 4
}

tac5112: #Device & {
    part_number: "TAC5112"
    adc_channels: 2
    dac_channels: 0
}
```

Then: `cue export tac5xxx.cue -e tac5112 --out yaml > tac5112.yml`

**Recommendation:** Support both:
1. Simple inheritance (`extends`) for 90% of cases
2. Recommend CUE for complex generation

## Specification Sections Design

### Sequences

```yaml
sequences:
  - sequence_id: "power_up"
    description: "Standard power-up sequence"
    timing_critical: true
    steps:
      - type: "wait"
        duration_ms: 2
        description: "Wait for supplies to stabilize"
      - type: "write"
        register: "DEV_MISC_CFG"
        page: 0
        value: 0x09
        description: "Exit sleep, enable VREF"
      - type: "wait"
        duration_ms: 2
        description: "Wait for internal wake-up"
      - type: "write_sequence"
        description: "Configure audio interface"
        writes:
          - { page: 0, reg: "PASI_CFG0", value: 0x30 }
          - { page: 0, reg: "CH_EN", value: 0xCC }
      - type: "verify"
        register: "DEV_STS0"
        page: 0
        mask: 0x80
        expected: 0x80
        timeout_ms: 100
```

### Constraints

```yaml
constraints:
  - constraint_id: "supply_sequence"
    type: "power_sequence"
    description: "AVDD must be applied before or with IOVDD"
    rule: "avdd.rise_time <= iovdd.rise_time"
    
  - constraint_id: "clock_range"
    type: "frequency"
    description: "MCLK frequency constraint"
    parameter: "mclk_frequency"
    min: 2.048e6
    max: 49.152e6
    unit: "Hz"
    
  - constraint_id: "wake_delay"
    type: "timing"
    description: "Wait after exiting sleep before register writes"
    after: "SLEEP_ENZ = 1"
    delay_ms: 2
```

### Specifications (Electrical/Timing)

```yaml
specifications:
  electrical:
    adc:
      - parameter: "dynamic_range"
        value: 119
        unit: "dB"
        condition: "A-weighted, differential"
        typ: true
      - parameter: "thd_n"
        value: -98
        unit: "dB"
        condition: "1kHz, 0dBFS"
        
    power:
      - mode: "active_stereo"
        supply: "total"
        value: 28.5
        unit: "mA"
        condition: "3.3V, 48kHz"
      - mode: "sleep"
        supply: "total"
        value: 10
        unit: "uA"
        max: true
        
  timing:
    interfaces:
      i2c:
        - mode: "fast"
          parameter: "setup_time"
          value: 100
          unit: "ns"
          min: true
        - mode: "fast_plus"
          parameter: "setup_time"
          value: 50
          unit: "ns"
          min: true
          
    system:
      - event: "sleep_exit"
        parameter: "wake_delay"
        value: 2
        unit: "ms"
        description: "Wait before register writes"
```

## Implementation Phases

### Phase 1: Basic `$ref` Resolution
- Implement `$ref` resolver in Rust
- Support local definitions and cross-file references
- No `extends` yet

### Phase 2: Device Inheritance (`extends`)
- Single-level extends
- Deep merge semantics
- `remove` directives

### Phase 3: Parameterization
- `parameters` section
- `when` conditionals
- Value interpolation

### Phase 4: Sequences/Constraints/Specifications
- New schema sections
- Validation rules
- Code generation hooks

## Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| Circular references | Detect during resolution, error early |
| Merge conflicts | Last-one-wins with clear documentation |
| Complex debugging | Add `--resolve` flag to show final merged YAML |
| Performance | Cache resolved files, lazy loading |
| Backwards compatibility | New features optional, old files still valid |

## Conclusion

**Recommended approach:**
1. Use explicit `extends` and `$ref` fields (not YAML merge keys)
2. Implement resolution layer in `loadiced` after YAML parse
3. Follow DeviceTree semantics for merging
4. Add `viced resolve` command to visualize final result
5. Recommend CUE for complex generation scenarios

This approach:
- Maintains standard YAML syntax
- Works with `serde_yaml` without modifications
- Is explicit about inheritance relationships
- Enables significant code reuse across device families
