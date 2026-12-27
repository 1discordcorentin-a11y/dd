-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/pkm_heavybarrel.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Heavy Barrel"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "Increase Damage Range by 20%",TFA.AttachmentColors["+"],TFA.AttachmentColors["-"], "Slower ADS speed" }
ATTACHMENT.Icon = "entities/pkm_heavy_barrel.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "Barrel"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		[1] = 1,
		},
		["Bodygroups_W"] = {
		[1] = 1,
		},
	["Primary"] = {
		["RangeFalloff"] = function(wep,stat) return stat * 1.2 end,
		["IronSightTime"] = function(wep,stat) return stat * 1.08 end,
	},
		["MuzzleAttachment"] = "muzzle_flash2",
}

function ATTACHMENT:Attach(wep)
	wep.Silenced = false
	wep:SetSilenced(wep.Silenced)
end

function ATTACHMENT:Detach(wep)
	wep.Silenced = false
	wep:SetSilenced(wep.Silenced)
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

