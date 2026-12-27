-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/t1_g28.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "T1"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {TFA.AttachmentColors["="], "1.5x zoom", TFA.AttachmentColors["-"], "30% higher zoom time", TFA.AttachmentColors["-"], "10% slower aimed walking"}
ATTACHMENT.Icon = "entities/t1_sight.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "T1"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_PMII"] = {
			["active"] = function(wep, val)
				TFA.INS2.AnimateSight(wep)

				return true
			end,
			["ins2_sightanim_idle"] = "scope_idle",
			["ins2_sightanim_iron"] = "scope_zoom"
		}
	},
	["WElements"] = {
		["scope_PMII"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function(wep, val) return 7 end
	},
	["INS2_SightVElement"] = "scope_PMII",
	["INS2_SightSuffix"] = "T1"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
