-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_pilon.lua
-- Doton (Arkaia) : bloc de roche du Pilon de granit (Onoki 2tkg, Anm 2tkgcmb12). Trajectoire fixe du jeu, ancree au monde au depart du cast. Rendu et eclairage : ceux des rochers du rang D.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bloc du Pilon de granit"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON

-- 27/11 V3 « le pilon te suit » : repere du bloc a l'image f. Depart : repere du lancement (motte) ; images 6 a 20 : glisse vers la
-- position au sol et la direction de visee actuelles du lanceur ; ensuite les suit ; fige a l'impact (NW ArkRefFige, pose par le serveur).
E.PILON_SUIT = { f0 = 6, f1 = 20 }
local function SolLanceur(ply)
    local p = ply:GetPos()
    local tr = util.TraceLine({ start = p + Vector(0, 0, 10), endpos = p - Vector(0, 0, 220), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return p
end
E.PilonSolLanceur = SolLanceur
function E.PilonRepere(ent, f, yawLive)
    local o0, y0 = ent:GetNWVector("ArkDotonOrigine", ent:GetPos()), ent:GetNWFloat("ArkDotonYaw", 0)
    if not ent:GetNWBool("ArkSuit", false) then return o0, y0 end
    if ent:GetNWBool("ArkRefFige", false) then return ent:GetNWVector("ArkRefPos", o0), ent:GetNWFloat("ArkRefYaw", y0) end
    local ply = ent:GetOwner()
    if not IsValid(ply) then return o0, y0 end
    local S_ = E.PILON_SUIT
    local k = math.Clamp((f - S_.f0) / (S_.f1 - S_.f0), 0, 1)
    k = k * k * (3 - 2 * k)
    local pl, yl = SolLanceur(ply), yawLive or ply:EyeAngles().y
    return LerpVector(k, o0, pl), y0 + math.NormalizeAngle(yl - y0) * k
end

if CLIENT then
    local function Pose(tab, f)
        local n = #tab
        if f <= 0 then local p = tab[1] return p[1], p[2], p[3] end
        if f >= n - 1 then local p = tab[n] return p[1], p[2], p[3] end
        local i = math.floor(f)
        local k = f - i
        local p0, p1 = tab[i + 1], tab[i + 2]
        return LerpVector(k, p0[1], p1[1]), LerpAngle(k, p0[2], p1[2]), LerpVector(k, p0[3], p1[3])
    end

    function ENT:Draw() end

    function ENT:Think()
        local t = CurTime()
        local d = E.PILON
        if not d then return end
        -- 06/12/2026 : IsValid et pas seulement nil : le modele client peut etre supprime sous l'entite (nettoyage,
        -- mise a jour complete) ; on le recree au lieu de dessiner un NULL (ark_doton_pilon.lua:102, SetNoDraw).
        if not IsValid(self.Corps) then
            local c = ClientsideModel(d.mdl, RENDERGROUP_OPAQUE)
            if not IsValid(c) then return end
            c:SetNoDraw(false)
            c:DrawShadow(true)
            c:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))
            c.ArkDotonYaw = self:GetNWFloat("ArkDotonYaw", 0)
            c.RenderOverride = E.DessinerRoche
            if E.RT and E.RT.Actif() then                -- 27/11 retouches discretes : normales + phong + remplissage, ombre douce au sol
                E.RT.Habiller(c)
                c.RenderOverride = E.RT.DessinerRoche
            end
            c.Matrice = Matrix()
            self.Corps = c
        end
        local c = self.Corps
        local f = (t - self:GetNWFloat("ArkDotonT0", t)) * 30
        local pos, ang, ls
        if self:GetNWBool("ArkMobile", false) then
            -- 27/11 MOBILE : montee depuis la motte, tenue au-dessus de la tete du lanceur (il le porte en marchant), chute sur le point vise
            local M = E.PILON_MOB or { montee = 0.55, tete = 128, chute = 0.43 }
            local e = t - self:GetNWFloat("ArkDotonT0", t)
            local ow = self:GetOwner()
            local tete = IsValid(ow) and (ow:GetPos() + Vector(0, 0, M.tete)) or self:GetPos()
            self.Tete = self.Tete and (self.Tete + (tete - self.Tete) * math.min(FrameTime() * 14, 1)) or tete      -- leger retard : il pese
            local tl = self:GetNWFloat("ArkTLache", 0)
            local yawb = c.ArkDotonYaw + 180
            ls = Vector(0.6, 0.6, 0.6)
            if self:GetNWBool("ArkFini", false) then
                c:SetNoDraw(true)
                pos, ang = self.Tete, Angle(0, yawb, 180)
            elseif tl > 0 and t >= tl then
                local u = math.Clamp((t - tl) / self:GetNWFloat("ArkTChute", 0.43), 0, 1)
                local a, b = self:GetNWVector("ArkPLache", self.Tete), self:GetNWVector("ArkCible", self.Tete)
                local k = u * u                                                   -- ecrase : accelere vers le sol
                pos = LerpVector(k, a, b) + Vector(0, 0, 60 * math.sin(math.pi * u) * (1 - u))
                pos.z = math.max(pos.z, b.z + 18)
                ang = Angle(-35 * u, yawb, 180)
                c:SetNoDraw(false)
            else
                local k = math.Clamp(e / M.montee, 0, 1)
                k = 1 - (1 - k) * (1 - k)
                local s0 = self:GetNWVector("ArkSortie", self.Tete) - Vector(0, 0, 40)
                pos = LerpVector(k, s0, self.Tete) + Vector(0, 0, (k >= 1) and (3 * math.sin(t * 3.1)) or 0)
                ang = Angle(4 * math.sin(t * 1.7), yawb + 25 * math.sin(e * 0.9), 180)
                c:SetNoDraw(false)
            end
        else
        c:SetNoDraw(f > d.derniere)
        local lp, la
        lp, la, ls = Pose(d.pose, f)
        -- 27/11 V3 : repere qui suit le lanceur (visee lissee) ; sans ArkSuit : repere du lancement, comme le C valide
        local ply = self:GetOwner()
        if self:GetNWBool("ArkSuit", false) and IsValid(ply) then
            local yv = ply:EyeAngles().y
            self.YawL = self.YawL and (self.YawL + math.NormalizeAngle(yv - self.YawL) * math.min(FrameTime() * 10, 1)) or yv
        end
        local ro, ry = E.PilonRepere(self, f, self.YawL)
        pos, ang = LocalToWorld(lp, la, ro, Angle(0, ry, 0))
        end
        c:SetPos(pos)
        c:SetAngles(ang)
        c.Matrice:SetScale(ls)
        c:EnableMatrix("RenderMultiply", c.Matrice)
        if c.RT then
            if c:GetNoDraw() then E.RT.Fin(c) else E.RT.Placer(c, pos, ang, ls) end
        end
        self:SetNextClientThink(t)
        return true
    end

    function ENT:OnRemove()
        if IsValid(self.Corps) and self.Corps.RT and E.RT then E.RT.Fin(self.Corps) end
        if IsValid(self.Corps) then self.Corps:Remove() end
    end
    return
