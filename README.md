# LibBinaryEncode

A comprehensive binary encoding library for Elder Scrolls Online add-ons, providing efficient data compression, structured data management, and professional debugging capabilities.

## 📦 Download

**Latest Release: v1.36.0** 
[Download from Releases](../../releases)

*Extract to your ESO AddOns folder or use as a library dependency in your project.*

## Features

- **Dual Encoding Support**: Base64 and Base256 encoding with ESO-compatible character sets
- **Schema System**: Define structured data templates for consistent encoding/decoding
- **Version Migration**: Built-in support for evolving data schemas across add-on versions
- **Multi-dimensional Data**: Support for nested tables with mixed index types
- **Prefix Management**: Organize multiple data types per add-on with unique prefixes
- **Professional Debugging**: LibDebugLogger integration with 5-level logging system
- **Performance Optimizations**: Efficient string handling and memory management
- **Error Handling**: Robust validation with customizable error callbacks

## Quick Start

### Basic Encoding

```lua
-- Simple boolean array encoding
local data = {true, false, true, false}
local encoded = LBE:Encode(data)
local decoded = LBE:Decode(encoded)
```

### Schema-Based Encoding

```lua
-- 1. Define a schema for your data structure
local schema = {
    setting1 = false,
    setting2 = false,
    setting3 = false
}

-- 2. Register a prefix for your add-on
LBE:DefinePrefix("~MS", "MyAddon", "Settings", 64, schema)

-- 3. Encode your data
local myData = {setting1 = true, setting2 = false, setting3 = true}
local encoded = LBE:Encode(myData, "MyAddon", "Settings")

-- 4. Decode your data
local decoded = LBE:Decode(encoded)
```

## Enhanced Debugging Features

### LibDebugLogger Integration

```lua
-- Enable debug logging (requires LibDebugLogger)
LBE:SetLogLevel(LBE.logLevel.INFO)

-- Runtime log level adjustment via slash command
/lbe_log INFO    -- Set to INFO level
/lbe_log 2       -- Set to INFO level (numeric)
/lbe_log         -- Show current level and usage help
```

### Log Levels
- **VERBOSE (1)**: Detailed function entry/exit, parameter values
- **INFO (2)**: General information, successful operations  
- **WARNING (3)**: Potential issues, fallback operations
- **ERROR (4)**: Actual errors, failed operations
- **CRITICAL (5)**: Critical failures that may break functionality

## Version History

### v1.36.0 (Latest)
- LibDebugLogger integration with 5-level logging system
- Runtime logging control via `/lbe_log` slash command
- Enhanced memory safety and leak prevention
- Improved error handling and validation
- Updated for ESO API 101046

### v1.35.1
- Memory leak fixes and optimizations
- Enhanced documentation and code comments
- Professional debugging capabilities

## Credits

- **Original Author**: Rhyono
- **Enhanced by**: dlrgames (LibDebugLogger integration, memory leak fixes, performance improvements)

## License

This library is provided as-is for use in Elder Scrolls Online add-ons. Please credit both original and contributing authors when using this library.
