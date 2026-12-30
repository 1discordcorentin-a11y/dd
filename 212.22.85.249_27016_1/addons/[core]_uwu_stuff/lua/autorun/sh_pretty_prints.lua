-- oink.industries
-- lua source: addons/[core]_uwu_stuff/lua/autorun/sh_pretty_prints.lua
ChuPrettyPrints = ChuPrettyPrints or {}

ChuPrettyPrints.COLOR_DECORATOR = Color(255, 255, 255)
ChuPrettyPrints.COLOR_TIMESTAMP = Color(120, 120, 120)

ChuPrettyPrints.COLOR_FUNC_C = Color(255, 155, 155)
ChuPrettyPrints.COLOR_FUNC_ANONYMOUS = Color(155, 155, 155)

ChuPrettyPrints.COLOR_MSG_DEBUG = Color(220, 150, 220)
ChuPrettyPrints.COLOR_MSG_INFO = Color(200, 200, 200)
ChuPrettyPrints.COLOR_MSG_WARN = Color(240, 220, 200)
ChuPrettyPrints.COLOR_MSG_ERROR = Color(255, 160, 160)

ChuPrettyPrints.Inline = ChuPrettyPrints.Inline == true -- Default: false
ChuPrettyPrints.ExperimentalAutoClose = ChuPrettyPrints.ExperimentalAutoClose == true -- Default: false

---@type "round"|"line"|"thinline"
ChuPrettyPrints.BorderStyle = ChuPrettyPrints.BorderStyle or "thinline"

---@type "level"|"function"|"source"
ChuPrettyPrints.BorderColor = ChuPrettyPrints.BorderColor or "source"

---@class ChuPrettyPrints.BorderStyle
---@field Start string
---@field Center string
---@field End string

---@type { [string]: ChuPrettyPrints.BorderStyle }
ChuPrettyPrints.BorderStyles = {
	round = {
		Start = "╭",
		Center = "┊",
		End = "╰┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄",
	},
	line = {
		Start = "▄",
		Center = "█",
		End = "▀",
	},
	thinline = {
		Start = "▖",
		Center = "▌",
		End = "▘",
	},
}

---@type { [string]: Color }
ChuPrettyPrints.COLOR_VALUE_TYPE = {
	["nil"] = Color(255, 0, 0),
	number = Color(240, 190, 110),
	boolean = Color(110, 210, 240),
	Entity = Color(150, 190, 180),
	Player = Color(90, 190, 160),
}

---@type { [string]: fun(v: any): string }
ChuPrettyPrints.FORMAT_VALUE_TYPE = {
	["nil"] = function()
		return "nil"
	end,
	Player = function(v)
		if not IsValid(v) then
			return "[NULL Player]"
		end

		---@cast v Player
		return string.format("%s [#%d %s]", v:Nick(), v:UserID(), v:SteamID64())
	end,
}

-- ChuPrettyPrints.FORMAT_VALUE_TYPE.Entity
do
	local PLAYER_FORMATTER = ChuPrettyPrints.FORMAT_VALUE_TYPE.Player

	function ChuPrettyPrints.FORMAT_VALUE_TYPE.Entity(v)
		---@cast v Entity
		if v:IsPlayer() then
			return PLAYER_FORMATTER(v)
		end

		if not IsValid(v) then
			return "[NULL Entity]"
		end

		return string.format("%s [#%d]", v:GetClass(), v:EntIndex())
	end
end

---@class ChuPrettyPrints.SourceColorData
---@field Color Color
---@field Functions { [string]: Color }
---@field FunctionCount integer

---@type { [string]: ChuPrettyPrints.SourceColorData } # [addon].Functions[func name] = Color
ChuPrettyPrints.AddonColors = {}

---@type integer
ChuPrettyPrints.AddonsCount = 0

---@type { [string]: ChuPrettyPrints.SourceColorData } # [src file].Functions[func name] = Color
ChuPrettyPrints.SourceColors = {}

---@type integer
ChuPrettyPrints.SourcesCount = 0

