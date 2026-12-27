-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_dual_scope_thing_aimpoint.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Bundeswehr Hensoldt Dual Optic REDDOT"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "1x zoom", TFA.AttachmentColors["-"], "10% higher zoom time",  TFA.AttachmentColors["-"], "5% slower aimed walking" }
ATTACHMENT.Icon = "entities/weird_sight.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "DOR"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["bundes_hen_scope_thing"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "4x_idle",
			["ins2_sightanim_iron"] = "4x_zoom",
		},
                                ["picatinny_rail"] = {
			["active"] = false
		}
	},
	["WElements"] = {
		["bundes_hen_scope_thing"] = {
			["active"] = true
		},
                                ["picatinny_rail"] = {
			["active"] = false
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 4 end
	},
	["INS2_SightVElement"] = "DOR",
	["INS2_SightSuffix"] = "DOR"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
