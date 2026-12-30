-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_raiton_kirin.lua
-- Raiton (Arkaia) : Kirin du rang S, v11 (09/11). Dragon de la reference de l'user : SK_WEP_Eff_D28Dragon (Shinobi Striker), animation du jeu AttackLoop.
-- Reference : references_user/ref_kirin_user_0926.mp4 : l'ambiance s'assombrit, la tete noire aux yeux rouges descend lentement, puis plonge et frappe.
-- ADAPTATIONS : echelle (K), orientation calculee pour la vue de la reference (construire_d28.py), trajectoire de descente, plongeon final.
-- REGLE D'APRES LA REFERENCE : rouge des yeux (degrades du jeu violet / orange). NON PORTE : effets animes du materiau du jeu (formule absente des fichiers cuits).
-- Ambiance : orage du rang B copie + voile de scene. Impact : eclairs du jeu au sol, arcs et flash, grands eclairs Raiton dans la zone. Aucun dessin d'effet en Lua.

AddCSLuaFile()
-- v22 : post-process de la frappe dans un fichier propre a la technique (ARK_POSTFX non touche)
-- Arkaia (natures V2) : les entites se chargent dans tous les modes ; le post-process ne vient qu'avec le kit (modes 1 et 2).
if ARK_RAITON then
    if SERVER then AddCSLuaFile("ark_raiton/cl_kirin_postfx.lua") else include("ark_raiton/cl_kirin_postfx.lua") end
