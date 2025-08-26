# LibBinaryEncode Changelog

## [1.36.1] - 2025-08-25

### Changed
- **BREAKING**: Updated ESO API version to 101047 for latest game compatibility
- Refactored version management to be fully dynamic from manifest
- Replaced all hard-coded version numbers with dynamic metadata reading
- Enhanced startup logging to include both version string and API version
- Fixed AddOnVersion manifest directive to use proper unsigned integer format (1361 instead of 36.1)
- Standardized addon name references using LIBRARY_NAME constant throughout codebase

### Added
- Dynamic version reading from manifest using `GetAddonMetadata()`
- New version utility functions:
  - `GetVersion()` - Returns version string from manifest
  - `GetNumericVersion()` - Returns numeric version for compatibility checks
  - `GetAPIVersion()` - Returns current API version requirement
  - `IsCompatibleAPI(requiredAPI)` - Checks API compatibility
- API compatibility warning during initialization if game API is older than required
- Enhanced startup messages with API version information
- LIBRARY_NAME constant for consistent addon name referencing

### Fixed
- Eliminated all hard-coded version references (was 1.35.1/35.1)
- Version information now automatically stays in sync with manifest
- API version mismatches are now properly logged as warnings
- All error messages and log entries now use dynamic addon name from LIBRARY_NAME constant
- Removed fallback values from version reading to ensure truly dynamic versioning

### Technical Details
- Version information structure:
  - `version` - Numeric version string from AddOnVersion ("1361")
  - `versionString` - Full version string from Version ("1.36.1")  
  - `apiVersion` - Required API version string ("101047")
  - `author` - Dynamic author information from manifest
- All version data read directly from manifest with no hard-coded fallbacks
- Full API 101047 compatibility verified
- Maintains backward compatibility for existing code using `.version` property
- All version metadata now sourced from LibBinaryEncode.txt manifest

## [Unreleased]

### Added
- Slash command `/lbe_log` for runtime logging level adjustment
  - Supports both numeric levels (1-5) and text levels (VERBOSE/INFO/WARNING/ERROR/CRITICAL)
  - Provides usage help for invalid input
  - Safe nil handling for command arguments

### Changed
- Moved main README.md to project root for better GitHub visibility
- Cleaned up documentation structure by removing empty/redundant files
- Improved project organization with consolidated documentation

### Documentation
- Consolidated README.md content from src/README.md to project root
- Removed empty documentation files (DEEP_REVIEW_SUMMARY.md, INTERNATIONAL_COMPATIBILITY.md, etc.)
- Enhanced project documentation structure and organization

## [1.35.1] - Previous Release
- Stable Base64/Base256 encoding functionality
- Schema validation system
- LibDebugLogger integration
- Error handling and validation
