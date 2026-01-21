# ICED v0.2.0 Modular Architecture Proposal

**Date:** January 13, 2026  
**Status:** Design Review  

## 1. Executive Summary

This document proposes the modular file organization for ICED v0.2.0 based on deep research into the IC families we support. The goal is to enable **70-90% code reuse** within device families while keeping device-specific files **under 200 lines**.

### Current State (Monolithic)

| Device | Lines | Registers | Fields | Reuse Potential |
|--------|-------|-----------|--------|-----------------|
| tac5112.yml | 733 | 14 | 32 | 80% shared with TAC5212 |
| tac5212.yml | 9193 | 984 | 441 | Base for TAC5xxx family |
| ad9152.yml | 668 | 28 | 30 | 90% shared with AD9154 |
| mcf8329a.yml | 2495 | 71 | 265 | 95% shared with MCT8329A |

### Target State (Modular)

| Device File | Lines | Extends |
|-------------|-------|---------|
| tac5112.iced.yml | ~80 | families/tac5xxx/base.yml + adc_stereo.yml |
| tac5212.iced.yml | ~100 | families/tac5xxx/base.yml + adc_stereo.yml + dac_quad.yml |
| ad9152.iced.yml | ~60 | families/ad91xx/base.yml + dual_dac.yml |
| mcf8329a.iced.yml | ~50 | families/mcx83xx/base.yml + foc.yml |

---

## 2. IC Family Research Summary

### 2.1 TAC5xxx (Texas Instruments Audio Codecs)

**Family Members Identified:**
| Part | Function | Control | ADC SNR | DAC SNR | Notes |
|------|----------|---------|---------|---------|-------|
| TAC5212 | Codec | I2C/SPI | 118 dB | 120 dB | High-performance |
| TAC5112 | Codec | I2C/SPI | 105 dB | 114 dB | Standard |
| TAC5242 | Codec | Hardware | 118 dB | 120 dB | Pin-strapped |
| TAC5142 | Codec | Hardware | 103 dB | 110 dB | Pin-strapped |
| TAD5212 | DAC-only | I2C/SPI | N/A | 120 dB | No ADC |
| TAA5212 | ADC-only | I2C/SPI | 118 dB | N/A | No DAC |

**Naming Convention:** `TA[C/A/D]5[Perf][Control][Channels]`
- C=Codec, A=ADC, D=DAC
- 2=High-perf, 1=Standard
- 1=Software, 4=Hardware
- 2=Stereo, 1=Mono

**Shared Features (Base Module):**
- Package: VQFN-24, same pinout
- I2C: 7-bit addresses 0x50-0x53, Fast-mode Plus (1 MHz)
- SPI: Mode 0, 20 MHz max
- Audio: I2S/LJ/TDM, 16/20/24/32-bit
- Power domains: AVDD (3.3V), IOVDD (1.8-3.3V), DREG (1.0V internal)
- Register organization: Page-based (Page 0 = control, Page 1+ = coefficients)

**Differences (Device-Specific):**
- ADC/DAC channel count
- Performance specifications (SNR, THD)
- Coefficient registers (present/absent based on function)

**Critical Insight:** TAC5112 is essentially TAC5212 with DAC registers masked/disabled and lower-grade analog performance. The register map structure is identical.

### 2.2 AD91xx (Analog Devices High-Speed DACs)

**Family Members Identified:**
| Part | Channels | Resolution | Max Rate | Lanes | Package |
|------|----------|------------|----------|-------|---------|
| AD9144 | 4 (Quad) | 16-bit | 2.8 GSPS | 8 | 88-LFCSP |
| AD9154 | 4 (Quad) | 16-bit | 2.4 GSPS | 8 | 88-LFCSP |
| AD9136 | 2 (Dual) | 16-bit | 2.8 GSPS | 4 | 56-LFCSP |
| AD9152 | 2 (Dual) | 16-bit | 2.25 GSPS | 4 | 56-LFCSP |

