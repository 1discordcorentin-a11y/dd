-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hoshigaki_charge/cl_init.lua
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

-- scratch reutilises pour le trace sol (consommes immediatement par TraceLine)
local TR_START = Vector()
local TR_END   = Vector()

function ENT:Initialize()
    self.sharkModel = ClientsideModel("models/arkaia/slayn/83/megalodon.mdl")
    if IsValid(self.sharkModel) then
        self.sharkModel:SetModelScale(0.01)
        self.sharkModel:SetModelScale(0.75, 0.25)
        self.sharkModel:SetMaterial("geams/slayn/arkaia/jutsu_rework/material_shark")
        self.sharkModel:SetNoDraw(true)
        self.sharkModel:ResetSequence(1)
        self.sharkModel:SetPlaybackRate(1)
    end

    local owner = self:GetOwner()
    if IsValid(owner) then
        self.GroundParticle = CreateParticleSystem(owner, "arkaia_aura_03_ground", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
    end

    self.LerpedPos = self:GetPos()
    self.LerpedAng = self:GetAngles()

    -- filter du trace sol creee une fois (l'owner est mis a jour en place a chaque trace)
    self._traceFilter = { self, self.sharkModel }
    self._nextTrace = 0
end

function ENT:DrawTranslucent()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if not IsValid(self.sharkModel) then return end

    -- Alpha borne a 1 : FrameTime() * 20 vaut deja 1,0 a 20 images/s, et le
    -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
    -- ca oscille au lieu de glisser, precisement quand le jeu rame.
    self.LerpedPos = LerpVector(math.min(FrameTime() * 20, 1), self.LerpedPos or owner:GetPos(), owner:GetPos())

    local targetAngle = owner:EyeAngles()
    targetAngle.p = 0
    targetAngle.r = 0

    -- trace sol throttle 10Hz, normale cachee (le LerpAngle existant lisse l'ecart)
    if CurTime() >= (self._nextTrace or 0) then
        self._nextTrace = CurTime() + 0.1
        self._traceFilter = self._traceFilter or { self, self.sharkModel }
        self._traceFilter[3] = owner -- mutation en place, zero alloc
        TR_START:SetUnpacked(self.LerpedPos.x, self.LerpedPos.y, self.LerpedPos.z + 50)
        TR_END:SetUnpacked(self.LerpedPos.x, self.LerpedPos.y, self.LerpedPos.z - 500)
        local trace = util.TraceLine({
            start = TR_START,
            endpos = TR_END,
            filter = self._traceFilter
        })
        self._groundNormal = (trace.Hit and trace.HitNormal) and trace.HitNormal or nil
    end

    if self._groundNormal then
        local normal = self._groundNormal
        local forward = targetAngle:Forward()
        local projected = forward - normal * forward:Dot(normal)
        projected:Normalize()
        targetAngle = projected:Angle()
    end

    self.LerpedAng = LerpAngle(FrameTime() * 10, self.LerpedAng or targetAngle, targetAngle)

    self.sharkModel:SetPos(self.LerpedPos)
    self.sharkModel:SetAngles(self.LerpedAng)
    self.sharkModel:DrawModel()
    self.sharkModel:FrameAdvance()

    if self.sharkModel:GetCycle() > 0.95 then
        self.sharkModel:SetCycle(0.95)
    end
end

function ENT:OnRemove()
    if IsValid(self.sharkModel) then
        self.sharkModel:Remove()
    end
    if IsValid(self.GroundParticle) then
        self.GroundParticle:StopEmission()
    end
end

function ENT:Draw() end

