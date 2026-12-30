-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/weapons/swep_jutsu_base.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

SWEP.Base = "weapon_base"

SWEP.PrintName = "Jutsu Base"
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.DrawCrosshair = false
SWEP.DrawAmmo = false
SWEP.DrawWeaponInfoBox = false

-- Modèle interne valide pour l'initialisation native ; le rendu reste masqué.
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.ViewModelFOV = 1

SWEP.HoldType = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("normal")

    if CLIENT then
        self:SetNoDraw(true)
        self.EmitSound = function() end
    end
end

function SWEP:Deploy()
    self:SetNextPrimaryFire(CurTime() + 0.1)
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:DrawViewModel() end
function SWEP:PostDrawViewModel() end
function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end
function SWEP:DrawHUD() end
function SWEP:FireAnimationEvent() return true end
function SWEP:PreDrawViewModel() return true end
function SWEP:Think() end

function SWEP:SecondaryAttack()
    return true
end

function SWEP:DoSecondaryAttack()
    return true
end

function SWEP:CanSecondaryAttack()
    return false
end

function SWEP:PrimaryAttack()
    if not SERVER then return end
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if not self.JutsuID or not ARK_IsOnCooldown or not ARK_SetJutsuCooldown then
        if self.DoJutsu then
            self:DoJutsu()
        end
        self:SetNextPrimaryFire(CurTime() + 0.1)
        return
    end

    if ARK_IsOnCooldown(ply, self.JutsuID) then
        return
    end

    if self.Cooldown then
        ARK_SetJutsuCooldown(ply, self.JutsuID, self.Cooldown)
    end

    if self.DoJutsu then
        self:DoJutsu()
    end

    self:SetNextPrimaryFire(CurTime() + 0.1)
end

