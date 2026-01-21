# TAC5112 Datasheet Catalog

## Summary
- **Part:** TAC5112
- **Manufacturer:** Texas Instruments
- **Category:** Low-power Stereo Audio Codec
- **Description:** 2-ch ADC (105dB), 4-ch DAC (114dB), 4-ch PDM, Audio Codec with DSP
- **Lines analyzed:** 9008
- **Sections found:** 12 (plus subsections)

## Section Inventory

| Section | Lines | Category | Tables | Key Content |
|---------|-------|----------|--------|-------------|
| 1 | 5-54 | Features | - | Key specs (105dB ADC, 114dB DAC), Power (8mW rec), Temp (-40 to 125C) |
| 2 | 55-63 | Applications | - | LMR, IP Camera, Smart Speakers |
| 3 | 64-81 | Description | Device Info | VQFN-24 Package, Device family info |
| 4 | 113-127 | Comparison | Device Comparison | Comparison of TAC5212, TAC5112, TAC5211, etc. |
| 5 | 128-184 | Pinout | Pin Functions | Pin names, types, descriptions (24 pins) |
| 6 | 185-433 | Specifications | Abs Max, ESD, Rec Op, Elec Char, Timing | Voltage limits, Current consumption, Timing diagrams (I2C/SPI/ASI) |
| 7 | 769-2895 | Detailed Desc | Many (7-1 to 7-74) | Functional blocks, Audio Interfaces (TDM/I2S), Clocking, Signal Chain, DSP, Interrupts |
| 8 | 2896-8590 | Register Maps | Many (8-1 to 8-222) | Full register map (Pages 0, 1, 3, 8-11, 15-19, 25-28) |
| 9 | 8591-8805 | Application | Design Params | Typical application circuit, I2C setup scripts, Layout guidelines |
| 10 | 8806-8859 | Support | - | Documentation links, Community resources |
| 11 | 8860-8866 | Revision | - | Revision history |
| 12 | 8867-9007 | Mechanical | Packaging | Package drawings, Tape & Reel info |

## Information by Category

### 1. Device Identification
- **Part Number:** TAC5112
- **Family:** TAC5x1x (Compatible with TAC5212, TAC5211, etc.)
- **Description:** Stereo ADC (105dB), Quad DAC (114dB) Codec with DSP.
- **Package:** VQFN (24), 4mm x 4mm, 0.5mm pitch.

### 2. Package & Pinout
- **Package:** VQFN (RGE) 24-pin.
- **Thermal Pad:** Yes (VSS/Ground).
- **Key Pins:**
    - **Power:** AVDD (1.8/3.3V), IOVDD (1.2/1.8/3.3V), DREG (1.55V out), VSS.
    - **Analog In:** IN1P, IN1M, IN2P, IN2M (Configurable Diff/SE).
    - **Analog Out:** OUT1P, OUT1M, OUT2P, OUT2M (Configurable Diff/SE/Pseudo-Diff).
    - **Digital:** BCLK, FSYNC, DOUT, DIN, SCL, SDA, GPIO1, GPIO2, GPO1, GPI1.
    - **Ref/Bias:** VREF, MICBIAS.

### 3. Absolute Maximum Ratings
- **AVDD:** -0.3V to 3.9V
- **IOVDD:** -0.3V to 3.9V
- **Analog Input:** -0.3V to 5.656V
- **Digital Input:** -0.3V to IOVDD + 0.3V
- **Junction Temp (Tj):** -40°C to 150°C
- **Storage Temp:** -65°C to 150°C

### 4. Recommended Operating Conditions
- **AVDD:** 3.0V-3.6V (3.3V mode) or 1.65V-1.95V (1.8V mode)
- **IOVDD:** 3.0V-3.6V, 1.65V-1.95V, or 1.08V-1.32V
- **Temp (Ta):** -40°C to 125°C
- **Analog Inputs:** 0V to 5.6V (Line-in recording)

