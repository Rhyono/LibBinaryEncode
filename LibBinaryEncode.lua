--[[
LibBinaryEncode - A binary encoding library for ESO add-ons

This library provides Base64 and Base256 encoding/decoding with schema support
for compressing structured data in Elder Scrolls Online add-ons.

Key Features:
- Base64/Base256 encoding with custom character sets for ESO compatibility
- Schema-based encoding for structured data compression
- Prefix system for managing multiple data types per add-on
- Version migration support for evolving data schemas
- Multi-dimensional table support with mixed index types
- LibDebugLogger integration with professional debugging capabilities
- Enhanced error handling and memory safety protections

Original Author: Rhyono
Enhanced by: dlrgames (LibDebugLogger integration, performance improvements, memory leak fixes)
]]--

-- Library name constant
local LIBRARY_NAME = "LibBinaryEncode"

LBE = {
    name = LIBRARY_NAME,
    author = "Rhyono, dlrgames",
    version = 1370,
    versionString = "1.37.0",
    apiVersion = 101047,
    config = {
        showChatMessages = true
    }
}

local LibBinaryEncode = LBE
-- Disable legacy logging system by default to prevent memory leaks
LibBinaryEncode.logger = false  -- Changed from undeclared to explicitly false
LibBinaryEncode.prefix = {}

-- Version and compatibility functions
function LibBinaryEncode:GetVersion()
    return self.versionString or tostring(self.version)
end

function LibBinaryEncode:GetNumericVersion()
    return self.version
end

function LibBinaryEncode:GetAPIVersion()
    return self.apiVersion
end

function LibBinaryEncode:IsCompatibleAPI(requiredAPI)
    if not requiredAPI then return true end
    local currentAPI = self.apiVersion or 0
    return currentAPI >= requiredAPI
end

-- Debug logging system with LibDebugLogger integration
LibBinaryEncode.debugLogger = nil
LibBinaryEncode.logLevel = {
	VERBOSE = 1,  -- Detailed function entry/exit, parameter values
	INFO = 2,     -- General information, successful operations
	WARNING = 3,  -- Potential issues, fallback operations
	ERROR = 4,    -- Actual errors, failed operations
	CRITICAL = 5  -- Critical failures that may break functionality
}
-- Set safer default log level to reduce memory pressure
LibBinaryEncode.currentLogLevel = LibBinaryEncode.logLevel.WARNING  -- Production level - shows warnings, errors, critical only

-- Configurable recursion depth limit for advanced users
LibBinaryEncode.maxRecursionDepth = 50  -- Default safe limit

-- Initialize debug logger if LibDebugLogger is available
local function InitializeDebugLogger()
	if LibDebugLogger then
		LibBinaryEncode.debugLogger = LibDebugLogger(LibBinaryEncode.name)
		LibBinaryEncode:Log(LibBinaryEncode.logLevel.INFO, "LibDebugLogger integration initialized")
		return true
	end
	return false
end

-- Enhanced logging function with level support
function LibBinaryEncode:Log(level, message, ...)
	-- Skip if log level is too low
	if level < self.currentLogLevel then return end
	
	local levelNames = {"VERBOSE", "INFO", "WARNING", "ERROR", "CRITICAL"}
	local levelName = levelNames[level] or "UNKNOWN"
	local formattedMessage = string.format("[%s] %s", levelName, tostring(message))
	
	-- Add any additional parameters
	local args = {...}
	if #args > 0 then
		for i, arg in ipairs(args) do
			formattedMessage = formattedMessage .. " | " .. tostring(arg)
		end
	end
	
	-- Use LibDebugLogger if available
	if self.debugLogger then
		if level >= self.logLevel.ERROR then
			self.debugLogger:Error(formattedMessage)
		elseif level >= self.logLevel.WARNING then
			self.debugLogger:Warn(formattedMessage)
		elseif level >= self.logLevel.INFO then
			self.debugLogger:Info(formattedMessage)
		else
			self.debugLogger:Debug(formattedMessage)
		end
	else
		-- CRITICAL FIX: Do not fallback to legacy AddLog - use chat only for errors
		-- self:AddLog(formattedMessage, false, false)
		
		-- Output to chat for errors and critical issues only
		if level >= self.logLevel.ERROR and CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(self.name .. ': ' .. formattedMessage)
		end
	end
end

-- Convenience logging functions
function LibBinaryEncode:LogVerbose(message, ...)
	self:Log(self.logLevel.VERBOSE, message, ...)
end

function LibBinaryEncode:LogInfo(message, ...)
	self:Log(self.logLevel.INFO, message, ...)
end

function LibBinaryEncode:LogWarning(message, ...)
	self:Log(self.logLevel.WARNING, message, ...)
end

function LibBinaryEncode:LogError(message, ...)
	self:Log(self.logLevel.ERROR, message, ...)
end

function LibBinaryEncode:LogCritical(message, ...)
	self:Log(self.logLevel.CRITICAL, message, ...)
end

-- Function entry/exit tracing for debugging
function LibBinaryEncode:TraceFunction(functionName, parameters)
	if self.currentLogLevel <= self.logLevel.VERBOSE then
		local paramString = ""
		if parameters then
			local paramTable = {}
			for k, v in pairs(parameters) do
				table.insert(paramTable, k .. "=" .. tostring(v))
			end
			paramString = " (" .. table.concat(paramTable, ", ") .. ")"
		end
		self:LogVerbose("ENTER: " .. functionName .. paramString)
	end
end

function LibBinaryEncode:TraceReturn(functionName, returnValue)
	if self.currentLogLevel <= self.logLevel.VERBOSE then
		self:LogVerbose("EXIT: " .. functionName .. " -> " .. tostring(returnValue))
	end
end

-- Set logging level
function LibBinaryEncode:SetLogLevel(level)
	if level >= self.logLevel.VERBOSE and level <= self.logLevel.CRITICAL then
		self.currentLogLevel = level
	self:LogInfo(zo_strformat(GetString(SI_LBE_LOG_LEVEL_SET), level))
		return true
	else
	self:LogError(zo_strformat(GetString(SI_LBE_INVALID_LOG_LEVEL), tostring(level)))
		return false
	end
