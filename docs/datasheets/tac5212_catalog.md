# TAC5212 Datasheet Catalog

## Summary
- **Part**: TAC5212
- **Manufacturer**: Texas Instruments
- **Category**: Audio Codec
- **Lines analyzed**: 9015
- **Sections found**: 12

## Section Inventory
| Section | Lines | Category | Tables | Key Content |
|---------|-------|----------|--------|-------------|
| 1 Features | 5-54 | Device ID | - | 119dB ADC, 120dB DAC, 4 Record Ch, 2/4 Playback Ch |
| 2 Applications | 55-63 | Application | - | LMR, IP Camera, Conf Systems, Smart Speakers |
| 3 Description | 64-82 | Device ID | - | VQFN-24, 4x4mm, Differential/Single-ended support |
| 4 Device Comparison | 113-126 | Device ID | 4-1 | TAC5212 vs TAC5112/5211/5111/5242/5142 |
| 5 Pin Configuration | 128-185 | Pinout | 5-1 | 24 Pins: VSS, DREG, BCLK, FSYNC, DOUT, DIN, IOVDD, SCL, SDA, GPIO1/2, GPO1, GPI1, ADDR, MICBIAS, IN1/2 P/M, OUT1/2 P/M, AVDD, VREF, Thermal Pad |
| 6 Specifications | 189-792 | Specs | 6-1 to 6-15 | Abs Max, ESD, Rec. Op, Thermal, Electrical (ADC/DAC/IO/Power), Timing (I2C/SPI/TDM/PDM), Typical Characteristics Graphs |
| 7 Detailed Description | 793-2903 | Functional | 7-1 to 7-72 | Overview, Block Diagram, Feature Desc (ADC/DAC Signal Chains, Clocking, PLL), Device Functional Modes (Sleep/Active), Programming (I2C/SPI) |
| 8 Register Maps | 2905-8800 | Register Map | 8-1 to 8-216 | Page 0, 1, 3 (Config); Page 10, 11, 15, 16, 17 (Coefficients). Book 0 only. |
| 9 Application Info | 8801-8815 | Application | - | Layout Guidelines, Typical Application (Schematic missing in text but described) |
| 10 Device Support | 8816-8869 | Support | - | Docs, Tools, Community |
| 11 Revision History | 8870-8877 | History | - | Rev * to Rev A (Jan 2025) |
| 12 Mechanical/Packaging | 8878-9016 | Package | - | Orderable PNs, Package Drawings (RGE) |

## Information by Category

### 1. Device Identification
- **Part Number**: TAC5212
- **Manufacturer**: Texas Instruments
- **Description**: High-performance stereo audio codec with 119dB dynamic range ADC and 120dB dynamic range DAC.
- **Family**: TAC5x1x / TAC5x4x (Scalable family).
- **Variants**: TAC5112 (Lower dynamic range), TAC5211 (1ch ADC), TAC5242 (Quad DAC?).

### 2. Package & Pinout
- **Package**: VQFN (24-pin), 4mm x 4mm, 0.5mm pitch.
- **Pins**:
  - **Power**: AVDD (Analog 1.8/3.3V), IOVDD (IO 1.2/1.8/3.3V), DREG (Digital Core 1.55V out), VSS (Ground).
  - **Analog Input**: IN1P, IN1M, IN2P, IN2M (Differential/Single-ended).
  - **Analog Output**: OUT1P, OUT1M, OUT2P, OUT2M (Differential/Pseudo-diff/Single-ended).
  - **Control**: SCL/SCLK, SDA/PICO, ADDR (I2C Addr select).
  - **Digital Audio**: BCLK, FSYNC, DOUT, DIN.
  - **GPIO/Multifunction**: GPIO1 (Daisy/PDMCLK/IRQ), GPIO2, GPO1 (POCI), GPI1 (CSZ).
  - **Other**: MICBIAS, VREF.

### 3. Absolute Maximum Ratings
- **AVDD**: -0.3V to 3.9V
- **IOVDD**: -0.3V to 3.9V
- **Analog Input**: -0.3V to 5.656V
- **Digital Input**: -0.3V to IOVDD + 0.3V
- **Junction Temp**: -40°C to 150°C
- **Storage Temp**: -65°C to 150°C

### 4. Recommended Operating Conditions
- **AVDD**: 3.0V-3.6V (3.3V mode) or 1.65V-1.95V (1.8V mode).
- **IOVDD**: 3.0V-3.6V, 1.65V-1.95V, or 1.08V-1.32V.
- **Temperature**: -40°C to 125°C (Ambient).
- **Clock**: GPIO/GPI CCLK up to 36.864 MHz.

### 5. Electrical Characteristics
- **ADC SNR**: 119dB (Diff, AC-coupled), 122dB (Channel Summing).
- **ADC THD+N**: -98dB.
- **DAC SNR**: 120dB (Line-out Diff), 118dB (HP Diff).
- **DAC THD+N**: -104dB.
- **Power Consumption**: 
  - Sleep: 9µA (AVDD) + 1µA (IOVDD).
  - Record (2ch): 8mW (1.8V).
  - Playback (2ch): 11mW (1.8V).

### 6. Timing Specifications
- **I2C**: Standard (100kHz), Fast (400kHz), Fast+ (1MHz).
- **SPI**: Clock period min 40ns (~25MHz).
- **TDM/I2S/LJ**: BCLK period min 40ns (~25MHz).
- **PDM**: Clock 0.768MHz - 6.144MHz.

### 7. Typical Characteristics
- Graphs provided for SNR, THD+N vs Frequency/Input Level. (Figures 6-5 to 6-14+).

