-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_bomb/cl_init.lua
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

local BOMB_MODEL = "models/slayn/arkaia/arkaia_jiton_bomb/arkaia_jiton_bomb.mdl"

-- Vector scratch (copie par Matrix:Scale, jamais retenu)
local SCALE_VEC = Vector()

function ENT:Initialize()
    self.CSModel = ClientsideModel(BOMB_MODEL)
    if IsValid(self.CSModel) then
        self.CSModel:SetNoDraw(true)
    end

    self.SpawnTime = RealTime()
    self.Scale = 0

    ParticleEffectAttach("arkaia_wormhole_green_large_inner_rings_2_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Think()

    self.Scale = Lerp(FrameTime() * 3, self.Scale, 1)
    if self.Scale > 0.99 then self.Scale = 1 end -- snap : fige la matrice
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local pos = self:GetPos()
    local time = RealTime() - self.SpawnTime

    pos.z = pos.z + math.sin(time * 2) * 10

    local ang = Angle(0, time * 90, 0)

    self.CSModel:SetPos(pos)
    self.CSModel:SetAngles(ang)

    -- matrice re-appliquee uniquement quand le scale change (une Matrix par entite)
    if self.Scale ~= self.CSModel._appliedScale then
        self.CSModel._mtx = self.CSModel._mtx or Matrix()
        self.CSModel._mtx:Identity() -- OBLIGATOIRE : Scale multiplie
        SCALE_VEC:SetUnpacked(self.Scale, self.Scale, self.Scale)
        self.CSModel._mtx:Scale(SCALE_VEC)
        self.CSModel:EnableMatrix("RenderMultiply", self.CSModel._mtx)
        self.CSModel._appliedScale = self.Scale
    end

    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

