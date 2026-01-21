# Datasheet Analysis Framework for ICED v0.2.0

Purpose: Systematic template for cataloging ALL information types in IC datasheets.
Use this framework to ensure complete coverage when analyzing each device.

## Framework Categories

### 1. Device Identification

| Item | Description | ICED Field |
|------|-------------|------------|
| Part number | Primary identifier | `device.name` |
| Manufacturer | Company name | `device.manufacturer` |
| Description | One-line summary | `device.description` |
| Family | Product family (if any) | `extends` |
| Variants | Related parts | `parameters` + `when` |
| Revision | Silicon revision | TBD |
| Status | Active/NRND/Obsolete | TBD |

### 2. Package & Pinout

| Item | Description | ICED Field |
|------|-------------|------------|
| Package type(s) | VQFN, LFCSP, etc. | `device.package` |
| Package dimensions | Physical size | `package.dimensions` |
| Pin count | Total pins | `package.pin_count` |
| Pin diagram | Visual layout | Not captured (reference only) |
| Pin functions | Name, type, description per pin | `pins[]` |
| Pin groups | Power, ground, analog, digital | `pins[].type` |
| Exposed pad | Thermal pad if present | `pins[].thermal_pad` |

### 3. Absolute Maximum Ratings

| Item | Description | ICED Field |
|------|-------------|------------|
| Supply voltages | Max before damage | `specifications.absolute_maximum[]` |
| Input voltages | Pin-specific limits | `specifications.absolute_maximum[]` |
| Output currents | Per-pin current limits | `specifications.absolute_maximum[]` |
| Junction temperature | Max Tj | `specifications.absolute_maximum[]` |
| Storage temperature | Storage range | `specifications.absolute_maximum[]` |
| ESD ratings | HBM, CDM values | `specifications.esd_ratings` |
| Latch-up | Latch-up immunity | `specifications.latch_up` |

### 4. Recommended Operating Conditions

| Item | Description | ICED Field |
|------|-------------|------------|
| Supply voltages | Normal operating range | `specifications.recommended_operating[]` |
| Temperature range | Operating Tj or Ta | `specifications.recommended_operating[]` |
| Clock frequencies | Valid clock ranges | `specifications.recommended_operating[]` |
| Input voltage ranges | Logic levels | `specifications.recommended_operating[]` |

### 5. Electrical Characteristics

**5.1 DC Characteristics**

| Item | Description | ICED Field |
|------|-------------|------------|
| Supply currents | Quiescent, active, sleep | `specifications.electrical.power[]` |
| Input thresholds | VIL, VIH | `specifications.electrical.digital_io[]` |
| Output levels | VOL, VOH | `specifications.electrical.digital_io[]` |
| Input impedance | Analog inputs | `specifications.electrical.analog_io[]` |
| Output impedance | Analog outputs | `specifications.electrical.analog_io[]` |

**5.2 AC/Performance Characteristics**

| Item | Description | ICED Field |
|------|-------------|------------|
| Audio: SNR, THD+N, DR | Converter performance | `specifications.performance.audio[]` |
| RF: SFDR, NSD, ACLR | DAC spectral performance | `specifications.performance.rf[]` |
| Motor: drive current, RDS | Gate driver specs | `specifications.performance.motor[]` |
| Generic: bandwidth, slew | Amplifier specs | `specifications.performance.analog[]` |

### 6. Timing Specifications

| Item | Description | ICED Field |
|------|-------------|------------|
| I2C timing | Setup, hold, clock speed | `specifications.timing.i2c{}` |
| SPI timing | Clock, setup, hold | `specifications.timing.spi{}` |
| Audio timing | BCLK, FSYNC, data | `specifications.timing.audio{}` |
| JESD timing | Lane rates, sync | `specifications.timing.jesd{}` |
| Reset timing | Power-on reset, recovery | `specifications.timing.reset{}` |
| Power sequencing | Ramp times, order | `specifications.timing.power_sequence{}` |

### 7. Typical Characteristics (Graphs/Curves)

| Item | Description | ICED Field |
|------|-------------|------------|
| Performance vs frequency | FFT, transfer functions | Not captured (reference only) |
| Performance vs temperature | Temp coefficients | `specifications.derating[]` |
| Performance vs supply | Supply sensitivity | `specifications.derating[]` |
| Histograms | Production distribution | Not captured |

### 8. Functional Description

**8.1 Block Diagram**

| Item | Description | ICED Field |
|------|-------------|------------|
| Top-level diagram | Functional blocks | Not captured (reference only) |
| Signal flow | Input to output path | Implicit in register descriptions |
| Internal PLLs | Clock generation | `blocks.pll{}` or register descriptions |
| Internal regulators | Power management | `blocks.ldo{}` or register descriptions |

**8.2 Theory of Operation**

