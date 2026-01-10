# IC Classification Taxonomy

This document defines the standardized `category` and `sub_category` values for ICED device files.
These values are derived from datasheet information and used to programmatically determine
which GUI/CLI components are applicable.

---

## Categories

Categories represent the primary function of the IC.

| Category | Description | Signal Domain |
|----------|-------------|---------------|
| `AUDIO_CODEC` | Combined ADC + DAC for audio | 20Hz - 20kHz |
| `AUDIO_ADC` | Audio analog-to-digital converter | 20Hz - 20kHz |
| `AUDIO_DAC` | Audio digital-to-analog converter | 20Hz - 20kHz |
| `DATA_CONVERTER_ADC` | High-speed/precision ADC (non-audio) | DC - GHz |
| `DATA_CONVERTER_DAC` | High-speed/precision DAC (non-audio) | DC - GHz |
| `MOTOR_DRIVER` | Motor controller/driver | DC - 100kHz |
| `POWER_MANAGEMENT` | Voltage regulators, PMICs | DC |
| `CLOCK_TIMING` | PLLs, clock generators, jitter cleaners | MHz - GHz |
| `SENSOR` | Accelerometers, gyros, temp, pressure | Varies |
| `RF_TRANSCEIVER` | Radio frequency transceivers | MHz - GHz |
| `AMPLIFIER` | Op-amps, instrumentation amps | DC - MHz |
| `INTERFACE` | Protocol bridges, level shifters | Digital |

---

## Sub-Categories

Sub-categories provide more specific classification within a category.

### AUDIO_CODEC
| Sub-Category | Description |
|--------------|-------------|
| `STEREO` | 2-channel (L/R) |
| `MULTICHANNEL` | 4+ channels |
| `MONO` | Single channel |

### AUDIO_ADC
| Sub-Category | Description |
|--------------|-------------|
| `STEREO` | 2-channel |
| `MULTICHANNEL` | 4+ channels |
| `MONO` | Single channel |
| `PDM` | PDM microphone interface |

### AUDIO_DAC
| Sub-Category | Description |
|--------------|-------------|
| `STEREO` | 2-channel |
| `MULTICHANNEL` | 4+ channels |
| `MONO` | Single channel |
| `HEADPHONE` | Integrated headphone amp |

### DATA_CONVERTER_ADC
| Sub-Category | Description |
|--------------|-------------|
| `HIGH_SPEED` | GSPS rates, RF sampling |
| `PRECISION` | High resolution (>16-bit), low speed |
| `SAR` | Successive approximation |
| `DELTA_SIGMA` | Delta-sigma modulator |
| `PIPELINE` | Pipeline architecture |

### DATA_CONVERTER_DAC
| Sub-Category | Description |
|--------------|-------------|
| `HIGH_SPEED` | GSPS rates, RF synthesis |
| `PRECISION` | High resolution, DC-accurate |
| `CURRENT_OUTPUT` | Current-steering |
| `VOLTAGE_OUTPUT` | Voltage output |

### MOTOR_DRIVER
| Sub-Category | Description |
|--------------|-------------|
| `BLDC_FOC` | Brushless DC with field-oriented control |
| `BLDC_TRAPEZOIDAL` | Brushless DC with trapezoidal control |
| `STEPPER` | Stepper motor driver |
| `BRUSHED_DC` | Brushed DC motor driver |
| `GATE_DRIVER` | External FET gate driver only |

### POWER_MANAGEMENT
| Sub-Category | Description |
|--------------|-------------|
| `BUCK` | Step-down switching regulator |
| `BOOST` | Step-up switching regulator |
| `LDO` | Low dropout linear regulator |
| `PMIC` | Power management IC (multiple rails) |
| `HOT_SWAP` | Hot-swap controller |
| `BATTERY_CHARGER` | Battery charging IC |

