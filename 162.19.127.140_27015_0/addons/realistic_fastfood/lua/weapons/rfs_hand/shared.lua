-- oink.industries
-- lua source: addons/realistic_fastfood/lua/weapons/rfs_hand/shared.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8c8769988dd9a63d2e03f2b39604a03c081728b0e0b4db1e03c1a19255399d12

AddCSLuaFile()

SWEP.PrintName = "Hand"
SWEP.Category = "Realistic Fastfood"
SWEP.Author = "Kobralost & Jimmy"
SWEP.Purpose = ""

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 47
SWEP.DrawAmmo = false

SWEP.UseHands = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() end
function SWEP:CanPrimaryAttack() end
function SWEP:CanSecondaryAttack() end

function SWEP:DrawWorldModel() end
function SWEP:PreDrawViewModel() return true end

function SWEP:Deploy()
	self:SetNoDraw(true)
	self:SetHoldType("normal")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fc8734d7d6358c223e895cd3b6b9e3a5035b158bef12a0f5b23fec85d0b77ce8

function SWEP:Holster()
	if not SERVER then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863

	local owner = self:GetOwner()
	owner:RFSRemoveHand()
end

function SWEP:SecondaryAttack()
	if not SERVER then return end

	local owner = self:GetOwner()
	owner:RFSRemoveHand()
	owner.RFS["boxSelected"] = nil
end

function SWEP:DrawHUD()
	surface.SetDrawColor(RFS.Colors["black25200"])
	surface.SetMaterial(RFS.Materials["leftMouse"])
	surface.DrawTexturedRect(RFS.ScrW*0.95, RFS.ScrH*0.45, 40, 40)

	draw.DrawText(RFS.GetSentence("leftClick"), "RFS:Font:04", RFS.ScrW*0.95, RFS.ScrH*0.45, RFS.Colors["orange2"], TEXT_ALIGN_RIGHT)
	draw.DrawText(RFS.GetSentence("descLeftClick"), "RFS:Font:05", RFS.ScrW*0.95, RFS.ScrH*0.483, RFS.Colors["white246200"], TEXT_ALIGN_RIGHT)

	surface.SetDrawColor(RFS.Colors["black25200"])
	surface.SetMaterial(RFS.Materials["rightMouse"])
	surface.DrawTexturedRect(RFS.ScrW*0.95, RFS.ScrH*0.55, 40, 40)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d

	draw.DrawText(RFS.GetSentence("rightClick"), "RFS:Font:04", RFS.ScrW*0.95, RFS.ScrH*0.55, RFS.Colors["orange2"], TEXT_ALIGN_RIGHT)
	draw.DrawText(RFS.GetSentence("descRightClick"), "RFS:Font:05", RFS.ScrW*0.95, RFS.ScrH*0.583, RFS.Colors["white246200"], TEXT_ALIGN_RIGHT)
end

