-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_kaguya_sword.lua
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
    -- Placement d'origine de la lame dans la main droite : rendu sans reglage,
    -- et point de depart de l'editeur de position (evalue sur un os neutre).
    function SWEP.ArkPoseMain(pos, ang)
        local offsetPos = ang:Forward() * 3 + ang:Right() * 1 + ang:Up() * -1

        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 0)
        ang:RotateAroundAxis(ang:Right(), 90)
        return pos + offsetPos, ang
    end

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()

        if IsValid(ply) then
            local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
            if not bone then return end

            local pos, ang = ply:GetBonePosition(bone)
            if not pos or not ang then return end

            -- Position et taille reglees dans l'editeur, sinon le placement
            -- d'origine ci-dessus.
            local finalPos, finalAng, taille = self:ArkPlacementMain(ply, pos, ang)

            self:SetRenderOrigin(finalPos)
            self:SetRenderAngles(finalAng)
            self:ArkPoserTaille(self, taille)
        end

        self:DrawModel()
    end
end

