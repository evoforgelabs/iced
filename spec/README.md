# ICE Language Specification

**Version:** v0.1.0-alpha  
**Status:** Pre-release (Breaking changes expected)

## Overview

ICE is a domain-specific language for describing semiconductor device configurations, register maps, and initialization sequences.

## Documentation

- **[SPECIFICATION.md](SPECIFICATION.md)** - Complete language specification
- **[CHANGELOG.md](CHANGELOG.md)** - Version history and changes

## Current Version

**v0.1.0-alpha** is a pre-release version intended for early feedback and testing.

### ⚠️ Pre-release Warning

This is an alpha release. Expect:
- Breaking changes before v1.0.0
- Incomplete features
- Evolving syntax and semantics
- Limited tooling support

### What's Included

- Core language syntax (metadata, registers, sequences, templates)
- Standard protocol library (I2C, SPI, JESD204B, I2S/TDM, PDM)
- Import system
- JSON Schema for validation
- Basic examples

### What's Missing

- Formal grammar specification
- Complete error handling semantics
- Advanced constraint system
- Comprehensive test suite
- Production tooling

## Versioning

ICED follows [Semantic Versioning](https://semver.org/):
- **0.x.x** - Pre-release, unstable API
- **1.0.0** - First stable release
- **x.y.z** - Major.Minor.Patch

## Feedback

Report issues and suggestions at: [github.com/thuvasooriya/iced/issues](https://github.com/thuvasooriya/iced/issues)
