-- oink.industries
-- lua source: addons/kvn_inventaire/lua/weapons/kvn_sac.lua


AddCSLuaFile()

SWEP.PrintName = "Inventaire"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : ramasser l'objet visé\nClic droit : ouvrir le sac"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.ViewModelFOV = 62

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    return true
end

function SWEP:Holster()
    if CLIENT and KvnInv.Fermer and self:GetOwner() == LocalPlayer() then KvnInv.Fermer() end
    return true
end

function SWEP:OnRemove()
    if CLIENT and KvnInv.Fermer and self:GetOwner() == LocalPlayer() then KvnInv.Fermer() end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.35)
    if CLIENT then return end
    local ply = self:GetOwner()
    if IsValid(ply) and ply:IsPlayer() then KvnInv.RamasserVise(ply) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if CLIENT then
        if IsFirstTimePredicted() and KvnInv.Ouvrir then KvnInv.Ouvrir() end
    elseif game.SinglePlayer() then
        KvnInv.OuvrirSolo(self:GetOwner())
    end
end

function SWEP:Reload()
end

function SWEP:DrawWorldModel()
end

function SWEP:PreDrawViewModel()
    return true
end

if CLIENT then
    function SWEP:DrawHUD()
        if KvnInv.DessinerViseur then KvnInv.DessinerViseur() end
    end

    local logo = Material("kaven/logo.png", "smooth mips")
    function SWEP:DrawWeaponSelection(x, y, w, h, a)
        local t = math.min(w, h) * 0.62
        surface.SetMaterial(logo)
        surface.SetDrawColor(255, 255, 255, a)
        surface.DrawTexturedRect(x + (w - t) / 2, y + (h - t) / 2, t, t)
    end
end

