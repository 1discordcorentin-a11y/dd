-- oink.industries
-- lua source: addons/ark_convoi/lua/weapons/ark_convoi_traceur.lua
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

-- Traceur de convoi : l'outil du staff pour dessiner les routes des convois.
-- Tous les gestes partent côté SERVEUR (sv_convoi_traceur.lua), qui vérifie
-- le rang (superadmin) : l'arme ne fait que les transmettre.
--
-- Pour l'avoir en main : SAM, convoi_traceur. Le menu Q ne la montrait pas
-- (Spawnable était faux) et le serveur n'y autorise de toute façon les armes
-- qu'en mode builder.
--
-- AUCUNE combinaison avec Shift : le serveur ne voit pas toujours la touche
-- de course (« Shift + clic droit » arrivait comme un simple clic droit et
-- effaçait 10 m de tracé à chaque essai). Une touche = un geste.

AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Traceur de convoi"
SWEP.Author = "Arkaïa"
SWEP.Instructions = "Clic gauche : démarrer / arrêter l'enregistrement (marchez, le convoi suit vos pas) · Clic droit : menu (sauver, effacer 10 m, parties) · R : point de contrôle ici"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Arkaïa - Convoi"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    if SERVER and ARK_CONVOI and ARK_CONVOI.TraceurEnvoyer then
        ARK_CONVOI.TraceurEnvoyer(self:GetOwner())
    end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    if CLIENT then return end
    local p, C = self:GetOwner(), ARK_CONVOI
    if not (IsValid(p) and C and C.TraceurEnregistrer) then return end
    C.TraceurEnregistrer(p)
    p:EmitSound("buttons/blip1.wav", 55, 120)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if CLIENT then return end
    local p, C = self:GetOwner(), ARK_CONVOI
    if not (IsValid(p) and C and C.TraceurMenu) then return end
    C.TraceurMenu(p)
end

function SWEP:Reload()
    -- Reload se répète tant que la touche est tenue : un geste par appui
    if (self._ArkProchainR or 0) > CurTime() then return end
    self._ArkProchainR = CurTime() + 0.4
    if CLIENT then return end
    local p, C = self:GetOwner(), ARK_CONVOI
    if not (IsValid(p) and C and C.TraceurBasculerCP) then return end
    C.TraceurBasculerCP(p)
end

