# IC Datasheet Comparative Analysis for ICED v0.2.0

**Date:** January 12, 2026  
**Purpose:** Analyze datasheets of 4 ICs to identify datasheet information patterns, differences, and ICED v0.2.0 specification refinements needed

## 1. Device Summary

| Property | TAC5212 | TAC5112 | AD9152 | MCF8329A |
|----------|---------|---------|--------|----------|
| **Manufacturer** | Texas Instruments | Texas Instruments | Analog Devices | Texas Instruments |
| **Category** | Audio Codec | Audio Codec | High-Speed DAC | Motor Driver |
| **Control Interface** | I2C/SPI | I2C/SPI | SPI | I2C |
| **Package** | VQFN-24 | VQFN-24 | LFCSP-56 | VQFN-36 |
| **Register Addressing** | Paged (page/offset) | Paged (page/offset) | Linear 15-bit | Linear 8-bit |
| **Config Storage** | Volatile | Volatile | Volatile | EEPROM (non-volatile) |
| **Use Case** | Audio recording/playback | Audio recording/playback | RF/Wireless TX | BLDC motor control |

## 2. Datasheet Structure Comparison

### 2.1 Common Sections (All 4 Datasheets)

| Section | TAC5212 | TAC5112 | AD9152 | MCF8329A |
|---------|---------|---------|--------|----------|
| Features | Yes | Yes | Yes | Yes |
| Applications | Yes | Yes | Yes | Yes |
| Description | Yes | Yes | Yes | Yes |
| Pin Configuration | Yes | Yes | Yes | Yes |
| Absolute Maximum Ratings | Yes | Yes | Yes | Yes |
| ESD Ratings | Yes | Yes | Yes | Yes |
| Recommended Operating Conditions | Yes | Yes | Yes | Yes |
| Thermal Information | Yes | Yes | Yes | Yes |
| Electrical Characteristics | Yes | Yes | Yes | Yes |
| Timing Requirements/Specs | Yes | Yes | Yes | Yes |
| Typical Characteristics (Graphs) | Yes | Yes | Yes | Yes |
| Detailed Description | Yes | Yes | Yes | Yes |
| Register Map | Yes | Yes | Yes | Yes (EEPROM + RAM) |
| Application Circuit | Yes | Yes | Yes | Yes |

### 2.2 Section Differences

| Aspect | TAC5xxx (Audio) | AD9152 (RF DAC) | MCF8329A (Motor) |
|--------|-----------------|-----------------|-------------------|
| **Timing Focus** | I2C/SPI/I2S/PDM | JESD204B serial lanes | I2C, PWM input |
| **Performance Specs** | SNR, THD+N, Dynamic Range | SFDR, IMD, ACLR, NSD | Gate drive current, VDS threshold |
| **Power States** | Sleep/Active | Tx enable/disable | Sleep/Standby/Active |
| **Unique Sections** | Device Comparison Table (family) | JESD204B Setup Guide | Motor Control Algorithm, EEPROM map |
| **Functional Modes** | Many (bypass, PLL, filters) | Interpolation, NCO, modulation | FOC modes, startup profiles |

## 3. Critical Differences for ICED Schema

### 3.1 Register Addressing Schemes

**TAC5212/TAC5112 (Paged):**
```yaml
# Current ICED: overlay_group + overlay_selector
register_map:
  overlay_group: "page"
  overlay_selector:
    register_name: "PAGE_CFG"
    address: 0x00
    field_name: "PAGE"
    page: 0  # disambiguation for multi-page PAGE_CFG
```

**AD9152 (Linear 15-bit):**
```yaml
# 15-bit address space, no paging
register_map:
  address_width: 15  # bits
  address_range: [0x000, 0x7FF]  # actual used range
  # SPI instruction word format: R/W bit + 15-bit address
```

**MCF8329A (Dual Memory):**
```yaml
# Two separate address spaces: EEPROM (non-volatile) + RAM (volatile)
register_map:
  memory_types:
    - id: "eeprom"
      type: "non_volatile"
      address_range: [0x00, 0x6F]
    - id: "ram"  
      type: "volatile"
      address_range: [0x80, 0xFF]
```

**ICED v0.2.0 Gap:** Need to support:
1. Variable address width (8-bit, 15-bit, etc.)
2. Multiple memory spaces (EEPROM vs RAM)
3. Non-volatile configuration storage

### 3.2 Interface Complexity

**TAC5xxx (Simple I2C/SPI + Audio):**
- Control: I2C (3 address options) or SPI (4-wire)
- Audio: TDM/I2S/LJ, PDM for digital mics
- Straightforward request-response

