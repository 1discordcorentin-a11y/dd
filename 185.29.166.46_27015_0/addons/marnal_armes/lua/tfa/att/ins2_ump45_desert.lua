-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_ump45_desert.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Desert Camo"
ATTACHMENT.Description = {
	TFA.AttachmentColors["="], "THIS SKIN derty",
}
ATTACHMENT.Icon = "entities/tfa_ins2_ump45_desert.png"
ATTACHMENT.ShortName = "Desert"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/desert/d5580bbe/weapon_ump45_dm",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/desert/d5580bbe/weapon_w_ump45_dm",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

