-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_hiden.lua
-- Suiton (Arkaia) : Furie du Dragon Aqueux du HIDEN = Suiton_11 de la reference tel que porte dans ark_natures (voir lua\ark_suiton\techniques\hiden.lua).
-- Une entite par lancer, posee au point vise (tPos). SERVEUR = mecanique d'origine :
--   sphere (centre tPos + 500 cm, rayon 2 500 cm, 8 s) touchee a 30 Hz, 500 ms d'attente par cible :
--     phase 1 (0 -> 3,3 s) : 1re touche = projection verticale (2 200 cm/s) puis gel en l'air 1 s apres ; touches suivantes = 10 + gerbe ;
--     3,3 -> 3,8 s : aucune touche ; 3,8 s : les projetes s'ecrasent a leur point de depart en 0,4 s (20 degats), puis etourdis 1 s ;
--     3,8 -> 8 s : 10 degats / 500 ms dans la sphere ;
--   sons (Tsunami, eclaboussures toutes les 0,2 s, Cataracte + rugissement a 1,8 s, Incantation a 3,3 s, Explosion a 4,2 s), secousses.
-- CLIENT = memes systemes et meme dragon, MATIERE en DA Suiton pc8 (arkaia_shda_* ; arkaia_shav_* = origine, banc seulement) :
--   Start (0 s, 8 s, CP10 = vue), Explosion (+11 000 cm, 3,3 s, 2 s), dragon D28 (3,3 -> 4,3 s, de +11 000 cm au point, Rotator(0, 0, 75),
--   attackloop), traînee (ActiveTrail, attachee au dragon (0 ; 253,7 ; -92,3) cm, (0, 0, -160)), impact NS_Suiton_Rang_S_plus_ (3,8 s, 8 s),
--   sol (4,3 s, 3 s) ; arret d'emission a nTime, effacement 4 s plus tard (TRAINE du runtime) ; traînee effacee avec le dragon.
--   DRAGON en DA : corps = modele D28 (GPU, peau Suiton remappee pc8, oeil / crocs / ecailles de la planche d'origine) ; par-dessus, sur le
--   maillage SKINNE en Lua (util.GetModelMeshes + matrices d'os) : volutes pc8 (VTF pinceau_a de la Prison validee) qui coulent de la tete
--   vers la queue, bord Fresnel cyan clair et halo cyan en coque 3D gonflee le long des normales (aucun sprite face camera).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Furie du Dragon Aqueux (Suiton Hiden)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

local TRAINE = 4
-- 09/12 (FPS) : coupe-circuit des surcouches du dragon en quads, a la console (1 = quads, meme image ; 0 = triangles comme avant)
local CV_QUADS = CreateConVar("ark_nv2_hiden_quads", "1", { FCVAR_REPLICATED }, "Suiton Hiden : surcouches du dragon emises en quads (1, meme image) ou en triangles comme avant (0)", 0, 1)
-- 09/12 (FPS) : coupe-circuit des os du dragon lus une fois par dessin, sans tables jetees (1 = meme image ; 0 = comme avant)
local CV_OS = CreateConVar("ark_nv2_hiden_os", "1", { FCVAR_REPLICATED }, "Suiton Hiden : os du dragon lus une fois par dessin sans dechets (1, meme image) ou comme avant (0)", 0, 1)

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Vector", 0, "Point")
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

-- ============================================================= client
if CLIENT then
    local H
    local actifs = {}

    local function Vue(p)
        local o, a = EyePos(), EyeAngles()
        p:SetControlPoint(10, o)
        p:SetControlPointOrientation(10, a:Forward(), a:Right(), a:Up())
    end
    -- V2 (28/11, banc : forme geante rouge / verte dans le ciel) : les parties hautes du sort (explosion a +11 000 cm, chapeau de la
    -- colonne a +10 000 cm) entrent dans le volume du CIEL 3D de la map (gm_flatgrass au banc, et toute map a ciel 3D) ; le moteur les
    -- redessinait alors aussi dans la passe du ciel 3D, agrandies x16 et decalees (diagnostic : disparait avec r_3dsky 0). Correctif :
    -- les systemes du Hiden ne se dessinent plus seuls (SetShouldDraw false) ; ils sont dessines une fois par vue normale, du plus loin
    -- au plus proche (meme tri que le moteur), jamais dans les passes du ciel ni de profondeur. Systemes, timing et matiere inchanges.
    local dessin = {}                   -- [systeme] = position (tri par distance)
    local function Creer(nom, pos, ang)
        local p = CreateParticleSystemNoEntity(nom, pos, ang or angle_zero)
        if not (p and p:IsValid()) then return nil end
        local a = ang or angle_zero
        p:SetControlPoint(0, pos)
        p:SetControlPointOrientation(0, a:Forward(), a:Right(), a:Up())
        Vue(p)
        if p.SetShouldDraw and p.Render then
            p:SetShouldDraw(false)
            dessin[p] = pos
        end
        return p
    end
    hook.Add("PostDrawTranslucentRenderables", "ArkSuitonHiden_Particules", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d then return end
        if next(dessin) == nil and next(actifs) == nil then return end      -- Arkaia : rien a dessiner (mode 0, aucun Hiden en cours)
        local o, liste = EyePos(), {}
        for p, pos in pairs(dessin) do
            if p:IsValid() then liste[#liste + 1] = { p, pos:DistToSqr(o) } else dessin[p] = nil end
        end
        for e in pairs(actifs) do                          -- V3 : gouttes pc8 (une entree par sort, triee avec les systemes)
            if IsValid(e) and e.gouttes and #e.gouttes > 0 then liste[#liste + 1] = { e, e:GetPoint():DistToSqr(o), true } end
        end
        if #liste == 0 then return end
        table.sort(liste, function(x, y) return x[2] > y[2] end)
        local V = ARK_NV2_VUE                              -- 08/12 : vue de cette passe pour le rejet des gouttes (ark_nv2/cl_vue.lua)
        if V then V.Maj() end
        for _, x in ipairs(liste) do
            if x[3] then x[1]:DessinerGouttes() else x[1]:Render() end
        end
        if V then V.Fin() end
    end)

    -- systemes poses au point vise : instant (s apres le lancer), duree d'emission nTime (s), hauteur (u), vue (CP10)
    local PROG = {
        { cle = "start", t = 0, n = 8, z = 10, vue = true },
        { cle = "explosion", t = 3.3, n = 2, z = 11000 },
        { cle = "impact", t = 3.8, n = 8, z = 0 },
        { cle = "sol", t = 4.3, n = 3, z = 0 },
    }

    -- ---------------------------------------------------------------- V3 : GOUTTES pc8
    -- Toshi sur la V2 : « les goutes qui monte vers le haut ... pas belle et de mauvaise qualitee ». Les systemes de gouttes, de pluie
    -- inversee et d'eclats qui s'elevent (sprites flous etires, planches basse definition, ellipses plates) n'emettent plus dans le
    -- PCF DA (outils\convertir_hiden_da.py : COUPES). Ils sont REJOUES ici avec LEURS valeurs (memes instants, cadences, rafales,
    -- positions, vitesses, gravite, freinage par image, durees de vie) par de vraies gouttes nettes : planche 512 x 256 sans
    -- compression (materials\ark_sh_da\gouttes\goutte_pc8, outils\gouttes_pc8.py) : volume, bas plus sombre, bord cyan brillant,
    -- reflet blanc net, halo doux. Goutte ronde (lente) ou en larme orientee dans le sens du mouvement (rapide), taille = la goutte
    -- dessinee dans la case du sprite d'origine. test002 / test003 (eclairs de 0,03 s) : retires sans remplacement.
    local MAT_GOUTTE = Material("ark_sh_da/gouttes/goutte_pc8")
    local function Dir(bx, by, bz, absz)                 -- direction de « Position Within Sphere Random » (biais, |z|)
        local x, y, z, l
        repeat
            x, y, z = math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1)
            l = x * x + y * y + z * z
        until l <= 1 and l > 1e-4
        x, y, z = x * bx, y * by, z * bz
        if absz then z = math.abs(z) end
        l = math.sqrt(x * x + y * y + z * z)
        if l < 1e-4 then return Vector(0, 0, 1) end
        return Vector(x / l, y / l, z / l)
    end
    local function Boite(ax, ay, az, bx, by, bz) return Vector(math.Rand(ax, bx), math.Rand(ay, by), math.Rand(az, bz)) end
    local Z0 = Vector(0, 0, 0)
    -- racine (PROG), rafales { t, n }, emission continue { t, duree (nil = jusqu'a l'arret de la racine), cadence }, vie, rayon de la
    -- goutte (u), naissance (decalage, vitesse), gravite, freinage (par image a 60 i/s), jet = traînee de gouttelettes
    local GOUTTES = {
        { nom = "start__rize000", racine = "start", rafales = { { 0.85, 1 } }, cont = { 0.85, 1.48, 20 }, vie = { 0.7, 0.7 }, r = { 24, 48 },
          naitre = function() local d = Dir(0.97, 1, 0.91) return Vector(4.98, 1.65, 5207.2) + d * math.Rand(24.1, 146.5), d * 3883 end,
          g = Z0, drag = 0.26 },
        { nom = "start__rize003", racine = "start", rafales = { { 1.55, 1 } }, cont = { 1.55, 1.48, 20 }, vie = { 0.7, 0.7 }, r = { 48, 96 },
          naitre = function() local d = Dir(0.89, 0.97, 1) return Vector(-3.47, -1.68, 5224.5) + d * math.Rand(59.7, 321.1), d * 7766 end,
          g = Z0, drag = 0.26 },
        { nom = "start__fo002", racine = "start", rafales = { { 0.02, 1 } }, cont = { 0.02, 2.98, 50 }, vie = { 0.5, 0.8 }, r = { 4, 15 },
          naitre = function() return Boite(-936.2, -965.4, -4.2, 936.2, 965.4, 4.2) + Vector(32.4, 66.7, 3.1),
              Boite(-96.4, -96.9, 463.8, 90.7, 93, 471.5) end,
          g = Vector(-116.5, -96.1, -826.3), drag = 0 },
        { nom = "start__fo003", racine = "start", rafales = { { 0.07, 1 } }, cont = { 0.07, 2.97, 15 }, vie = { 0.5, 0.8 }, r = { 5, 18 },
          naitre = function() return Boite(-952.7, -1064.4, -2.2, 952.7, 1064.4, 2.2) + Vector(79.1, 173.2, 317.3),
              Boite(-89.6, -91.2, 241.3, 89.5, 88.1, 251.2) end,
          g = Vector(-272.2, -194.7, -129.3), drag = 0 },
        { nom = "start__empty000", racine = "start", rafales = { { 0.2, 1 } }, cont = { 0.2, 2.3, 5 }, vie = { 1, 1 }, r = { 30, 38 },
          naitre = function() return Boite(-332.1, -343.4, -20.4, 332.1, 343.4, 20.4) + Vector(-0.53, 7.01, -1335),
              Boite(-2128.4, -2012.4, 475.8, 1659.6, 1745, 2301.8) end,
          g = Vector(1136.5, 363.4, 12167.2), drag = 0.05, jet = true },
        { nom = "start__fo000", racine = "start", cont = { 0.23, 3.77, 96.2 }, vie = { 0.3, 0.5 }, r = { 8, 30 }, depuis_jet = true,
          naitre = function() return Z0, Boite(-46.7, -48, 78.5, 42.1, 46.8, 227.8) end,
          g = Vector(0, 0, -9077.3), drag = 0.01 },
        { nom = "_s_plus___fo000", racine = "impact", rafales = { { 3.7, 1000 }, { 7.67, 1000 } }, vie = { 0.3, 0.6 }, r = { 2, 9 },
          naitre = function() local d = Dir(0.16, 0.15, 1)
              return Boite(-305.4, -299.9, -1950.8, 305.4, 299.9, 1950.8) + Vector(-6.8, 18.4, 335.7), d * math.Rand(8211.9, 12633.7) end,
          g = Vector(0, 0, -13298.6), drag = 0.15 },
        { nom = "_s_plus___fo001", racine = "impact", rafales = { { 3.7, 250 } }, vie = { 0.3, 0.6 }, r = { 3.5, 25 },
          naitre = function() local d = Dir(0.15, 0.15, 1)
              return Boite(-293.5, -290.8, -1984, 293.5, 290.8, 1984) + Vector(-14, 1.35, 1890.7), d * math.Rand(8309.1, 10629.2) end,
          g = Vector(0, 0, -13298.7), drag = 0.15 },
        { nom = "_s_plus___ob014", racine = "impact", rafales = { { 3.7, 500 } }, vie = { 1, 1 }, r = { 7, 35 },
          naitre = function() local d = Dir(1, 1, 1, true) return Vector(1.68, -45.27, 1838.2), d * math.Rand(2181.1, 4495.2) end,
          g = Vector(0, 0, -9322.8), drag = 0 },
        { nom = "floor_s_plus___ob000", racine = "sol", rafales = { { 0, 1 } }, cont = { 0, nil, 199.2 }, vie = { 0.15, 0.4 }, r = { 20, 33 },
          naitre = function() return Boite(-1771.3, -1720.8, -10.5, 1771.3, 1720.8, 10.5) + Vector(-78.95, 37.29, 323.2),
              Boite(0, 0, 19695.6, 0, 0, 22650) end,
          g = Z0, drag = 0.26 },
    }
    local RACINES = {}
    for _, s in ipairs(PROG) do RACINES[s.cle] = s end
    local MAX_GOUTTES = 3000

    function ENT:NaitreGoutte(spec, base)
        if #self.gouttes >= MAX_GOUTTES then return end
        local off, vel = spec.naitre()
        local pos = base + off
        if spec.depuis_jet then                            -- enfants d'empty000 : nes sur une tete de jet vivante
            local jets = {}
            for _, g in ipairs(self.gouttes) do if g.jet then jets[#jets + 1] = g end end
            if #jets == 0 then return end
            pos = Vector(jets[math.random(#jets)].p)
        end
        self.gouttes[#self.gouttes + 1] = { p = pos, v = vel, age = 0, vie = math.Rand(spec.vie[1], spec.vie[2]),
            r = math.Rand(spec.r[1], spec.r[2]), g = spec.g, drag = spec.drag, jet = spec.jet, hist = spec.jet and {} or nil }
    end

    function ENT:Gouttes(u, P)
        self.gouttes = self.gouttes or {}
        self.gEm = self.gEm or {}
        local dt = math.Clamp(u - (self.gU or u), 0, 0.1)
        self.gU = u
        if not H.Avant() then
            for i, spec in ipairs(GOUTTES) do
                local R = RACINES[spec.racine]
                local tau = u - R.t                            -- temps du systeme d'origine
                if tau >= 0 and tau < R.n then
                    local base = P + Vector(0, 0, R.z * H.S)
                    local em = self.gEm[i] or { n = 0, faites = {} }
                    self.gEm[i] = em
                    for k, rf in ipairs(spec.rafales or {}) do
                        if not em.faites[k] and tau >= rf[1] then
                            em.faites[k] = true
                            for _ = 1, rf[2] do self:NaitreGoutte(spec, base) end
                        end
                    end
                    local c = spec.cont
                    if c and tau >= c[1] then
                        local fin = c[2] and (c[1] + c[2]) or R.n
                        local cible = math.floor((math.min(tau, fin) - c[1]) * c[3])
                        while em.n < cible do em.n = em.n + 1 self:NaitreGoutte(spec, base) end
                    end
                end
            end
        end
        -- mouvement (Movement Basic : gravite, freinage applique a chaque image du banc / du jeu a 60 i/s)
        -- Arkaia 04/12 (optimisation) : meme calcul, sur place (g.p et g.v sont propres a chaque goutte) : 5 Vector de moins par goutte
        -- et par image (jusqu'a 3000 gouttes).
        local G = self.gouttes
        -- Arkaia 08/12 (optimisation FPS) : boite des gouttes vivantes (positions apres ce pas et traînees des jets) et plus gros
        -- rayon, tenues ICI, seul endroit ou elles bougent : DessinerGouttes rejette tout le lot s'il est hors du champ prudent.
        local x0, y0, z0, x1, y1, z1, rm = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge, 0
        for i = #G, 1, -1 do
            local g = G[i]
            g.age = g.age + dt
            if g.age >= g.vie then
                table.remove(G, i)
            else
                local v, gg, p = g.v, g.g, g.p
                local vx, vy, vz = v:Unpack()
                vx, vy, vz = vx + gg.x * dt, vy + gg.y * dt, vz + gg.z * dt
                if g.drag > 0 then
                    local d = (1 - g.drag) ^ (dt * 60)
                    vx, vy, vz = vx * d, vy * d, vz * d
                end
                v:SetUnpacked(vx, vy, vz)
                local px, py, pz = p:Unpack()
                px, py, pz = px + vx * dt, py + vy * dt, pz + vz * dt
                p:SetUnpacked(px, py, pz)
                if g.hist then
                    table.insert(g.hist, Vector(g.p))
                    if #g.hist > 12 then table.remove(g.hist, 1) end
                    for _, h in ipairs(g.hist) do
                        local hx, hy, hz = h:Unpack()
                        if hx < x0 then x0 = hx end if hx > x1 then x1 = hx end
                        if hy < y0 then y0 = hy end if hy > y1 then y1 = hy end
                        if hz < z0 then z0 = hz end if hz > z1 then z1 = hz end
                    end
                end
                if px < x0 then x0 = px end if px > x1 then x1 = px end
                if py < y0 then y0 = py end if py > y1 then y1 = py end
                if pz < z0 then z0 = pz end if pz > z1 then z1 = pz end
                if g.r > rm then rm = g.r end
            end
        end
        -- quad d'une goutte : coins a au plus r x (e + 1) <= 3,4 r de sa position (e <= 2,4 ; axes unitaires ou plus courts)
        local s = self.gS or {}
        self.gS = s
        if #G > 0 then
            local hx, hy, hz = (x1 - x0) * 0.5, (y1 - y0) * 0.5, (z1 - z0) * 0.5
            s[1], s[2], s[3], s[4] = x0 + hx, y0 + hy, z0 + hz, math.sqrt(hx * hx + hy * hy + hz * hz) + rm * 3.4 + 1
        else
            s[4] = nil
        end
    end

    -- Arkaia 04/12 (optimisation) : memes quads, dans le meme ordre, calcules en nombres (avant : une table et ~16 Vector par goutte
    -- et par image, jusqu'a 3000 gouttes : ~50 000 objets par image, ramasse-miettes et chutes d'images). Tableaux recycles.
    local QP, QV, QR, QA = {}, {}, {}, {}
    local EPS = 1.192092896e-07                               -- Vector:Normalize divise par (longueur + FLT_EPSILON)
    -- 06/12 (passe 3) : mesh.Position(x, y, z) en nombres (meme flottant que par un Vector tampon, un appel C de moins par sommet)
    local function Sommet(x, y, z, u, v, a)
        mesh.Position(x, y, z) mesh.TexCoord(0, u, v) mesh.Color(255, 255, 255, a) mesh.AdvanceVertex()
    end
    function ENT:DessinerGouttes()
        local G = self.gouttes
        if not G or #G == 0 then return end
        local V, s = ARK_NV2_VUE, self.gS                 -- 08/12 : lot entier hors du champ prudent (boite tenue par Gouttes)
        if V and s and s[4] and V.Hors(s[1], s[2], s[3], s[4]) then return end
        local o = EyePos()
        local haut = EyeAngles():Up()
        local ox, oy, oz = o:Unpack()
        local hx, hy, hz = haut:Unpack()
        -- liste des quads : position, vitesse, rayon, alpha
        local n = 0
        for _, g in ipairs(G) do
            local k = g.age / g.vie
            local f = math.Clamp(0.45 + k / 0.15 * 0.55, 0.45, 1) * (k > 0.75 and (1 - (k - 0.75) / 0.25 * 0.45) or 1)
            local a = 255 * math.Clamp(k / 0.06, 0, 1) * (k > 0.7 and math.Clamp(1 - (k - 0.7) / 0.3, 0, 1) or 1)
            if a > 2 then
                n = n + 1
                QP[n], QV[n], QR[n], QA[n] = g.p, g.v, g.r * f, a
                if g.hist then                                -- jet : traînee de gouttelettes nettes derriere la tete
                    local nh = #g.hist
                    for j = 1, 4 do
                        local hp = g.hist[nh - j * 2]
                        if hp then
                            n = n + 1
                            QP[n], QV[n], QR[n], QA[n] = hp, g.v, g.r * f * (0.78 ^ j), a * (0.88 ^ j)
                        end
                    end
                end
            end
        end
        for k = n + 1, #QP do QP[k], QV[k] = nil, nil end     -- pas de reference gardee sur des gouttes mortes
        if n == 0 then return end
        render.SetMaterial(MAT_GOUTTE)
        local i = 1
        while i <= n do
            local m = math.min(n - i + 1, 2000)
            mesh.Begin(MATERIAL_QUADS, m)
            for k = i, i + m - 1 do
                local px, py, pz = QP[k]:Unpack()
                local vx, vy, vz = QV[k]:Unpack()
                local r, a = QR[k], QA[k]
                local zx, zy, zz = ox - px, oy - py, oz - pz
                local l = math.sqrt(zx * zx + zy * zy + zz * zz) + EPS
                zx, zy, zz = zx / l, zy / l, zz / l
                local d = vx * zx + vy * zy + vz * zz
                local dx, dy, dz = vx - zx * d, vy - zy * d, vz - zz * d
                local sp = math.sqrt(dx * dx + dy * dy + dz * dz)
                local u0, e = 0, 1
                if sp > 400 then
                    dx, dy, dz = dx / sp, dy / sp, dz / sp      -- rapide : larme dans le sens du mouvement, un peu allongee
                    u0, e = 0.5, 1 + math.min((sp - 400) / 3000, 1.4)
                else
                    local hd = hx * zx + hy * zy + hz * zz      -- lente : ronde, reflet toujours en haut a gauche
                    dx, dy, dz = hx - zx * hd, hy - zy * hd, hz - zz * hd
                    local ld = math.sqrt(dx * dx + dy * dy + dz * dz) + EPS
                    dx, dy, dz = dx / ld, dy / ld, dz / ld
                end
                local rx, ry, rz = dy * zz - dz * zy, dz * zx - dx * zz, dx * zy - dy * zx      -- vd:Cross(vz)
                local re = r * e
                local Hx, Hy, Hz = px + dx * re, py + dy * re, pz + dz * re
                local Bx, By, Bz = px - dx * r, py - dy * r, pz - dz * r
                local tx, ty, tz = rx * r, ry * r, rz * r
                Sommet(Hx + tx, Hy + ty, Hz + tz, u0 + 0.5, 0, a)
                Sommet(Hx - tx, Hy - ty, Hz - tz, u0, 0, a)
                Sommet(Bx - tx, By - ty, Bz - tz, u0, 1, a)
                Sommet(Bx + tx, By + ty, Bz + tz, u0 + 0.5, 1, a)
            end
            mesh.End()
            i = i + m
        end
    end

    function ENT:InitClient()
        H = H or (ARK_SUITON and ARK_SUITON.HIDEN)
        self.sys = {}
        actifs[self] = true
    end

    function ENT:Draw() end

    function ENT:Think()
        H = H or (ARK_SUITON and ARK_SUITON.HIDEN)
        local t0 = self:GetT0()
        if not H or not t0 or t0 <= 0 then return end
        local u = CurTime() - t0
        local P = self:GetPoint()
        local pre = H.Prefixe()
        self.sys = self.sys or {}
        self:Gouttes(u, P)                                 -- V3 : gouttes pc8 (memes instants que les systemes coupes)
        for _, s in ipairs(PROG) do
            local st = self.sys[s.cle]
            if not st and u >= s.t and u < s.t + s.n + TRAINE then
                st = { p = Creer(pre .. H.SYS[s.cle], P + Vector(0, 0, s.z * H.S), angle_zero) or false }
                self.sys[s.cle] = st
            end
            if st and st.p and st.p:IsValid() then
                if s.vue then Vue(st.p) end
                if not st.arret and u >= s.t + s.n then st.arret = true st.p:StopEmission() end
                if u >= s.t + s.n + TRAINE then st.p:StopEmissionAndDestroyImmediately() st.p = false end
            end
        end
        -- traînee du dragon (ActiveTrail) : attachee au dragon, effacee avec lui a 4,3 s
        if u >= H.PHASE1 and u < H.PHASE1 + 1 then
            local pos, ang = self:PoseDragon(u)
            local tp, ta = LocalToWorld(Vector(0, -253.717 * H.S, -92.345 * H.S), Angle(0, 0, -160), pos, ang)
            if self.trail == nil then self.trail = Creer(pre .. H.SYS.trail, tp, ta) or false end
            if self.trail and not self.trail:IsValid() then self.trail = false end   -- detruite par le moteur
            if self.trail then
                self.trail:SetControlPoint(0, tp)
                self.trail:SetControlPointOrientation(0, ta:Forward(), ta:Right(), ta:Up())
                if dessin[self.trail] then dessin[self.trail] = tp end
            end
        elseif u >= H.PHASE1 + 1 then
            if self.trail and self.trail:IsValid() then self.trail:StopEmissionAndDestroyImmediately() end
            self.trail = false
            if IsValid(self.dragon) then self.dragon:Remove() end
        end
        -- gerbes des touches (NS_Water_Jet_Impact_Large, nTime 2) et fumees d'atterrissage
        for i = #(self.gerbes or {}), 1, -1 do
            local g = self.gerbes[i]
            if not g.arret and CurTime() >= g.fin then g.arret = true if g.p:IsValid() then g.p:StopEmission() end end
            if CurTime() >= g.fin + TRAINE then
                if g.p:IsValid() then g.p:StopEmissionAndDestroyImmediately() end
                table.remove(self.gerbes, i)
            end
        end
        self:SetNextClientThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        actifs[self] = nil
        for _, st in pairs(self.sys or {}) do if st.p and st.p:IsValid() then st.p:StopEmissionAndDestroyImmediately() end end
        if self.trail and self.trail:IsValid() then self.trail:StopEmissionAndDestroyImmediately() end
        for _, g in ipairs(self.gerbes or {}) do if g.p:IsValid() then g.p:StopEmissionAndDestroyImmediately() end end
        if IsValid(self.dragon) then self.dragon:Remove() end
    end

    -- Blueprint(tPos + 11 000 cm, Rotator(0, 0, -105 + 180)) ; TranslateTo(tPos, 1) lineaire
    function ENT:PoseDragon(u)
        local k = math.Clamp(u - H.PHASE1, 0, 1)
        return self:GetPoint() + Vector(0, 0, H.HAUT_DRAGON * (1 - k)), Angle(0, 0, 75)
    end

    -- ---------------------------------------------------------------- dragon
    -- donnees du maillage (une fois) : sommets uniques (position, normale, os, poids), triangles, coordonnees cylindriques de pose
    -- (S = le long du corps, A = angle autour de l'axe Y), classe tete / corps
    -- Arkaia 04/12 (optimisation) : preparee pendant les signes (ark_nv2/cl_prechauffe.lua), plus a la 1re image du dragon (155 ms).
    -- Les deux modeles (DA, avant) ont le meme maillage.
    -- Arkaia 05/12 (optimisation) : ce calcul (~100 ms de Lua apres les 28 ms de GetModelMeshes) tenait en UNE image au debut des
    -- signes. Il est decoupe : la prechauffe recoit une coroutine et la reprend a chaque image, ~1 ms par tranche. Memes calculs,
    -- dans le meme ordre, donc memes donnees ; si le dragon apparait avant la fin, ARK_SUITON_HIDEN_DONNEES finit le reste d'un coup.
    ARK_NV2_PRECHAUFFE_FN = ARK_NV2_PRECHAUFFE_FN or {}
    ARK_NV2_PRECHAUFFE_FN.nv2_suiton_hiden_dragon = function()
        local h = ARK_SUITON and ARK_SUITON.HIDEN
        if h then return ARK_SUITON_HIDEN_DONNEES_CO((h.Avant and h.Avant()) and h.MDL_AVANT or h.MDL_DA) end
    end
    local MD, CO
    local TRANCHE = 0.001
    local Construire
    function ARK_SUITON_HIDEN_DONNEES(mdl)
        if CO then                                         -- commence pendant les signes : fini maintenant, d'un coup
            local co = CO
            CO = nil
            while coroutine.status(co) ~= "dead" do
                local ok, err = coroutine.resume(co)
                if not ok then ErrorNoHalt("[ArkSuiton] Hiden : " .. tostring(err) .. "\n") break end
            end
        end
        if MD ~= nil then return MD end
        MD = false
        Construire(mdl)
        return MD
    end
    -- version decoupee pour la prechauffe : rend la coroutine a reprendre (nil si deja fait ou en cours)
    function ARK_SUITON_HIDEN_DONNEES_CO(mdl)
        if MD ~= nil or CO then return nil end
        CO = coroutine.create(function()
            MD = false
            local t = SysTime()
            Construire(mdl, function()
                if SysTime() - t > TRANCHE then coroutine.yield() t = SysTime() end
            end)
            CO = nil
        end)
        return CO
    end
    Construire = function(mdl, ceder)
        if not util.GetModelMeshes then return end
        local ok, meshes, binds = pcall(util.GetModelMeshes, mdl, 0, 0)
        if not ok or not meshes or not binds then return end
        if ceder then ceder() end
        local idx, n = {}, 0
        local PX, PY, PZ, NX, NY, NZ, VB, VW = {}, {}, {}, {}, {}, {}, {}, {}
        local T = {}
        local k = 0
        for _, m in ipairs(meshes) do
            for _, v in ipairs(m.triangles or {}) do
                if ceder then k = k + 1 if k % 128 == 0 then ceder() end end
                local p, no = v.pos, v.normal or Vector(0, 0, 1)
                local cle = string.format("%.2f %.2f %.2f %.2f %.2f %.2f", p.x, p.y, p.z, no.x, no.y, no.z)
                local i = idx[cle]
                if not i then
                    n = n + 1
                    i = n
                    idx[cle] = i
                    PX[i], PY[i], PZ[i], NX[i], NY[i], NZ[i] = p.x, p.y, p.z, no.x, no.y, no.z
                    local bs, ws = {}, {}
                    for q, w in ipairs(v.weights or {}) do bs[q], ws[q] = w.bone, w.weight end
                    if #bs == 0 then bs[1], ws[1] = 0, 1 end
                    VB[i], VW[i] = bs, ws
                end
                T[#T + 1] = i
            end
        end
        -- matrices de pose (os -> modele inverse), indexees comme les poids (os 0 = racine) ; table 1-indexee : decalee de 1
        local decal = (binds[0] == nil and binds[1] ~= nil) and 1 or 0
        local B, os_ = {}, {}
        local kmin, kmax = math.huge, -math.huge
        for b, bp in pairs(binds) do
            if bp.matrix then
                B[b - decal] = bp.matrix
                os_[#os_ + 1] = b - decal
                kmin, kmax = math.min(kmin, b), math.max(kmax, b)
            end
        end
        print(string.format("[ArkSuiton] Hiden : poses d'os %d a %d (decalage %d)", kmin, kmax, decal))
        if ceder then ceder() end
        -- coordonnees cylindriques de pose : corps le long de +Y (SMD : -151 -> 2 890 u), axe en x = z = 0
        local ymin, ymax = math.huge, -math.huge
        for i = 1, n do ymin, ymax = math.min(ymin, PY[i]), math.max(ymax, PY[i]) end
        local S, A, K = {}, {}, {}
        for i = 1, n do
            if ceder and i % 512 == 0 then ceder() end
            S[i] = (PY[i] - ymin) / math.max(ymax - ymin, 1)
            A[i] = (math.atan2(PX[i], PZ[i]) / (2 * math.pi)) % 1
            K[i] = PY[i] < 120 and 1 or 0                     -- tete (os body01 / Head, y < 120) : volutes legeres
        end
        local nt = #T / 3
        local A1, A2, A3 = {}, {}, {}
        for t = 1, nt do                                      -- couture de l'angle (0 / 1) : coins ramenes du meme cote
            if ceder and t % 512 == 0 then ceder() end
            local a, b, c = A[T[3 * t - 2]], A[T[3 * t - 1]], A[T[3 * t]]
            if math.max(a, b, c) - math.min(a, b, c) > 0.5 then
                if a < 0.5 then a = a + 1 end
                if b < 0.5 then b = b + 1 end
                if c < 0.5 then c = c + 1 end
            end
            A1[t], A2[t], A3[t] = a, b, c
        end
        -- Arkaia 08/12 (optimisation FPS) : portee de chaque os = plus grande distance, en pose, d'un de ses sommets a l'os
        -- (|B_os * p|), et plus grand ecart a 1 d'une somme de poids. Sert a la sphere du dragon (rejet hors champ, SphereDragon).
        -- Un os de sommet sans matrice de pose = portee inconnue (LM.manque) : le dragon n'est alors jamais rejete.
        local LM, BT, dW = {}, {}, 0
        for b, m in pairs(B) do BT[b] = m:ToTable() end
        for i = 1, n do
            if ceder and i % 512 == 0 then ceder() end
            local px, py, pz = PX[i], PY[i], PZ[i]
            local bs, ws, sw = VB[i], VW[i], 0
            for q = 1, #bs do
                local b = bs[q]
                sw = sw + ws[q]
                local m = BT[b]
                if m then
                    local r1, r2, r3 = m[1], m[2], m[3]
                    local x = r1[1] * px + r1[2] * py + r1[3] * pz + r1[4]
                    local y = r2[1] * px + r2[2] * py + r2[3] * pz + r2[4]
                    local z = r3[1] * px + r3[2] * py + r3[3] * pz + r3[4]
                    local l = math.sqrt(x * x + y * y + z * z)
                    if l > (LM[b] or 0) then LM[b] = l end
                    if not LM[b] then LM[b] = 0 end
                else
                    LM.manque = true
                end
            end
            dW = math.max(dW, math.abs(1 - sw))
        end
        MD = { n = n, nt = nt, T = T, PX = PX, PY = PY, PZ = PZ, NX = NX, NY = NY, NZ = NZ, VB = VB, VW = VW, B = B, os = os_,
               S = S, A = A, K = K, A1 = A1, A2 = A2, A3 = A3, X = {}, Y = {}, Z = {}, NXw = {}, NYw = {}, NZw = {}, Fr = {},
               LM = LM, dW = dW }
        print(string.format("[ArkSuiton] Hiden : maillage du dragon %d sommets, %d triangles, %d os", n, nt, #os_))
    end

    local MATS = {}
    local function Mat(n)
        if not MATS[n] then MATS[n] = Material("ark_sh_da/dragons/" .. n) end
        return MATS[n]
    end
    local function Pos(x, y, z) mesh.Position(x, y, z) end         -- 06/12 (passe 3) : sans Vector tampon
    local LOT = 8000                                       -- triangles par mesh.Begin (< 32 768 sommets)
    local LOTQ = 6000                                      -- 09/12 : quads par mesh.Begin (24 000 sommets, 36 000 indices)
    -- Arkaia 07/12 (optimisation) : listes des faces de devant / du bord reutilisees d'une image a l'autre (avant : 2 tables neuves
    -- de ~9 000 et ~3 000 entrees par image, ~250 Ko de dechets par image pendant 1 s). Seules les n premieres entrees sont lues : meme image.
    local DEVANT, BORD = {}, {}
    -- 09/12 (FPS, petits PC : chaque sommet emis coute ~4 appels Lua -> C) : surcouches emises en MATERIAL_QUADS. Le moteur decoupe un
    -- quad (v0 v1 v2 v3) en (v0 v1 v2) puis (v0 v2 v3). Deux triangles consecutifs de la liste qui forment un tel quad (rotation pres :
    -- meme triangle, meme sens) partent en 4 sommets au lieu de 6 ; un triangle seul part en quad degenere (a b c c, 2e triangle sans
    -- surface). Volutes : le U d'un sommet depend du coin (A1..A3) : une paire n'est prise que si ses 2 sommets communs ont le meme U
    -- dans les 2 triangles. Memes triangles, meme ordre, memes valeurs de sommets : meme image (harnais hiden/preuve_quads_hiden.py).
    -- Quads gardes seulement s'ils emettent moins de sommets que les triangles ; ark_nv2_hiden_quads 0 (ou ARK_HIDEN_QUADS = false) :
    -- triangles comme avant.
    local QI, QU = {}, {}
    local function Suit(x, y, z, ux, uy, uz, s)          -- sommets qui suivent s dans le cycle (x y z), et les U de s et des suivants
        if s == x then return y, z, ux, uy, uz elseif s == y then return z, x, uy, uz, ux elseif s == z then return x, y, uz, ux, uy end
    end
    local function VersQuads(T, A1, A2, A3, liste, n, avecU)
        local nq, np, j = 0, 0, 1
        while j <= n do
            local t = liste[j]
            local a, b, c = T[3 * t - 2], T[3 * t - 1], T[3 * t]
            local ua, ub, uc = A1[t], A2[t], A3[t]
            local pris = false
            if j < n then
                local t2 = liste[j + 1]
                local x, y, z = T[3 * t2 - 2], T[3 * t2 - 1], T[3 * t2]
                local ux, uy, uz = A1[t2], A2[t2], A3[t2]
                for _ = 1, 3 do                           -- (a b c) rotation du 1er, suivi de (a c s3) rotation du 2e
                    local s2, s3, u0, u2, u3 = Suit(x, y, z, ux, uy, uz, a)
                    if s2 == c and (not avecU or (u0 == ua and u2 == uc)) then
                        QI[4 * nq + 1], QI[4 * nq + 2], QI[4 * nq + 3], QI[4 * nq + 4] = a, b, c, s3
                        QU[4 * nq + 1], QU[4 * nq + 2], QU[4 * nq + 3], QU[4 * nq + 4] = ua, ub, uc, u3
                        pris = true
                        break
                    end
                    a, b, c, ua, ub, uc = b, c, a, ub, uc, ua
                end
            end
            if pris then
                j = j + 2
                np = np + 1
            else
                a, b, c = T[3 * t - 2], T[3 * t - 1], T[3 * t]
                ua, ub, uc = A1[t], A2[t], A3[t]
                QI[4 * nq + 1], QI[4 * nq + 2], QI[4 * nq + 3], QI[4 * nq + 4] = a, b, c, c
                QU[4 * nq + 1], QU[4 * nq + 2], QU[4 * nq + 3], QU[4 * nq + 4] = ua, ub, uc, uc
                j = j + 1
            end
            nq = nq + 1
        end
        return nq, nq - np
    end

    -- 09/12 (FPS, petits PC ; banc du 07/12 : 175 a 220 Ko de dechets Lua par image tant que le dragon est dessine. Par os et par
    -- dessin : GetBoneMatrix, produit bm * B (matrice neuve) et ToTable (5 tables), deux fois (sphere de rejet puis surcouches), a
    -- chaque passe de rendu) : os lus UNE fois par dessin (Unpack dans des tableaux recycles), partages par la sphere et les
    -- surcouches ; produit par la matrice de liaison fait en nombres, memes termes dans le meme ordre. ark_nv2_hiden_os 0 : comme avant.
    local JETON = 0                                        -- un par dessin (ARK_SUITON_HIDEN_DESSINER, ARK_SUITON_HIDEN_SPHERE)
    local function LireOs(cs, md)
        if md.luCs == cs and md.luJ == JETON then return end
        md.luCs, md.luJ = cs, JETON
        local OSN, OSV = md.OSN, md.OSV
        if not OSN then OSN, OSV = {}, {} md.OSN, md.OSV = OSN, OSV end
        for _, b in ipairs(md.os) do
            local bm = cs:GetBoneMatrix(b)
            if bm then
                local t = OSN[b]
                if not t then t = {} OSN[b] = t end
                t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8], t[9], t[10], t[11], t[12] = bm:Unpack()
                OSV[b] = t
            else
                OSV[b] = false
            end
        end
    end

    -- surcouches DA sur le maillage skinne (cs : modele D28 pose, os a jour)
    local function Surcouches(cs, alpha)
        local md = ARK_SUITON_HIDEN_DONNEES(cs:GetModel())
        if not md then return end
        local SK                                           -- par os : lignes 1 a 3 de bm * B, 12 nombres (ou false)
        if CV_OS:GetBool() then
            LireOs(cs, md)
            local OSV, BN, SKN = md.OSV, md.BN, md.SKN
            if not BN then
                BN = {}
                for _, b in ipairs(md.os) do BN[b] = { md.B[b]:Unpack() } end
                md.BN = BN
            end
            if not SKN then SKN = {} md.SKN = SKN end
            SK = md.SKV or {}
            md.SKV = SK
            for _, b in ipairs(md.os) do
                local A = OSV[b]
                if A then
                    local B, C = BN[b], SKN[b]
                    if not C then C = {} SKN[b] = C end
                    for i = 0, 8, 4 do
                        local a1, a2, a3, a4 = A[i + 1], A[i + 2], A[i + 3], A[i + 4]
                        C[i + 1] = a1 * B[1] + a2 * B[5] + a3 * B[9] + a4 * B[13]
                        C[i + 2] = a1 * B[2] + a2 * B[6] + a3 * B[10] + a4 * B[14]
                        C[i + 3] = a1 * B[3] + a2 * B[7] + a3 * B[11] + a4 * B[15]
                        C[i + 4] = a1 * B[4] + a2 * B[8] + a3 * B[12] + a4 * B[16]
                    end
                    SK[b] = C
                else
                    SK[b] = false
                end
            end
        else
            SK = {}
            for _, b in ipairs(md.os) do
                local bm = cs:GetBoneMatrix(b)
                if bm then
                    local m = (bm * md.B[b]):ToTable()
                    SK[b] = { m[1][1], m[1][2], m[1][3], m[1][4], m[2][1], m[2][2], m[2][3], m[2][4], m[3][1], m[3][2], m[3][3], m[3][4] }
                end
            end
        end
        local cam = EyePos()
        local cx, cy, cz = cam.x, cam.y, cam.z
        local PX, PY, PZ, NX, NY, NZ, VB, VW = md.PX, md.PY, md.PZ, md.NX, md.NY, md.NZ, md.VB, md.VW
        local X, Y, Z, NXw, NYw, NZw, Fr = md.X, md.Y, md.Z, md.NXw, md.NYw, md.NZw, md.Fr
        for i = 1, md.n do
            local px, py, pz, nx, ny, nz = PX[i], PY[i], PZ[i], NX[i], NY[i], NZ[i]
            local x, y, z, ax, ay, az = 0, 0, 0, 0, 0, 0
            local bs, ws = VB[i], VW[i]
            for q = 1, #bs do
                local m, w = SK[bs[q]], ws[q]
                if m then
                    x = x + w * (m[1] * px + m[2] * py + m[3] * pz + m[4])
                    y = y + w * (m[5] * px + m[6] * py + m[7] * pz + m[8])
                    z = z + w * (m[9] * px + m[10] * py + m[11] * pz + m[12])
                    ax = ax + w * (m[1] * nx + m[2] * ny + m[3] * nz)
                    ay = ay + w * (m[5] * nx + m[6] * ny + m[7] * nz)
                    az = az + w * (m[9] * nx + m[10] * ny + m[11] * nz)
                end
            end
            local nl = math.sqrt(ax * ax + ay * ay + az * az)
            if nl > 1e-6 then ax, ay, az = ax / nl, ay / nl, az / nl end
            X[i], Y[i], Z[i], NXw[i], NYw[i], NZw[i] = x, y, z, ax, ay, az
            local vx, vy, vz = cx - x, cy - y, cz - z
            local vl = math.sqrt(vx * vx + vy * vy + vz * vz)
            if vl < 1e-3 then vl = 1e-3 end
            Fr[i] = 1 - math.abs((ax * vx + ay * vy + az * vz) / vl)
        end
        -- faces de devant (normale moyenne vers la camera) ; bord = faces de devant pres de la silhouette
        local T = md.T
        local devant, bord, nd, nb = DEVANT, BORD, 0, 0
        for t = 1, md.nt do
            local a, b, c = T[3 * t - 2], T[3 * t - 1], T[3 * t]
            local mx, my, mz = (X[a] + X[b] + X[c]) / 3, (Y[a] + Y[b] + Y[c]) / 3, (Z[a] + Z[b] + Z[c]) / 3
            local nx, ny, nz = NXw[a] + NXw[b] + NXw[c], NYw[a] + NYw[b] + NYw[c], NZw[a] + NZw[b] + NZw[c]
            if nx * (cx - mx) + ny * (cy - my) + nz * (cz - mz) >= 0 then
                nd = nd + 1
                devant[nd] = t
                -- V2 (Toshi : « fines lignes hachees sur les bords ») : bord = faces dont la MOYENNE de Fresnel est haute (plus de
                -- triangle isole dont un seul sommet touche la silhouette = dents de scie le long des petites pointes de la criniere)
                if (Fr[a] + Fr[b] + Fr[c]) / 3 > 0.55 then nb = nb + 1 bord[nb] = t end
            end
        end
        local function Lots(liste, n, f, f4, avecU)
            if n > 1 and ARK_HIDEN_QUADS ~= false and CV_QUADS:GetBool() then      -- 09/12 : quads (voir VersQuads)
                local nq, nl = VersQuads(T, md.A1, md.A2, md.A3, liste, n, avecU)
                if nl < 2 * (nq - nl) then                    -- 4 x nq sommets < 3 x n
                    for d = 1, nq, LOTQ do
                        local fin = math.min(nq, d + LOTQ - 1)
                        mesh.Begin(MATERIAL_QUADS, fin - d + 1)
                        for k = 4 * d - 3, 4 * fin do f4(QI[k], QU[k]) end
                        mesh.End()
                    end
                    return
                end
            end
            for d = 1, n, LOT do
                local fin = math.min(n, d + LOT - 1)
                mesh.Begin(MATERIAL_TRIANGLES, fin - d + 1)
                for j = d, fin do f(liste[j]) end
                mesh.End()
            end
        end
        local tt = CurTime()
        local S, K, A1, A2, A3 = md.S, md.K, md.A1, md.A2, md.A3
        -- 1. VOLUTES pc8 (memes VTF que la bulle validee) : u = autour du corps (+ rotation lente), v = va-et-vient le long du corps
        --    (bande 0,2-0,8 de la texture equirectangulaire), qui COULENT de la tete vers la queue ; legeres sur la tete (oeil, crocs lisibles)
        local flot = 0.9 * tt
        local function V(s) local x = (12 * s - flot) % 1 return 0.2 + 0.6 * (1 - math.abs(2 * x - 1)) end
        local GON = 0.6
        local function SV(i, a)
            Pos(X[i] + NXw[i] * GON, Y[i] + NYw[i] * GON, Z[i] + NZw[i] * GON)
            mesh.Color(255, 255, 255, 255 * alpha * (K[i] == 1 and 0.3 or 0.72))
            mesh.TexCoord(0, a + 0.03 * tt, V(S[i]))
            mesh.AdvanceVertex()
        end
        -- V2 : surcouches tirees de 0,00001 vers la camera (render.DepthRange, ~1-3 u a la distance du dragon) : plus de scintillement
        -- (z-fighting) avec le corps dessine par la carte graphique
        render.DepthRange(0, 0.99999)
        render.SetMaterial(Mat("volutes_a"))
        Lots(devant, nd, function(t) SV(T[3 * t - 2], A1[t]) SV(T[3 * t - 1], A2[t]) SV(T[3 * t], A3[t]) end, SV, true)
        -- 2. BORD Fresnel cyan clair. V2 : cyan #8FF0FF (plus de blanc pur a la silhouette), montee douce (f^3), moitie sur la tete
        --    (criniere en petites pointes) : plus de liseres blancs dentes
        local function SB(i)
            local f = Fr[i]
            local r = math.Clamp((f - 0.35) / 0.65, 0, 1) ^ 3
            Pos(X[i] + NXw[i] * 0.9, Y[i] + NYw[i] * 0.9, Z[i] + NZw[i] * 0.9)
            mesh.Color(110 + 33 * r, 236 + 4 * r, 255, 255 * 0.8 * r * alpha * (K[i] == 1 and 0.5 or 1))
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.AdvanceVertex()
        end
        render.SetMaterial(Mat("voile"))
        Lots(bord, nb, function(t) SB(T[3 * t - 2]) SB(T[3 * t - 1]) SB(T[3 * t]) end, SB)
        -- 3. HALO cyan additif : coque gonflee le long des normales (7 u), lumineuse pres de la silhouette seulement (une coque : net).
        --    V2 : montee douce, moins fort sur la criniere (les coques des petites pointes se croisaient en hachures)
        local function SH(i)
            local h = (math.Clamp((Fr[i] - 0.4) / 0.6, 0, 1) ^ 3) * 0.75 * alpha * (K[i] == 1 and 0.45 or 1)
            Pos(X[i] + NXw[i] * 7, Y[i] + NYw[i] * 7, Z[i] + NZw[i] * 7)
            mesh.Color(60 * h, 220 * h, 255 * h, 255)
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.AdvanceVertex()
        end
        render.SetMaterial(Mat("halo"))
        Lots(bord, nb, function(t) SH(T[3 * t - 2]) SH(T[3 * t - 1]) SH(T[3 * t]) end, SH)
        render.DepthRange(0, 1)
    end

    -- ---------------------------------------------------------------- dome d'impact (V2)
    -- Toshi : « le dome d'impact fait une boule bleue plate ». Le dome d'origine = sprite plat slp002_rond du systeme
    -- NS_Suiton_Rang_S_plus_ (disque bleu opaque) : emis 0,65 s apres l'impact (4,45 s apres le lancer), centre +2 265 au-dessus du point
    -- d'impact, rayon du disque ~2 190 u (sprite 2 771 u, disque a 0,79 de la texture), opaque 0,4 s puis efface en 0,1 s. Son emission est
    -- coupee dans le PCF DA ; le MEME dome (meme centre, meme rayon, memes instants) est dessine ici en VRAI VOLUME, rendu de la bulle pc8
    -- validee (ark_suiton_prison.lua pc8) : sphere maillee qui ondule, corps cyan par Fresnel par sommet (faces du fond plus sombres),
    -- volutes pinceau_a / pinceau_b qui coulent, bord cyan clair, halo additif en 2 coques. Montee en 0,05 s (plus de pop d'apparition).
    local DOME = { t = 4.45, opaque = 0.4, fin = 0.5, z = 2265, r = 2190 }
    local NL, NB = 40, 28
    local GRILLE = {}
    local ONDES = {
        { d = Vector(0.3, 0.8, 0.5):GetNormalized(), k = 4.0, w = 3.0, a = 0.020 },
        { d = Vector(-0.7, 0.2, 0.6):GetNormalized(), k = 5.5, w = -3.9, a = 0.015 },
        { d = Vector(0.5, -0.6, -0.4):GetNormalized(), k = 7.0, w = 4.8, a = 0.010 },
        { d = Vector(0, 0, 1), k = 3.0, w = 1.9, a = 0.013 },
    }
    for j = 0, NB do
        GRILLE[j] = {}
        local lat = -math.pi / 2 + math.pi * j / NB
        for i = 0, NL do
            local lon = 2 * math.pi * i / NL
            local d = Vector(math.cos(lat) * math.cos(lon), math.cos(lat) * math.sin(lon), math.sin(lat))
            local pr = {}
            for k, o in ipairs(ONDES) do pr[k] = d:Dot(o.d) end
            GRILLE[j][i] = { d = d, u = i / NL, v = 1 - j / NB, pr = pr, dx = d.x, dy = d.y, dz = d.z }
        end
    end
    -- Arkaia 05/12 (optimisation) : le dome creait ~46 000 Vector et 1 120 tables par image (7,4 Mo de dechets par image pendant
    -- 0,5 s, puis une pause du ramasse-miettes de ~110 ms). Memes operations, EN PLACE sur des Vector reutilises (Set/Mul/Add/Sub
    -- font les memes calculs flottants que les operateurs + - *, dans le meme ordre), quads en listes plates : meme image.
    local DP, DFr = {}, {}                                  -- positions (Vector reutilises) et Fresnel, par sommet de la grille
    for j = 0, NB do
        DP[j], DFr[j] = {}, {}
        for i = 0, NL do DP[j][i] = Vector() end
    end
    local FI, FJ, VI, VJ = {}, {}, {}, {}                   -- quads du fond / de devant (indices i, j)
    local VT, VC, VN = Vector(), Vector(), Vector()         -- temporaires
    local HALO = { { 1.045, 0.9 }, { 1.1, 0.45 } }
    -- Arkaia 08/12 (optimisation FPS, relais pour Slayn ; meme methode que la prison 8f311d31e) : les quads CONSECUTIFS d'une meme
    -- rangee sont emis en BANDE DE TRIANGLES : (i, j+1), (i, j), (i+1, j+1), (i+1, j)... Memes sommets (memes valeurs), memes triangles,
    -- meme sens (diagonale (i, j) - (i+1, j+1) comme MATERIAL_QUADS) ; seul l'ordre des 2 triangles d'un quad NON plie change (ils ne
    -- partagent aucun pixel). Un quad PLIE a l'ecran (v1 et v3 du meme cote du plan oeil, v0, v2 : ses 2 triangles se recouvrent) est emis
    -- seul, dans l'ordre exact des quads ; le test se fait par passe, sur les positions de la passe (echelle 0,97 a 1,1 autour du centre),
    -- halo compris. Des sommets doubles relient les suites (triangles vides : aucun pixel). ~2 sommets par quad au lieu de 4.
    -- STRIP = false : quads comme avant.
    local STRIP = true
    local DR = {}                                           -- R x (1 + ondes) par sommet (nombres, pour le test de pli)
    for j = 0, NB do DR[j] = {} end
    local SI, SJ = {}, {}                                   -- sommets (i, j) a emettre (tableaux recycles)
    local OX, OY, OZ = 0, 0, 0                              -- centre du dome - oeil (pose par DessinerDome)
    local function Plie(i, j, ech)
        local g0, g1, g2, g3 = GRILLE[j][i], GRILLE[j][i + 1], GRILLE[j + 1][i + 1], GRILLE[j + 1][i]
        local r0, r1, r2, r3 = DR[j][i] * ech, DR[j][i + 1] * ech, DR[j + 1][i + 1] * ech, DR[j + 1][i] * ech
        local x0, y0, z0 = OX + g0.dx * r0, OY + g0.dy * r0, OZ + g0.dz * r0
        local x2, y2, z2 = OX + g2.dx * r2, OY + g2.dy * r2, OZ + g2.dz * r2
        local nx, ny, nz = y0 * z2 - z0 * y2, z0 * x2 - x0 * z2, x0 * y2 - y0 * x2
        local s1 = nx * (OX + g1.dx * r1) + ny * (OY + g1.dy * r1) + nz * (OZ + g1.dz * r1)
        local s2 = nx * (OX + g3.dx * r3) + ny * (OY + g3.dy * r3) + nz * (OZ + g3.dz * r3)
        return s1 * s2 > 0
    end
    -- relie la suite precedente par des sommets doubles (triangles vides) ; le 1er vrai triangle de (i, j) tombe a la parite voulue
    local function Joindre(nv, i, j, impair)
        if nv > 0 then SI[nv + 1], SJ[nv + 1] = SI[nv], SJ[nv] SI[nv + 2], SJ[nv + 2] = i, j nv = nv + 2 end
        if (nv % 2 == 1) ~= impair then nv = nv + 1 SI[nv], SJ[nv] = i, j end
        return nv
    end
    local function Bande(I, J, nb, sommet, ech)
        if nb == 0 then return end
        local nv = 0
        if STRIP then
            local coupe = true
            for q = 1, nb do
                local i, j = I[q], J[q]
                if Plie(i, j, ech) then                     -- quad plie : seul, (i+1, j), (i, j), (i+1, j+1), (i, j+1)
                    nv = Joindre(nv, i + 1, j, true)        -- depart impair : (v0 v1 v2) puis (v0 v2 v3), l'ordre exact des quads
                    SI[nv + 1], SJ[nv + 1] = i + 1, j
                    SI[nv + 2], SJ[nv + 2] = i, j
                    SI[nv + 3], SJ[nv + 3] = i + 1, j + 1
                    SI[nv + 4], SJ[nv + 4] = i, j + 1
                    nv = nv + 4
                    coupe = true
                else
                    if coupe or J[q - 1] ~= j or I[q - 1] ~= i - 1 then   -- debut d'une suite : (i, j+1), (i, j)
                        nv = Joindre(nv, i, j + 1, false)
                        SI[nv + 1], SJ[nv + 1] = i, j + 1
                        SI[nv + 2], SJ[nv + 2] = i, j
                        nv = nv + 2
                        coupe = false
                    end
                    SI[nv + 1], SJ[nv + 1] = i + 1, j + 1
                    SI[nv + 2], SJ[nv + 2] = i + 1, j
                    nv = nv + 2
                end
            end
            mesh.Begin(MATERIAL_TRIANGLE_STRIP, nv - 2)
        else
            for q = 1, nb do
                local i, j = I[q], J[q]
                SI[nv + 1], SJ[nv + 1] = i, j
                SI[nv + 2], SJ[nv + 2] = i + 1, j
                SI[nv + 3], SJ[nv + 3] = i + 1, j + 1
                SI[nv + 4], SJ[nv + 4] = i, j + 1
                nv = nv + 4
            end
            mesh.Begin(MATERIAL_QUADS, nb)
        end
        for v = 1, nv do sommet(SI[v], SJ[v]) mesh.AdvanceVertex() end
        mesh.End()
    end
    function ENT:DessinerDome()
        local t0 = self:GetT0()
        if not H or H.Avant() or not t0 or t0 <= 0 then return end
        local s = CurTime() - t0 - DOME.t
        if s < 0 or s > DOME.fin then return end
        local aB = math.Clamp(s / 0.05, 0, 1) * (s <= DOME.opaque and 1 or math.Clamp(1 - (s - DOME.opaque) / (DOME.fin - DOME.opaque), 0, 1))
        if aB <= 0.001 then return end
        local pos = self:GetPoint() + Vector(0, 0, DOME.z)
        local R = DOME.r
        -- Arkaia 08/12 (optimisation FPS) : dome entier hors du champ prudent (ark_nv2/cl_vue.lua) : rien a dessiner. Tout sommet
        -- dessine est a au plus R x (1 + somme des ondes 0,058) x 1,1 (coque de halo la plus large) = 1,164 R du centre.
        local V = ARK_NV2_VUE
        if V and V.Hors(pos.x, pos.y, pos.z, R * 1.17 + 8) then return end
        local cam = EyePos()
        OX, OY, OZ = pos.x - cam.x, pos.y - cam.y, pos.z - cam.z     -- 08/12 : pour Plie (bandes)
        local t = CurTime()
        local P, Fr = DP, DFr
        for j = 0, NB do
            local Pj, Fj, Gj, Rj = P[j], Fr[j], GRILLE[j], DR[j]
            for i = 0, NL do
                local g = Gj[i]
                local dep = 0
                for k, o in ipairs(ONDES) do dep = dep + o.a * math.sin(o.k * g.pr[k] - o.w * t) end
                local pv = Pj[i]
                local rr = R * (1 + dep)
                Rj[i] = rr
                pv:Set(g.d) pv:Mul(rr) pv:Add(pos)                       -- pos + g.d * (R * (1 + dep))
                VT:Set(cam) VT:Sub(pv) VT:Normalize()                     -- (cam - pv) normalise
                Fj[i] = 1 - math.abs(g.d:Dot(VT))
            end
        end
        local nf, nd = 0, 0
        for j = 0, NB - 1 do
            local Pj, Pj1, Gj, Gj1 = P[j], P[j + 1], GRILLE[j], GRILLE[j + 1]
            for i = 0, NL - 1 do
                VC:Set(Pj[i]) VC:Add(Pj[i + 1]) VC:Add(Pj1[i + 1]) VC:Add(Pj1[i]) VC:Mul(0.25)            -- centre du quad
                VN:Set(Gj[i].d) VN:Add(Gj[i + 1].d) VN:Add(Gj1[i + 1].d) VN:Add(Gj1[i].d)               -- normale (somme)
                VT:Set(cam) VT:Sub(VC)
                if VN:Dot(VT) < 0 then nf = nf + 1 FI[nf], FJ[nf] = i, j else nd = nd + 1 VI[nd], VJ[nd] = i, j end
            end
        end
        -- corps (couleurs de la bulle pc8 : coeur 28/172/236 -> bord 102/246/255 ; fond 22/130/210 -> 62/190/240)
        local function Corps(dos)
            return function(i, j)
                local f = Fr[j][i]
                local m = f ^ 1.6
                local al = math.min(0.55 + 0.4 * f * f, 0.95) * aB
                mesh.Position(P[j][i])
                if dos then mesh.Color(22 + 40 * m, 130 + 60 * m, 210 + 30 * m, 255 * al * 0.6)
                else mesh.Color(28 + 74 * m, 172 + 74 * m, 236 + 19 * m, 255 * al) end
                mesh.TexCoord(0, 0.5, 0.5)
            end
        end
        -- volutes : texture equirectangulaire pc8 posee sur la sphere (u = longitude + rotation lente, v = latitude), qui coulent
        local function Volutes(rot, r, g, b, a, ech)
            return function(i, j)
                local gg = GRILLE[j][i]
                VT:Set(P[j][i]) VT:Sub(pos) VT:Mul(ech) VT:Add(pos)      -- pos + (P - pos) * ech
                mesh.Position(VT)
                mesh.Color(r, g, b, a)
                mesh.TexCoord(0, gg.u + rot, gg.v)
            end
        end
        render.SetMaterial(Mat("voile"))
        Bande(FI, FJ, nf, Corps(true), 1)
        render.SetMaterial(Mat("volutes_a"))
        Bande(FI, FJ, nf, Volutes(0.04 * t, 179, 191, 217, 255 * 0.7 * aB, 0.97), 0.97)
        render.SetMaterial(Mat("voile"))
        Bande(VI, VJ, nd, Corps(false), 1)
        render.SetMaterial(Mat("volutes_a"))
        Bande(VI, VJ, nd, Volutes(-0.03 * t, 255, 255, 255, 255 * aB, 0.985), 0.985)
        render.SetMaterial(Mat("volutes_b"))
        Bande(VI, VJ, nd, Volutes(0.05 * t + 0.31, 255, 255, 255, 255 * 0.8 * aB, 0.98), 0.98)
        -- halo qui deborde : 2 coques additives un peu plus grandes, lumineuses pres de leur silhouette seulement
        render.SetMaterial(Mat("halo"))
        for _, H_ in ipairs(HALO) do
            Bande(VI, VJ, nd, function(i, j)
                local k = (Fr[j][i] ^ 4) * H_[2] * aB
                VT:Set(P[j][i]) VT:Sub(pos) VT:Mul(H_[1]) VT:Add(pos)   -- pos + (P - pos) * H_[1]
                mesh.Position(VT)
                mesh.Color(40 * k, 210 * k, 255 * k, 255)
                mesh.TexCoord(0, 0.5, 0.5)
            end, H_[1])
        end
    end

    -- Arkaia 08/12 (optimisation FPS) : l'entite est envoyee a TOUS (TRANSMIT_ALWAYS) et ce dessin se fait dans un crochet : avant,
    -- chaque joueur de la map calculait les surcouches (peau skinnee en Lua, ~15 000 primitives : +10 ms par image au banc pendant
    -- la seconde du dragon) et dessinait le corps, meme dos au dragon ou a l'autre bout de la map. Il est saute quand le dragon
    -- ENTIER est hors du champ prudent (ark_nv2/cl_vue.lua, regle du Futon) : aucun pixel retire.
    -- Sphere qui contient tout le dragon (corps de la carte graphique et surcouches), tiree des os de l'image : un sommet skinne
    -- = somme ponderee de points situes chacun a au plus |R_os| x portee(os) de l'origine de son os (|R_os| <= norme de Frobenius
    -- de la partie 3 x 3 de la matrice de l'os) : il tient dans la sphere qui contient ces boules (convexe). Marges : somme des
    -- poids differente de 1 (md.dW), coques gonflees des surcouches (7 u), niveaux de detail du modele (5 % + 64 u).
    local SPH_T = {}                                       -- tampon : x, y, z, rayon de chaque os (recycle)
    local function SphereDragon(cs)
        local md = ARK_SUITON_HIDEN_DONNEES(cs:GetModel())
        if not md or not md.LM or md.LM.manque then return nil end
        local LM, T, k = md.LM, SPH_T, 0
        local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
        local OSV = CV_OS:GetBool() and md                -- 09/12 : os lus une fois par dessin (voir LireOs)
        if OSV then LireOs(cs, md) OSV = md.OSV end
        for _, b in ipairs(md.os) do
            local l = LM[b]
            if l then
                local a11, a12, a13, x, a21, a22, a23, y, a31, a32, a33, z
                if OSV then
                    local A = OSV[b]
                    if not A then return nil end               -- comme les surcouches sans cet os : pas de borne sure
                    a11, a12, a13, x, a21, a22, a23, y, a31, a32, a33, z = A[1], A[2], A[3], A[4], A[5], A[6], A[7], A[8], A[9], A[10], A[11], A[12]
                else
                    local bm = cs:GetBoneMatrix(b)
                    if not bm then return nil end
                    local m = bm:ToTable()
                    local r1, r2, r3 = m[1], m[2], m[3]
                    a11, a12, a13, x, a21, a22, a23, y, a31, a32, a33, z = r1[1], r1[2], r1[3], r1[4], r2[1], r2[2], r2[3], r2[4], r3[1], r3[2], r3[3], r3[4]
                end
                local fr = math.sqrt(a11 * a11 + a12 * a12 + a13 * a13 + a21 * a21 + a22 * a22 + a23 * a23
                    + a31 * a31 + a32 * a32 + a33 * a33)
                T[k + 1], T[k + 2], T[k + 3], T[k + 4] = x, y, z, fr * l
                k = k + 4
                if x < x0 then x0 = x end if x > x1 then x1 = x end
                if y < y0 then y0 = y end if y > y1 then y1 = y end
                if z < z0 then z0 = z end if z > z1 then z1 = z end
            end
        end
        if k == 0 then return nil end
        local cx, cy, cz, R = (x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5, 0
        for i = 1, k, 4 do
            local dx, dy, dz = T[i] - cx, T[i + 1] - cy, T[i + 2] - cz
            local r = math.sqrt(dx * dx + dy * dy + dz * dz) + T[i + 3]
            if r > R then R = r end
        end
        R = R + md.dW * (math.sqrt(cx * cx + cy * cy + cz * cz) + R)
        return cx, cy, cz, R * 1.05 + 72
    end
    local function DragonHorsVue(cs)
        local V = ARK_NV2_VUE
        if not (V and V.ok) then return false end
        local x, y, z, r = SphereDragon(cs)
        if not x then return false end
        return V.Hors(x, y, z, r)
    end
    ARK_SUITON_HIDEN_SPHERE = function(cs) JETON = JETON + 1 return SphereDragon(cs) end      -- pour le harnais hors jeu et le banc (os relus)

    -- dessin d'un dragon (aussi utilise par le banc pour les images fixes) : o = { cs, pos, ang, cycle, avant, alpha }
    -- vue = true (crochet du sort) : rien n'est dessine si le dragon entier est hors du champ prudent (banc : nil, inchange)
    function ARK_SUITON_HIDEN_DESSINER(cs, pos, ang, cycle, avant, alpha, vue)
        if not IsValid(cs) then return end
        JETON = JETON + 1                                  -- 09/12 : nouvelle pose, os a relire (LireOs)
        cs:SetPos(pos)
        cs:SetAngles(ang)
        cs:SetCycle(cycle % 1)
        cs:InvalidateBoneCache()
        cs:SetupBones()
        if vue and DragonHorsVue(cs) then return end
        cs:DrawModel()                                     -- corps : peau Suiton (DA pc8 remappee, ou origine au banc)
        if not avant then Surcouches(cs, alpha or 1) end
    end

    function ARK_SUITON_HIDEN_MODELE(avant)
        H = H or (ARK_SUITON and ARK_SUITON.HIDEN)
        local cs = ClientsideModel(avant and H.MDL_AVANT or H.MDL_DA, RENDERGROUP_OPAQUE)
        if not IsValid(cs) then return nil end
        cs:SetNoDraw(true)
        cs:SetSkin(2)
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

    function ENT:DessinerDragon()
        local t0 = self:GetT0()
        if not H or not t0 or t0 <= 0 then return end
        local u = CurTime() - t0
        if u < H.PHASE1 or u >= H.PHASE1 + 1 then return end
        local avant = H.Avant()
        if not IsValid(self.dragon) then
            self.dragon = ARK_SUITON_HIDEN_MODELE(avant)
            self.dragonT0 = CurTime()
            if not IsValid(self.dragon) then return end
        end
        local pos, ang = self:PoseDragon(u)
        ARK_SUITON_HIDEN_DESSINER(self.dragon, pos, ang, (CurTime() - self.dragonT0) / self.dragon.ArkDuree, avant, 1, true)
    end

    -- corps opaque dans la passe opaque (les particules translucides passent ensuite par-dessus, comme l'original)
    hook.Add("PostDrawOpaqueRenderables", "ArkSuitonHiden_Dragon", function(profondeur, ciel, ciel3d)
        if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
        if next(actifs) == nil then return end
        local V = ARK_NV2_VUE                              -- 08/12 : vue de cette passe pour le rejet du dragon et du dome
        if V then V.Maj() end
        for e in pairs(actifs) do
            if IsValid(e) then e:DessinerDragon() e:DessinerDome() else actifs[e] = nil end
        end
        if V then V.Fin() end
    end)

    net.Receive("ArkSuiton_Hiden", function()
        local ent = net.ReadEntity()
        local genre = net.ReadUInt(2)
        local pos = net.ReadVector()
        H = H or (ARK_SUITON and ARK_SUITON.HIDEN)
        if not H or not IsValid(ent) then return end
        ent.gerbes = ent.gerbes or {}
        local nom = genre == 1 and (H.Prefixe() .. H.SYS.jet) or H.FUMEE
        if not nom then return end
        local p = Creer(nom, pos, angle_zero)
        if p then ent.gerbes[#ent.gerbes + 1] = { p = p, fin = CurTime() + 2 } end
    end)
    return
end

-- ============================================================= serveur
local function H_() return ARK_SUITON.HIDEN end

-- cc = contexte du lancer (fini : ses Toucher restent valides) ; pos = point vise au sol
function ENT:Demarrer(cc, pos)
    local H = H_()
    self.H, self.cc, self.lanceur = H, cc, cc.ply
    self.point = pos
    self.centre = pos + Vector(0, 0, H.HAUT_SPHERE)
    self.t0 = CurTime()
    self:SetT0(self.t0)
    self:SetPoint(pos)
    self.dern = {}            -- [cible] = derniere touche
    self.proj = {}            -- [cible] = { origine, gel, gelPos, chute }
    self.sansProj = {}        -- Arkaia : [cible] = true : controle refuse ou deja relachee (plus de projection)
    self.tenu = {}            -- Arkaia : [cible] = true : prise jusqu'a la fin de la sphere deja demandee (une fois par lancer)
    self.nTouche = 0
    self.sons = {
        { t = 0, f = function() H.Son(self.centre, H.SONS.tsunami1, 1) H.Son(self.centre, H.SONS.tsunami2, 1) end },
        { t = 1.8, f = function() H.Son(self.centre, H.SONS.cataracte, 1) H.Son(self.centre, H.SONS.rugissement, 1) end },
        { t = H.PHASE1, f = function() H.Son(self.centre, H.SONS.incantation, 1) end },
        { t = H.PHASE1 + 0.9, f = function() H.Son(self.centre, H.SONS.explosion, 1) end },
    }
    for k = 1, math.floor(H.PHASE1 / 0.2) - 1 do      -- CreateTimer("Sound", 0.2, 15) : 0,2 -> 3,0 s, hauteur tiree +-30 %
        self.sons[#self.sons + 1] = { t = 0.2 * k, f = function() H.Son(self.centre, H.SONS.eclab, 1, math.random(70, 130)) end }
    end
    self.ecrase = false
    self.secousse = 0
    self:NextThink(CurTime())
end

function ENT:Reseau(genre, pos)
    local rf = RecipientFilter()
    rf:AddPVS(pos)
    net.Start(ARK_SUITON.HIDEN.NET)
        net.WriteEntity(self)
        net.WriteUInt(genre, 2)
        net.WriteVector(pos)
    net.Send(rf)
end

local function Degats(self, e, n)
    self.nTouche = self.nTouche + 1
    -- Arkaia : degats du panel (total par cible, natures V2) ; sans valeur, ceux du kit
    local total = self.cc.cfg and tonumber(self.cc.cfg.degats_total)
    if total and total > 0 and self.H.DEG_TOTAL then n = math.max(1, math.floor(n * total / self.H.DEG_TOTAL + 0.5)) end
    return self.cc:Toucher(e, { degats = n, cle = "hiden_" .. self.nTouche })
end

-- capsule (pieds -> tete, rayon 42 cm) dans la sphere
-- 06/12 (dechets serveur) : en composantes, 1 Vector au lieu de 7 par cible.
local function DansSphere(H, centre, e)
    local p = e:GetPos()
    local z = math.Clamp(centre.z, p.z + 42 * H.S, p.z + (2 * 88 - 42) * H.S)
    local dx, dy, dz = p.x - centre.x, p.y - centre.y, z - centre.z
    return math.sqrt(dx * dx + dy * dy + dz * dz) <= H.RAYON + 42 * H.S
end

-- Arkaia (06/12/2026, Slayn : la Furie doit immobiliser « pendant toute la duree ») : une cible prise dans la sphere y reste
-- tenue jusqu'a sa fin (H.DUREE), par ARK_CC (« root ») : tenacite et immunites. Entree en phase 2 (pas projetee) : prise au
-- 1er tick. Une seule demande par cible et par lancer : une prise raccourcie (tenacite) ou refusee n'est pas redemandee.
-- 06/12 soir : la cible tenue se debat dans l'eau sur le vrai modele (boucle de l'Atelier, article 6), le temps de sa prise.
-- Sequence absente du modele ou geste refuse (K.O.) : rien. ARK_ANIM:Play diffuse meme une sequence absente : on la cherche avant.
local SEQ_NOYADE = "arkaia_atelier_nv2_suiton_furie_noyade"
local function Noyade(e, duree)
    if not (IsValid(e) and e:IsPlayer() and ARK_ANIM and ARK_ANIM.Play) or not duree or duree <= 0.1 then return nil end
    local id = e:LookupSequence(SEQ_NOYADE)
    if not id or id < 0 then return nil end
    local avant = e.Ark_GesteNo
    ARK_ANIM:Play(e, SEQ_NOYADE, true, 1)
    local no = e.Ark_GesteNo
    if no == avant then return nil end
    timer.Simple(duree, function()
        if IsValid(e) and ARK_ANIM.StopSi then ARK_ANIM:StopSi(e, no) end     -- encore elle (rien d'autre joue depuis) : arretee
    end)
    return no
end

local function Tenir(self, e)
    if self.tenu[e] or not e:IsPlayer() or not ARK_SUITON.Controle then return end
    self.tenu[e] = true
    local reste = self.H.DUREE - (CurTime() - self.t0)
    if reste > 0.1 then
        local accordee = ARK_SUITON.Controle(e, "root", reste, self.lanceur)
        if accordee then Noyade(e, accordee) end
    end
end

-- SKILL:OnHit(pVictim, bTick)
function ENT:Toucher(e, tick)
    local H = self.H
    local t = CurTime()
    if (self.dern[e] or -99) + H.CD > t then return end
    self.dern[e] = t
    if tick then Tenir(self, e) Degats(self, e, H.DEG_TICK) return end
    if not self.proj[e] and e:IsPlayer() and not self.sansProj[e] then
        -- Arkaia : projection + gel en l'air, puis tenue au sol jusqu'a la fin de la sphere (H.DUREE), soumis a ARK_CC
        -- (« root ») : tenacite et immunites. Refuse : ni projection ni gel, la cible prend les degats de zone. Duree
        -- raccourcie : relachee a son terme (en l'air : elle retombe librement ; au sol : le root d'ARK_CC expire).
        local fin
        if ARK_SUITON.Controle then
            self.tenu[e] = true
            local accordee = ARK_SUITON.Controle(e, "root", H.DUREE - (t - self.t0), self.lanceur)
            if not accordee then
                self.sansProj[e] = true
                Degats(self, e, H.DEG_TICK)
                return
            end
            fin = t + accordee
            Noyade(e, accordee)
        end
        -- projection verticale (ProjectionUp), puis gel en l'air (timer « Suiton_11_Projection », 1 s)
        local st = { origine = e:GetPos(), debut = t, fin = fin }
        self.proj[e] = st
        e:SetVelocity(Vector(0, 0, H.PROJ_HAUT) - Vector(0, 0, e:GetVelocity().z))
        st.gelA = t + 1
        hook.Run("ArkErm_Debug", "hiden : " .. e:Nick() .. " PROJETE")
    else
        Degats(self, e, H.DEG_TICK)
        local o = Vector(math.random(-40, 40), math.random(-40, 40), math.random(0, 100)) * H.S
        self:Reseau(1, e:GetPos() + Vector(0, 0, 88 * H.S) + o)
        util.ScreenShake(e:GetPos(), 4, 6, 0.4, 60)
    end
end

function ENT:Liberer(e, st)
    if not IsValid(e) then return end
    if e:GetMoveType() == MOVETYPE_NONE then e:SetMoveType(st.mt or MOVETYPE_WALK) end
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
    -- sphere : phase 1 (touches = projection), 3,3 -> 3,8 : rien, 3,8 -> 8 s : touches de zone
    if u < H.DUREE then
        local phase = (u < H.PHASE1) and 1 or ((u >= H.PHASE1 + 0.5) and 2 or 0)
        if phase > 0 then
            -- 09/12 (CPU serveur) : la sphere passe en filtre de Cibles, evalue avant la trace de vue : plus de trace pour les
            -- cibles de la marge de 200 u hors de la sphere. La boucle refait le test : memes touches. ark_nv2_cibles_tri 0 : avant.
            local cv = GetConVar("ark_nv2_cibles_tri")
            local centre = self.centre
            local dans = (cv and cv:GetBool()) and function(e) return DansSphere(H, centre, e) end or nil
            for _, e in ipairs(self.cc:Cibles(centre, H.RAYON + 200, dans)) do
                if DansSphere(H, self.centre, e) then self:Toucher(e, phase == 2) end
            end
        end
    end
    -- projetes : gel en l'air, puis ecrasement a 3,8 s (TranslateTo(origine - 50 cm, 0,4 s), 20 degats, atterrissage)
    if not self.ecrase and u >= H.PHASE1 + 0.5 then
        self.ecrase = true
        for e, st in pairs(self.proj) do
            if IsValid(e) and e:Alive() then
                st.gelA = nil
                st.chute = { de = e:GetPos(), t0 = t }
                if e:GetMoveType() ~= MOVETYPE_NONE then st.mt = e:GetMoveType() e:SetMoveType(MOVETYPE_NONE) end
                Degats(self, e, H.DEG_IMPACT)
            end
        end
    end
    for e, st in pairs(self.proj) do
        if not (IsValid(e) and e:Alive()) then
            if IsValid(e) then self:Liberer(e, st) end
            self.proj[e] = nil
        elseif st.fin and t >= st.fin and not st.chute then
            -- Arkaia : controle ARK_CC ecoule (tenacite) avant l'atterrissage : la cible est relachee et retombe librement
            self:Liberer(e, st)
            self.proj[e] = nil
            self.sansProj[e] = true
        elseif st.chute then
            local k = math.Clamp((t - st.chute.t0) / 0.4, 0, 1)
            if k < 1 then
                e:SetPos(LerpVector(k, st.chute.de, st.origine))
                e:SetVelocity(-e:GetVelocity())
            elseif not st.pose then
                st.pose = true
                e:SetPos(st.origine)
                self:Liberer(e, st)
                e:SetVelocity(-e:GetVelocity())
                -- OnLand : releve, etourdi 1 s, fumee d'atterrissage, secousse 20
                if ARK_CC and ARK_CC.Add then ARK_CC.Add(e, "stun", "suiton_hiden", H.STUN, self.lanceur) else ARK_SUITON.Immobiliser(e, H.STUN) end
                self:Reseau(2, st.origine)
                util.ScreenShake(e:GetPos(), 20, 8, 0.8, 80)
                hook.Run("ArkErm_Debug", "hiden : " .. e:Nick() .. " ECRASE au sol")
            end
        elseif st.gelA and t >= st.gelA then
            st.gelA = nil
            st.gelPos = e:GetPos()
            st.mt = (e:IsPlayer() and e:GetMoveType() == MOVETYPE_NONE) and MOVETYPE_WALK or e:GetMoveType()
            e:SetMoveType(MOVETYPE_NONE)
            e:SetVelocity(-e:GetVelocity())
            hook.Run("ArkErm_Debug", "hiden : " .. e:Nick() .. " GELE en l'air")
        elseif st.gelPos then
            e:SetPos(st.gelPos)
        end
    end
    -- secousses 4,3 -> 7,3 s (toutes les 0,2 s) : lanceur 5, zone 8 000 cm : 2
    if u >= H.PHASE1 + 1 and u < H.PHASE1 + 4 and t >= self.secousse then
        self.secousse = t + 0.2
        if IsValid(self.lanceur) then util.ScreenShake(self.lanceur:GetPos(), 5, 10, 0.3, 120) end
        util.ScreenShake(self.point, 2, 10, 0.3, 8000 * H.S)
    end
    if u >= H.DUREE + 8.5 then self:Remove() return end
    self:NextThink(t + 1 / 30)
    return true
end

function ENT:OnRemove()
    for e, st in pairs(self.proj or {}) do self:Liberer(e, st) end
end

-- Arkaia : l'unstuck rend le mouvement (ARK_CC vide, MOVETYPE_WALK) ; le Think du Hiden ne doit pas regeler la cible ensuite.
hook.Add("ARK_PlayerUnstuck", "ArkSuitonHiden_Unstuck", function(ply)
    for _, ent in ipairs(ents.FindByClass("ark_suiton_hiden")) do
        local st = ent.proj and ent.proj[ply]
        if st then
            ent:Liberer(ply, st)
            ent.proj[ply] = nil
            if ent.sansProj then ent.sansProj[ply] = true end
        end
    end
end)