**Shared Features (Base Module):**
- SPI control: Mode 0, 10 MHz, 15-bit addressing
- JESD204B interface (Subclass 0/1)
- Digital datapath: Interpolation (1x-8x), Inverse Sinc, NCO
- Register map: Highly unified (~90% identical)
  - 0x000-0x01F: SPI/Power control
  - 0x080-0x0FF: Clock/PLL
  - 0x110-0x1FF: Datapath
  - 0x300-0x4FF: JESD204B

**Differences (Device-Specific):**
- Number of lanes (L=4 vs L=8)
- Number of converters (M=2 vs M=4)
- Package pinout (56 vs 88 pins)
- Max lane rate

**Critical Insight:** The JESD204B parameters are the key differentiator. Mode 0 on AD9152 (L=4,M=2,F=1,S=1) maps directly to "half" of AD9154 (L=8,M=4,F=1,S=1). A parameterized base with `num_channels` and `num_lanes` covers all variants.

### 2.3 MCx83xx (Texas Instruments BLDC Motor Drivers)

**Family Members Identified:**
| Part | Control | Algorithm | Voltage | Package |
|------|---------|-----------|---------|---------|
| MCF8329A | FOC | Field-Oriented | 4.5-60V | 36-VQFN |
| MCT8329A | Trap | Trapezoidal | 4.5-60V | 36-VQFN |
| MCF8316A | FOC | Field-Oriented | 4.5-35V | 24-VQFN |
| MCT8316A | Trap | Trapezoidal | 4.5-35V | 24-VQFN |
| MCF8316A-Q1 | FOC | Automotive | 4.5-35V | 24-VQFN |

**Naming Convention:** `MC[F/T]83[29/16][A/C/D][-Q1]`
- F=FOC, T=Trapezoidal
- 29=High-voltage gate driver, 16=Integrated FETs
- A/C/D = Silicon revision
- -Q1 = Automotive qualified

**Shared Features (Base Module):**
- I2C control: 7-bit address, CRC optional
- EEPROM: Non-volatile config storage (32-bit registers)
- Register structure: RAM shadow + EEPROM commit
- Fault handling: nFAULT output, fault registers
- Speed input: PWM/Analog/I2C
- Power: Sleep mode, AVDD LDO

**Differences (Device-Specific):**
- Algorithm (FOC vs Trapezoidal) - different tuning registers
- Power stage (integrated FETs vs gate driver)
- Voltage rating
- Package/pinout

**Critical Insight:** MCF8329A and MCT8329A share 95% of registers. The difference is the algorithm-specific tuning (FOC has Id/Iq control, Trap has simpler timing). Both have identical EEPROM structure and I2C protocol.

---

## 3. Proposed Directory Structure

