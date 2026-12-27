-- oink.industries
-- lua source: lua/tfa/att/igla_active_radar.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Active Radar Missile"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Higher missile speeds", TFA.AttachmentColors["+"], "Missile stabilization significantly increased", TFA.AttachmentColors["+"], "Quicker motor ignition", TFA.AttachmentColors["+"], "Specialized missiles automatically track the nearest vehicle in their vicinity", TFA.AttachmentColors["-"], "Requires target leading", TFA.AttachmentColors["-"], "Reduced damage"}
ATTACHMENT.Icon = "entities/missile_3.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "Active"

ATTACHMENT.WeaponTable = {
	["HeatSeekingMissile"] = false,
	["HeavyMissile"] = false,
	["PassiveRadarMissile"] = false,
	["ActiveRadarMissile"] = true,
	["Skin"] = 3
}

function ATTACHMENT:Attach(wep)
	wep:Unload()
end

function ATTACHMENT:Detach(wep)
	wep:Unload()
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
