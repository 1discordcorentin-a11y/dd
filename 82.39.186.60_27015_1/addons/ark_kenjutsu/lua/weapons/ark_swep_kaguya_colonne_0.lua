-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_kaguya_colonne.lua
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

-- Epee d'os de la TECHNIQUE DE CLAN Kaguya (kaguya_colonne). Classe DISTINCTE de
-- l'item equipable "ark_swep_kaguya_sword" (item kaguya_clematite_sword) : meme
-- apparence/comportement, mais ses stats vivent dans une entree ARK_SWORD_CONFIG
-- separee -> le panel d'equilibrage peut nerfer l'epee de la tech independamment de
-- l'epee-objet (et inversement). Visuel volontairement identique a l'item.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Danse de la Clématite"
SWEP.WorldModel = "models/arkaia/slayn/708/ark_go/kim_sword.mdl"
SWEP.Spawnable = true
SWEP.Damage = 250

function SWEP:Initialize()
    self.BaseClass.Initialize(self)
    self:SetHoldType("melee2")
end

function SWEP:Deploy()
    self:EmitSound("weapons/katana/draw.wav")
    return self.BaseClass.Deploy(self)
end

if CLIENT then
    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()

        if IsValid(ply) then
            local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
            if not bone then return end

            local pos, ang = ply:GetBonePosition(bone)
            if not pos or not ang then return end

            local offsetPos = ang:Forward() * 3 + ang:Right() * 1 + ang:Up() * -1

            ang:RotateAroundAxis(ang:Up(), 90)
            ang:RotateAroundAxis(ang:Forward(), 0)
            ang:RotateAroundAxis(ang:Right(), 90)

            self:SetRenderOrigin(pos + offsetPos)
            self:SetRenderAngles(ang)
        end

        self:DrawModel()
    end
end

