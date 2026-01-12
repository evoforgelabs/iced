# Changelog

All notable changes to ICED will be documented in this file.

## [Unreleased]

## [0.1.2] - 2026-01

### New Features

- **Reserved Bits Notation**: Compact syntax for documenting reserved/undocumented register bits
  - `reserved_bits: "7:4,2,0"` marks bits 7,6,5,4,2,0 as reserved
  - Linter excludes reserved bits from field coverage checks (W030)
  - Reset value validation (E021) skips registers with incomplete bit coverage

- **Reserved Addresses**: Document intentional address gaps in register blocks
  - `reserved_addresses: "0x08-0x09, 0x16-0x17"` on address_block
  - Suppresses E003 (address gap) errors for documented gaps
  - Enables strict address coverage validation

- **Overlay Selector Page Field**: Disambiguation for page-based devices
  - `overlay_selector.page` specifies which page contains the selector register
  - Required when selector register name is not unique across pages

- **Address Range**: Expected contiguous address range for blocks
  - `address_range: { start: 0x00, end: 0x7F }` on address_block
  - Linter validates all addresses in range are covered or reserved

### Improvements

- **YAML Source Mapping**: Lint diagnostics now include line numbers
  - Format: `error[E003]: ... --> 161:15 (page 0)`
  - JSON output includes `line` and `column` fields

- **Stricter Address Validation**: E003 promoted from warning to error
  - All address gaps must be explicitly documented via `reserved_addresses`

### Reference Implementation

- TAC5212 updated as v0.1.2 reference (0 errors, 20 warnings)
- Other devices remain at v0.1.0 (do not use v0.1.2 features yet)

## [0.1.1] - 2026-01

### New Features

- **Hardware Access Mode**: `hw_access` field on register fields
  - Documents how hardware (not software) interacts with fields
  - Values: R, W, RW, RO, WO, NA

- **Register Overlays**: Support for dual-purpose register spaces
  - `overlay_group`: Groups address blocks sharing physical address space
  - `overlay_selector`: Specifies register/field/value controlling interpretation

### Improvements

- Extended access mode support (RC, WC, RW1C, RW1S, W1C, W1S)
- Field-level `onread` and `onwrite` behavior properties

## [0.1.0] - 2025-12

### Initial Implementation

- YAML-based device descriptors with `iced_version: "0.1.0"`
- Parsed by `loadiced` crate in evoforge
- Device files: tac5212, tac5112, mcf8329a, ad9152

### Structure

- `iced_version`: Version field (required)
- `device.metadata`: Part number, vendor, family, datasheet
- `device.classification`: Category, sub-category, application domain
- `interfaces`: Communication interfaces (I2C, SPI, etc.)
- `pins`: Pin definitions and groups
- `register_map`: Register definitions with fields
- `sequences`: Initialization and calibration sequences

### Validation

- JSON Schema validation for structure and types
- Semantic validation for field overlaps and access modes