---@param filePath string
---@param addon? string
---@return ChuPrettyPrints.SourceColorData
function ChuPrettyPrints:GetOrCacheFilePath(filePath, addon)
	---@type ChuPrettyPrints.SourceColorData?
	local colorData = addon and self.AddonColors[addon] or self.SourceColors[filePath]

	if not colorData then
		local count = addon and self.AddonsCount or self.SourcesCount

		---@type ChuPrettyPrints.SourceColorData
		colorData = {
			Color = HSVToColor((count * 15) % 360, 0.6, 0.8),
			Functions = {},
			FunctionCount = 0,
		}

		if addon then
			self.AddonColors[addon] = colorData
			self.AddonsCount = count + 1
		else
			self.SourceColors[filePath] = colorData
			self.SourcesCount = count + 1
		end
	end

	return colorData
end

---@param filePath string
---@param addon? string
---@param funcName? string
---@param lineFrom integer
---@param lineTo integer
---@return Color
function ChuPrettyPrints:GetOrCacheFunctionColor(filePath, addon, funcName, lineFrom, lineTo)
	if filePath == "=[C]" then
		return self.COLOR_FUNC_C
	end

	if not funcName or funcName == "" then
		funcName = string.format("<anon>:%d-%d", lineFrom, lineTo)
	end

	local colorData = self:GetOrCacheFilePath(filePath, addon)

	local funcColor = colorData.Functions[funcName]

	if not funcColor then
		funcColor = HSVToColor((colorData.FunctionCount * 15) % 360, 1, 1)
		colorData.Functions[funcName] = funcColor

		colorData.FunctionCount = colorData.FunctionCount + 1
	end

	return funcColor
end

---@param filePath string
---@param addon? string
---@param funcName? string
---@param lineFrom integer
---@param lineTo integer
---@return Color sourceColor
---@return Color funcColor
function ChuPrettyPrints:GetOrCacheFilePathAndFunctionColors(filePath, addon, funcName, lineFrom, lineTo)
	local colorData = self:GetOrCacheFilePath(filePath, addon)
	local funcColor = self:GetOrCacheFunctionColor(filePath, addon, funcName, lineFrom, lineTo)

	return colorData.Color, funcColor
end

---@param src string
---@return string filePath
---@return string? addon
function ChuPrettyPrints:NormalizeSource(src)
	local addon, filePath = string.match(src, "^@addons/([^/]+)/lua/.+/(.+)%.lua$")

	if not addon or not filePath then
		filePath = string.match("^@lua/.+/(.+)%.lua$", src)

		return filePath or src, nil
	end

	return filePath, addon
end

---@param ... any
---@return Color
function ChuPrettyPrints:DetermineColorLevel(...)
	for i = 1, select("#", ...) do
		local v = select(i, ...)

		if type(v) == "string" then
			local strLower = v:lower()

			if strLower:find("debug", 1, true) or strLower:find("test", 1, true) or strLower:find("bug", 1, true) then
				return self.COLOR_MSG_DEBUG
			elseif
				strLower:find("err", 1, true)
				or strLower:find("emergency", 1, true)
				or strLower:find("!", 1, true)
			then
				return self.COLOR_MSG_ERROR
			elseif strLower:find("warn", 1, true) or strLower:find("?", 1, true) then
				return self.COLOR_MSG_WARN
			end
		end
	end

	return self.COLOR_MSG_INFO
end

if SERVER then
	function ChuPrettyPrints:ServerLog(fullSource, args)
		ServerLog(table.concat(table.Add({ ("%q\n"):format(fullSource) }, args), ""))
	end
end

local prevFullSource, prevSource, prevFunc, prevBorderColor
local prevHadEndLine = true

local svLogArgs = {}

