-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/pkm_extmag.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "150 Round Belt"
--ATTACHMENT.ID = "base" -- normally this is just your filename
ATTACHMENT.Description = { TFA.AttachmentColors["+"], "+ Magazine Ammo Capacity" }
ATTACHMENT.Icon = "entities/pkm_extmag.png" --Revers to label, please give it an icon though!  This should be the path to a png, like "entities/tfa_ammo_match.png"
ATTACHMENT.ShortName = "Mag"

ATTACHMENT.WeaponTable = {
	["Bodygroups_V"] = {
		[3] = 1,
		},
		["Bodygroups_W"] = {
		[3] = 1,
		},
	["ViewModelBoneMods"] = {
		["j_elbow_le"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0)  
		}
	},
	["Primary"] = {
		["ClipSize"] = 150,
	},
}

function ATTACHMENT:Attach(wep)
	wep:SetClip1(wep:Clip1())
end

function ATTACHMENT:Detach(wep)
	if wep:Clip1() > 100 then
	wep:SetClip1(100)
	end
end

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end
