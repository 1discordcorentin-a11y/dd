-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_ins2_skin_akms_guerilla.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Guerilla"
ATTACHMENT.Description = {
	Color(218, 198, 132), "- We're 100% GUERILLA.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.ShortName = "GUERILLA"

ATTACHMENT.WeaponTable = {
	["VElements"] = {
		["basegrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmsguerilla/weapon_akm_dm"
		},
		["foregrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmsguerilla/weapon_woodgrips_dm"
		}
	},
	["WElements"] = {
		["basegrip"] = {
			material = "marnal/armes/tfa_ins2_wpns/akmsguerilla/weapon_w_akm_dm"
		}
	},
	["MaterialTable_V"] = {
		[1] = "marnal/armes/tfa_ins2_wpns/akmsguerilla/weapon_akm_dm"
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/tfa_ins2_wpns/akmsguerilla/weapon_w_akm_dm"
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
