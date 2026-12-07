# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed

- The filename sanitizer treats the configured `separator` literally, so values such as `-` or `]` no longer break note creation.
- Custom `date_format` values work: directories always use `YYYY/MM/DD`, filenames use the configured format, and the `Date:` field matches the note date instead of today.
- `notes_path` values with trailing or repeated slashes are normalized, so search no longer drops the first character of relative paths.

### Changed

- `create()` accepts an optional timestamp instead of a formatted date string.

### Documentation

- Corrected the keymap examples to use `:Nota` and `:NotaSearch`.

### Tests

- Added a headless regression suite under `tests/`.
