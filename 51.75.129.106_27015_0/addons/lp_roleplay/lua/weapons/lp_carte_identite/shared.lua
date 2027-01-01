-- oink.industries
-- lua source: addons/lp_roleplay/lua/weapons/lp_carte_identite/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : carte d'identité
    Clic gauche : la montrer au joueur visé (à portée).  Clic droit : la regarder.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Carte d'identité"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : montrer ta carte au joueur en face\nClic droit : regarder ta carte"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 2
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

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    if SERVER and IsValid(self:GetOwner()) then self:GetOwner():DrawWorldModel(false) end
    return true
end

function SWEP:ShouldDrawViewModel() return false end

function SWEP:PrimaryAttack()
    local delai = (LPRP and LPRP.DELAI_CARTE) or 2
    self:SetNextPrimaryFire(CurTime() + delai)
    self:SetNextSecondaryFire(CurTime() + delai)
    if CLIENT then return end

    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    local tr = util.TraceLine({
        start = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * LPRP.DISTANCE_CARTE,
        filter = ply,
    })
    local cible = tr.Entity
    if not IsValid(cible) or not cible:IsPlayer() then
        DarkRP.notify(ply, 1, 3, "Regarde la personne à qui tu veux montrer ta carte.")
        return
    end
    LPRP.MontrerCarte(ply, cible)
    DarkRP.notify(ply, 0, 3, "Tu montres ta carte d'identité.")
end

function SWEP:SecondaryAttack()
    local delai = (LPRP and LPRP.DELAI_CARTE) or 2
    self:SetNextPrimaryFire(CurTime() + delai)
    self:SetNextSecondaryFire(CurTime() + delai)
    if SERVER then LPRP.MontrerCarte(self:GetOwner(), self:GetOwner()) end
end

