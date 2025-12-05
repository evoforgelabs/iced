# ICED

IC Evaluation Configuration & Description - YAML-based format for IC register maps and evaluation sequences.

## Status

**v0.1.0** - Current implementation used by evoforge ecosystem.

## Features

- Field-level register descriptions with bit ranges
- Page-based register maps (I2C, SPI)
- Pin definitions and groups
- Initialization and calibration sequences
- Parsed by `loadiced` crate

## Quick Start

```yaml
iced_version: "0.1.0"

device:
  metadata:
    part_number: "DEVICE_NAME"
    vendor: "Manufacturer"
  classification:
    category: "Audio"
    sub_category: "Codec"

interfaces:
  - interface_id: "i2c_main"
    interface_type: "I2C"
    address: 0x48

register_map:
  addressing:
    address_width_bits: 8
    data_width_bits: 8
    page_based: true
  address_blocks:
    - name: "Page 0"
      page: 0
      registers:
        - name: "DEVICE_ID"
          address: 0x00
          access: "R"
```

## Structure

```
iced/
  devices/      # Device YAML files (tac5212, mcf8329a, etc.)
  schema/       # JSON schema for validation
  spec/         # Specifications and changelog
  std/          # Protocol library (i2c, spi, jesd204b)
  examples/     # Example .ice files
  docs/         # Tutorials and guides
```

## Validation

```bash
jsonschema -i device.yaml schema/ice_v0.1.0.json
```

## Documentation

- [Specification](spec/SPECIFICATION.md) - Current v0.1.0 format
- [Changelog](spec/CHANGELOG.md)
- [Protocol Library](std/README.md)

## Future

See `spec/SPECIFICATION_v0.2.0.md` for planned DSL-based format (design phase, not implemented).

## License

MIT
