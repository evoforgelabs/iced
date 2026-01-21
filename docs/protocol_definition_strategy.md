# Protocol Definition Strategy for ICED v0.2.0

> [!NOTE]
> This document informed the design of the protocol definition strategy but the canonical spec is [SPECIFICATION_v0.2.0.md](SPECIFICATION_v0.2.0.md).

## The Problem

The user asked: "Can't we define JESD like how we define I2C and SPI? Aren't they all protocols?"

**Answer: Yes, they are all protocols.** But they have different complexity levels:

| Protocol | Layers | Parameters | Complexity |
|----------|--------|------------|------------|
| I2C | 1 | address, speed | Low |
| SPI | 1 | mode, clock, word | Low |
| I2S | 1-2 | format, word length, channels | Low-Medium |
| TDM | 1-2 | slots, offset, format | Medium |
| JESD204B | 3 | PHY + Link + Transport params | High |

## Design Principle: Unified Protocol Model

All interfaces are protocols. The difference is in parameter depth, not in kind.

### Core Insight

A protocol definition needs:
1. **Identity**: What protocol family is this?
2. **Role**: Is this device controller or target?
3. **Parameters**: Protocol-specific configuration
4. **Physical**: Pin assignments

This is uniform across all protocols.

## Proposed Schema

### Base Interface Structure (All Protocols)

```yaml
interfaces:
  - id: "unique_identifier"
    type: "protocol_type"       # i2c, spi, i2s, jesd204b, etc.
    role: "controller|target"   # who initiates?
    pins:                       # physical layer mapping
      - signal: "SCL"
        pin: "GPIO1"
    parameters: {}              # protocol-specific config
```

### Protocol Type Definitions

#### 1. I2C Protocol
```yaml
interfaces:
  - id: "i2c_control"
    type: "i2c"
    role: "target"
    pins:
      - signal: "SCL"
        pin: "SCL"
      - signal: "SDA"
        pin: "SDA"
    parameters:
      addresses: [0x50, 0x51, 0x52, 0x53]  # 7-bit
      address_select_pin: "ADDR"
      speed_modes: ["standard", "fast", "fast_plus"]
      max_frequency_khz: 1000
```

#### 2. SPI Protocol
```yaml
interfaces:
  - id: "spi_control"
    type: "spi"
    role: "target"
    pins:
      - signal: "SCLK"
        pin: "SCLK"
      - signal: "MOSI"
        pin: "PICO"
      - signal: "MISO"
        pin: "POCI"
      - signal: "CS"
        pin: "GPI1"
    parameters:
      mode: 0                    # CPOL=0, CPHA=0
      word_bits: 8
      max_frequency_mhz: 25
      instruction_format:
        read_bit: 0x80           # MSB = 1 for read
        address_bits: 7
```

#### 3. I2S/TDM/Audio Serial Protocol
```yaml
interfaces:
  - id: "primary_audio"
    type: "audio_serial"
    role: "target"              # or "controller" if providing clocks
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
      formats: ["i2s", "lj", "tdm"]
      word_lengths: [16, 20, 24, 32]
      tdm_slots: 32
      sample_rates_hz: [8000, 16000, 44100, 48000, 96000, 192000]
      clock_source: "external"   # or "internal_pll"
```

#### 4. PDM Protocol
```yaml
interfaces:
  - id: "pdm_mic"
    type: "pdm"
    role: "controller"          # provides clock to mics
    pins:
      - signal: "PDM_CLK"
        pin: "GPIO1"
      - signal: "PDM_DATA0"
        pin: "DIN"
      - signal: "PDM_DATA1"
        pin: "GPIO2"
      - signal: "PDM_DATA0"
        pin: "DIN"
      - signal: "PDM_DATA1"
        pin: "GPIO2"
    parameters:
      channels: 4                # 2 per data line
      clock_frequency_mhz:
        min: 0.768
        max: 6.144
      data_on_rising_edge: [0, 2]   # channel indices
      data_on_falling_edge: [1, 3]
```

#### 5. JESD204B Protocol (Multi-Layer)
```yaml
interfaces:
  - id: "jesd_data"
    type: "jesd204b"
    role: "target"              # receives data from logic device
    pins:
      - signal: "SERDIN0+"
        pin: "SERDIN0P"
      - signal: "SERDIN0-"
        pin: "SERDIN0M"
      # ... lanes 1-3 ...
      - signal: "SYSREF+"
        pin: "SYSREFP"
      - signal: "SYSREF-"
        pin: "SYSREFM"
      - signal: "SYNC"
        pin: "SYNC"
    parameters:
      version: "B"
      subclass: 1
      
      # Transport Layer (application specific)
      transport:
        L: 4                     # lanes used
        M: 2                     # converters (I + Q)
        F: 1                     # octets per frame
        S: 1                     # samples per converter per frame
        K: 32                    # frames per multiframe
        N: 16                    # converter resolution (bits)
        NP: 16                   # total bits per sample (padded)
        HD: 0                    # high density mode
        CF: 0                    # control words per frame
        CS: 0                    # control bits per sample
        
      # Data Link Layer
      data_link:
        scrambling: true
        lane_alignment: true
        deterministic_latency: true
        
      # Physical Layer
      physical:
        lane_rate_gbps:
          min: 1.44
          max: 12.38
        cdr: true
        termination_ohm: 100
```

