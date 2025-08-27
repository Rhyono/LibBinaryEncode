--[[
================================================================================
LibBinaryEncode - English Localization (Base Language)
================================================================================

English language strings for LibBinaryEncode library.
This file contains all user-facing text strings used by the library.

Language: English (en)
Encoding: UTF-8

String Categories:
- Configuration and error messages
- API validation warnings  
- Schema and encoding feedback
- Debug and logging status
- Command usage instructions

Registration: Uses SafeAddString following ZOS recommendations and ESO standards
Note: This serves as the base localization file. All other language files
should provide translations for the string IDs defined here.
================================================================================
]]--

ZO_CreateStringId("SI_LBE_ENCODE_REQUIRES_INPUT", "Encode requires input data")
ZO_CreateStringId("SI_LBE_ENCODE_INVALID_BASE", "Encode base must be 64 or 256")
ZO_CreateStringId("SI_LBE_ENCODE_INCOMPLETE_PARAMS", "Encode requires both addon name and purpose, or neither")
ZO_CreateStringId("SI_LBE_DECODE_REQUIRES_INPUT", "DecodeToString requires input data")
ZO_CreateStringId("SI_LBE_DECODE_INVALID_BASE", "DecodeToString base must be 64 or 256")
ZO_CreateStringId("SI_LBE_DECODE_INCOMPLETE_PARAMS", "DecodeToString requires both addon name and purpose, or neither")
ZO_CreateStringId("SI_LBE_ERROR_OCCURRED", "Error occurred: <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_LOG_LEVEL", "Invalid log level: <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_RECURSION_DEPTH", "Invalid recursion depth: <<1>> (must be 1-1000)")
ZO_CreateStringId("SI_LBE_MERGE_REQUIRES_TABLE", "MergeTables requires the second parameter to be a table")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_PARAMS", "CloneSchema required an addon name and purpose")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_EXISTING", "CloneSchema requires an existing schema to copy")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_TABLE", "ConvertSchema requires the decoded data as a table")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_SCHEMA", "ConvertSchema requires a schema to convert to")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_EXISTING", "ConvertSchema requires an existing schema to convert to")
ZO_CreateStringId("SI_LBE_SCHEMA_NO_EMPTY_TABLES", "DefinePrefix does not allow empty tables as schema. Use nil instead")
ZO_CreateStringId("SI_LBE_SCHEMA_REQUIRES_TABLE", "DefinePrefix requires a table schema if schema is provided")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_ADDON", "DefinePrefix requires addon name")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_PURPOSE", "DefinePrefix requires a purpose for the prefix")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_VALID_BASE", "DefinePrefix requires an accepted base. Leave blank for default")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRED", "DefinePrefix requires prefix")
ZO_CreateStringId("SI_LBE_PREFIX_NON_NUMERIC", "DefinePrefix requires non-numeric prefix")
ZO_CreateStringId("SI_LBE_PREFIX_MUST_BE_UNIQUE", "DefinePrefix requires unique prefix. Prefix '<<1>>' is in use by addon '<<2>>' and cannot be used by addon '<<3>>'")
ZO_CreateStringId("SI_LBE_PURPOSE_MUST_BE_UNIQUE", "DefinePrefix requires unique purpose per addon.")
ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_COMBO", "Parse encountered nonexistent addon-purpose combination: <<1>> and <<2>>")
ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_ADDON", "Parse encountered nonexistent addon: <<1>>")
ZO_CreateStringId("SI_LBE_DATA_TRUNCATED_DEPTH", "WARNING - Data truncated due to excessive schema depth")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_EXCEEDED", "Schema recursion depth exceeded maximum of <<1>> levels at depth <<2>>. This usually indicates circular references or extremely deep nesting. Consider flattening your schema structure.")
ZO_CreateStringId("SI_LBE_LOG_LEVEL_SET", "Log level set to <<1>>")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_SET", "Maximum recursion depth set to <<1>>")
ZO_CreateStringId("SI_LBE_PREFIX_REGISTERED", "Prefix registered successfully")
ZO_CreateStringId("SI_LBE_LIBRARY_LOADED", "<<1>> v<<2>> (API <<3>>) loaded successfully")
ZO_CreateStringId("SI_LBE_DEBUG_LOGGER_STATUS", "Debug logger available: <<1>>")
ZO_CreateStringId("SI_LBE_LEGACY_LOGGING_DISABLED", "Legacy logging system disabled for memory safety")
ZO_CreateStringId("SI_LBE_API_COMPATIBILITY_WARNING", "<<1>> expects API <<2>> but game is running API <<3>>. Some features may not work correctly.")
ZO_CreateStringId("SI_LBE_COMMAND_USAGE", "Usage: /lbe_log [VERBOSE|INFO|WARNING|ERROR|CRITICAL|1-5]")
ZO_CreateStringId("SI_LBE_LOG_LEVEL_CHANGED", "<<1>> log level set to <<2>> (<<3>>)")