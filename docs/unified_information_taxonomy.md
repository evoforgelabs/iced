# Unified Information Taxonomy for ICED v0.2.0

Based on comprehensive analysis of 4 IC datasheets:
- TAC5212 (Audio Codec, TI)
- TAC5112 (Audio Codec, TI)
- AD9152 (RF DAC, Analog Devices)
- MCF8329A (Motor Driver, TI)

## 1. Universal Information Types

Present in ALL 4 datasheets - must be fully supported in ICED.

### 1.1 Device Identification (Required)
| Field | TAC5212 | TAC5112 | AD9152 | MCF8329A |
|-------|---------|---------|--------|----------|
| Part number | TAC5212 | TAC5112 | AD9152 | MCF8329A |
| Manufacturer | TI | TI | ADI | TI |
| Description | Audio Codec | Audio Codec | RF DAC | Motor Driver |
| Package | VQFN-24 | VQFN-24 | LFCSP-56 | VQFN-36 |
| Family | TAC5x1x | TAC5x1x | TxDAC+ | MCF8329x |

**ICED Coverage:** Complete via `device` section.

### 1.2 Package & Pinout (Required)
| Field | Present in All | ICED v0.1.2 |
|-------|----------------|-------------|
| Package type | Yes | `device.package` |
| Pin count | Yes | Implicit |
| Pin names | Yes | `pins[].name` |
| Pin types | Yes | `pins[].type` |
| Pin descriptions | Yes | `pins[].description` |
| Thermal pad | 3/4 | `pins[].thermal_pad` |

**ICED Coverage:** Complete via `pins` section.

### 1.3 Absolute Maximum Ratings (Required)
| Parameter | Unit | All Have |
|-----------|------|----------|
| Supply voltage max | V | Yes |
| Input voltage max | V | Yes |
| Junction temperature | C | Yes |
| Storage temperature | C | Yes |

**ICED Coverage:** Needs `specifications.absolute_maximum[]`.

### 1.4 Recommended Operating Conditions (Required)
| Parameter | Unit | All Have |
|-----------|------|----------|
| Supply voltage range | V | Yes |
| Temperature range | C | Yes |
| Clock frequency range | Hz | 3/4 |

**ICED Coverage:** Needs `specifications.recommended_operating[]`.

### 1.5 ESD Ratings (Required)
| Parameter | All Have |
|-----------|----------|
| HBM (Human Body Model) | Yes |
| CDM (Charged Device Model) | Yes |

**ICED Coverage:** Needs `specifications.esd_ratings`.

### 1.6 Electrical Characteristics (Required)
| Category | Examples |
|----------|----------|
| Supply current | Sleep, active, per-mode |
| Digital IO | VIL, VIH, VOL, VOH |
| Power consumption | Per mode/feature |

**ICED Coverage:** Needs `specifications.electrical{}`.

### 1.7 Register Map (Required)
| Aspect | TAC5212 | TAC5112 | AD9152 | MCF8329A |
|--------|---------|---------|--------|----------|
| Address width | 8-bit | 8-bit | 15-bit | 12-bit |
| Scheme | Paged | Paged | Linear | Shadow+EEPROM |
| Register count | High (coeff) | High (coeff) | Medium | Low |

**ICED Coverage:** Complete but needs `address_width_bits` and `memory_type` extensions.

### 1.8 Initialization Sequences (Required)
All devices have power-up sequences with:
- Timing delays (wait N ms)
- Register writes in specific order
- Wait-for-ready conditions

**ICED Coverage:** Needs `sequences` with timing and polling support.

## 2. Common Information Types

Present in 2-3 datasheets - should be supported.

### 2.1 Timing Specifications
| Interface | TAC5212 | TAC5112 | AD9152 | MCF8329A |
|-----------|---------|---------|--------|----------|
| I2C | Yes | Yes | No | Yes |
| SPI | Yes | Yes | Yes | No |
| Audio (TDM/I2S) | Yes | Yes | No | No |
| JESD204B | No | No | Yes | No |
| PWM | No | No | No | Yes |

**ICED Coverage:** Needs `specifications.timing` per interface type.

### 2.2 Thermal Information
| Parameter | All Have |
|-----------|----------|
| RthJA | Yes |
| RthJC | 2/4 |

**ICED Coverage:** Needs `specifications.thermal`.

### 2.3 Device Variants/Family Comparison
| Has Comparison | Device |
|----------------|--------|
| TAC5212 | Yes (TAC5xxx family table) |
| TAC5112 | Yes (same table) |
| AD9152 | No (standalone) |
| MCF8329A | No (standalone) |

