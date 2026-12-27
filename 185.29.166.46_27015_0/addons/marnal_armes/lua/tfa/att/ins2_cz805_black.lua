-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_cz805_black.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Black Finish"
ATTACHMENT.Description = {
	Color(80, 160, 153), "- We're 100% BLACK.",
	Color(255, 255, 255), "- Me too."
}
ATTACHMENT.Icon = "entities/tfa_ins2_cz805_black.png"
ATTACHMENT.ShortName = "BLACK"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/cz805/62013c43/cz805_black",
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/cz805/62013c43/cz805_black",
	}
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