end

-- Set maximum recursion depth for schema processing
function LibBinaryEncode:SetMaxRecursionDepth(depth)
	if type(depth) == "number" and depth > 0 and depth <= 1000 then
		self.maxRecursionDepth = depth
	self:LogInfo(zo_strformat(GetString(SI_LBE_RECURSION_DEPTH_SET), depth))
		return true
	else
	self:LogError(zo_strformat(GetString(SI_LBE_INVALID_RECURSION_DEPTH), tostring(depth)))
		return false
	end
end

-- Constants
local BASE_64 = 6
local BASE_256 = 8
local SUPPORTED_BASES = {[64] = BASE_64, [256] = BASE_256}
local GLUE_CHARACTER = string.char(209, 132) -- Unicode 1092 (ф) - ASCII-safe definition
local MIN_SAFE_ASCII = 32
local MAX_SAFE_ASCII = 126

-- Error handling system with enhanced logging
local function HandleError(message, errorCallback)
	LibBinaryEncode:LogError(zo_strformat(GetString(SI_LBE_ERROR_OCCURRED), tostring(message)))
	
	if errorCallback and type(errorCallback) == "function" then
		errorCallback(message)
	else
		-- Fallback to chat system if available
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. message)
		end
	end
	return nil
end

--Pointer for decoding special positions
local charset_256_pointer = {
	[256]=0,[257]=1,[260]=2,[261]=3,[262]=4,[263]=5,[264]=6,[265]=7,[274]=8,[275]=9,
	[280]=10,[281]=11,[284]=12,[285]=13,[286]=14,[287]=15,[292]=16,[293]=17,[298]=18,[299]=19,
	[304]=20,[305]=21,[308]=22,[309]=23,[321]=24,[322]=25,[323]=26,[324]=27,[332]=28,[333]=29,
	[338]=30,[339]=31,[346]=127,[347]=128,[350]=129,[351]=130,[353]=132,[362]=133,[363]=134,
	[372]=135,[373]=136,[374]=137,[375]=138,[376]=139,[377]=140,[378]=141,[379]=142,[380]=143,[381]=144,
	[382]=145,[1040]=146,[1041]=147,[1042]=148,[1043]=149,[1044]=150,[1045]=151,[1046]=152,[1047]=153,[1048]=154,
	[1049]=155,[1050]=156,[1051]=157,[1052]=158,[1053]=159,[1054]=160,[1055]=162,[1057]=172,[1058]=173,
	[1059]=175,[1060]=184,[1061]=185,[1062]=186,[1063]=188,[1064]=190,[1065]=224,[1066]=170,[1067]=131
}	

--Custom special character set to handle 0x00-0x31, 0x7F-0x9F, several others being unusable 
--Characters 0-31: Special Unicode characters for control characters
--Characters 32-126: Standard ASCII (handled by string.char)
--Characters 127-255: Mix of Unicode and Cyrillic characters for extended range
local charset_256 = {
	-- Control character replacements (0-31) - ASCII-safe definitions
	[0]=string.char(196,128),string.char(196,129),string.char(196,132),string.char(196,133),string.char(196,134),string.char(196,135),string.char(196,136),string.char(196,137),string.char(196,146),string.char(196,147),string.char(196,152),string.char(196,153),string.char(196,156),string.char(196,157),string.char(196,158),string.char(196,159),
	string.char(196,164),string.char(196,165),string.char(196,170),string.char(196,171),string.char(196,176),string.char(196,177),string.char(196,180),string.char(196,181),string.char(197,129),string.char(197,130),string.char(197,131),string.char(197,132),string.char(197,140),string.char(197,141),string.char(197,146),string.char(197,147),
	
	-- Extended character replacements (127-255) - ASCII-safe definitions
	[127]=string.char(197,154),[128]=string.char(197,155),[129]=string.char(197,158),[130]=string.char(197,159),[131]=string.char(208,171),[132]=string.char(197,161),[133]=string.char(197,170),[134]=string.char(197,171),[135]=string.char(197,180),[136]=string.char(197,181),
	[137]=string.char(197,182),[138]=string.char(197,183),[139]=string.char(197,184),[140]=string.char(197,185),[141]=string.char(197,186),[142]=string.char(197,187),[143]=string.char(197,188),[144]=string.char(197,189),[145]=string.char(197,190),
	
	-- Cyrillic characters (146-160) - ASCII-safe definitions
	[146]=string.char(208,144),[147]=string.char(208,145),[148]=string.char(208,146),[149]=string.char(208,147),[150]=string.char(208,148),[151]=string.char(208,149),[152]=string.char(208,150),[153]=string.char(208,151),[154]=string.char(208,152),[155]=string.char(208,153),[156]=string.char(208,154),
	[157]=string.char(208,155),[158]=string.char(208,156),[159]=string.char(208,157),[160]=string.char(208,158),
	
	-- Mixed characters with original Latin-1 where safe - ASCII-safe definitions
	[161]=string.char(194,161),[162]=string.char(208,159),[163]=string.char(194,163),[164]=string.char(194,164),[165]=string.char(194,165),[166]=string.char(194,166),[167]=string.char(194,167),[168]=string.char(194,168),[169]=string.char(194,169),[170]=string.char(208,170),
	[171]=string.char(194,171),[172]=string.char(208,161),[173]=string.char(208,162),[174]=string.char(194,174),[175]=string.char(208,163),[176]=string.char(194,176),[177]=string.char(194,177),[178]=string.char(194,178),[179]=string.char(194,179),[180]=string.char(194,180),
	[181]=string.char(194,181),[182]=string.char(194,182),[183]=string.char(194,183),[184]=string.char(208,164),[185]=string.char(208,165),[186]=string.char(208,166),[187]=string.char(194,187),[188]=string.char(208,167),[189]=string.char(194,189),[190]=string.char(208,168),
	
	-- Standard Latin-1 continuation - ASCII-safe definitions
	[191]=string.char(194,191),[192]=string.char(195,128),[193]=string.char(195,129),[194]=string.char(195,130),[195]=string.char(195,131),[196]=string.char(195,132),[197]=string.char(195,133),[198]=string.char(195,134),[199]=string.char(195,135),[200]=string.char(195,136),
	[201]=string.char(195,137),[202]=string.char(195,138),[203]=string.char(195,139),[204]=string.char(195,140),[205]=string.char(195,141),[206]=string.char(195,142),[207]=string.char(195,143),[208]=string.char(195,144),[209]=string.char(195,145),[210]=string.char(195,146),
	[211]=string.char(195,147),[212]=string.char(195,148),[213]=string.char(195,149),[214]=string.char(195,150),[215]=string.char(195,151),[216]=string.char(195,152),[217]=string.char(195,153),[218]=string.char(195,154),[219]=string.char(195,155),[220]=string.char(195,156),
	[221]=string.char(195,157),[222]=string.char(195,158),[223]=string.char(195,159),[224]=string.char(208,169),[225]=string.char(195,161),[226]=string.char(195,162),[227]=string.char(195,163),[228]=string.char(195,164),[229]=string.char(195,165),[230]=string.char(195,166),
	[231]=string.char(195,167),[232]=string.char(195,168),[233]=string.char(195,169),[234]=string.char(195,170),[235]=string.char(195,171),[236]=string.char(195,172),[237]=string.char(195,173),[238]=string.char(195,174),[239]=string.char(195,175),[240]=string.char(195,176),
	[241]=string.char(195,177),[242]=string.char(195,178),[243]=string.char(195,179),[244]=string.char(195,180),[245]=string.char(195,181),[246]=string.char(195,182),[247]=string.char(195,183),[248]=string.char(195,184),[249]=string.char(195,185),[250]=string.char(195,186),
	[251]=string.char(195,187),[252]=string.char(195,188),[253]=string.char(195,189),[254]=string.char(195,190),[255]=string.char(195,191)
}
--disallowed due to secondary byte being non-breaking space
--à (00E0), Р (0420), Š (0160)