### 5. Electrical Characteristics
- **ADC SNR:** 105dB (Diff AC-coupled), 108dB (Summing mode)
- **ADC THD+N:** -97dB
- **DAC SNR:** 114dB (Diff Line-out), 107dB (SE)
- **DAC THD+N:** -96dB
- **Power:** 
    - Sleep: 9uA (AVDD)
    - Record (2ch): 8mW (1.8V)
    - Playback (2ch): 10.5mW (1.8V)
- **Input Impedance:** 5k, 10k, 40k Ohm (Programmable)
- **Output Drive:** Up to 62.5mW into 16 Ohm (Headphone)

### 6. Timing Specifications
- **I2C:** Standard (100kHz), Fast (400kHz), Fast+ (1MHz).
- **SPI:** 4-wire, CPOL=0, CPHA=1.
- **Audio (TDM/I2S/LJ):** 
    - BCLK up to 24.576MHz (Controller).
    - FSYNC/BCLK ratios: 16x to 2048x.
- **PDM:** Clock 768kHz to 6.144MHz.

### 7. Typical Characteristics
- Plots provided for FFT, THD+N vs Freq, SNR vs VREF, etc. (Figures 6-5 to 6-14, etc.)

### 8. Functional Description
- **ADC Path:** Analog In -> PGA -> ADC -> Decimation -> HPF -> Biquads -> Volume -> Mixer -> ASI.
- **DAC Path:** ASI -> Interpolation -> Biquads -> Volume -> Mixer -> DAC -> Driver.
- **DSP Blocks:** 
    - 12 Biquads each for ADC/DAC.
    - Programmable Mixers (4x4 matrix).
    - AGC (ADC) and DRC (DAC).
    - Limiter, Brownout Protection, Thermal Foldback.
    - Beep Generator.
    - Voice/Ultrasonic Activity Detection (VAD/UAD).
- **Clocking:** Integrated PLL with auto-detect for standard rates. Support for fractional mode.

### 9. Interfaces
- **Control:** I2C (selectable address via ADDR pin) or SPI.
- **Audio:** 
    - Primary ASI (PASI): TDM/I2S/LJ, up to 32 slots, 16/20/24/32-bit.
    - Secondary ASI (SASI): Via GPIOs, supports same formats.
- **Microphone:** 
    - Analog: 2 channels (differential or single-ended).
    - Digital: Up to 4 channels PDM (clocks/data via GPIOs).

### 10. Register Map
- **Structure:** Paged (Page 0, 1, 3, 8-11, 15-19, 25-28).
- **Page 0 (Configuration):**
    - 0x02-0x07: System Config (Sleep, VREF, Supplies).
    - 0x0A-0x0F: Pin Config (GPIOs).
    - 0x18-0x2F: ASI Config (Primary/Secondary, TX/RX, Slots).
    - 0x32-0x41: Clock Config & Status.
    - 0x50-0x61: ADC Channel Config (Input source, Vol, Gain).
    - 0x64-0x71: DAC Channel/Output Config (Source, Vol, Gain).
    - 0x78: Power Config (PDZ).
    - 0x79-0x7A: Status.
- **Page 1 (Coefficients/Diags):**
    - 0x19-0x1C: Jack Detect.
    - 0x1E-0x20: VAD/UAD/LPSG.
    - 0x23-0x24: Limiter/AGC/DRC enables.
    - 0x2F-0x34: Interrupt Masks/Latches.
    - 0x4E-0x71: Diagnostics (SAR data).
- **Page 3:** SASI and Clock details.
- **Page 8-9:** ADC Biquad Coefficients.
- **Page 10:** Digital Mixer Coefficients.
- **Page 11:** ADC IIR, Vol, Aux Mix.
- **Page 15-16:** DAC Biquad Coefficients.
- **Page 17:** DAC Mixer Coefficients.
- **Page 18:** DAC IIR, Vol, Beep Gen.
- **Page 19:** MSA Coefficients.
- **Page 25-26:** Limiter/BOP/THF Coefficients.
- **Page 27-28:** AGC/DRC Coefficients.

