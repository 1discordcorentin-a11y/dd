-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_lame_hashira.lua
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

SWEP.Base        = "ark_swep_base_kenjutsu"
SWEP.PrintName   = "Lame Hashira"
SWEP.WorldModel  = "models/slayn/arkaia/arkaia_sword_18/arkaia_sword_18.mdl"
SWEP.Spawnable   = true
SWEP.Damage      = 45

-- Angles de prise inversée (reverse grip) par défaut.
-- Ajustables via l'éditeur staff sans toucher à ce fichier.
SWEP.HashiraReversePos = Vector(3, 4, -3)
SWEP.HashiraReverseAng = Angle(0, 180, 0)

function SWEP:Initialize()
    self:SetHoldType("knife")

    if ARK_SWORD_CONFIG then
        local cfg = ARK_SWORD_CONFIG:GetConfig(self:GetClass())
        if cfg then
            self.Damage      = cfg.damage      or self.Damage
            self.Range       = cfg.range       or self.Range
            self.AttackDelay = cfg.attackDelay or self.AttackDelay
        end
    end

    -- Cet Initialize n'appelle pas celui de la base : on pose la baseline nous-memes
    -- pour que DoSlash puisse relire la portee live du panel d'equilibrage.
    self._ArkCfgRange = self.Range
end

if CLIENT then
    function SWEP:DrawWorldModel()
        if self.ArkMarquerDessin then self:ArkMarquerDessin(self) end
        local ply = self:GetOwner()
        if not IsValid(ply) then self:DrawModel() return end

        -- Respect l'éditeur staff s'il est actif
        local itemID        = ply:GetNWString("ArkMainItem", "")
        local swepClassHeld = ArkSwordOffsets and ArkSwordOffsets:GetSwepClass(itemID)
        local staffActive   = StaffSwordEditing
            and ply == LocalPlayer()
            and StaffSwordEditing.swepClass
            and swepClassHeld
            and StaffSwordEditing.swepClass == swepClassHeld
        -- Éditeur de position du joueur (inventaire) : aperçu en direct. Sans
        -- lui la lame en main ne bougeait pas pendant le réglage, elle ne
        -- changeait qu'après la sauvegarde.
        local editorActive  = ArkSwordEditing
            and ArkSwordEditing.itemID == itemID
            and ply == LocalPlayer()

        if not IsValid(self._hashiraCSM) or self._hashiraCSMPath ~= self.WorldModel then
            if IsValid(self._hashiraCSM) then self._hashiraCSM:Remove() end
            self._hashiraCSM     = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            self._hashiraCSMPath = self.WorldModel
            if IsValid(self._hashiraCSM) then self._hashiraCSM:SetNoDraw(true) end
        end

        if not IsValid(self._hashiraCSM) then self:DrawModel() return end

        ply:SetupBones(BONE_USED_BY_ANYTHING, 0)
        local boneIdx = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        if not boneIdx then self:DrawModel() return end

        local matrix = ply:GetBoneMatrix(boneIdx)
        if not matrix then self:DrawModel() return end

        local bonePos = matrix:GetTranslation()
        local boneAng = matrix:GetAngles()

        -- La taille n'est lue QUE dans les branches où l'on lit déjà la position
        -- de cette arme-ci. Le repli Shibuki plus bas garde 1 : y prendre son
        -- "s" donnerait à la Hashira la taille d'une autre lame.
        local handPos, handAng, handScale

        if editorActive then
            local h  = ArkSwordEditing.hand
            handPos  = Vector(h.x or 0, h.y or 0, h.z or 0)
            handAng  = Angle(h.p or 0, h.w or 0, h.r or 0)
            handScale = tonumber(h.s) or 1
        elseif staffActive then
            local h  = StaffSwordEditing.hand
            handPos  = Vector(h.x or 0, h.y or 0, h.z or 0)
            handAng  = Angle(h.p or 0, h.w or 0, h.r or 0)
            handScale = tonumber(h.s) or 1
        elseif ArkSwordOffsets and ArkSwordOffsets:HasAnyHandOffsets(ply, itemID) then
            -- Offsets personnalisés pour lame_hashira (joueur ou global)
            handPos, handAng = ArkSwordOffsets:GetEffectiveHandOffsets(ply, itemID)
            handScale = ArkSwordOffsets.GetEffectiveHandScale
                and ArkSwordOffsets:GetEffectiveHandScale(ply, itemID) or 1
        else
            -- Fallback : offsets globaux de Shibuki
            local shibGlobal = ArkSwordOffsets
                and ArkSwordOffsets.GlobalOffsets
                and ArkSwordOffsets.GlobalOffsets["ark_swep_shibuki"]
            if shibGlobal and shibGlobal.hand then
                local t = shibGlobal.hand
                handPos = Vector(tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0)
                handAng = Angle(tonumber(t.p) or 0, tonumber(t.w) or 0, tonumber(t.r) or 0)
            else
                handPos = self.HashiraReversePos
                handAng = self.HashiraReverseAng
            end
        end

        local finalPos, finalAng = LocalToWorld(handPos, handAng, bonePos, boneAng)

        self._hashiraCSM:SetPos(finalPos)
        self._hashiraCSM:SetAngles(finalAng)
        -- Compare a la derniere valeur POSEE : GetModelScale rend un float32,
        -- l'egalite avec le double Lua echoue presque toujours.
        handScale = handScale or 1
        if self._hashiraCSM._arkScaleApplied ~= handScale then
            self._hashiraCSM:SetModelScale(handScale, 0)
            self._hashiraCSM._arkScaleApplied = handScale
        end
        if self.ArkMarquerDessin then self:ArkMarquerDessin(self._hashiraCSM) end
        self._hashiraCSM:SetupBones()
        self._hashiraCSM:DrawModel()
    end

    function SWEP:OnRemove()
        if IsValid(self._hashiraCSM) then
            self._hashiraCSM:Remove()
            self._hashiraCSM = nil
        end
    end
end

