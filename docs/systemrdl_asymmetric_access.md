# SystemRDL Asymmetric Register Access Mechanisms

## Overview

SystemRDL (System Register Description Language) provides comprehensive mechanisms for modeling asymmetric register access patterns where read and write operations may have different behaviors, permissions, or side effects.

## 1. Field Access Types (sw Property)

The `sw` (software access) property defines what software can do with a field:

| Access Type | Value | Description |
|-------------|-------|-------------|
| **na** | 1 | Not Accessible - field cannot be read or written by software |
| **rw** | 2 | Read-Write - software can both read and write the field |
| **r** | 3 | Read-Only - software can only read the field |
| **w** | 4 | Write-Only - software can only write the field |
| **rw1** | 5 | Read-Write Once - can be written only once after reset |
| **w1** | 6 | Write-Once - can be written only once after reset |

### Usage Examples:
```systemrdl
// Standard read-write field
field status_flags {
    sw = rw;
};

// Write-only command field
field command_reg {
    sw = w;
    desc = "Write command to trigger action";
};

// Read-only status field  
field interrupt_status {
    sw = r;
    desc = "Read to clear interrupt status";
};
```

## 2. OnRead Actions (onread Property)

The `onread` property specifies side effects when software reads a field:

| OnRead Type | Value | Description |
|-------------|-------|-------------|
| **rclr** | 1 | Clear on Read - field is cleared after being read |
| **rset** | 2 | Set on Read - field is set after being read |
| **ruser** | 3 | User-defined - custom read side-effect |

### Alias Properties:
- `rclr` - boolean alias for `onread = rclr`
- `rset` - boolean alias for `onread = rset`

### Usage Examples:
```systemrdl
// Clear-on-read status flag
field interrupt_flag {
    sw = r;
    onread = rclr;
    desc = "Interrupt flag, cleared when read";
};

// Set-on-read trigger
field trigger_event {
    sw = r; 
    onread = rset;
    desc = "Event triggered when read";
};
```

## 3. OnWrite Actions (onwrite Property)

The `onwrite` property specifies side effects when software writes to a field:

| OnWrite Type | Value | Description |
|--------------|-------|-------------|
| **woset** | 1 | Write-One-to-Set - writing 1 sets the bit |
| **woclr** | 2 | Write-One-to-Clear - writing 1 clears the bit |
| **wot** | 3 | Write-One-to-Toggle - writing 1 toggles the bit |
| **wzs** | 4 | Write-Zero-to-Set - writing 0 sets the bit |
| **wzc** | 5 | Write-Zero-to-Clear - writing 0 clears the bit |
| **wzt** | 6 | Write-Zero-to-Toggle - writing 0 toggles the bit |
| **wclr** | 7 | Write-Clear-All - all bits cleared on any write |
| **wset** | 8 | Write-Set-All - all bits set on any write |
| **wuser** | 9 | User-defined - custom write side-effect |

### Alias Properties:
- `woclr` - boolean alias for `onwrite = woclr`
- `woset` - boolean alias for `onwrite = woset`

### Usage Examples:
```systemrdl
// Write-one-to-clear flag
field clearable_flag {
    sw = rw;
    onwrite = woclr;
    desc = "Flag cleared by writing 1";
};

// Software interrupt clear
field interrupt_clear {
    sw = w;
    onwrite = woclr;
    desc = "Write 1 to clear interrupt";
};
```

## 4. Asymmetric Access Pattern Modeling

### Status/Command Register Pattern

Separate status (read-only) and command (write-only) registers:

```systemrdl
// Status register - read only, may have clear-on-read
reg status_reg {
    field busy {
        sw = r;
        hw = w;  // Hardware sets, software reads
        desc = "Device busy status";
    };
    
    field error {
        sw = r;
        hw = w;  // Hardware sets, software reads
        onread = rclr;  // Clear when read
        desc = "Error flag, cleared on read";
    };
    
    field data_ready {
        sw = r;
        hw = w;  // Hardware sets, software reads
        desc = "Data available flag";
    };
};

// Command register - write only
reg command_reg {
    field start {
        sw = w;
        hw = r;  // Software writes, hardware reads
        desc = "Start operation command";
    };
    
    field stop {
        sw = w;
        hw = r;  // Software writes, hardware reads
        desc = "Stop operation command";
    };
    
    field reset {
        sw = w;
        hw = r;
        onwrite = woclr;  // Self-clearing command
        desc = "Reset command, self-clearing";
    };
};
```

### Single Register with Asymmetric Fields

One register where different fields have different access patterns:

```systemrdl
reg control_status {
    // Read-only status fields
    field ready {
        bits = 1;
        sw = r;
        hw = w;
        desc = "Ready flag, hardware controlled";
    };
    
    field count {
        bits = 4;
        sw = r;
        hw = w;
        desc = "Count value, hardware updated";
    };
    
    // Write-only command fields
    field enable {
        bits = 1;
        sw = w;
        hw = r;
        desc = "Enable command";
    };
    
    field trigger {
        bits = 1;
        sw = w;
        hw = r;
        onwrite = woclr;  // Self-clearing trigger
        desc = "Trigger pulse, self-clearing";
    };
};
```

## 5. FIFO Register Modeling

FIFO registers typically need multiple fields for control and status:

