-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/translation.lua
if SERVER then
	hacktoolTranslate = {}
	function hacktoolTranslate.GetLanguages()
		local ret = {"english"}
		for k,v in ipairs(languages) do
			ret[#ret + 1] = k
		end
		return ret
	end

	AddCSLuaFile()
	local files = file.Find( "languages/hacktool/lang_*", "LUA")
	for k,v in ipairs(files) do
		AddCSLuaFile("languages/hacktool/"..v)
	end
	return
end
local languages = {}
hacktoolTranslate = {}

local CVd,CV
function hacktoolTranslate.Translate(text)
	CVd = CVd or GetConVar("hacktool_language_default")
	CV = CV or GetConVar("hacktool_language")
	local lang = CV:GetString()
	if not languages[lang] then
		lang = CVd:GetString()
	end
	return languages[lang] and languages[lang][text] or text
end

function hacktoolTranslate.GetLanguages()
	local ret = {}
	for k,v in pairs(languages) do
		ret[#ret + 1] = k
	end
	return ret
end

local files = file.Find( "languages/hacktool/lang_*", "LUA")
for k,v in ipairs(files) do
	local lang, t = include("languages/hacktool/"..v)
	print("translation added",v)
	languages[lang]=t
end
