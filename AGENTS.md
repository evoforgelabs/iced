# ICED Project - AI Agent Rules

## Project Context

**ICED** (IC Evaluation Configuration & Description) is a YAML-based format for defining IC register maps, interfaces, and evaluation sequences. This repository contains:

- Language specification (`spec/`)
- JSON schema for validation (`schema/`)
- Device definition files (`devices/`)
- Documentation and tutorials (`docs/`)

**Parser:** The Rust parser is in the `loadiced` crate (separate repo), not in this repository.

## Current Version

- **Spec version:** 0.1.0
- **Format:** YAML (not DSL)
- **Device files:** Use `iced_version: "0.1.0"`

## Directory Structure

```
iced/
├── spec/              Language specification
│   ├── SPECIFICATION.md   Current v0.1.0 spec
│   ├── CHANGELOG.md       Version history
│   └── README.md          Spec overview
├── schema/            JSON Schema for validation
│   └── iced.schema.json
├── devices/           Device YAML files
│   ├── ad9152.yml
│   ├── mcf8329a.yml
│   ├── tac5112.yml
│   └── tac5212.yml
└── docs/
```

## External Resources

**Datasheets:** Device datasheets are stored in the main evoforge repository:

```
evoforge/docs/references/datasheets/
```

Do NOT store datasheets in this repository.

## General Rules

- NEVER use emojis
- NEVER perform destructive git actions without confirmation
- ALWAYS think from first principles
- ALWAYS keep things simple and intuitive
- ALWAYS be concise and to-the-point
- ALWAYS track changes in `spec/CHANGELOG.md`

## Code Style

- Use SCREAMING_SNAKE_CASE for register/field names (per spec)
- Use snake_case for sequences and file names
- YAML files use `.yml` extension

## Naming Conventions

| Context        | Convention                 | Example             |
| -------------- | -------------------------- | ------------------- |
| Device files   | lowercase with underscores | `tac5212.yml`       |
| Register names | SCREAMING_SNAKE            | `POWER_CONFIG`      |
| Field names    | SCREAMING_SNAKE            | `ENABLE_DAC`        |
| Sequence names | snake_case                 | `power_up_sequence` |

## Version Management

- Current version: 0.1.0
- All device files use `iced_version: "0.1.0"`
- Update `spec/CHANGELOG.md` for any spec changes
- Maintain backward compatibility when possible

## Documentation Rules

- Keep README.md minimal (project overview only)
- Spec changes go in `spec/SPECIFICATION.md`
- Always update CHANGELOG.md for spec changes

## Validation

Device files must pass:

1. JSON Schema validation (`schema/iced.schema.json`)
2. Semantic validation (field overlaps, bit ranges, access modes)

Test with the `viced` CLI from the loadiced crate:

```bash
viced device.yml
```

## Contributing

1. Create feature branch from main
2. Make changes following conventions
3. Update CHANGELOG.md if spec changes
4. Validate device files
5. Commit with descriptive message

---

**Maintainer:** thuvasooriya
**Last Updated:** 2026-01