**AD9152 (Complex JESD204B):**
- Control: SPI (3-wire or 4-wire)
- Data: 4-lane JESD204B serial interface
- Multiple sublayers: Physical, Data Link, Transport
- Multi-chip synchronization with SYSREF
- Deterministic latency requirements

**MCF8329A (Control + Power):**
- Control: I2C
- Speed reference: Analog, PWM, or Frequency input
- Power stage: 6 gate drivers for 3-phase BLDC
- Integrated current sense amplifier

**ICED v0.2.0 Gap:** Need to capture:
1. Multi-layer protocol stacks (JESD204B layers)
2. Synchronization interfaces (SYSREF, SYNC)
3. Analog control inputs with thresholds
4. Power stage interfaces (gate drivers, sense amps)

### 3.3 Performance Specifications

**TAC5xxx Audio Specs:**
```yaml
specifications:
  audio:
    - parameter: "SNR"
      value: 119
      unit: "dB"
      weighting: "A-weighted"
      condition: "differential AC-coupled input, 0dB gain"
    - parameter: "THD+N"
      value: -98
      unit: "dB"
      condition: "-1dBFS input"
    - parameter: "Dynamic Range"
      value: 119
      unit: "dB"
      condition: "-60dBFS input"
```

**AD9152 RF Specs:**
```yaml
specifications:
  rf:
    - parameter: "SFDR"
      value: 72
      unit: "dBc"
      condition: "-6dBFS, 150MHz IF, fDAC=1966MHz"
    - parameter: "NSD"
      value: -163
      unit: "dBm/Hz"
      condition: "0dBFS, 180MHz output"
    - parameter: "ACLR"
      value: 77
      unit: "dBc"
      condition: "20MHz LTE, 180MHz IF"
```

**MCF8329A Motor/Power Specs:**
```yaml
specifications:
  gate_driver:
    - parameter: "Peak Source Current"
      value: 1000
      unit: "mA"
      typ: true
    - parameter: "Peak Sink Current"  
      value: 2000
      unit: "mA"
      typ: true
  protection:
    - parameter: "VDS_OCP Threshold"
      values: [0.06, 0.12, 0.18, ...]  # 16 programmable levels
      unit: "V"
      programmable: true
      config_register: "SEL_VDS_LVL"
```

**ICED v0.2.0 Gap:** Need flexible specification structure that handles:
1. Different parameter types (audio, RF, power)
2. Conditions and test configurations
3. Programmable thresholds linked to register fields
4. Multi-value specifications (min/typ/max)

### 3.4 Initialization Sequences

**TAC5xxx (Register Writes):**
```yaml
sequences:
  - name: "power_up"
    steps:
      - wait: { duration_ms: 2 }
      - write: { address: 0x02, value: 0x09, page: 0 }
      - wait: { duration_ms: 2 }
      - write: { address: 0x76, value: 0xCC, page: 0 }
```

**AD9152 (Multi-Phase Setup):**
```yaml
sequences:
  - name: "full_initialization"
    phases:
      - name: "dac_powerup"
        steps: [...]
      - name: "digital_datapath"
        steps: [...]
      - name: "transport_layer"
        steps: [...]
      - name: "physical_layer"
        steps: [...]
      - name: "data_link_layer"
        steps: [...]
    dependencies:
      - "JESD204B link must be established before data flow"
```

**MCF8329A (EEPROM Configuration):**
```yaml
sequences:
  - name: "configure_device"
    type: "eeprom_program"
    steps:
      - write_eeprom: { address: 0x00, values: [...] }
      - wait: { duration_ms: 20 }  # EEPROM write time
      - power_cycle: true  # Required for EEPROM to take effect
```

**ICED v0.2.0 Gap:** Need to support:
1. Multi-phase sequences with named phases
2. EEPROM programming vs runtime configuration
3. Power cycle requirements
4. Polling/wait-for-condition steps (e.g., wait for PLL lock)

### 3.5 Functional Modes

**TAC5xxx:**
- Power modes: Sleep, Active
- Filter modes: Linear phase, Low latency, Ultra-low latency
- Input modes: Differential, Single-ended, AC/DC coupled
- Output modes: Line-out, Headphone, Differential/Pseudo-diff

**AD9152:**
- Interpolation: 1x, 2x, 4x, 8x
- Modulation: NCO fine, Coarse (fs/4, fs/8)
- Subclass: 0 (no deterministic latency), 1 (SYSREF sync)
- Lane modes: 1-lane, 2-lane, 4-lane

**MCF8329A:**
- Control modes: Speed control, Power control, Current control, Modulation index
- Input modes: Analog, PWM, Frequency, I2C
- Motor startup: Various ramp profiles
- Power states: Sleep, Standby, Active

