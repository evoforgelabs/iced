# Changelog

All notable changes to ICED will be documented in this file.

## [Unreleased]

## [1.0.0] - 2025-12

### Current Implementation
- YAML-based device descriptors with `iced_version: "1.0.0"`
- Parsed by `loadiced` crate in evoforge
- Device files: tac5212, tac5112, mcf8329a, ad9152

### Structure
- `iced_version`: Version field (required, "1.0.0")
- `device.metadata`: Part number, vendor, family, datasheet
- `device.classification`: Category, sub-category, application domain
- `interfaces`: Communication interfaces (I2C, SPI, etc.)
- `pins`: Pin definitions and groups
- `register_map`: Register definitions with fields
- `sequences`: Initialization and calibration sequences

## [2.0.0] - Future (Design Phase)

See `SPECIFICATION_v0.2.0.md` for the planned next-generation format:
- Zig-inspired DSL syntax (replacing YAML)
- Two-level architecture (structural + behavioral)
- Component taxonomy for passive/analog/digital
- JSON IR compilation target

**Status**: Design phase only, not implemented.
