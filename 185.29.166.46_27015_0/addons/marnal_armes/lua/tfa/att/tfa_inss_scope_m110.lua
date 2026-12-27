-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_inss_scope_m110.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "DOS Scope" -- new ATTACHMENT.Name, optional
ATTACHMENT.Icon = "entities/tfa_inss_scope_m110.png" -- new ATTACHMENT.Icon, optional
ATTACHMENT.ShortName = "DOS" -- new ATTACHMENT.ShortName, optional
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "6x zoom",
	TFA.AttachmentColors["-"], "25% higher zoom time",
	TFA.AttachmentColors["-"], "5% slower aimed walking"
}

ATTACHMENT.Base = "ins2_scope_base" -- base sight attachment ID
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_dos"] = {
			["active"] = true,
			["ins2_sightanim_iron"] = "zoom",
		}
	},
	["WElements"] = {
		["scope_dos"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 6 end,
	},
	["INS2_SightVElement"] = "scope_dos",
	["INS2_SightSuffix"] = "DOS",
	["IronSightsMoveSpeed"] = function(wep,stat) return stat * 0.95 end,
	["IronSightTime"] = function( wep, val ) return val * 1.25 end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