**ICED Coverage:** Handled via `extends` and `parameters`.

### 2.4 Application Information
All have:
- Reference schematic
- Layout guidelines
- Decoupling recommendations

**ICED Coverage:** Out of scope (reference material only).

## 3. Domain-Specific Information Types

Present in 1-2 devices due to application domain.

### 3.1 Audio Domain (TAC5212, TAC5112)
| Parameter | Unit | Captured In |
|-----------|------|-------------|
| SNR | dB | `specifications.performance.audio` |
| THD+N | dB | `specifications.performance.audio` |
| Dynamic Range | dB | `specifications.performance.audio` |
| Sample rates | Hz | `interfaces[type=audio].sample_rates` |
| Word lengths | bits | `interfaces[type=audio].word_lengths` |
| Channel count | - | `device.parameters` |

**Unique to Audio:**
- DSP coefficients (biquads, mixers, AGC/DRC)
- Activity detection (VAD, UAD)
- Microphone bias

### 3.2 RF Domain (AD9152)
| Parameter | Unit | Captured In |
|-----------|------|-------------|
| SFDR | dBc | `specifications.performance.rf` |
| NSD | dBm/Hz | `specifications.performance.rf` |
| ACLR | dBc | `specifications.performance.rf` |
| IMD | dBc | `specifications.performance.rf` |
| Lane rate | Gbps | `interfaces[type=jesd204b].lane_rate` |
| Interpolation | factor | `device.parameters` |

**Unique to RF:**
- JESD204B multi-layer protocol
- Inverse sinc / PFIR filters
- I/Q correction (gain, phase, DC offset)
- NCO (Numerically Controlled Oscillator)

### 3.3 Motor Domain (MCF8329A)
| Parameter | Unit | Captured In |
|-----------|------|-------------|
| Gate drive current | A | `specifications.performance.gate_driver` |
| RDS(on) | Ohm | `specifications.performance.gate_driver` |
| VDS threshold | V | `specifications.protection.ocp_threshold` |
| Dead time | ns | `specifications.timing.dead_time` |
| PWM frequency | kHz | `interfaces[type=pwm].frequency` |

**Unique to Motor:**
- FOC algorithm parameters
- Current sense configuration
- Startup profiles (Align, IPD, Slow cycle)
- Protection state machines
- EEPROM configuration storage

## 4. ICED v0.2.0 Gap Analysis

### 4.1 Critical Gaps (Must Fix)

| Gap | Devices Affected | Proposed Solution |
|-----|------------------|-------------------|
| **Address width** | AD9152 (15-bit) | Add `register_map.address_width_bits` |
| **Memory type** | MCF8329A | Add `address_blocks[].memory_type: volatile\|eeprom\|otp` |
| **Dual memory** | MCF8329A | Add `memory_spaces[]` for Shadow RAM + EEPROM pattern |
| **Sequence timing** | All 4 | Add `wait_ms`, `poll` actions to sequences |

### 4.2 Important Gaps (Should Fix)

| Gap | Devices Affected | Proposed Solution |
|-----|------------------|-------------------|
| **Specifications structure** | All 4 | Add categorized specs: `absolute_maximum`, `recommended_operating`, `electrical`, `timing`, `performance` |
| **Command registers** | MCF8329A | Add `register.type: command` for action triggers |
| **Coefficient blocks** | TAC5212, TAC5112, AD9152 | Add `register_block.type: coefficients` with metadata |
| **Multi-layer protocols** | AD9152 | Add `protocol_stack` for JESD204B layers |

### 4.3 Nice-to-Have Gaps (Future)

| Gap | Devices Affected | Proposed Solution |
|-----|------------------|-------------------|
| **Value transformation** | MCF8329A | Add `field.transform` for raw-to-physical conversion |
| **Protection state machines** | MCF8329A, AD9152 | Add `protection_fsm` schema |
| **Algorithm parameters** | MCF8329A | Add `algorithm_config` for FOC tuning |
| **Domain tagging** | All | Add `device.domain: audio\|rf\|motor\|power\|sensor` |

## 5. Protocol Strategy

### 5.1 Current State
ICED v0.1.2 treats all interfaces uniformly:
```yaml
interfaces:
  - id: "i2c_control"
    type: "i2c"
    address: [0x50, 0x51, 0x52, 0x53]
```

### 5.2 Problem
- Simple protocols (I2C, SPI) = single layer
- Audio protocols (I2S, TDM, PDM) = data format + timing
- Complex protocols (JESD204B) = 3+ layers with interdependencies