```
iced/
├── devices/                              # Complete device definitions
│   ├── tac5112.iced.yml                  # extends tac5xxx/base + adc
│   ├── tac5212.iced.yml                  # extends tac5xxx/base + adc + dac
│   ├── tad5212.iced.yml                  # extends tac5xxx/base + dac
│   ├── taa5212.iced.yml                  # extends tac5xxx/base + adc
│   ├── ad9152.iced.yml                   # extends ad91xx/base + dual
│   ├── ad9154.iced.yml                   # extends ad91xx/base + quad
│   └── mcf8329a.iced.yml                 # extends mcx83xx/base + foc
│
├── families/
│   ├── tac5xxx/                          # TI Audio Codec family
│   │   ├── base.yml                      # Package, pins, I2C/SPI, power
│   │   ├── adc_stereo.yml                # ADC functional block + specs
│   │   ├── dac_stereo.yml                # DAC functional block + specs
│   │   ├── registers/
│   │   │   ├── page0_control.yml         # Control registers (shared)
│   │   │   ├── page1_adc_coef.yml        # ADC coefficient registers
│   │   │   └── page1_dac_coef.yml        # DAC coefficient registers
│   │   ├── specifications/
│   │   │   ├── high_performance.yml      # 52xx specs (118/120 dB)
│   │   │   └── standard.yml              # 51xx specs (105/114 dB)
│   │   └── sequences/
│   │       ├── power_up.yml
│   │       └── software_reset.yml
│   │
│   ├── ad91xx/                           # ADI High-Speed DAC family
│   │   ├── base.yml                      # SPI, power domains, PLL
│   │   ├── jesd204b.yml                  # JESD interface module
│   │   ├── datapath.yml                  # Interpolation, NCO, etc.
│   │   ├── dual_dac.yml                  # 2-channel config (L=4, M=2)
│   │   ├── quad_dac.yml                  # 4-channel config (L=8, M=4)
│   │   └── registers/
│   │       ├── spi_control.yml           # 0x000-0x01F
│   │       ├── clock_pll.yml             # 0x080-0x0FF
│   │       ├── datapath.yml              # 0x110-0x1FF
│   │       └── jesd204b.yml              # 0x300-0x4FF
│   │
│   └── mcx83xx/                          # TI Motor Driver family
│       ├── base.yml                      # I2C, EEPROM, power, faults
│       ├── gate_driver.yml               # 83x9 (external FETs)
│       ├── integrated_fets.yml           # 8316 (internal FETs)
│       ├── foc.yml                       # FOC-specific tuning
│       ├── trapezoidal.yml               # Trap-specific tuning
│       └── registers/
│           ├── eeprom_common.yml         # Shared EEPROM registers
│           ├── foc_tuning.yml            # FOC Id/Iq registers
│           └── trap_tuning.yml           # Trap timing registers
│
└── common/                               # Cross-family reusables
    ├── interfaces/
    │   ├── i2c_target.yml                # Generic I2C target pattern
    │   ├── spi_target.yml                # Generic SPI target pattern
    │   └── jesd204b.yml                  # JESD204B parameter template
    ├── specifications/
    │   └── electrical_common.yml         # Common spec parameters
    └── constraints/
        └── power_sequence.yml            # Generic power sequencing
```

---

## 4. Detailed Module Design

### 4.1 TAC5xxx Family

**base.yml (~200 lines)**
```yaml
iced_version: "0.2.0"

parameters:
  adc_channels: 2
  dac_channels: 2
  performance_tier: "high"   # "high" or "standard"

device:
  metadata:
    vendor: "Texas Instruments"
    family: "TAC5xxx"
    package: { type: "VQFN", pins: 24, pitch_mm: 0.5 }
  classification:
    application_domain: ["Professional Audio", "Industrial"]

interfaces:
  - id: "i2c_control"
    $ref: "../../common/interfaces/i2c_target.yml"
    parameters:
      addresses: [0x50, 0x51]
      speed_modes: ["standard", "fast", "fast_plus"]
      max_frequency_khz: 1000

  - id: "spi_control"
    type: "spi"
    role: "target"
    mode: 0
    max_frequency_mhz: 20

  - id: "audio_serial"
    type: "audio_serial"
    role: "target"
    formats: ["i2s", "left_justified", "tdm"]
    word_lengths: [16, 20, 24, 32]

pins:
  total_count: 24
  pin_mapping:
    # Power (always present)
    - { pin: 1, signal: "DREG", type: "POWER" }
    - { pin: 6, signal: "IOVDD", type: "POWER" }
    - { pin: 14, signal: "AVDD", type: "POWER" }
    # Digital control (always present)
    - { pin: 2, signal: "BCLK", type: "DIGITAL", direction: "BIDIR" }
    - { pin: 3, signal: "FSYNC", type: "DIGITAL", direction: "BIDIR" }
    # ... shared pins ...

power_management:
  supply_domains:
    - id: "avdd"
      voltage: { typ: 3.3, min: 1.65, max: 3.6, unit: "V" }
    - id: "iovdd"
      voltage: { typ: 3.3, min: 1.65, max: 3.6, unit: "V" }
    - id: "dreg"
      voltage: { typ: 1.0, unit: "V" }
      internal: true

register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 8
    access_method: "i2c_spi"
    byte_order: "big_endian"

  address_blocks:
    - name: "page_select"
      base_address: 0x00
      registers:
        - name: "PAGE_SEL"
          address: 0x00
          access: rw
          description: "Page select register"
          width_bits: 8
```

