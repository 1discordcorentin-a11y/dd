-- oink.industries
-- lua source: addons/lp_inventaire/lua/weapons/lp_sac_a_dos/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : sac à dos (lp_inventaire) — remplace la poche DarkRP
    Se choisit avec le sélecteur d'armes habituel (emplacement 2).
    - Clic gauche : ranger dans le sac ce que tu vises au sol (objet posé, arme).
    - Clic droit  : ouvrir le sac (sortir, ranger une arme portée, déplacer, poser au sol).
    4 emplacements, 6 pour les VIP. Donné à chaque apparition par lp_inventaire.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Sac à dos"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : ranger ce que tu vises · Clic droit : ouvrir le sac"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize() self:SetHoldType("normal") end
function SWEP:Deploy() return true end
function SWEP:ShouldDrawViewModel() return false end
function SWEP:Reload() end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    if SERVER and LPInv and LPInv.RamasserVise then LPInv.RamasserVise(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if CLIENT and IsFirstTimePredicted() and LPInv and LPInv.OuvrirSacADos then LPInv.OuvrirSacADos() end
end

function SWEP:Holster()
    if CLIENT and LPInv and LPInv.FermerSacADos and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then LPInv.FermerSacADos() end
    return true
end
-- l'aperçu des emplacements est dessiné par lp_inventaire (cl_sac.lua) tant que le sac est en main

