# LibBinaryEncode Changelog

## [v1.36.0] - 2025-08-25

### Added
- LibDebugLogger integration with 5-level logging system (VERBOSE, INFO, WARNING, ERROR, CRITICAL)
- Slash command `/lbe_log` for runtime logging level adjustment
  - Supports both numeric levels (1-5) and text levels (VERBOSE/INFO/WARNING/ERROR/CRITICAL)
  - Provides usage help for invalid input
  - Safe nil handling for command arguments
- Enhanced memory safety protections and leak prevention
- Configurable recursion depth limits for advanced users
- Professional debugging capabilities with detailed logging

### Changed
- Updated version to 1.36.0 (from 1.34)
- Updated ESO API version to 101046 (from 101033)
- Disabled legacy logging system by default to prevent memory leaks
- Set safer default log level (WARNING) to reduce memory pressure
- Enhanced error handling throughout the codebase
- Improved code documentation with comprehensive header comments

### Fixed
- Memory leak issues in legacy logging system
- Improved validation and error handling for edge cases
- Enhanced stability for long-running operations

### Documentation
- Added comprehensive README.md with usage examples
- Enhanced inline code documentation
- Added detailed changelog for version tracking
- Improved project structure and organization

## [v1.35.1] - Previous Release
- Stable Base64/Base256 encoding functionality
- Schema validation system
- Basic error handling and validation

## [v1.34] - Original Release by Rhyono
- Base64/Base256 encoding implementation
- Custom character sets for ESO compatibility
- Schema-based encoding system
- Prefix management for multiple data types
- Multi-dimensional table support