local charset_64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

local glue = GLUE_CHARACTER

local intToBin = SUPPORTED_BASES

--Converts binary to decimal
local function bin_dec(binStr)
	binStr = binStr:reverse()
	local sum = 0
	local len = binStr:len()
	for s = 1, len do
		sum = sum + binStr:sub(s,s) * (2^(s-1))  -- Use ^ operator instead of math.pow
	end
	return sum	
end

--Converts decimal to binary
local function dec_bin(decNum,base)
    local bits={}
    for b = base, 1, -1 do
        bits[b] = decNum % 2  -- LuaJIT optimizes % better than math.fmod
        decNum = math.floor((decNum - bits[b]) / 2)
    end
    return table.concat(bits)
end

--Checks if a value is true; allow global due to its usage scope
function IsTrue(val,strict)
	if (strict and (val == 1 or val == '1' or val == true)) or (not strict and (val ~= 0 and val ~= '0' and val ~= nil and val ~= '' and val ~= false)) then
		return true
	end
	return false
end

--For those that like consistency
function LibBinaryEncode:IsTrue(val,strict)
	return IsTrue(val,strict)
end

--Converts boolean value to a number
function NumBool(val,strict)
	return IsTrue(val,strict) and 1 or 0
end

--For those that like consistency
function LibBinaryEncode:NumBool(val,strict)
	return NumBool(val,strict)
end

