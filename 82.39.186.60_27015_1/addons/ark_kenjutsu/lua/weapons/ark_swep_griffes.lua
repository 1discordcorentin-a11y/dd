-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_griffes.lua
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
SWEP.PrintName = "Griffes"
SWEP.Spawnable = true

SWEP.WorldModel = "models/slayn/arkaia/arkaia_griffe_2_2/arkaia_griffe_2_2.mdl"

SWEP.LeftHandModelPath = "models/slayn/arkaia/arkaia_griffe_1/arkaia_griffe_1.mdl"

function SWEP:Initialize()
    self.BaseClass.Initialize(self)

    if CLIENT then
        game.AddParticles("particles/arkaia_weapon_fx.pcf")
    end
    PrecacheParticleSystem("arkaia_swordhit_r_2")
end

if CLIENT then

    SWEP.LeftHandModel = nil
    SWEP.RightHandModel = nil

    -- Placement d'origine de la griffe DROITE : rendu sans reglage, et point
    -- de depart de l'editeur de position (evalue sur un os neutre).
    function SWEP.ArkPoseMain(pos, ang)
        pos = pos + ang:Forward() * 3 + ang:Right() * -4 + ang:Up() * 3
        ang:RotateAroundAxis(ang:Right(), -60)
        ang:RotateAroundAxis(ang:Up(), 0)
        ang:RotateAroundAxis(ang:Forward(), 0)
        return pos, ang
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        -- Taille reglee dans l'editeur : la griffe gauche suit la droite.
        local taille = 1

        if IsValid(owner) then

            if not IsValid(self.RightHandModel) then
                self.RightHandModel = ClientsideModel(self.WorldModel)
                if IsValid(self.RightHandModel) then
                    self.RightHandModel:SetNoDraw(true)
                    self.RightHandModel:SetParent(owner)
                end
            end

            if IsValid(self.RightHandModel) then
                local boneid = owner:LookupBone("ValveBiped.Bip01_R_Hand")
                if boneid then
                    local matrix = owner:GetBoneMatrix(boneid)
                    if matrix then
                        -- Position et taille reglees dans l'editeur, sinon le
                        -- placement d'origine ci-dessus.
                        local pos, ang
                        pos, ang, taille = self:ArkPlacementMain(owner,
                            matrix:GetTranslation(), matrix:GetAngles())

                        self.RightHandModel:SetPos(pos)
                        self.RightHandModel:SetAngles(ang)
                        self:ArkPoserTaille(self.RightHandModel, taille)
                        self.RightHandModel:DrawModel()
                    end
                end
            end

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

                        pos = pos + ang:Forward() * 6 + ang:Right() * -4 + ang:Up() * 3
                        ang:RotateAroundAxis(ang:Right(), 260)
                        ang:RotateAroundAxis(ang:Up(), 0)
                        ang:RotateAroundAxis(ang:Forward(), 0)

                        self.LeftHandModel:SetPos(pos)
                        self.LeftHandModel:SetAngles(ang)
                        self:ArkPoserTaille(self.LeftHandModel, taille)
                        self.LeftHandModel:DrawModel()
                    end
                end
            end
        else

            self:DrawModel()

            if IsValid(self.LeftHandModel) then
                self.LeftHandModel:Remove()
                self.LeftHandModel = nil
            end
            if IsValid(self.RightHandModel) then
                self.RightHandModel:Remove()
                self.RightHandModel = nil
            end
        end
    end

    function SWEP:OnRemove()
        if IsValid(self.LeftHandModel) then
            self.LeftHandModel:Remove()
            self.LeftHandModel = nil
        end
        if IsValid(self.RightHandModel) then
            self.RightHandModel:Remove()
            self.RightHandModel = nil
        end
        return self.BaseClass.OnRemove(self)
    end

    function SWEP:Holster()
         if IsValid(self.LeftHandModel) then
            self.LeftHandModel:Remove()
            self.LeftHandModel = nil
        end
        if IsValid(self.RightHandModel) then
            self.RightHandModel:Remove()
            self.RightHandModel = nil
        end
        return self.BaseClass.Holster(self)
    end
end

