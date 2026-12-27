-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_ump45_pink_digital.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Pink Digital Camo"
ATTACHMENT.Description = {
	Color(255, 0, 127), "Pink",
	TFA.AttachmentColors["+"], "Night sights",
}
ATTACHMENT.Icon = "entities/tfa_ins2_ump45_pink_digital.png"
ATTACHMENT.ShortName = "Pink"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/pink_digital/7fa84926/weapon_ump45_dm",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/pink_digital/7fa84926/weapon_w_ump45_dm",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

