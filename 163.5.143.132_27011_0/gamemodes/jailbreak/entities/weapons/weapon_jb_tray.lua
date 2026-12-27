-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_tray.lua
-- Tray of the "Tournée générale" (gamemode/coins): left click throws food, right click eats for a silly effect.
-- Given to everybody for the time of the gift, then taken back. No damage and no healing.
AddCSLuaFile()

SWEP.PrintName = "Plateau"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false
SWEP.Slot = 4
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.JBKeep = true -- never dropped, by the handcuffs or on death

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_junk/garbage_takeoutcarton001a.mdl"
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:Reload() end
function SWEP:ShouldDrawViewModel() return false end

-- A tray that comes back after the gift (admin refund of a death) disappears
function SWEP:Deploy()
    if SERVER and not JailBreak:GiftRunning("round") then
        timer.Simple(0, function()
            if IsValid(self) and IsValid(self:GetOwner()) then self:GetOwner():StripWeapon(self:GetClass()) end
        end)
    end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + JailBreak.Coins.Food.throwDelay)
    if SERVER and JailBreak:GiftRunning("round") then JailBreak:ThrowFood(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 4)
    if SERVER and JailBreak:GiftRunning("round") then JailBreak:EatMeal(self:GetOwner()) end
end

function SWEP:OnDrop() if SERVER then self:Remove() end end

if CLIENT then
    -- The box has no hand bone: it is put in the right hand by hand
    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if not IsValid(ply) then return end
        local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = bone and ply:GetBoneMatrix(bone)
        if not m then return end
        local pos, ang = m:GetTranslation(), m:GetAngles()
        self:SetRenderOrigin(pos + ang:Forward() * 4 + ang:Right() * 3)
        self:SetRenderAngles(Angle(0, ply:EyeAngles().y, 0))
        self:SetupBones()
        self:DrawModel()
    end
end

