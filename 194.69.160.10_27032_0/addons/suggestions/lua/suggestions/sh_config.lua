-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/sh_config.lua
--[[-------------------------------------------

    Suggestions - give your players a voice! 

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

--]]-------------------------------------------
Suggestions = Suggestions || {}
Suggestions.Config = Suggestions.Config || {}

-- Which commands should open the menu? 
Suggestions.Config.Commands = {
    ["!suggestions"] = true, 
    ["/suggestions"] = true,
    ["!suggest"] = true, 
    ["/suggest"] = true,
    ["!idee"] = true, 
    ["/idee"] = true,
    ["!idée"] = true, 
    ["/idée"] = true
}

-- Which ranks should be allowed to accept/deny suggestions?
Suggestions.Config.StaffRanks = {
    ["superadmin"] = true, 
    ["admin"] = false
}

-- Should the panel be opened on join?
Suggestions.Config.OpenOnJoin = false

-- Should users be able to change their votes?
Suggestions.Config.AllowChangeVote = true

-- Choose one: mysql, sqlite. NOTE: Add your MySQL details in sql/sv_mysql.lua!
Suggestions.Config.DataSaving = "sqlite"

-- Choose one: English, French. 
Suggestions.Config.Language = "French"

-- How many suggestions can one player create?
Suggestions.Config.MaxSuggestions = 5

-- What's the minimum length of a title? 
Suggestions.Config.MinTitleLetters = 6

-- How long can the title of a suggestion be?
Suggestions.Config.MaxTitleLetters = 16

-- What's the minimum length of a description?  
Suggestions.Config.MinDescriptionLetters = 20

-- How long can the description of a suggestion be?
Suggestions.Config.MaxDescriptionLetters = 200

-- How many attachments can each suggestion have?
Suggestions.Config.MaxAttachments = 3
