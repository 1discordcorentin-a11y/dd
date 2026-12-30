-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ark_rita_soleil.lua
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

-- LE SOLEIL ARDENT (technique de Rita). Etats :
--   CHARGE   il nait au bout du doigt et grossit jusqu'a sa taille, au-dessus du lanceur (lanceur immobile)
--   ATTENTE  il plane au-dessus du lanceur : clic gauche = lance sur la cible visee, Espace = monter dessus
--            (sans choix, il part seul a la fin)
--   VOL      il poursuit sa cible a travers tout (inesquivable) et explose a son contact ; sans cible, vers le point vise
--   MONTURE  le lanceur le chevauche et le pilote (comme l'oiseau Bakuton) ; E = le lacher SOUS soi
--   CHUTE    lache vers le bas, il tombe et explose au sol ou au premier corps
-- Tous les nombres : arbre RITA_TREE, technique rita_soleil_ardent (panel).
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Soleil ardent"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ArkNonInterceptable = true          -- ni la roue de la Chastiefol ni aucune parade ne l'arretent

local CHARGE, ATTENTE, VOL, MONTURE, CHUTE = 0, 1, 2, 3, 4
ENT.ETATS = { CHARGE = CHARGE, ATTENTE = ATTENTE, VOL = VOL, MONTURE = MONTURE, CHUTE = CHUTE }
local UP = Vector(0, 0, 1)

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Etat")
    self:NetworkVar("Float", 0, "Rayon")
    self:NetworkVar("Float", 1, "T0")
    self:NetworkVar("Float", 2, "EtatT")
    self:NetworkVar("Entity", 0, "Cible")
    self:NetworkVar("Entity", 1, "Cavalier")
end

local function Tech() return ARK_RITA.Tech("rita_soleil_ardent") end
local function Num(t, k, d) return tonumber(t and t[k]) or d end
local function Doux(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

-- ou se dessine / se tient le soleil : sous les pieds du cavalier quand il le chevauche
function ENT:Centre()
    local c = self:GetCavalier()
    if self:GetEtat() == MONTURE and IsValid(c) then
        return c:GetPos() - UP * (self:GetRayon() + 4)
    end
    return self:GetPos()
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_junk/PopCan01a.mdl")
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        local now = CurTime()
        self:SetT0(now)
        self:SetEtatT(now)
        self:SetEtat(CHARGE)
        self:SetRayon(6)
        self.vitesse = 0
        self.dir = Vector(0, 0, 1)
        local ply = self.Lanceur
        if IsValid(ply) and ARK_CC and ARK_CC.Add then
            ARK_CC.Add(ply, "root", "rita_soleil", Num(Tech(), "charge", 1.6), ply)
        end
    end

    -- un soleil de cette taille se voit de toute la carte : transmis a tous, pas seulement dans son PVS
    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

    function ENT:Etat(e)
        self:SetEtat(e)
        self:SetEtatT(CurTime())
    end

    local function Main(ply)
        local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        local p = b and ply:GetBonePosition(b)
        return p or (ply:EyePos() + UP * 20)
    end

    function ENT:Lancer()
        local ply = self.Lanceur
        local T = Tech()
        local cible = IsValid(ply) and ARK_RITA.CibleVisee(ply, Num(T, "portee", 4000), Num(T, "cone_visee", 26))
        self:SetCible(cible or NULL)
        if IsValid(ply) then
            local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * Num(T, "portee", 4000),
                filter = ply, mask = MASK_SOLID_BRUSHONLY })
            self.point = tr.HitPos
            if ARK_COMBO and ARK_COMBO.Play then ARK_COMBO.Play(ply, ARK_RITA.Geste("lancer")) end
            ply:EmitSound(ARK_RITA.SONS.lancer, 100, 100, 1)
        end
        local but = IsValid(cible) and cible:WorldSpaceCenter() or self.point or (self:GetPos() + UP * 100)
        self.dir = (but - self:GetPos()):GetNormalized()
        self.vitesse = Num(T, "vitesse", 950) * 0.45
        self.parcouru = 0
        self:Etat(VOL)
    end

    -- un plafond ou un etage entre le porteur et le dessus de l'astre : il n'y monte pas a travers
    function ENT:PeutMonter(ply)
        local tr = util.TraceHull({ start = ply:GetPos() + UP * 2, endpos = self:GetPos() + UP * (self:GetRayon() + 4),
            mins = ply:OBBMins(), maxs = ply:OBBMaxs(), filter = { ply, self }, mask = MASK_PLAYERSOLID_BRUSHONLY })
        return not tr.Hit
    end

    function ENT:Monter()
        local ply = self.Lanceur
        if not IsValid(ply) or not ply:Alive() then return self:Lancer() end
        self.Cavalier = ply
        self:SetCavalier(ply)
        self:Etat(MONTURE)
        ply:SetMoveType(MOVETYPE_FLY)
        ply:SetGravity(0.0001)
        ply:SetPos(self:GetPos() + UP * (self:GetRayon() + 4))
        ply:SetLocalVelocity(vector_origin)
        ply:SetNWEntity("ArkRita_Monture", self)
        ply:EmitSound(ARK_RITA.SONS.lancer, 90, 85, 0.8)
    end

    -- le cavalier en descend (lacher, fin, mort) : pas de degats de chute a l'atterrissage
    function ENT:Descendre()
        local ply = self.Cavalier
        self.Cavalier = nil
        self:SetCavalier(NULL)
        if not IsValid(ply) then return end
        ply:SetNWEntity("ArkRita_Monture", NULL)
        if ply:GetMoveType() == MOVETYPE_FLY then ply:SetMoveType(MOVETYPE_WALK) end
        ply:SetGravity(1)
        ply.ArkRita_SansChute = CurTime() + 6
        ply:SetLocalVelocity(UP * 180)
    end

    -- E en vol : le soleil part SOUS le cavalier (jamais vers le haut ni a l'horizontale)
    function ENT:Lacher()
        local ply = self.Cavalier
        local dir = IsValid(ply) and ply:GetAimVector() or Vector(0, 0, -1)
        if dir.z > -0.5 then
            local h = Vector(dir.x, dir.y, 0)
            if h:LengthSqr() < 0.01 then h = Vector(1, 0, 0) end
            h:Normalize()
            dir = h * 0.866 + UP * -0.5
        end
        self:SetPos(self:Centre())
        self:Descendre()
        self.dir = dir:GetNormalized()
        self.vitesse = Num(Tech(), "vitesse", 950) * 0.6
        self:SetCible(NULL)
        self:Etat(CHUTE)
        if IsValid(ply) then ply:EmitSound(ARK_RITA.SONS.lancer, 100, 90, 1) end
    end

    function ENT:Exploser(cible)
        if self.fini then return end
        self.fini = true
        local pos = self:Centre()
        if IsValid(self.Cavalier) then self:Descendre() end
        ARK_RITA.Exploser(pos, self:GetRayon(), self.Lanceur, cible)
        if IsValid(self.Lanceur) and self.Lanceur.ArkRita_Soleil == self then self.Lanceur.ArkRita_Soleil = nil end
        self:Remove()
    end

    local trH = { mins = Vector(-24, -24, -24), maxs = Vector(24, 24, 24), mask = MASK_SOLID_BRUSHONLY }

    function ENT:Think()
        local now = CurTime()
        local dt = engine.TickInterval()
        local ply = self.Lanceur
        local T = Tech()
        local Rmax = Num(T, "rayon_soleil", 240)
        local etat = self:GetEtat()
        local te = now - self:GetEtatT()
        if not IsValid(ply) and etat ~= VOL and etat ~= CHUTE then
            self:Exploser()
            return
        end
        if etat == CHARGE then
            local x = te / Num(T, "charge", 1.6)
            local R = 6 + (Rmax - 6) * Doux(x) ^ 1.4
            self:SetRayon(R)
            local haut = ply:GetPos() + UP * (Num(T, "hauteur", 280) + Rmax * 0.5)
            local doigt = Main(ply) + UP * (R + 6)
            self:SetPos(LerpVector(Doux(x), doigt, haut))
            if x >= 1 then self:Etat(ATTENTE) end
        elseif etat == ATTENTE then
            self:SetRayon(Rmax)
            local haut = ply:GetPos() + UP * (Num(T, "hauteur", 280) + Rmax * 0.5 + math.sin(now * 2) * 6)
            self:SetPos(LerpVector(math.min(1, dt * 6), self:GetPos(), haut))
            if not ply:Alive() then return self:Exploser() end
            if ply:KeyDown(IN_JUMP) and self:PeutMonter(ply) then self:Monter()
            elseif ply:KeyDown(IN_ATTACK) or te >= Num(T, "attente", 3) then self:Lancer() end
        elseif etat == VOL then
            local cible = self:GetCible()
            local but
            if IsValid(cible) and ARK_RITA.Vivant(cible) then but = cible:WorldSpaceCenter()
            else but = self.point or (self:GetPos() + self.dir * 100) end
            -- virage limite, acceleration jusqu'a la vitesse pleine
            local vers = (but - self:GetPos())
            local l = vers:Length()
            if l > 1 then
                vers:Mul(1 / l)
                local ang = math.acos(math.Clamp(self.dir:Dot(vers), -1, 1))
                local maxi = math.rad(Num(T, "virage", 160)) * dt
                if ang > 1e-4 then
                    local f = math.min(1, maxi / ang)
                    self.dir = (self.dir * (1 - f) + vers * f):GetNormalized()
                end
            end
            self.vitesse = math.min(Num(T, "vitesse", 950), self.vitesse + Num(T, "vitesse", 950) * 0.9 * dt)
            local pas = self.dir * self.vitesse * dt
            local avant = self:GetPos()
            local apres = avant + pas
            self.parcouru = (self.parcouru or 0) + pas:Length()
            local R = self:GetRayon()
            if IsValid(cible) and ARK_RITA.Vivant(cible) then
                -- inesquivable : il traverse tout ; il touche des qu'il recouvre sa cible
                self:SetPos(apres)
                if apres:Distance(but) <= R * 0.8 + 40 then return self:Exploser(cible) end
            else
                trH.start, trH.endpos = avant, apres
                local tr = util.TraceHull(trH)
                if tr.Hit then self:SetPos(tr.HitPos) return self:Exploser() end
                self:SetPos(apres)
                if apres:Distance(but) <= 40 then return self:Exploser() end
            end
            if self.parcouru > Num(T, "portee", 4000) * 1.6 or te > 12 then return self:Exploser() end
        elseif etat == MONTURE then
            if not IsValid(ply) or not ply:Alive() or ply:GetNWEntity("ArkRita_Monture") ~= self then
                return self:Exploser()
            end
            self:SetPos(ply:GetPos() - UP * (self:GetRayon() + 4))
            if te >= Num(T, "vol_duree", 12) then
                self.Cavalier:SetEyeAngles(Angle(89, ply:EyeAngles().y, 0))
                self:Lacher()
            end
        elseif etat == CHUTE then
            self.vitesse = self.vitesse + 1400 * dt
            local avant = self:GetPos()
            local apres = avant + self.dir * self.vitesse * dt
            trH.start, trH.endpos = avant, apres
            local tr = util.TraceHull(trH)
            local R = self:GetRayon()
            if tr.Hit then self:SetPos(tr.HitPos) return self:Exploser() end
            self:SetPos(apres)
            for _, e in ipairs(ents.FindInSphere(apres, R * 0.75)) do
                if IsValid(ply) and ARK_RITA.Affectable(ply, e) then return self:Exploser(e) end
            end
            if te > 6 then return self:Exploser() end
        end
        self:NextThink(now)
        return true
    end

    function ENT:OnRemove()
        if IsValid(self.Cavalier) then self:Descendre() end
        local ply = self.Lanceur
        if IsValid(ply) and ply.ArkRita_Soleil == self then ply.ArkRita_Soleil = nil end
        if self.son then self.son:Stop() end
    end

    -- l'atterrissage apres un lacher ne blesse pas
    hook.Add("GetFallDamage", "ArkRita_SansChute", function(ply)
        if (ply.ArkRita_SansChute or 0) > CurTime() then return 0 end
    end)
end

-- ── le pilotage (partage : predit chez le cavalier) ──────────────────────────────────────────────────────────
local trSol = { mask = MASK_SOLID_BRUSHONLY }
local resSol = {}
trSol.output = resSol
hook.Add("SetupMove", "ArkRita_Monture", function(ply, mv)
    local s = ply:GetNWEntity("ArkRita_Monture")
    if not IsValid(s) then return end
    local T = Tech()
    local v = Num(T, "vol_vitesse", 650)
    local ang = mv:GetMoveAngles()
    local f, r = ang:Forward(), ang:Right()
    local maxs = math.max(mv:GetMaxSpeed(), 1)
    local voulu = f * (mv:GetForwardSpeed() / maxs) + r * (mv:GetSideSpeed() / maxs)
    if mv:KeyDown(IN_JUMP) then voulu.z = voulu.z + 0.8 end
    if mv:KeyDown(IN_DUCK) then voulu.z = voulu.z - 0.8 end
    if voulu:LengthSqr() > 1 then voulu:Normalize() end
    voulu:Mul(v)
    if ARK_CC and ARK_CC.LanceurTenu and ARK_CC.LanceurTenu(ply) then voulu:Zero() end   -- 20/12 : un cavalier etourdi ne pilote plus
    -- garder le soleil au-dessus du sol (le cavalier est sur son sommet)
    local R = s:GetRayon()
    local o = mv:GetOrigin()
    trSol.start = o
    trSol.endpos = o - UP * (2 * R + 60)
    util.TraceLine(trSol)
    if resSol.Hit then
        local d = o.z - resSol.HitPos.z
        voulu.z = math.max(voulu.z, (2 * R + 60 - d) * 4)
    end
    local cur = mv:GetVelocity()
    local k = math.min(1, FrameTime() * 4)
    mv:SetVelocity(cur + (voulu - cur) * k)
end)

if CLIENT then
    local RS
    function ENT:Initialize()
        self.t0c = CurTime()
        self:SetRenderBounds(Vector(-2000, -2000, -2000), Vector(2000, 2000, 2000))
        local o = self:GetOwner()
        if IsValid(o) then o.ArkRita_SoleilCl = self end
    end

    local function Eclat(self)
        local e = self:GetEtat()
        if e == CHARGE then return 0.6 + 0.6 * math.Clamp((CurTime() - self:GetEtatT()) / 1.6, 0, 1) end
        return 1.15
    end

    function ENT:Draw()
        RS = RS or (ARK_RITA and ARK_RITA.Soleil)
        if not RS then return end
        RS.Corps(self:Centre(), self:GetRayon(), CurTime() - self:GetT0(), Eclat(self))
    end

    function ENT:DrawTranslucent()
        RS = RS or (ARK_RITA and ARK_RITA.Soleil)
        if not RS then return end
        local pos, R = self:Centre(), self:GetRayon()
        local e = Eclat(self)
        local t = CurTime() - self:GetT0()
        RS.Halo(pos, R, t, e, self:EntIndex() % 7)
        RS.Lumiere(self:EntIndex(), pos, R, e)
        RS.Ecran(pos, R, e)
        if self:GetEtat() == CHARGE and IsValid(self:GetOwner()) then
            RS.Rayon(self:GetOwner(), pos, R, t)
        end
    end

    function ENT:Think()
        RS = RS or (ARK_RITA and ARK_RITA.Soleil)
        if not RS then return end
        local pos, R = self:Centre(), self:GetRayon()
        local aspire = self:GetEtat() == CHARGE
        RS.Braises(pos, R, aspire and 40 or 12, FrameTime(), aspire)
        -- le grondement du soleil, attache a l'entite, plus fort quand il grossit
        if not self.son then
            self.son = CreateSound(self, "slayn/arkaia/arkaia_rita/soleil_boucle.wav")
            if self.son then self.son:SetSoundLevel(105) self.son:PlayEx(0.2, 100) end
        end
        if self.son then self.son:ChangeVolume(math.Clamp(0.35 + R / 300, 0.35, 1), 0.2) end
        self:SetRenderBounds(Vector(-R * 5, -R * 5, -R * 5), Vector(R * 5, R * 5, R * 5))
    end

    function ENT:OnRemove()
        if self.son then self.son:Stop() self.son = nil end
    end
end

