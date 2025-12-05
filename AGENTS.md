# ICE Project - AI Agent Rules

## Project Context

**ICE** is a hardware description language for defining IC register maps, protocols, and evaluation sequences. This repository contains:

- Language specification (spec/)
- Standard protocol library (std/)
- JSON schema validator (schema/)
- Rust parser implementation (parser/)
- Example files (examples/)
- Documentation (docs/)

## General Rules

- NEVER use emojis
- NEVER perform destructive git actions without confirmation
- ALWAYS think from first principles
- ALWAYS keep things simple and intuitive
- ALWAYS be concise and to-the-point
- ALWAYS keep docs simple, concise, discrete, clear, and to-the-point
- ALWAYS track changes in spec/CHANGELOG.md in bullet form with only important information
- NEVER give summaries for insignificant tasks
- ONLY give summaries for incomplete tasks with clear instructions for next session

## Code Style

- ALWAYS avoid multiline comments whenever possible
- ALWAYS use snake_case for most purposes in code and output
- Use SCREAMING_SNAKE_CASE for register/field names (per spec)
- Use snake_case for sequences and templates (per spec)

## File Organization

### Directory Structure

```
iced/
├── spec/              Language spec, changelog
├── std/               Protocol library (.ice files)
├── schema/            JSON schema for validation
├── parser/            Rust parser (separate rules)
├── examples/          Example .ice files
├── docs/              Documentation and tutorials
└── tests/             Test files (future)
```

### File Extensions

- `.ice` - ICE language files (protocols, devices, templates)
- `.yaml` - Data-only files (config, metadata)
- `.json` - Schema files

### Naming Conventions

- Protocols: lowercase with underscores (e.g., `i2c.ice`, `jesd204b.ice`)
- Examples: descriptive snake_case (e.g., `i2c_basic.ice`)
- Documentation: SCREAMING_SNAKE for guides (e.g., `AUTHORING_GUIDE.md`)

## Version Management

- Current version: v1.0.0
- All files use `iced_version: "1.0.0"`
- Update spec/CHANGELOG.md for breaking changes
- Maintain backward compatibility when possible

## Import System

Standard import prefix: `ice:std/protocols/<protocol_name>`

Example:
```yaml
imports:
  - "ice:std/protocols/i2c"
  - "ice:std/protocols/spi"
```

## Namespace Convention

Use `litho.*` for all namespaces:
```yaml
namespace: litho.protocols.i2c
namespace: litho.devices.audio.dac
```

## Tool Preferences

- ALWAYS prefer `uv` for managing Python
- ALWAYS prefer `just` for organizing commands
- Use `cargo` for Rust parser development

## Commit Message Format

```
<type>: <brief description>

<optional body with details>
```

Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`

Examples:
- `feat: add jesd204b protocol definition`
- `docs: update authoring guide with calibration patterns`
- `refactor: rename iced to lithograph`

## Documentation Rules

- Keep README.md minimal (project overview only)
- Detailed guides go in docs/tutorials/
- API docs go in docs/reference/ (future)
- Always update CHANGELOG.md for spec changes

## Parser Development

When working in `parser/`:
- Follow Rust conventions
- Run `cargo fmt` before committing
- Run `cargo clippy` to check warnings
- Update parser tests when changing grammar

## Testing

- Validate examples against schema before committing
- Test parser with all examples/
- Document test commands in justfile (future)

## Contributing Workflow

1. Create feature branch from main
2. Make changes following conventions
3. Update CHANGELOG.md if spec changes
4. Test changes (validation, parser)
5. Commit with descriptive message
6. Open PR with clear description

---

**For authoring ICE files**: See [docs/tutorials/AUTHORING_GUIDE.md](docs/tutorials/AUTHORING_GUIDE.md)

**Maintainer**: thuvasooriya  
**Last Updated**: 2025-10-21
