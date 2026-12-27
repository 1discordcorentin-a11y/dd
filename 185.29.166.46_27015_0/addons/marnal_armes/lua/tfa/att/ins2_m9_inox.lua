-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_m9_inox.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Inox"
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/tfa_ins2_m9_inox.png"
ATTACHMENT.ShortName = "Inox"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/inox/28a511e3/weapon_m9_dm",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/inox/28a511e3/weapon_w_m9_dm",
		[2] = "marnal/armes/inox/28a511e3/weapon_m9_dm",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

