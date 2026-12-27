-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/pks07_scope.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "PKS-07"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["="], "7x zoom", TFA.AttachmentColors["-"], "10% higher zoom time",  TFA.AttachmentColors["-"], "5% slower aimed walking" }
ATTACHMENT.Icon = "entities/pks07_scope.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "PKS"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_pks07"] = {
			["active"] = function(wep, val) TFA.INS2.AnimateSight(wep) return true end,
			["ins2_sightanim_idle"] = "4x_idle",
			["ins2_sightanim_iron"] = "4x_zoom",
		}
	},
	["WElements"] = {
		["scope_pks07"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 8.8 end
	},
	["INS2_SightVElement"] = "PKS07",
	["INS2_SightSuffix"] = "PKS07"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