**adc_stereo.yml (~150 lines)**
```yaml
iced_version: "0.2.0"

# Only included when adc_channels > 0

functional_blocks:
  - id: "adc"
    type: "adc"
    channels: 2
    specifications:
      - { parameter: "resolution_bits", value: 24 }
      - { parameter: "dynamic_range", typ: 118, unit: "dB", when: "performance_tier == 'high'" }
      - { parameter: "dynamic_range", typ: 105, unit: "dB", when: "performance_tier == 'standard'" }

pins:
  pin_mapping:
    # ADC inputs (append to base)
    $append:
      - { pin: 15, signal: "INP1", type: "ANALOG" }
      - { pin: 16, signal: "INM1", type: "ANALOG" }
      - { pin: 17, signal: "INP2", type: "ANALOG" }
      - { pin: 18, signal: "INM2", type: "ANALOG" }

register_map:
  address_blocks:
    $append:
      - $ref: "registers/page0_adc_control.yml"
      - $ref: "registers/page1_adc_coef.yml"
        when: "performance_tier == 'high'"
```

**tac5112.iced.yml (~80 lines)**
```yaml
iced_version: "0.2.0"

extends:
  - "../families/tac5xxx/base.yml"
  - "../families/tac5xxx/adc_stereo.yml"
  - "../families/tac5xxx/dac_stereo.yml"
  - "../families/tac5xxx/specifications/standard.yml"

parameters:
  performance_tier: "standard"

device:
  metadata:
    part_number: "TAC5112"
    datasheet_reference:
      document_id: "SLASF24"
      url: "https://www.ti.com/lit/ds/symlink/tac5112.pdf"

  classification:
    category: "AUDIO_CODEC"
    sub_category: "ADC_DAC_STEREO"
```

**tac5212.iced.yml (~100 lines)**
```yaml
iced_version: "0.2.0"

extends:
  - "../families/tac5xxx/base.yml"
  - "../families/tac5xxx/adc_stereo.yml"
  - "../families/tac5xxx/dac_stereo.yml"
  - "../families/tac5xxx/specifications/high_performance.yml"

parameters:
  performance_tier: "high"

device:
  metadata:
    part_number: "TAC5212"
    datasheet_reference:
      document_id: "SLASF23A"
      url: "https://www.ti.com/lit/ds/symlink/tac5212.pdf"

  classification:
    category: "AUDIO_CODEC"
    sub_category: "ADC_DAC_STEREO"

# Device-specific specifications can override base
specifications:
  electrical:
    adc:
      - parameter: "dynamic_range"
        typ: 118
        unit: "dB"
        condition: "A-weighted, 1kHz"
    dac:
      - parameter: "dynamic_range"
        typ: 120
        unit: "dB"
```

### 4.2 AD91xx Family

**base.yml (~180 lines)**
```yaml
iced_version: "0.2.0"

parameters:
  num_channels: 2       # 2 or 4
  num_lanes: 4          # 4 or 8
  max_sample_rate_gsps: 2.25

device:
  metadata:
    vendor: "Analog Devices"
    family: "TxDAC+"
  classification:
    category: "DAC"
    application_domain: ["Wireless", "Test Equipment"]

interfaces:
  - id: "spi_control"
    type: "spi"
    role: "target"
    mode: 0
    max_frequency_mhz: 10
    address_bits: 15  # 15-bit addressing

  - id: "jesd204b_data"
    type: "jesd204b"
    role: "target"
    subclass: 1
    lanes: "$num_lanes"
    parameters:
      L: "$num_lanes"
      M: "$num_channels"
      F: 1
      S: 1
      K: 32
      N: 16
      NP: 16

register_map:
  addressing:
    address_width_bits: 15
    data_width_bits: 8
    access_method: "spi"
    byte_order: "big_endian"

  address_blocks:
    - $ref: "registers/spi_control.yml"
    - $ref: "registers/clock_pll.yml"
    - $ref: "registers/datapath.yml"
    - $ref: "registers/jesd204b.yml"
```

