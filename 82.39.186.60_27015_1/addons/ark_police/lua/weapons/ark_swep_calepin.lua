-- oink.industries
-- lua source: addons/ark_police/lua/weapons/ark_swep_calepin.lua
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

-- Calepin du Keisatsu : clic gauche sur un ninja pour le verbaliser,
-- clic droit pour ouvrir le registre (amendes payées, impayées, refusées).

AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Calepin Keisatsu"
SWEP.Author = "Arkaia"
SWEP.Instructions = "Clic gauche : verbaliser la cible visée · Clic droit : registre des amendes"
SWEP.Spawnable = false
SWEP.AdminSpawnable = true
SWEP.Category = "Arkaia – Utilitaire"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_lab/clipboard.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Range = 300

function SWEP:Initialize()
    self:SetHoldType("slam")
end

if CLIENT then
    -- Le clipboard est un prop, pas une arme riggée : sans repositionnement il
    -- se rend à l'origine du joueur (dans le torse). Ancré sur la main droite.
    local WM_BONE = "ValveBiped.Bip01_R_Hand"
    local WM_POS  = Vector(3.4, 1.2, 0)
    local WM_ANG  = Angle(0, 0, 180)

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if not IsValid(ply) or not ply:IsPlayer() then
            self:DrawModel()
            return
        end

        -- Cull cosmetique (OPTIMISATION.md §5) : return SEC, surtout pas de
        -- DrawModel ici — sans repositionnement il finirait dans le torse.
        -- 16/12/2026 : un objet tenu en main se voit dans tous les modes (ARK_PorteCulled, pas les decorations).
        if ARK_PorteCulled and ARK_PorteCulled(ply) then return end

        if self._wmBoneModel ~= ply:GetModel() then
            self._wmBoneModel = ply:GetModel()
            self._wmBoneIdx = nil
        end
        if self._wmBoneIdx == nil then
            self._wmBoneIdx = ply:LookupBone(WM_BONE) or false
        end
        if self._wmBoneIdx == false then
            self:DrawModel()
            return
        end

        local m = ply:GetBoneMatrix(self._wmBoneIdx)
        if not m then
            self:DrawModel()
            return
        end

        local pos, ang = LocalToWorld(WM_POS, WM_ANG, m:GetTranslation(), m:GetAngles())
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    end
end

-- Cooldown porté par le JOUEUR : sur le SWEP il repartirait à zéro à chaque
-- fois qu'on range et ressort l'arme.
local function Ready(ply, key, delay)
    local t = ply["ArkCalepin_" .. key]
    if t and CurTime() - t < delay then return false end
    ply["ArkCalepin_" .. key] = CurTime()
    return true
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if not CLIENT then return end
    if not Ready(ply, "Fine", 0.5) then return end

    local tr = ply:GetEyeTrace()
    local target = tr.Entity
    if not ARK_MenuPeutMontrer(target)
        or ply:GetPos():DistToSqr(target:GetPos()) > self.Range * self.Range then
        notification.AddLegacy("Aucun ninja en vue.", NOTIFY_ERROR, 3)
        surface.PlaySound("buttons/button10.wav")
        return
    end
    if ARK_POLICE_OpenFineForm then ARK_POLICE_OpenFineForm(target) end
end

function SWEP:SecondaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if not CLIENT then return end
    if not Ready(ply, "Book", 0.5) then return end
    if ARK_POLICE_OpenFineBook then ARK_POLICE_OpenFineBook() end
end

function SWEP:Reload()
    self:SecondaryAttack()
end

