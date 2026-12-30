-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_doton_roche.lua
-- Doton (Arkaia) : rocher de Garde de pierre (Onoki 2tkg ; XML de skill 2tkgeff1_skl01_e_begin01..05 et
-- 2tkgeff1_skl01_e_blt01..05, donnees lues dans D:\ss_storm4\brut, voir D:\ss_doton\donnees\skill\xml).
--
-- Deux phases, comme dans le jeu :
--   LEVEE (phase 0) : Anm 2tkgeff1_skl_s0N_anm (16 a 20 images a 30 i/s) : le rocher sort du sol autour du lanceur (position / angles /
--     echelle 2 -> 3 de l'Anm, repere = point de depart h006, 80 cm devant le lanceur) ; HitAttach 1efc_dmy002/004/006/008/010 (rayon de
--     touche 40 cm) ; a la fin de la levee le projectile part du repere 1efc_dmy_ptc00N.
--   VOL (phase 1) : projectile ARROW 2tkgeff1_skl01_e_blt0N, Anm 2tkgeff1_skl00bN_anm (40 images = 1,33 s) = rocher qui tourne sur son axe
--     long (54 deg / image) a l'echelle x3 ; action 0 (8 images) : vitesse 45 cm/img, inductivite 0,25 (fraction de l'ecart angulaire
--     rattrapee par image), angle de vue 90, direction aleatoire 5 ; action 2 : vitesse 100 cm/img, gravite 0,8 cm/img^2, angle de vue 10,
--     inductivite 0,25 ; rayon de touche 40 cm (persos), rayon monde 25 cm ; fin de vie = fin de l'Anm (KILL, sans effet).
-- Le maillage (2 corps : toon + contour) est pose par des ClientsideModel a partir des poses PAR IMAGE des Anm d'origine
-- (lua/ark_doton/donnees/roches.lua, interpolees entre images), oriente sur la VITESSE (le PCF n'oriente pas les modeles dans GMod).
-- Eclairage : le cel-shading de Storm ne depend pas de la lumiere de la carte -> eclairage IMPOSE (render.SuppressEngineLighting +
-- ambiante + une directionnelle) ; la rampe lightwarp a palier est dans le VMT (rapport ombre / lumiere mesure au clip).
-- Anneaux d'air (PCF anneaux_air_pPP_cKK + trainee) : variantes de cap cuites dans le PCF (le PCF n'oriente pas les modeles), choisies ici
-- selon la vitesse ; AUCUN dessin Lua.
-- 27/11 DA « PIERRE + CHAKRA » (Toshi : Doton « trop simple ») : RENDU seulement (trajectoires, cadence, echelles, touches inchangees) :
-- si ark_doton_pierre_chakra = 1, le rocher est DESSINE par ark_doton/cl_pierre_chakra.lua (contour d'encre, aplats a paliers,
-- fissures ambre lumineuses, halo, ruban de chakra, sillage de volutes ocre, lumiere ambre). 0 = rendu valide du 06/11 (Dessiner).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Rocher de Doton"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local U = E.U or 0.576                            -- u par cm Storm (Onoki mesure 1,25 m -> joueur 72 u) ; defini par donnees/roches.lua (construire_roches.py)
E.U = U

-- Donnees d'origine du projectile (XML 2tkgeff1_skl01_e_blt0N, cm et images a 30 i/s ; convertis en u et u/s)
E.ROCHE = E.ROCHE or {
    v1 = 45 * 30 * U,              -- action 0 : Velocity 45 cm/img
    n1 = 8,                        -- FRAME_ELAPSED 8 -> action 2
    v2 = 100 * 30 * U,             -- action 2 : Velocity 100 cm/img
    gravite = 0.8 * 30 * 30 * U,   -- Gravity 0,8 cm/img^2
    guidage = 0.25,                -- Inductivity (par image a 30 i/s)
    cone1 = 90, cone2 = 10,        -- ViewingAngle (angle total)
    alea_dir = 5,                  -- RandomDirection 5 (degres : lecture non decodee, APPROXIMATION)
    alea_v1 = 10, alea_v2 = 8,     -- VelocityRandomize 10 / 8 (lu en pour cent de la vitesse : lecture non decodee, APPROXIMATION)
    rayon = 40 * U,                -- Hit radius 40 cm (persos)
    rayon_monde = 25 * U,          -- worldHitRadius 25 cm
    vie = 40 / 30,                 -- Anm de vol : 40 images
}