--Converts string to table
function LibBinaryEncode:SplitString(inStr, sep)
	sep = sep or "([^%s])"
	local t={}
	for str in inStr:gmatch(sep) do
		t[#t+1] = str
	end
	return t
end

--Converts string to boolean table
function LibBinaryEncode:SplitBooleanString(inStr, sep)
	sep = sep or "([^%s])"
	local t={}
	for str in inStr:gmatch(sep) do
		t[#t+1] = IsTrue(str,true)
	end
	return t
end

--Pulls prefix,base from the global table
local function FetchPrefix(addonName,purpose)
	for index,data in pairs(LibBinaryEncode.prefix) do
		if data.addonName == addonName and data.purpose == purpose then
			return index,data.base,data.schema,data.schemaType
		end	
	end
	return false,nil,nil,nil
end

--Pulls list of prefixes from a specific addon
local function FetchPrefixTable(addonName)
	local tbl = {}
	for index,data in pairs(LibBinaryEncode.prefix) do
		if data.addonName == addonName or addonName == nil then
			tbl[index] = {["addonName"]=data.addonName,["purpose"]=data.purpose,["base"]=data.base,["schema"]=data.schema,["schemaType"]=data.schemaType}
		end	
	end
	return tbl
end

--Flatten 1D table for encoding within the constraints of the schema
local function FlattenTable1D(tbl,schemaTbl)
	local outTbl, tblKeys = {}, {}
	-- populate the table that holds the keys
	for k in pairs(tbl) do 
		table.insert(tblKeys, k) 
	end
	-- sort the keys
	table.sort(tblKeys)

	for _, k in ipairs(tblKeys) do
		if schemaTbl[k] ~= nil then
			outTbl[#outTbl+1] = NumBool(tbl[k],true)
		end	
	end
	return table.concat(outTbl)
end

--Flatten ND table for encoding within the constraints of the schema
local function FlattenTableND(tbl,schemaTbl) 
	local function NextDimension(tbl,schemaTbl)
		local outTbl, tblKeys = {}, {}
		-- populate the table that holds the keys
		for k in pairs(tbl) do 
			table.insert(tblKeys, k) 
		end
		-- sort the keys
		table.sort(tblKeys)        
        
		-- use the keys to retrieve the values in the sorted order
		for _, key in ipairs(tblKeys) do 
			if schemaTbl[key] ~= nil then
				if type(schemaTbl[key]) == 'table' then
					outTbl[#outTbl+1] = table.concat(NextDimension(tbl[key],schemaTbl[key]))
				-- boolean check in case of future boolean defaults
				elseif type(schemaTbl[key]) == 'number' or type(schemaTbl[key]) == 'boolean' then
					outTbl[#outTbl+1] = NumBool(tbl[key],true)
				end
			end
		end

		return outTbl
	end
    
	return table.concat(NextDimension(tbl,schemaTbl))
end

--determines flattening method
function LibBinaryEncode:FlattenTable(tbl,addonName,purpose)
	--validity check unnecessary due to function inaccessibility otherwise
	local prefix,base,schema,schemaType = FetchPrefix(addonName,purpose)
	
	if schemaType == 1 then
		return FlattenTable1D(tbl,schema)
	elseif schemaType == 2 then
		return FlattenTableND(tbl,schema)
	end	
end

--Populates replica of schema table (1D)
local function ExpandTable1D(binStr,schema)
	local outTbl, tblKeys = {}, {}
	-- populate the table that holds the keys
	for k in pairs(schema) do 
		table.insert(tblKeys, k) 
	end
	-- sort the keys
	table.sort(tblKeys)

	local strPos = 1
	for _, k in ipairs(tblKeys) do
		local c = binStr:sub(strPos,strPos)
		if #c > 0 then
			outTbl[k] = IsTrue(c)
			strPos = strPos+1
		else
			--the decoded data is too small for the schema; fill the remainder with placeholders
			outTbl[k] = false
		end	
	end
	return outTbl
end

--Populates replica of schema table (ND)
local function ExpandTableND(binStr,schema)
	-- CRITICAL FIX: Removed legacy AddLog calls that could cause issues
	-- LBE:AddLog('ExpandTableND',true)
	-- LBE:AddLog(binStr)
	
	-- CRITICAL FIX: Add recursion depth protection to prevent stack overflow
	local MAX_RECURSION_DEPTH = LibBinaryEncode.maxRecursionDepth or 50
	
	local function NextDimension(tbl,binStr,strPos,depth)	
		depth = depth or 0
		if depth > MAX_RECURSION_DEPTH then
			-- Prevent infinite recursion that could cause memory exhaustion
			local errorMsg = zo_strformat(GetString(SI_LBE_RECURSION_DEPTH_EXCEEDED), MAX_RECURSION_DEPTH, depth)
			LibBinaryEncode:LogError(errorMsg)
			
			-- Also notify via chat system for immediate user awareness
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_DATA_TRUNCATED_DEPTH))
			end
			
			return {}, strPos  -- Return empty table to prevent crash but continue processing
		end
		
		local outTbl, tblKeys = {}, {}
		-- populate the table that holds the keys
		for k in pairs(tbl) do 
			table.insert(tblKeys, k) 
	end
		-- sort the keys
		table.sort(tblKeys)
		
		-- use the keys to retrieve the value
		for index, key in ipairs(tblKeys) do 
			-- if value is a table, go down another dimension
			if type(tbl[key]) == 'table' then
				-- CRITICAL FIX: Removed legacy AddLog call
				-- LBE:AddLog('Next')
				outTbl[key], strPos = NextDimension(tbl[key],binStr,strPos,depth+1)  -- Pass incremented depth
			-- otherwise add the value to out
			else
				local c = binStr:sub(strPos,strPos)
				if #c > 0 then
					--create child
					outTbl[key] = IsTrue(c)
					-- CRITICAL FIX: Removed legacy AddLog call  
					-- LBE:AddLog('Value '..c)
					strPos = strPos+1
				else
					--the decoded data is too small for the schema; fill the remainder with placeholders
					outTbl[key] = false
					-- CRITICAL FIX: Removed legacy AddLog call
					-- LBE:AddLog('Short data')
				end
			end
		end
		
		return outTbl, strPos
	end

	return NextDimension(schema,binStr,1,0)  -- Start with depth 0
end

--Combines two 1D tables
function LibBinaryEncode:ConcatTables(tbl1, tbl2)
	local outTbl = {}
	for _,v in pairs(tbl1) do
		table.insert(outTbl,v)
	end
	for _,v in pairs(tbl2) do
		table.insert(outTbl,v)
	end
	return outTbl
end

--[[
Encodes data into a compressed string using Base64 or Base256 encoding

@param binStr (table|string|number) - Data to encode. Can be:
  - table: Array of boolean values or schema-compatible structure
  - string: Text string (converted to binary representation)
  - number: Numeric value (converted to string then binary)

@param addonName (string|nil) - Your add-on's name for prefix management
@param purpose (string|nil) - Purpose identifier for this data type
@param base (number|nil) - Encoding base (64 or 256). Defaults to 256
@param errorCallback (function|nil) - Optional error handler function

@return (string|nil) - Encoded string with optional prefix, or nil on error

Example:
  local encoded = LBE:Encode({true,false,true}, "MyAddon", "Settings", 64)
]]--
function LibBinaryEncode:Encode(binStr,addonName,purpose,base,errorCallback)
	-- Trace function entry
	self:TraceFunction("Encode", {
		dataType = type(binStr),
		addonName = addonName,
		purpose = purpose,
		base = base
	})
	
	-- Input validation
	if binStr == nil then
		self:LogError("Encode called with nil input data")
	return HandleError(GetString(SI_LBE_ENCODE_REQUIRES_INPUT), errorCallback)
	end
	
	-- Validate base parameter if provided
	if base ~= nil and not SUPPORTED_BASES[base] then
		self:LogError("Invalid base parameter", base)
	return HandleError(GetString(SI_LBE_ENCODE_INVALID_BASE), errorCallback)
	end
	
	-- Validate addon name and purpose if provided
	if (addonName ~= nil and purpose == nil) or (addonName == nil and purpose ~= nil) then
		self:LogError("Incomplete addon/purpose pair", addonName, purpose)
	return HandleError(GetString(SI_LBE_ENCODE_INCOMPLETE_PARAMS), errorCallback)
	end
	
	--Prepend prefix if it exists
	local prefix,schemaType = false,nil
	if addonName ~= nil and purpose ~= nil then
		prefix,base,_,schemaType = FetchPrefix(addonName,purpose)
	end
	local baseLen = BASE_256
	if base ~= nil and intToBin[base] ~= nil then
		baseLen = intToBin[base]
	end
	
	local temp = {}
	--Convert table to binary string
	if type(binStr) == 'table' then
		--use schema if applicable
		if schemaType ~= nil then
			binStr = LibBinaryEncode:FlattenTable(binStr,addonName,purpose)
		else
			for t=1,#binStr do
				temp[t] = LibBinaryEncode:NumBool(binStr[t],true)
			end
			binStr = table.concat(temp)
		end	
	--If passed as a number, convert it to a text string of the number
	elseif type(binStr) == 'number' or type(binStr) == 'string' then
		binStr = tostring(binStr)
		
		-- Performance optimization: pre-allocate table size and optimize memory usage
		local strLen = binStr:len()
		temp = {}  -- Clear any previous contents
		for t=1,strLen do
	    	temp[t] = LibBinaryEncode:NumBool(binStr:sub(t,t),true)
		end
		binStr = table.concat(temp)
		temp = nil  -- Allow garbage collection of temporary table		
	end
	local enStr = {} 
	
	--Ensure length, pad right unlike math
	local binLen = binStr:len()
	local padLen = baseLen - (binLen % baseLen)  -- LuaJIT optimizes % better than math.fmod
	if padLen == baseLen then padLen = 0 end
	
	-- Performance optimization: use string concatenation for padding
	if padLen > 0 then
		binStr = binStr .. string.rep("0", padLen)
		binLen = binStr:len()  -- Update length after padding
	end
	
	local charPos = 0
	--Base 256
	if baseLen == BASE_256 then
		for e=1, binLen-(baseLen-1), baseLen do
			charPos = bin_dec(binStr:sub(e,e+(baseLen-1)))
			--Handle special substitutions
			if charPos < MIN_SAFE_ASCII or charPos > MAX_SAFE_ASCII then
				enStr[#enStr+1] = charset_256[charPos]
			else	
				enStr[#enStr+1] = string.char(charPos)
			end
		end
	--Base 64	
	elseif baseLen == BASE_64 then
		for e=1, binLen-(baseLen-1), baseLen do
			charPos = bin_dec(binStr:sub(e,e+(baseLen-1)))
			enStr[#enStr+1] = charset_64:sub(charPos+1,charPos+1)
		end	
	end

	local result
	if prefix ~= false then
		result = prefix..glue..table.concat(enStr)..padLen
		self:LogInfo("Encode successful with prefix", "length=" .. #result)
	else
		result = table.concat(enStr)..padLen
		self:LogInfo("Encode successful without prefix", "length=" .. #result)
	end
	
	self:TraceReturn("Encode", "string[" .. #result .. "]")
	return result
end	

--Alias 64 encode
function LibBinaryEncode:Encode64(binStr,addonName,purpose)
	return LibBinaryEncode:Encode(binStr,addonName,purpose,64)
end

--Decodes binary string to string
function LibBinaryEncode:DecodeToString(baseStr,addonName,purpose,base,errorCallback)
	-- Trace function entry
	self:TraceFunction("DecodeToString", {
		dataLength = baseStr and #baseStr or 0,
		addonName = addonName,
		purpose = purpose,
		base = base
	})
	
	-- Input validation
	if baseStr == nil or baseStr == "" then
		self:LogError("DecodeToString called with empty input")
	return HandleError(GetString(SI_LBE_DECODE_REQUIRES_INPUT), errorCallback)
	end
	
	-- Validate base parameter if provided
	if base ~= nil and not SUPPORTED_BASES[base] then
		self:LogError("Invalid base parameter in DecodeToString", base)
	return HandleError(GetString(SI_LBE_DECODE_INVALID_BASE), errorCallback)
	end
	
	-- Validate addon name and purpose consistency
	if (addonName ~= nil and purpose == nil) or (addonName == nil and purpose ~= nil) then
		self:LogError("Incomplete addon/purpose pair in DecodeToString", addonName, purpose)
	return HandleError(GetString(SI_LBE_DECODE_INCOMPLETE_PARAMS), errorCallback)
	end
	
	--Remove prefix and fetch base
	local prefix = false
	if addonName ~= nil and purpose ~= nil then
		prefix,base = FetchPrefix(addonName,purpose)
		if prefix ~= false then
			baseStr = baseStr:gsub("^"..prefix:gsub("%%","%%%%"):gsub("%.","%%.")..glue,"")
		end	
	end	
 
	local baseLen = BASE_256
	if base ~= nil and intToBin[base] ~= nil then
		baseLen = intToBin[base]
	end

	if type(baseStr) == "number" then
		baseStr = tostring(baseStr)
	elseif type(baseStr) ~= "string" then
		return
	end
	local deStr = {} 


	--Remove pad length
	local padLen = tonumber(baseStr:sub(-1))
	if padLen == nil then 
		padLen = 0 
	end
	baseStr = baseStr:sub(1,-2)
	
	
	local char1 = nil
	local preNum = 0
	--Base 256
	if baseLen == BASE_256 then
		--Skips a byte after dealing with unicode
		local skip = false
		local baseLen_local = baseStr:len()
		for c=1, baseLen_local do
			if not skip then
				char1 = baseStr:byte(c)
				local char2 = nil
				if baseStr:byte(c) >= 194 then
					char1, char2 = baseStr:byte(c, c+1)
					skip = true
				end	
				if char2 == nil then
					deStr[#deStr+1] = dec_bin(char1,baseLen)
				else
					preNum = 0
					--194 starts at 0xA0
					if char1 >= 194 then
						preNum = char2+((char1-194)*64)
					end	
					--Use the pointer table to find the imitated value
					if charset_256_pointer[preNum] ~= nil then
						deStr[#deStr+1] = dec_bin(charset_256_pointer[preNum],baseLen)
					else
						deStr[#deStr+1] = dec_bin(preNum,baseLen)
					end	
				end	
			else
				skip = false
			end	
		end
	--Base 64	
	elseif baseLen == BASE_64 then
		local baseLen_local = baseStr:len()
		for c=1, baseLen_local do
			char1 = baseStr:sub(c,c)
			local charPos = charset_64:find(char1)
			if charPos == nil then
				break
			else
				deStr[#deStr+1] = dec_bin(charPos-1,baseLen)
			end
		end
	end
	
	--handle check digit and excess
	local outData = table.concat(deStr)	
	if padLen ~= 0 then
		outData = outData:sub(1,-(padLen+1))
	end
	
	self:LogInfo("DecodeToString successful", "outputLength=" .. #outData)
	self:TraceReturn("DecodeToString", "string[" .. #outData .. "]")
	return outData
end

--Decode to table
function LibBinaryEncode:DecodeToTable(baseStr,addonName,purpose,base)
	-- Trace function entry
	self:TraceFunction("DecodeToTable", {
		dataLength = baseStr and #baseStr or 0,
		addonName = addonName,
		purpose = purpose,
		base = base
	})
	
	local binStr = LibBinaryEncode:DecodeToString(baseStr,addonName,purpose,base)
	local outTbl = {}
	--check for schema
	local prefix,fetchedBase,schema,schemaType = false,nil,nil,nil
	if addonName ~= nil and purpose ~= nil then
		prefix,fetchedBase,schema,schemaType = FetchPrefix(addonName,purpose)
		self:LogVerbose("Schema found", "type=" .. tostring(schemaType))
	end
	--if schema exists, convert data into schema
	if schemaType == 1 then
		self:LogVerbose("Using ExpandTable1D")
		local result = ExpandTable1D(binStr,schema)
		self:TraceReturn("DecodeToTable", "1D table")
		return result
	elseif schemaType == 2 then
		self:LogVerbose("Using ExpandTableND")
		local result = ExpandTableND(binStr,schema)
		self:TraceReturn("DecodeToTable", "ND table")
		return result
	end
	
	local result = LibBinaryEncode:SplitBooleanString(binStr)
	self:LogInfo("DecodeToTable successful", "booleanArray[" .. #result .. "]")
	self:TraceReturn("DecodeToTable", "boolean array[" .. #result .. "]")
	return result
end

--Alias decode to table
function LibBinaryEncode:Decode(baseStr,addonName,purpose,base)
	return LibBinaryEncode:DecodeToTable(baseStr,addonName,purpose,base)
end

--Alias 64 decode
function LibBinaryEncode:Decode64(baseStr,addonName,purpose)
	return LibBinaryEncode:DecodeToTable(baseStr,addonName,purpose,64)
end


function LibBinaryEncode:DecodeToString64(baseStr,addonName,purpose)
	return LibBinaryEncode:DecodeToString(baseStr,addonName,purpose,64)
end

-- merge two tables into one dataset by overwriting where they share indexes (works with any values, not just binary)
function LibBinaryEncode:MergeTables(origin, target)
	if type(target) ~= 'table' then 
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_MERGE_REQUIRES_TABLE))
		end
		return false
	end	
	if type(origin) ~= 'table' or origin == {} then return target end

	for k, v in pairs(origin) do
		if type(v or false) == "table" and type(target[k] or false) == "table" then
			target[k] = LibBinaryEncode:MergeTables(v, target[k])
		else
			target[k] = v
		end
	end
	
	return target
end

--Convert auto-index to schema-ready (1D only)
function LibBinaryEncode:ConvertTable(tbl)
	local outTbl = {}
	for i,d in pairs(tbl) do
		outTbl[d] = 0
	end
	return outTbl
end

local function CloneSchema1D(schema)
	local outTbl = {}
	
	for i,d in pairs(schema) do
		outTbl[i] = false
	end
	
	return outTbl
end

local function CloneSchemaND(schema)
	-- CRITICAL FIX: Removed legacy AddLog call
	-- LBE:AddLog('CloneSchemaND')
	local function NextDimension(tbl)
		local outTbl = {}
		for index, data in pairs(tbl) do
			if type(data) == 'table' then
				outTbl[index] = NextDimension(data)
			else	
				outTbl[index] = false
			end
		end
		
		return outTbl
	end
	
	return NextDimension(schema)
end

--create a copy of a schema
function LibBinaryEncode:CloneSchema(addonName,purpose)
	-- CRITICAL FIX: Removed legacy AddLog call
	-- LBE:AddLog('CloneSchema '..purpose)
	if addonName == nil or purpose == nil then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_CLONE_REQUIRES_PARAMS))
		end
		return false
	end

	-- fetch schema to determine which conversion method to use
	local index,base,schema,schemaType = FetchPrefix(addonName,purpose)
	
	if index == false then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_CLONE_REQUIRES_EXISTING))
		end
		return false
	end
	
	if schemaType == 1 then
		return CloneSchema1D(schema)
	elseif schemaType == 2 then
		return CloneSchemaND(schema)
	end	
	
	return false
end

local function ConvertSchema1D(tbl,schema)
	local outTbl = {}
	
	for index, data in pairs(schema) do
		--do not use ternary
		--add the data to the new table if it exists
		if tbl[index] ~= nil then
			outTbl[index] = tbl[index]
		--otherwise use placeholder data
		else
			outTbl[index] = false
		end
	end
	
	return outTbl
end

local function ConvertSchemaND(tbl,schema)
	local function NextDimension(tbl,schemaTbl)
		local outTbl = {}
		for index, data in pairs(schemaTbl) do
			-- if data is a table, go deeper
			if type(data) == 'table' then
				if type(tbl) == 'boolean' then
					outTbl[index] = NextDimension({},data)
				elseif type(tbl) == 'table' then
					outTbl[index] = NextDimension(tbl[index],data)
				end	
			else
				-- if data is defined in table, write it
				if tbl ~= nil then
					if type(tbl) == 'boolean' then
						outTbl[index] = tbl
					elseif type(tbl) == 'table' then
						outTbl[index] = tbl[index]
					end
				else
					outTbl[index] = false
				end
			end
		end
		
		return outTbl
	end

	return NextDimension(tbl,schema)
end

--Converts a table into another schema (must be the same dimension count)
function LibBinaryEncode:ConvertSchema(tbl,addonName,purpose)
	if type(tbl) ~= 'table' then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_CONVERT_REQUIRES_TABLE))
		end
		return false
	end
	
	if addonName == nil or purpose== nil then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_CONVERT_REQUIRES_SCHEMA))
		end
		return false
	end
	
	-- fetch schema to determine which conversion method to use
	local index,base,schema,schemaType = FetchPrefix(addonName,purpose)
	
	if index == false then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_CONVERT_REQUIRES_EXISTING))
		end
		return false
	end
	
	if schemaType == 1 then
		return ConvertSchema1D(tbl,schema)
	elseif schemaType == 2 then
		return ConvertSchemaND(tbl,schema)
	end

	return false
end

--Converts a table into a schema table
local function ExtractSchema(tbl) 
	if type(tbl) == 'table' then
		local function NextDimension(tbl,oneD,ND)
			local outTbl = {}
			for index, data in pairs(tbl) do
				if type(data) == 'table' then
					ND = ND+1
					outTbl[index] = NextDimension(data,oneD,ND)
				else
					oneD = oneD + 1
					outTbl[index] = 0
				end
			end
		
			return outTbl, oneD, ND
		end
		
		local outTbl, oneD, ND = NextDimension(tbl,0,0)
		
		--ensure this isn't an empty table
		if (oneD+ND) == 0 then
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_SCHEMA_NO_EMPTY_TABLES))
			end
			return		
		end
		--default to N dimensions
		return outTbl, (ND > 0 and 2 or 1)
	else
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_SCHEMA_REQUIRES_TABLE))
		end
	end
	return nil,nil
end 

--[[
Registers a prefix for organized encoding/decoding of multiple data types

@param prefix (string) - Unique prefix string to identify this data type
@param addonName (string) - Your add-on's name
@param purpose (string) - Descriptive purpose for this data type
@param base (number|nil) - Encoding base (64 or 256). Defaults to 256
@param schema (table|nil) - Optional schema table defining data structure

@return (boolean) - true if prefix was registered successfully, false otherwise

Schema examples:
  1D: {setting1=false, setting2=false, setting3=false}
  2D: {player={name=false, level=false}, guild={name=false, size=false}}

Example:
  LBE:DefinePrefix("~1", "MyAddon", "Settings", 64, {option1=false, option2=false})
]]--
function LibBinaryEncode:DefinePrefix(prefix,addonName,purpose,base,schema)
	-- Trace function entry
	self:TraceFunction("DefinePrefix", {
		prefix = prefix,
		addonName = addonName,
		purpose = purpose,
		base = base,
		hasSchema = schema ~= nil
	})
	
	if addonName == nil or addonName == true or addonName == false then
		self:LogError("DefinePrefix called without addon name")
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PREFIX_REQUIRES_ADDON))
		end
		return false
	end	
	if purpose == nil or purpose == true or purpose == false then
		self:LogError("DefinePrefix called without purpose", addonName)
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PREFIX_REQUIRES_PURPOSE))
		end
		return false
	end
	--check if base is in list of allowed bases
	if base == nil then
		base = 256
	else
		local base_found = false
		for i,d in pairs(intToBin) do
			if i == base then
				base_found = true
				break
			end	
		end	
		if not base_found then
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PREFIX_REQUIRES_VALID_BASE))
			end
			return false
		end
	end
	--check for and parse schema
	local schemaTable, schemaType = {}, nil
	if schema ~= nil then
		local extractedSchema, extractedType = ExtractSchema(schema)
		if extractedSchema ~= nil then
			schemaTable, schemaType = extractedSchema, extractedType
		else
			return false
		end
	end
	if prefix == nil or prefix == false then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PREFIX_REQUIRED))
		end
		return false
	elseif type(tonumber(prefix)) == "number" then
		if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
			CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PREFIX_NON_NUMERIC))
		end
	else
		--check if in use	
		if LibBinaryEncode.prefix[prefix] ~= nil then
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. zo_strformat(GetString(SI_LBE_PREFIX_MUST_BE_UNIQUE), prefix, LibBinaryEncode.prefix[prefix].addonName, addonName))
			end
			return false
		else
			--not in use, but check if it is a repeat purpose for this addon
			if FetchPrefix(addonName,purpose) == false then
				LibBinaryEncode.prefix[prefix] = {["addonName"]=addonName,["purpose"]=purpose,["base"]=base,["schema"]=schemaTable,["schemaType"]=schemaType}
				self:LogInfo(GetString(SI_LBE_PREFIX_REGISTERED), "addon=" .. addonName, "purpose=" .. purpose, "prefix=" .. prefix)
				self:TraceReturn("DefinePrefix", "true")
				return true
			else
				self:LogWarning("Duplicate purpose for addon", addonName, purpose)
				if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
					CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. GetString(SI_LBE_PURPOSE_MUST_BE_UNIQUE))
				end
				return false
			end	
		end	
	end