#### 6. Gate Driver Interface (Analog/Power)

> [!NOTE]
> This example now belongs in the `power_stages` section of the device definition, not under `interfaces`.

```yaml
power_stages:
  - id: "gate_driver_a"
    type: "gate_driver"
    role: "controller"          # drives external FETs
    pins:
      - signal: "GH"
        pin: "GHA"
      - signal: "GL"
        pin: "GLA"
      - signal: "SH"
        pin: "SHA"
    parameters:
      topology: "half_bridge"
      high_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_up_ohm: 4.5
        rds_on_down_ohm: 1.1
      low_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_up_ohm: 4.5
        rds_on_down_ohm: 1.1
      dead_time_ns:
        min: 50
        max: 5000
        configurable: true
```

### Protocol Type Definitions

#### 1. I2C Protocol
```yaml
interfaces:
  - id: "i2c_control"
    type: "i2c"
    role: "target"
    pins:
      - signal: "SCL"
        pin: "SCL"
      - signal: "SDA"
        pin: "SDA"
    parameters:
      addresses: [0x50, 0x51, 0x52, 0x53]  # 7-bit
      address_select_pin: "ADDR"
      speed_modes: ["standard", "fast", "fast_plus"]
      max_frequency_khz: 1000
```

#### 2. SPI Protocol
```yaml
interfaces:
  - id: "spi_control"
    type: "spi"
    role: "target"
    pins:
      - signal: "SCLK"
        pin: "SCLK"
      - signal: "MOSI"
        pin: "PICO"
      - signal: "MISO"
        pin: "POCI"
      - signal: "CS"
        pin: "GPI1"
    parameters:
      mode: 0                    # CPOL=0, CPHA=0
      word_bits: 8
      max_frequency_mhz: 25
      instruction_format:
        read_bit: 0x80           # MSB = 1 for read
        address_bits: 7
```

#### 3. I2S/TDM/Audio Serial Protocol
```yaml
interfaces:
  - id: "primary_audio"
    type: "audio_serial"
    role: "target"              # or "controller" if providing clocks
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
      formats: ["i2s", "lj", "tdm"]
      word_lengths: [16, 20, 24, 32]
      tdm_slots: 32
      sample_rates_hz: [8000, 16000, 44100, 48000, 96000, 192000]
      clock_source: "external"   # or "internal_pll"
```

#### 4. PDM Protocol
```yaml
interfaces:
  - id: "pdm_mic"
    type: "pdm"
    role: "controller"          # provides clock to mics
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
      data_on_rising_edge: [0, 2]   # channel indices
      data_on_falling_edge: [1, 3]
```

#### 5. JESD204B Protocol (Multi-Layer)
```yaml
interfaces:
  - id: "jesd_data"
    type: "jesd204b"
    role: "target"              # receives data from logic device
    pins:
      - signal: "SERDIN0+"
        pin: "SERDIN0P"
      - signal: "SERDIN0-"
        pin: "SERDIN0M"
      # ... lanes 1-3 ...
      - signal: "SYSREF+"
        pin: "SYSREFP"
      - signal: "SYSREF-"
        pin: "SYSREFM"
      - signal: "SYNC"
        pin: "SYNC"
    parameters:
      version: "B"
      subclass: 1
      
      # Transport Layer (application specific)
      transport:
        L: 4                     # lanes used
        M: 2                     # converters (I + Q)
        F: 1                     # octets per frame
        S: 1                     # samples per converter per frame
        K: 32                    # frames per multiframe
        N: 16                    # converter resolution (bits)
        NP: 16                   # total bits per sample (padded)
        HD: 0                    # high density mode
        CF: 0                    # control words per frame
        CS: 0                    # control bits per sample
        
      # Data Link Layer
      data_link:
        scrambling: true
        lane_alignment: true
        deterministic_latency: true
        
      # Physical Layer
      physical:
        lane_rate_gbps:
          min: 1.44
          max: 12.38
        cdr: true
        termination_ohm: 100
```

#### 6. Gate Driver Interface (Analog/Power)
```yaml
interfaces:
  - id: "gate_driver_a"
    type: "gate_driver"
    role: "controller"          # drives external FETs
    pins:
      - signal: "GH"
        pin: "GHA"
      - signal: "GL"
        pin: "GLA"
      - signal: "SH"
        pin: "SHA"
    parameters:
      topology: "half_bridge"
      high_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_up_ohm: 4.5
        rds_on_down_ohm: 1.1
      low_side:
        source_current_ma: 1000
        sink_current_ma: 2000
        rds_on_up_ohm: 4.5
        rds_on_down_ohm: 1.1
      dead_time_ns:
        min: 50
        max: 5000
        configurable: true
```

