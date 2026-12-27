-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ag36_si_canted_rmr.lua

if not ATTACHMENT then
	ATTACHMENT = {}
end
local function GetBindName(bind, fallback)
	if input and input.LookupBinding then
		local keyname = input.LookupBinding(bind, true)

		if keyname then
			return keyname:upper()
		end
	end

	return fallback
end

ATTACHMENT.Name = "Trijicon RMR (Canted)"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "Provides a backup Trijicon RMR",
	TFA.AttachmentColors["-"], "Cannot use NV Point Shooting",
	TFA.AttachmentColors["-"], "+0.082 kg to weapon weight",
	TFA.AttachmentColors["-"], "-1 Ergonomics",
}
ATTACHMENT.Icon = "entities/tfa_eft_rmr.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "RMR"

ATTACHMENT.WeaponTable = {
	["HasCantedRMR"] = true,
	["VElements"] = {
		["sight_rmr_canted"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "idle",
			["ins2_sightanim_iron"] = "zoom",
		},
		["sight_rmr_canted_lens"] = {
			["active"] = true
		}
	},
	["WElements"] = {
		["sight_rmr_canted"] = {
			["active"] = true
		},
		["sight_rmr_canted_lens"] = {
			["active"] = true
		}
	},
	["Weight"] = function(wep,stat) return stat + (0.082 * 10), true end,
	["Ergonomics"] = function(wep,stat) return stat - 1, true end,
	--[[["EFT_SightVElement"] = "okp7_dove",
	["SwitchableReticles"] = {
		"marnal/armes/scopes/fd68088f/mrs/mrs_reticle_1",
	}]]
}

function ATTACHMENT:Attach(wep)
	wep.IronSightsPos_NVPoint = wep.IronSightsPos_RMRCanted
	wep.IronSightsAng_NVPoint = wep.IronSightsAng_RMRCanted
end

function ATTACHMENT:Detach(wep)
	wep.IronSightsPos_NVPoint = Vector(-5, -1.25, -0.65)
	wep.IronSightsAng_NVPoint = Vector(0, 0, -26.5)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