**ad9152.iced.yml (~60 lines)**
```yaml
iced_version: "0.2.0"

extends:
  - "../families/ad91xx/base.yml"
  - "../families/ad91xx/dual_dac.yml"

parameters:
  num_channels: 2
  num_lanes: 4
  max_sample_rate_gsps: 2.25

device:
  metadata:
    part_number: "AD9152"
    package: { type: "LFCSP", pins: 56 }
    datasheet_reference:
      document_id: "AD9152"
      revision: "Rev. B"

specifications:
  electrical:
    dac:
      - parameter: "sample_rate"
        max: 2250
        unit: "MSPS"
      - parameter: "sfdr"
        typ: 82
        unit: "dBc"
        condition: "fDAC = 2 GSPS, fOUT = 450 MHz"
```

### 4.3 MCx83xx Family

**base.yml (~250 lines)**
```yaml
iced_version: "0.2.0"

parameters:
  algorithm: "foc"           # "foc" or "trapezoidal"
  power_stage: "gate_driver" # "gate_driver" or "integrated"
  max_voltage: 60

device:
  metadata:
    vendor: "Texas Instruments"
    family: "MCx83xx"
  classification:
    category: "MOTOR_DRIVER"
    sub_category: "BLDC"

interfaces:
  - id: "i2c_control"
    type: "i2c"
    role: "target"
    target_address: 0x01
    max_frequency_khz: 400
    crc_support: true

  - id: "speed_input"
    type: "pwm_analog"
    role: "target"
    description: "Speed/Wake control"

  - id: "fault_output"
    type: "gpio"
    role: "controller"
    active_low: true

power_management:
  supply_domains:
    - id: "pvdd"
      voltage: { min: 4.5, max: "$max_voltage", unit: "V" }
    - id: "avdd"
      voltage: { typ: 3.3, unit: "V" }
      internal: true

register_map:
  addressing:
    address_width_bits: 16
    data_width_bits: 32
    access_method: "i2c"
    byte_order: "little_endian"

  address_blocks:
    - $ref: "registers/eeprom_common.yml"
    - $ref: "registers/foc_tuning.yml"
      when: "algorithm == 'foc'"
    - $ref: "registers/trap_tuning.yml"
      when: "algorithm == 'trapezoidal'"
```

---

## 5. Register Organization Strategy

### 5.1 TAC5212's 984 Registers

The TAC5212 has the most registers. Analysis shows:

| Page | Purpose | Registers | Shared? |
|------|---------|-----------|---------|
| 0 | Control | ~50 | 100% shared (all TAC5xxx) |
| 1-7 | ADC Coefficients | ~200 | Shared with ADC variants |
| 8-15 | DAC Coefficients | ~200 | Shared with DAC variants |
| N/A | Reserved/Padding | ~500 | Not needed in ICED |

**Recommendation:** Split by function, not by page:
- `registers/core_control.yml` (~50 registers)
- `registers/adc_path.yml` (~100 registers)
- `registers/adc_coefficients.yml` (~200 registers)
- `registers/dac_path.yml` (~100 registers)
- `registers/dac_coefficients.yml` (~200 registers)

TAC5112 extends base + adc_path + adc_coefficients (skips DAC)
TAC5212 extends base + all

### 5.2 MCF8329A EEPROM Structure

The MCF8329A uses 32-bit registers with:
- EEPROM (0x0080-0x00FF) - Persistent config
- RAM (0x0000-0x007F) - Runtime shadow copies