### CLOCK_TIMING
| Sub-Category | Description |
|--------------|-------------|
| `PLL` | Phase-locked loop |
| `CLOCK_GENERATOR` | Multi-output clock synthesizer |
| `JITTER_CLEANER` | Clock jitter attenuator |
| `CLOCK_BUFFER` | Clock distribution/fanout |

### SENSOR
| Sub-Category | Description |
|--------------|-------------|
| `ACCELEROMETER` | Linear acceleration |
| `GYROSCOPE` | Angular rate |
| `IMU` | Combined accel + gyro |
| `TEMPERATURE` | Temperature sensor |
| `PRESSURE` | Pressure/altitude sensor |
| `HUMIDITY` | Humidity sensor |
| `MAGNETIC` | Magnetic field sensor |
| `PROXIMITY` | Proximity/gesture sensor |

### RF_TRANSCEIVER
| Sub-Category | Description |
|--------------|-------------|
| `SDR` | Software-defined radio |
| `WIFI` | 802.11 WiFi |
| `BLUETOOTH` | Bluetooth/BLE |
| `LORA` | LoRa/LoRaWAN |
| `CELLULAR` | Cellular modem |
| `SUB_GHZ` | Sub-GHz ISM band |

### AMPLIFIER
| Sub-Category | Description |
|--------------|-------------|
| `OPERATIONAL` | General purpose op-amp |
| `INSTRUMENTATION` | Instrumentation amplifier |
| `PROGRAMMABLE_GAIN` | PGA |
| `CURRENT_SENSE` | Current sense amplifier |
| `AUDIO` | Audio power amplifier |

### INTERFACE
| Sub-Category | Description |
|--------------|-------------|
| `USB` | USB hub/controller |
| `ETHERNET` | Ethernet PHY/switch |
| `CAN` | CAN transceiver |
| `RS485` | RS-485 transceiver |
| `LVDS` | LVDS driver/receiver |
| `LEVEL_SHIFTER` | Voltage level translator |

---

## Functional Block Types

The `functional_blocks` array in ICED files contains blocks with a `block_type` field.
These types indicate specific functionality that may require specialized GUI components.

### Audio-Related Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `ADC` | Analog-to-digital converter | - |
| `DAC` | Digital-to-analog converter | - |
| `BIQUAD_FILTER` | Programmable biquad filter | `BiquadEditor` |
| `MIXER` | Audio signal mixer | `SignalChain` |
| `VOLUME_CONTROL` | Digital volume/gain | `VolumeControl` |
| `AGC` | Automatic gain control | `AgcConfig` |
| `DRC` | Dynamic range compression | `DrcConfig` |
| `HPF` | High-pass filter | - |
| `EQ` | Multi-band equalizer | `EqEditor` |

### High-Speed Data Converter Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `JESD204B` | JESD204B interface | `JesdStatus` |
| `JESD204C` | JESD204C interface | `JesdStatus` |
| `NCO` | Numerically controlled oscillator | `NcoControl` |
| `INTERPOLATION` | Interpolation filter | `InterpolationConfig` |
| `DECIMATION` | Decimation filter | `DecimationConfig` |
| `DDC` | Digital down-converter | `DdcConfig` |
| `DUC` | Digital up-converter | `DucConfig` |

### Motor Control Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `GATE_DRIVER` | FET gate driver | - |
| `FOC_CONTROLLER` | Field-oriented control | `FocConfig` |
| `PI_CONTROLLER` | PI control loop | `PiTuner` |
| `PWM_GENERATOR` | PWM output | `PwmConfig` |
| `CURRENT_SENSE` | Current measurement | `CurrentMonitor` |
| `SPEED_ESTIMATOR` | Speed/position estimation | `SpeedGauge` |
| `FAULT_PROTECTION` | Fault detection/handling | `FaultDashboard` |
| `MPET` | Motor parameter extraction | `MpetWizard` |

