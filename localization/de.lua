--[[
================================================================================
LibBinaryEncode - German Localization (Deutsch)
================================================================================

German language strings for LibBinaryEncode library.
This file provides German translations for all user-facing strings.

Language: German (de)  
Encoding: UTF-8
Translator: LibBinaryEncode Development Team

Registration: Uses SafeAddString following ZOS recommendations and ESO standards
Base: Overrides English strings from en.lua with German translations
================================================================================
]]--

ZO_CreateStringId("SI_LBE_ENCODE_REQUIRES_INPUT", "Kodierung benötigt Eingabedaten")
ZO_CreateStringId("SI_LBE_ENCODE_INVALID_BASE", "Kodierungsbasis muss 64 oder 256 sein")
ZO_CreateStringId("SI_LBE_ENCODE_INCOMPLETE_PARAMS", "Kodierung benötigt sowohl Add-on-Name als auch Zweck, oder keines von beiden")
ZO_CreateStringId("SI_LBE_DECODE_REQUIRES_INPUT", "DecodeToString benötigt Eingabedaten")
ZO_CreateStringId("SI_LBE_DECODE_INVALID_BASE", "DecodeToString-Basis muss 64 oder 256 sein")
ZO_CreateStringId("SI_LBE_DECODE_INCOMPLETE_PARAMS", "DecodeToString benötigt sowohl Add-on-Name als auch Zweck, oder keines von beiden")
ZO_CreateStringId("SI_LBE_ERROR_OCCURRED", "Fehler aufgetreten: <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_LOG_LEVEL", "Ungültiger Log-Level: <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_RECURSION_DEPTH", "Ungültige Rekursionstiefe: <<1>> (muss 1-1000 sein)")

ZO_CreateStringId("SI_LBE_MERGE_REQUIRES_TABLE", "MergeTables benötigt den zweiten Parameter als Tabelle")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_PARAMS", "CloneSchema benötigt einen Add-on-Namen und Zweck")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_EXISTING", "CloneSchema benötigt ein vorhandenes Schema zum Kopieren")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_TABLE", "ConvertSchema benötigt die dekodierten Daten als Tabelle")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_SCHEMA", "ConvertSchema benötigt ein Schema zur Konvertierung")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_EXISTING", "ConvertSchema benötigt ein vorhandenes Schema zur Konvertierung")

ZO_CreateStringId("SI_LBE_SCHEMA_NO_EMPTY_TABLES", "DefinePrefix erlaubt keine leeren Tabellen als Schema. Verwenden Sie stattdessen nil")
ZO_CreateStringId("SI_LBE_SCHEMA_REQUIRES_TABLE", "DefinePrefix benötigt ein Tabellenschema, wenn Schema bereitgestellt wird")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_ADDON", "DefinePrefix benötigt Add-on-Name")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_PURPOSE", "DefinePrefix benötigt einen Zweck für das Prefix")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_VALID_BASE", "DefinePrefix benötigt eine akzeptierte Basis. Lassen Sie leer für Standard")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRED", "DefinePrefix benötigt Prefix")
ZO_CreateStringId("SI_LBE_PREFIX_NON_NUMERIC", "DefinePrefix benötigt nicht-numerisches Prefix")
ZO_CreateStringId("SI_LBE_PREFIX_MUST_BE_UNIQUE", "DefinePrefix benötigt eindeutiges Prefix. Prefix '<<1>>' wird von Add-on '<<2>>' verwendet und kann nicht von Add-on '<<3>>' verwendet werden")
ZO_CreateStringId("SI_LBE_PURPOSE_MUST_BE_UNIQUE", "DefinePrefix benötigt eindeutigen Zweck pro Add-on.")

ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_COMBO", "Parse hat nicht existierende Add-on-Zweck-Kombination gefunden: <<1>> und <<2>>")
ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_ADDON", "Parse hat nicht existierendes Add-on gefunden: <<1>>")

ZO_CreateStringId("SI_LBE_DATA_TRUNCATED_DEPTH", "WARNUNG - Daten aufgrund übermäßiger Schema-Tiefe gekürzt")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_EXCEEDED", "Schema-Rekursionstiefe hat Maximum von <<1>> Ebenen bei Tiefe <<2>> überschritten. Dies weist normalerweise auf zirkuläre Referenzen oder extrem tiefe Verschachtelung hin. Erwägen Sie, Ihre Schema-Struktur zu vereinfachen.")

ZO_CreateStringId("SI_LBE_LOG_LEVEL_SET", "Log-Level auf <<1>> gesetzt")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_SET", "Maximale Rekursionstiefe auf <<1>> gesetzt")
ZO_CreateStringId("SI_LBE_PREFIX_REGISTERED", "Prefix erfolgreich registriert")
ZO_CreateStringId("SI_LBE_LIBRARY_LOADED", "<<1>> v<<2>> (API <<3>>) erfolgreich geladen")
ZO_CreateStringId("SI_LBE_DEBUG_LOGGER_STATUS", "Debug-Logger verfügbar: <<1>>")
ZO_CreateStringId("SI_LBE_LEGACY_LOGGING_DISABLED", "Legacy-Logging-System aus Speichersicherheitsgründen deaktiviert")
ZO_CreateStringId("SI_LBE_API_COMPATIBILITY_WARNING", "<<1>> erwartet API <<2>>, aber das Spiel läuft mit API <<3>>. Einige Funktionen funktionieren möglicherweise nicht korrekt.")

ZO_CreateStringId("SI_LBE_COMMAND_USAGE", "Verwendung: /lbe_log [VERBOSE|INFO|WARNING|ERROR|CRITICAL|1-5]")
ZO_CreateStringId("SI_LBE_LOG_LEVEL_CHANGED", "<<1>> Log-Level auf <<2>> (<<3>>) gesetzt")