**Recommendation:**
- `registers/eeprom_common.yml` - Shared across MCF/MCT
- `registers/foc_tuning.yml` - FOC-specific (MCF only)
- `registers/trap_tuning.yml` - Trapezoidal-specific (MCT only)

---

## 6. Merge Semantics

### 6.1 Array Handling

When extending, arrays need explicit merge control:

```yaml
# Base
pins:
  pin_mapping:
    - { pin: 1, signal: "VDD", type: "POWER" }
    - { pin: 2, signal: "GND", type: "GND" }

# Extending file
pins:
  pin_mapping:
    $append:  # Add to existing array
      - { pin: 3, signal: "DATA", type: "DIGITAL" }

# OR
pins:
  pin_mapping:
    $replace:  # Replace entire array
      - { pin: 1, signal: "AVDD", type: "POWER" }
```

### 6.2 Object Merge

Objects merge recursively (deep merge):

```yaml
# Base
device:
  metadata:
    vendor: "Texas Instruments"
    family: "TAC5xxx"

# Extending file
device:
  metadata:
    part_number: "TAC5112"  # Added
    # vendor and family inherited
```

---

## 7. Implementation Order

### Phase 1: Common Library (Week 1)
1. `common/interfaces/i2c_target.yml`
2. `common/interfaces/spi_target.yml`
3. Resolver: Implement `$ref` resolution

### Phase 2: TAC5xxx Family (Week 2)
1. `families/tac5xxx/base.yml`
2. `families/tac5xxx/adc_stereo.yml`
3. `families/tac5xxx/dac_stereo.yml`
4. Refactor `tac5112.iced.yml` and `tac5212.iced.yml`
5. Resolver: Implement `extends` with merge

### Phase 3: AD91xx Family (Week 3)
1. `families/ad91xx/base.yml`
2. `families/ad91xx/dual_dac.yml`
3. Refactor `ad9152.iced.yml`

### Phase 4: MCx83xx Family (Week 4)
1. `families/mcx83xx/base.yml`
2. `families/mcx83xx/foc.yml`
3. Refactor `mcf8329a.iced.yml`

---

## 8. Resolver Requirements

The Rust resolver needs to implement:

### 8.1 `extends` Resolution
```rust
fn resolve_extends(file: &Path) -> Result<IcedDescriptor> {
    let mut base = load_yaml(file)?;
    
    if let Some(extends) = base.extends.take() {
        for extend_path in extends {
            let parent = resolve_extends(&file.parent().join(extend_path))?;
            base = deep_merge(parent, base);
        }
    }
    
    Ok(base)
}
```

### 8.2 `$ref` Resolution
```rust
fn resolve_refs(value: &mut Value, base_path: &Path) {
    if let Some(ref_str) = value.get("$ref").and_then(|v| v.as_str()) {
        let (file, pointer) = parse_ref(ref_str);  // "file.yml#/path/to/item"
        let referenced = load_and_navigate(base_path.join(file), pointer)?;
        *value = deep_merge(referenced, value.clone());  // Allow local overrides
    }
}
```

### 8.3 Parameter Substitution
```rust
fn substitute_params(value: &mut Value, params: &HashMap<String, Value>) {
    // Replace "$param_name" strings with actual values
    // Evaluate "when" conditions
}
```

### 8.4 Merge Rules
```rust
fn deep_merge(base: Value, overlay: Value) -> Value {
    match (base, overlay) {
        (Value::Object(mut b), Value::Object(o)) => {
            for (k, v) in o {
                if k == "$append" { /* array append */ }
                else if k == "$prepend" { /* array prepend */ }
                else if k == "$replace" { /* replace entirely */ }
                else { b.insert(k, deep_merge(b.get(&k).cloned(), v)); }
            }
            Value::Object(b)
        }
        (_, overlay) => overlay,  // Overlay wins for scalars
    }
}
```

---

## 9. Validation Checklist

Before finalizing, validate:

