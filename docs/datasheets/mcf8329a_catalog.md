# MCF8329A Datasheet Catalog

## Summary
- Part: MCF8329A
- Manufacturer: Texas Instruments
- Category: Sensorless BLDC Motor Driver (FOC)
- Lines analyzed: 4968
- Sections found: 12 (plus sub-sections)

## Section Inventory
| Section | Lines | Category | Tables | Key Content |
|---------|-------|----------|--------|-------------|
| 1 Features | 15-53 | Identification | - | Key features: Sensorless FOC, EEPROM, 4.5-60V, 1A/2A gate driver |
| 2 Applications | 54-61 | Application | - | Target uses: Vacuums, Pumps, Fans |
| 3 Description | 62-78 | Identification | Device Info | Description, Device variant table (MCF8329A1IREER) |
| 4 Revision History | 106-113 | Meta | Rev History | Revision notes |
| 5 Pin Configuration | 120-185 | Pinout | 5-1 | Pinout diagram (VQFN 36), Pin function descriptions |
| 6 Specifications | 190-339+ | Specifications | - | Abs Max, Recommended Operating, Electrical Characteristics |
| 6.1 Abs Max Ratings | 192-230 | Specifications | Abs Max | PVDD 65V, GHx 80V, Temp -40 to 125°C |
| 6.2 ESD Ratings | 231-248 | Specifications | ESD | HBM ±2000V, CDM ±750V |
| 6.3 Rec Operating | 250-275 | Specifications | Operating | PVDD 4.5-60V, PWM 0-75kHz |
| 6.4 Thermal Info | 276-291 | Specifications | Thermal | RθJA 37.7 °C/W |
| 6.5 Electrical Char | 293-339+ | Specifications | Electrical | Supply currents, Regulator voltages, Gate driver levels/RDS(on) |
| 7 Detailed Desc | 99-105+ | Functional | - | Block diagram, Feature descriptions |
| 7.3 Feature Desc | 102+ | Functional | - | Motor control algo details (FOC, Startup, Protection) |
| 7.4 Functional Modes | 2151-2201 | Functional | - | Sleep, Standby, Active modes |
| 7.5 External Interface | 2201-2256 | Interfaces | - | DRVOFF, DACOUT, Oscillator |
| 7.6 EEPROM/I2C | 2257-2485 | Interfaces | 7-8 to 7-13 | I2C protocol (24-bit control word), EEPROM access sequence |
| 7.7 EEPROM Map | 2489-4013+ | Registers | 7-14 to 7-25+ | Configuration registers (Shadow RAM backed by EEPROM) |
| 7.8 RAM Map | 87 (Ref) | Registers | 7-80 to 7-102 | Volatile status/telemetry registers (Read-only) |
| 8 Application Info | 4378-4620 | Application | 8-1 to 8-4 | Default values, Design procedure, Schematic |
| 9 Power Supply | 4668-4693 | Application | - | Bulk capacitance, layout |
| 10 Layout | 4695-4730 | Application | - | Layout guidelines, Thermal considerations |
| 11 Support | 4747-4783 | Meta | - | Documentation links |
| 12 Mech/Packaging | 4784-end | Package | - | Package drawings (WQFN) |

## Information by Category

### 1. Device Identification
- **Part Number:** MCF8329A
- **Manufacturer:** Texas Instruments
- **Description:** Sensorless Field Oriented Control (FOC) Three-phase BLDC Gate Driver
- **Family:** MCF8329x
- **Package:** 36-pin VQFN (5.00 mm x 4.00 mm)

### 2. Package & Pinout
- **Package Type:** VQFN (36)
- **Pin Count:** 36 (+ Thermal Pad)
- **Key Pins:**
  - **Power:** PVDD (4.5-60V), GVDD (Gate Supply), AVDD (3.3V LDO), DVDD (1.5V LDO), VREG (LDO Input)
  - **Gate Drive:** GHx/SHx (High Side), GLx/LSS (Low Side)
  - **Control:** SDA, SCL, SPEED/WAKE, BRAKE, DRVOFF, DIR, GCTRL
  - **Feedback:** nFAULT, FG, DACOUT/SOx/SPEED_ANA, SN/SP (Current Sense)

