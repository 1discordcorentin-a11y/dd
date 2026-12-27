-- oink.industries
-- lua source: lua/tfa/att/igla_heavy.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Laser Guided Missile"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Significant damage boost", TFA.AttachmentColors["+"], "Quicker motor ignition", TFA.AttachmentColors["+"], "Laser-Tracking Capabilities", TFA.AttachmentColors["-"], "Missile speed decreased", TFA.AttachmentColors["-"], "Missiles cannot lock onto targets", TFA.AttachmentColors["-"], "Blast radius decreased"}
ATTACHMENT.Icon = "entities/missile_1.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "LASER"

ATTACHMENT.WeaponTable = {
	["HeatSeekingMissile"] = false,
	["HeavyMissile"] = true,
	["RadarMissile"] = false,
	["ActiveRadarMissile"] = false,
	["Skin"] = 1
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
