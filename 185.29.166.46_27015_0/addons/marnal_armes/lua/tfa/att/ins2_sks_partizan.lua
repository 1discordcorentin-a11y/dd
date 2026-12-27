-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_sks_partizan.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Partizan Camo"
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/tfa_ins2_sks_partizan.png"
ATTACHMENT.ShortName = "CAMO"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/partizan/b46e116d/weapon_sks_dm",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/partizan/b46e116d/weapon_w_sks_dm",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