---@param separator string
---@param putEndLine boolean
---@param raw boolean
---@param ... any
function ChuPrettyPrints:PrettyPrint(separator, putEndLine, raw, ...)
	local callee = assert(debug.getinfo(3))

	local fullSource

	local hasHeader = false

	if callee.name ~= "=[C]" then
		fullSource = string.format(
			"%s@%s:%d-%d",
			callee.source,
			tostring(callee.name),
			callee.linedefined,
			callee.lastlinedefined
		)
	end

	local filePath, addon = self:NormalizeSource(callee.source)

	local srcColor, fnColor = self:GetOrCacheFilePathAndFunctionColors(
		filePath,
		addon,
		callee.name,
		callee.linedefined,
		callee.lastlinedefined
	)
	local levelColor = self:DetermineColorLevel(...)

	local borderStyle = not self.Inline and self.BorderStyles[self.BorderStyle] or nil
	local borderColor

	if self.BorderColor == "level" then
		borderColor = levelColor
	elseif self.BorderColor == "function" then
		borderColor = fnColor
	elseif self.BorderColor == "source" then
		borderColor = srcColor
	end

	local isNewSource = fullSource ~= prevFullSource

	if isNewSource then
		hasHeader = true

		if not self.Inline then
			if prevFullSource ~= nil then
				self._OldMsgC(prevBorderColor, borderStyle.End .. "\n")
			end

			self._OldMsgC(borderColor, borderStyle.Start .. " ")
		end

		self._OldMsgC(self.COLOR_TIMESTAMP, string.format("%s.%02d ", os.date("%H:%M:%S"), (os.clock() % 1) * 100))

		if addon then
			self._OldMsgC(srcColor, addon .. " ")
		end

		self._OldMsgC(srcColor, filePath)
	end

	local isNewFunc = prevFunc ~= callee.func

	if isNewFunc then
		if not self.Inline and not hasHeader then
			if prevFullSource ~= nil then
				self._OldMsgC(prevBorderColor, borderStyle.End .. "\n")
			end

			self._OldMsgC(borderColor, self.BorderStyles[self.BorderStyle].Start)
		end

		hasHeader = true

		self._OldMsgC(levelColor, "@")

		local fnName = callee.name

		if not fnName or fnName == "" then
			fnName = "<anon>"
		end

		self._OldMsgC(fnColor, string.format("%s:%d-%d", fnName, callee.linedefined, callee.lastlinedefined))
	end

	if not self.Inline then
		if hasHeader then
			self._OldMsgN("")
		end

		if prevHadEndLine then
			self._OldMsgC(borderColor, borderStyle.Center .. "   ")
		end
	end

	if SERVER and (isNewFunc or isNewSource) then
		table.insert(svLogArgs, "\n")

		self:ServerLog(fullSource, svLogArgs)

		svLogArgs = {}
	end

	local argc = select("#", ...)

	if raw then
		self._OldMsgC(levelColor, ...)
	end

	if not raw or SERVER then
		for i = 1, argc do
			local v = select(i, ...)
			local t = type(v)
			local fmt = self.FORMAT_VALUE_TYPE[t]

			local fmtVal

			if fmt then
				fmtVal = fmt(v)
			else
				fmtVal = tostring(v)
			end

			if not raw then
				local color = self.COLOR_VALUE_TYPE[t] or levelColor

				self._OldMsgC(color, separator .. fmtVal)
			end

			if SERVER and not IsColor(v) then
				table.insert(svLogArgs, fmtVal)

				if i ~= argc and separator ~= "" then
					table.insert(svLogArgs, separator)
				end
			end
		end
	end

	if putEndLine then
		self._OldMsgN("")
	end

	if not self.Inline and self.ExperimentalAutoClose then
		timer.Create("ChuPrettyPrints_PrintEndDecorator", 0, 1, function()
			timer.Create("ChuPrettyPrints_PrintEndDecorator", 0, 1, function()
				self._OldMsgC(prevBorderColor, borderStyle.End .. "\n")
			end)
		end)
	end

	prevFullSource = fullSource
	prevSource = callee.source
	prevFunc = callee.func
	prevBorderColor = borderColor

	if putEndLine then
		prevHadEndLine = true
	else
		local lastArg = select(argc, ...)

		prevHadEndLine = type(lastArg) == "string" and lastArg:EndsWith("\n")
	end

	if SERVER and putEndLine then
		table.insert(svLogArgs, "\n")
	end
end

ChuPrettyPrints._OldPrint = ChuPrettyPrints._OldPrint or print
ChuPrettyPrints._OldMsg = ChuPrettyPrints._OldMsg or Msg
ChuPrettyPrints._OldMsgN = ChuPrettyPrints._OldMsgN or MsgN
ChuPrettyPrints._OldMsgC = ChuPrettyPrints._OldMsgC or MsgC

function print(...)
	ChuPrettyPrints:PrettyPrint(" ", true, false, ...)
end

function Msg(...)
	ChuPrettyPrints:PrettyPrint("", false, false, ...)
end

function MsgN(...)
	ChuPrettyPrints:PrettyPrint("", true, false, ...)
end

function MsgC(...)
	ChuPrettyPrints:PrettyPrint("", false, true, ...)
end