- [ ] TAC5112 resolves to same effective content as current monolithic file
- [ ] TAC5212 resolves correctly with all coefficient pages
- [ ] AD9152 JESD parameters are correctly parameterized
- [ ] MCF8329A EEPROM registers are complete
- [ ] Circular extends are detected and rejected
- [ ] $ref with JSON pointer navigates correctly
- [ ] `when` conditions filter correctly based on parameters
- [ ] Merge semantics match spec ($append, $prepend, $replace)

---

## 10. Design Decisions (Finalized)

### 10.1 CUE-Inspired `$generate` for Coefficient Registers

For formulaic registers (like TAC5212's 400 coefficients), use a `$generate` directive that keeps both the generation function AND the output in the same file:

```yaml
register_map:
  address_blocks:
    - name: "adc_coefficients"
      base_address: 0x0100
      
      # The generation template (CUE-inspired syntax)
      $generate:
        description: "Generate ADC biquad coefficients for pages 1-7"
        for:
          page: [1, 2, 3, 4, 5, 6, 7]
          coef: [0, 1, 2, 3, 4, 5]
        where: "page <= 7"  # Optional filter condition
        emit: |
          - name: "ADC_COEF_P${page}_C${coef}"
            address: "${0x0100 + (page - 1) * 0x20 + coef * 4}"
            access: rw
            width_bits: 24
            reset_value: 0x000000
            description: "ADC biquad coefficient page ${page}, index ${coef}"
      
      # Generated output (explicit, for transparency and validation)
      $generated:
        timestamp: "2026-01-13T12:00:00Z"
        checksum: "sha256:abc123..."  # For staleness detection
        registers:
          - name: "ADC_COEF_P1_C0"
            address: 0x0100
            access: rw
            width_bits: 24
            reset_value: 0x000000
            description: "ADC biquad coefficient page 1, index 0"
          - name: "ADC_COEF_P1_C1"
            address: 0x0104
            # ... continues for all 42 registers
```

**Benefits:**
1. **Transparency** - Can see both the pattern and the result
2. **Reproducibility** - Re-run generator to verify output matches
3. **Editability** - Can hand-edit `$generated` for exceptions
4. **Staleness detection** - Checksum detects when template changed but output wasn't regenerated

**Resolver behavior:**
- If both `$generate` and `$generated` present: Use `$generated` (fast path)
- If only `$generate`: Execute template, emit warning to regenerate
- CLI command: `loadiced generate --check` verifies all checksums match

### 10.2 Hardware-Controlled Variants

Focus on the 4 current ICs. If TAC5x42 (hardware pin-strapped) variants are needed later, create a separate `tac5x4x/` family since they have fundamentally different concepts (no registers).

### 10.3 Two-Stage Validation

**Stage 1: Module Validation (Partial Schema)**
- Validates structure of individual module files
- Allows missing required fields (they'll come from parent)
- Checks field types, enum values, pattern constraints
- Similar to TypeScript's `Partial<T>`

**Stage 2: Full Validation (After Resolution)**
- Validates the fully-resolved device descriptor
- All required fields must be present
- Cross-references validated (register addresses, pin names)
- Same schema as v0.1.x single-file validation

```rust
// Validation flow
fn validate_device(path: &Path) -> Result<()> {
    // Stage 1: Validate each module file as partial
    for module in collect_all_modules(path)? {
        validate_partial(&module)?;
    }
    
    // Stage 2: Resolve and validate complete descriptor
    let resolved = resolve(path)?;
    validate_full(&resolved)?;
    
    Ok(())
}
```

### 10.4 ICED Schema Versioning

All files use the same `iced_version: "0.2.0"` declaration. The schema governs:
- Field names and types
- Enum values
- Required vs optional fields
- Merge semantics

**Base module principle:** Base provides the common denominator. Changes to base should be:
- Additive (new optional fields)
- Non-breaking (don't remove fields devices depend on)
- Versioned via iced_version (major changes = new version)

---
