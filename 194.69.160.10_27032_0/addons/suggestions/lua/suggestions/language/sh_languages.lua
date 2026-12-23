-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/language/sh_languages.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
Suggestions.Languages = Suggestions.Languages || {}
Suggestions.Languages.List = Suggestions.Languages.List || {}

function Suggestions.Languages:Register(strLanguage, tblPhrases)
    self.List[strLanguage] = tblPhrases
end

function Suggestions.Languages:GetPhrase(strPhrase)
    return self.List[Suggestions.Config.Language][strPhrase] || "phrase_not_found"
end
