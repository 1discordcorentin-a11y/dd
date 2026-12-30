-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_katon_hiden.lua
-- Katon (Arkaia) : dragon de feu du HIDEN = Katon_11 de la reference tel que porte dans ark_natures (voir lua\autorun\sh_ark_katon_hiden.lua).
-- Une entite par lancer, posee au point vise (tPos). SERVEUR = mecanique d'origine :
--   5,6 s : impact : 100 degats + brulure (3 s, 5 / s) dans 4 400 cm ; secousses (lanceur 10, 15 000 cm : 10) ;
--   phase 1 (5,6 -> 8,6 s) : 5 degats + brulure toutes les 0,2 s dans 4 400 cm ; secousses (lanceur 5, 8 000 cm : 2) ;
--   phase 2 (8,6 -> 13,6 s) : 5 degats + brulure toutes les 0,2 s dans 4 400 cm ;
--   sons (apparition 0 s, envol 2 s, apparition 4,1 s, impact 5,6 s, zone de feu 6,6 s).
-- CLIENT = memes systemes et meme dragon, MATIERE en DA Katon Storm (arkaia_khda_* ; arkaia_khav_* = origine, banc seulement) :
--   portail (tCharPos, 0 s, 3 s), dragon D28 peau Katon (attackloop) : sortie du sol 0 -> 0,5 s, tasse 2 -> 2,3 s, montee 2,3 -> 4,3 s
--   (InterpEaseInOut exp 2), pique de +16 000 cm 4,1 -> 5,6 s ; traînee (ActiveTrail, attachee au dragon (0 ; 253,7 ; -92,3) cm,
--   (0, 0, -160), CP7 = angles, CP8 = axe -Y) ; grand portail (+9 000 cm : 2,3 s au portail, 4,1 s au point vise) ; Dragonstart
--   (2,3 s) ; impact + contour (-500 cm, 5,6 s, CP10 = vue) ; sol (8,6 s, 5 s) ; decal de brulure (-20 cm, 8,6 s, 8 s, CP1 / CP2 / CP3) ;
--   arret d'emission a nTime, effacement 4 s plus tard (TRAINE du runtime) ; traînee effacee avec le dragon.
-- Arkaia (natures V2, 04/12/2026) : victimes par H.CibleValide, degats par le chemin commun a l'echelle de l'arbre (H.Montant,
-- H.IdJutsu), crochets clients par image seulement avec le kit. Rendu non touche.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Dragon de feu (Katon Hiden)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local TRAINE = 4

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Lacet")
    self:NetworkVar("Vector", 0, "Point")
    self:NetworkVar("Vector", 1, "Portail")
    self:NetworkVar("Vector", 2, "Normale")
    self:NetworkVar("Bool", 0, "Avant")
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/hunter/plates/plate.mdl")
        self:DrawShadow(false)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetNoDraw(true)
    else
        self:InitClient()
    end
end

-- InterpEaseInOut d'Unreal (UE.Doux du portage)
local function Doux(a, exp)
    a = math.Clamp(a, 0, 1)
    if not exp or exp <= 0 then return a end
    if a < 0.5 then return 0.5 * (2 * a) ^ exp end
    return 1 - 0.5 * (2 * (1 - a)) ^ exp
end

