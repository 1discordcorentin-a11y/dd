-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/pmii_scope_g28.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Schmidt & Bender PM II 3-20x50 OEM"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {TFA.AttachmentColors["="], "7x zoom", TFA.AttachmentColors["-"], "30% higher zoom time", TFA.AttachmentColors["-"], "10% slower aimed walking"}
ATTACHMENT.Icon = "entities/pmii_scope.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "PMII"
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
		["ScopeZoom"] = function(wep, val) return 6.5 end
	},
	["INS2_SightVElement"] = "scope_PMII",
	["INS2_SightSuffix"] = "PMII"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
