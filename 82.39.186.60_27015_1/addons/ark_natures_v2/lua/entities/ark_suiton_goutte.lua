-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_goutte.lua
-- Suiton (Arkaia) : goutte d'eau de la Bruine d'eau (rang D) = tir du jeu (Mei 2mkg, Water Style: Showers).
-- Copie du projectile : XML 2mkgcmr_e_blt00 / 2mkgcmr_e_blt01 (D:\ss_suiton\_travail\bruine\storm\x_2mkg.txt) :
--   ARROW, Velocity 80 cm/img (= 1 196 u/s a 30 i/s et 0,4985 u/cm), Gravity 5,8 cm/img2 (= 2 602 u/s2), Inductivity 0,4 (blt00 seul,
--   fraction de l'ecart angulaire rattrapee par image, meme lecture que la Coupe), ViewingAngle 95 (angle total du cone de guidage),
--   rayon de touche 10 cm, worldHitRadius 1 cm, fin a 50 images (FRAME_ELAPSED 50, KILL sans effet).
-- Construit sur D:\ss_suiton\addon\ark_suiton_local\lua\entities\ark_suiton_lame.lua (lu, non modifie) : meme methode (le client rejoue
-- le vol avec la meme loi, depart / vitesse initiale / cible en NW, et pose seulement CP0 + orientation du PCF en boucle
-- arkaia_storm_suiton_bruine_goutte ; aucun dessin Lua). Ajout : la gravite.
-- APPROXIMATION : touche d'un perso = distance goutte -> segment vertical du corps (16 a 56 u au-dessus des pieds) < 5 u + 16 u
-- (rayon du jeu + demi-largeur d'un joueur GMod).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Goutte d'eau (Suiton)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ARK_SUITON = ARK_SUITON or {}
local E = ARK_SUITON
local U = 0.4985                                  -- u par cm Storm (effets_storm.py, l. 130)
E.GOUTTE = E.GOUTTE or {
    vitesse = 80 * 30 * U,                        -- 1 196 u/s (Velocity 80)
    gravite = 5.8 * 30 * 30 * U,                  -- 2 602 u/s2 (Gravity 5,8 cm/img2)
    guidage = 0.4,                                -- Inductivity (blt00)
    cone = 95,                                    -- ViewingAngle (angle total)
    rayon = 10 * U + 16,                          -- 21 u : Hit radius 10 cm + demi-largeur du corps (APPROXIMATION)
    rayon_monde = 1 * U,                          -- 0,5 u (worldHitRadius 1 cm)
    vie = 50 / 30,                                -- 50 images
    systeme = "arkaia_storm_suiton_bruine_goutte",
    systeme_fx = "arkaia_storm_suiton_bruine_goutte_fx",     -- bd4 : trainee + gouttelettes (systeme a part du corps)
}
E.GOUTTE.systeme_fx = E.GOUTTE.systeme_fx or "arkaia_storm_suiton_bruine_goutte_fx"

local PAS = 1 / 66

-- bd5 : assure = guidage SANS le cone de 95 deg (chaque jet finit sur son adversaire, demande de l'user ; ADAPTATION)
local function Guider(vel, pos, cible, dt, assure)
    if not (IsValid(cible) and (not cible:IsPlayer() or cible:Alive())) then return vel end
    local v = vel:Length()
    if v < 1 then return vel end
    local dir = vel / v
    local voulu = cible:WorldSpaceCenter() - pos
    voulu:Normalize()
    local dot = math.Clamp(dir:Dot(voulu), -1, 1)
    if not assure and math.deg(math.acos(dot)) > E.GOUTTE.cone * 0.5 then return vel end
    local fr = 1 - (1 - E.GOUTTE.guidage) ^ (dt * 30)
    local d = dir * (1 - fr) + voulu * fr
    d:Normalize()
    return d * v
end

-- un pas de la loi de vol (serveur et client) : gravite puis guidage
local function Pas(pos, vel, cible, guide, dt, assure)
    vel = Vector(vel.x, vel.y, vel.z - E.GOUTTE.gravite * dt)
    if guide then vel = Guider(vel, pos, cible, dt, assure) end
    return pos + vel * dt, vel
end

local function DistanceCorps(e, p)
    local b = e:GetPos()
    return p:Distance(Vector(b.x, b.y, math.Clamp(p.z, b.z + 16, b.z + 56)))
end

if CLIENT then
    function ENT:Draw() end

    local function Sim(self, now)
        local s = self.Sim
        if not s then
            local v0 = self:GetNWVector("ArkSuitonVel0", vector_origin)
            if v0:LengthSqr() < 1 then return nil end
            s = { pos = Vector(self:GetNWVector("ArkSuitonPos0", self:GetPos())), vel = Vector(v0), t = self:GetNWFloat("ArkSuitonT0", now) }
            self.Sim = s
        end
        local cible = self:GetNWEntity("ArkSuitonCible")
        local guide = self:GetNWBool("ArkSuitonGuide", false)
        local assure = self:GetNWBool("ArkSuitonAssure", false)
        local n = 0
        while s.t + PAS <= now and n < 400 do
            s.t = s.t + PAS
            n = n + 1
            s.pos, s.vel = Pas(s.pos, s.vel, cible, guide, PAS, assure)
        end
        local dir = s.vel:GetNormalized()
        return s.pos + s.vel * math.max(now - s.t, 0), dir
    end

    local RATTRAPAGE = 0.12
    -- 09/12 (FPS chez les SPECTATEURS : entite envoyee a tous les joueurs de la map) : projectile loin selon la regle unique
    -- ARK_NV2_VUE.EstLoin (plus de 3 000 u de la vue principale ET du joueur local, sphere de 1 000 u entierement hors du cone
    -- prudent de la vue). Coupe-circuit ark_nv2_ent_loin (sh_ark_suiton) ; sans EstLoin : jamais loin (comme avant).
    -- Reflet de l'eau : EstLoin ne voit que la vue principale, or une eau qui reflete les entites montre aussi ce qui est derriere
    -- le joueur. Crochet unique (meme nom dans la goutte et la pousse) : heure de la derniere passe de reflet rendue ; moins
    -- d'1 s -> jamais loin.
    hook.Add("PreDrawTranslucentRenderables", "ArkSuitonEntLoinReflet", function()
        local rt = render.GetRenderTarget()
        if rt and string.lower(rt:GetName() or "") == "_rt_waterreflection" then E.RefletEauT = RealTime() end
    end)
    -- Traînee (pilote : vie x vitesse < marge de 1 000 u de la sphere prudente). Systeme _fx (arkaia_storm_suiton_bruine/prison.pcf,
    -- lus le 09/12) : particules de 0,42 s au plus a 115 u de leur point d'emission (gouttes : 70 u/s locaux + gravite 620 + rayon),
    -- 0,433 s a 13 u (gouttelettes) ; brume 0,38 s / 49 u, trainee 0,15 s / 9 u. Sortie seulement si tout point d'emission des
    -- 0,42 s (0,433 s) d'images passees est a moins de 885 u (987 u) de la goutte : la traînee qui manque reste dans sa sphere
    -- de 1 000 u. Chemin <= s (|v| + g (s / 2 + PAS)), s = temps de SIMULATION couvert par la fenetre (le rattrapage du debut
    -- avance plus vite que l'horloge ; rien avant la 1re image TVu) ; le guidage garde la norme, seule la gravite la change.
    local function TraineeTient(tvu, now, retard, g, v)
        local r = retard
        local tn = now - r * (1 - math.Clamp((now - tvu) / RATTRAPAGE, 0, 1))
        for i = 1, 2 do
            local a = math.max(now - (i == 1 and 0.42 or 0.433), tvu)
            local s = tn - (a - r * (1 - math.Clamp((a - tvu) / RATTRAPAGE, 0, 1)))
            if s * (v + g * (0.5 * s + PAS)) >= (i == 1 and 885 or 987) then return false end
        end
        return true
    end
    local CV_ENT_LOIN
    local function EntLoin(p)
        local V = ARK_NV2_VUE
        if not (V and V.EstLoin) then return false end
        CV_ENT_LOIN = CV_ENT_LOIN or GetConVar("ark_nv2_ent_loin")
        if not (CV_ENT_LOIN and CV_ENT_LOIN:GetBool()) then return false end
        if RealTime() - (E.RefletEauT or -10) <= 1 then return false end
        return V.EstLoin(p.x, p.y, p.z) == true
    end
    function ENT:Think()
        local now = CurTime()
        if self.Fini then return end
        local t0 = self:GetNWFloat("ArkSuitonT0", -1)
        local v0 = self:GetNWVector("ArkSuitonVel0", vector_origin)
        if t0 < 0 or v0:LengthSqr() < 1 then self:SetNextClientThink(now) return true end
        self.TVu = self.TVu or now
        local retard = math.max(self.TVu - t0, 0)
        local f = math.Clamp((now - self.TVu) / RATTRAPAGE, 0, 1)
        local tsim = now - retard * (1 - f)
        local pos, dir = Sim(self, tsim)
        if pos then
            local cible = self:GetNWEntity("ArkSuitonCible")
            local prec = self.PosPrec or pos
            self.PosPrec = pos
            local tr = util.TraceLine({ start = prec, endpos = pos, mask = MASK_SOLID_BRUSHONLY })
            if (IsValid(cible) and DistanceCorps(cible, pos) <= E.GOUTTE.rayon) or tr.Hit or tsim - t0 >= E.GOUTTE.vie then
                -- la goutte reste au point de contact jusqu'a la touche du serveur (retrait de l'entite), 0,1 s au plus
                self.Fini = true
                for _, p_ in ipairs({ self.P, self.PFx }) do
                    if p_ and p_:IsValid() then
                        p_:SetControlPoint(0, tr.Hit and tr.HitPos or pos)
                        timer.Simple(0.1, function() if p_:IsValid() then p_:StopEmissionAndDestroyImmediately() end end)
                    end
                end
                return
            end
            -- bd4 (user : les boules « spawnent pas de la bonne orientation ») : le CORPS (systeme _goutte) nait en repere neutre
            -- (condition de « Normal Lock », voir plus bas) mais CACHE 2 images sous la goutte (CP0 a -4000 u) ; il n'est pose a la
            -- goutte qu'avec son orientation de vol -> orientation juste des sa 1re image visible. Trainee + gouttelettes (systeme
            -- _goutte_fx) visibles tout de suite.
            -- 09/12 (FPS spectateurs) : tant qu'aucun systeme n'est cree et que la goutte est loin, ses deux PCF (en boucle, poses a
            -- chaque image) ne sont pas crees ; le vol, la trace et la fin ci-dessus tournent comme avant (meme etat). Crees des
            -- qu'elle n'est plus loin, a sa vraie position ; jamais de sortie une fois un systeme cree (aucun PCF fige).
            if not self.CreeFx and not self.Cree
                and TraineeTient(self.TVu, now, retard, E.GOUTTE.gravite or 0, self.Sim.vel:Length())
                and EntLoin(pos) then
                self:SetNextClientThink(now)
                return true
            end
            if not self.CreeFx then
                self.CreeFx = true
                local pf = CreateParticleSystemNoEntity(E.GOUTTE.systeme_fx, pos, angle_zero)
                if pf and pf:IsValid() then
                    pf:SetControlPoint(1, Vector(self:GetNWFloat("ArkSuitonEch", 1), 0, 0))
                    if E.SuiviCamera then E.SuiviCamera(pf) end
                    self.PFx = pf
                end
            end
            if self.PFx and self.PFx:IsValid() then
                self.PFx:SetControlPoint(0, pos)
                local a = dir:Angle()
                self.PFx:SetControlPointOrientation(0, -a:Right(), a:Forward(), a:Up())
            end
            if not (self.P and self.P:IsValid()) and not self.Cree then
                self.Cree = true
                -- bd2 (user : « les gouttes ne sont pas bien orientees ») : « Normal Align to CP » prend l'avant de CP0 A LA NAISSANCE
                -- et « Normal Lock to Control Point » le tourne ENCORE par l'orientation courante = double rotation (bd1 : gouttes
                -- figees dans l'angle du tir, de travers au sommet). Systeme cree en repere NEUTRE (normale = X du monde) ; orientation
                -- de vol posee seulement a partir de la 2e image -> normale = direction de vol a chaque image.
                -- bd2b/bd2c : repere neutre a la naissance (normale initiale = X du monde), puis orientation de vol a chaque image.
                -- Diagnostic (banc 20261120_075846_e1, 3 facons d'ecrire l'orientation) : mode 0 RETENU =
                -- SetControlPointOrientation(gauche, AVANT, haut) : la colonne lue comme « avant » par Normal Lock est le 2e argument
                -- (explique bd1 : gouttes figees de travers, et bd2 : gouttes en travers) ; mode 1 (Forward/Right/UpVector) marche aussi ;
                -- mode 2 = ancienne ecriture (avant, droite, haut), gouttes en travers (temoin).
                local mode = self:GetNWInt("ArkSuitonOrient", 0)
                self.Mode = mode
                local p = CreateParticleSystemNoEntity(E.GOUTTE.systeme, pos - Vector(0, 0, 4000), angle_zero)
                if p and p:IsValid() then
                    p:SetControlPoint(1, Vector(self:GetNWFloat("ArkSuitonEch", 1), 0, 0))
                    if E.SuiviCamera then E.SuiviCamera(p) end
                    self.P = p
                    self.ImageNaissance = FrameNumber()
                end
            end
            if self.P and self.P:IsValid() then
                local visible = FrameNumber() >= (self.ImageNaissance or 0) + 2
                self.P:SetControlPoint(0, visible and pos or (pos - Vector(0, 0, 4000)))
                if visible then
                    local a = dir:Angle()
                    if self.Mode == 0 then
                        self.P:SetControlPointOrientation(0, -a:Right(), a:Forward(), a:Up())
                    elseif self.Mode == 1 then
                        self.P:SetControlPointForwardVector(0, a:Forward())
                        self.P:SetControlPointRightVector(0, a:Right())
                        self.P:SetControlPointUpVector(0, a:Up())
                    else
                        self.P:SetControlPointOrientation(0, a:Forward(), a:Right(), a:Up())
                    end
                end
            end
        end
        self:SetNextClientThink(now)
        return true
    end

    function ENT:OnRemove()
        -- systemes en boucle (vie 3600 s) : detruits a la touche, comme le KILL du jeu
        if self.P and self.P:IsValid() then self.P:StopEmissionAndDestroyImmediately() end
        if self.PFx and self.PFx:IsValid() then self.PFx:StopEmissionAndDestroyImmediately() end
    end
    return
end

-- ============================================================= serveur
-- o : { depart, vel (Vector, vitesse initiale u/s), lanceur, cible (ou nil), guide (bool), ech,
--       SurImpact(ent, pos, dir, victime, sol), SurFin(ent, pos) }
function E.Goutte(o)
    local e = ents.Create("ark_suiton_goutte")
    if not IsValid(e) then return nil end
    e:SetPos(o.depart)
    e:SetAngles(o.vel:Angle())
    e:SetOwner(o.lanceur)
    e.Opts = o
    e:SetNWVector("ArkSuitonPos0", o.depart)
    e:SetNWVector("ArkSuitonVel0", o.vel)
    e:SetNWEntity("ArkSuitonCible", IsValid(o.cible) and o.cible or NULL)
    e:SetNWBool("ArkSuitonGuide", o.guide and true or false)
    e:SetNWBool("ArkSuitonAssure", o.assure and true or false)
    e:SetNWFloat("ArkSuitonT0", CurTime())
    e:SetNWFloat("ArkSuitonEch", o.ech or 1)
    e:SetNWInt("ArkSuitonOrient", o.orient or 0)
    e:Spawn()
    e:Activate()
    return e
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    local o = self.Opts or {}
    self.Vel = Vector(o.vel or self:GetForward() * E.GOUTTE.vitesse)
    self.Pos = Vector(o.depart or self:GetPos())
    self.T = CurTime()
    self.T0 = CurTime()
    self:NextThink(CurTime())
end

function ENT:Toucher(pos, victime, sol)
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    if o.SurImpact then
        local ok, err = pcall(o.SurImpact, self, pos, self.Vel:GetNormalized(), victime, sol)
        if not ok then ErrorNoHalt("[ArkSuiton] goutte : " .. tostring(err) .. "\n") end
    end
    SafeRemoveEntityDelayed(self, 0)
end

-- 06/12 (dechets serveur) : trace du monde avec une table, un filtre et une sortie du module ; le resultat n'est lu que
-- dans le meme sous-pas (HitPos reste un Vector neuf a chaque trace).
local function FiltreMonde(e) return e:IsWorld() end
local TRH_OUT = {}
local TRH = { mins = Vector(), maxs = Vector(), filter = FiltreMonde, mask = MASK_SOLID_BRUSHONLY, output = TRH_OUT }

function ENT:Think()
    if self.Fini then return end
    local o = self.Opts or {}
    local now = CurTime()
    local B = E.GOUTTE
    while self.T + PAS <= now and not self.Fini do
        self.T = self.T + PAS
        local avant = self.Pos
        local apres, vel = Pas(avant, self.Vel, o.cible, o.guide, PAS, o.assure)
        self.Vel = vel
        local rm = B.rayon_monde
        TRH.start, TRH.endpos = avant, apres
        TRH.mins:SetUnpacked(-rm, -rm, -rm)
        TRH.maxs:SetUnpacked(rm, rm, rm)
        util.TraceHull(TRH)
        local tr = TRH_OUT
        -- 1er joueur touche (le lanceur exclu) : le jeu touche le premier perso sur la trajectoire
        local victime, fv = nil, 2
        for _, c in ipairs(ents.FindInSphere(apres, 120)) do
            -- Arkaia : au contact aussi, les regles du serveur (allies, immunite, mondes separes, invocations) via le socle.
            local ok
            if E.CibleValide then ok = c ~= o.lanceur and E.CibleValide(o.lanceur, c)
            else ok = c ~= o.lanceur and IsValid(c) and ((c:IsPlayer() and c:Alive()) or ((c:IsNPC() or c:IsNextBot()) and c:Health() > 0)) end
            if ok then
                for k = 0, 4 do
                    local f = k / 4
                    if f < fv and DistanceCorps(c, LerpVector(f, avant, apres)) <= B.rayon then victime, fv = c, f break end
                end
            end
        end
        if victime and (not tr.Hit or fv <= tr.Fraction) then
            local p = LerpVector(fv, avant, apres)
            self:SetPos(p)
            self:Toucher(p, victime, false)
            return
        end
        if tr.Hit then
            self:SetPos(tr.HitPos)
            self:Toucher(tr.HitPos, nil, tr.HitNormal.z >= 0.7)
            return
        end
        self.Pos = apres
        if self.T - self.T0 >= B.vie then
            self.Fini = true
            if o.SurFin then pcall(o.SurFin, self, apres) end
            SafeRemoveEntityDelayed(self, 0)
            return
        end
    end
    self:SetPos(self.Pos)
    self:SetAngles(self.Vel:Angle())
    self:NextThink(now)
    return true
end

