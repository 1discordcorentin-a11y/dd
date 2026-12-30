-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_yoko_scythe.lua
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
SWEP.PrintName = "Faux de Yoko"
SWEP.WorldModel = "models/fire_model/arkaia/armes_perso/yoko_scythe.mdl"
SWEP.Spawnable = true
SWEP.Damage = 35

if CLIENT then
    -- Placement d'origine de la faux dans la main droite : rendu sans reglage,
    -- et point de depart de l'editeur de position, qui l'evalue sur un os
    -- neutre (cf. ArkPlacementMain, base kenjutsu).
    function SWEP.ArkPoseMain(pos, ang)
        pos = pos + ang:Forward() * 4 + ang:Right() * 1 + ang:Up() * 0

        ang:RotateAroundAxis(ang:Right(), 90)
        ang:RotateAroundAxis(ang:Up(), 0)
        ang:RotateAroundAxis(ang:Forward(), 0)
        return pos, ang
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        if IsValid(owner) then
            local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
            if boneid then
                local matrix = owner:GetBoneMatrix(boneid)
                if matrix then
                    -- Position et taille reglees dans l'editeur, sinon le
                    -- placement d'origine ci-dessus.
                    local pos, ang, taille = self:ArkPlacementMain(owner,
                        matrix:GetTranslation(), matrix:GetAngles())

                    self:SetRenderOrigin(pos)
                    self:SetRenderAngles(ang)
                    self:ArkPoserTaille(self, taille)
                end
            end
        end

        self:DrawModel()
    end
end

