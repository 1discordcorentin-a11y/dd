-- oink.industries
-- lua source: addons/photon_1_(old_version)_lighting_engine_339648087/lua/autorun/photon/library/auto/dome_red.lua
AddCSLuaFile()

local R = "RED"
local name = "Dome Light Red"

local COMPONENT = {}
COMPONENT.Base = "Dome Light Amber"
COMPONENT.Skin = 1
COMPONENT.Sections = {
	["auto_light_dome"] = {
		[1] = { { 1, R } },
		[2] = { { 2, R } },
	},
}

EMVU:AddAutoComponent(COMPONENT, name)