-- ============================================================= client
if CLIENT then
    local H
    local actifs = {}

    local function Repere(d, h0)
        local r = d:Cross(h0)
        if r:LengthSqr() < 1e-8 then r = d:Cross(Vector(1, 0, 0)) end
        if r:LengthSqr() < 1e-8 then r = d:Cross(Vector(0, 1, 0)) end
        r:Normalize()
        return d, r, r:Cross(d)
    end
    -- CP10 = vue RENDUE (comme ARK_NT.VueRendue du portage : RenderScene, camera de cinematique comprise), sinon l'oeil
    -- (le systeme d'impact regle certaines couches selon la distance de la VUE : avec l'oeil du joueur au lieu de la camera, une couche
    -- de la colonne flottait a cote de lui au banc)
    local vueO, vueA, vueT
    -- Arkaia (natures V2) : les entites se chargent dans tous les modes ; les crochets par image de ce fichier ne viennent
    -- qu'avec le kit (modes 1 et 2).
    if ARK_KATON_HIDEN then
        hook.Add("RenderScene", "ArkKatonHiden_Vue", function(o, a) vueO, vueA, vueT = o, a, CurTime() end)
    end
    local function Vue(p)
        local o, a = EyePos(), EyeAngles()
        if vueT and CurTime() - vueT < 0.5 and vueO then o, a = vueO, vueA end
        p:SetControlPoint(10, o)
        p:SetControlPointOrientation(10, a:Forward(), a:Right(), a:Up())
    end
    local function Poser(p, pos, a, opt)
        p:SetControlPoint(0, pos)
        p:SetControlPointOrientation(0, a:Forward(), a:Right(), a:Up())
        if opt and opt.angles then
            p:SetControlPoint(7, Vector(math.NormalizeAngle(a.p), math.NormalizeAngle(a.y), math.NormalizeAngle(a.r)))
        end
        if opt and opt.axe then                       -- axe -Y : avant de CP8 = -droite de CP0, haut = haut de CP0
            local f, r, u = Repere(-a:Right(), a:Up())
            p:SetControlPoint(8, pos)
            p:SetControlPointOrientation(8, f, r, u)
        end
        if opt and opt.vue then Vue(p) end
        if opt and opt.decal then                     -- decal : CP1 = repere de projection, CP2 = (1, nTime, 0), CP3 = tScale
            local av, haut = a:Right(), a:Forward()
            p:SetControlPoint(1, pos)
            p:SetControlPointOrientation(1, av, av:Cross(haut), haut)
            p:SetControlPoint(2, Vector(1, opt.duree or 8, 0))
            p:SetControlPoint(3, opt.echelle or Vector(1, 1, 1))
        end
    end
    -- V2d : RENDU A LA MAIN, hors du ciel 3D. Un systeme cree par CreateParticleSystemNoEntity est AUSSI dessine dans la passe du
    -- ciel 3D (camera du ciel, sous le sol de gm_flatgrass) : une 2e copie de la colonne / du contour / de la zone de feu / de la
    -- traînee, vue d'en dessous, apparaissait dans le ciel (« cloche » 2-4 s apres l'impact, lueur jaune de la V1 ; absente de
    -- La reference). Diagnostic au banc : la cloche reste quel que soit le groupe de systemes retire, et part seulement sans aucun systeme.
    -- Donc : SetShouldDraw(false) et Render() dans PostDrawTranslucentRenderables, jamais pendant le ciel ni la profondeur, du plus
    -- loin au plus proche de l'oeil.
    local manuels = {}                                 -- [systeme] = position (CP0)
    -- 08/12 (optimisation FPS, relais pour Slayn) : entite envoyee a TOUS (TRANSMIT_ALWAYS), dessin a la main (aucun tri du moteur) :
    -- un systeme est saute quand la sphere de R_SYS autour de son CP0 est entierement hors du champ prudent (ark_nv2/cl_vue.lua, regle
    -- du Futon et du Hiden). Il n'est pas arrete : il continue de vivre et reprend sans saut en revenant dans le champ. R_SYS = 8000 u
    -- (plus grand que les systemes du kit : decal 3000 u, colonne, portails a 4 077 u au-dessus de leur CP0). Le systeme d'impact
    -- (CP10 = la vue, couches reglees selon la distance de la vue) n'est jamais saute. Dragon : ses bornes de rendu (+-4000 u autour
    -- de sa position) -> sphere de 7000 u.
    local R_SYS, R_DRAGON = 8000, 7000
    local sansRejet = setmetatable({}, { __mode = "k" })   -- systemes jamais sautes (impact : CP10 = vue)
    local function Creer(nom, pos, ang, opt)
        local p = CreateParticleSystemNoEntity(nom, pos, ang or angle_zero)
        if not (p and p:IsValid()) then return nil end
        Poser(p, pos, ang or angle_zero, opt)
        p:SetShouldDraw(false)
        manuels[p] = pos
        if opt and opt.vue then sansRejet[p] = true end
        return p
    end
    local liste = {}
    if ARK_KATON_HIDEN then                                                -- Arkaia : avec le kit seulement (voir plus haut)
    hook.Add("PostDrawTranslucentRenderables", "ArkKatonHiden_Rendu", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d or next(manuels) == nil then return end
        local oeil = EyePos()
        local V = ARK_NV2_VUE
        local vu = V and V.Maj()                       -- 08/12 : champ prudent de la vue en cours (voir R_SYS)
        local n = 0
        for p, pos in pairs(manuels) do
            if p:IsValid() then
                if not (vu and not sansRejet[p] and V.Hors(pos.x, pos.y, pos.z, R_SYS)) then n = n + 1 liste[n] = { p, pos:DistToSqr(oeil) } end
            else manuels[p] = nil end
        end
        if vu then V.Fin() end
        for i = #liste, n + 1, -1 do liste[i] = nil end
        table.sort(liste, function(a, b) return a[2] > b[2] end)
        for i = 1, n do liste[i][1]:Render() end
    end)
    end

    function ENT:Prefixe() return H.Prefixe(self:GetAvant()) end        -- V2 : origine (banc) / origine HD (defaut) / DA (coupe)

    -- systemes poses (instant, duree d'emission nTime, position)
    function ENT:Programme()
        local S = H.S
        local P, C, N = self:GetPoint(), self:GetPortail(), self:GetNormale()
        if N:LengthSqr() < 0.5 then N = Vector(0, 0, 1) end
        local PB = P + N * 10 * S
        return {
            { cle = "portal", sys = "portal", t = 0, n = 3, pos = C },
            { cle = "bigportal1", sys = "bigportal", t = H.T_MONTEE, n = 2, pos = C + Vector(0, 0, 9000 * S) },
            { cle = "dragonstart", sys = "dragonstart", t = H.T_MONTEE, n = 2, pos = C },
            { cle = "bigportal2", sys = "bigportal", t = H.T_PIQUE, n = 2, pos = PB + Vector(0, 0, 9000 * S) },
            { cle = "impact", sys = "impact", t = H.T_IMPACT, n = 2, pos = P - Vector(0, 0, 500 * S), opt = { vue = true } },
            { cle = "contour", sys = "contour", t = H.T_IMPACT, n = 2, pos = P - Vector(0, 0, 500 * S) },
            { cle = "sol", sys = "sol", t = H.T_ZONE, n = 5, pos = P },
            { cle = "decal", sys = "decal", t = H.T_ZONE, n = 8, pos = P - Vector(0, 0, 20 * S), sec = true,
              opt = { decal = true, duree = 8, echelle = Vector(400, 3000, 3000) } },
        }
    end

    function ENT:InitClient()
        H = H or ARK_KATON_HIDEN
        self.sys = {}
        actifs[self] = true
    end

    function ENT:Draw() end

    function ENT:Think()
        H = H or ARK_KATON_HIDEN
        local t0 = self:GetT0()
        if not H or not H.ACTIF or not t0 or t0 <= 0 then return end
        local u = CurTime() - t0
        local pre = self:Prefixe()
        local P = self:GetPoint()
        if not self.prog or self.progP ~= P then self.prog, self.progP = self:Programme(), P end      -- 10/12 : point qui suit la cible
        for _, s in ipairs(self.prog) do
            local st = self.sys[s.cle]
            local fin = s.t + s.n + (s.sec and 0 or TRAINE)
            if not st and u >= s.t and u < fin then
                st = { p = Creer(pre .. H.SYS[s.sys], s.pos, angle_zero, s.opt) or false }
                self.sys[s.cle] = st
            end
            if st and st.p and st.p:IsValid() then
                if s.opt and s.opt.vue then Vue(st.p) end
                if not st.arret and u >= s.t + s.n then st.arret = true st.p:StopEmission() end
                if u >= fin then st.p:StopEmissionAndDestroyImmediately() st.p = false end
            end
        end
        -- traînee du dragon (ActiveTrail a 2,3 s), effacee avec lui a 5,6 s
        if u >= H.T_MONTEE and u < H.T_IMPACT then
            local pos, ang = self:PoseDragon(u)
            local tp, ta = LocalToWorld(Vector(0, -253.71701 * H.S, -92.34544 * H.S), Angle(0, 0, -160), pos, ang)
            if self.trail == nil then
                self.trail = Creer(pre .. H.SYS.trail, tp, ta, { angles = true, axe = true }) or false
                -- 08/12 : traînee jamais sautee (ses particules restent sur le trajet passe, loin de son CP0 apres le saut de 4,1 s)
                if self.trail then sansRejet[self.trail] = true end
            end
            -- 06/12 : un systeme NULL (creation ratee, ou detruit par le moteur) est vrai en Lua : erreur « Tried to use a NULL
            -- CNewParticleEffect » a chaque image (2 joueurs le 06/12). On ne pose que s'il est valide.
            if self.trail and self.trail:IsValid() then Poser(self.trail, tp, ta, { angles = true, axe = true }) manuels[self.trail] = tp end
        elseif u >= H.T_IMPACT then
            if self.trail and self.trail:IsValid() then self.trail:StopEmissionAndDestroyImmediately() end
            self.trail = false
            if IsValid(self.dragon) then self.dragon:Remove() end
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        actifs[self] = nil
        for _, st in pairs(self.sys or {}) do if st.p and st.p:IsValid() then st.p:StopEmissionAndDestroyImmediately() end end
        if self.trail and self.trail:IsValid() then self.trail:StopEmissionAndDestroyImmediately() end
        if IsValid(self.dragon) then self.dragon:Remove() end
    end

    -- trajet du Blueprint Dragon_Katon_Ult (cm -> u ; Rotator -> Angle(-P, -Y, R)) :
    --   0 s : tCharPos - 200 cm (le long de la normale) -> + 30 cm en 0,5 s (lineaire), Rotator(0, lacet - 90, -105) = Angle(0, lacet + 90, -105)
    --   2 s : -> -20 cm en 0,3 s (exp 2) ; 2,3 s : -> tCharPos + 16 000 cm en 2 s (exp 2)
    --   4,1 s : tPos + 10 cm + 16 000 cm, Rotator(0, 0, 75) ; -> tPos + 10 cm - 2 000 cm en 2 s (exp 2) ; detruit a 5,6 s
    function ENT:PoseDragon(u)
        local S = H.S
        local C, P, N = self:GetPortail(), self:GetPoint(), self:GetNormale()
        if N:LengthSqr() < 0.5 then N = Vector(0, 0, 1) end
        if u < H.T_PIQUE then
            local a = Angle(0, self:GetLacet() + 90, -105)
            local p0, p1 = C - N * 200 * S, C + N * 30 * S
            local pos = LerpVector(math.Clamp(u / 0.5, 0, 1), p0, p1)
            if u >= H.T_ENVOL then
                local p2 = C - N * 20 * S
                pos = LerpVector(Doux((u - H.T_ENVOL) / 0.3, 2), p1, p2)
                if u >= H.T_MONTEE then
                    pos = LerpVector(Doux((u - H.T_MONTEE) / 2, 2), p2, C + Vector(0, 0, 16000 * S))
                end
            end
            return pos, a
        end
        local PB = P + N * 10 * S
        return LerpVector(Doux((u - H.T_PIQUE) / 2, 2), PB + Vector(0, 0, 16000 * S), PB - Vector(0, 0, 2000 * S)), Angle(0, 0, 75)
    end

    function ARK_KATON_HIDEN_MODELE(avant)
        H = H or ARK_KATON_HIDEN
        local cs = ClientsideModel(H.Modele(avant), RENDERGROUP_OPAQUE)
        if not IsValid(cs) then return nil end
        cs:SetNoDraw(true)
        cs:SetSkin(H.PEAU)
        local seq = cs:LookupSequence("attackloop")
        if seq and seq >= 0 then
            cs:ResetSequence(seq)
            cs:SetPlaybackRate(1)
            cs.ArkDuree = math.max(cs:SequenceDuration(seq), 0.01)
        else
            cs.ArkDuree = 1
        end
        cs:SetRenderBounds(Vector(-4000, -4000, -4000), Vector(4000, 4000, 4000))
        return cs
    end

    -- dessin d'un dragon (aussi utilise par le banc pour les images fixes)
    function ARK_KATON_HIDEN_DESSINER(cs, pos, ang, cycle)
        if not IsValid(cs) then return end
        cs:SetPos(pos)
        cs:SetAngles(ang)
        cs:SetCycle(cycle % 1)
        cs:InvalidateBoneCache()
        cs:SetupBones()
        cs:DrawModel()
    end

    function ENT:DessinerDragon()
        local t0 = self:GetT0()
        if not H or not t0 or t0 <= 0 then return end
        local u = CurTime() - t0
        if u < 0 or u >= H.T_IMPACT then return end
        if not IsValid(self.dragon) then
            self.dragon = ARK_KATON_HIDEN_MODELE(self:GetAvant())
            self.dragonT0 = CurTime()
            if not IsValid(self.dragon) then return end
        end
        local pos, ang = self:PoseDragon(u)
        local V = ARK_NV2_VUE                          -- 08/12 : dragon entier hors du champ prudent (Maj fait par le crochet)
        if V and V.Hors(pos.x, pos.y, pos.z, R_DRAGON) then return end
        ARK_KATON_HIDEN_DESSINER(self.dragon, pos, ang, (CurTime() - self.dragonT0) / self.dragon.ArkDuree)
    end

    if ARK_KATON_HIDEN then                                                -- Arkaia : avec le kit seulement (voir plus haut)
    hook.Add("PostDrawOpaqueRenderables", "ArkKatonHiden_Dragon", function(profondeur, ciel, ciel3d)
        if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
        local V = ARK_NV2_VUE
        if V then V.Maj() end                          -- 08/12 : V.Hors dans DessinerDragon (false si la vue est inconnue)
        for e in pairs(actifs) do
            if IsValid(e) then e:DessinerDragon() else actifs[e] = nil end
        end
        if V then V.Fin() end
    end)
    end
    return
end

-- ============================================================= serveur
function ENT:Demarrer(ply, pos, normale, portail, lacet, avant)
    local H = ARK_KATON_HIDEN
    self.H, self.lanceur = H, ply
    self.point = pos
    self.t0 = CurTime()
    self:SetT0(self.t0)
    self:SetPoint(pos)
    self:SetNormale(normale or Vector(0, 0, 1))
    self:SetPortail(portail)
    self:SetLacet(lacet or 0)
    self:SetAvant(avant and true or false)
    self.brule = {}
    self.nTouche = 0
    local S = H.S
    self.sons = {
        { t = 0, f = function() H.Son(self, portail, H.SONS.apparition) end },
        { t = H.T_ENVOL, f = function() H.Son(self, portail, H.SONS.envol) end },
        { t = H.T_PIQUE, f = function() H.Son(self, self.point + Vector(0, 0, 3000 * S), H.SONS.apparition) end },
        { t = H.T_IMPACT, f = function() H.Son(self, self.point, H.SONS.impact) end },
        { t = H.T_IMPACT + 1, f = function() H.Son(self, self.point, H.SONS.zone) end },
    }
    self.impact = false
    self.tic = H.T_IMPACT + 0.2
    self:NextThink(CurTime())
end

-- victimes : joueurs vivants sauf le lanceur ; distance au centre du perso (GetLocation d'Unreal = pieds + 88 cm)
local function Victimes(self, rayon)
    local H = self.H
    local r = {}
    -- 06/12 (dechets serveur) : sans la copie de player.GetAll() ni Vector temporaire ; distance en composantes.
    local pt, hz = self.point, 88 * H.S
    for _, b in player.Iterator() do
        -- Arkaia : avec le raccord, les regles du serveur (allies, K.O., immunite, mode staff, mondes separes) via H.CibleValide.
        local ok
        if H.CibleValide then ok = H.CibleValide(self.lanceur, b) else ok = b ~= self.lanceur and b:Alive() end
        if ok then
            local bp = b:GetPos()
            local dx, dy, dz = bp.x - pt.x, bp.y - pt.y, bp.z + hz - pt.z
            local d = math.sqrt(dx * dx + dy * dy + dz * dz)
            if d <= rayon then r[#r + 1] = { b, d } end
        end
    end
    return r
end

-- Arkaia : montant mis a l'echelle de l'arbre (H.Montant) ; raccord branche (H.IdJutsu) : chemin commun CombatDamage:Apply
-- (jutsu_id nv2_katon_hiden_dragon), la brulure et la zone de feu en ticks de DoT (type « burn », ARK_RunDoTTick).
-- Sans raccord : le DamageInfo du kit.
local function Degats(self, b, n, dot)
    if not IsValid(b) then return end
    local H = self.H
    if H.Montant then n = H.Montant(self, n) end
    if H.IdJutsu and CombatDamage and CombatDamage.Apply then
        local lan = IsValid(self.lanceur) and self.lanceur or nil
        local o = { jutsu_id = H.IdJutsu() }
        if dot and ARK_RunDoTTick then
            ARK_RunDoTTick(function() CombatDamage:Apply(b, n, "burn", lan, nil, true, o) end)
        else
            CombatDamage:Apply(b, n, "jutsu", lan, nil, nil, o)
        end
        hook.Run("ArkErm_Degats", self.lanceur, b, n, "katon_hiden")
        return
    end
    local dg = DamageInfo()
    dg:SetDamage(n)
    dg:SetDamageType(DMG_BURN)
    dg:SetAttacker(IsValid(self.lanceur) and self.lanceur or self)
    dg:SetInflictor(self)
    dg:SetDamagePosition(b:WorldSpaceCenter())
    b:TakeDamageInfo(dg)
    hook.Run("ArkErm_Degats", self.lanceur, b, n, "katon_hiden")
end

-- SKILL:OnHit(pVictim, bFirst) : 100 (premier) ou 5 degats, puis ApplyKatonBurn (3 s, 5 / s ; minuterie de 1 s relancee a chaque
-- application, comme KatonBurn:StartBurn)
function ENT:Toucher(b, premier)
    local H = self.H
    Degats(self, b, premier and H.DEG_DIRECT or H.DEG_TICK, not premier)        -- Arkaia : zone de feu = tick de DoT
    local t = CurTime()
    local st = self.brule[b] or {}
    st.fin, st.prochain = t + H.BRULE_T, t + 1
    self.brule[b] = st
end

function ENT:Think()
    local H = self.H
    if not H then return end
    local t = CurTime()
    local u = t - self.t0
    for i = #self.sons, 1, -1 do
        local s = self.sons[i]
        if u >= s.t then table.remove(self.sons, i) s.f() end
    end
    local S = H.S
    -- 10/12 (Toshi) : cible verrouillee au lancer -> le point d'impact la suit (sol sous ses pieds) jusqu'au pique (T_PIQUE) ;
    -- ensuite le dragon descend sur ce point fige, comme avant. Cible morte ou devenue invalide : le point ne bouge plus.
    local c = self.ArkCible
    if c and u < H.T_PIQUE and (self.suiviT or 0) <= t then
        self.suiviT = t + 0.1
        if IsValid(c) and (not c.Alive or c:Alive()) and H.SolSous then
            local p, n = H.SolSous(c)
            if p:DistToSqr(self.point) > 4 then
                self.point = p
                self:SetPoint(p)
                self:SetNormale(n)
            end
        else
            self.ArkCible = nil
        end
    end
    if not self.impact and u >= H.T_IMPACT then
        self.impact = true
        if IsValid(self.lanceur) then util.ScreenShake(self.lanceur:GetPos(), 10, 10, 0.6, 120) end
        util.ScreenShake(self.point, 10, 10, 0.6, 15000 * S)
        for _, v in ipairs(Victimes(self, H.RAYON)) do self:Toucher(v[1], true) end
        hook.Run("ArkErm_Debug", "katon_hiden IMPACT")
    end
    -- phase 1 (0,2 s x 15) puis phase 2 (0,2 s x 25)
    local fin1, deb2, fin2 = H.T_IMPACT + H.PHASE1, H.T_ZONE + 0.2, H.T_ZONE + H.PHASE2
    while self.tic and u >= self.tic do
        local k = self.tic
        if k <= fin1 + 1e-3 then
            if IsValid(self.lanceur) then util.ScreenShake(self.lanceur:GetPos(), 5, 10, 0.25, 120) end
            util.ScreenShake(self.point, 2, 10, 0.25, 8000 * S)
            for _, v in ipairs(Victimes(self, H.RAYON)) do self:Toucher(v[1], false) end
            self.tic = (k + 0.2 > fin1 + 1e-3) and deb2 or k + 0.2
        elseif k <= fin2 + 1e-3 then
            for _, v in ipairs(Victimes(self, H.RAYON)) do self:Toucher(v[1], false) end
            self.tic = (k + 0.2 > fin2 + 1e-3) and nil or k + 0.2
        else
            self.tic = nil
        end
    end
    -- brulure : 5 degats a chaque seconde pleine sans nouvelle application, jusqu'a la fin
    for b, st in pairs(self.brule) do
        if not IsValid(b) or not b:Alive() or t > st.fin + 1e-3 then
            self.brule[b] = nil
        elseif t >= st.prochain then
            st.prochain = t + 1
            Degats(self, b, H.BRULE_DMG, true)                                  -- Arkaia : brulure = tick de DoT
        end
    end
    if u >= H.T_ZONE + 8 + 1 then self:Remove() return end
    self:NextThink(t + 1 / 30)
    return true
end