| Item | Description | ICED Field |
|------|-------------|------------|
| Operating modes | Sleep, active, etc. | `functional_modes[]` |
| Signal processing | Filters, interpolation | Register field descriptions |
| Calibration | Factory/user calibration | `sequences.calibration[]` |
| Protection | OTP, OVP, etc. | `specifications.protection[]` |

### 9. Interfaces

**9.1 Control Interfaces**

| Item | Description | ICED Field |
|------|-------------|------------|
| I2C | Address, speed modes | `interfaces[type=i2c]` |
| SPI | Mode, word length | `interfaces[type=spi]` |
| GPIO | Control pins | `interfaces[type=gpio]` |

**9.2 Data Interfaces**

| Item | Description | ICED Field |
|------|-------------|------------|
| I2S/TDM | Audio serial | `interfaces[type=i2s]` |
| PDM | Digital mic | `interfaces[type=pdm]` |
| JESD204B | High-speed serial | `interfaces[type=jesd204b]` |
| Parallel | Parallel data | `interfaces[type=parallel]` |

**9.3 Clock Interfaces**

| Item | Description | ICED Field |
|------|-------------|------------|
| Reference clock | PLL reference | `interfaces[type=clock]` |
| MCLK | Master clock | `interfaces[type=mclk]` |
| SYSREF | JESD sync | `interfaces[type=sysref]` |

**9.4 Analog Interfaces**

| Item | Description | ICED Field |
|------|-------------|------------|
| Analog inputs | ADC inputs | `interfaces[type=analog_input]` |
| Analog outputs | DAC outputs | `interfaces[type=analog_output]` |
| Current sense | Measurement inputs | `interfaces[type=sense]` |

**9.5 Power Interfaces**

| Item | Description | ICED Field |
|------|-------------|------------|
| Gate drivers | FET control | `interfaces[type=gate_driver]` |
| Voltage rails | Power supply pins | `power_supplies[]` |

### 10. Register Map

| Item | Description | ICED Field |
|------|-------------|------------|
| Address width | 8-bit, 15-bit, etc. | `register_map.address_width` |
| Address scheme | Paged, linear, banked | `register_map.overlay_group` |
| Memory types | Volatile, EEPROM, OTP | `address_blocks[].memory_type` |
| Register list | All registers | `address_blocks[].registers[]` |
| Field definitions | Bit fields per register | `registers[].fields[]` |
| Reset values | Power-on defaults | `registers[].reset_value` |
| Access types | R, W, RW, RC, etc. | `fields[].access` |
| Reserved bits | Unused bits | `registers[].reserved_bits` |

### 11. Initialization & Sequences

| Item | Description | ICED Field |
|------|-------------|------------|
| Power-up sequence | Register writes after reset | `sequences.power_up` |
| Clock configuration | PLL setup | `sequences.clock_config` |
| Mode configuration | Application setup | `sequences.mode_config` |
| Calibration | Runtime calibration | `sequences.calibration` |
| Shutdown | Safe power-down | `sequences.shutdown` |
| EEPROM programming | Non-volatile config | `sequences.eeprom_program` |

### 12. Application Information

| Item | Description | ICED Field |
|------|-------------|------------|
| Reference schematic | Typical application | Not captured (reference only) |
| Component selection | External components | Not captured |
| Decoupling | Capacitor requirements | Not captured |
| Layout guidelines | PCB recommendations | Not captured |

### 13. Ordering Information

| Item | Description | ICED Field |
|------|-------------|------------|
| Part numbers | Orderable PNs | Not captured |
| Temperature grades | Automotive, industrial | `specifications.temperature_grade` |
| Package options | Available packages | `device.package` (array) |

## Analysis Checklist

For each datasheet, answer these questions:

### Completeness Check

- [ ] All sections from ToC accounted for?
- [ ] All tables identified and categorized?
- [ ] All figures identified (even if not captured)?
- [ ] All footnotes and notes captured?
- [ ] All specifications with conditions captured?

### ICED Coverage Check

- [ ] Which items have direct ICED mappings?
- [ ] Which items need new ICED fields?
- [ ] Which items are out of scope (reference only)?
- [ ] Which items are device-specific vs universal?

### Unique Features Check

- [ ] What makes this IC different from others?
- [ ] Any unusual register addressing?
- [ ] Any unusual initialization requirements?
- [ ] Any unusual interface configurations?

## Output Format

For each IC, produce a catalog document with:

1. **Summary Table** - Device at a glance
2. **Section Inventory** - Every datasheet section with line count
3. **Information Catalog** - Categorized by framework categories above
4. **ICED Mapping** - What maps to ICED, what doesn't
5. **Unique Features** - Device-specific observations
6. **Gap Analysis** - What ICED v0.2.0 needs to capture this device

## File Naming Convention

```
crates/loadiced/iced/docs/datasheets/
  {device}_catalog.md       # Full catalog
  {device}_gaps.md          # Gap analysis (if separate)
```