end

--Parses a body of text to find encoded data
function LibBinaryEncode:Parse(txtStr,addonName,purpose,dataToString,firstOnly)
	--create a table of all text strings
	local orgData = LibBinaryEncode:SplitString(txtStr,"%S+")
	local outputData = {}
	
	local prefixes = {}
	--addon and purpose defined, only return this prefix
	if addonName ~= nil and purpose ~= nil then
		local prefix,base,schema,schemaType = FetchPrefix(addonName,purpose)
		if prefix ~= false then
			prefixes[prefix] = {["addonName"]=addonName,["purpose"]=purpose,["base"]=base,["schema"]=schema,["schemaType"]=schemaType}
		else
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. zo_strformat(GetString(SI_LBE_PARSE_NONEXISTENT_COMBO), addonName, purpose))
			end
			return {}
		end	
	--addon defined, return any from this	
	elseif addonName ~= nil then
		prefixes = FetchPrefixTable(addonName)
		if next(prefixes) == nil then
			if CHAT_SYSTEM and LibBinaryEncode.config.showChatMessages then
				CHAT_SYSTEM:AddMessage(LibBinaryEncode.name .. ': ' .. zo_strformat(GetString(SI_LBE_PARSE_NONEXISTENT_ADDON), addonName))
			end
			return {}
		end	
	end
		
	for idx, data in pairs(orgData) do
		--check for this prefix on each string
		for index,pfxData in pairs(addonName ~= nil and prefixes or LibBinaryEncode.prefix) do
			if data:find(index,1,true) == 1 then
				local outData = nil
				if dataToString then
					outData = LibBinaryEncode:DecodeToString(data,pfxData.addonName,pfxData.purpose)
				else
					outData = LibBinaryEncode:Decode(data,pfxData.addonName,pfxData.purpose)
				end
				outputData[#outputData+1] = {["data"]=outData,["addonName"]=pfxData.addonName,["purpose"]=pfxData.purpose,["prefix"]=index,["base"]=pfxData.base,["schema"]=pfxData.schema,["schemaType"]=pfxData.schemaType}
				if firstOnly then
					return outputData
				end
			end
		end
	end	
	
	return outputData
end

--Parses the decoded data to a string
function LibBinaryEncode:ParseDataToString(txtStr,addonName,purpose)
	return LibBinaryEncode:Parse(txtStr,addonName,purpose,true)
end

--Alias
function LibBinaryEncode:ParseDataToTable(txtStr,addonName,purpose)
	return LibBinaryEncode:Parse(txtStr,addonName,purpose,false)
end

--Only parses the first prefix encountered
function LibBinaryEncode:ParseFirst(txtStr,addonName,purpose,dataToString)
	return LibBinaryEncode:Parse(txtStr,addonName,purpose,dataToString,true)
end

--Alias
function LibBinaryEncode:ParseFirstDataToTable(txtStr,addonName,purpose)
	return LibBinaryEncode:Parse(txtStr,addonName,purpose,false,true)
end

--Only parses the first prefix encountered to a string
function LibBinaryEncode:ParseFirstDataToString(txtStr,addonName,purpose)
	return LibBinaryEncode:Parse(txtStr,addonName,purpose,true,true)
end

--Parses under the assumption of the return value being of the desired schema and trusting that it will be without confirming (e.g. from a saved var)
function LibBinaryEncode:ParseTrusted(txtStr,addonName,purpose)
	if addonName == nil or purpose == nil then return {} end
	-- only allow string value
	if txtStr ~= nil and type(txtStr) == 'string' then
		--allow for the possibility of a previous version being found
		local temp = LibBinaryEncode:ParseFirst(txtStr,addonName)
		--something found
		if temp and temp[1] then
			--current version found
			if temp[1].purpose == purpose then
				return temp[1].data
			--old version found, attempt to convert it to the current schema	
			else
				return LibBinaryEncode:ConvertSchema(temp[1].data,addonName,purpose)
			end
		--nothing found, use a fresh copy of the current schema	
		else
			return LibBinaryEncode:CloneSchema(addonName,purpose)
		end
	--otherwise replace it with the current schema
	else
		return LibBinaryEncode:CloneSchema(addonName,purpose)
	end	
end

function LibBinaryEncode:AddLog(data,newTable,newSession)
	-- CRITICAL FIX: Disabled to prevent memory leaks and system crashes
	-- The original logging system caused unbounded SavedVars growth leading to:
	-- - Memory exhaustion with multiple characters
	-- - Large SavedVars files (potentially gigabytes)
	-- - System instability and crashes
	-- - Game reboots under memory pressure
	return  -- No-op to prevent memory accumulation
end

function LibBinaryEncode.OnAddOnLoaded(eventCode,addOnName)
	if addOnName ~= LibBinaryEncode.name then return end
	
	-- Check API compatibility
	local currentGameAPI = GetAPIVersion()
	if LibBinaryEncode.apiVersion and currentGameAPI < LibBinaryEncode.apiVersion then
		LibBinaryEncode:Log(LibBinaryEncode.logLevel.WARNING, 
			zo_strformat(GetString(SI_LBE_API_COMPATIBILITY_WARNING), LIBRARY_NAME, LibBinaryEncode.apiVersion, currentGameAPI))
	end
	
	-- Initialize LibDebugLogger integration
	InitializeDebugLogger()
	
	-- CRITICAL FIX: Do not create SavedVars for legacy logging system
	-- The legacy logging system has been disabled to prevent memory leaks
	-- LibBinaryEncode.Log = ZO_SavedVars:NewAccountWide('LBE_LOG', 1, {})
	-- if LibBinaryEncode.Log.messages == nil then LibBinaryEncode.Log.messages = {} end
	
	-- Log startup information using the safe modern logging system
	LibBinaryEncode:LogInfo(zo_strformat(GetString(SI_LBE_LIBRARY_LOADED), LIBRARY_NAME, (LibBinaryEncode.versionString or LibBinaryEncode.version), (LibBinaryEncode.apiVersion or "unknown")))
	LibBinaryEncode:LogInfo(zo_strformat(GetString(SI_LBE_DEBUG_LOGGER_STATUS), tostring(LibBinaryEncode.debugLogger ~= nil)))
	LibBinaryEncode:LogInfo(GetString(SI_LBE_LEGACY_LOGGING_DISABLED))
	
	-- Do not call the disabled legacy logging function
	-- LibBinaryEncode:AddLog('LBE Loaded',true,true)
	
	-- Register slash command for setting log level (after localization is loaded)
	SLASH_COMMANDS = SLASH_COMMANDS or {}
	if SLASH_COMMANDS["/lbe_log"] == nil then
		SLASH_COMMANDS["/lbe_log"] = function(arg)
		local levels = {
			VERBOSE = 1, INFO = 2, WARNING = 3, ERROR = 4, CRITICAL = 5,
			["1"] = 1, ["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5
		}
		local input = arg and arg:match("%S+") or nil
		local level = input and levels[input:upper()]
		if level then
			LibBinaryEncode:SetLogLevel(level)
			local message = GetString(SI_LBE_LOG_LEVEL_CHANGED)
			if message and message ~= "" then
				d(zo_strformat(message, LIBRARY_NAME, input and input:upper() or "UNKNOWN", level))
			else
				-- Fallback if localization fails
				d(LIBRARY_NAME .. " log level set to " .. (input and input:upper() or "UNKNOWN") .. " (" .. level .. ")")
			end
		else
			local usage = GetString(SI_LBE_COMMAND_USAGE)
			if usage and usage ~= "" then
				d(usage)
			else
				-- Fallback if localization fails
				d("Usage: /lbe_log [VERBOSE|INFO|WARNING|ERROR|CRITICAL|1-5]")
			end
		end
		end
	end
	
	EVENT_MANAGER:UnregisterForEvent(LibBinaryEncode.name, EVENT_ADD_ON_LOADED)
end

-- Always register for add-on loaded event (legacy logger flag no longer controls this)
EVENT_MANAGER:RegisterForEvent(LibBinaryEncode.name, EVENT_ADD_ON_LOADED, LibBinaryEncode.OnAddOnLoaded)