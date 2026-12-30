-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/cl_retouches.lua
-- ark_doton/cl_retouches.lua (27/11/2026) : RETOUCHES DISCRETES du Doton, rang D « Garde de pierre » (Toshi, apres la DA Pierre + chakra
-- refusee : « trop cartoon », « je voulais pas que tu fasse des retouche enorme » -> « Le Doton, par petites touches »).
-- Version VALIDEE du 06/11 gardee telle quelle (memes rochers de reference, memes couleurs, meme mouvement, memes anneaux d'air, meme hit PCF) ;
-- s'ajoutent seulement, sans contour, sans lueur, sans halo, sans rien de dessine :
--   1. POUSSIERE : le meme nuage brun, plus dense et plus net (fumee de la reference T_Smoke_01, contraste releve) qui se dissout
--      proprement (planche de 16 etapes d'erosion), a la place de la tache floue de 64 px du PCF 1efc_ge_d03 ;
--   2. IMPACT plus fort : debris de pierre et petits eclats (memes rochers de reference en petit) qui retombent, rebondissent et restent au
--      sol un instant avant de s'enfoncer ; la terre se fend (fissures sombres + terre retournee, decalque qui s'efface) ;
--   3. ROCHERS mieux eclaires : vraie carte de normales de la reference + phong discret (roche_rt), lumiere de remplissage douce
--      (les faces a l'ombre ne font plus trou), ombre portee douce au sol sous chaque rocher.
-- Interrupteur : ark_doton_retouches 1|0 (garde.lua, replique ; 0 = rendu valide exact du 06/11). Inactif si ark_doton_pierre_chakra = 1.
-- Textures : D:\ss_doton\outils\gen_tex_retouches.py -> materials/slayn/arkaia/arkaia_doton/rt/.
if SERVER then return end

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local RT = E.RT or {}
E.RT = RT
E.FX_LUA = E.FX_LUA or {}

local sin, cos, min, max, pi, floor, exp = math.sin, math.cos, math.min, math.max, math.pi, math.floor, math.exp
local DOS = "slayn/arkaia/arkaia_doton/rt/"
local MATS = {}
local function M(n)
    local m = MATS[n]
    if not m then m = Material(DOS .. n) MATS[n] = m end
    return m
end

function RT.Actif()
    local pc = GetConVar("ark_doton_pierre_chakra")
    if pc and pc:GetBool() then return false end
    local cv = GetConVar("ark_doton_retouches")
    return not cv or cv:GetBool()
end

local function L(a, b, x)
    local t = (x - a) / (b - a)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return t * t * (3 - 2 * t)
end

local function Sol(p, haut)
    local tr = util.TraceLine({ start = p + Vector(0, 0, haut or 60), endpos = p - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos, tr.HitNormal end
    return Vector(p), Vector(0, 0, 1)
end

local FX = {}
RT._FX = FX
local function Ajouter(e)
    e.t0 = (e.t0 or CurTime()) + (e.retard or 0)
    FX[#FX + 1] = e
    return e
end
local function Vider()
    for i = #FX, 1, -1 do
        local e = FX[i]
        if e.Fin then pcall(e.Fin, e) end
        FX[i] = nil
    end
end
hook.Add("PostCleanupMap", "ArkDotonRT", Vider)

-- ===================================================================================== rochers : eclairage
RT.REMPLI = Vector(0.13, 0.12, 0.11)          -- lumiere ambiante (les faces a l'ombre ne sont plus noires)
RT.CONTRE = Vector(0.30, 0.28, 0.26)          -- contre-jour faible, oppose a la lumiere principale (relief des faces a l'ombre)
local MAT_ROCHE = DOS .. "roche_rt"

-- 07/12 (optimisation, image identique) : les deux lumieres d'un rocher ne dependent que de son lacet et des reglages (E.ROCHE_RENDU,
-- RT.CONTRE). Avant : un Angle, ~8 Vector et 3 tables PAR ROCHER ET PAR IMAGE (des centaines de rochers a l'explosion de la prison) ;
-- sous LuaJIT 2.1 la phase atomique du GC parcourt tous les userdata crees pendant le cycle (a-coups de ~25 ms). Memes calculs, faits une
-- fois par lacet et gardes ; le cache repart a vide si un reglage change (objet ou valeurs de dir, retouchees par calib_roche au banc).
local ROCHE_DEFAUT = { directe = Vector(1.1, 1.1, 1.1), dir = Vector(-0.25, -0.6, -0.75) }
local LUM, LUM_N, LUM_R, LUM_C, LUM_D, LUM_X, LUM_Y, LUM_Z = {}, 0
local function Lumieres(yaw)
    local R = E.ROCHE_RENDU or ROCHE_DEFAUT
    local dir = R.dir
    local dx, dy, dz = dir.x, dir.y, dir.z
    if R ~= LUM_R or RT.CONTRE ~= LUM_C or R.directe ~= LUM_D or dx ~= LUM_X or dy ~= LUM_Y or dz ~= LUM_Z or LUM_N > 512 then
        LUM, LUM_N, LUM_R, LUM_C, LUM_D, LUM_X, LUM_Y, LUM_Z = {}, 0, R, RT.CONTRE, R.directe, dx, dy, dz
    end
    yaw = yaw or 0
    local l = yaw == yaw and LUM[yaw]                -- (yaw ~= yaw : NaN, jamais une cle de table)
    if not l then
        local a = Angle(0, yaw, 0)
        local d = a:Forward() * dx + a:Right() * dy + Vector(0, 0, dz)
        d:Normalize()
        local d2 = Vector(-d.x, -d.y, -0.35)
        d2:Normalize()
        l = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = R.directe, dir = d },
              { type = MATERIAL_LIGHT_DIRECTIONAL, color = RT.CONTRE, dir = d2 } }
        if yaw == yaw then
            LUM[yaw] = l
            LUM_N = LUM_N + 1
        end
    end
    render.ResetModelLighting(RT.REMPLI.x, RT.REMPLI.y, RT.REMPLI.z)
    render.SetLocalModelLights(l)
end

function RT.Habiller(c)
    for i, m in ipairs(c:GetMaterials() or {}) do
        if not string.find(m, "contour", 1, true) then c:SetSubMaterial(i - 1, MAT_ROCHE) end
    end
    c.RT = { yaw = c.ArkDotonYaw or 0 }
    return c.RT
end

-- RenderOverride (rochers du D et debris) : comme Dessiner (ark_doton_roche.lua) + normales, phong, remplissage
function RT.DessinerRoche(c, flags)
    render.SuppressEngineLighting(true)
    Lumieres(c.ArkDotonYaw)
    if c.RT_AMB then render.ResetModelLighting(c.RT_AMB.x, c.RT_AMB.y, c.RT_AMB.z) end
    c:DrawModel(flags)
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

-- ombres portees douces des rochers (table faible : ClientsideModel -> etat)
local OMBRES = setmetatable({}, { __mode = "k" })
function RT.Placer(c, pos, ang, ech)
    local st = c.RT
    if not st then return end
    st.pos, st.ang, st.ech = pos, ang, ech
    if not st.ext then
        local mi, ma = c:GetModelBounds()
        st.ext = (ma - mi) * 0.5
    end
    OMBRES[c] = true
end
function RT.Fin(c)
    if c then OMBRES[c] = nil end
end

local function DessinerOmbres()
    render.SetMaterial(M("rt_ombre"))
    for c in pairs(OMBRES) do
        local st = IsValid(c) and c.RT
        if not st or not st.pos then OMBRES[c] = nil
        else
            local s, n = Sol(st.pos, 10)
            local h = st.pos.z - s.z
            local k = 1 - L(30, 420, h)
            if k > 0.02 then
                local lg = 2 * st.ext.x * st.ech.x * (1.05 + h / 500)
                local la = 2 * max(st.ext.y * st.ech.y, st.ext.z * st.ech.z) * (1.05 + h / 500)
                render.DrawQuadEasy(s + n * 0.8, n, lg, la, Color(255, 255, 255, 120 * k), -(st.ang and st.ang.y or 0))
            end
        end
    end
end

-- ===================================================================================== POUSSIERE dense et nette
local NF = 16
local VP = Vector()
local function Sommet(x, y, z, u, v, r, g, b, a)
    VP:SetUnpacked(x, y, z)
    mesh.Position(VP)
    mesh.TexCoord(0, u, v)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end
local function Quad(p, R, U, taille, rot, image, r, g, b, a)
    if a < 2 then                               -- toujours 4 sommets (compte exact de mesh.Begin)
        -- 05/12 (optimisation) : invisible (translucide, alpha 0) -> quad de taille nulle : meme image, aucun pixel a
        -- remplir (avant : quads de 800 a 2 000 u remplis pour rien, la moitie des quads de chaque passe)
        local x, y, z = p.x, p.y, p.z
        Sommet(x, y, z, 0, 0, r, g, b, 0) Sommet(x, y, z, 0, 0, r, g, b, 0)
        Sommet(x, y, z, 0, 0, r, g, b, 0) Sommet(x, y, z, 0, 0, r, g, b, 0)
        return
    end
    local k = max(0, min(NF - 1, floor(image)))
    local u0, v0 = (k % 4) / 4 + 0.002, floor(k / 4) / 4 + 0.002
    local u1, v1 = u0 + 0.246, v0 + 0.246
    local cr, sr = cos(rot) * taille * 0.5, sin(rot) * taille * 0.5
    local ax, ay, az = R.x * cr + U.x * sr, R.y * cr + U.y * sr, R.z * cr + U.z * sr
    local bx, by, bz = -R.x * sr + U.x * cr, -R.y * sr + U.y * cr, -R.z * sr + U.z * cr
    Sommet(p.x - ax + bx, p.y - ay + by, p.z - az + bz, u0, v0, r, g, b, a)
    Sommet(p.x + ax + bx, p.y + ay + by, p.z + az + bz, u1, v0, r, g, b, a)
    Sommet(p.x + ax - bx, p.y + ay - by, p.z + az - bz, u1, v1, r, g, b, a)
    Sommet(p.x - ax - bx, p.y - ay - by, p.z - az - bz, u0, v1, r, g, b, a)
end

RT.TEINTE = { 164, 147, 122 }                 -- brun de la poussiere du 06/11 (mesuree sur le film valide)
local function PlusLoin(p1, p2) return p1.dd > p2.dd end      -- 05/12 : une seule fermeture (avant : une par image)
local VQ = Vector()                                           -- 05/12 : un seul Vector (avant : un par bouffee et par passe)
local function BouffeesDessin(e, a, cam)
    local P = e.P
    -- tri du plus loin au plus proche
    for _, q in ipairs(P) do
        local f = (1 - exp(-e.frein * min(a, q.vie))) / e.frein
        q.x, q.y, q.z = q.px + q.vx * f, q.py + q.vy * f, q.pz + q.vz * f + q.mz * a
        local dx, dy, dz = q.x - cam.pos.x, q.y - cam.pos.y, q.z - cam.pos.z
        q.dd = dx * dx + dy * dy + dz * dz
    end
    table.sort(P, PlusLoin)
    local T = e.teinte or RT.TEINTE
    for passe = 1, 2 do
        render.SetMaterial(M(passe == 1 and "rt_poussiere" or "rt_poussiere_b"))
        mesh.Begin(MATERIAL_QUADS, #P * 2)
        for _, q in ipairs(P) do
            local u = (a - q.r0) / q.vie
            local ok = (q.var == passe) and u >= 0 and u <= 1
            local im = ok and (u ^ 0.9) * (NF - 1) or 0
            local fr = im - floor(im)
            local s = q.s * (0.55 + 0.45 * (1 - (1 - min(u * 2.2, 1)) ^ 2)) * (1 + 0.18 * u)
            local al = ok and 255 * min(u * 12, 1) or 0
            local pos = VQ
            pos:SetUnpacked(q.x, q.y, q.z)
            local rot = q.rot + q.w * a
            local sh = q.sh
            Quad(pos, cam.R, cam.U, s, rot, floor(im), T[1] * sh, T[2] * sh, T[3] * sh, al * (1 - fr))
            Quad(pos, cam.R, cam.U, s, rot, floor(im) + 1, T[1] * sh, T[2] * sh, T[3] * sh, al * fr)
        end
        mesh.End()
    end
end

-- o : pos (au sol), n (bouffees), rayon, taille, vie, monte (u/s), etale (u/s)
function RT.Poussiere(o)
    local s = Sol(o.pos)
    local P = {}
    local n = o.n or 6
    for i = 1, n do
        local an = (i / n) * 2 * pi + math.Rand(-0.5, 0.5)
        local dd = (i == 1 and not o.anneau) and 0 or math.Rand(o.anneau and 0.85 or 0.35, 1) * (o.rayon or 40)
        local dir = Vector(cos(an), sin(an), 0)
        local tl = (o.taille or 90) * math.Rand(0.75, 1.2) * ((i == 1) and 1.15 or 1)
        P[i] = { px = s.x + dir.x * dd, py = s.y + dir.y * dd, pz = s.z + (o.hauteur or 0) + tl * (o.bas or 0.33) + math.Rand(0, o.bas and 6 or 12),
                 vx = dir.x * (o.etale or 55) * math.Rand(0.6, 1.3), vy = dir.y * (o.etale or 55) * math.Rand(0.6, 1.3), vz = math.Rand(8, 22),
                 mz = (o.monte or 16) * math.Rand(0.6, 1.2), s = tl, vie = (o.vie or 1.4) * math.Rand(0.8, 1.15), r0 = math.Rand(0, 0.07),
                 rot = math.Rand(0, 6.28), w = math.Rand(-0.5, 0.5), sh = math.Rand(0.92, 1.05), var = (i % 2) + 1 }
    end
    local vie = 0
    for _, q in ipairs(P) do vie = max(vie, q.r0 + q.vie) end
    return Ajouter({ pos = s, P = P, vie = vie + 0.05, frein = o.frein or 2.4, retard = o.retard, teinte = o.teinte, Dessin = BouffeesDessin })
end

-- ===================================================================================== DEBRIS et ECLATS (memes rochers, en petit)
local function Modele(k)
    local d = E.ROCHES and E.ROCHES[k]
    return d and d.mdl or ("models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_" .. k .. ".mdl")
end
local VD = Vector()                                           -- 07/12 : Vector recycle des Penser (SetPos et SetScale copient)
local function DebrisPenser(e, a)
    local dt = FrameTime()
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            if not d.pose then
                d.vz = d.vz - e.g * dt
                d.x, d.y, d.z = d.x + d.vx * dt, d.y + d.vy * dt, d.z + d.vz * dt
                local bas = e.sol + d.r
                if d.z <= bas then
                    d.z = bas
                    if d.vz < -90 and d.rebonds < 2 then
                        d.vz = -d.vz * 0.30
                        d.vx, d.vy = d.vx * 0.5, d.vy * 0.5
                        d.w = d.w * 0.5
                        d.rebonds = d.rebonds + 1
                    else
                        d.pose = true                        -- reste au sol
                    end
                end
                d.ang:RotateAroundAxis(d.ax, d.w * dt)
            end
            local u = a / d.vie
            local z = d.z - (e.moteur and 0 or d.r * 2.2 * L(0.78, 1.0, u))      -- s'enfonce dans le sol a la fin (rang A : retrecit, origine hors du sol)
            local ech = d.e * (1 - (e.moteur and 1 or 0.35) * L(0.85, 1.0, u))
            -- 07/12 (optimisation, image identique) : Vector recycles (SetPos et SetScale copient), et rien a reposer pour un debris
            -- pose au sol dont position et echelle n'ont pas bouge depuis l'image d'avant (angles figes une fois pose)
            if not (d.pose and d.xp == d.x and d.yp == d.y and d.zp == z and d.ep == ech) then
                d.xp, d.yp, d.zp, d.ep = d.x, d.y, z, ech
                VD:SetUnpacked(d.x, d.y, z)
                d.c:SetPos(VD)
                d.c:SetAngles(d.ang)
                VD:SetUnpacked(ech, ech, ech)
                d.c.Matrice:SetScale(VD)
                d.c:EnableMatrix("RenderMultiply", d.c.Matrice)
            end
            d.c:SetNoDraw(u > 1)
        end
    end
end
-- 08/12 (optimisation FPS, relais pour Slayn) : RESERVE des rochers de RT.Debris. Avant : un ClientsideModel cree puis detruit par rocher
-- (68 par claque des Machoires, 140 au firmament). Les rochers d'un debris fini sont caches (SetNoDraw) et gardes par modele ; le
-- debris suivant les reprend et remet tout leur etat comme a la creation (angles nuls, matrice identite, NoDraw, RenderOverride, RT).
-- Au plus RES_MAX par modele (le reste est detruit comme avant) ; tout est detruit apres RES_ATTENTE s sans debris fini.
-- Les autres effets (glisse, aspiration, dalles, couronne) gardent leurs propres rochers, detruits comme avant (pas de c.ArkReserve).
local RESERVE = RT._RESERVE or {}                     -- [modele] = { rochers caches } (garde au rechargement du fichier)
RT._RESERVE = RESERVE
local RES_MAX, RES_ATTENTE = 40, 12
local function ReserveVider()
    for mdl, l in pairs(RESERVE) do
        for i = #l, 1, -1 do
            if IsValid(l[i]) then l[i]:Remove() end
            l[i] = nil
        end
        RESERVE[mdl] = nil
    end
end
RT.ReserveVider = ReserveVider
local function Prendre(mdl)
    local l = RESERVE[mdl]
    while l and #l > 0 do
        local c = l[#l]
        l[#l] = nil
        if IsValid(c) then return c, true end
    end
    return ClientsideModel(mdl, RENDERGROUP_OPAQUE), false
end
local function DebrisFin(e)
    local garde = false
    for _, d in ipairs(e.P) do
        local c = d.c
        if IsValid(c) then
            local mdl = c.ArkReserve
            local l = mdl and RESERVE[mdl]
            if mdl and not l then l = {} RESERVE[mdl] = l end
            if l and #l < RES_MAX then
                c:SetNoDraw(true)
                l[#l + 1] = c
                garde = true
            else
                c:Remove()
            end
        end
    end
    if garde then timer.Create("ArkDotonRT_Reserve", RES_ATTENTE, 1, ReserveVider) end
end
-- o : pos, n, v (vitesse horizontale), haut (vitesse verticale), emin, emax (echelle des rochers), vie (s au sol compris), yaw, r0
function RT.Debris(o)
    local s = Sol(o.pos)
    local P = {}
    for i = 1, o.n or 10 do
        local k = math.random(1, 5)
        local mdl = Modele(k)
        local c, repris = Prendre(mdl)
        if IsValid(c) then
            if repris then                                    -- 08/12 : rocher de la reserve -> etat d'un rocher neuf
                c:SetNoDraw(false)
                c:SetAngles(angle_zero)
                c.Matrice:Identity()
                c.ArkDotonYaw = o.yaw or 0
                c.RT = { yaw = c.ArkDotonYaw }                -- RT.Habiller sans les SetSubMaterial (deja poses, memes matieres)
                c.RenderOverride = nil
            else
                c.ArkReserve = mdl
                c:DrawShadow(false)
                c:SetRenderBounds(Vector(-200, -200, -200), Vector(200, 200, 200))
                c.Matrice = Matrix()
                c.ArkDotonYaw = o.yaw or 0
                RT.Habiller(c)
            end
            if not o.moteur then c.RenderOverride = RT.DessinerRoche end      -- o.moteur : eclairage du moteur (rang A, voir RT.ClaqueA)
            local an = o.dir and (math.atan2(o.dir.y, o.dir.x) + math.Rand(-(o.cone or 0.6), o.cone or 0.6)) or math.Rand(0, 6.283)
            local v = (o.v or 260) * math.Rand(o.vmin or 0.4, 1.2)
            local e_ = math.Rand(o.emin or 0.06, o.emax or 0.16)
            local mi, ma = c:GetModelBounds()
            local px, py = o.pos.x + cos(an) * (o.r0 or 8), o.pos.y + sin(an) * (o.r0 or 8)
            if o.etale then local k = math.Rand(-1, 1) * o.etale px, py = px + o.etale_dir.x * k, py + o.etale_dir.y * k end
            P[#P + 1] = { c = c, x = px, y = py, z = max(o.pos.z + (o.dz and math.Rand(0, o.dz) or 0), s.z + 4),
                vx = cos(an) * v, vy = sin(an) * v, vz = (o.haut or 380) * math.Rand(0.5, 1.2), ang = AngleRand(), ax = VectorRand():GetNormalized(),
                w = math.Rand(250, 800) / math.max(1, e_ * 0.6) * (math.random() < 0.5 and -1 or 1), e = e_, r = min(ma.z - mi.z, ma.y - mi.y) * 0.5 * e_,
                vie = (o.vie or 2.2) * math.Rand(0.85, 1.15), rebonds = 0 }
            c:SetPos(Vector(P[#P].x, P[#P].y, P[#P].z))
            c.Matrice:SetScale(Vector(e_, e_, e_))
            c:EnableMatrix("RenderMultiply", c.Matrice)
        end
    end
    local vie = 0
    for _, d in ipairs(P) do vie = max(vie, d.vie) end
    return Ajouter({ P = P, vie = vie + 0.05, g = o.g or 900, sol = s.z, retard = o.retard, moteur = o.moteur, Penser = DebrisPenser, Fin = DebrisFin })
end

-- ===================================================================================== TERRE FENDUE (decalque sombre qui s'efface)
local function FissuresDessin(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local ouv = 0.7 + 0.3 * (1 - (1 - min(a / 0.12, 1)) ^ 3)         -- la terre s'ouvre vite
    local al = min(a / 0.05, 1) * (1 - L(0.70, 1.0, u))
    -- 07/12 (optimisation, image identique) : les deux points du decalque ne bougent pas (pos et n fixes) : calcules une fois (memes
    -- operations) au lieu de 4 Vector par fissure et par image
    local p5, p7 = e.p5, e.p7
    if not p5 then
        p5, p7 = e.pos + e.n * 0.5, e.pos + e.n * 0.7
        e.p5, e.p7 = p5, p7
    end
    render.SetMaterial(M("rt_sol"))
    render.DrawQuadEasy(p5, e.n, e.taille * 0.85 * ouv, e.taille * 0.85 * ouv, Color(255, 255, 255, 255 * al), e.rot + 40)
    render.SetMaterial(M("rt_fissures"))
    render.DrawQuadEasy(p7, e.n, e.taille * ouv, e.taille * ouv, Color(255, 255, 255, 255 * al), e.rot)
end
function RT.Fissures(o)
    local p, n = Sol(o.pos)
    return Ajouter({ pos = p, n = n, taille = o.taille or 240, vie = o.vie or 3.6, rot = math.Rand(0, 360), retard = o.retard, Sol = FissuresDessin })
end

-- ===================================================================================== hooks
hook.Add("Think", "ArkDotonRT", function()
    local t = CurTime()
    local i = 1
    while i <= #FX do
        local e = FX[i]
        local a = t - e.t0
        if a > (e.vie or 30) then      -- 27/11 S V4 : effet sans vie = toute la file bloquee (film 1)
            if e.Fin then pcall(e.Fin, e) end
            table.remove(FX, i)
        else
            if e.Penser and a >= 0 then
                local ok, err = pcall(e.Penser, e, a)
                if not ok then ErrorNoHalt("[ArkDoton RT] " .. tostring(err) .. "\n") e.Penser = nil end
            end
            i = i + 1
        end
    end
end)

-- sol (ombres, terre fendue) apres les opaques : les persos debout dessus les cachent normalement
hook.Add("PostDrawOpaqueRenderables", "ArkDotonRT", function(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local t = CurTime()
    for _, e in ipairs(FX) do
        if e.Sol then
            local a = t - e.t0
            if a >= 0 then
                local ok, err = pcall(e.Sol, e, a)
                if not ok then ErrorNoHalt("[ArkDoton RT] " .. tostring(err) .. "\n") e.Sol = nil end
            end
        end
    end
    local ok, err = pcall(DessinerOmbres)
    if not ok then ErrorNoHalt("[ArkDoton RT] " .. tostring(err) .. "\n") end
end)

local CAM = { pos = Vector(), R = Vector(), U = Vector() }
hook.Add("PostDrawTranslucentRenderables", "ArkDotonRT", function(prof, ciel, ciel3d)
    if prof or ciel or ciel3d then return end
    if FX[1] == nil then return end                 -- 07/12 : aucun effet en cours (le plus souvent) : ni EyePos ni EyeAngles (4 userdata/image)
    local t = CurTime()
    local ea = EyeAngles()
    CAM.pos, CAM.R, CAM.U = EyePos(), ea:Right(), ea:Up()
    for _, e in ipairs(FX) do
        if e.Dessin then
            local a = t - e.t0
            if a >= 0 then
                local ok, err = pcall(e.Dessin, e, a, CAM)
                if not ok then ErrorNoHalt("[ArkDoton RT] " .. tostring(err) .. "\n") e.Dessin = nil end
            end
        end
    end
end)

-- ===================================================================================== compositions (serveur -> client, ctx:Fx)
local function Yaw(ang) return ang and ang.y or 0 end

-- poussiere de terre (memes instants et endroits que 1efc_ge_d03)
function RT.PoussiereSol(pos, yaw)
    RT.Poussiere({ pos = pos, n = 6, rayon = 46, taille = 96, vie = 1.45, monte = 18, etale = 50 })
end

-- impact principal (au sol sous la cible) : en plus du hit valide (PCF) : debris, eclats, terre fendue
function RT.Impact(pos, yaw, k)
    k = k or 1
    RT.Fissures({ pos = pos, taille = 250 * k, vie = 3.6 })
    RT.Debris({ pos = pos + Vector(0, 0, 12), n = math.floor(12 * k + 0.5), v = 230 * k, haut = 420, emin = 0.07 * k, emax = 0.15 * k, vie = 2.4, yaw = yaw, r0 = 14 * k })
    RT.Debris({ pos = pos + Vector(0, 0, 16), n = math.floor(16 * k + 0.5), v = 330 * k, haut = 520, emin = 0.025, emax = 0.05, vie = 2.0, yaw = yaw, r0 = 10 * k })
end

-- rocher suivant au meme endroit : quelques eclats de plus
function RT.Choc(pos, yaw)
    local s = Sol(pos)
    RT.Debris({ pos = Vector(pos.x, pos.y, max(pos.z, s.z + 10)), n = 3, v = 200, haut = 300, emin = 0.05, emax = 0.11, vie = 2.0, yaw = yaw })
    RT.Debris({ pos = Vector(pos.x, pos.y, max(pos.z, s.z + 10)), n = 6, v = 300, haut = 380, emin = 0.02, emax = 0.045, vie = 1.7, yaw = yaw })
end

E.FX_LUA["arkaia_doton_rt_poussiere"] = function(pos, ang) RT.PoussiereSol(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_rt_impact"] = function(pos, ang, cp1) RT.Impact(pos, Yaw(ang), cp1 or 1) end
E.FX_LUA["arkaia_doton_rt_choc"] = function(pos, ang) RT.Choc(pos, Yaw(ang)) end

-- =====================================================================================================================================
-- RANG C « Pilon de granit » (27/11, apres validation des retouches du D) : memes principes, AU SOL (regle de Toshi du 06/11 : a
-- l'impact, pas de pierres qui volent en l'air). Motte de terre eclairee (relief, ombre douce), poussiere de sortie et d'impact dense
-- et nette, pierres et eclats qui GLISSENT au sol, terre fendue et retournee. Dalles et choc du PCF valide gardes.
-- =====================================================================================================================================

-- pierres et eclats qui glissent au sol depuis l'impact (jamais en l'air : petit saut de quelques unites au plus)
local function GlissePenser(e, a)
    local dt = FrameTime()
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local f = exp(-e.frein * dt)
            d.vx, d.vy = d.vx * f, d.vy * f
            d.x, d.y = d.x + d.vx * dt, d.y + d.vy * dt
            d.vz = d.vz - 900 * dt
            d.h = max(0, d.h + d.vz * dt)
            if d.h <= 0 then d.vz = 0 end
            local v = math.sqrt(d.vx * d.vx + d.vy * d.vy)
            d.ang:RotateAroundAxis(Vector(0, 0, 1), d.w * dt * min(v / 150, 1))
            local u = a / d.vie
            local z = e.sol + d.r + d.h - d.r * 2.2 * L(0.80, 1.0, u)       -- s'enfonce a la fin
            d.c:SetPos(Vector(d.x, d.y, z))
            d.c:SetAngles(d.ang)
            d.c:SetNoDraw(u > 1 or a < 0)
        end
    end
end
-- o : pos (au sol), n, r0 (rayon de depart), v (vitesse de glisse), emin, emax, vie, yaw
function RT.Glisse(o)
    local s = Sol(o.pos)
    local P = {}
    for i = 1, o.n or 10 do
        local k = math.random(1, 5)
        local c = ClientsideModel(Modele(k), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:DrawShadow(false)
            c:SetRenderBounds(Vector(-60, -60, -60), Vector(60, 60, 60))
            c.Matrice = Matrix()
            c.ArkDotonYaw = o.yaw or 0
            RT.Habiller(c)
            c.RenderOverride = RT.DessinerRoche
            local an = math.Rand(0, 6.283)
            local e_ = math.Rand(o.emin or 0.05, o.emax or 0.12)
            c.Matrice:SetScale(Vector(e_, e_ * math.Rand(0.8, 1.1), e_ * math.Rand(0.6, 0.85)))   -- pierres plates, posees
            c:EnableMatrix("RenderMultiply", c.Matrice)
            local mi, ma = c:GetModelBounds()
            local r0 = (o.r0 or 30) * math.Rand(0.5, 1.1)
            local v = (o.v or 220) * math.Rand(0.45, 1.15)
            local ang = Angle(0, math.Rand(0, 360), 0)
            P[#P + 1] = { c = c, x = s.x + cos(an) * r0, y = s.y + sin(an) * r0, vx = cos(an) * v, vy = sin(an) * v, vz = math.Rand(20, 70), h = 0,
                          ang = ang, w = math.Rand(-260, 260), r = (ma.z - mi.z) * 0.5 * e_ * 0.7, vie = (o.vie or 2.4) * math.Rand(0.85, 1.15) }
            c:SetPos(Vector(P[#P].x, P[#P].y, s.z))
            c:SetAngles(ang)
            c:SetNoDraw(true)
        end
    end
    local vie = 0
    for _, d in ipairs(P) do vie = max(vie, d.vie) end
    return Ajouter({ P = P, vie = vie + 0.05, sol = s.z, frein = o.frein or 3.2, retard = o.retard, Penser = GlissePenser, Fin = DebrisFin })
end

-- motte de terre (meme forme, meme texture, meme mouvement que la particule du PCF : +12 u, 140 u/s vers le haut, gravite 350, 1 s) :
-- eclairee comme les rochers (relief tire de sa texture) et posee sur une ombre douce
RT.MOTTE_AMB = Vector(0.36, 0.34, 0.32)
RT.MOTTE_DIR = Vector(0.70, 0.68, 0.65)
local function MotteDessin(c)
    local R = E.ROCHE_RENDU or { dir = Vector(-0.25, -0.6, -0.75) }
    local a = Angle(0, c.ArkDotonYaw or 0, 0)
    local d = a:Forward() * R.dir.x + a:Right() * R.dir.y + Vector(0, 0, R.dir.z)
    d:Normalize()
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(RT.MOTTE_AMB.x, RT.MOTTE_AMB.y, RT.MOTTE_AMB.z)
    render.SetLocalModelLights({ { type = MATERIAL_LIGHT_DIRECTIONAL, color = RT.MOTTE_DIR, dir = d } })
    c:DrawModel()
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end
local function MottePenser(e, a)
    if not IsValid(e.c) then return end
    local z = 12 + 140 * a - 175 * a * a
    e.c:SetPos(e.pos + Vector(0, 0, z))
    e.c:SetNoDraw(a > 1.0)
end
local function MotteSol(e, a)
    if a > 1.0 then return end
    local z = 12 + 140 * a - 175 * a * a
    local k = L(-24, 6, z - 12)                                                   -- ombre tant que la motte depasse du sol
    if k < 0.02 then return end
    render.SetMaterial(M("rt_ombre"))
    render.DrawQuadEasy(e.pos + e.n * 0.6, e.n, 118, 118, Color(255, 255, 255, 150 * k), e.yaw)
end
function RT.Motte(pos, yaw)
    local c = ClientsideModel("models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_motte.mdl", RENDERGROUP_OPAQUE)
    if not IsValid(c) then return end
    c:SetMaterial(DOS .. "motte_rt")
    c:DrawShadow(false)
    c:SetRenderBounds(Vector(-120, -120, -120), Vector(120, 120, 120))
    c.ArkDotonYaw = yaw
    c:SetAngles(Angle(-90, yaw or 0, 0))                    -- le maillage a son haut en +X (particule « Render models ») : X vers le haut
    c:SetPos(pos + Vector(0, 0, 12))
    c.RenderOverride = MotteDessin
    local p, n = Sol(pos)
    return Ajouter({ c = c, pos = Vector(pos), n = n, yaw = yaw or 0, vie = 1.05, Penser = MottePenser, Sol = MotteSol,
                     Fin = function(e) if IsValid(e.c) then e.c:Remove() end end })
end

-- poussiere de sortie du bloc (remplace cmb12_ge_g01 : s_nuage, s_volutes, s_coeur)
function RT.PoussiereSortieC(pos, yaw)
    RT.Poussiere({ pos = pos, n = 5, rayon = 42, taille = 86, vie = 1.4, monte = 20, etale = 45 })
end

-- impact du rang C : poussiere rasante dense (remplace i_nuage et c_fumee), terre fendue et retournee, pierres et eclats au sol
function RT.ImpactC(pos, yaw)
    RT.Poussiere({ pos = pos, n = 7, rayon = 95, anneau = true, taille = 64, bas = 0.12, vie = 1.2, monte = 4, etale = 120 })
    RT.Fissures({ pos = pos, taille = 235, vie = 3.8 })
    RT.Glisse({ pos = pos, n = 8, r0 = 46, v = 230, emin = 0.13, emax = 0.24, vie = 2.6, yaw = yaw })
    RT.Glisse({ pos = pos, n = 12, r0 = 38, v = 320, emin = 0.05, emax = 0.09, vie = 2.2, yaw = yaw })
end

E.FX_LUA["arkaia_doton_rt_motte"] = function(pos, ang) RT.Motte(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_rt_sortie_c"] = function(pos, ang) RT.PoussiereSortieC(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_rt_impact_c"] = function(pos, ang) RT.ImpactC(pos, Yaw(ang)) end

-- =====================================================================================================================================
-- RANG B « Motte de terre » (27/11, apres validation des retouches du C) : meme methode. Sortie et impact du PCF valide gardes (trou,
-- fissures, couronne, roches qui poussent, onde, cratere, flash) ; poussieres (nuage, anneau, bouffee, nappe, colonne) remplacees par
-- la poussiere dense et nette ; debris remplaces par des roches du D qui CULBUTENT, retombent loin de la victime et restent au sol ;
-- terre fendue et retournee ; bloc mieux eclaire (normales, phong discret, ombre douce).
-- =====================================================================================================================================
RT.TEINTE_B = { 156, 128, 98 }

-- colonne de poussiere : bouffees empilees qui montent (le bas degage vite : la victime reste visible)
function RT.Colonne(o)
    local s = Sol(o.pos)
    local P = {}
    local n = o.n or 5
    for i = 1, n do
        local h = (o.base or 70) + (i - 1) * (o.pas or 42)
        local tl = (o.taille or 110) * math.Rand(0.85, 1.15) * (1 - 0.06 * (i - 1))
        local an = math.Rand(0, 6.283)
        P[i] = { px = s.x + cos(an) * 14, py = s.y + sin(an) * 14, pz = s.z + h, vx = cos(an) * 12, vy = sin(an) * 12, vz = (o.vz or 70) * math.Rand(0.8, 1.2),
                 mz = (o.monte or 30) * math.Rand(0.7, 1.2), s = tl, vie = (o.vie or 1.7) * math.Rand(0.85, 1.1), r0 = (i - 1) * (o.decale or 0.05),
                 rot = math.Rand(0, 6.28), w = math.Rand(-0.4, 0.4), sh = math.Rand(0.92, 1.04), var = (i % 2) + 1 }
    end
    local vie = 0
    for _, q in ipairs(P) do vie = max(vie, q.r0 + q.vie) end
    return Ajouter({ pos = s, P = P, vie = vie + 0.05, frein = o.frein or 1.6, retard = o.retard, teinte = o.teinte, Dessin = BouffeesDessin })
end

-- sortie du bloc (remplace n_nuage, pp_anneau, pp_colonne du PCF ; trou, fissures, couronne, roches qui poussent : PCF valide)
function RT.SortieB(pos, yaw)
    RT.Poussiere({ pos = pos, n = 6, rayon = 70, anneau = true, taille = 90, bas = 0.22, vie = 1.4, monte = 14, etale = 70, teinte = RT.TEINTE_B })
    RT.Colonne({ pos = pos, n = 4, base = 60, pas = 40, taille = 105, vie = 1.5, vz = 55, monte = 24, teinte = RT.TEINTE_B, retard = 0.06 })
end

-- impact (remplace pp_i_bouffee, pp_i_sol, pp_i_colonne et les debris pp_d_* ; onde, cratere, flash : PCF valide)
function RT.ImpactB(pos, yaw, parCible)
    RT.Poussiere({ pos = pos, n = 6, rayon = 100, anneau = true, taille = 82, bas = 0.18, vie = 1.4, monte = 8, etale = 110, teinte = RT.TEINTE_B })
    RT.Colonne({ pos = pos, n = 5, base = 95, pas = 46, taille = 125, vie = 1.8, vz = 80, monte = 34, teinte = RT.TEINTE_B, retard = 0.12 })
    RT.Fissures({ pos = pos, taille = 240, vie = 3.8 })
    -- gros morceaux, eclats, graviers : ils culbutent, retombent a l'ecart du centre (la victime au sol reste visible) et restent un instant
    RT.Debris({ pos = pos + Vector(0, 0, 30), n = 7, v = 175, vmin = 0.6, haut = 360, emin = 0.38, emax = 0.60, vie = 3.0, yaw = yaw, r0 = 45 })
    RT.Debris({ pos = pos + Vector(0, 0, 30), n = 14, v = 230, vmin = 0.5, haut = 430, emin = 0.12, emax = 0.22, vie = 2.7, yaw = yaw, r0 = 32 })
    RT.Debris({ pos = pos + Vector(0, 0, 24), n = 20, v = 270, vmin = 0.4, haut = 470, emin = 0.05, emax = 0.09, vie = 2.4, yaw = yaw, r0 = 24 })
end

E.FX_LUA["arkaia_doton_rt_sortie_b"] = function(pos, ang) RT.SortieB(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_rt_impact_b"] = function(pos, ang, cp1) RT.ImpactB(pos, Yaw(ang), (cp1 or 1) > 1.5) end

-- =====================================================================================================================================
-- RANG A « Machoires de schiste » (27/11, apres validation des retouches du B) : meme methode. Murs, ondes, graviers, cratere, morceaux
-- du PCF valide gardes (sous-systemes de « tout » lances seuls) ; seuls les nuages d'air (p*_air_rapide, p*_air_large) sont remplaces
-- par un souffle d'air dense et net, etire le long de la ligne de contact (air ecrase entre les 2 murs, pas une explosion) ; en plus :
-- morceaux de murs et eclats qui culbutent, retombent autour et restent au sol, terre fendue sous la ligne de contact, ombre douce des
-- murs au sol. Couleur des murs inchangee (materiau du PCF).
-- =====================================================================================================================================
RT.TEINTE_AIR = { 168, 152, 128 }

-- ombres douces posees par une entite a chaque image (murs) : purgees si elles ne sont plus mises a jour
local OMBRES_POSEES = {}
function RT.OmbreMur(cle, pos, dir, longueur, largeur, k)
    OMBRES_POSEES[cle] = { pos = pos, dir = dir, L = longueur, W = largeur, k = k, t = CurTime() }
end
local function DessinerOmbresMurs()
    local t = CurTime()
    local n = 0
    for cle, o in pairs(OMBRES_POSEES) do
        if t - o.t > 0.12 then OMBRES_POSEES[cle] = nil elseif o.k > 0.02 then n = n + 1 end
    end
    if n == 0 then return end
    render.SetMaterial(M("rt_ombre"))
    mesh.Begin(MATERIAL_QUADS, n)
    for _, o in pairs(OMBRES_POSEES) do
        if o.k > 0.02 then
            local s, nn = Sol(o.pos, 200)
            s = s + nn * 0.9
            local f = Vector(o.dir.x, o.dir.y, 0)
            f:Normalize()
            local c = Vector(-f.y, f.x, 0)
            local a, b = f * (o.L * 0.5), c * (o.W * 0.5)
            local al = 170 * o.k
            local p1, p2, p3, p4 = s - a - b, s + a - b, s + a + b, s - a + b
            Sommet(p1.x, p1.y, p1.z, 0, 0, 255, 255, 255, al)
            Sommet(p2.x, p2.y, p2.z, 1, 0, 255, 255, 255, al)
            Sommet(p3.x, p3.y, p3.z, 1, 1, 255, 255, 255, al)
            Sommet(p4.x, p4.y, p4.z, 0, 1, 255, 255, 255, al)
        end
    end
    mesh.End()
end
hook.Add("PostDrawOpaqueRenderables", "ArkDotonRT_OmbresMurs", function(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local ok, err = pcall(DessinerOmbresMurs)
    if not ok then ErrorNoHalt("[ArkDoton RT] " .. tostring(err) .. "\n") end
end)

-- souffle d'air au contact d'une paire de murs : centre, direction de la ligne de contact (yaw)
function RT.ClaqueA(pos, yaw)
    local s = Sol(pos)
    local f = Angle(0, yaw, 0):Forward()
    local r = Angle(0, yaw, 0):Right()
    -- bouffees le long de la ligne : elles s'etalent le long de la fente et montent un peu (air chasse par les bouts et par le haut)
    for i = -3, 3 do
        local q = s + f * (i * 85 + math.Rand(-20, 20))
        local dirl = f * (i == 0 and 0 or (i / math.abs(i))) * math.Rand(110, 190)
        RT.Poussiere({ pos = q, n = 3, rayon = 44, taille = 140 - math.abs(i) * 10, bas = 0.26, vie = 1.4, monte = 24, etale = 46,
                       frein = 2.2, teinte = RT.TEINTE_AIR, retard = math.abs(i) * 0.015 })
    end
    -- terre fendue sous la ligne de contact
    for i = -1, 1 do RT.Fissures({ pos = s + f * (i * 200), taille = 260, vie = 4.2 }) end
    -- morceaux de murs et eclats : ils partent de la fente, culbutent, retombent autour et restent un instant
    -- morceaux des 2 murs (remplacent les morceaux du PCF, noirs dans les bancs actuels) : projetes vers l'exterieur depuis chaque mur
    for _, cote in ipairs({ -1, 1 }) do
        local m = s + r * (cote * 110) + Vector(0, 0, 40)
        local dir = r * cote
        -- tailles et nombres du PCF valide (roche_p ~43 u x rayon : gros 2,6-4, moyens 1-2, graviers 0,35-0,65 ; gravite 2 400)
        RT.Debris({ pos = m, n = 7, v = 330, vmin = 0.5, haut = 620, emin = 2.3, emax = 3.6, vie = 2.8, r0 = 10, dir = dir, cone = 0.5,
                    etale = 420, etale_dir = f, dz = 220, g = 2400 })
        RT.Debris({ pos = m, n = 12, v = 420, vmin = 0.45, haut = 780, emin = 1.0, emax = 1.9, vie = 2.6, r0 = 10, dir = dir, cone = 0.7,
                    etale = 460, etale_dir = f, dz = 240, g = 2400 })
        RT.Debris({ pos = m, n = 15, v = 480, vmin = 0.4, haut = 900, emin = 0.35, emax = 0.65, vie = 2.3, r0 = 10, dir = dir, cone = 0.9,
                    etale = 480, etale_dir = f, dz = 180, g = 2400 })
    end
end

E.FX_LUA["arkaia_doton_rt_claque_a"] = function(pos, ang) RT.ClaqueA(pos, Yaw(ang)) end

-- =====================================================================================================================================
-- RANG S « Tombeau du firmament » (27/11) : sol qui tremble (cailloux qui sautillent), impact au sol plus fort : grosses roches du D
-- projetees en etoile qui culbutent et restent au sol, tas au centre, terre fendue et retournee, poussiere basse dense qui roule vers
-- l'exterieur. Feu, trainee, explosion, fumee grise et colonne de la meteorite (PCF valide) : inchanges.
-- =====================================================================================================================================
RT.TEINTE_S = { 150, 132, 112 }
function RT.PreS(pos, yaw)
    for i = 1, 9 do
        local an = math.Rand(0, 6.283)
        local q = pos + Vector(math.cos(an), math.sin(an), 0) * math.Rand(60, 520)
        RT.Debris({ pos = q + Vector(0, 0, 4), n = 2, v = 40, haut = 190, emin = 0.08, emax = 0.16, vie = 1.4, r0 = 6, retard = math.Rand(0, 1.3), g = 1200 })
    end
end
function RT.ImpactS(pos, yaw)
    RT.Fissures({ pos = pos, taille = 760, vie = 4.5 })
    RT.Poussiere({ pos = pos, n = 10, rayon = 300, anneau = true, taille = 190, bas = 0.16, vie = 1.9, monte = 10, etale = 260, teinte = RT.TEINTE_S, retard = 0.05 })
    RT.Debris({ pos = pos + Vector(0, 0, 40), n = 12, v = 520, vmin = 0.5, haut = 640, emin = 1.4, emax = 2.6, vie = 3.4, r0 = 90, g = 1600 })
    RT.Debris({ pos = pos + Vector(0, 0, 40), n = 26, v = 640, vmin = 0.4, haut = 760, emin = 0.5, emax = 1.1, vie = 3.1, r0 = 70, g = 1600 })
    RT.Debris({ pos = pos + Vector(0, 0, 30), n = 40, v = 720, vmin = 0.3, haut = 860, emin = 0.15, emax = 0.35, vie = 2.7, r0 = 60, g = 1600 })
    RT.Debris({ pos = pos + Vector(0, 0, 20), n = 10, v = 90, vmin = 0.3, haut = 240, emin = 0.9, emax = 1.8, vie = 3.6, r0 = 70, g = 1600 })      -- tas au centre
end
E.FX_LUA["arkaia_doton_rt_pre_s"] = function(pos, ang) RT.PreS(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_rt_impact_s"] = function(pos, ang) RT.ImpactS(pos, Yaw(ang)) end

-- =====================================================================================================================================
-- RANG S V2 (27/11, Toshi : « c'est un rang S quoi ») : sol qui tremble sur 1 200 u, roches et mottes arrachees du sol qui montent vers la
-- boule geante, puis explosion de terre geante sans feu : gerbe de roches tres haute, onde de poussiere rasante qui traverse le plan,
-- nuage massif qui roule et monte, cratere et fissures larges.
-- =====================================================================================================================================
function RT.PreS2(pos)
    for i = 1, 18 do
        local an = math.Rand(0, 6.283)
        local q = pos + Vector(math.cos(an), math.sin(an), 0) * math.Rand(100, 1150)
        RT.Debris({ pos = q + Vector(0, 0, 4), n = 2, v = 40, haut = 210, emin = 0.10, emax = 0.22, vie = 1.4, r0 = 8, retard = math.Rand(0, 1.3), g = 1200 })
    end
    for i = 1, 6 do
        local an = math.Rand(0, 6.283)
        RT.Poussiere({ pos = pos + Vector(math.cos(an), math.sin(an), 0) * math.Rand(200, 1000), n = 2, rayon = 30, taille = 90, bas = 0.2, vie = 1.2, monte = 12, etale = 20, teinte = RT.TEINTE_S, retard = math.Rand(0, 1.2) })
    end
end

-- roches arrachees du sol qui montent jusqu'a la boule (haut) et y entrent
local function AspPenser(e, a)
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local u = (a - d.t0) / d.dur
            if u < 0 then d.c:SetNoDraw(true)
            elseif u > 1 then d.c:SetNoDraw(true)
            else
                local k = u * u                                                     -- arrachee lentement puis aspiree de plus en plus vite
                local sp = (1 - k) * 160
                local an = d.an + u * 2.4
                local p = LerpVector(k, d.p0, e.haut) + Vector(math.cos(an) * sp, math.sin(an) * sp, 0)
                d.ang:RotateAroundAxis(d.ax, d.w * FrameTime())
                local ech = d.e * (1 - 0.6 * L(0.85, 1.0, u))
                d.c:SetPos(p)
                d.c:SetAngles(d.ang)
                d.c.Matrice:SetScale(Vector(ech, ech, ech))
                d.c:EnableMatrix("RenderMultiply", d.c.Matrice)
                d.c:SetNoDraw(false)
            end
        end
    end
end
function RT.AspireS2(pos, hauteur, k)
    local s = Sol(pos)
    local haut = s + Vector(0, 0, hauteur)
    local P = {}
    for i = 1, 34 do
        local m = math.random(1, 5)
        local c = ClientsideModel(Modele(m), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:DrawShadow(false)
            c:SetRenderBounds(Vector(-200, -200, -200), Vector(200, 200, 200))
            c.Matrice = Matrix()
            RT.Habiller(c)
            c.RenderOverride = RT.DessinerRoche
            c:SetNoDraw(true)
            local an, r = math.Rand(0, 6.283), math.Rand(250, 1150)
            local p0 = Sol(s + Vector(math.cos(an) * r, math.sin(an) * r, 0)) + Vector(0, 0, 6)
            P[#P + 1] = { c = c, p0 = p0, an = an, t0 = math.Rand(0, 1.5), dur = math.Rand(1.3, 2.0), e = math.Rand(0.4, 1.3) * (k or 1) * 0.7,
                          ang = AngleRand(), ax = VectorRand():GetNormalized(), w = math.Rand(120, 380) }
            if i % 3 == 0 then RT.Poussiere({ pos = p0, n = 2, rayon = 20, taille = 80, bas = 0.2, vie = 1.0, monte = 20, etale = 10, teinte = RT.TEINTE_S, retard = P[#P].t0 }) end
        end
    end
    return Ajouter({ P = P, haut = haut, vie = 3.6, Penser = AspPenser, Fin = DebrisFin })
end

function RT.ExploS2(pos, k)
    local f = (k or 2) / 2                                   -- echelle de la boule (V2.k / 2)
    local g = math.sqrt(f)
    local s = Sol(pos)
    -- cratere et fissures larges
    RT.Fissures({ pos = s, taille = 1500 * g, vie = 6.5 })
    RT.Fissures({ pos = s, taille = 2600 * g, vie = 6.5 })
    -- souffle de poussiere rasant qui traverse tout le plan
    RT.Poussiere({ pos = s, n = 22, rayon = 450 * g, anneau = true, taille = 300 * g, bas = 0.12, vie = 3.0, monte = 12, etale = 1700 * g, frein = 0.9, teinte = RT.TEINTE_S })
    RT.Poussiere({ pos = s, n = 16, rayon = 320 * g, anneau = true, taille = 420 * g, bas = 0.18, vie = 3.6, monte = 40, etale = 900 * g, frein = 1.1, teinte = RT.TEINTE_S, retard = 0.08 })
    -- nuage massif qui roule et monte (dome de bouffees)
    RT.Poussiere({ pos = s, n = 14, rayon = 220 * g, anneau = true, taille = 560 * g, bas = 0.3, vie = 4.0, monte = 90, etale = 380 * g, frein = 1.3, teinte = RT.TEINTE_S, retard = 0.12 })
    for i = 1, 8 do
        local an = i / 8 * 6.283
        RT.Colonne({ pos = s + Vector(math.cos(an), math.sin(an), 0) * 300 * g, n = 5, base = 200 * g, pas = 170 * g, taille = 560 * g, vie = 3.4, vz = 220 * g, monte = 90, teinte = RT.TEINTE_S, retard = 0.04 * i })
    end
    RT.Colonne({ pos = s, n = 7, base = 260 * g, pas = 200 * g, taille = 680 * g, vie = 3.6, vz = 280 * g, monte = 110, teinte = RT.TEINTE_S, retard = 0.1 })
    -- gerbe de roches tres haute qui retombe et reste au sol, tas au centre
    RT.Debris({ pos = s + Vector(0, 0, 80), n = 24, v = 820 * g, vmin = 0.5, haut = 1700 * g, emin = 2.0 * g, emax = 4.0 * g, vie = 4.8, r0 = 220 * g, g = 1300 })
    RT.Debris({ pos = s + Vector(0, 0, 80), n = 44, v = 1000 * g, vmin = 0.4, haut = 1900 * g, emin = 0.8 * g, emax = 1.6 * g, vie = 4.4, r0 = 180 * g, g = 1300 })
    RT.Debris({ pos = s + Vector(0, 0, 60), n = 56, v = 1150 * g, vmin = 0.3, haut = 2100 * g, emin = 0.25, emax = 0.6, vie = 3.8, r0 = 150 * g, g = 1300 })
    RT.Debris({ pos = s + Vector(0, 0, 40), n = 16, v = 160, vmin = 0.3, haut = 360, emin = 1.8 * g, emax = 3.2 * g, vie = 5.0, r0 = 200 * g, g = 1500 })
end

-- boule geante qui suit le noyau (entite idx) jusqu'a l'ecrasement ; se forme en 0,45 s
local function BoulePenser(e, a)
    local ent = Entity(e.idx)
    if not IsValid(ent) then if IsValid(e.c) then e.c:SetNoDraw(true) end return end
    if not IsValid(e.c) then
        e.c = ClientsideModel("models/slayn/arkaia/arkaia_doton/firmament_fx/m_fx_ecrase_0.mdl", RENDERGROUP_OPAQUE)
        if not IsValid(e.c) then return end
        e.c:DrawShadow(false)
        e.c:SetRenderBounds(Vector(-2000, -2000, -2000), Vector(2000, 2000, 2000))
        e.c.Matrice = Matrix()
        e.ta = a
    end
    if ent:GetNWFloat("EcraseT0", 0) > 0 then e.c:SetNoDraw(true) e.vie = 0 return end
    local u = math.Clamp((a - e.ta) / 0.45, 0, 1)
    local sc = 6 * e.k * (0.25 + 0.75 * (1 - (1 - u) ^ 3))
    e.c:SetPos(ent:GetPos())
    e.c:SetAngles(Angle(0, a * 14, 0))
    e.c:SetModelScale(sc, 0)
    e.c:SetNoDraw(false)
end
function RT.BouleS2(idx, k)
    return Ajouter({ idx = idx, k = k or 3.5, vie = 4.2, Penser = BoulePenser, Fin = function(e) if IsValid(e.c) then e.c:Remove() end end })
end
E.FX_LUA["arkaia_doton_rt_boule_s2"] = function(pos, ang, cp1, duree, idx) if idx and idx > 0 then RT.BouleS2(idx, cp1) end end
E.FX_LUA["arkaia_doton_rt_pre_s2"] = function(pos) RT.PreS2(pos) end
E.FX_LUA["arkaia_doton_rt_aspire_s2"] = function(pos, ang, cp1) RT.AspireS2(pos, E.S2_HAUT or 1400, cp1) end
E.FX_LUA["arkaia_doton_rt_explo_s2"] = function(pos, ang, cp1) RT.ExploS2(pos, cp1) end

-- =====================================================================================================================================
-- RANG S V3 (27/11, Toshi : « la boule se forme petit a petit, fais un vrai ecrasement au sol ») : formation lente en Lua (rien dans le
-- ciel au depart), masse ecrasee dans un cratere, dalles de terre qui basculent, onde de poussiere rasante. Sans feu.
-- =====================================================================================================================================
RT.S3 = RT.S3 or {}
local MAS = "models/slayn/arkaia/arkaia_doton/firmament_fx/m_fx_ecrase_"
local HAUT3 = { 0.95, 0.88, 0.8, 0.72, 0.64, 0.57, 0.5, 0.45 }
local R1 = 157 / 6                 -- rayon du maillage de la boule a l'echelle 1

-- boule qui grossit sur le noyau (entite idx) : rien avant ~1 s, puis noyau, puis croissance jusqu'a la taille geante en V3.form
local function Boule3Penser(e, a)
    local st = RT.S3[e.idx] or {}
    RT.S3[e.idx] = st
    local ent = Entity(e.idx)
    if not IsValid(ent) then
        if IsValid(e.c) then e.c:SetNoDraw(true) end
        if e.vu then st.fin = true end
        return
    end
    e.vu = true
    if not IsValid(e.c) then
        e.c = ClientsideModel(MAS .. "0.mdl", RENDERGROUP_OPAQUE)
        if not IsValid(e.c) then return end
        e.c:DrawShadow(false)
        e.c:SetRenderBounds(Vector(-2500, -2500, -2500), Vector(2500, 2500, 2500))
        e.ta = a
    end
    if ent:GetNWFloat("EcraseT0", 0) > 0 then e.c:SetNoDraw(true) st.ecrase = true e.vie = 0 return end
    local t = a - e.ta
    local f = (t < e.t1) and 0 or (0.1 + 0.9 * L(e.t1, e.form, t))
    st.pos, st.r, st.yaw, st.t = ent:GetPos(), R1 * 6 * e.k * f, t * 9, t
    if f <= 0 then e.c:SetNoDraw(true) return end
    e.c:SetPos(st.pos)
    e.c:SetAngles(Angle(0, st.yaw, 0))
    e.c:SetModelScale(6 * e.k * f, 0)
    e.c:SetNoDraw(false)
end
function RT.BouleS3(idx, k)
    local form = (E.S3 and E.S3.form) or 4.0
    return Ajouter({ idx = idx, k = k or 3.5, t1 = 1.0, form = form, vie = form + 4.0, Penser = Boule3Penser,
                     Fin = function(e) if IsValid(e.c) then e.c:Remove() end end })
end

-- pierres et mottes arrachees du sol (rayon 1 200 u) qui montent, se collent a la boule (couches) puis y sont absorbees
local function Asp3Penser(e, a)
    local st = RT.S3[e.idx]
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local u = (a - d.t0) / d.dur
            local w = (a - d.t0 - d.dur) / d.hold
            if u < 0 or w > 1 or not st or not st.pos or st.ecrase or st.fin then
                d.c:SetNoDraw(true)
            else
                if not d.poussiere then
                    d.poussiere = true
                    if d.pu then RT.Poussiere({ pos = d.p0, n = 1, rayon = 1, taille = 80, bas = 0.25, vie = 1.0, monte = 18, etale = 10, teinte = RT.TEINTE_S }) end
                end
                local R = max(st.r or 0, 30)
                local yw = math.rad(st.yaw or 0)
                local cy, sy = cos(yw), sin(yw)
                local wd = Vector(d.dir.x * cy - d.dir.y * sy, d.dir.x * sy + d.dir.y * cy, d.dir.z)
                local p, ech
                if u <= 1 then
                    local k = u * u
                    local sp = (1 - k) * 150
                    local an = d.an + u * 2.2
                    p = LerpVector(k, d.p0, st.pos + wd * R) + Vector(cos(an) * sp, sin(an) * sp, 0)
                    ech = d.e
                    d.ang:RotateAroundAxis(d.ax, d.w * FrameTime())
                else
                    p = st.pos + wd * (R * (1.0 - 0.18 * w))
                    ech = d.e * (1 - L(0.45, 1.0, w))
                end
                d.c:SetPos(p)
                d.c:SetAngles(d.ang)
                d.c.Matrice:SetScale(Vector(ech, ech, ech * d.plat))
                d.c:EnableMatrix("RenderMultiply", d.c.Matrice)
                d.c:SetNoDraw(ech < 0.02)
            end
        end
    end
end
function RT.AspireS3(idx, pos, k)
    local s = Sol(pos)
    local haut = s + Vector(0, 0, (E.S2_HAUT or 1800))
    local form = (E.S3 and E.S3.form) or 4.0
    local P = {}
    for i = 1, 84 do
        local m = math.random(1, 5)
        local c = ClientsideModel(Modele(m), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:DrawShadow(false)
            c:SetRenderBounds(Vector(-300, -300, -300), Vector(300, 300, 300))
            c.Matrice = Matrix()
            RT.Habiller(c)
            c.RenderOverride = RT.DessinerRoche
            c:SetNoDraw(true)
            local an, r = math.Rand(0, 6.283), math.Rand(200, 1150)
            local p0 = Sol(s + Vector(cos(an) * r, sin(an) * r, 0)) + Vector(0, 0, 8)
            local premier = i <= 8
            local t0 = premier and math.Rand(0.0, 0.5) or (0.4 + (form - 1.3) * math.Rand(0, 1) ^ 0.75)
            local dir = ((p0 - haut):GetNormalized() + VectorRand() * 0.7):GetNormalized()
            P[#P + 1] = { c = c, p0 = p0, an = an, t0 = t0, dur = math.Rand(1.1, 1.6), hold = math.Rand(0.9, 1.8), dir = dir,
                          e = premier and math.Rand(0.6, 1.0) or math.Rand(0.8, 2.6) * (k or 3.5) / 3.5, plat = math.Rand(0.55, 1.0),
                          ang = AngleRand(), ax = VectorRand():GetNormalized(), w = math.Rand(100, 320), pu = (i % 3 == 0) }
        end
    end
    return Ajouter({ idx = idx, P = P, vie = form + 4.0, Penser = Asp3Penser, Fin = DebrisFin })
end

-- dalles de terre soulevees autour du cratere : elles basculent vers l'exterieur, restent, puis retombent
local function DallesPenser(e, a)
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local k = 1 - (1 - L(0, 0.22, a)) ^ 2
            local bas = L(2.5, 3.4, a)
            local tilt = d.tilt * k * (1 - 0.4 * bas)
            local z = e.sol - 25 + d.len * 0.5 * math.sin(math.rad(tilt)) - bas * 70
            d.c:SetPos(Vector(d.x, d.y, z))
            d.c:SetAngles(Angle(-tilt, d.yaw, d.roll))
            d.c:SetNoDraw(a > 3.4)
        end
    end
end
function RT.DallesS3(pos, R)
    local s = Sol(pos)
    local P = {}
    local n = 18
    for i = 1, n do
        local m = math.random(1, 5)
        local c = ClientsideModel(Modele(m), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:DrawShadow(false)
            c:SetRenderBounds(Vector(-500, -500, -500), Vector(500, 500, 500))
            RT.Habiller(c)
            c.RenderOverride = RT.DessinerRoche
            local an = i / n * 6.283 + math.Rand(-0.12, 0.12)
            local rr = R * math.Rand(1.02, 1.3)
            local len = math.Rand(240, 360)
            local mx = Matrix()
            mx:Scale(Vector(len / 40, math.Rand(180, 260) / 20, math.Rand(1.6, 2.4)))
            c:EnableMatrix("RenderMultiply", mx)
            P[#P + 1] = { c = c, x = s.x + cos(an) * rr, y = s.y + sin(an) * rr, yaw = math.deg(an), roll = math.Rand(-12, 12),
                          tilt = math.Rand(28, 58), len = len }
            if i % 2 == 0 then
                RT.Poussiere({ pos = Vector(s.x + cos(an) * rr, s.y + sin(an) * rr, s.z), n = 2, rayon = 60, taille = 170, bas = 0.2, vie = 1.8, monte = 25, etale = 90, teinte = RT.TEINTE_S, retard = 0.05 })
            end
        end
    end
    return Ajouter({ P = P, sol = s.z, vie = 3.5, Penser = DallesPenser, Fin = DebrisFin })
end

-- masse ecrasee : s'aplatit (maillages d'ecrasement valides), s'enfonce dans le cratere, tremble, reste ~2 s, puis s'effondre
local function MassePenser(e, a)
    local c = e.c
    if not IsValid(c) then return end
    local i = math.min(#HAUT3, 1 + math.floor(a / 0.045))
    if i ~= e.i then e.i = i c:SetModel(MAS .. (i - 1) .. ".mdl") end
    local R = R1 * 6 * e.k
    local sxy, sz = 1, 1
    local sink = R * 0.22 * L(0.3, 1.9, a)
    if a > 2.1 then
        local w = L(2.1, 2.9, a)
        sz, sxy = 1 - 0.75 * w, 1 + 0.1 * w
        sink = sink + R * 0.45 * w
        if not e.brise then
            e.brise = true
            RT.Debris({ pos = Vector(e.x, e.y, e.sol + R * 0.3), n = 16, v = 260, vmin = 0.5, haut = 380, emin = 1.6, emax = 3.2, vie = 2.6, r0 = R * 0.6, g = 1500 })
            RT.Poussiere({ pos = Vector(e.x, e.y, e.sol), n = 12, rayon = R * 0.75, anneau = true, taille = 380, bas = 0.2, vie = 2.2, monte = 50, etale = 220, frein = 1.4, teinte = RT.TEINTE_S })
        end
    end
    if a > 0.36 and not e.fendu then          -- la masse se fend : morceaux qui s'en detachent et glissent sur les flancs
        e.fendu = true
        RT.Debris({ pos = Vector(e.x, e.y, e.sol + R * 0.35), n = 12, v = 180, vmin = 0.5, haut = 220, emin = 1.2, emax = 2.4, vie = 3.0, r0 = R * 0.85, g = 1500 })
    end
    local tr = (a < 1.4) and (1 - a / 1.4) * 9 * math.sin(a * 55) or 0
    local s = 6 * e.k
    local m = Matrix()
    m:Scale(Vector(s * sxy, s * sxy, s * sz))
    c:EnableMatrix("RenderMultiply", m)
    c:SetPos(Vector(e.x + tr, e.y, e.sol + R * HAUT3[i] * sz - sink))
    c:SetAngles(Angle(0, e.yaw, 0))
    c:SetNoDraw(a > 2.9)
end
function RT.EcraseS3(pos, k)
    k = k or 3.5
    local s = Sol(pos)
    local R = R1 * 6 * k
    local c = ClientsideModel(MAS .. "0.mdl", RENDERGROUP_OPAQUE)
    if IsValid(c) then
        c:DrawShadow(false)
        c:SetRenderBounds(Vector(-2500, -2500, -2500), Vector(2500, 2500, 2500))
        c:SetModelScale(1, 0)
        c:SetPos(s + Vector(0, 0, R * 0.95))
        c:SetNoDraw(true)
    end
    Ajouter({ c = c, x = s.x, y = s.y, sol = s.z, k = k, yaw = math.Rand(0, 360), vie = 3.0, Penser = MassePenser,
              Fin = function(e) if IsValid(e.c) then e.c:Remove() end end })
    -- le sol cede : large cratere sombre et fissures profondes
    RT.Fissures({ pos = s, taille = R * 2.6, vie = 7 })
    RT.Fissures({ pos = s, taille = R * 4.2, vie = 7 })
    RT.DallesS3(s, R)
    -- onde de choc : poussiere rasante qui traverse tout le plan, puis anneau plus haut
    RT.Poussiere({ pos = s, n = 22, rayon = R * 1.05, anneau = true, taille = 280, bas = 0.13, vie = 3.0, monte = 12, etale = 1500, frein = 0.9, teinte = RT.TEINTE_S })
    RT.Poussiere({ pos = s, n = 16, rayon = R * 1.0, anneau = true, taille = 380, bas = 0.2, vie = 3.4, monte = 35, etale = 700, frein = 1.1, teinte = RT.TEINTE_S, retard = 0.1 })
    -- gerbe de terre et de roches depuis le bord du cratere (vers l'exterieur), qui retombe et reste
    RT.Debris({ pos = s + Vector(0, 0, 60), n = 26, v = 700, vmin = 0.5, haut = 1100, emin = 0.6, emax = 1.5, vie = 3.8, r0 = R * 0.95, g = 1300 })
    RT.Debris({ pos = s + Vector(0, 0, 40), n = 40, v = 850, vmin = 0.4, haut = 1300, emin = 0.2, emax = 0.45, vie = 3.2, r0 = R * 0.9, g = 1300 })
end

E.FX_LUA["arkaia_doton_rt_boule_s3"] = function(pos, ang, cp1, duree, idx) if idx and idx > 0 then RT.BouleS3(idx, cp1) end end
E.FX_LUA["arkaia_doton_rt_aspire_s3"] = function(pos, ang, cp1, duree, idx) if idx and idx > 0 then RT.AspireS3(idx, pos, cp1) end end
E.FX_LUA["arkaia_doton_rt_ecrase_s3"] = function(pos, ang, cp1) RT.EcraseS3(pos, cp1) end

-- =====================================================================================================================================
-- RANG S V4 (27/11, Toshi : « pas ce sentiment de puissance, pas d'onde de choc ») : impact qui ecrase l'ecran. Elements repris des
-- sources : la reference Doton_09 (disque Refract au sol + couronne de pics de roche inclines vers l'exterieur), Doton_10 (mur de poussiere
-- brune qui envahit tout), Planetary Devastation (gerbe et secousse). Sans feu.
-- =====================================================================================================================================
-- secousse de camera (films : le harnais lit RT.Secousse ; en jeu : util.ScreenShake cote serveur)
local SECS = {}
function RT.Secouer(amp, dur, freq, retard)
    -- 18/12 : en jeu, rien n'appelle RT.Secousse (seul le harnais des films la lit) : les secousses finies sont retirees ici,
    -- sinon chaque dome ou impact de rang S ajoutait ses entrees a la table jusqu'au changement de map.
    local t = CurTime()
    for i = #SECS, 1, -1 do
        if t - SECS[i].t0 > SECS[i].dur then table.remove(SECS, i) end
    end
    SECS[#SECS + 1] = { t0 = CurTime() + (retard or 0), amp = amp, dur = dur, f = freq or 20 }
end
function RT.Secousse()
    local t = CurTime()
    local v = Vector(0, 0, 0)
    for i = #SECS, 1, -1 do
        local q = SECS[i]
        local a = t - q.t0
        if a > q.dur then table.remove(SECS, i)
        elseif a >= 0 then
            local k = q.amp * (1 - a / q.dur) ^ 1.6
            v.x = v.x + k * sin(a * q.f * 6.1 + 1.3)
            v.y = v.y + k * sin(a * q.f * 5.3 + 4.1)
            v.z = v.z + k * 0.8 * sin(a * q.f * 7.7)
        end
    end
    return v
end

RT.TEINTE_S4 = { 132, 108, 84 }
local MAT_ONDE = Material("slayn/arkaia/arkaia_doton/onde/onde_f1")

-- onde de choc : anneau Refract a plat + paroi debout, mur de poussiere qui court au ras du sol, terre soulevee au passage
local function OndePenser(e, a)
    local u = a / e.T
    if u < 0 or u > 1 then return end
    local r = e.r0 + (e.r1 - e.r0) * (1 - (1 - u) ^ 2.5)
    while e.prochain and r >= e.prochain and e.prochain < e.r1 * 0.92 do
        for j = 1, e.kick do
            local an = math.Rand(0, 6.283)
            local p = Vector(e.s.x + cos(an) * e.prochain, e.s.y + sin(an) * e.prochain, e.s.z)
            RT.Debris({ pos = p + Vector(0, 0, 6), n = 2, v = 220, haut = 420, emin = 0.12, emax = 0.3, vie = 1.6, r0 = 10 })
            RT.Poussiere({ pos = p, n = 1, rayon = 1, taille = 150 * e.f, bas = 0.2, vie = 1.2, monte = 30, etale = 60, teinte = RT.TEINTE_S4 })
        end
        e.prochain = e.prochain + 240
    end
end
local function OndeDessin(e, a, cam)
    local u = a / e.T
    if u < 0 or u > 1 then return end
    local r = e.r0 + (e.r1 - e.r0) * (1 - (1 - u) ^ 2.5)
    local al = (1 - L(0.5, 1.0, u)) * min(a / 0.04, 1)
    local s = e.s
    local N = 72
    local w = e.w * (1 - 0.5 * u)
    local h = e.h * (1 - 0.35 * u)
    render.UpdateRefractTexture()
    render.SetMaterial(MAT_ONDE)
    local A = 255 * al
    mesh.Begin(MATERIAL_QUADS, N * 2)
    for i = 0, N - 1 do
        local a0, a1 = i / N * 2 * pi, (i + 1) / N * 2 * pi
        local c0, s0, c1, s1 = cos(a0), sin(a0), cos(a1), sin(a1)
        local ri, ro = r - w, r + w
        local u0, u1 = i / N * 10, (i + 1) / N * 10
        Sommet(s.x + c0 * ri, s.y + s0 * ri, s.z + 5, u0, 0, 255, 255, 255, A)
        Sommet(s.x + c0 * ro, s.y + s0 * ro, s.z + 5, u0, 1, 255, 255, 255, A)
        Sommet(s.x + c1 * ro, s.y + s1 * ro, s.z + 5, u1, 1, 255, 255, 255, A)
        Sommet(s.x + c1 * ri, s.y + s1 * ri, s.z + 5, u1, 0, 255, 255, 255, A)
        Sommet(s.x + c0 * r, s.y + s0 * r, s.z, u0, 1, 255, 255, 255, A)
        Sommet(s.x + c0 * r, s.y + s0 * r, s.z + h, u0, 0, 255, 255, 255, A)
        Sommet(s.x + c1 * r, s.y + s1 * r, s.z + h, u1, 0, 255, 255, 255, A)
        Sommet(s.x + c1 * r, s.y + s1 * r, s.z, u1, 1, 255, 255, 255, A)
    end
    mesh.End()
    -- mur de poussiere qui court avec l'onde
    local T_ = e.teinte
    local im = min(14, floor(u * 15))
    for passe = 1, 2 do
        render.SetMaterial(M(passe == 1 and "rt_poussiere" or "rt_poussiere_b"))
        mesh.Begin(MATERIAL_QUADS, e.nm)
        for i = 1, e.nm do
            local q = e.mur[i]
            if q.var == passe then
                local an = q.an
                local rr = r - q.dr * e.ts * 0.3
                local tl = e.ts * q.k * (0.75 + 0.5 * u)
                local p = VQ                                         -- 05/12 : Vector recycle
                p:SetUnpacked(s.x + cos(an) * rr, s.y + sin(an) * rr, s.z + tl * 0.32 + q.dz)
                Quad(p, cam.R, cam.U, tl, q.rot + a * q.w, im, T_[1] * q.sh, T_[2] * q.sh, T_[3] * q.sh, 235 * al)
            else
                Quad(vector_origin, cam.R, cam.U, 1, 0, 0, 0, 0, 0, 0)
            end
        end
        mesh.End()
    end
end
function RT.OndeS4(pos, o)
    local s = Sol(pos)
    local mur = {}
    local nm = o.nm or 56
    for i = 1, nm do
        mur[i] = { an = i / nm * 6.283 + math.Rand(-0.05, 0.05), dr = math.Rand(0, 1), k = math.Rand(0.8, 1.25), rot = math.Rand(0, 6.28),
                   w = math.Rand(-0.6, 0.6), sh = math.Rand(0.88, 1.05), dz = math.Rand(-10, 30), var = (i % 2) + 1 }
    end
    return Ajouter({ s = s, r0 = o.r0 or 200, r1 = o.r1 or 1800, T = o.T or 0.95, w = o.w or 140, h = o.h or 260, f = o.f or 1,
                     ts = o.ts or 300, nm = nm, mur = mur, teinte = o.teinte or RT.TEINTE_S4, kick = o.kick or 3,
                     prochain = (o.r0 or 200) + 240, retard = o.retard, vie = (o.T or 0.95) + 0.05, Penser = OndePenser, Dessin = OndeDessin })
end

-- couronne de pics de roche (Doton_09) et dalles : sortent du sol le long de leur axe, incliees vers l'exterieur, puis rentrent
local function CouronnePenser(e, a)
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local aa = a - d.t0
            local k = (aa <= 0) and 0 or (1 - (1 - min(aa / d.mont, 1)) ^ 3)
            k = k * (1 - L(e.fin, e.fin + 0.9, a))
            if k < 0.02 then d.c:SetNoDraw(true)
            else
                -- 07/12 (optimisation, image identique) : un pic sorti reste immobile (k = 1) jusqu'a sa rentree : position et angles
                -- deja poses ne sont pas reposes ; sinon meme calcul (dir * s + base, en place dans un Vector recycle)
                if d.kp ~= k then
                    d.kp = k
                    VD:Set(d.dir)
                    VD:Mul(d.len * (k - 0.5))
                    VD:Add(d.base)
                    d.c:SetPos(VD)
                    d.c:SetAngles(d.ang)
                end
                d.c:SetNoDraw(false)
            end
        end
    end
end
-- o : n, rmin, rmax, lmin, lmax, emin, emax (epaisseur), larg (largeur, 0 = comme l'epaisseur), elmin, elmax (elevation), mont, v (arrivee), fin
function RT.Couronne(pos, o)
    local s = Sol(pos)
    local P = {}
    for i = 1, o.n do
        local c = ClientsideModel(Modele(math.random(1, 5)), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:DrawShadow(false)
            c:SetRenderBounds(Vector(-800, -800, -800), Vector(800, 800, 800))
            RT.Habiller(c)
            c.RenderOverride = RT.DessinerRoche
            c:SetNoDraw(true)
            local an = i / o.n * 6.283 + math.Rand(-0.1, 0.1)
            local rr = math.Rand(o.rmin, o.rmax)
            local len = math.Rand(o.lmin, o.lmax)
            local ep = math.Rand(o.emin, o.emax)
            local la = (o.larg and o.larg > 0) and math.Rand(o.larg * 0.8, o.larg * 1.2) or ep
            local el = math.rad(math.Rand(o.elmin, o.elmax))
            local dir = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
            local mx = Matrix()
            mx:Scale(Vector(len / 40, la / 20, ep / 20))
            c:EnableMatrix("RenderMultiply", mx)
            local ang = dir:Angle()
            ang.r = math.Rand(-25, 25)
            local base = Sol(Vector(s.x + cos(an) * rr, s.y + sin(an) * rr, s.z))
            P[#P + 1] = { c = c, base = base, dir = dir, ang = ang, len = len, mont = o.mont or 0.12, t0 = (o.v and (rr / o.v) or 0) + math.Rand(0, 0.05) }
        end
    end
    return Ajouter({ P = P, fin = o.fin or 3.6, vie = (o.fin or 3.6) + 1.0, retard = o.retard, Penser = CouronnePenser, Fin = DebrisFin })
end

-- gel de l'impact : la boule tient 3 images au contact (legerement ecrasee) puis eclate
local function GelPenser(e, a)
    if not IsValid(e.c) then return end
    e.c:SetNoDraw(a > e.vie - 0.005)
end
function RT.ImpactS4(pos, k)
    k = k or 3.5
    local s = Sol(pos)
    local R = R1 * 6 * k
    local GEL = 0.05
    local c = ClientsideModel(MAS .. "1.mdl", RENDERGROUP_OPAQUE)
    if IsValid(c) then
        c:DrawShadow(false)
        c:SetRenderBounds(Vector(-2500, -2500, -2500), Vector(2500, 2500, 2500))
        c:SetModelScale(6 * k, 0)
        c:SetPos(s + Vector(0, 0, R * HAUT3[2]))
        Ajouter({ c = c, vie = GEL, Penser = GelPenser, Fin = function(e) if IsValid(e.c) then e.c:Remove() end end })
    end
    RT.Secouer(55, 0.35, 26)
    RT.Secouer(26, 3.2, 16, 0.05)
    RT.Secouer(12, 2.0, 11, 1.2)
    -- la boule eclate en enormes blocs projetes, puis moyens, puis pluie de debris tres haute
    RT.Debris({ pos = s + Vector(0, 0, R * 0.45), n = 14, v = 900, vmin = 0.5, haut = 900, emin = 5.0, emax = 9.0, vie = 5.2, r0 = R * 0.45, dz = R * 0.6, g = 1500, retard = GEL })
    RT.Debris({ pos = s + Vector(0, 0, R * 0.4), n = 30, v = 720, vmin = 0.45, haut = 1500, emin = 1.8, emax = 3.6, vie = 4.6, r0 = R * 0.4, dz = R * 0.5, g = 1500, retard = GEL })
    RT.Debris({ pos = s + Vector(0, 0, 80), n = 60, v = 1300, vmin = 0.3, haut = 2300, emin = 0.3, emax = 0.8, vie = 4.2, r0 = R * 0.3, g = 1400, retard = GEL })
    RT.Debris({ pos = s + Vector(0, 0, 40), n = 10, v = 120, vmin = 0.3, haut = 300, emin = 3.0, emax = 5.0, vie = 5.6, r0 = R * 0.35, g = 1500, retard = GEL })      -- tas au centre
    -- onde de choc principale + 2e onde plus faible derriere
    RT.OndeS4(s, { r0 = R * 0.6, r1 = 2100, T = 0.95, w = 200, h = 420, ts = 440, nm = 72, kick = 4, retard = GEL })
    RT.OndeS4(s, { r0 = R * 0.5, r1 = 1600, T = 1.2, w = 130, h = 260, ts = 300, nm = 52, kick = 0, f = 0.6, retard = GEL + 0.28 })
    -- couronne de pics (Doton_09) et dalles soulevees au passage de l'onde
    RT.Couronne(s, { n = 30, rmin = R * 0.85, rmax = R * 1.15, lmin = 480, lmax = 820, emin = 100, emax = 170, elmin = 38, elmax = 62, mont = 0.1, fin = 3.8, retard = GEL })
    RT.Couronne(s, { n = 26, rmin = R * 1.5, rmax = R * 2.6, lmin = 260, lmax = 420, emin = 45, emax = 70, larg = 220, elmin = 18, elmax = 40, mont = 0.14, v = 2600, fin = 3.6, retard = GEL })
    -- sol fendu loin, cratere sombre
    RT.Fissures({ pos = s, taille = R * 2.6, vie = 8 })
    RT.Fissures({ pos = s, taille = R * 5.0, vie = 8 })
    RT.Fissures({ pos = s, taille = R * 8.0, vie = 8 })
    -- champignon de poussiere : colonne qui monte tres haut + chapeau qui s'etale
    RT.Colonne({ pos = s, n = 10, base = 300, pas = 250, taille = 820, vie = 3.8, vz = 1050, monte = 130, frein = 1.4, teinte = RT.TEINTE_S4, retard = GEL + 0.05 })
    RT.Poussiere({ pos = s, n = 16, rayon = 260, anneau = true, hauteur = 2250, taille = 900, bas = 0, vie = 3.6, monte = 40, etale = 650, frein = 1.2, teinte = RT.TEINTE_S4, retard = GEL + 0.35 })
    -- poussiere rasante epaisse qui roule derriere l'onde
    RT.Poussiere({ pos = s, n = 18, rayon = R * 0.9, anneau = true, taille = 420, bas = 0.2, vie = 3.4, monte = 40, etale = 900, frein = 1.0, teinte = RT.TEINTE_S4, retard = GEL + 0.08 })
end

-- air chasse au sol juste avant le contact (la boule pousse l'air)
function RT.SouffleS4(pos, k)
    local R = R1 * 6 * (k or 3.5)
    RT.Poussiere({ pos = pos, n = 16, rayon = R * 0.7, anneau = true, taille = 240, bas = 0.12, vie = 1.0, monte = 6, etale = 1100, frein = 1.4, teinte = RT.TEINTE_S4 })
    RT.Secouer(8, 0.3, 20)
end

E.FX_LUA["arkaia_doton_rt_impact_s4"] = function(pos, ang, cp1) RT.ImpactS4(pos, cp1) end
E.FX_LUA["arkaia_doton_rt_souffle_s4"] = function(pos, ang, cp1) RT.SouffleS4(pos, cp1) end

