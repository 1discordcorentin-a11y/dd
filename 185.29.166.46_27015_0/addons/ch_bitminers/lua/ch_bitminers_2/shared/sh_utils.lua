-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/shared/sh_utils.lua
--[[
	Language functions
--]]
local function CH_Bitminers_GetLang()
	local lang = CH_Bitminers.Config.Language or "en"

	return lang
end

function CH_Bitminers.LangString( text )
	-- Perf : la chaîne de repli n'est construite que si la traduction manque (appelé par frame en 3D2D).
	local entry = CH_Bitminers.Config.Lang[ text ]

	if entry then
		return entry[ CH_Bitminers_GetLang() ]
	end

	return text .." (Translation missing)"
end