end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Kirin"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local PCF = "arkaia_raiton_kirin7_"
local CP1 = Vector(1, 0, 0)
local T_TETE = 0.5                      -- l'orage se forme d'abord, la tete apparait ensuite (comme la reference)
local T_DESC = 1.4                      -- descente lente noire dans l'orage, AttackStart du jeu
local T_PL = 1.2                        -- sortie du nuage vers le sol, bleu electrique, AttackEnd du jeu
local ECH_G = 3.0                       -- gerbe du Raikage : echelle (eventail du jeu 36 m -> environ 4 000 u)
local T_FIN = 1.2                       -- (v19-v21 : le corps s'enfoncait dans le sol ; v22 : il eclate, voir T_ECL)
local K_FAIS = 1.0                      -- v24 (« c trop gros et flou ») : faisceaux de la gerbe ramenes a l echelle v22, sans halos en plus
local K_IMP = 1.5                       -- v23 (« une impact encore plus grosse visuellement ») : echelle de toute la gerbe x1,5 (REGLAGE, memes assets)
local T_ECL = 0.7                       -- v23 : 0,45 -> 0,7 s ; v22 (« fait exploser le dragon quand il touche le sol ») : au contact le corps s'arrete et eclate de la tete vers la queue en T_ECL (REGLAGE)
-- eclats a chaque os : colonnes d'eclair de l'explosion du Kirin de Storm (8ssfspl1 atk090 -> exp04) + braises de fin du dragon SS (P_WEP_Eff_D28Dragon_End)
-- v22b : explosion_part RETIRE (fumee noire amt00/02/03 sur tout l'ecran, test s22a) ; impact_eclairs retire (sprites noirs m_noir)
-- v22d : pilier RETIRE partout (panneau blanc opaque 1efc_board01 = dome blanc devant la camera proche, s22a-c) ; foudre de l'eclatement =
-- eclair d'arene du Kirin de Storm (8ssfspl1_end00, are_eclair_arene) + arcs du rang B (orb_decharge) tires de chaque os vers l'exterieur
local ECL_OS = { { "arkaia_raiton_kirind28_braises", 1 } }
local ECL_SOL = { { "arkaia_raiton_kirind28_choc", 1 }, { "arkaia_raiton_kirind28_braises", 1 } }      -- au point de contact (s22a/s22b : pilier x2,5 puis x1,2 au sol = dome blanc opaque qui cache la gerbe -> retire du sol)
local Z_HAUT, Z_BAS = 2250, 2100        -- hauteur de la tete pendant la descente lente (ADAPTATION d'apres la reference)
local ROT_F, ROT_U = Vector(0.0031, -0.1340, -0.9910), Vector(0.9996, 0.0276, -0.0006)      -- orientation calculee : vue de la reference
local Z_BLEU = 1800                      -- hauteur de la tete a la sortie du nuage
local Z_NUAGE = 2700                    -- au-dessus : le corps est cache, il sort du nuage
local K = 12.0                           -- echelle (ADAPTATION : ecart des yeux de la reference)
local IPS, N_START, N_FIN = 30, 58, 44  -- animations du jeu a 30 i/s
local T_IMPACT = T_TETE + T_DESC + T_PL
local N_ARENE, R_ARENE, D_ARENE = 30, 1200, 1.0      -- v25 (« retravailler l'electricite ») : 30 eclairs en 1,0 s = Particle atk_e / end00 du jeu (v24 : 50 en 1,4 s)
local NUAGE = 2400                      -- orage du rang B : nappe a 1 300 u
local R_ORAGE = 2600                    -- v21 : rayon de la zone de l'orage (nuage + eclairs de descente), 2 fois l'ancien ; la zone de degats reste R_ARENE = 1200
local DRAGON ="models/slayn/arkaia/arkaia_raiton/kirin_ss/dragon_d28.mdl"
local MATB = "slayn/arkaia/arkaia_raiton/kirin_ss/kirin_d28_bleu"
-- voile de scene : { systeme, distance a l'oeil, debut, fin }
local VOILES = { { "scene", 20000, 0, 99 } }      -- voile garde jusqu a la fin de l entite (OnRemove : extinction douce), sinon aplat blanc de la brume sur le ciel clair

if CLIENT then
    -- 18/12 (regle de Slayn du 06/12, l'ecran ne change que dans la zone) : flash devant l'oeil seulement a 3 000 u au plus de l'impact
    local PORTEE_FLASH = 3000
    -- 18/12 (oui du relais pour Slayn : moins d'eclairs chez les joueurs eloignes, image identique dans la zone de combat) : l'entite
    -- est envoyee a toute la map (TRANSMIT_ALWAYS). Les eclairs decoratifs courts (arcs autour de la tete, crepitement du nuage,
    -- eclairs de descente, eclairs de l'arene, arcs de l'eclatement : ~244 systemes sur ~366 par lancer) ne sont plus crees chez
    -- un joueur a plus de 6 000 u de l'impact (zone de combat ~2 200 u, orage 2 600 u de rayon). Orage, dragon, gerbe, impact,
    -- eclats et lumiere restent chez tous. Les tirages R() sont faits quand meme (arguments evalues avant l'appel) : meme suite
    -- de tirages chez tous, un joueur qui s'approche voit les memes eclairs que les autres.
    local PORTEE_DECOR = 6000
    function ENT:Draw() end

    local function AnglesModele(lacet)
        local a = Angle(0, lacet, 0)
        local f, u = Vector(0, 1, 0), Vector(1, 0, 0)
        f:Rotate(a)
        u:Rotate(a)
        local m = Matrix()
        m:SetForward(f)
        m:SetUp(u)
        m:SetRight(Vector(0, 0, -1))
        return m:GetAngles()
    end

    local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

    -- 08/12 (optimisation FPS, relais pour Slayn : « l'eclair reste de pres ») : l'entite est envoyee a TOUS (TRANSMIT_ALWAYS).
    -- 1. Lumiere d'impact : 5000 u SANS noworld = lightmaps du monde re-eclairees sur 5000 u a chaque image, chez chaque joueur de la
    --    map. Pleine taille jusqu'a 3000 u du spectateur (eclair intact de pres), rayon ramene lineairement a 1500 u a 15 000 u, plus
    --    de lumiere au-dela de 26 000 u (plan lointain de la map 24 576 u + le rayon : rien d'eclaire n'y serait visible).
    local KL_PRES, KL_LOIN, KL_COUPE, KL_MIN, KL_MAX = 3000, 15000, 26000, 1500, 5000
    local function RayonLumiere(d)
        if d > KL_COUPE then return nil end
        local k = math.Clamp((d - KL_PRES) / (KL_LOIN - KL_PRES), 0, 1)
        return KL_MAX - (KL_MAX - KL_MIN) * k
    end
    -- 2. Le crochet du dragon dessine A LA MAIN (aucun tri du moteur) le dragon (2 DrawModel) et la gerbe du Raikage (ps_imp,
    --    Render) : saute quand toute leur enveloppe est hors du champ prudent (ark_nv2/cl_vue.lua, regle du Futon et du Hiden).
    --    Enveloppe : dragon = ses bornes de rendu (+-9000 u autour du sol), coupe par les plans entre le sol et le nuage (z de 0 a
    --    Z_NUAGE = 2700) ; gerbe = 6000 u (eventail ~4000 u x K_IMP 1,5) autour du sol, x 1,5 de marge. Sphere : centre sol + 1350,
    --    rayon 13 500 (coins de la boite : 12 800). Rien n'est arrete : les systemes continuent de vivre, ils reprennent a l'image.
    local ENV_DZ, ENV_R = 1350, 13500
    function ENT:Matiere(n)
        local m = self.dragon
        if n == self.mat_n then return end
        self.mat_n = n
        for i, mat in ipairs(m:GetMaterials()) do
            if string.find(mat, "kirin_d28_", 1, true) then m:SetSubMaterial(i - 1, n < 0 and "" or (MATB .. n)) end
        end
    end

    -- deux passes : noir entre le plafond du nuage et Z_BLEU, bleu electrique en dessous (demande de l'user)
    function ENT:DessinDragon()
        local m, zs = self.dragon, self.sol.z
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(Vector(0, 0, -1), -(zs + (self.z_haut or Z_NUAGE)))
        render.PushCustomClipPlane(Vector(0, 0, 1), zs + (self.z_ecl or 0))      -- v19 : rien sous le sol ; v22 : le front d'eclatement monte de la tete vers la queue
        self:Matiere(-1)
        render.PushCustomClipPlane(Vector(0, 0, 1), zs + (self.z_bleu or Z_BLEU))
        m:DrawModel()
        render.PopCustomClipPlane()
        self:Matiere(math.floor(CurTime() * 15) % 4)
        render.PushCustomClipPlane(Vector(0, 0, -1), -(zs + (self.z_bleu or Z_BLEU)))
        m:DrawModel()
        render.PopCustomClipPlane()
        render.PopCustomClipPlane()
        render.PopCustomClipPlane()
        render.EnableClipping(av)
    end

    function ENT:Modeles(u)
        local k = u - T_TETE
        local m = self.dragon
        if k < 0 or k >= T_DESC + T_PL + T_ECL then      -- v22 : plus de chute sous le sol, le corps a eclate
            self.dragon_vis = false
            return
        end
        if not m then
            m = ClientsideModel(DRAGON, RENDERGROUP_TRANSLUCENT)
            if not IsValid(m) then return end
            self.dragon = m
            self.cm = { m }
            m:SetRenderBounds(Vector(-9000, -9000, -9000), Vector(9000, 9000, 9000))
            m:SetModelScale(K, 0)
            m:SetPos(self.sol)
            local fw, up = Vector(ROT_F), Vector(ROT_U)
            fw:Rotate(self.ang)
            up:Rotate(self.ang)
            self.ang_d = fw:AngleEx(up)
            self.nb = m:LookupBone("Head")
            self.s_start, self.s_fin = m:LookupSequence("start"), m:LookupSequence("fin")
            -- v29 (« il manque les yeux rouges, ils y sont plus ») : depuis la v20, la rotation de Rodrigues tournait AUSSI la tete
            -- (face et yeux tournes hors de la vue). Les os de la tete (Head et ses enfants : yeux, paupieres, machoire, nez,
            -- moustaches ; freres du corps sous la racine) recoivent la rotation inverse autour de Head : la tete retrouve
            -- exactement son orientation v19b (yeux rouges visibles), le corps reste droit (v20). Enquete : D:\ss_raiton\_travail\s\yeux\ENQUETE_YEUX.md
            self.os_tete = {}      -- rempli apres le 1er calcul des os (avant, la parente des os n'est pas encore connue : test cpu1 = Head seul)
            local ent = self
            m:AddCallback("BuildBonePositions", function(e)
                local ri = IsValid(ent) and ent.rinv
                if not ri or not ent.nb then return end
                local mh = e:GetBoneMatrix(ent.nb)
                if not mh then return end
                local piv = mh:GetTranslation()
                local ax, co, si = ri[1], ri[2], -ri[3]
                local function RI(v) return v * co + ax:Cross(v) * si + ax * (ax:Dot(v) * (1 - co)) end
                local T = Matrix()
                T:Translate(piv)
                T:Rotate(RI(Vector(1, 0, 0)):AngleEx(RI(Vector(0, 0, 1))))
                T:Translate(-piv)
                for _, b in ipairs(ent.os_tete) do
                    local mb = e:GetBoneMatrix(b)
                    if mb then e:SetBoneMatrix(b, T * mb) end
                end
            end)
            m:SetNoDraw(true)
            -- dessine apres les particules : la brume passe derriere le dragon (reference de l'user)
            hook.Add("PostDrawTranslucentRenderables", self, function(ent, profondeur, ciel)
                if profondeur or ciel then return end
                local V, s = ARK_NV2_VUE, ent.sol
                if V and s and V.Maj() then                    -- 08/12 : enveloppe entiere hors du champ prudent : rien a dessiner
                    local hors = V.Hors(s.x, s.y, s.z + ENV_DZ, ENV_R)
                    V.Fin()
                    if hors then return end
                end
                if ent.dragon_vis and IsValid(ent.dragon) then ent:DessinDragon() end
                -- v21 (« le corps du dragon ne doit plus cacher l'impact ») : les systemes de l'impact du Raikage sont dessines ICI,
                -- apres le dragon (Render a la main, SetShouldDraw false) : devant lui ils passent par-dessus, derriere lui la
                -- profondeur les cache. Le dragon garde son rendu (le voile de scene reste dessine avant lui).
                for _, p in ipairs(ent.ps_imp or {}) do
                    if p:IsValid() then p:Render() end
                end
            end)
        end
        local plonge = k >= T_DESC
        local seq, cyc, z
        if plonge then
            local t = math.min((k - T_DESC) / T_PL, 1)
            seq, cyc, z = self.s_fin, math.min(t * T_PL * IPS / N_FIN, 1), Lerp(t * t, Z_BAS, K * 25)
            -- v22 : apres le contact la pose reste figee (t = 1) pendant que le corps eclate (v19-v21 : chute sous le sol)
        else
            seq, cyc, z = self.s_start, math.min(k * IPS / N_START, 1), Lerp(Lisse(k / T_DESC), Z_NUAGE + 250, Z_BAS)      -- v19 : la tete part au-dessus du plafond et sort du nuage peu a peu (REGLAGE)
        end
        -- limite noir / bleu : tout noir pendant la descente lente (grosse tete), le bleu monte a la sortie du nuage
        self.z_bleu = plonge and Lerp(math.min((k - T_DESC) / T_PL * 3, 1), Z_BAS - 900, Z_BLEU) or (z - 900)
        self.z_haut = Z_NUAGE      -- v19 : plus d'effacement par le haut
        if self.seq ~= seq then
            self.seq = seq
            m:ResetSequence(seq)
            m:SetPlaybackRate(0)
        end
        m:SetCycle(cyc)
        m:SetAngles(self.ang_d)
        self.rinv = nil      -- v29 : pas de contre-rotation de la tete pendant la lecture de la pose v19b
        m:InvalidateBoneCache()
        m:SetupBones()
        if self.nb and #self.os_tete < 2 then      -- v29 : os de la tete = Head et tous ses descendants
            self.os_tete = {}
            for b = 0, m:GetBoneCount() - 1 do
                local p = b
                while p and p >= 0 do
                    if p == self.nb then self.os_tete[#self.os_tete + 1] = b break end
                    p = m:GetBoneParent(p)
                end
            end
            if #self.os_tete < 2 then      -- repli : enfants de Head par leur nom (squelette SK_WEP_Eff_D28Dragon du jeu)
                self.os_tete = { self.nb }
                for _, n in ipairs({ "Eyelid", "Eyelid1", "eye_R", "eye_L", "jaw", "jaw1", "nose", "hige_L01", "hige_L02", "hige_L03", "hige_L04",
                                     "hige_R01", "hige_R02", "hige_R03", "hige_R04", "EFF_Head", "EFF_Head_Front", "EFF_Jaw", "EFF_Jaw02" }) do
                    local b = m:LookupBone(n)
                    if b then self.os_tete[#self.os_tete + 1] = b end
                end
            end
        end
        -- v20 (« le dragon n es pas droit il part sur le cotee ») : le corps penchait de -11 a +23 degres pendant la chute (mesure film v19b).
        -- Rotation autour de la tete, image par image : le centre des os body01-16 passe a la verticale au-dessus de la tete.
        -- L'animation du jeu (ondulation) est gardee ; seule l'inclinaison d'ensemble est retiree (ADAPTATION).
        if self.nb then
            if not self.nbody then
                self.nbody = {}
                for i = 1, 16 do
                    local b = m:LookupBone(string.format("body%02d", i))
                    if b then self.nbody[#self.nbody + 1] = b end
                end
            end
            local h = m:GetBonePosition(self.nb)
            local c, n = Vector(0, 0, 0), 0
            local brut = {}
            for _, b in ipairs(self.nbody) do
                local p = m:GetBonePosition(b)
                if p then c:Add(p) n = n + 1 brut[#brut + 1] = p end
            end
            self.os_monde = nil
            local z_cible = self.sol + Vector(0, 0, z)
            if h then      -- v22 : positions des os dans le monde (sans 2e lecture : voir s20c) -> points d'eclatement
                local mo = { z_cible }
                for _, p in ipairs(brut) do mo[#mo + 1] = p - h + z_cible end
                self.os_monde = mo
            end
            if h and n > 0 then
                c:Div(n)
                local a = c - h
                if a:LengthSqr() > 1 then
                    a:Normalize()
                    local ax = a:Cross(Vector(0, 0, 1))
                    local s = ax:Length()
                    local deg = math.deg(math.atan2(s, a.z))
                    self.penche = deg
                    if s > 1e-4 and deg > 0.05 then
                        -- rotation de Rodrigues (axe a x Z, angle deg) : amene a sur la verticale. Calcul a la main : les os ne
                        -- sont recalcules qu'une fois par image (une 2e lecture rend l'ancienne pose, constate au test s20c).
                        ax:Div(s)
                        local co, si = a.z, s
                        local function Rot(v)
                            return v * co + ax:Cross(v) * si + ax * (ax:Dot(v) * (1 - co))
                        end
                        local fw, up = Rot(self.ang_d:Forward()), Rot(self.ang_d:Up())
                        local o = m:GetPos()
                        local cible = self.sol + Vector(0, 0, z)
                        self.rinv = { Vector(ax), co, si }      -- v29 : rotation que la tete annule (yeux rouges)
                        m:SetAngles(fw:AngleEx(up))
                        m:SetPos(cible - Rot(h - o))      -- rotation autour de la tete, tete posee sur la trajectoire
                        m:InvalidateBoneCache()
                        m:SetupBones()
                        self.tete = cible
                        self.redresse = true
                        local mo = { cible }
                        for _, p in ipairs(brut) do mo[#mo + 1] = cible + Rot(p - h) end
                        self.os_monde = mo
                    end
                end
            end
        end
        local cible = self.sol + Vector(0, 0, z)
        local tete = (not self.redresse) and self.nb and m:GetBonePosition(self.nb)
        self.redresse = nil
        if tete then
            m:SetPos(m:GetPos() + cible - tete)      -- la tete suit la trajectoire
            m:InvalidateBoneCache()
            m:SetupBones()
            self.tete = cible
        end
        self.dragon_vis = true
    end

    local function Sol(p)
        local tr = util.TraceLine({ start = p + Vector(0, 0, 120), endpos = p - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or p
    end

    local function DemiLargeur(d)
        local fov = 90
        local ok, vs = pcall(render.GetViewSetup)
        if ok and vs and vs.fov then fov = vs.fov end
        return d * math.tan(math.rad(fov) * 0.5)
    end

    -- 06/12 (Slayn : « Limiter l'assombrissement a la zone d'effet. Les joueurs situes en dehors doivent conserver leur visibilite
    -- normale ») : l'entite est envoyee a tous (TRANSMIT_ALWAYS) et le voile se colle devant l'oeil de chacun ; il n'est plus
    -- cree que si l'oeil est dans la zone de l'orage (distance au sol a plat), et il s'eteint si l'on en sort (recree si l'on revient)
    local R_VOILE = R_ORAGE + 400
    function ENT:Voiles(u)
        self.voiles = self.voiles or {}
        local eye, fw = EyePos(), EyeAngles():Forward()
        local dx, dy = eye.x - self.sol.x, eye.y - self.sol.y
        local dedans = dx * dx + dy * dy < R_VOILE * R_VOILE
        for i, v in ipairs(VOILES) do
            local p = self.voiles[i]
            if p and p:IsValid() and not dedans then
                p:StopEmissionAndDestroyImmediately()
                p = nil
                self.voiles[i] = nil
            end
            if p == nil and dedans and u >= v[3] and u < v[4] then
                p = CreateParticleSystemNoEntity("arkaia_raiton_kirin7v_" .. v[1], eye + fw * v[2], angle_zero)
                if p and p:IsValid() then
                    p:SetControlPoint(1, Vector(DemiLargeur(v[2]) * 3.0, 0, 0))
                    self.ps[#self.ps + 1] = p
                else
                    p = false
                end
                self.voiles[i] = p
            end
            if p and p:IsValid() then
                p:SetControlPoint(0, eye + fw * v[2])
                if u >= v[4] then p:StopEmissionAndDestroyImmediately() self.voiles[i] = false end
            end
        end
    end

    function ENT:CreerD28(nom)
        local p = CreateParticleSystemNoEntity("arkaia_raiton_kirind28_" .. nom, self.sol + Vector(0, 0, 8), angle_zero)
        if p and p:IsValid() then
            p:SetControlPoint(0, self.sol + Vector(0, 0, 8))
            self.ps[#self.ps + 1] = p
        elseif not self.err_d then
            self.err_d = true
            print("[ArkRaiton] kirin : systeme absent " .. nom)
        end
    end

    function ENT:CreerNom(nom, pos, ech)
        local p = CreateParticleSystemNoEntity(nom, pos, self.ang)
        if not (p and p:IsValid()) then
            print("[ArkRaiton] kirin : systeme absent " .. nom)
            return
        end
        p:SetControlPoint(0, pos)
        p:SetControlPointOrientation(0, self.ang:Forward(), self.ang:Right(), self.ang:Up())
        p:SetControlPoint(1, Vector(ech, 0, 0))
        if ARK_RAITON and ARK_RAITON.SuiviCamera then ARK_RAITON.SuiviCamera(p) else p:SetControlPoint(7, EyePos()) end
        if string.find(nom, "raikage_impact", 1, true) and self.dragon then      -- v21 : dessine apres le dragon (hook du dragon)
            p:SetShouldDraw(false)
            self.ps_imp = self.ps_imp or {}
            self.ps_imp[#self.ps_imp + 1] = p
        end
        self.ps[#self.ps + 1] = p
        return p
    end

    -- l'instant ou il s'ecrase : vrais effets du Kirin de Storm + roche du Doton de la reference
    function ENT:ImpactSol()      -- au contact : la gerbe du Raikage (lancee 0,27 s avant) eclate ; v15 retire : arcs Storm, rang B, roche Doton (doublons de la gerbe)
        -- v23 : 2e tremblement client retire (cumule avec celui du serveur a 40 Hz = saccade)
        self.lum_fin = CurTime() + 1.2      -- v23 : 0,6 -> 1,2 s
        -- v22 (« fait exploser le dragon quand il touche le sol ») : explosion du Kirin de Storm au point de contact
        local S = self.sol + Vector(0, 0, 10)
        for _, x in ipairs(ECL_SOL) do self:CreerNom(x[1], S, x[2]) end
        for i = 0, 7 do      -- v23 : 8 arcs du rang B qui rayonnent du point de contact (meme systeme que l'eclatement)
            local a = math.rad(i * 45 + 20)
            self:Creer("orb_decharge", S + Vector(0, 0, 60), S + Vector(math.cos(a) * 1600, math.sin(a) * 1600, 40))
        end
        if ARK_RAITON_KIRIN_PFX then ARK_RAITON_KIRIN_PFX(self.sol) end      -- flash blanc + voile bleu + bloom (cl_kirin_postfx.lua)
        -- eclatement du corps : os figes au contact, du plus bas (tete) au plus haut ; le front coupe le corps en montant
        local pts = {}
        for _, p in ipairs(self.os_monde or {}) do
            if p.z < self.sol.z + Z_NUAGE then pts[#pts + 1] = Vector(p) end
        end
        table.sort(pts, function(a, b) return a.z < b.z end)
        self.ecl_pts, self.ecl_n = pts, 0
        self.ecl_haut = math.min((#pts > 0 and (pts[#pts].z - self.sol.z) or 0) + 400, Z_NUAGE)
    end

    function ENT:Eclatement(u)      -- v22 : le front monte en T_ECL (rapide puis ralentit) ; a chaque os atteint, eclats du jeu
        if not self.ecl_pts then return end
        local e = math.Clamp((u - T_IMPACT) / T_ECL, 0, 1)
        e = 1 - (1 - e) * (1 - e)
        self.z_ecl = self.ecl_haut * e
        while self.ecl_n < #self.ecl_pts and self.ecl_pts[self.ecl_n + 1].z - self.sol.z <= self.z_ecl + 150 do
            self.ecl_n = self.ecl_n + 1
            local p = self.ecl_pts[self.ecl_n]
            for _, x in ipairs(ECL_OS) do self:CreerNom(x[1], p, x[2]) end
            self:Creer("are_eclair_arene", p)
            self:CreerNom("arkaia_raiton_kirin7_a_eclairs_corps_g0", p - Vector(-143, -65, 269) * 2.17 * 0.5, 0.5)      -- v25 R6 : eclairs 2efb_krn16 le long du corps (Kirin classique Storm), ADAPTATION
            for _ = 1, 2 do      -- v25 : 4 -> 2 ; v23 : 2 -> 4 arcs, 650 -> 1 100 u ; arcs qui jaillissent du corps (tirage du serveur : meme image chez tous)
                self.rng = (self.rng * 16807) % 2147483647
                local a = self.rng / 2147483647 * math.pi * 2
                self.rng = (self.rng * 16807) % 2147483647
                local zz = (self.rng / 2147483647 - 0.5) * 900
                self:CreerDecor("orb_decharge", p, p + Vector(math.cos(a) * 1100, math.sin(a) * 1100, zz))
            end
        end
    end

    function ENT:CreerDecor(nom, pos, cp2)
        if EyePos():DistToSqr(self.sol) > PORTEE_DECOR * PORTEE_DECOR then return nil end
        return self:Creer(nom, pos, cp2)
    end

    function ENT:Creer(nom, pos, cp2)
        pos = pos or self.sol
        local p = CreateParticleSystemNoEntity(PCF .. nom, pos, self.ang)
        if not (p and p:IsValid()) then
            if not self.err then self.err = true print("[ArkRaiton] kirin : systeme absent " .. PCF .. nom) end
            return nil
        end
        p:SetControlPoint(0, pos)
        p:SetControlPointOrientation(0, self.ang:Forward(), self.ang:Right(), self.ang:Up())
        p:SetControlPoint(1, CP1)
        if cp2 then p:SetControlPoint(2, cp2) end
        if ARK_RAITON and ARK_RAITON.SuiviCamera then ARK_RAITON.SuiviCamera(p) else p:SetControlPoint(7, EyePos()) end
        self.ps[#self.ps + 1] = p
        return p
    end

    function ENT:Think()
        local debut = self:GetNWFloat("ArkDebut", 0)
        if debut <= 0 then return end
        if not self.ps then
            self.ps = {}
            self.sol = Sol(self:GetNWVector("ArkCentre"))
            local av = self:GetNWVector("ArkAvant", Vector(1, 0, 0))
            av.z = 0
            self.ang = Angle(0, av:LengthSqr() > 0.01 and (-av):Angle().y or 180, 0)
            self.angm = AnglesModele(self.ang.y)
            self.p_arcs, self.p_ciel = 0, 0
            self.rng = self:GetNWInt("ArkGraine", 1)
        end
        local u = CurTime() - debut
        local function R()      -- tirage identique chez tous les clients (graine du serveur)
            self.rng = (self.rng * 16807) % 2147483647
            return self.rng / 2147483647
        end
        self:Modeles(u)
        if u >= 0 and not self.orage_ok then      -- orage du rang B (copie) : brume, nuage, lueurs, crepitement + ombre au sol
            self.orage_ok = true
            self:Creer("orb_orage", self.sol + Vector(0, 0, NUAGE))
            for _, d in ipairs({ Vector(520, 0, 180), Vector(-420, 420, 220), Vector(-120, -520, 160) }) do self:Creer("orb_nuage", self.sol + Vector(0, 0, NUAGE) + d) end      -- nuage rempli au centre
            self:Creer("orb_ombre", self.sol)
            -- v21 (« faire en sorte que la zone de l orage soit plus grande ») : orage 2 fois plus large (rayon ~1 500 u -> ~3 200 u),
            -- memes systemes du rang B poses en anneau (ADAPTATION de taille, aucun asset ajoute)
            for i = 0, 5 do
                local a = math.rad(i * 60 + 30)
                self:Creer("orb_nuage", self.sol + Vector(math.cos(a) * R_ORAGE * 0.65, math.sin(a) * R_ORAGE * 0.65, NUAGE + 150 + (i % 2) * 80))
            end
            for i = 0, 2 do
                local a = math.rad(i * 120)
                local o = Vector(math.cos(a) * R_ORAGE * 0.6, math.sin(a) * R_ORAGE * 0.6, 0)
                self:Creer("orb_orage", self.sol + o + Vector(0, 0, NUAGE))
                self:Creer("orb_ombre", self.sol + o)
            end
        end
        if u >= T_TETE and u < T_IMPACT and u >= self.p_arcs then      -- v9b : petits arcs bleus dans l'air autour de la tete (decharge du rang B, copie)
            self.p_arcs = u + 0.03      -- v28 : 0,04 -> 0,03 ; v26 : 0,07 -> 0,04 (relecteur : 0 a 1 visible) ; v25 R3 : 1 a 3 arcs fins par image (reference SS), v24 : 0,02
            local c = self.tete or (self.sol + Vector(0, 0, Z_HAUT))
            local a = R() * math.pi * 2
            local d = 250 + R() * 700      -- v28 : arcs plus pres du dragon (relecteur v27 : presque invisibles) ; v24 : 500-2 000
            local o = c + Vector(math.cos(a) * d, math.sin(a) * d, (R() - 0.5) * 900)
            local fw = EyeAngles():Forward()      -- v25 R3 : zigzag fin seul (couche trait2 dx_col_04, sans halo ni coeur), 150-300 u perpendiculaire a la vue
            local q = Vector(R() - 0.5, R() - 0.5, R() - 0.5)
            q = q - fw * q:Dot(fw)
            q:Normalize()
            self:CreerDecor("orb_decharge_trait2", o, o + q * (900 + R() * 500))      -- v27 : 900-1 400 u (plus court, l oscillation de 2 400 u/s froisse la corde en tache blanche, relecteur v26)
        end
        if u >= 0.2 and u < T_IMPACT and u >= self.p_ciel then      -- eclairs crepitants dans la brume (rang B : nuage_eclair)
            self.p_ciel = u + 0.1
            local a = self.sol + Vector((R() - 0.5) * R_ORAGE * 2, (R() - 0.5) * R_ORAGE * 2, NUAGE * (0.45 + R() * 0.4))      -- v21 : toute la zone de l'orage
            self:CreerDecor("orb_nuage_eclair", a, a + Vector((R() - 0.5) * 500, (R() - 0.5) * 500, -R() * 300))      -- v28 : crepitement remis comme en v24 (relecteurs v25-v27 : aplats blancs)
        end
        if u >= 0.4 and u < T_IMPACT and u >= (self.p_foudre or 0) then      -- grands eclairs du nuage au sol pendant toute la descente (famille de foudre Raiton)
            self.p_foudre = u + 0.08      -- v25 R2 : 0,05 -> 0,08 (eclairs tenus 0,2 s, 1 a 3 visibles comme le jeu) ; v21 : zone 4 fois plus grande en surface, cadence 0,08 -> 0,05 s (REGLAGE)
            local a0, d0 = R() * math.pi * 2, math.sqrt(R()) * R_ORAGE      -- v21 : eclairs de descente dans toute la zone de l'orage
            local bas = Sol(self.sol + Vector(math.cos(a0) * d0, math.sin(a0) * d0, 0))
            self:CreerDecor("orb_decharge", bas + Vector((R() - 0.5) * 300, (R() - 0.5) * 300, NUAGE - 150), bas)
        end
        if u >= T_IMPACT - 0.33 and not self.gerbe_ok then      -- impact de l'ultime du Raikage (Storm, 3rkgspl1 images 202-239) : eclate 0,27 s apres son debut, au contact du dragon
            self.gerbe_ok = true
            -- maillages Storm : Z du modele aligne sur l'avant de CP0 (effets_storm, Normal Align to CP) ; moteur Storm : (avant, gauche, haut) -> avant = verticale
            local g, d = -self.ang:Right(), Vector(0, 0, 1)
            for _, n in ipairs({ "arkaia_storm_raikage_impact_gerbe", "arkaia_storm_raikage_impact_eclairs_sol" }) do
                local p = self:CreerNom(n, self.sol + Vector(0, 0, 4), ECH_G * 1.15)      -- v24 : x1,5 -> x1,15
                if p then p:SetControlPointOrientation(0, d, g, d:Cross(g)) end
            end
            -- v21 (« l impact n es pas beau », pistes A + B) : couches du jeu recopiees, tournees autour de la verticale (ADAPTATION de
            -- disposition et d'echelle, aucun asset ajoute)
            local function Tourne(n, lacet, ech)
                local gg = Vector(g)
                gg:Rotate(Angle(0, lacet, 0))
                local p = self:CreerNom("arkaia_storm_raikage_impact_" .. n, self.sol + Vector(0, 0, 4), ech)
                if p then p:SetControlPointOrientation(0, d, gg, d:Cross(gg)) end
            end
            -- A : eventail de faisceaux 3 fois plus large (thd05 + jets exp03 du jeu et leurs halos), a -40 et +40 degres, x1,3
            for _, lacet in ipairs({ -45, 45 }) do      -- v24 : faisceaux seuls (halos _glare retires = flou), echelle v22 x1,3 ; -20/+20 retires
                for _, n in ipairs({ "a_gerbe_g0", "a_gerbe_g2", "a_gerbe_g7", "a_gerbe_g9", "a_gerbe_g10", "a_gerbe_g11" }) do
                    Tourne(n, lacet, ECH_G * 1.3 * K_FAIS)
                end
            end
            -- B : bande sombre au sol tout autour (murs exp02 + debris + fumee smk02 du jeu, eclairs au sol thd_obj02), a 90 / 180 / 270 degres
            for _, lacet in ipairs({ 60, 120, 180, 240, 300 }) do      -- v23 : 3 -> 5 directions
                for _, n in ipairs({ "a_gerbe_g1", "a_gerbe_g3", "eclairs_sol" }) do
                    Tourne(n, lacet, ECH_G * 1.3 * K_IMP)
                end
            end
            -- flash du jeu (hit02, petit flash de coup) agrandi au point de chute : il couvre la disparition du dragon (ADAPTATION d'echelle)
            for _, n in ipairs({ "a_gerbe_g8" }) do      -- v24b : halo g8_glare retire (tache blanche floue au centre)
                local p = self:CreerNom("arkaia_storm_raikage_impact_" .. n, self.sol + Vector(0, 0, 250), ECH_G * 4)
                if p then p:SetControlPointOrientation(0, d, g, d:Cross(g)) end
                self:CreerNom("arkaia_storm_raikage_impact_" .. n, self.sol + Vector(0, 0, 250), ECH_G * 4)      -- meme flash, face au lanceur (orientation du jeu : Ay frappe depuis l'avant)
            end
            -- lueur : halos _glare du jeu superposes 2 fois de plus (REGLAGE A LA MAIN : GMod n'a pas la lueur plein ecran du jeu)
            for _ = 1, 0 do      -- v24 : 2 -> 0 (halos = masse floue entouree par l user) ; v23 : 4 -> 2 (fluidite : 18 systemes de moins ; le bloom v23 du post-process donne la lueur)
                for _, n in ipairs({ "a_gerbe_g0_glare", "a_gerbe_peau0_glare", "a_gerbe_peau1_glare", "a_gerbe_peau2_glare", "a_gerbe_g2_glare", "a_gerbe_g7_glare", "a_gerbe_g9_glare", "a_gerbe_g10_glare", "a_gerbe_g11_glare" }) do
                    local p = self:CreerNom("arkaia_storm_raikage_impact_" .. n, self.sol + Vector(0, 0, 4), ECH_G * K_IMP)
                    if p then p:SetControlPointOrientation(0, d, g, d:Cross(g)) end
                end
            end
            self.lum_fin = CurTime() + 1.1
        end
        local function HEclairs(liste)      -- v25 R1 : reseau d'eclairs au sol de l'explosion du Kirin de Storm (clip 17,1-17,7 s), repere v3
            local ech = 0.05
            local pos = self.sol + Vector(64, -334, 1291) * (ech / 0.0314)
            self.h_ps = self.h_ps or {}
            for _, n in ipairs(liste) do
                local p = self:CreerNom("arkaia_storm_kirin_h_eclairs_" .. n, pos, ech)
                if p then self.h_ps[#self.h_ps + 1] = p end
            end
        end
        if u >= T_IMPACT - 1.4 and not self.h_tot_ok then      -- g0, g2-g5 apparaissent 1,4 s apres leur depart : lances avant pour s'allumer au contact
            self.h_tot_ok = true
            -- v28c : reseau h_eclairs RETIRE : g0 porte a la fois le reseau au sol et un voile cyan translucide dans le ciel (inseparables, test s28b) ; g2-g5 quasi invisibles (thd03). MANQUANT.
            -- v28b : g0 retire (voile cyan translucide dans le ciel 0 a +0,75 s, test s28a)
        end
        if u >= T_IMPACT and not self.h_ok then
            self.h_ok = true
            -- v28 : groupe du contact (g1, peau0, peau1) RETIRE (aplat blanc geant a +0,02 s, relecteur v27) ; v25b : g6-g9 retires (panneau 1efc_board01 : nappe translucide et bande floue dans le ciel, test s25a)
        end
        if u >= T_IMPACT + 0.9 and self.h_ps and not self.h_fin then      -- v28 : reseau du groupe lance en avance garde ~0,9 s comme dans Storm (relecteur v27) ; v27 : 0,55 -> 0,25 (relecteur v26 : bandes, panneau et demi-ecran blanc entre +0,45 et +0,65 s)      -- v26 : le reseau au sol s'eteint (Storm : ~1 s au total, ici lance 1,4 s avant)
            self.h_fin = true
            for _, p in ipairs(self.h_ps) do if p:IsValid() then p:StopEmissionAndDestroyImmediately() end end
        end
        if u >= T_IMPACT + 0.3 and not self.vague2_ok then      -- v23 : 2e vague de la gerbe (memes systemes du jeu, tournee de 25 degres) : l'explosion dure et s'epaissit
            self.vague2_ok = true
            local g, d = -self.ang:Right(), Vector(0, 0, 1)
            for _, lacet in ipairs({ 25, -65, 115 }) do
                local gg = Vector(g)
                gg:Rotate(Angle(0, lacet, 0))
                for _, n in ipairs({ "arkaia_storm_raikage_impact_gerbe", "arkaia_storm_raikage_impact_a_gerbe_g0", "arkaia_storm_raikage_impact_a_gerbe_g7", "arkaia_storm_raikage_impact_a_gerbe_g10" }) do
                    if lacet == 25 or n ~= "arkaia_storm_raikage_impact_gerbe" then
                        local p = self:CreerNom(n, self.sol + Vector(0, 0, 4), ECH_G * K_FAIS * (lacet == 25 and 1 or 1.1))      -- v24 : x1,5 -> x1,0
                        if p then p:SetControlPointOrientation(0, d, gg, d:Cross(gg)) end
                    end
                end
            end
        end
        if u >= T_IMPACT and not self.impact_ok then      -- impact : eclairs du jeu au sol + flash devant l'oeil
            self.impact_ok = true
            self:Creer("impact")
            if EyePos():DistToSqr(self.sol) <= PORTEE_FLASH * PORTEE_FLASH then self:Creer("orb_flash", EyePos() + EyeAngles():Forward() * 20) end
            self:ImpactSol()      -- effets du jeu pour ce dragon (P_WEP_Eff_D28Dragon_End / Attack)
            self.arene, self.n_arene = {}, 0
            for _ = 1, 0 do      -- salve d'eclairs a l'impact, dans toute la zone (famille de foudre Raiton)
                local a0, d0 = R() * math.pi * 2, math.sqrt(R()) * R_ARENE
                local bas = Sol(self.sol + Vector(math.cos(a0) * d0, math.sin(a0) * d0, 0))
                self:Creer("orb_decharge", bas + Vector((R() - 0.5) * 300, (R() - 0.5) * 300, NUAGE - 150), bas)
            end
            for k = 1, N_ARENE do
                local a, dd = R() * math.pi * 2, math.sqrt(R()) * R_ARENE
                self.arene[k] = { dt = (k - 1) / N_ARENE * D_ARENE, x = math.cos(a) * dd, y = math.sin(a) * dd }
            end
        end
        while self.arene and self.n_arene < #self.arene and u >= T_IMPACT + self.arene[self.n_arene + 1].dt do      -- eclairs du jeu au sol, dans la zone
            self.n_arene = self.n_arene + 1
            local k = self.arene[self.n_arene]
            self:CreerDecor("are_eclair_arene", self.n_arene == 1 and self.sol or Sol(self.sol + Vector(k.x, k.y, 0)))
            do      -- v25 R5 : un grand eclair a chaque eclair d'arene (la colonne end00 ne s'affiche pas : maillage couche) ; grands eclairs du ciel au sol dans la zone (famille de foudre Raiton, systeme orb_decharge)
                local bas = Sol(self.sol + Vector(k.x, k.y, 0))
                self:CreerDecor("orb_decharge", bas + Vector((R() - 0.5) * 300, (R() - 0.5) * 300, NUAGE - 150), bas)
            end
        end
        self:Eclatement(u)
        self:Voiles(u)
        if self.lum_fin and CurTime() < self.lum_fin then      -- lumiere de l'impact
            local lp = self.sol + Vector(0, 0, 300)
            local taille = RayonLumiere(EyePos():Distance(lp))  -- 08/12 : rayon selon la distance du spectateur (voir RayonLumiere)
            local d = taille and DynamicLight(self:EntIndex())
            if d then
                d.pos = lp
                d.r, d.g, d.b = 110, 190, 255
                d.brightness = 10
                d.Decay = 1500
                d.Size = taille
                d.DieTime = CurTime() + 0.25
            end
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        -- 05/12 (banc) : les gerbes ps_imp (SetShouldDraw false) ne sont dessinees que par le crochet de l'entite, retire avec
        -- elle : invisibles des maintenant, elles ne finissaient jamais (2 systemes vivants de plus a chaque lancer)
        for _, p in ipairs(self.ps_imp or {}) do if p:IsValid() then p:StopEmissionAndDestroyImmediately() end end
        for _, p in pairs(self.ps or {}) do if p and p:IsValid() then p:StopEmission() end end
        for _, m in pairs(self.cm or {}) do if m and IsValid(m) then m:Remove() end end
    end
    return
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate.mdl")
    self:DrawShadow(false)
    self:SetSolid(SOLID_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self:SetMoveType(MOVETYPE_NONE)
end

-- debut = debut de la descente ; avant = direction lanceur -> cible
function ENT:Lancer(centre, debut, graine, avant)
    self:SetNWVector("ArkCentre", centre)
    self:SetNWVector("ArkAvant", avant or Vector(1, 0, 0))
    self:SetNWInt("ArkGraine", graine)
    self:SetNWFloat("ArkDebut", debut)
end