**ICED v0.2.0 Gap:** Need structured representation of:
1. Operating modes and their valid combinations
2. Mode-specific register configurations
3. State machine transitions
4. Mutual exclusions (e.g., can't use both I2C and SPI control)

## 4. Generalization Patterns

### 4.1 Universal Patterns (All ICs)

| Pattern | How to Represent |
|---------|------------------|
| Supply voltages with ranges | `power_supplies[].voltage: {min, nom, max, unit}` |
| Temperature ranges | `operating_conditions.temperature: {min, max, unit}` |
| ESD ratings (HBM, CDM) | `esd_ratings: {hbm_v, cdm_v}` |
| Thermal resistance | `thermal: {rthja, rthjc, ...}` |
| Digital I/O levels | `io_levels: {vil, vih, vol, voh}` |
| Timing specs | `timing[interface_id]: {setup_ns, hold_ns, ...}` |

### 4.2 Domain-Specific Patterns

**Audio Codecs (TAC5xxx):**
```yaml
domain: audio
specifications:
  converters:
    adc: { snr_db, thdn_db, dr_db, sample_rates }
    dac: { snr_db, thdn_db, dr_db, sample_rates }
  audio_interfaces:
    - { type: tdm, word_lengths: [16,20,24,32] }
    - { type: i2s }
    - { type: pdm, clock_range: [0.768, 6.144] }
```

**RF/High-Speed DACs (AD9152):**
```yaml
domain: rf_dac
specifications:
  analog:
    sfdr_dbc: { ... }
    nsd_dbm_hz: { ... }
    aclr_dbc: { ... }
  digital:
    max_data_rate_gsps: 2.25
    interpolation_factors: [1, 2, 4, 8]
  serial_interface:
    type: jesd204b
    lanes: 4
    max_lane_rate_gbps: 12.38
```

**Motor Drivers (MCF8329A):**
```yaml
domain: motor_driver
specifications:
  gate_driver:
    source_current_ma: { typ, max }
    sink_current_ma: { typ, max }
    rds_on_ohm: { ... }
  protection:
    vds_ocp_thresholds: [...]
    thermal_shutdown_c: { ... }
  motor_control:
    algorithm: "sensorless_foc"
    max_electrical_freq_hz: 1800
```

### 4.3 Family/Variant Handling

**TAC5xxx Family (Pin-Compatible):**
```yaml
# families/tac5xxx/base.yml
device:
  family: "TAC5xxx"
  pinout: "vqfn_24_4x4"
  register_compatible: true

# devices/tac5212.yml
extends: ["../families/tac5xxx/base.yml"]
parameters:
  adc_channels: 2
  dac_channels: 4
  adc_dynamic_range_db: 119
  dac_dynamic_range_db: 120
```

**AD9152 (Standalone):**
```yaml
# No family inheritance - unique device
device:
  family: null
  part_number: "AD9152"
```

## 5. ICED v0.2.0 Specification Gaps

### 5.1 Critical Missing Features

| Gap | Current State | Proposed Solution | Priority |
|-----|---------------|-------------------|----------|
| **Memory types** | Single register_map | Add `memory_type: volatile\|eeprom\|otp` to address_blocks | HIGH |
| **Address width** | Assumed 8-bit | Add `address_width_bits` to register_map | HIGH |
| **Programmable thresholds** | Field is static value | Add `programmable_thresholds` with register linkage | HIGH |
| **Multi-layer protocols** | Single interface definition | Add `protocol_stack` for layered interfaces | MEDIUM |
| **Operating modes** | Not structured | Add `functional_modes` section | MEDIUM |
| **Domain tagging** | None | Add `device.domain` for domain-specific validation | LOW |

### 5.2 Specification Section Refinements

**Current v0.2.0 draft:**
```yaml
specifications:
  electrical: [...]
  timing: [...]
```

**Proposed refinement:**
```yaml
specifications:
  # Absolute limits (damage thresholds)
  absolute_maximum:
    - parameter: "Supply Voltage"
      pin: "AVDD"
      max: 3.9
      unit: "V"
      
  # Operating conditions (guaranteed operation)
  recommended_operating:
    - parameter: "Supply Voltage"
      pin: "AVDD"  
      min: 3.0
      nom: 3.3
      max: 3.6
      unit: "V"
      
  # Performance specs (application-dependent)
  performance:
    domain: "audio"  # Enables domain-specific validation
    parameters:
      - id: "adc_snr"
        name: "ADC SNR"
        value: 119
        unit: "dB"
        conditions:
          weighting: "A-weighted"
          input: "differential AC-coupled"
          channel_gain: "0dB"
        
  # Timing specs (protocol-linked)
  timing:
    interface: "i2c_control"  # Links to interfaces section
    mode: "fast_mode"
    parameters:
      - id: "t_setup"
        name: "Data Setup Time"
        min: 100
        unit: "ns"
```

### 5.3 Sequences Section Refinements

**Current v0.2.0 draft:**
```yaml
sequences:
  - name: "power_up"
    steps: [...]
```

**Proposed refinement:**
```yaml
sequences:
  - name: "power_up"
    type: "initialization"  # initialization | configuration | calibration | test
    target: "volatile"      # volatile | eeprom | both
    
    # For EEPROM-based devices
    requires_power_cycle: false
    
    # Multi-phase support
    phases:
      - name: "supply_ramp"
        steps:
          - action: "wait"
            duration_ms: 2
            reason: "Supply stabilization"
            
      - name: "register_config"
        steps:
          - action: "write"
            address: 0x02
            page: 0
            value: 0x09
            description: "Exit sleep, enable VREF"
            
          - action: "poll"
            address: 0x23
            page: 0
            mask: 0x80
            expected: 0x80
            timeout_ms: 100
            description: "Wait for PLL lock"
            
    # Verification
    verify:
      - read: { address: 0x23, page: 0, expected: 0x80, mask: 0x80 }
```

### 5.4 Constraints Section Refinements

**Current v0.2.0 draft:**
```yaml
constraints:
  - id: "temperature"
    ...
```

**Proposed refinement:**
```yaml
constraints:
  # Operating envelope
  operating_envelope:
    temperature:
      min: -40
      max: 125
      unit: "C"
      grade: "industrial"
      
    supply_voltages:
      - rail: "AVDD"
        modes:
          - name: "3.3V operation"
            min: 3.0
            nom: 3.3
            max: 3.6
            unit: "V"
          - name: "1.8V operation"  
            min: 1.65
            nom: 1.8
            max: 1.95
            unit: "V"
            config_register: "AVDD_MODE"
            config_value: 1
            
  # Mutual exclusions
  exclusions:
    - group: "control_interface"
      options: ["i2c", "spi"]
      description: "Cannot use both I2C and SPI simultaneously"
      
  # Dependencies
  dependencies:
    - if: "AVDD < 2.0V"
      then: "High swing mode not available"
      affected_registers: ["ADC_CHx_FULLSCALE_VAL"]
```

## 6. Recommendations

### 6.1 Immediate Actions (v0.2.0)

1. **Add `memory_type` to address_blocks**
   - Values: `volatile`, `eeprom`, `otp`
   - Required for MCF8329A-like devices

2. **Add `address_width_bits` to register_map**
   - Default: 8 for backward compatibility
   - Required for AD9152 (15-bit addressing)

3. **Extend `specifications` with domain tagging**
   - `domain: audio | rf | motor | power | sensor | ...`
   - Enables domain-specific validation rules

4. **Add polling steps to sequences**
   - `action: poll` with mask, expected, timeout
   - Required for PLL lock, EEPROM write completion

### 6.2 Future Enhancements (v0.3.0+)

1. **Protocol stack representation**
   - For complex interfaces like JESD204B
   - Layer hierarchy with parameters per layer

2. **Programmable threshold linkage**
   - Link electrical specs to register fields
   - E.g., VDS threshold controlled by SEL_VDS_LVL register

3. **Functional mode state machine**
   - Valid mode combinations
   - Transition requirements
   - Mode-specific register overlays

### 6.3 Template Strategy

| Device Type | Template | Includes |
|-------------|----------|----------|
| Audio Codec | `templates/audio_codec.yml` | SNR/THD specs, audio interfaces, paged registers |
| RF DAC | `templates/rf_dac.yml` | SFDR/NSD specs, SERDES interfaces, linear addressing |
| Motor Driver | `templates/motor_driver.yml` | Gate driver specs, protection thresholds, EEPROM |
| Generic | `templates/generic.yml` | Base electrical specs, I2C/SPI, thermal |

## 7. Summary

### 7.1 Key Findings

1. **Register addressing varies significantly** - 8-bit paged, 15-bit linear, dual memory spaces
2. **Specifications are domain-specific** - Audio (SNR/THD), RF (SFDR/ACLR), Motor (gate current)
3. **Initialization complexity varies** - Simple writes vs multi-phase setup with polling
4. **Non-volatile storage matters** - EEPROM devices need power-cycle awareness
5. **TAC5212/5112 are nearly identical** - Perfect candidates for extends/inheritance

### 7.2 ICED v0.2.0 Readiness

| Feature | Ready | Needs Work |
|---------|-------|------------|
| `extends` | Yes | - |
| `$ref` | Yes | - |
| `parameters` + `when` | Yes | - |
| `specifications` | Partial | Add domain tagging, condition linking |
| `sequences` | Partial | Add polling, phases, EEPROM awareness |
| `constraints` | Partial | Add exclusions, dependencies |
| Memory types | No | New feature needed |
| Address width | No | New feature needed |
