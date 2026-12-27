-- oink.industries
-- lua source: lua/tfa/att/igla_scope.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Thermal Scope"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Highlights vehicles and living entities white hot", TFA.AttachmentColors["+"], "Square and diamond visual targetting", TFA.AttachmentColors["-"], "Reduced FOV", TFA.AttachmentColors["-"], "Audio tracking sounds removed"}
ATTACHMENT.Icon = "entities/igla_scope.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "SCOPE"

ATTACHMENT.WeaponTable = {
	["ThermalScope"] = true,
	["Scoped"] = true,
	["Bodygroups_V"] = {
		[1] = 1
	},
	["Bodygroups_W"] = {
		[1] = 1
	},
	["IronSightsPos"] = function( wep, val ) return wep.IronSightsPos_Thermal or val end,
	["IronSightsAng"] = function( wep, val ) return wep.IronSightsAng_Thermal or val end,
}

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