## Protocol Taxonomy

### Categories

| Category | Protocols | Characteristics |
|----------|-----------|-----------------|
| **Control** | I2C, SPI, UART | Register access, low speed |
| **Audio Serial** | I2S, TDM, LJ, PDM | Continuous data stream, clock-synced |
| **High-Speed Serial** | JESD204B, LVDS, SERDES | Multi-Gbps, CDR, sync protocols |
| **Analog** | ADC input, DAC output | Voltage/current, no digital protocol |
| **Power/Drive** | Gate driver, LDO | Current sourcing, power delivery |

### What Makes JESD204B Different?

JESD204B isn't fundamentally different - it just has more layers:

```
I2C:       [Physical+Link combined in simple protocol]
           - Pins: SDA, SCL
           - Params: Address, Speed

JESD204B:  [Explicit 3-layer stack]
           Physical Layer:
             - Pins: SERDINx+/-, SYSREF+/-, SYNC
             - Params: Lane rate, CDR, termination
           
           Data Link Layer:
             - Params: Scrambling, lane alignment, subclass
           
           Transport Layer:
             - Params: L, M, F, S, K, N, NP (JESD parameters)
```

The difference is parameterization depth, not protocol kind.

## Simplification Opportunities

### 1. Flatten Simple Protocols
For I2C/SPI, don't force layer separation:
```yaml
# Simple form (I2C)
interfaces:
  - id: "i2c"
    type: "i2c"
    addresses: [0x50]           # flattened params
    speed: "fast_plus"

# Detailed form (same I2C, explicit)
interfaces:
  - id: "i2c"
    type: "i2c"
    parameters:
      addresses: [0x50]
      speed_modes: ["fast_plus"]
```

### 2. Protocol Templates
Define common protocol configurations as templates:
```yaml
# In common/protocols/i2c_target.yml
interface_template:
  id: "i2c_target_template"
  type: "i2c"
  role: "target"
  pins:
    - signal: "SCL"
    - signal: "SDA"
  parameters:
    speed_modes: ["standard", "fast", "fast_plus"]

# In device file
interfaces:
  - $ref: "common/protocols/i2c_target.yml#/interface_template"
    parameters:
      addresses: [0x50]           # device-specific override
```

### 2. Protocol Templates
Define common protocol configurations as templates:
```yaml
# In common/protocols/i2c_target.yml
interface_template:
  id: "i2c_target_template"
  type: "i2c"
  role: "target"
  pins:
    - signal: "SCL"
    - signal: "SDA"
  parameters:
    speed_modes: ["standard", "fast", "fast_plus"]

# In device file
interfaces:
  - $ref: "common/protocols/i2c_target.yml#/interface_template"
    parameters:
      addresses: [0x50]           # device-specific override
```

### 3. Infer from Type
Common defaults based on `type`:
- `type: i2c` implies: role=target (common case), 7-bit addressing
- `type: spi` implies: mode 0, 8-bit words
- `type: jesd204b` implies: subclass 1 (most common)

## Implementation in ICED v0.2.0

### Schema Changes

1. **Add `role` field** to all interfaces
2. **Add `pins` mapping** (optional but recommended)
3. **Standardize `parameters` structure** per protocol type
4. **Add `layers` support** for complex protocols (optional)

### Validation Rules

1. `type: i2c` must have `addresses` in parameters
2. `type: spi` must have `mode` in parameters
3. `type: jesd204b` must have transport params (L, M, F, S, K)
4. `pins` signals must match protocol type expectations

### Linter Enhancements

1. Check protocol parameters are valid for type
2. Warn if common pins not mapped
3. Validate JESD204B parameter relationships (L*F*8/N must equal M*S)

## Answering the User's Question

**Q: Can't we define JESD like how we define I2C and SPI?**

**A: Yes.** The proposed schema treats them uniformly:
- All have `type`, `role`, `pins`, `parameters`
- Simple protocols (I2C, SPI) have flat parameters
- Complex protocols (JESD204B) have nested layer parameters
- The structure is the same; only depth differs

**Q: What's our plan for protocols?**

**A: Unified protocol model with optional depth:**
1. Every interface is a protocol with identity + role + parameters
2. Simple protocols use flat parameters
3. Complex protocols can use `layers` or nested parameter groups
4. Templates enable reuse across devices
5. Validation rules are per-protocol-type

This is intuitive because:
- A device integrator thinks "I need to connect I2C" or "I need to connect JESD204B"
- Both are answered the same way: find the interface, check the parameters
- The depth of parameters matches the depth of protocol complexity
