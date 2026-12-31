-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_permis_conduire/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : permis de conduire (objet du joueur, comme la carte d'identité)
    Clic gauche : le montrer au joueur visé (à portée).  Clic droit : le regarder.
    Donné automatiquement à tout personnage qui a un permis (valide ou suspendu),
    retiré s'il n'en a pas. Points affichés en direct sur la carte.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Permis de conduire"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : montrer ton permis au joueur en face\nClic droit : regarder ton permis"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 3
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

local DELAI, DISTANCE = 2, 110

function SWEP:Initialize() self:SetHoldType("normal") end

function SWEP:Deploy()
    if SERVER and IsValid(self:GetOwner()) then self:GetOwner():DrawWorldModel(false) end
    return true
end

function SWEP:ShouldDrawViewModel() return false end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + DELAI)
    self:SetNextSecondaryFire(CurTime() + DELAI)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not LPPolice or not LPPolice.Permis then return end
    local tr = util.TraceLine({
        start = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * DISTANCE,
        filter = ply,
    })
    local cible = tr.Entity
    if not IsValid(cible) or not cible:IsPlayer() then
        return LPPolice.Notifier(ply, 1, "Regarde la personne à qui tu veux montrer ton permis.", 3)
    end
    if LPPolice.Permis.Montrer(ply, cible) then
        LPPolice.Notifier(ply, 0, "Tu montres ton permis de conduire.", 3)
    end
end

function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime() + DELAI)
    self:SetNextSecondaryFire(CurTime() + DELAI)
    if SERVER and LPPolice and LPPolice.Permis then LPPolice.Permis.Montrer(self:GetOwner(), self:GetOwner()) end
end