### 3. Absolute Maximum Ratings
- **Supply Voltage (PVDD):** -0.3V to 65V
- **Bootstrap (BSTx):** -0.3V to 80V
- **High-Side Gate (GHx):** -8V to 80V
- **Junction Temperature:** -40°C to 150°C
- **Storage Temperature:** -65°C to 150°C

### 4. Recommended Operating Conditions
- **Supply Voltage (PVDD):** 4.5V to 60V
- **PWM Frequency:** 0 to 75 kHz
- **Operating Ambient Temp:** -40°C to 125°C
- **VREG Voltage:** 2.2V to 5.5V

### 5. Electrical Characteristics
- **Sleep Current:** 3-6 µA (typ)
- **Gate Driver Current:** 1A/2A (peak source/sink implied)
  - RDS(ON) Pull-up (HS/LS): 4.5 Ω (typ)
  - RDS(ON) Pull-down (HS/LS): 1.1 Ω (typ)
- **LDO Outputs:**
  - AVDD: 3.3V
  - DVDD: 1.55V
  - GVDD: 11.5V - 13V (depending on PVDD)

### 6. Timing Specifications
- **I2C:** Standard timing (implied by 100kHz/400kHz support, though explicit timing table was not in extracted text, protocol details are present).
- **EEPROM Write Time:** 300 ms
- **EEPROM Read Time:** 100 ms
- **Dead Time:** Configurable (via registers).

### 7. Functional Description
- **Core Algorithm:** Sensorless FOC with single shunt current sensing.
- **Startup Methods:** Align, Double Align, IPD (Initial Position Detection), Slow First Cycle.
- **Control Modes:** Speed, Power, Current, Voltage.
- **Protection:**
  - Over-current (VDS monitoring)
  - Motor Lock (Abnormal Speed, Abnormal BEMF, No Motor)
  - Thermal Shutdown
  - Phase Loss (MPET)

### 9. Interfaces
- **Control:**
  - **I2C:** Primary config and control.
  - **Hardware:** SPEED/WAKE (Analog/PWM/Freq), DIR, BRAKE, DRVOFF.
- **Data/Feedback:**
  - **DACOUT:** Digital variables converted to analog voltage for debug.
  - **FG:** Speed feedback pulse.
  - **nFAULT:** Fault indication.

### 10. Register Map
- **Architecture:** Dual Memory (Shadow RAM + EEPROM).
- **Addressing:** 24-bit Control Word (Section + Page + Address).
  - **Section 0, Page 0:**
    - 0x80 - 0xAE: Configuration (Shadow RAM, can be burned to EEPROM).
  - **Section 0, Page 0 (Offset?):**
    - 0x4CC - 0x774: Status/Telemetry (RAM only, Read-only).
- **Special Registers:**
  - 0xEA: Command register for EEPROM Read/Write operations.

### 11. Initialization & Sequences
- **Power Up:** Internal regulators start -> Load EEPROM to Shadow RAM.
- **EEPROM Write Sequence:**
  1. Write to Shadow Registers (0x80 - 0xAE).
  2. Write 0x8A500000 to Register 0xEA.
  3. Wait 300ms.
- **EEPROM Read Sequence:**
  1. Write 0x40000000 to Register 0xEA.
  2. Wait 100ms.
  3. Read Shadow Registers.

## Specifications Extracted
- **Gate Driver:**
  - Pull-up Resistance: 4.5 Ω
  - Pull-down Resistance: 1.1 Ω
  - Source/Sink Current: Not explicitly tabulated as a single spec line in the text read, but features mention 1A/2A.
