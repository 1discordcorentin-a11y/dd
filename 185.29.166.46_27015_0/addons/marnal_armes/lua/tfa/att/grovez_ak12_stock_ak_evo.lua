-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/grovez_ak12_stock_ak_evo.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "AK-EVO Stock"
ATTACHMENT.ShortName = "АК-ЭВО"
ATTACHMENT.Icon = "entities/grovez_ak12_stock_ak_evo.png"
ATTACHMENT.Description = {
}

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		["2"] = 1,
	},
	["Bodygroups_W"] = {
		["6"] = 1,
		["7"] = 1
	},
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