end

-- o : { origine, yaw, lanceur, SurContact(ent, pos, cible) }
function E.Pilon(o)
    local e = ents.Create("ark_doton_pilon")
    if not IsValid(e) then return nil end
    e:SetPos(o.origine)
    e:SetAngles(Angle(0, o.yaw, 0))
    e:SetOwner(o.lanceur)
    e.Opts = o
    e:SetNWFloat("ArkDotonYaw", o.yaw)
    e:SetNWVector("ArkDotonOrigine", o.origine)
    e:SetNWFloat("ArkDotonT0", CurTime())
    if o.suit then e:SetNWBool("ArkSuit", true) end      -- 27/11 V3 : le bloc suit le lanceur
    if o.mobile then e:SetNWBool("ArkMobile", true) e:SetNWVector("ArkSortie", o.sortie or o.origine) end      -- 27/11 : C mobile
    e:Spawn()
    e:Activate()
    return e
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
    self.Touches = {}
    self.T0 = CurTime()
    self:NextThink(CurTime())
end

-- contact pendant la montee (HitAttach 1efc_dmy01_02, rayon 160 cm, images 0 a 40 du XML)
function ENT:Think()
    local o, d = self.Opts or {}, E.PILON
    local now = CurTime()
    if o.mobile then
        if IsValid(o.lanceur) then self:SetPos(o.lanceur:GetPos()) end       -- PVS : l'entite reste pres du lanceur
        self:NextThink(now)
        return true
    end
    local f = math.floor((now - self.T0) * 30)
    local lp = d and d.touche[f + 1]
    if lp and o.SurContact then
        local ro, ry = E.PilonRepere(self, f)
        local p = LocalToWorld(lp, angle_zero, ro, Angle(0, ry, 0))
        for _, e in ipairs(ents.FindInSphere(p, d.rayon_touche)) do
            -- Arkaia : le contact passe par les memes regles que la zone (allies, immunite, K.O., mondes separes, invocations).
            local ok
            if E.CibleValide then ok = E.CibleValide(o.lanceur, e)
            else ok = e ~= o.lanceur and IsValid(e) and (e:IsPlayer() and e:Alive() or e:IsNPC() or e:IsNextBot()) end
            if ok and not self.Touches[e] then
                self.Touches[e] = true
                pcall(o.SurContact, self, p, e)
            end
        end
    end
    self:NextThink(now)
    return true
end

