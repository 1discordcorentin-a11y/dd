-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hoshigaki_megalodon/cl_init.lua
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
    self.sharkModel = ClientsideModel("models/slayn/arkaia/arkaia_shark/arkaia_shark.mdl")
    if IsValid(self.sharkModel) then
        self.sharkModel:SetModelScale(0.01)
        self.sharkModel:SetModelScale(2, 0.5)
        self.sharkModel:SetMaterial("geams/slayn/arkaia/jutsu_rework/material_shark")
        self.sharkModel:SetNoDraw(true)
        local seq = self.sharkModel:LookupSequence("Shark_Aerial_Ninjutsu_SuperSharkBomb_Attack")
        self.sharkModel:ResetSequence(seq or 1)
        self.sharkModel:SetPlaybackRate(1)
    end

    self.Particle1 = CreateParticleSystem(self, "arkaia_aura_02_end", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
    self.Particle2 = CreateParticleSystem(self, "arkaia_aura_02_ground", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))

    self.LerpedPos = self:GetPos()
    self.LerpedAng = self:GetAngles()
    self.SpawnTime = CurTime()
    self.SwimTime = 0

    -- filter du trace sol creee une fois
    self._traceFilter = { self, self.sharkModel }
    self._nextTrace = 0
end

-- Volontairement vide : l'entite doit rester dans le leaf system pour etre
-- interpolee (pas de SetNoDraw serveur), mais la plaque ne doit pas se voir.
function ENT:Draw()
end

-- Code dormant : sous EF_NODRAW ce Draw ne tournait jamais en prod, le requin
-- ClientsideModel n'a donc jamais ete visible. Conserve tel quel, non appele.
function ENT:_DrawDormant()
    if not IsValid(self.sharkModel) then return end

    self.SwimTime = (self.SwimTime or 0) + FrameTime()

    local targetPos = self:GetPos()
    local targetAng = self:GetAngles()

    local age = CurTime() - self.SpawnTime
    local emergenceOffset = 0
    if age < 1.0 then
        emergenceOffset = Lerp(age / 1.0, -200, 30)
    else
        emergenceOffset = 30
    end

    local swimOffsetX = math.sin(self.SwimTime * 4) * 10
    local swimOffsetZ = math.sin(self.SwimTime * 6) * 8

    -- trace sol throttle 10Hz, resultat cache (le Lerp existant lisse l'ecart)
    if CurTime() >= (self._nextTrace or 0) then
        self._nextTrace = CurTime() + 0.1
        self._traceFilter = self._traceFilter or { self, self.sharkModel }
        TR_START:SetUnpacked(targetPos.x, targetPos.y, targetPos.z + 100)
        TR_END:SetUnpacked(targetPos.x, targetPos.y, targetPos.z - 500)
        local trace = util.TraceLine({
            start = TR_START,
            endpos = TR_END,
            filter = self._traceFilter
        })
        self._groundZ = trace.Hit and trace.HitPos.z or nil
    end

    local groundZ = self._groundZ or targetPos.z

    local finalPos = Vector(targetPos.x + swimOffsetX, targetPos.y, groundZ + emergenceOffset + swimOffsetZ)

    -- Alpha borne a 1 : FrameTime() * 15 vaut deja 1,0 a 15 images/s, et le
    -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
    -- ca oscille au lieu de glisser, precisement quand le jeu rame.
    self.LerpedPos = LerpVector(math.min(FrameTime() * 15, 1), self.LerpedPos or finalPos, finalPos)
    self.LerpedAng = LerpAngle(math.min(FrameTime() * 15, 1), self.LerpedAng or targetAng, targetAng)

    self.sharkModel:SetPos(self.LerpedPos)
    self.sharkModel:SetAngles(self.LerpedAng)
    self.sharkModel:DrawModel()
    self.sharkModel:FrameAdvance()
end

function ENT:OnRemove()
    if IsValid(self.sharkModel) then
        self.sharkModel:Remove()
    end

    if IsValid(self.Particle1) then
        self.Particle1:StopEmission()
    end
    if IsValid(self.Particle2) then
        self.Particle2:StopEmission()
    end
end

