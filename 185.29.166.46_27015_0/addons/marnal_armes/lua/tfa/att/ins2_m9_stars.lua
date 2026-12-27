-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_m9_stars.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Samurai Edge Classic"
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/tfa_ins2_m9_stars.png"
ATTACHMENT.ShortName = "S.T.A.R.S."

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/stars/cee2e5d5/weapon_m9_dm",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/stars/cee2e5d5/weapon_w_m9_dm",
		[2] = "marnal/armes/stars/cee2e5d5/weapon_m9_dm",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

