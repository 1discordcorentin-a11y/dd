-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/autorun/marnal_set_aside.lua
-- Taken off the weapons (Mickael, 25/12/2026). Models, sounds, purchases and saved equipment are all kept: to put a
-- group back, set it to false and restart the server.
local SET_ASIDE = {
	lasersAndLights = true,
	grenadeLaunchers = true, -- all those under a barrel
	rpg7 = true,
}

local ATTACHMENTS = {
	lasersAndLights = {
		"ins2_ub_laser",
		"ins2_ub_flashlight",
		"ins2_laser_anpeq15_black",
		"ins2_laser_anpeq15_tan",
		"ins2_laser_flashlight_x400",
		"ins2_ub_laser_railed_ots33",
		"ins2_eft_lastac2",
		"tfa_tactical_point_shooting", -- aims with the laser, not with the sights
	},
	grenadeLaunchers = {
		"ins2_fg_m203",
		"ins2_fg_gp25",
		"marnal_tom_m203",
		"ins2_fg_m320",
		"ins2_fg_m320_smoke",
		"inss_fg_ag36",
		"inss_fg_ag36_smoke",
	},
}

local WEAPONS = {
	rpg7 = {"tfa_ins2_rpg7_scoped"},
}

local function collect(groups)
	local ids = {}

	for name, list in pairs(groups) do
		if SET_ASIDE[name] then
			for _, id in ipairs(list) do
				ids[id] = true
			end
		end
	end

	return ids
end

MarnalSetAside = {
	LasersAndLights = SET_ASIDE.lasersAndLights,
	Attachments = collect(ATTACHMENTS),
	Weapons = collect(WEAPONS),
}

hook.Add("PreRegisterSWEP", "MarnalSetAside", function(_, class)
	if MarnalSetAside.Weapons[class] then return false end
end)

