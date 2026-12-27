-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_sv98_black.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Black Skin"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = {
TFA.AttachmentColors["="], "Paint ur stock with a good black tint",}
ATTACHMENT.Icon = "entities/black_skin.png"
ATTACHMENT.ShortName = "BS"

ATTACHMENT.WeaponTable = {
        ["Skin"] = 1
}

function ATTACHMENT:Attach(wep)
        wep:SetSkin(1)
end

function ATTACHMENT:Detach(wep)
        wep:SetSkin(0)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

