-- oink.industries
-- lua source: lua/tfa/att/igla_passive_radar.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Passive Radar Missile"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Quicker tracking speeds",  TFA.AttachmentColors["+"], "Higher missile speeds", TFA.AttachmentColors["+"], "Can re-aquire or switch targets", TFA.AttachmentColors["="], "Top-attack mode disabled", TFA.AttachmentColors["-"], "Requires lock on target throughout entire flight", TFA.AttachmentColors["-"], "Smaller tracking ring"}
ATTACHMENT.Icon = "entities/missile_2.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "RADAR"

ATTACHMENT.WeaponTable = {
	["HeatSeekingMissile"] = false,
	["HeavyMissile"] = false,
	["PassiveRadarMissile"] = true,
	["ActiveRadarMissile"] = false,
	["Skin"] = 2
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
