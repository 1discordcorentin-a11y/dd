-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suitonb_requin.lua
-- Suiton B « Requins en orbite » : un requin (orbite autour du lanceur, depart, vol, touche).
-- Meme loi de vol au serveur et au client (pas fixe de 1/66 s) ; le client ajoute le reste de l'image : mouvement continu.
-- Rendu : UN modele anime partage par tous les requins, repose avant chaque dessin. Source : requin 2efb_skd01.

AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Requin en orbite (Suiton B)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Arkaia (natures V2, 12/12/2026) : sans le kit (mode 0 du socle), l'entite reste inerte.
if not ARK_SUITONB then return end

local S = ARK_SUITONB
local O = S.ORBITE
local PAS = 1 / 66
local Z = Vector(0, 0, 1)
local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Depart")       -- s apres T0 (99 = encore en orbite)
    self:NetworkVar("Float", 2, "Theta")        -- angle a l'apparition
    self:NetworkVar("Float", 3, "TImpact")      -- s apres T0 (-1 = pas encore)
    self:NetworkVar("Float", 4, "Haut")         -- hauteur de l'orbite au-dessus des pieds du lanceur
    self:NetworkVar("Vector", 0, "PosDep")      -- place au depart
    self:NetworkVar("Vector", 1, "Centre")      -- dernier centre connu de l'orbite
    self:NetworkVar("Vector", 2, "PImpact")
    self:NetworkVar("Vector", 3, "DepTan")      -- cap au depart (tangente de l'orbite)
    self:NetworkVar("Vector", 4, "DepDir")      -- direction visee au depart
    self:NetworkVar("Vector", 5, "DepG")        -- point vise au depart (fixe)
end

function ENT:UpdateTransmitState() return TRANSMIT_PVS end

-- centre de l'orbite = le lanceur maintenant, sinon le dernier centre connu
function ENT:CentreOrbite()
    local ow = self:GetOwner()
    if IsValid(ow) then return ow:GetPos() + Vector(0, 0, self:GetHaut()) end
    return self:GetCentre()
end

-- place et cap sur l'orbite, t secondes apres l'apparition
function ENT:PosOrbite(t)
    local th0, r = self:GetTheta(), O.rayon
    local th = th0 + O.omega * t
    local cs, sn = math.cos(th), math.sin(th)
    local u = math.Clamp(t / O.formation, 0, 1)
    local ph = 2 * math.pi * t / O.periode_houle + 1.7 * th0
    local dz = -O.sortie * (1 - u) ^ 2 + O.houle * math.sin(ph)
    local dzdt = O.houle * 2 * math.pi / O.periode_houle * math.cos(ph) + 2 * O.sortie * (1 - u) / O.formation * (u < 1 and 1 or 0)
    local v = O.omega * r
    local d = Vector(-sn * v, cs * v, dzdt)
    d:Normalize()
    return self:CentreOrbite() + Vector(cs * r, sn * r, dz), d
end

-- distance de la tete au corps d'un joueur (axe vertical, de 12 a 62 u au-dessus des pieds)
local function DistanceCorps(e, p)
    local b = e:GetPos()
    b.z = math.Clamp(p.z, b.z + 12, b.z + 62)
    return p:Distance(b)
end

-- vol apres le depart, jusqu'a t ; Test(ent, tete_avant, tete, dir, dist) -> true pour s'arreter.
-- Un requin parti de derriere le lanceur file d'abord le long de son orbite : il contourne le lanceur.
function ENT:Vol(t, Test)
    local T = self:GetDepart()
    local s = self.Sim
    if not s or s.T ~= T then
        s = { pos = self:GetPosDep(), t = T, T = T, dist = 0, dir = self:GetDepTan(), v = O.vitesse * O.v0, b = 0, G = self:GetDepG() }
        self.Sim = s
        local D, c0, bt = self:GetDepDir(), s.pos, self:GetCentre()
        local rad, Dh = Vector(c0.x - bt.x, c0.y - bt.y, 0), Vector(D.x, D.y, 0)
        if rad:LengthSqr() > 1 and Dh:LengthSqr() > 1e-4 then rad:Normalize() Dh:Normalize() s.b = math.max(0, -rad:Dot(Dh)) end
        if s.b < 0.15 then s.b = 0 end
        s.vise = s.G:LengthSqr() > 1
        if not s.vise then s.b = 0 end
        local vg, d0 = s.vise and (s.G - s.pos) or D, s.dir
        s.y0, s.z0 = math.atan2(d0.y, d0.x), d0.z
        local a = (math.atan2(vg.y, vg.x) - s.y0 + math.pi) % (2 * math.pi) - math.pi
        s.vir = 0.2 + 0.16 * math.abs(a)         -- duree du virage : 90 deg = 0,45 s, 180 deg = 0,7 s
    end
    local v0 = O.v0 + (0.6 - O.v0) * s.b
    local n = 0
    while not s.fin and s.t + PAS <= t and n < 900 do
        n = n + 1
        s.t = s.t + PAS
        local tau = s.t - T
        local dir = s.fixe
        if not dir then
            local k = Lisse(tau / s.vir)
            local vg = s.G - (s.pos + s.dir * O.tete)
            if not s.vise or vg:LengthSqr() < 1 then vg = self:GetDepDir() end
            vg:Normalize()
            local dy = (math.atan2(vg.y, vg.x) - s.y0 + math.pi) % (2 * math.pi) - math.pi
            if dy < -2.6 then dy = dy + 2 * math.pi end      -- derriere le lanceur : il finit son tour, sans demi-tour sec
            if s.dy and math.abs(dy - s.dy) > math.pi then dy = dy + (s.dy > dy and 2 or -2) * math.pi end
            s.dy = dy
            local z = s.z0 * (1 - k) + vg.z * k
            local h = math.sqrt(math.max(0, 1 - z * z))
            dir = Vector(math.cos(s.y0 + dy * k) * h, math.sin(s.y0 + dy * k) * h, z)
            if tau >= s.vir then s.fixe = vg dir = vg end
            dir:Normalize()
        end
        local v = O.vitesse * (v0 + (1 - v0) * Lisse(tau / O.elan))
        local t0 = s.pos + s.dir * O.tete
        s.pos = s.pos + dir * (v * PAS)
        s.dir = dir
        s.v = v
        s.dist = s.dist + v * PAS
        if Test(self, t0, s.pos + dir * O.tete, dir, s.dist) or s.dist >= O.portee + 200 then s.fin = true end
    end
    return s
end

-- ============================================================= serveur
if SERVER then
    function ENT:Initialize()
        self:SetModel("models/hunter/blocks/cube025x025x025.mdl")      -- jamais dessine : le client dessine le modele partage
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
    end

    -- o : { lanceur, theta, hauteur, SurImpact(ent, pos, dir, victime, sans_degats) }
    function S.Requin(o)
        local e = ents.Create("ark_suitonb_requin")
        if not IsValid(e) then return end
        e.SurImpact = o.SurImpact
        e:SetOwner(o.lanceur)
        e.Filtre = { e, o.lanceur }
        e:SetT0(CurTime())
        e:SetDepart(99)
        e:SetTImpact(-1)
        e:SetTheta(o.theta)
        e:SetHaut(o.hauteur)
        e:SetCentre(o.lanceur:GetPos() + Vector(0, 0, o.hauteur))
        local p, d = e:PosOrbite(0)
        e.Cap = d
        e:SetPos(p)
        e:Spawn()
        e:Activate()
        return e
    end

    function ENT:LancerVers(G)
        if self.Impacte or self:GetDepart() < 90 then return false end
        local t = CurTime() - self:GetT0()
        local p, d = self:PosOrbite(t)
        local D = G - (p + d * O.tete)
        if D:LengthSqr() < 100 then D = Vector(d) end
        D:Normalize()
        self:SetCentre(self:CentreOrbite())
        self:SetPosDep(p)
        self:SetDepTan(d)
        self:SetDepDir(D)
        self:SetDepG(G)
        self:SetDepart(t)
        self.Sim = nil
        return true
    end

    function ENT:Impacter(pos, dir, victime, sans_degats)
        if self.Impacte then return end
        self.Impacte = true
        self:SetTImpact(CurTime() - self:GetT0())
        self:SetPImpact(pos)
        self:SetPos(pos)
        local ok, err = pcall(self.SurImpact, self, pos, dir, victime, sans_degats)
        if not ok then ErrorNoHalt("[ArkSuitonB] requin : " .. tostring(err) .. "\n") end
        SafeRemoveEntityDelayed(self, 0.5)
    end

    local TR = {}
    local DECOR = { mask = MASK_SOLID, output = TR }
    local VUE = { mask = MASK_SOLID_BRUSHONLY, output = TR }
    local function Test(self, t0, tete, dir, dist)
        local lan = self:GetOwner()
        for _, e in player.Iterator() do
            if e ~= lan and DistanceCorps(e, tete) <= O.touche and S.Visable(lan, e) then
                VUE.start, VUE.endpos = tete, e:WorldSpaceCenter()
                util.TraceLine(VUE)
                if not TR.Hit then self.Touche, self.Victime = tete, e return true end
            end
        end
        DECOR.start, DECOR.endpos, DECOR.filter = t0, tete, self.Filtre
        util.TraceLine(DECOR)
        local q = TR.Entity
        if TR.Hit and not (IsValid(q) and (q:IsPlayer() or q:IsNPC())) then self.Touche = Vector(TR.HitPos) return true end
        if dist >= O.portee then self.Touche = tete return true end
        return false
    end

    function ENT:Think()
        local now = CurTime()
        if self.Impacte then self:NextThink(now + 1) return true end
        local t = now - self:GetT0()
        if t > 12 or not IsValid(self:GetOwner()) then self:Impacter(self:GetPos(), self.Cap, nil, true) return end      -- garde-fou
        if t < self:GetDepart() then
            local p, d = self:PosOrbite(t)
            self:SetPos(p)
            self.Cap = d
            if now >= (self.ProchainCentre or 0) then
                self.ProchainCentre = now + 0.2
                self:SetCentre(self:CentreOrbite())
            end
        else
            local s = self:Vol(t, Test)
            self:SetPos(s.pos)
            self.Cap = s.dir
            if self.Touche then self:Impacter(self.Touche, s.dir, self.Victime) elseif s.fin then self:Impacter(s.pos, s.dir) end
        end
        self:NextThink(now)
        return true
    end
    return
end

-- ============================================================= client
-- le client s'arrete au contact en attendant la touche du serveur (quelques ms)
local TRC = {}
local DECORC = { mask = MASK_SOLID_BRUSHONLY, output = TRC }
local function TestC(self, t0, tete)
    local lan = self:GetOwner()
    for _, e in player.Iterator() do
        if e ~= lan and DistanceCorps(e, tete) <= O.touche and e:Alive() then return true end
    end
    DECORC.start, DECORC.endpos = t0, tete
    util.TraceLine(DECORC)
    return TRC.Hit
end

-- etat affiche a cet instant, dans self.St (meme table a chaque image) ; false = plus rien a dessiner
function ENT:Etat()
    local t = CurTime() - self:GetT0()
    local T, ti = self:GetDepart(), self:GetTImpact()
    local st = self.St
    if ti >= 0 and t >= ti then
        -- le museau s'enfonce dans la gerbe
        local u = math.Clamp((t - ti) / O.fondu, 0, 1)
        st.a = 1 - u
        if u >= 1 then return false end
        st.pos = self:GetPImpact() + st.dir * (70 * u - O.tete - 8)
        st.courbe, st.ech, st.gueule, st.charge = 0, 1, 1, true
        return true
    end
    if t < T then
        st.pos, st.dir = self:PosOrbite(math.max(t, 0))
        st.courbe, st.charge = 1, false
        st.a = math.Clamp(t / 0.12, 0, 1)
        st.ech = 0.35 + 0.65 * Lisse(t / O.formation)
        st.gueule = 0.07 / O.gueule * (0.5 + 0.5 * math.sin(2 * math.pi * t / 0.9 + 1.3 * self:GetTheta()))
        self.DernierOrbite, self.DernierT = st.pos, t
        return true
    end
    -- recalage doux (0,25 s) : le client tournait autour de SA vue du lanceur, le serveur part de la sienne
    if self.DernierOrbite and not self.RecalT then
        local td = self.DernierT
        local p0
        if td > T then
            local s0 = self:Vol(td, TestC)
            p0 = s0.pos + s0.dir * (s0.v * math.Clamp(td - s0.t, 0, PAS))
        else
            p0 = self:GetPosDep() + self:GetDepTan() * (O.omega * O.rayon * (td - T))
        end
        self.Recal, self.RecalT = self.DernierOrbite - p0, t
    end
    local s = self:Vol(t, TestC)
    local pos = Vector(s.pos)
    if not s.fin then pos:Add(s.dir * (s.v * math.Clamp(t - s.t, 0, PAS))) end
    if self.RecalT then
        local k = 1 - Lisse((t - self.RecalT) / 0.25)
        if k > 0 then pos:Add(self.Recal * k) end
    end
    st.pos, st.dir, st.a, st.ech, st.charge = pos, s.dir, 1, 1, true
    st.courbe = 1 - Lisse((t - T) / s.vir)        -- le corps se deroule pendant le virage
    st.gueule = Lisse((t - T) / 0.16)             -- la gueule s'ouvre au depart
    return true
end

local M_OMBRE = Material(S.MAT .. "ombre")
local CSM
function S.ModeleRequin()
    if not IsValid(CSM) then
        CSM = ClientsideModel(S.MDL_REQUIN, RENDERGROUP_OTHER)
        if IsValid(CSM) then
            CSM:SetNoDraw(true)
            CSM:ResetSequence(math.max(0, CSM:LookupSequence("nage")))
            CSM:SetPlaybackRate(0)
        end
    end
    return CSM
end

function ENT:Initialize()
    self.St = { a = 0, dir = Vector(1, 0, 0), pos = self:GetPos() }
    self.Cyc = (self:EntIndex() * 0.37) % 1
end
function ENT:Draw() end

local MN, MX = Vector(), Vector()
local TRS = {}
local BAS = { mask = MASK_SOLID_BRUSHONLY, output = TRS }
function ENT:Think()
    local now = CurTime()
    if not self:Etat() then self:SetNextClientThink(now + 1) return true end
    local st = self.St
    local p = st.pos
    -- battement de queue : calme en tournant, rapide en chargeant
    self.Cyc = (self.Cyc + FrameTime() * (st.charge and 3.4 or 1.5)) % 1
    -- ombre mouillee : sol cherche 10 fois par seconde au plus
    if now >= (self.ProchainSol or 0) then
        self.ProchainSol = now + 0.1
        BAS.start, BAS.endpos = p, p - Z * 220
        util.TraceLine(BAS)
        self.SolZ = TRS.Hit and TRS.HitPos.z + 0.6 or nil
    end
    MN:SetUnpacked(p.x - 130, p.y - 130, p.z - 130)
    MX:SetUnpacked(p.x + 130, p.y + 130, p.z + 130)
    self:SetRenderBoundsWS(MN, MX)
    self:SetNextClientThink(now)
    return true
end

local COL, VO = Color(255, 255, 255, 255), Vector()
function ENT:DrawTranslucent()
    local st, csm = self.St, S.ModeleRequin()
    if st.a <= 0.01 or not IsValid(csm) then return end
    local pos, d = st.pos, st.dir
    if self.SolZ then
        COL.a = 75 * st.a
        VO:SetUnpacked(pos.x - 28 * d.x, pos.y - 28 * d.y, self.SolZ)
        render.SetMaterial(M_OMBRE)
        render.DrawQuadEasy(VO, Z, 100, 38, COL, -math.deg(math.atan2(-d.y, -d.x)))
    end
    -- toujours a plat : lacet + tangage limite
    local a = d:Angle()
    a.p = math.Clamp(math.NormalizeAngle(a.p), -9, 9)
    a.r = 0
    csm:SetPos(pos)
    csm:SetAngles(a)
    csm:SetModelScale(st.ech, 0)
    csm:SetPoseParameter("courbe", math.Clamp(st.courbe, 0, 1))
    csm:SetPoseParameter("gueule", math.Clamp(st.gueule, 0, 1))
    csm:SetCycle(self.Cyc)
    csm:InvalidateBoneCache()
    csm:SetupBones()
    S.Lumiere(pos, EyePos())
    csm:DrawModel()
    S.LumiereFin()
end

