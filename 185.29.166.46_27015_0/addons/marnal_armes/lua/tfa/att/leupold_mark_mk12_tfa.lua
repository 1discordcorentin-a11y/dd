-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/leupold_mark_mk12_tfa.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Leupold Mark"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "7x zoom", TFA.AttachmentColors["-"], "10% higher zoom time",  TFA.AttachmentColors["-"], "5% slower aimed walking" }
ATTACHMENT.Icon = "entities/tfa_mk12_leupold_mark.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "LEUM"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_leupold_mark"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "4x_idle",
			["ins2_sightanim_iron"] = "4x_zoom",
		}
	},
	["WElements"] = {
		["scope_leupold_mark"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 8.8 end
	},
	["INS2_SightVElement"] = "Leupold_Mark",
	["INS2_SightSuffix"] = "Leupold_Mark"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
