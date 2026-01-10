# Changelog

All notable changes to ICED will be documented in this file.

## [Unreleased]

## [0.1.0] - 2025-12

### Current Implementation
- YAML-based device descriptors with `iced_version: "0.1.0"`
- Parsed by `loadiced` crate in evoforge
- Device files: tac5212, tac5112, mcf8329a, ad9152

### Structure
- `iced_version`: Version field (required, "0.1.0")
- `device.metadata`: Part number, vendor, family, datasheet
- `device.classification`: Category, sub-category, application domain
- `interfaces`: Communication interfaces (I2C, SPI, etc.)
- `pins`: Pin definitions and groups
- `register_map`: Register definitions with fields
- `sequences`: Initialization and calibration sequences

### Validation
- JSON Schema validation for structure and types
- Semantic validation for field overlaps and access modes
