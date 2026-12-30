-- oink.industries
-- lua source: addons/ark_doors/lua/entities/ark_door/cl_init.lua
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

include("shared.lua")

-- Rendu : deux ClientsideModels parentes a l'entite invisible.
--  - cadre (sModel) fixe sur la pose de la porte
--  - battant (sDoorModel) avec un leger swing quand la porte est "active"
--
-- Les deux modeles sont parentes a la porte : tant que la porte ne bouge pas et
-- que le battant ne tourne pas, leur pose ne change pas. On ne la redonne donc
-- que quand la position, l'angle ou l'ouverture ont change depuis l'image
-- d'avant (09/12/2026, FPS : 4 appels moteur et 2 angles neufs par porte et par
-- image en moins). Coupe-circuit serveur : ark_portes_rapides 0.
local cvPortes

function ENT:Think()
    local iDoorType = self:GetDoorType()
    if iDoorType == 0 then return end

    local tDoor = ARK_DOORS and ARK_DOORS.Config and ARK_DOORS.Config.tDoorsType[iDoorType]
    if not tDoor then return end

    local pos = self:GetPos()
    local ang = self:GetAngles()

    cvPortes = cvPortes or GetConVar("ark_portes_rapides")
    local memePose = (cvPortes == nil or cvPortes:GetBool())
        and self.vPoseVue == pos and self.aPoseVue == ang
    self.vPoseVue, self.aPoseVue = pos, ang

    -- Cadre
    if tDoor.sModel then
        if not IsValid(self.eFrame) or self.iLastDoorType ~= iDoorType then
            if IsValid(self.eFrame) then self.eFrame:Remove() end
            self.eFrame = ClientsideModel(tDoor.sModel)
            self.bCadrePose = nil
            if IsValid(self.eFrame) then
                self.eFrame:SetParent(self)
                self.eFrame:DrawShadow(false)
            end
        end
        if IsValid(self.eFrame) and not (memePose and self.bCadrePose) then
            self.eFrame:SetPos(pos)
            self.eFrame:SetAngles(ang)
            self.bCadrePose = true
        end
    end

    -- Battant
    if tDoor.sDoorModel then
        if not IsValid(self.eDoor) or self.iLastDoorType ~= iDoorType then
            if IsValid(self.eDoor) then self.eDoor:Remove() end
            self.eDoor = ClientsideModel(tDoor.sDoorModel)
            self.fLerpPose = nil
            if IsValid(self.eDoor) then
                self.eDoor:SetParent(self)
                self.eDoor:DrawShadow(false)
            end
        end
        if IsValid(self.eDoor) then
            self.iOpenLerp = Lerp(FrameTime() * 5, self.iOpenLerp or 0, self:GetIsActive() and 1 or 0)
            if not (memePose and self.fLerpPose == self.iOpenLerp) then
                local swing = ((iDoorType % 2 == 0) and -15 or 15) * self.iOpenLerp
                self.eDoor:SetPos(pos)
                self.eDoor:SetAngles(ang + Angle(0, swing, 0))
                self.fLerpPose = self.iOpenLerp
            end
        end
    end

    self.iLastDoorType = iDoorType
end

function ENT:Draw() end   -- l'entite elle-meme reste invisible

function ENT:Initialize()
    self:CallOnRemove("ARK_Doors_Cleanup", function(s)
        if IsValid(s.eFrame) then s.eFrame:Remove() end
        if IsValid(s.eDoor)  then s.eDoor:Remove()  end
    end)
end

