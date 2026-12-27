-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_ins2_skin_akms_tac.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Synthetic Tactical"
ATTACHMENT.Description = {
	Color(214, 214, 214), "- We're 100% TACTICAL.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "TAC"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmstac/weapon_akm_dm"
		},
		["foregrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmstac/weapon_woodgrips_dm"
		}
	},
	["WElements"] = {
		["basegrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmstac/weapon_w_akm_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "marnal/armes/tfa_ins2_wpns/akmstac/weapon_akm_dm"
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/tfa_ins2_wpns/akmstac/weapon_w_akm_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
