-- oink.industries
-- lua source: addons/ark_trame/lua/entities/ent_ark_trame_souris.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Souris de feu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local CORPS = {
    "models/slayn/arkaia/arkaia_matatabi/souris/arkaia_matatabi_souris_s_corps_peau0.mdl",
    "models/slayn/arkaia/arkaia_matatabi/souris/arkaia_matatabi_souris_s_corps_peau2.mdl",
}
for _, m in ipairs(CORPS) do util.PrecacheModel(m) end

if CLIENT then
    function ENT:Draw() end

    local MAT = Matrix()
    function ENT:Think()
        local t = CurTime()
        if not self.Init then

            if self:GetNWString("ArkMatFx", "") == "" and self:GetNWString("ArkMatCorps", "") == "" then
                self.Attente = self.Attente or t
                if t - self.Attente < 0.2 then return end
            end
            self.Init = true
            self.T0 = t
            local ech = self:GetNWFloat("ArkMatCP1", 1)
            self.Corps = {}
            local liste = CORPS
            local nl = self:GetNWString("ArkMatCorps", "")
            if nl ~= "" then liste = string.Explode(";", nl) end
            if nl == "aucun" then liste = {} self.SansCorps = true end
            self.CroitT = self:GetNWFloat("ArkMatCroitT", 0)
            self.Croit0 = self:GetNWVector("ArkMatCroit0", Vector(1, 1, 1))
            self.Ech = ech
            for _, mdl in ipairs(liste) do
                local c = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
                if IsValid(c) then
                    c:SetModelScale(ech, 0)
                    local s = c:LookupSequence("seq")
                    if s and s >= 0 then c:ResetSequence(s) c.Duree = math.max(c:SequenceDuration(s), 0.05) end
                    c:SetPlaybackRate(0)
                    self.Corps[#self.Corps + 1] = c
                end
            end
            local nom = self:GetNWString("ArkMatFx", "")
            if nom ~= "" then
                local p = CreateParticleSystem(self, nom, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
                if p and p:IsValid() then
                    p:SetControlPoint(1, Vector(ech, 0, 0))
                    if ARK_MATATABI and ARK_MATATABI.SuiviCamera then ARK_MATATABI.SuiviCamera(p) end
                    self.Fx = p
                end
            end
        end

        local fd = self:GetNWFloat("ArkMatFondu", 0)
        local kf = 1
        if fd > 0 then
            kf = math.Clamp(1 - (t - fd) / math.max(self:GetNWFloat("ArkMatFonduD", 0.15), 0.01), 0, 1)
            if self.Fx and self.Fx:IsValid() and not self.FxArrete then self.Fx:StopEmission() self.FxArrete = true end
        end

        local a = self:GetAngles()
        local roulis = self:GetNWFloat("ArkMatRoulis", 0)
        if roulis ~= 0 then a = Angle(a) a:RotateAroundAxis(a:Forward(), roulis) end
        local F, L, U = a:Forward(), -a:Right(), a:Up()
        MAT:SetForward(L)
        MAT:SetRight(-U)
        MAT:SetUp(F)
        local ang = MAT:GetAngles()
        local pos = self:GetPos()

        local k = 1
        if self.CroitT > 0 then k = math.Clamp((t - self.T0) / self.CroitT, 0, 1) end
        for i, c in ipairs(self.Corps) do
            if IsValid(c) and i == 1 and self.CroitT > 0 then
                local v = self.Croit0 + (Vector(1, 1, 1) - self.Croit0) * k
                c.Matrice = c.Matrice or Matrix()
                c.Matrice:SetScale(v)
                c:EnableMatrix("RenderMultiply", c.Matrice)
            end
            if IsValid(c) and fd > 0 then
                c:SetModelScale(self.Ech * kf, 0)
                c:SetNoDraw(kf <= 0.01)
            end
            if IsValid(c) then
                c:SetPos(pos)
                c:SetAngles(ang)
                if c.Duree then c:SetCycle(((t - self.T0) / c.Duree) % 1) end
                c:InvalidateBoneCache()
            end
        end
        if self.Fx and self.Fx:IsValid() then self.Fx:SetControlPoint(0, pos) end
        self:SetNextClientThink(t)
        return true
    end

    function ENT:OnRemove()

        for _, c in ipairs(self.Corps or {}) do if IsValid(c) then c:Remove() end end
        if self.Fx and self.Fx:IsValid() then

            if self.SansCorps then self.Fx:StopEmissionAndDestroyImmediately() else self.Fx:StopEmission() end
        end
    end
    return
end

ARK_MATATABI = ARK_MATATABI or {}
function ARK_MATATABI.Souris(o)
    local e = ents.Create("ent_ark_trame_souris")
    if not IsValid(e) then return nil end
    e:SetPos(o.pos)
    e:SetAngles(o.dir:Angle())
    e:SetOwner(o.lanceur)
    e.Opts = o
    e:SetNWString("ArkMatFx", o.fx or "")
    e:SetNWFloat("ArkMatCP1", o.cp1 or 1)
    e:SetNWFloat("ArkMatRoulis", o.roulis or 0)
    if o.corps then e:SetNWString("ArkMatCorps", #o.corps == 0 and "aucun" or table.concat(o.corps, ";")) end
    if o.croissance then
        e:SetNWFloat("ArkMatCroitT", o.croissance.t)
        e:SetNWVector("ArkMatCroit0", o.croissance.depuis)
    end
    e:Spawn()
    e:Activate()
    return e
end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
    local o = self.Opts or {}
    self.V = (o.dir or self:GetForward()):GetNormalized() * (o.vitesse or 600)
    self.Dernier = CurTime()
    self.Fin = CurTime() + (o.duree or 3.33)
    self.Precedente = self:GetPos()
    self.CosCone = math.cos(math.rad(o.cone or 25))
    self:NextThink(CurTime())
end

function ENT:Eteindre(pos)
    if self.Fini then return end
    local o = self.Opts or {}
    if not o.extinction then self:Exploser(pos, nil, nil) return end
    self.Fini = true
    ParticleEffect(o.extinction, pos, self.V:Angle())
    self:SetNWFloat("ArkMatFonduD", o.fondu or 0.15)
    self:SetNWFloat("ArkMatFondu", CurTime())
    if o.SurImpact then
        local ok, err = pcall(o.SurImpact, self, pos, nil, nil, self.V:GetNormalized())
        if not ok then ErrorNoHalt("[ArkMatatabi] souris : " .. tostring(err) .. "\n") end
    end
    SafeRemoveEntityDelayed(self, (o.fondu or 0.15) + 0.05)
end

function ENT:Exploser(pos, normale, cible)
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    local function Fin()
        if o.SurImpact then
            local ok, err = pcall(o.SurImpact, self, self:GetPos(), normale, cible, self.V:GetNormalized())
            if not ok then ErrorNoHalt("[ArkMatatabi] souris : " .. tostring(err) .. "\n") end
        end
        SafeRemoveEntityDelayed(self, 0.05)
    end

    if (o.coller or 0) > 0 and IsValid(cible) and (cible:IsPlayer() or cible:IsNPC() or cible:IsNextBot()) then
        self.Colle = { cible = cible, fin = CurTime() + o.coller, decal = (pos - cible:WorldSpaceCenter()) * 0.5, fn = Fin }
        self:NextThink(CurTime())
        return
    end
    Fin()
end

function ENT:Think()
    local k = self.Colle
    if k then
        if not IsValid(k.cible) or CurTime() >= k.fin then
            self.Colle = nil
            k.fn()
            return
        end
        self:SetPos(k.cible:WorldSpaceCenter() + k.decal)
        self:NextThink(CurTime())
        return true
    end
    if self.Fini then return end
    local o = self.Opts or {}
    local dt = math.Clamp(CurTime() - self.Dernier, 0, 0.1)
    self.Dernier = CurTime()
    local V = self.V

    V.z = V.z - (o.gravite or 0) * dt
    local cible = o.cible
    if o.verrou and IsValid(cible) and (not cible:IsPlayer() or cible:Alive()) then

        local n = V:Length()
        local d = V / math.max(n, 0.001)
        local voulu = cible:WorldSpaceCenter() - self:GetPos()
        voulu:Normalize()
        local dot = math.Clamp(d:Dot(voulu), -1, 1)
        local th = math.acos(dot)
        local maxa = math.rad(o.virage or 270) * dt
        if th <= maxa then
            d = voulu
        elseif th > 1e-4 then
            local sn = math.sin(th)
            if sn < 1e-3 then
                d = (d + cible:GetUp() * 0.05):GetNormalized()
            else
                local k = maxa / th
                d = d * (math.sin((1 - k) * th) / sn) + voulu * (math.sin(k * th) / sn)
                d:Normalize()
            end
        end
        n = math.max(n, cible:GetVelocity():Length() * (o.poursuite or 1))
        V = d * n
    elseif IsValid(cible) and (not cible:IsPlayer() or cible:Alive()) and (o.guidage or 0) > 0 then
        local n = V:Length()
        local d = V / math.max(n, 0.001)
        local voulu = cible:WorldSpaceCenter() - self:GetPos()
        voulu:Normalize()
        if d:Dot(voulu) >= self.CosCone then
            local fr = 1 - (1 - o.guidage) ^ (dt * 30)
            d = d * (1 - fr) + voulu * fr
            d:Normalize()
            V = d * n
        end
    end
    self.V = V
    local pos = self:GetPos() + V * dt
    self:SetPos(pos)
    self:SetAngles(V:Angle())
    local lanceur = o.lanceur
    local r = o.rayon or 9
    local tr = util.TraceHull({
        start = self.Precedente, endpos = pos,
        mins = Vector(-r, -r, -r), maxs = Vector(r, r, r),
        filter = function(e)
            if e == self or e == lanceur then return false end
            if o.ignorer_persos and (e:IsPlayer() or e:IsNPC() or e:IsNextBot()) then return false end
            if e:IsPlayer() then return e:Alive() end
            return e:IsWorld() or e:IsNPC() or e:IsNextBot() or IsValid(e:GetPhysicsObject())
        end,
        mask = MASK_SHOT_HULL,
        ignoreworld = o.rayon_monde ~= nil,
    })

    if o.rayon_monde then
        local rm = o.rayon_monde
        local trm = util.TraceHull({
            start = self.Precedente, endpos = pos, mins = Vector(-rm, -rm, -rm), maxs = Vector(rm, rm, rm),
            filter = function(e) return e:IsWorld() end, mask = MASK_SOLID,
        })
        if trm.Hit and (not tr.Hit or trm.Fraction < tr.Fraction) then tr = trm end
    end
    if tr.Hit then
        local c = IsValid(tr.Entity) and not tr.Entity:IsWorld() and tr.Entity or nil
        self:SetPos(tr.HitPos)
        self:Exploser(tr.HitPos, tr.HitNormal, c)
        return
    end
    self.Precedente = pos
    if o.portee_max then
        local org = o.origine or o.pos
        local hors = org and pos:DistToSqr(org) > o.portee_max * o.portee_max
        if not hors and o.verrou and IsValid(cible) and org then
            hors = cible:WorldSpaceCenter():DistToSqr(org) > o.portee_max * o.portee_max
        end
        if hors then self:Eteindre(pos) return end
    end
    if CurTime() > self.Fin then
        if o.extinction then self:Eteindre(pos) else self:Exploser(pos, nil, nil) end
        return
    end
    self:NextThink(CurTime())
    return true
end

