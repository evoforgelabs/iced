# AD9152 Datasheet Catalog

## Summary
- **Part:** AD9152
- **Manufacturer:** Analog Devices
- **Category:** High-Speed RF DAC
- **Description:** Dual, 16-Bit, 2.25 GSPS, TxDAC+ Digital-to-Analog Converter
- **Package:** 56-lead LFCSP
- **Key Performance:** 2.25 GSPS, JESD204B (Subclass 1), SFDR 76 dBc @ 20 MHz

## Section Inventory
| Section | Description | Key Content |
|---------|-------------|-------------|
| Features | Key capabilities | 2.25 GSPS, JESD204B, Low Power |
| Specifications | Electrical specs | DC, Digital, AC, Absolute Max |
| Pin Configuration | Pinout | 56-lead LFCSP pin definitions |
| Theory of Operation | Functional blocks | Serial Port, JESD204B, Datapath, DAC Core |
| Register Map | Configuration | 15-bit linear address space, detailed bitfields |
| Applications | Usage examples | Start-up sequences, Power supply, Layout |
| Ordering Guide | Part numbers | Orderable devices (referenced) |

## Information by Category

### 1. Device Identification
- **Part Number:** AD9152
- **Family:** TxDAC+®
- **Description:** Dual 16-bit, 2.25 GSPS high dynamic range DAC.
- **Applications:** Wireless comms (LTE, GSM), Microwave point-to-point, Instrumentation.

### 2. Package & Pinout
- **Type:** 56-lead LFCSP (Lead Frame Chip Scale Package).
- **Size:** 8 mm × 8 mm.
- **Exposed Pad:** Yes (Must be soldered to ground for thermal/electrical connection).
- **Pin Groups:**
  - **Analog Outputs:** IOUT+, IOUT-, QOUT+, QOUT-.
  - **Clocking:** DACCLK±, REFCLK±, SYSREF±.
  - **Data Interface:** SERDIN0± to SERDIN3± (JESD204B).
  - **Control:** SPI (CS, SCLK, SDIO, SDO), RESET, IRQ, TXEN, PROTECT_OUT.
  - **Power:** AVDD33, DVDD12, CVDD12, PVDD12, SVDD12, SDVDD12, PLLVDD12, VTT, SIOVDD33, IOVDD.

### 3. Absolute Maximum Ratings
- **Analog Supply (AVDD33):** -0.3 V to +3.6 V
- **Digital/Clock Supplies (1.2V domains):** -0.3 V to +1.5 V (typically)
- **IOVDD/SIOVDD33:** -0.3 V to +3.6 V
- **Digital Inputs:** -0.3 V to IOVDD + 0.3 V
- **DAC Outputs:** -0.3 V to AVDD33 + 0.3 V
- **Junction Temperature:** 125°C
- **Storage Temperature:** -65°C to +150°C

### 4. Recommended Operating Conditions
- **Temp Range:** -40°C to +85°C (Ambient).
- **Supplies:**
  - 1.2V Domains (DVDD12, CVDD12, etc.): 1.14V - 1.26V (±5%) or 1.274V - 1.326V (±2% for high speed).
  - 3.3V Domains (AVDD33, SIOVDD33): 3.13V - 3.47V.
  - IOVDD: 1.71V - 3.47V.
- **Max DAC Update Rate:**
  - 2.25 GSPS (Interpolation 2x, 4x, 8x with 1.3V supply).
  - 1.238 GSPS (1x Interpolation).

### 5. Electrical Characteristics
**DC Characteristics:**
- **Resolution:** 16 Bits.
- **DNL:** ±5.0 LSB.
- **INL:** ±10.0 LSB.
- **Output Current (Full Scale):** 4.04 mA to 20.22 mA (Programmable).
- **Compliance Range:** 0.5V (VDD - 0.5V? Data says 2.3V to 3.47V? Check text: "Output Compliance Range 2.3V to 3.47V").
- **Power Consumption:** ~1.2W to 1.4W depending on mode.

**AC/RF Characteristics (Key for high-speed):**
- **SFDR:**
  - 76 dBc @ 20 MHz output (1.96 GSPS).
  - 72 dBc @ 150 MHz output.
- **IMD (Two-tone):** 86 dBc @ 30 MHz.
- **NSD (Noise Spectral Density):** -163 dBm/Hz @ 180 MHz output.
- **ACLR (LTE 5MHz):** 77 dBc @ 180 MHz.