### 8. Functional Description
- **ADC Chain**: PGA -> ADC -> Decimation -> Mixer -> HPF -> Biquad -> Volume -> AGC -> Output.
- **DAC Chain**: Input -> Interpolation -> Mixer -> HPF -> Biquad -> Volume -> DAC -> Output.
- **Special Features**: 
  - Voice Activity Detection (VAD).
  - Ultrasonic Activity Detection (UAD).
  - Programmable Microphone Bias (up to 3V).
  - PLL for flexible clocking.
  - "Power Tune Mode" for low power.

### 9. Interfaces
- **Control**: 
  - I2C (Target, addr 0x50-0x53 based on ADDR pin).
  - SPI (Target, 4-wire: SCLK, CSZ, PICO, POCI).
- **Audio (ASI)**: 
  - Primary & Secondary ASI.
  - Formats: TDM, I2S, Left-Justified.
  - Word Length: 16, 20, 24, 32 bits.
  - Sample Rates: 4kHz to 768kHz.
- **PDM**: Digital Microphone inputs (up to 4 ch) and PDM Clock output.

### 10. Register Map
- **Address Width**: 8-bit.
- **Data Width**: 8-bit.
- **Scheme**: Paged (Page 0, 1, 3 for Config; Page 10-17 for Coefficients).
- **Page Selection**: Register 0 of any page = `PAGE_CFG`.
- **Key Registers**:
  - `PAGE_CFG` (0x00)
  - `SW_RESET` (0x01)
  - `DEV_MISC_CFG` (0x02): Sleep Control.
  - `CH_EN` (0x76): Channel Enable.
  - `PWR_CFG` (0x78): Power Up.
  - `PWR_TUNE_CFG0/1` (0x4E/0x4F): Power Tune.

### 11. Initialization & Sequences
- **Power Up Sequence**:
  1. Apply Power (AVDD, IOVDD).
  2. Wait for stable supplies.
  3. Exit Sleep: Write `0x01` to `SLEEP_ENZ` (P0_R2_D[0]).
  4. Wait 2ms (internal wake-up).
  5. Wait 10ms (before coeff/channel config).
  6. Configure Device (Clocks, Interfaces, GPIOs).
  7. Configure Coefficients (Biquads, Mixers) *must be done before channel power up*.
  8. Enable Channels: Write to `CH_EN` (P0_R118).
  9. Power Up: Write to `PWR_CFG` (P0_R120).
- **Software Reset**: Write `0x01` to `SW_RESET` (P0_R1).

### 12. Application Information
- **Layout**: Ground planes essential. Thermal pad must be soldered to VSS.
- **Decoupling**: Caps close to device.
- **MICBIAS/VREF**: External capacitors required.

### 13. Ordering Information
- **Part Number**: TAC5212IRGER
- **Package**: VQFN-24 (RGE)
- **Temp Grade**: -40 to 125°C (Automotive Q1 version exists: TAC5212-Q1).

## Specifications Extracted
- **Supply AVDD**: 1.8V (1.65-1.95V) or 3.3V (3.0-3.6V).
- **Supply IOVDD**: 1.2V, 1.8V, 3.3V (Ranges: 1.08-1.32, 1.65-1.95, 3.0-3.6).
- **Analog Input Max**: 5.6V (Line-in).
- **ADC Full Scale**: 2 Vrms (Diff), 1 Vrms (SE).
- **DAC Full Scale**: 2 Vrms (Diff), 1 Vrms (SE).
- **ADC SNR**: 119 dB.
- **DAC SNR**: 120 dB.

## Register Map Summary
- **Address scheme**: Paged (8-bit Register Address, 8-bit Page Address).
- **Pages**: 
  - Page 0: Device Configuration (Clocks, IO, Power, Volume).
  - Page 1: Configuration (Interrupts, processing).
  - Page 3: Configuration.
  - Page 10: ADC Coefficients (Mixer, IIR).
  - Page 11: ADC Coefficients (Volume, Fine Gain).
  - Page 15: DAC Coefficients (Biquads 1-6).
  - Page 16: DAC Coefficients (Biquads 7-12).
  - Page 17: DAC Coefficients (Mixer, IIR).
- **Total registers**: High count due to coefficients.
- **Address width**: 8-bit.

## Interfaces Summary
- **I2C**: Target, 4 addresses (0xA0, 0xA2, 0xA4, 0xA6).
- **SPI**: Target, 4-wire (SCLK, CSZ, PICO, POCI).
- **ASI**: TDM/I2S/LJ (Primary & Secondary).
- **PDM**: 2 Data pins (DIN1, DIN2) for 4 channels, 1 Clock output.

## Unique Features
- **Power Tune Mode**: Specific register sequence (0xD4 -> 0x96) to trade performance for power.
- **Multifunction GPIOs**: Highly configurable pin muxing (Table 7-70).
- **Activity Detection**: Low power VAD and UAD modes.
- **Programmable Coefficients**: Extensive DSP (Biquads, IIR, Mixers) with 32-bit coefficients.

## ICED v0.2.0 Gaps
- **Paged Register Map**: ICED needs robust support for paged register maps (Page Select Register definition).
- **Coefficients**: Handling of 32-bit coefficients split across 4 x 8-bit registers (Endianness, atomic writes?).
- **Sequences**: Need to capture the specific initialization wait times (2ms, 10ms) and ordering (Coeffs before Power Up).
- **Conditionals**: `parameters` + `when` needed for Power Tune Mode configurations.
- **Pin Muxing**: Complex GPIO configuration might need a specific schema or just registers.