### Power Management Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `VOLTAGE_REGULATOR` | Voltage output rail | `VoltageRail` |
| `CURRENT_LIMIT` | Current limiting | - |
| `SOFT_START` | Soft-start control | - |
| `POWER_SEQUENCER` | Multi-rail sequencing | `SequenceConfig` |
| `THERMAL_MONITOR` | Temperature monitoring | `ThermalView` |

### Clock/Timing Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `PLL` | Phase-locked loop | `PllConfig` |
| `VCO` | Voltage-controlled oscillator | - |
| `DIVIDER` | Clock divider | - |
| `CLOCK_OUTPUT` | Clock output buffer | `ClockTree` |
| `PHASE_DETECTOR` | Phase/frequency detector | - |

### Sensor Block Types
| Block Type | Description | GUI Component |
|------------|-------------|---------------|
| `AXIS_SENSOR` | Single axis measurement | `AxisView` |
| `MULTI_AXIS` | Multi-axis (XYZ) | `AxisView` |
| `CALIBRATION` | Calibration storage | `CalibrationWizard` |
| `FIFO` | Sample FIFO buffer | - |
| `THRESHOLD` | Threshold detection | `ThresholdConfig` |

---

## Component Resolution Rules

The GUI/CLI determines which components to show based on:

1. **Category Match** - Primary filter
2. **Sub-Category Match** - Refinement
3. **Functional Blocks Present** - Specific features

### Example Resolution Logic

```
if category == "AUDIO_CODEC" || category == "AUDIO_ADC" || category == "AUDIO_DAC":
    show: RegisterEditor, PinViewer, EventLog (generic)
    
    if has_block("VOLUME_CONTROL"):
        show: VolumeControl
    if has_block("BIQUAD_FILTER"):
        show: BiquadEditor
    if has_block("MIXER"):
        show: SignalChain
    if has_block("AGC"):
        show: AgcConfig

if category == "DATA_CONVERTER_DAC" && sub_category == "HIGH_SPEED":
    show: RegisterEditor, PinViewer, EventLog (generic)
    
    if has_block("JESD204B") || has_block("JESD204C"):
        show: JesdStatus
    if has_block("NCO"):
        show: NcoControl
    if has_block("INTERPOLATION"):
        show: InterpolationConfig

if category == "MOTOR_DRIVER":
    show: RegisterEditor, PinViewer, EventLog (generic)
    
    show: QuickSpin (always for motor drivers)
    if has_block("PI_CONTROLLER"):
        show: PiTuner
    if has_block("SPEED_ESTIMATOR"):
        show: SpeedGauge
    if has_block("FAULT_PROTECTION"):
        show: FaultDashboard
    if has_block("MPET"):
        show: MpetWizard
```

---

## Current ICs Classification

| IC | Category | Sub-Category | Key Blocks |
|----|----------|--------------|------------|
| TAC5212 | `AUDIO_CODEC` | `STEREO` | `ADC`, `DAC`, `BIQUAD_FILTER`, `MIXER`, `VOLUME_CONTROL`, `AGC` |
| TAC5112 | `AUDIO_ADC` | `STEREO` | `ADC`, `BIQUAD_FILTER`, `MIXER`, `VOLUME_CONTROL`, `AGC` |
| AD9152 | `DATA_CONVERTER_DAC` | `HIGH_SPEED` | `DAC`, `JESD204B`, `NCO`, `INTERPOLATION` |
| MCF8329A | `MOTOR_DRIVER` | `BLDC_FOC` | `GATE_DRIVER`, `FOC_CONTROLLER`, `PI_CONTROLLER`, `SPEED_ESTIMATOR`, `FAULT_PROTECTION`, `MPET` |

---

## Adding New ICs

When adding a new IC:

1. Identify the **category** from the datasheet front page (primary function)
2. Identify the **sub_category** from specific features
3. List **functional_blocks** from the block diagram
4. The component resolver will automatically select appropriate GUI components
