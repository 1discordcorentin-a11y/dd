-- oink.industries
-- lua source: addons/deceive/lua/deceive/sh_translations.lua

local files, folders = file.Find("deceive/translations/*.lua", "LUA")

if SERVER then
	for _, fn in pairs(files) do
		AddCSLuaFile("deceive/translations/" .. fn)
	end
	return
end

deceive.Languages = {}
deceive.Language = CreateConVar("deceive_language", system.GetCountry(), { FCVAR_ARCHIVE }, "The language used to display strings related to the Deceive Disguise System add-on.")

for _, fn in pairs(files) do
	local lang = fn:StripExtension():upper()
	deceive.Languages[lang] = include("deceive/translations/" .. fn) -- CompileFile("deceive/translations/" .. fn)()
end

local fallback = "US" -- if we can't find a translation file, what language will we be faling back to?
-- Cherche une traduction et accepte un texte littéral si demandé par l'appelant.
function deceive.Translate(str, allowLiteral)
	local lang = deceive.Language:GetString():upper()
	local default = deceive.Languages[fallback] or {}
	local translation = deceive.Languages[lang] or default
	local key = str:lower()
	local value = translation[key] or default[key]
	if value or allowLiteral then return value end
	return "??? invalid lang string ??? (" .. str .. ")"
end