### 11. Initialization & Sequences
- **Power Up:** Supplies -> Wait 2ms -> Write Sleep Disable -> Wait 2ms -> Config -> Enable Channels -> Power Up bits.
- **Power Down:** Write Sleep Enable -> Wait 10ms.
- **Scripts:** Example I2C scripts provided in Section 9.2.5.

### 12. Application Information
- **Schematic:** Typical connection shown in Figure 9-1.
- **Layout:** Recommendations for thermal pad, grounding, capacitor placement.

## Specifications Extracted

### Absolute Maximums
- AVDD: -0.3 to 3.9 V
- IOVDD: -0.3 to 3.9 V
- Analog Input: -0.3 to 5.656 V
- Digital Input: -0.3 to IOVDD + 0.3 V
- Tj Max: 150 °C

### Recommended Operating
- AVDD (3.3V mode): 3.0 to 3.6 V
- AVDD (1.8V mode): 1.65 to 1.95 V
- IOVDD: 1.08 to 3.6 V
- Temp: -40 to 125 °C

### Performance (Typ)
- ADC SNR (Diff): 105 dB
- ADC THD+N: -97 dB
- DAC SNR (Diff): 114 dB
- DAC THD+N: -96 dB

## Register Map Summary
- **Address scheme:** Paged (8-bit page, 8-bit register).
- **Pages used:** 0, 1, 3, 8, 9, 10, 11, 15, 16, 17, 18, 19, 25, 26, 27, 28.
- **Address width:** 7-bit + R/W bit (I2C), 7-bit + R/W (SPI).
- **Total Registers:** High count (hundreds) due to coefficients.

## Interfaces Summary
- **Control:** I2C (0x50, 0x51, 0x52, 0x53 7-bit addr), SPI.
- **Audio:** Primary ASI (TDM/I2S/LJ), Secondary ASI.
- **Mic:** Analog (2ch), Digital PDM (4ch).
- **GPIO:** 4 multifunctional pins (GPIO1, GPIO2, GPO1, GPI1).

## Unique Features
- **Power Tune Mode:** Ultra-low power configuration (8mW).
- **Diagnostics:** Internal SAR ADC monitors Temp, VDD, MicBias load, Output shorts.
- **Hybrid Recording:** Can mix Analog and Digital Pics.
- **Protection:** Brownout, Thermal Foldback, Distortion Limiter.
- **DSP:** Extensive filtering (12 Biquads/ch), AGC, DRC, Beep Gen.
- **SASI:** Secondary Audio Interface allows complex routing/loopback.

## Differences from TAC5212
Based on the Comparison Table (Section 4):
- **ADC Channels:** TAC5112 has 2 (vs 2 in 5212 - wait, table says 5212 has 2 ADC ch, but Dynamic Range is different).
- **ADC Dynamic Range:** TAC5112 = 105dB, TAC5212 = 119dB (This is the MAIN difference).
- **DAC Dynamic Range:** TAC5112 = 114dB, TAC5212 = 120dB.
- **DAC Channels:** TAC5112 = 4, TAC5212 = 4.
- **Mic Bias:** Both have Programmable.
- **Compatibility:** Pin-to-pin, register compatible.
- **Summary:** TAC5112 is the "value" or "lower power/performance" version of the TAC5212 architecture. The register map is likely identical, just with slightly different performance specs.

## ICED v0.2.0 Gaps
- **DSP Coefficients:** The complex coefficient pages (Biquads, Mixers, AGC/DRC) need a structured way to be represented in ICED if they are to be fully validated. Currently, ICED focuses on configuration registers.
- **Sequences:** The specific power-up sequence with "Wait 2ms" needs to be capturable in `sequences`.
- **Conditional Features:** Features like "Wide Bandwidth" depend on "40kOhm Impedance" setting - good test case for `when` logic.