### 5.3 Proposed Protocol Taxonomy

| Category | Examples | Layers | ICED Representation |
|----------|----------|--------|---------------------|
| **Control** | I2C, SPI, UART | 1 | `type: i2c\|spi\|uart` with params |
| **Audio Serial** | I2S, TDM, LJ, PDM | 1-2 | `type: audio_serial` with format options |
| **High-Speed Serial** | JESD204B, LVDS | 3+ | `type: jesd204b` with `layers[]` |
| **Analog** | DAC output, ADC input | 1 | `type: analog` with voltage/current spec |

**Note:** Power stages (gate drivers, LDOs, FETs) are represented in the `power_stages` section rather than `interfaces`.

### 5.4 JESD204B Representation (Proposed)
```yaml
interfaces:
  - id: "jesd_data"
    type: "jesd204b"
    version: "B"
    subclass: 1
    lanes: 4
    layers:
      physical:
        lane_rate_gbps: {min: 1.44, max: 12.38}
        cdr_enabled: true
      data_link:
        scrambling: true
        lane_alignment: true
        subclass: 1
      transport:
        L: 4  # lanes
        M: 2  # converters
        F: 1  # octets per frame
        S: 1  # samples per frame
        K: 32 # frames per multiframe
        N: 16 # converter resolution
        NP: 16 # total bits per sample
```

## 6. Specification Structure (Proposed)

```yaml
specifications:
  # Damage thresholds
  absolute_maximum:
    - parameter: "Supply Voltage (AVDD)"
      max: 3.9
      unit: "V"
    - parameter: "Junction Temperature"
      max: 150
      unit: "C"

  # Operating envelope
  recommended_operating:
    - parameter: "Supply Voltage (AVDD)"
      min: 3.0
      nom: 3.3
      max: 3.6
      unit: "V"
    - parameter: "Ambient Temperature"
      min: -40
      max: 125
      unit: "C"

  # Static specs
  electrical:
    power:
      - mode: "Sleep"
        supply: "AVDD"
        current_ua: {typ: 9}
      - mode: "Active (2ch record)"
        power_mw: {typ: 8}
    digital_io:
      - parameter: "VIL"
        max: 0.3
        unit: "V"
        condition: "IOVDD = 1.8V"

  # AC specs (protocol-linked)
  timing:
    - interface: "i2c_control"
      mode: "fast_mode"
      parameters:
        - id: "t_setup"
          min: 100
          unit: "ns"
        - id: "f_scl"
          max: 400
          unit: "kHz"

  # Performance specs (domain-specific)
  performance:
    domain: "audio"
    parameters:
      - id: "adc_snr"
        value: 119
        unit: "dB"
        conditions:
          weighting: "A-weighted"
          input: "differential AC-coupled"
          gain: "0dB"
```

## 7. Sequence Structure (Proposed)

```yaml
sequences:
  - name: "power_up"
    type: "initialization"
    description: "Device power-up and configuration sequence"
    
    phases:
      - name: "supply_stabilization"
        steps:
          - action: "wait"
            duration_ms: 2
            description: "Wait for supplies to stabilize"
            
      - name: "wake_device"
        steps:
          - action: "write"
            page: 0
            address: 0x02
            value: 0x01
            field: "SLEEP_ENZ"
            description: "Exit sleep mode"
          - action: "wait"
            duration_ms: 2
            description: "Internal wake-up time"
            
      - name: "configure"
        steps:
          - action: "wait"
            duration_ms: 10
            description: "Wait before coefficient configuration"
          # ... configuration steps ...
          
      - name: "enable"
        steps:
          - action: "poll"
            page: 0
            address: 0x23
            mask: 0x80
            expected: 0x80
            timeout_ms: 100
            description: "Wait for PLL lock"
          - action: "write"
            page: 0
            address: 0x76
            value: 0x0F
            description: "Enable all channels"
```

## 8. Summary: ICED v0.2.0 Priorities

### Tier 1: Must Have
1. `register_map.address_width_bits` - for AD9152 (15-bit)
2. `address_blocks[].memory_type` - for MCF8329A (EEPROM)
3. `specifications` structure - all devices need specs
4. `sequences` with `wait` and `poll` - all devices need init sequences

### Tier 2: Should Have
5. `extends` for device families - TAC5212/5112 inheritance
6. `$ref` for component reuse - share interface definitions
7. Protocol taxonomy - distinguish I2C/JESD complexity
8. Domain tagging - enable domain-specific validation

### Tier 3: Nice to Have
9. Coefficient block metadata
10. Command register type
11. Value transformation
12. Protection FSM schema
