-- oink.industries
-- lua source: addons/sunseteasy_armes/lua/tfa/att/ins2_si_l85a2_susat.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "SUSAT 4X"
ATTACHMENT.Description = { TFA.AttachmentColors["="], "Zoom x4", TFA.AttachmentColors["="], "Ne change pas les stats" }
ATTACHMENT.Icon = "entities/ins2_si_l85a2_susat.png"
ATTACHMENT.ShortName = "SUSAT"
ATTACHMENT.Base = "ins2_scope_base"
ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["scope_susat"] = {
			["active"] = true, -- SUNSET PERF 22/12/2026 : anime par le crochet de cl_ins2_sightanims.lua, comme les autres viseurs
			["ins2_sightanim_idle"] = "elcan_idle",
			["ins2_sightanim_iron"] = "elcan_zoom",
		}
	},
	["WElements"] = {
		["scope_susat"] = {
			["active"] = true
		}
	},
	["Secondary"] = {
		["ScopeZoom"] = function( wep, val ) return 4 end
	},
	["INS2_SightVElement"] = "scope_susat",
	["INS2_SightSuffix"] = "SUSAT"
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
