-- oink.industries
-- lua source: addons/talk-modes/lua/talk_modes/core/sh_core.lua
--[[-------------------------------------------

    Talk Modes - whisper/talk/yell 

    Licensed to 76561198301234060
	Version: 1.1.1

	By: SaturdaysHeroes & Djuk
	Special thanks to CupCakeR

--]]-------------------------------------------
local PLAYER = FindMetaTable("Player")

function TalkModes:IsValidMode(strMode)
    local bValid = false

    for i, v in pairs(self.Config:GetTable("Modes")) do 
        if i == strMode then bValid = true end
    end

    return bValid
end

function TalkModes:GetDistance(strMode)
    return self.Config:GetTable("Modes")[strMode] || 0
end

function PLAYER:SetTalkMode(strMode)
    if (SERVER) then 
        if !TalkModes:IsValidMode(strMode) then return end

        self:SetNW2String("talkmodes", strMode)
    end
end

function PLAYER:GetTalkMode()
    return self:GetNW2String("talkmodes") || "Talk"
end