```systemrdl
reg fifo_control {
    // Write data to FIFO
    field data_in {
        bits = 32;
        sw = w;
        hw = r;
        desc = "FIFO data input";
    };
    
    // FIFO size configuration
    field threshold {
        bits = 8;
        sw = rw;
        desc = "FIFO threshold for interrupts";
    };
};

reg fifo_status {
    // Read current FIFO level
    field level {
        bits = 8;
        sw = r;
        hw = w;
        desc = "Current FIFO fill level";
    };
    
    // Status flags
    field empty {
        bits = 1;
        sw = r;
        hw = w;
        desc = "FIFO empty flag";
    };
    
    field full {
        bits = 1;
        sw = r;
        hw = w;
        desc = "FIFO full flag";
    };
    
    field overflow {
        bits = 1;
        sw = r;
        hw = w;
        onread = rclr;
        desc = "Overflow flag, cleared on read";
    };
};

reg fifo_command {
    // Commands to FIFO
    field flush {
        bits = 1;
        sw = w;
        hw = r;
        onwrite = woclr;  // Self-clearing command
        desc = "Flush FIFO command";
    };
};
```

### Alternative FIFO Modeling with Counter Fields

```systemrdl
reg fifo_with_counters {
    field data {
        bits = 32;
        sw = w;
        hw = r;
        desc = "FIFO data port";
    };
    
    field count {
        bits = 10;
        sw = r;
        hw = w;
        counter;
        incr;
        desc = "FIFO item count";
    };
    
    field overflow_count {
        bits = 8;
        sw = r;
        hw = w;
        counter;
        incr;
        desc = "Overflow event counter";
    };
};
```

## 6. Software Access Signals (swacc, swmod)

SystemRDL provides signals to indicate software access activity:

### swacc Property
- Asserted when field is accessed by software (read OR write)
- Inferred output signal: `hwif_out..swacc`

### swmod Property  
- Asserted when field is modified by software:
  - Software write operation
  - Software read with clear/set side-effects
- Inferred output signal: `hwif_out..swmod`

### Extended Properties (PeakRDL-specific)

For read/write-specific signals, use extended UDPs:

```systemrdl
// Include the UDP definitions
addrmap {
    udp rd_swacc;
    udp wr_swacc;
};

reg control {
    field reg_data {
        sw = rw;
        rd_swacc = true;  // Asserted on software read
        wr_swacc = true;  // Asserted on software write
        desc = "Control register with access strobes";
    };
};
```

## 7. Hardware Access Control (hw Property)

The `hw` property defines hardware access capabilities:

| Access Type | Description |
|-------------|-------------|
| **na** | Hardware cannot access |
| **r** | Hardware can only read |
| **rw** | Hardware can read and write |
| **w** | Hardware can only write |

### Usage:
```systemrdl
// Hardware-only writable status field
field hardware_status {
    sw = r;    // Software can only read
    hw = w;    // Hardware can write
    desc = "Status updated by hardware";
};

// Hardware-readable command field  
field hardware_command {
    sw = w;    // Software can only write
    hw = r;    // Hardware can read
    desc = "Command read by hardware";
};
```

## 8. Single Pulse Fields

For one-shot pulse generation:

```systemrdl
field trigger_pulse {
    sw = w;
    hw = rw;
    singlepulse;
    desc = "One-clock-cycle pulse when written";
};
```

## 9. Precedence Control

When hardware and software may contend for field access:

```systemrdl
field shared_field {
    sw = rw;
    hw = rw;
    precedence = hw;  // Hardware takes precedence
    desc = "Hardware has precedence over software";
};

field shared_field2 {
    sw = rw;
    hw = rw; 
    precedence = sw;  // Software takes precedence
    desc = "Software has precedence over hardware";
};
```

## 10. Write Enable Control

Software write enable signals for conditional writability:

```systemrdl
reg protected_reg {
    field protected_data {
        bits = 32;
        sw = rw;
        swwe;  // Software write enable signal
        desc = "Write protected until swwe is asserted";
    };
};
```

## Summary Table

| Property | Type | Purpose |
|----------|------|---------|
| `sw` | accesstype | Software read/write permissions |
| `hw` | accesstype | Hardware read/write permissions |
| `onread` | onreadtype | Read side-effects |
| `onwrite` | onwritetype | Write side-effects |
| `swacc` | boolean | Software access strobe |
| `swmod` | boolean | Software modification strobe |
| `singlepulse` | boolean | Generate one-cycle pulse |
| `precedence` | precedencetype | HW/SW contention resolution |

## Sources

- [SystemRDL 2.0 Specification (Accellera)](https://www.accellera.org/images/downloads/standards/systemrdl/SystemRDL_2.0_Jan2018.pdf)
- [SystemRDL Compiler Documentation - Types](https://systemrdl-compiler.readthedocs.io/en/latest/api/types.html)
- [SystemRDL Compiler Documentation - Property Reference](https://systemrdl-compiler.readthedocs.io/en/stable/property_reference.html)
- [PeakRDL-regblock Documentation - Field Properties](https://peakrdl-regblock.readthedocs.io/en/latest/props/field.html)
- [PeakRDL-regblock Documentation - Read/Write-specific swacc](https://peakrdl-regblock.readthedocs.io/en/stable/udps/extended_swacc.html)
- [SystemRDL Compiler GitHub Examples](https://github.com/SystemRDL/systemrdl-compiler/blob/main/examples/accelera-generic_example.rdl)
- [DESY FPGA Firmware - SystemRDL Field Documentation](https://fpgafw.pages.desy.de/docs-pub/desyrdl/expl_regs.html)