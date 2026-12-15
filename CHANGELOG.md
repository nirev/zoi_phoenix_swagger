# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Body schema definitions (`schema_definition/1`) document `Zoi.nullable/1` fields as the inner type with `x-nullable: true`. Before this they were untyped. String properties also carry `maxLength`, `minLength` and `pattern`. Query and path parameters are unchanged.

### Changed

- Bumped Zoi to 0.20. Nullable and union fields now keep the inner type's description, example and constraints in the generated docs.
- Enum types are inferred from their values when Zoi doesn't give one: atom enums are `string`, integer enums `integer`, other numeric enums `number`, boolean enums `boolean`. Before this, integer enums were documented as `string`, and on Zoi 0.19+ atom enums had no type at all.

## [0.1.2] - 2026-12-04

### Changed

- Parameters are now sorted by key name, so the generated OpenAPI spec has a deterministic parameter order.

## [0.1.1] - 2026-05-11

### Added

- `metadata: [doc: false]` on Zoi fields hides them from the generated OpenAPI spec.

### Fixed

- Fields with defaults are no longer marked as required in the generated parameters.

## [0.1.0] - 2026-01-27

### Added

- Initial release.
- `ZoiPhoenixSwagger.parameters/2` for generating Phoenix Swagger path/query/header parameters from a Zoi schema.
- Support for `Zoi.string/0`, `Zoi.integer/0`, `Zoi.float/0`, `Zoi.boolean/0`, enum, and datetime fields.
- Optional fields, default values, and `Zoi.array/1` parameters with item schemas.
- Parameter locations (`:path`, `:header`) via `metadata: [in: ...]`.
- Nested map flattening using bracket notation (e.g. `filter[name]`).
- Field descriptions and examples propagated to the Swagger spec.
- `ZoiPhoenixSwagger.schema_definition/1` for generating JSON body parameter schema definitions.

[Unreleased]: https://github.com/nirev/zoi_phoenix_swagger/compare/v0.1.2...HEAD
[0.1.2]: https://github.com/nirev/zoi_phoenix_swagger/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/nirev/zoi_phoenix_swagger/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/nirev/zoi_phoenix_swagger/releases/tag/v0.1.0
