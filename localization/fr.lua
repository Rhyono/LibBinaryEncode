--[[
================================================================================
LibBinaryEncode - French Localization (Français)
================================================================================

French language strings for LibBinaryEncode library.
This file provides French translations for all user-facing strings.

Language: French (fr)  
Encoding: UTF-8
Translator: LibBinaryEncode Development Team

Registration: Uses SafeAddString following ZOS recommendations and ESO standards
Base: Overrides English strings from en.lua with French translations
================================================================================
]]--

ZO_CreateStringId("SI_LBE_ENCODE_REQUIRES_INPUT", "L'encodage nécessite des données d'entrée")
ZO_CreateStringId("SI_LBE_ENCODE_INVALID_BASE", "La base d'encodage doit être 64 ou 256")
ZO_CreateStringId("SI_LBE_ENCODE_INCOMPLETE_PARAMS", "L'encodage nécessite à la fois le nom de l'addon et l'objectif, ou ni l'un ni l'autre")
ZO_CreateStringId("SI_LBE_DECODE_REQUIRES_INPUT", "DecodeToString nécessite des données d'entrée")
ZO_CreateStringId("SI_LBE_DECODE_INVALID_BASE", "La base DecodeToString doit être 64 ou 256")
ZO_CreateStringId("SI_LBE_DECODE_INCOMPLETE_PARAMS", "DecodeToString nécessite à la fois le nom de l'addon et l'objectif, ou ni l'un ni l'autre")
ZO_CreateStringId("SI_LBE_ERROR_OCCURRED", "Erreur survenue : <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_LOG_LEVEL", "Niveau de log invalide : <<1>>")
ZO_CreateStringId("SI_LBE_INVALID_RECURSION_DEPTH", "Profondeur de récursion invalide : <<1>> (doit être 1-1000)")

ZO_CreateStringId("SI_LBE_MERGE_REQUIRES_TABLE", "MergeTables nécessite que le deuxième paramètre soit une table")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_PARAMS", "CloneSchema nécessite un nom d'addon et un objectif")
ZO_CreateStringId("SI_LBE_CLONE_REQUIRES_EXISTING", "CloneSchema nécessite un schéma existant à copier")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_TABLE", "ConvertSchema nécessite les données décodées sous forme de table")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_SCHEMA", "ConvertSchema nécessite un schéma vers lequel convertir")
ZO_CreateStringId("SI_LBE_CONVERT_REQUIRES_EXISTING", "ConvertSchema nécessite un schéma existant vers lequel convertir")

ZO_CreateStringId("SI_LBE_SCHEMA_NO_EMPTY_TABLES", "DefinePrefix n'autorise pas les tables vides comme schéma. Utilisez nil à la place")
ZO_CreateStringId("SI_LBE_SCHEMA_REQUIRES_TABLE", "DefinePrefix nécessite un schéma de table si le schéma est fourni")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_ADDON", "DefinePrefix nécessite le nom de l'addon")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_PURPOSE", "DefinePrefix nécessite un objectif pour le préfixe")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRES_VALID_BASE", "DefinePrefix nécessite une base acceptée. Laissez vide pour défaut")
ZO_CreateStringId("SI_LBE_PREFIX_REQUIRED", "DefinePrefix nécessite un préfixe")
ZO_CreateStringId("SI_LBE_PREFIX_NON_NUMERIC", "DefinePrefix nécessite un préfixe non numérique")
ZO_CreateStringId("SI_LBE_PREFIX_MUST_BE_UNIQUE", "DefinePrefix nécessite un préfixe unique. Le préfixe '<<1>>' est utilisé par l'addon '<<2>>' et ne peut pas être utilisé par l'addon '<<3>>'")
ZO_CreateStringId("SI_LBE_PURPOSE_MUST_BE_UNIQUE", "DefinePrefix nécessite un objectif unique par addon.")

ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_COMBO", "Parse a rencontré une combinaison addon-objectif inexistante : <<1>> et <<2>>")
ZO_CreateStringId("SI_LBE_PARSE_NONEXISTENT_ADDON", "Parse a rencontré un addon inexistant : <<1>>")

ZO_CreateStringId("SI_LBE_DATA_TRUNCATED_DEPTH", "AVERTISSEMENT - Données tronquées en raison de la profondeur excessive du schéma")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_EXCEEDED", "La profondeur de récursion du schéma a dépassé le maximum de <<1>> niveaux à la profondeur <<2>>. Cela indique généralement des références circulaires ou un imbrication extrêmement profonde. Considérez simplifier votre structure de schéma.")

ZO_CreateStringId("SI_LBE_LOG_LEVEL_SET", "Niveau de log défini à <<1>>")
ZO_CreateStringId("SI_LBE_RECURSION_DEPTH_SET", "Profondeur de récursion maximum définie à <<1>>")
ZO_CreateStringId("SI_LBE_PREFIX_REGISTERED", "Préfixe enregistré avec succès")
ZO_CreateStringId("SI_LBE_LIBRARY_LOADED", "<<1>> v<<2>> (API <<3>>) chargé avec succès")
ZO_CreateStringId("SI_LBE_DEBUG_LOGGER_STATUS", "Debug logger disponible : <<1>>")
ZO_CreateStringId("SI_LBE_LEGACY_LOGGING_DISABLED", "Système de log hérité désactivé pour la sécurité mémoire")
ZO_CreateStringId("SI_LBE_API_COMPATIBILITY_WARNING", "<<1>> attend l'API <<2>> mais le jeu fonctionne avec l'API <<3>>. Certaines fonctionnalités peuvent ne pas fonctionner correctement.")

ZO_CreateStringId("SI_LBE_COMMAND_USAGE", "Usage : /lbe_log [VERBOSE|INFO|WARNING|ERROR|CRITICAL|1-5]")
ZO_CreateStringId("SI_LBE_LOG_LEVEL_CHANGED", "<<1>> niveau de log défini à <<2>> (<<3>)")