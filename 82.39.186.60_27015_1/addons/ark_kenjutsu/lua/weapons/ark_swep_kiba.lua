-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_kiba.lua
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
SWEP.PrintName = "Kiba"
SWEP.Category = "Arkaia â€“ Kenjutsu"
SWEP.Spawnable = true

SWEP.WorldModel = "models/arkaia/slayn/10/kurosuki.mdl"

SWEP.LeftHandModelPath = "models/arkaia/slayn/10/kurosuki.mdl"

SWEP.Damage = 85

function SWEP:Initialize()
    self.BaseClass.Initialize(self)
end

if CLIENT then
    SWEP.LeftHandModel = nil

    -- Placement d'origine de la lame DROITE : rendu sans reglage, et point de
    -- depart de l'editeur de position (evalue sur un os neutre).
    function SWEP.ArkPoseMain(pos, ang)
        pos = pos + ang:Forward() * 3 + ang:Right() * 1 + ang:Up() * -5
        ang:RotateAroundAxis(ang:Right(), 280)
        ang:RotateAroundAxis(ang:Up(), 0)
        ang:RotateAroundAxis(ang:Forward(), 0)
        return pos, ang
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        -- Taille reglee dans l'editeur : la lame gauche suit la droite.
        local taille = 1

        if IsValid(owner) then

            local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
            if boneid then
                local matrix = owner:GetBoneMatrix(boneid)
                if matrix then
                    -- Position et taille reglees dans l'editeur, sinon le
                    -- placement d'origine ci-dessus.
                    local pos, ang
                    pos, ang, taille = self:ArkPlacementMain(owner,
                        matrix:GetTranslation(), matrix:GetAngles())

                    self:SetRenderOrigin(pos)
                    self:SetRenderAngles(ang)
                    self:ArkPoserTaille(self, taille)

                    if math.random(1, 30) == 1 then
                         local ed = EffectData()
                         ed:SetOrigin(pos + ang:Forward() * math.random(10, 40))
                         ed:SetMagnitude(1)
                         ed:SetScale(1)
                         util.Effect("StunstickImpact", ed)
                    end
                end
            end
        end

        self:DrawModel()

        if IsValid(owner) then
            if not IsValid(self.LeftHandModel) then
                self.LeftHandModel = ClientsideModel(self.LeftHandModelPath)
                if IsValid(self.LeftHandModel) then
                    self.LeftHandModel:SetNoDraw(true)
                    self.LeftHandModel:SetParent(owner)
                end
            end

            if IsValid(self.LeftHandModel) then
                local boneid = owner:LookupBone("ValveBiped.Bip01_L_Hand")
                if boneid then
                    local matrix = owner:GetBoneMatrix(boneid)
                    if matrix then
                        local pos = matrix:GetTranslation()
                        local ang = matrix:GetAngles()

                        pos = pos + ang:Forward() * 8 + ang:Right() * 1 + ang:Up() * 0
                        ang:RotateAroundAxis(ang:Right(), 0)
                        ang:RotateAroundAxis(ang:Up(), 0)
                        ang:RotateAroundAxis(ang:Forward(), 100)

                        self.LeftHandModel:SetPos(pos)
                        self.LeftHandModel:SetAngles(ang)
                        self:ArkPoserTaille(self.LeftHandModel, taille)
                        self.LeftHandModel:DrawModel()

                        if math.random(1, 40) == 1 then
                             local ed = EffectData()
                             ed:SetOrigin(pos + ang:Forward() * math.random(10, 40))
                             ed:SetMagnitude(1)
                             ed:SetScale(1)
                             util.Effect("StunstickImpact", ed)
                        end
                    end
                end
            end
        else
            if IsValid(self.LeftHandModel) then
                self.LeftHandModel:Remove()
                self.LeftHandModel = nil
            end
        end
    end

    function SWEP:OnRemove()
        if IsValid(self.LeftHandModel) then
            self.LeftHandModel:Remove()
            self.LeftHandModel = nil
        end
        return self.BaseClass.OnRemove(self)
    end

    function SWEP:Holster()
         if IsValid(self.LeftHandModel) then
            self.LeftHandModel:Remove()
            self.LeftHandModel = nil
        end
        return self.BaseClass.Holster(self)
    end
end