- **Protection Thresholds (Programmable):**
  - **Over-Current:** Configurable VDS thresholds.
  - **Lock Detection:** Configurable retries and thresholds.
- **Motor Control:**
  - **PWM Frequency:** Configurable (e.g., 20kHz, 25kHz... up to 75kHz).
  - **Dead Time:** Configurable via `PERI_CONFIG1`.

## Memory Map Analysis
- **Dual Architecture:** The device operates from "Shadow Registers" (Volatile RAM) which are loaded from EEPROM at power-up.
- **EEPROM Range:** Technically internal, but mapped to Shadow Registers 0x80-0xAE for read/write.
- **Persistence:** Changes to Shadow Registers are immediate for runtime behavior but lost on power cycle unless the "EEPROM Write" sequence is executed.
- **Access Control:** EEPROM writes allowed only when motor is NOT spinning.

## Register Map Summary
- **Address Scheme:** Non-standard. Uses a 24-bit "Control Word" in I2C which splits into:
  - Memory Section (4 bits)
  - Memory Page (4 bits)
  - Memory Address (12 bits)
- **Effective Addressing:** The datasheet lists offsets (e.g., 0x80, 0x4CC). These likely correspond to the 12-bit "Memory Address" field with Section/Page set to 0.
- **Config Registers (EEPROM-backed):** 0x0080 to 0x00AE (2-byte steps, 32-bit registers).
- **Status Registers (RAM-only):** 0x04CC to 0x0774 (sparse).

## Interfaces Summary
- **I2C:** Target (0x60). Supports CRC. complex addressing.
- **Analog/PWM Input:** SPEED/WAKE pin supports multiple modes.
- **Gate Drive:** 3x High-side, 3x Low-side.
- **Current Sense:** Single shunt (SN/SP pins).

## Motor Control Algorithm
- **Type:** FOC (Field Oriented Control).
- **Configuration:** High degree of tunability via registers:
  - Loop Gains (Kp, Ki) for Speed and Current loops.
  - Startup parameters (Align time, Current ramp).
  - Motor constants (Resistance, Inductance, BEMF constant).
  - Profiles (Speed vs Duty curves).

## Protection Features
- **Hardware:**
  - **VDS OCP:** Monitors voltage across MOSFETs.
  - **UVLO:** Undervoltage lockout on PVDD, GVDD, etc.
  - **OTSD:** Overtemperature shutdown.
- **Algorithm:**
  - **Stall Detect:** Abnormal speed, No motor.
  - **Phase Loss:** MPET faults.

## Unique Features
- **"Code-Free":** It's a fixed-function hardware controller, but highly configurable like a microcontroller.
- **Shadow RAM/EEPROM Mechanism:** Explicit commands to save/load config.
- **Algorithm State Machine:** The device has complex internal states (ISD, IPD, Align, Run) visible via status registers.
- **Direct Control Pins:** DRVOFF and BRAKE provide safety overrides independent of the digital core/I2C.

## ICED v0.2.0 Gaps
1.  **Dual Memory Modeling:** ICED currently assumes a flat register map. This device needs a way to represent "Shadow RAM" that defaults to "EEPROM Value" and has a specific "Save" command.
2.  **Complex I2C Addressing:** The `register_map` schema needs to support the "Control Word" structure (Section/Page/Addr) or allow a custom driver implementation to handle the address composition.
3.  **Command Registers:** Register 0xEA acts as a command interface (Write 0x8A5... to save), not a value storage. ICED needs a concept of "Command" or "Action" registers.
4.  **Parameter Transformation:** Registers store "Raw" values (e.g., `SPEED_REF / 227`). ICED needs a transformation layer to map these to physical units (Hz, Amps) using other register values (like `MAX_SPEED`).
5.  **Sequences:** The EEPROM programming sequence (Write Config -> Write Cmd -> Wait) is a specific workflow that needs to be captured in `sequences`.
