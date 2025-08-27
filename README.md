
# LibBinaryEncode

A comprehensive binary encoding library for Elder Scrolls Online add-ons, providing efficient data compression, structured data management, and professional debugging capabilities.

## 📦 Download

**Latest Release: v1.36.0** 
[Download LibBinaryEncode-v1.36.zip](https://github.com/drierson/LibBinaryEncode/blob/main/releases/LibBinaryEncode-v1.36.zip)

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

-- 4. Decode back to structured data
local decoded = LBE:Decode(encoded, "MyAddon", "Settings")
-- Result: {setting1 = true, setting2 = false, setting3 = true}
```

### Advanced Multi-dimensional Schema

```lua
-- Complex nested structure
local complexSchema = {
    player = {
        name = false,
        level = false,
        settings = {
            autoLoot = false,
            showTooltips = false
        }
    },
    guild = {
        name = false,
        memberCount = false
    }
}

LBE:DefinePrefix("~MC", "MyAddon", "ComplexData", 256, complexSchema)
```

## Core Functions

### LBE:DefinePrefix(prefix, addonName, purpose, base, schema)
Registers a unique prefix for organized data management.

**Parameters:**
- `prefix` (string) - Unique identifier string
- `addonName` (string) - Your add-on's name
- `purpose` (string) - Description of data type
- `base` (number, optional) - 64 or 256 (default: 256)
- `schema` (table, optional) - Data structure template

### LBE:Encode(data, addonName, purpose, base, errorCallback)
Encodes data into a compressed string.

**Parameters:**
- `data` (table/string/number) - Data to encode
- `addonName` (string, optional) - For prefix-based encoding
- `purpose` (string, optional) - For prefix-based encoding
- `base` (number, optional) - Encoding base
- `errorCallback` (function, optional) - Custom error handler

**Returns:** Encoded string or nil on error

### LBE:Decode(encodedString, addonName, purpose, base)
Decodes string back to structured data.

**Parameters:**
- `encodedString` (string) - The encoded data string
- `addonName` (string, optional) - For prefix-based decoding
- `purpose` (string, optional) - For prefix-based decoding  
- `base` (number, optional) - Decoding base

**Returns:** Decoded data or nil on error

### LBE:Parse(text, addonName, purpose, dataToString, firstOnly)
Extracts and decodes data from text containing multiple encoded strings.

**Parameters:**
- `text` (string) - Text containing encoded data
- `addonName` (string, optional) - Filter by specific add-on
- `purpose` (string, optional) - Filter by specific purpose
- `dataToString` (boolean, optional) - Return as strings instead of tables
- `firstOnly` (boolean, optional) - Return only first match

**Returns:** Table of decoded data entries

### LBE:ParseTrusted(text, addonName, purpose)
Parse with automatic schema migration support for trusted sources like saved variables.

**Parameters:**
- `text` (string) - Text containing encoded data
- `addonName` (string) - Add-on name
- `purpose` (string) - Data purpose

**Returns:** Decoded data with automatic schema conversion

## Version Migration

LibBinaryEncode includes automatic schema migration support:

```lua
-- Define old and new schemas
LBE:DefinePrefix("V1", "MyAddon", "OldSettings", 64, oldSchema)
LBE:DefinePrefix("V2", "MyAddon", "NewSettings", 64, newSchema)

-- Automatic migration with ParseTrusted
local data = LBE:ParseTrusted(savedData, "MyAddon", "NewSettings")
-- Automatically converts old data to new schema format
```

## Error Handling

LibBinaryEncode provides comprehensive error handling with optional LibDebugLogger integration for professional debugging capabilities.

### Basic Error Handling

```lua
-- Custom error handler
local function myErrorHandler(message)
    d("Encoding Error: " .. message)
    -- Handle error appropriately
end

local result = LBE:Encode(data, "MyAddon", "Settings", 64, myErrorHandler)
```

### Enhanced Logging with LibDebugLogger

When LibDebugLogger is available, LibBinaryEncode automatically provides structured logging:

```lua
-- All errors are automatically logged with context
local result = LBE:Encode(invalidData, "MyAddon", "Settings")
-- Automatically logs: [ERROR] Error occurred: Encode requires input data

-- Set logging level for different environments
LBE:SetLogLevel(LBE.logLevel.VERBOSE)  -- Development debugging
LBE:SetLogLevel(LBE.logLevel.INFO)     -- Normal operation (default)
LBE:SetLogLevel(LBE.logLevel.ERROR)    -- Production (errors only)
```

### Logging Levels

- **VERBOSE (1)**: Function entry/exit, parameter values, detailed tracing
- **INFO (2)**: General information, successful operations
- **WARNING (3)**: Potential issues, fallback operations  
- **ERROR (4)**: Actual errors, failed operations
- **CRITICAL (5)**: Critical failures that may break functionality

### Manual Logging

```lua
-- Use built-in logging functions for your add-on logic
LBE:LogInfo("Settings loaded successfully")
LBE:LogWarning("Using fallback configuration")
LBE:LogError("Failed to save settings", errorDetails)
LBE:LogCritical("Database corruption detected")
```

### Runtime Logging Control

Use the `/lbe_log` slash command to adjust logging levels during gameplay:

```
/lbe_log VERBOSE     -- Set to most detailed logging
/lbe_log INFO        -- Set to informational logging
/lbe_log WARNING     -- Set to warnings and errors only
/lbe_log ERROR       -- Set to errors only
/lbe_log CRITICAL    -- Set to critical errors only

-- Numeric levels also supported:
/lbe_log 1           -- VERBOSE
/lbe_log 2           -- INFO  
/lbe_log 3           -- WARNING
/lbe_log 4           -- ERROR
/lbe_log 5           -- CRITICAL
```

The command provides immediate feedback and shows usage help for invalid input.

### Error Handling Behavior

- **With LibDebugLogger**: Errors route to appropriate LibDebugLogger channels (Error, Warn, Info, Debug)
- **Without LibDebugLogger**: Errors display in chat system and internal log buffer
- **Custom Callbacks**: Always called in addition to automatic logging
- **Return Values**: Functions return `nil` on error for consistent error checking

## Character Set Compatibility

LibBinaryEncode uses custom Unicode character mappings to work around ESO's text encoding limitations:

- **Base64**: Standard Base64 character set (safe ASCII range)
- **Base256**: Custom Unicode characters for full 8-bit encoding
- **Auto-handling**: Control characters (0x00-0x1F, 0x7F-0x9F) automatically mapped to safe Unicode equivalents

## Best Practices

1. **Always use schemas** for structured data to ensure consistency
2. **Use unique prefixes** to avoid conflicts with other add-ons
3. **Plan for schema evolution** by designing extensible structures
4. **Choose appropriate encoding**: Base64 for smaller data, Base256 for better compression
5. **Handle errors gracefully** with custom error callbacks
6. **Configure logging appropriately**: Use VERBOSE for development, INFO for normal operation, ERROR for production
7. **Leverage LibDebugLogger**: Install LibDebugLogger for enhanced debugging capabilities

## Utility Functions

- `LBE:CloneSchema(addonName, purpose)` - Create fresh copy of schema
- `LBE:ConvertSchema(data, addonName, purpose)` - Convert data to different schema
- `LBE:MergeTables(table1, table2)` - Merge table data recursively
- `LBE:IsTrue(value, strict)` - Boolean validation with strict mode
- `LBE:SplitString(string, separator)` - String parsing utilities
- `LBE:SetLogLevel(level)` - Configure logging verbosity
- `LBE:LogInfo/LogWarning/LogError/LogCritical(message)` - Structured logging functions
- `LBE:ParseTrusted(text, addonName, purpose)` - Parse with automatic schema migration

## Requirements

- **ESO API**: 101046+
- **Lua**: 5.1 (ESO standard)
- **LibDebugLogger**: Optional, but recommended for enhanced debugging

## License

This library is provided as-is for use with Elder Scrolls Online add-ons.

## Author

**Rhyono** - Original author and maintainer  
**dlrgames** - LibDebugLogger integration, performance optimizations, and v1.35 enhancements

---

For complete examples and advanced usage, see the included test files in the LBETest folder.