### 6. Timing Specifications
- **JESD204B:**
  - Lane Rate: 1.44 Gbps to 12.38 Gbps.
  - Unit Interval: 81 ps to 694 ps.
- **SYSREF±:**
  - Setup Time: -6 ps.
  - Hold Time: 224 ps.
- **Latency:**
  - Interface: 17 PClock cycles.
  - Interpolation: 143 to 557 DAC clocks.
  - Inverse Sinc: 17 DAC clocks.

### 7. Functional Description
**Blocks:**
- **JESD204B Interface:** 4 lanes, Subclass 1, Scrambling, Lane alignment.
- **Digital Datapath:**
  - Interpolation Filters (1x, 2x, 4x, 8x).
  - Inverse Sinc Filter (Compensation for DAC roll-off).
  - Programmable FIR (PFIR).
  - Digital Gain / Phase Adjust / DC Offset (I/Q correction).
- **Clocking:**
  - Internal PLL (VCO 6-12 GHz) or Direct Clocking.
  - SERDES PLL.
- **Downstream Protection:**
  - Power Detection and Protection (PDP).
  - Transmit Enable State Machine (TXENSM).

### 8. Interfaces
**Control:**
- **SPI:** 3-wire or 4-wire configurable (SDIO bidirectional or SDIO/SDO).
- **Register Addressing:** 15-bit linear address width.

**Data:**
- **JESD204B:**
  - Version: JESD204B (Subclass 1).
  - Lanes: Up to 4.
  - Speed: Up to 12.38 Gbps per lane.
  - Parameters: L, M, F, S, K, N, NP, HD, SCR supported.

**Analog:**
- **DAC Outputs:** Current sourcing, differential (IOUT±, QOUT±).
- **Reference:** Internal 0.5V bandgap, external 4kΩ RSET.

### 9. Register Map Summary
- **Address Width:** 15-bit (0x000 to 0x7FF range implies).
- **Organization:**
  - 0x000 - 0x08F: Device Config, Power, Clocks, PLLs.
  - 0x0F7 - 0x0FF: Test modes.
  - 0x100 - 0x1FF: Digital Datapath (Interpolation, Gain, Offset, Protection).
  - 0x200 - 0x2FF: JESD204B Physical Layer (SERDES, CDR).
  - 0x300 - 0x3FF: JESD204B Data Link Layer.
  - 0x400 - 0x4FF: JESD204B Transport Layer / Lane Config.

### 10. Initialization & Sequences
- **Start-up:** Defined sequences for:
  1. Power-up & DAC Init (Soft reset, enable clocks/ref).
  2. Digital Datapath (Interpolation, Format).
  3. Transport Layer (JESD IDs, K/F/M/N params).
  4. Physical Layer (SERDES PLL, CDR).
  5. Data Link Layer (Subclass 1, SYSREF).
  6. Error Monitoring.
- **Calibration:**
  - DAC PLL VCO calibration (Temperature tracking).
  - SERDES PLL calibration.
  - DC Offset calibration.

## Unique Features
1.  **Inverse Sinc & PFIR:** Built-in digital filters to flatten passband response.
2.  **I/Q Correction:** Extensive digital gain, phase, and DC offset adjustments for direct conversion radios.
3.  **Protection:** PDP (Power Detection and Protection) block to protect downstream PAs from overdrive.
4.  **15-bit Addressing:** SPI uses a 15-bit address, unlike 8-bit or 16-bit common standards.
5.  **Dual Supply Voltage:** 1.2V core/speed critical, 3.3V analog/IO.

## ICED v0.2.0 Gaps
1.  **JESD204B Modeling:** Need to capture the complex relationship between JESD parameters (L, M, F, S, K) and the register settings (0x450-0x45D).
2.  **Filter Coefficients:** The PFIR allows custom coefficients (registers 0x17A-0x181). ICED needs a way to represent programmable filter coefficients or "RAM" blocks.
3.  **Protection Logic:** The Downstream Protection block (PDP, TXENSM) involves complex state machines and thresholds that might need a specific `protection` schema.
4.  **Sequences:** The startup sequence is multi-stage and dependencies (e.g., "Wait for PLL Lock") need to be formally captured in `sequences`.
