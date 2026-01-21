# SystemRDL Asymmetric Access Research Summary

## Research Objective
Research SystemRDL mechanisms for asymmetric register access where read and write operations have different behaviors, permissions, or side effects.

## Key Findings

### 1. Complete Field Access Types (sw property)

**6 access types defined:**
- **na** (1): Not Accessible - no software access
- **rw** (2): Read-Write - full software access
- **r** (3): Read-Only - software can only read
- **w** (4): Write-Only - software can only write  
- **rw1** (5): Read-Write Once - write only once after reset
- **w1** (6): Write-Once - write only once after reset

### 2. OnRead Actions (onread property)

**3 read side-effect types:**
- **rclr**: Clear on read - field cleared after software read
- **rset**: Set on read - field set after software read
- **ruser**: User-defined custom read behavior

**Boolean aliases:** `rclr` and `rset` properties

### 3. OnWrite Actions (onwrite property)

**9 write side-effect types:**
- **woset**: Write-1-to-set
- **woclr**: Write-1-to-clear (clears flags)
- **wot**: Write-1-to-toggle
- **wzs**: Write-0-to-set
- **wzc**: Write-0-to-clear
- **wzt**: Write-0-to-toggle
- **wclr**: Write clears all bits
- **wset**: Write sets all bits
- **wuser**: User-defined custom write behavior

**Boolean aliases:** `woclr` and `woset` properties

### 4. Asymmetric Access Patterns

**Status/Command Register Pattern:**
- Separate `sw=r` (read-only) status fields from `sw=w` (write-only) command fields
- Hardware writes status (`hw=w`), reads commands (`hw=r`)
- Software reads status (`sw=r`), writes commands (`sw=w`)

**Single Register Asymmetric Fields:**
- Different fields in same register can have different `sw`/`hw` access
- Example: status bits (ro) mixed with control bits (wo) in one address

### 5. FIFO Register Modeling

**Multiple register approach:**
- `fifo_data` register: write-only data input (`sw=w`)
- `fifo_status` register: read-only flags (`sw=r`) with `onread=rclr` for overflow
- `fifo_command` register: self-clearing commands (`onwrite=woclr`)

**Counter fields:**
- Use `counter` property with `incr`/`decr` for FIFO level tracking
- Hardware controls counter increment/decrement

### 6. Software Access Signals

- **swacc**: Asserted on any software access (read OR write)
- **swmod**: Asserted on software write OR read-with-side-effect
- **rd_swacc** (UDP): Asserted only on software read
- **wr_swacc** (UDP): Asserted only on software write

### 7. Hardware Access Control

- **hw** property mirrors **sw** for hardware permissions
- Enables hardware-only write, software-only read scenarios
- Critical for status/command separation

### 8. Advanced Features

- **singlepulse**: Generate one-cycle pulse on write
- **precedence**: Control HW/SW contention resolution
- **swwe/swwel**: Software write enable signals
- **singlepulse**: Self-clearing pulse generation

## Complete Reference

See detailed document: `/Users/tony/arc/dev/fyp/evoforge/docs/research/systemrdl_asymmetric_access.md`

## Sources

1. **SystemRDL 2.0 Specification** - Accellera official specification
2. **SystemRDL Compiler Documentation** - Comprehensive property reference
3. **PeakRDL-regblock Documentation** - Implementation details and UDPs
4. **GitHub Examples** - Official SystemRDL compiler examples
5. **DESY FPGA Firmware Documentation** - Practical field documentation

## Application to EvoForge

These mechanisms directly apply to:
- **ICED register validation**: Modeling TAC5212 Page 9 overlay requirements
- **EvoForge register definitions**: Asymmetric access for status/command registers
- **Hardware-software co-design**: Proper SW/HW permission separation
- **Register documentation**: Clear specification of read/write behaviors