-- Eclairage impose (inconnues de scene ajustees sur le clip : roche claire sRGB (110,97,87), ombre (35,50,52), texture (123,98,76)) ;
-- ajuste au banc par l'etape calib_roche. dir = sens de propagation de la lumiere dans le repere du lanceur (avant, droite, haut).
E.ROCHE_RENDU = E.ROCHE_RENDU or {
    ambiante = Vector(0, 0, 0),
    directe = Vector(1.1, 1.1, 1.1),                -- neutre : texture du Doton de la reference (retour user 05/11). Avec la roche Storm : (0.670, 0.832, 1.163), calee sur le clip
    dir = Vector(-0.25, -0.6, -0.75),
}

if CLIENT then
    local R = E.ROCHE_RENDU
    local MATS = {}                                -- Matrix de mise a l'echelle reutilisee par corps

    local function Dessiner(self, flags)
        local yaw = self.ArkDotonYaw or 0
        local a = Angle(0, yaw, 0)
        local d = a:Forward() * R.dir.x + a:Right() * R.dir.y + Vector(0, 0, R.dir.z)
        d:Normalize()
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(R.ambiante.x, R.ambiante.y, R.ambiante.z)
        render.SetLocalModelLights({ { type = MATERIAL_LIGHT_DIRECTIONAL, color = R.directe, dir = d } })
        self:DrawModel(flags)
        render.SetLocalModelLights()
        render.SuppressEngineLighting(false)
    end

    E.DessinerRoche = Dessiner                    -- exposee pour l'etape de calibration du banc (calib_roche)

    -- pose interpolee entre deux images (30 i/s) : pos, angles, echelle
    local function Pose(tab, f)
        local n = #tab
        if f <= 0 then local p = tab[1] return p[1], p[2], p[3] end
        if f >= n - 1 then local p = tab[n] return p[1], p[2], p[3] end
        local i = math.floor(f)
        local k = f - i
        local p0, p1 = tab[i + 1], tab[i + 2]
        return LerpVector(k, p0[1], p1[1]), LerpAngle(k, p0[2], p1[2]), LerpVector(k, p0[3], p1[3])
    end

    -- variante de cap des anneaux d'air : lacet = KK x 15 deg (0 = vol vers +X), tangage PP in {0, 20, 40} nez vers le bas
    local function Variante(dir)
        local a = dir:Angle()
        local cap = math.Round((a.y % 360) / 15) % 24
        local p = a.p
        local pp = (p <= 10) and 0 or ((p <= 30) and 20 or 40)
        return string.format("arkaia_doton_garde_fx_anneaux_air_p%02d_c%02d", pp, cap)
    end

    function ENT:Draw() end

    -- VOL REJOUE COTE CLIENT. Le rocher est une entite dont la position est INTERPOLEE par le client (cl_interp, ~0,1 s derriere le
    -- serveur) alors que les effets, les sons et les degats partent a l'instant serveur : visuellement le rocher arrivait ~0,1 s
    -- (~170 u a 1 700 u/s) APRES son impact, et disparaissait avant de toucher (entite retiree a la touche). Le client rejoue donc le vol
    -- a partir des parametres de depart (NW : position, cap, facteurs aleatoires, cible) avec LA MEME LOI que ENT:Think serveur
    -- (vitesse 45 cm/img puis 100 cm/img, gravite, guidage 0,25) et l'affiche a l'instant du serveur ; l'entite ne sert que de
    -- minuteur et de verrou de fin (elle disparait a la touche).
    local PAS_SIM = 1 / 66

    local function GuiderClient(sim, dt, cone_total, cible)
        if not (IsValid(cible) and (not cible:IsPlayer() or cible:Alive())) then return end
        local voulu = cible:WorldSpaceCenter() - sim.pos
        voulu:Normalize()
        local dot = math.Clamp(sim.dir:Dot(voulu), -1, 1)
        if math.deg(math.acos(dot)) > cone_total * 0.5 then return end
        local fr = 1 - (1 - E.ROCHE.guidage) ^ (dt * 30)
        local d = sim.dir * (1 - fr) + voulu * fr
        d:Normalize()
        sim.dir = d
    end

    -- position et vitesse du projectile a l'instant 'now' (nil tant que les parametres de depart ne sont pas arrives)
    local function SimVol(self, now)
        local R = E.ROCHE
        local sim = self.Sim
        if not sim then
            local p0 = self:GetNWVector("ArkDotonPos0", vector_origin)
            local d0 = self:GetNWVector("ArkDotonDir0", vector_origin)
            if d0:LengthSqr() < 0.01 then return nil end
            sim = { pos = Vector(p0), dir = Vector(d0), gv = 0, t = self:GetNWFloat("ArkDotonTVol", now), v = d0 * R.v1,
                    rv1 = self:GetNWFloat("ArkDotonV1", 1), rv2 = self:GetNWFloat("ArkDotonV2", 1) }
            self.Sim = sim
        end
        local tvol = self:GetNWFloat("ArkDotonTVol", sim.t)
        local cible = self:GetNWEntity("ArkDotonCible")
        local n = 0
        while sim.t + PAS_SIM <= now and n < 400 do
            local dt = PAS_SIM
            sim.t = sim.t + dt
            n = n + 1
            local ph2 = (sim.t - tvol) * 30 >= R.n1
            GuiderClient(sim, dt, ph2 and R.cone2 or R.cone1, cible)
            local V = sim.dir * (ph2 and R.v2 * sim.rv2 or R.v1 * sim.rv1)
            if ph2 then
                sim.gv = sim.gv + R.gravite * dt
                V = V + Vector(0, 0, -sim.gv)
            end
            sim.pos = sim.pos + V * dt
            sim.v = V
        end
        local reste = math.max(now - sim.t, 0)
        return sim.pos + sim.v * reste, sim.v
    end

    function ENT:Creer()
        local k = self:GetNWInt("ArkDotonK", 0)
        if k == 0 then return false end
        local d = E.ROCHES and E.ROCHES[k]
        if not d then return false end
        self.K, self.D = k, d
        self.ArkDotonYaw = self:GetNWFloat("ArkDotonYaw", 0)
        local c = ClientsideModel(d.mdl, RENDERGROUP_OPAQUE)
        if not IsValid(c) then return false end
        c:SetNoDraw(false)
        c:DrawShadow(true)                         -- le clip montre l'ombre portee de chaque rocher au sol
        c:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))
        c.ArkDotonYaw = self.ArkDotonYaw
        c.RenderOverride = Dessiner
        c.Matrice = Matrix()
        if E.PC and E.PC.Actif() then                 -- 27/11 DA Pierre + chakra
            E.PC.Habiller(c, d.mdl, { yaw = self.ArkDotonYaw })
            c.RenderOverride = E.PC.DessinerRoche
        elseif E.RT and E.RT.Actif() then             -- 27/11 retouches discretes : normales + phong + remplissage, ombre douce au sol
            E.RT.Habiller(c)
            c.RenderOverride = E.RT.DessinerRoche
        end
        self.Corps = c
        return true
    end

    function ENT:Think()
        local t = CurTime()
        -- 18/12 : IsValid et pas seulement nil, comme le Pilon (06/12) : un modele client supprime sous l'entite est recree
        -- (avant : rocher invisible jusqu'a la fin).
        if not IsValid(self.Corps) then
            if not self:Creer() then return end
        end
        local c, d = self.Corps, self.D
        if not IsValid(c) then return end
        local phase = self:GetNWInt("ArkDotonPhase", 0)
        local pos, ang, ech
        if phase == 0 then
            -- levee : repere = point de depart (h006) + lacet du lanceur
            local f = math.Clamp((t - self:GetNWFloat("ArkDotonT0", t)) * 30, 0, d.levee.images)
            local lp, la, ls = Pose(d.levee.pose, f)
            pos, ang = LocalToWorld(lp, la, self:GetNWVector("ArkDotonOrigine", self:GetPos()), Angle(0, self.ArkDotonYaw, 0))
            ech = ls
        else
            -- vol : repere = le projectile (position rejouee cote client a l'instant du serveur, avant = vitesse)
            local f = math.Clamp((t - self:GetNWFloat("ArkDotonTVol", t)) * 30, 0, d.vol.images)
            local lp, la, ls = Pose(d.vol.pose, f)
            local ppos, vit = SimVol(self, t)
            if not ppos then
                ppos, vit = self:GetPos(), self:GetAngles():Forward()
            end
            pos, ang = LocalToWorld(lp, la, ppos, vit:Angle())
            ech = ls
            -- anneaux d'air + trainee (PCF) : CP0 suit le rocher, variante de cap choisie sur la vitesse
            local v = vit:GetNormalized()
            if v:LengthSqr() > 0.01 then
                local nom = Variante(v)
                if self.AnneauxNom ~= nom then
                    if self.Anneaux and self.Anneaux:IsValid() then self.Anneaux:StopEmission() end
                    local p = CreateParticleSystemNoEntity(nom, ppos, angle_zero)
                    if p and p:IsValid() then
                        p:SetControlPoint(1, Vector(1, 0, 0))
                        self.Anneaux, self.AnneauxNom = p, nom
                    end
                end
                -- TRAINEE (Trail 2tkgeff1_skl00bN_anm, PCF arkaia_doton_garde_fx_anneaux_air_trainee) : NON AFFICHEE. Decodee et convertie, mais
                -- rendue en jeu comme une corde brune opaque tres visible (banc du 05/11) alors que le clip n'en montre AUCUNE ; cause non
                -- trouvee (melange / alpha du billboard 1efc_trl05 non resolus) : listee MANQUANTE dans le rapport, pas remplacee.
            end
            if self.Anneaux and self.Anneaux:IsValid() then self.Anneaux:SetControlPoint(0, ppos) end
            if self.Trainee and self.Trainee:IsValid() then self.Trainee:SetControlPoint(0, ppos) end
        end
        c:SetPos(pos)
        c:SetAngles(ang)
        c.Matrice:SetScale(ech)
        c:EnableMatrix("RenderMultiply", c.Matrice)
        if c.PC then                                  -- 27/11 DA Pierre + chakra : coques, lueur, ruban, sillage
            E.PC.Placer(c, pos, ang, ech)
            local fl = (phase == 0) and math.Clamp((t - self:GetNWFloat("ArkDotonT0", t)) * 30 / math.max(d.levee.images, 1), 0, 1) or 1
            E.PC.EtatRoche(c, phase, fl, pos, 26 * ech.x)
        elseif c.RT then
            E.RT.Placer(c, pos, ang, ech)
        end
        self:SetNextClientThink(t)
        return true
    end

    function ENT:OnRemove()
        if IsValid(self.Corps) and self.Corps.PC and E.PC then E.PC.FinRoche(self.Corps) end
        if IsValid(self.Corps) and self.Corps.RT and E.RT then E.RT.Fin(self.Corps) end
        if IsValid(self.Corps) then self.Corps:Remove() end
        for _, p in ipairs({ self.Anneaux, self.Trainee }) do
            if p and p:IsValid() then p:StopEmission() end        -- les anneaux deja emis finissent leur vie (0,33 s)
        end
    end
    return
end

-- ============================================================= serveur
-- o : { k, origine (point de depart h006, au sol), yaw, lanceur, cible (ou nil), verrou, cone (demi-angle de prise de cible, deg),
--       SurLancer(ent, pos, dir), SurHassya(ent, pos, dir) (rocher 5), SurImpact(ent, pos, normale, cible, phase) }
function E.Roche(o)
    local e = ents.Create("ark_doton_roche")
    if not IsValid(e) then return nil end
    e:SetPos(o.origine)
    e:SetAngles(Angle(0, o.yaw, 0))
    e:SetOwner(o.lanceur)
    e.Opts = o
    e:SetNWInt("ArkDotonK", o.k)
    e:SetNWFloat("ArkDotonYaw", o.yaw)
    e:SetNWVector("ArkDotonOrigine", o.origine)
    e:SetNWFloat("ArkDotonT0", CurTime())
    e:SetNWInt("ArkDotonPhase", 0)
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
    local o = self.Opts or {}
    self.Phase = 0
    self.D = E.ROCHES and E.ROCHES[o.k or 1]
    self.FinLevee = CurTime() + ((self.D and self.D.levee.images or 16) / 30)
    self.Touches = {}
    self:NextThink(CurTime())
end

local function LocalMonde(v, yaw)
    return (LocalToWorld(v, angle_zero, vector_origin, Angle(0, yaw, 0)))
end

-- direction de prise de cible : rattrape l'ecart vers la cible a raison de 'guidage' par image si elle est dans le cone
function ENT:Guider(dt, cone_total)
    local o = self.Opts
    local cible = o.cible
    if not (IsValid(cible) and (not cible:IsPlayer() or cible:Alive())) then return end
    local voulu = cible:WorldSpaceCenter() - self:GetPos()
    voulu:Normalize()
    local dot = math.Clamp(self.Dir:Dot(voulu), -1, 1)
    if math.deg(math.acos(dot)) > cone_total * 0.5 then return end
    local fr = 1 - (1 - E.ROCHE.guidage) ^ (dt * 30)
    local d = self.Dir * (1 - fr) + voulu * fr
    d:Normalize()
    self.Dir = d
end

function ENT:Lancer()
    local o = self.Opts
    local d = self.D
    self.Phase = 1
    self.TVol0 = CurTime()
    self.Dernier = CurTime()
    local pos = LocalToWorld(d.levee.lancer_pos[#d.levee.lancer_pos], angle_zero, o.origine, Angle(0, o.yaw, 0))
    local dir = LocalMonde(d.levee.lancer_dir, o.yaw)
    dir:Normalize()
    -- RandomDirection 5 : ecart aleatoire dans un cone de 5 deg (APPROXIMATION)
    local a = dir:Angle()
    a:RotateAroundAxis(a:Up(), math.Rand(-E.ROCHE.alea_dir, E.ROCHE.alea_dir))
    a:RotateAroundAxis(a:Right(), math.Rand(-E.ROCHE.alea_dir, E.ROCHE.alea_dir))
    self.Dir = a:Forward()
    self.RandV1 = 1 + math.Rand(-E.ROCHE.alea_v1, E.ROCHE.alea_v1) / 100
    self.RandV2 = 1 + math.Rand(-E.ROCHE.alea_v2, E.ROCHE.alea_v2) / 100
    self.GV = 0                                               -- vitesse verticale accumulee par la gravite (action 2)
    self.Precedente = pos
    self.Hassya = false
    self:SetPos(pos)
    self:SetAngles(self.Dir:Angle())
    -- parametres de depart du vol, rejoue cote client a l'instant serveur (voir SimVol) : position, cap, facteurs aleatoires, cible
    self:SetNWVector("ArkDotonPos0", pos)
    self:SetNWVector("ArkDotonDir0", self.Dir)
    self:SetNWFloat("ArkDotonV1", self.RandV1)
    self:SetNWFloat("ArkDotonV2", self.RandV2)
    self:SetNWEntity("ArkDotonCible", IsValid(o.cible) and o.cible or NULL)
    self:SetNWFloat("ArkDotonTVol", CurTime())
    self:SetNWInt("ArkDotonPhase", 1)
    if o.SurLancer then pcall(o.SurLancer, self, pos, self.Dir) end
end

function ENT:Exploser(pos, normale, cible, phase)
    if self.Fini then return end
    self.Fini = true
    local o = self.Opts or {}
    if o.SurImpact then
        local ok, err = pcall(o.SurImpact, self, pos, normale, cible, phase)
        if not ok then ErrorNoHalt("[ArkDoton] roche : " .. tostring(err) .. "\n") end
    end
    SafeRemoveEntityDelayed(self, 0.02)
end

-- 06/12 (dechets serveur) : les deux traces du vol avec des tables, des filtres et des sorties du module (deux sorties
-- distinctes : `tr = trm` les compare). Le filtre des cibles lit le rocher et son lanceur poses juste avant sa trace ;
-- les resultats ne sont lus que dans le meme Think (HitPos, HitNormal : Vector neufs a chaque trace).
local RF_SELF, RF_LAN
local function FiltreCibles(e)
    if e == RF_SELF or e == RF_LAN then return false end
    -- Arkaia : un rocher traverse ce que les regles du serveur ne laissent pas viser (allies, immunite, K.O.).
    if E.CibleValide and not e:IsWorld() then return E.CibleValide(RF_LAN, e) and true or false end
    if e:IsPlayer() then return e:Alive() end
    return e:IsWorld() or e:IsNPC() or e:IsNextBot()
end
local function FiltreMonde(e) return e:IsWorld() end
local TRC_OUT, TRM_OUT = {}, {}
local TRC = { mins = Vector(), maxs = Vector(), filter = FiltreCibles, mask = MASK_SHOT_HULL, ignoreworld = true, output = TRC_OUT }
local TRM = { mins = Vector(), maxs = Vector(), filter = FiltreMonde, mask = MASK_SOLID, output = TRM_OUT }

function ENT:Think()
    if self.Fini then return end
    local o = self.Opts or {}
    local now = CurTime()
    local R = E.ROCHE
    if self.Phase == 0 then
        -- levee : touche d'un perso par le HitAttach (une fois), le rocher part quand meme a la fin de l'Anm (action 1 du XML)
        if o.SurTouchePendantLevee and self.D then
            local f = math.Clamp(math.floor((now - self:GetNWFloat("ArkDotonT0", now)) * 30), 0, self.D.levee.images)
            local lp = self.D.levee.touche[f + 1]
            if lp then
                local p = LocalToWorld(lp, angle_zero, o.origine, Angle(0, o.yaw, 0))
                for _, e in ipairs(ents.FindInSphere(p, R.rayon)) do
                    -- Arkaia : le contact passe par les memes regles que la zone (allies, immunite, K.O., mondes separes, invocations).
                    local ok
                    if E.CibleValide then ok = E.CibleValide(o.lanceur, e)
                    else ok = e ~= o.lanceur and IsValid(e) and (e:IsPlayer() and e:Alive() or e:IsNPC() or e:IsNextBot()) end
                    if ok and not self.Touches[e] then
                        self.Touches[e] = true
                        pcall(o.SurTouchePendantLevee, self, p, e)
                    end
                end
            end
        end
        if now >= self.FinLevee then self:Lancer() end
        self:NextThink(now)
        return true
    end
    -- vol
    local dt = math.Clamp(now - self.Dernier, 0, 0.1)
    self.Dernier = now
    local age = now - self.TVol0
    local frame = age * 30
    local ph2 = frame >= R.n1
    if ph2 and not self.Hassya then
        self.Hassya = true
        if o.SurHassya then pcall(o.SurHassya, self, self:GetPos(), self.Dir) end
    end
    self:Guider(dt, ph2 and R.cone2 or R.cone1)
    local vit = (ph2 and R.v2 * self.RandV2 or R.v1 * self.RandV1)
    local V = self.Dir * vit
    if ph2 then
        self.GV = self.GV + R.gravite * dt
        V = V + Vector(0, 0, -self.GV)
    end
    local pos = self:GetPos() + V * dt
    local rr = R.rayon
    RF_SELF, RF_LAN = self, o.lanceur
    TRC.start, TRC.endpos = self.Precedente, pos
    TRC.mins:SetUnpacked(-rr, -rr, -rr)
    TRC.maxs:SetUnpacked(rr, rr, rr)
    util.TraceHull(TRC)
    RF_SELF, RF_LAN = nil, nil
    local tr = TRC_OUT
    local rm = R.rayon_monde
    TRM.start, TRM.endpos = self.Precedente, pos
    TRM.mins:SetUnpacked(-rm, -rm, -rm)
    TRM.maxs:SetUnpacked(rm, rm, rm)
    util.TraceHull(TRM)
    local trm = TRM_OUT
    if trm.Hit and (not tr.Hit or trm.Fraction < tr.Fraction) then tr = trm end
    if tr.Hit then
        local c = IsValid(tr.Entity) and not tr.Entity:IsWorld() and tr.Entity or nil
        self:SetPos(tr.HitPos)
        self:Exploser(tr.HitPos, tr.HitNormal, c, ph2 and 2 or 0)
        return
    end
    self.Precedente = pos
    self:SetPos(pos)
    self:SetAngles(V:Angle())                       -- avant = vitesse (arc de la gravite compris)
    if age >= R.vie then                             -- fin de l'Anm de vol : KILL sans effet
        self.Fini = true
        if o.SurFin then pcall(o.SurFin, self, pos) end
        self:Remove()
        return
    end
    self:NextThink(now)
    return true
end

