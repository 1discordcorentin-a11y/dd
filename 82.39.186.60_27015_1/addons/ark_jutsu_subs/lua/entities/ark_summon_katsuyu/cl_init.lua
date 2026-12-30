-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_summon_katsuyu/cl_init.lua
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

local SCALE_VEC = Vector()

local MODEL          = "models/slayn/arkaia/arkaia_katsuyu/arkaia_katsuyu.mdl"
local FOLLOW_DIST    = 110
local STOP_DIST      = 70
local FOLLOW_MAX     = 800
local POS_LERP_SPEED = 4
local ANG_LERP_SPEED = 5

local function GetCachedSeq(eAnimal, sName)
    if not sName then return -1 end
    eAnimal._SeqCache = eAnimal._SeqCache or {}
    local id = eAnimal._SeqCache[sName]
    if id == nil then
        id = eAnimal:LookupSequence(sName) or -1
        eAnimal._SeqCache[sName] = id
    end
    return id
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-150, -150, -10), Vector(150, 150, 200))
end

function ENT:Draw() end

local function SetupVisual(self)
    if not IsValid(self.VisualEnt) then
        self.VisualEnt = ClientsideModel(MODEL)
        if IsValid(self.VisualEnt) then
            self.VisualEnt:SetNoDraw(true)
            self.VisualEnt:SetSkin(0)
        end
    end
end

function ENT:Think()
    SetupVisual(self)
    self:SetNextClientThink(CurTime() + 0.5)
    return true
end

function ENT:OnRemove()
    if IsValid(self.VisualEnt) then
        self.VisualEnt:Remove()
        self.VisualEnt = nil
    end
end

-- FindByClass throttle a 4Hz : le hook tournait chaque frame (table neuve +
-- scan) alors qu'il n'y a une invocation active que tres rarement.
local _katsuyus, _katsuyuScan = {}, 0

hook.Add("PostDrawOpaqueRenderables", "ARK_KatsuyuRender", function()
    local local_ply = LocalPlayer()
    if not IsValid(local_ply) then return end

    if CurTime() >= _katsuyuScan then
        _katsuyuScan = CurTime() + 0.25
        _katsuyus = ents.FindByClass("ark_summon_katsuyu")
    end
    if #_katsuyus == 0 then return end

    for _, ent in ipairs(_katsuyus) do
        if not IsValid(ent) then continue end
        local owner = ent:GetNWEntity("Ark_KatsuyuOwner")
        if not IsValid(owner) or not owner:IsPlayer() then continue end

        if not IsValid(ent.VisualEnt) then
            ent.VisualEnt = ClientsideModel(MODEL)
            if IsValid(ent.VisualEnt) then
                ent.VisualEnt:SetNoDraw(true)
                ent.VisualEnt:SetSkin(0)
            end
            continue
        end

        local visual = ent.VisualEnt
        local frameTime = FrameTime()

        local ang = owner:EyeAngles() ; ang.p = 0 ; ang.r = 0
        local target = owner:GetPos() + ang:Right() * 90 + ang:Forward() * -30

        visual._NextTrace = visual._NextTrace or 0
        visual._GroundZ   = visual._GroundZ or target.z
        if CurTime() >= visual._NextTrace then
            local tr = util.TraceLine({
                start  = target + Vector(0, 0, 60),
                endpos = target - Vector(0, 0, 1000),
                filter = { owner, visual }
            })
            visual._GroundZ   = tr.HitPos.z + 2
            visual._NextTrace = CurTime() + 0.1
        end
        target.z = visual._GroundZ

        visual.PosLerp = visual.PosLerp or target
        visual.AngLerp = visual.AngLerp or ang

        if visual.PosLerp:DistToSqr(target) > FOLLOW_MAX * FOLLOW_MAX then
            visual.PosLerp = target
        end

        local distSqr = visual.PosLerp:DistToSqr(target)
        local moving = distSqr > FOLLOW_DIST * FOLLOW_DIST
        if visual.IsMoving == nil then visual.IsMoving = false end

        if not visual.IsMoving and moving then
            visual.IsMoving = true
        elseif visual.IsMoving and distSqr < STOP_DIST * STOP_DIST then
            visual.IsMoving = false
        end

        if visual.IsMoving then
            visual.PosLerp = LerpVector(frameTime * POS_LERP_SPEED, visual.PosLerp, target)
        end

        local angTarget
        if visual.IsMoving and distSqr > 4 then
            local diff = (target - visual.PosLerp)
            diff.z = 0
            local angLook = diff:Angle()
            angLook.p = 0 ; angLook.r = 0
            angTarget = angLook
        else
            angTarget = Angle(0, ang.y, 0)
        end
        visual.AngLerp = LerpAngle(frameTime * ANG_LERP_SPEED, visual.AngLerp, angTarget)

        local scale = ent:GetNWFloat("Ark_KatsuyuScale", 1)
        -- Cache porte par le modele : une recreation reapplique toujours la taille.
        if visual._appliedScale ~= scale then
            visual._mtx = visual._mtx or Matrix()
            visual._mtx:Identity()
            SCALE_VEC:SetUnpacked(scale, scale, scale)
            visual._mtx:Scale(SCALE_VEC)
            visual:EnableMatrix("RenderMultiply", visual._mtx)
            visual._appliedScale = scale
        end

        visual:SetPos(visual.PosLerp)
        visual:SetAngles(visual.AngLerp)
        visual:SetupBones()
        visual:CreateShadow()
        visual:DrawModel()

        local desiredSeq = visual.IsMoving and "Run" or "Katsuyu_Idle_Loop"
        local desiredRate = visual.IsMoving and 1 or 0.4
        if visual._LastSeqName ~= desiredSeq then
            local id = GetCachedSeq(visual, desiredSeq)
            if id < 0 then
                id = GetCachedSeq(visual, "Katsuyu_Idle_Loop")
            end
            if id >= 0 then
                visual:SetSequence(id)
                visual:SetPlaybackRate(desiredRate)
                visual._LastSeqName = desiredSeq
            end
        else
            visual:SetPlaybackRate(desiredRate)
        end
        visual:FrameAdvance(frameTime)
    end
end)

