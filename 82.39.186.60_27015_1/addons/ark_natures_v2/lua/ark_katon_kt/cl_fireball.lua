-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_fireball.lua
-- cl_fireball.lua (26/11/2026, Toshi : « Faut qu'il soit exactement pareil » que le pack Fab « Fire Ball VFX » achete) :
-- BIBLIOTHEQUE reutilisable qui refait dans GMod les systemes Niagara du pack, emetteur par emetteur, avec les valeurs extraites
-- (fireball_asset/RESUME_FIREBALL.md, niagara_dump.json) :
--   NS_Projectile_3 (boule en vol)  : Core, Core_Trail, Core_Start, Core_Glow, Mesh_Core, Mesh_Core001, Glow, Glow01, Glow_Start, Light
--                                     (attaches a la boule) ; Trail + Trail001 (rubans), Flipbook, Flipbook001, Particle (laisses derriere)
--   NS_Projectile_Hit_3 (impact)    : Flash, Glow_Start, Glow_Start001 (etincelles), Glow_Start002 (eclats), Glow_Start003 (etoile M_Hit),
--                                     Empty / Empty001 (explosion en planche 8x8). (Distortion : non refaite.)
-- Particules simulees en Lua (pas de PCF). Rendu « comme Unreal » : le feu est dessine seul dans un CHAMP HDR (emissif / K, melange
-- « over » comme les materiaux translucides du pack, couverture en bleu), puis halo (bloom), exposition et tonemapper d'Unreal
-- (shader ark_fbx_hdr + table cuite) avant d'etre pose sur l'image : coeur blanc-jaune, orange sature, rouge, meme sur le ciel clair.
-- Textures cuites par outils/fbx/gen_tex_fbx.py (materials/.../fbx/). Unites : 1 uu Unreal = 0,394 unite GMod (option ech).
--
-- API (client) : local FB = ARK_KATON_KT.FBX
--   FB.Lancer{ depart = Vector, arrivee = Vector, t0 = CurTime() du depart, vitesse = u/s (defaut 1000 uu/s), ech = 0.394, graine,
--              impact = true, SurImpact = function(pos) } -> boule qui vole seule puis explose a l'arrivee
--   FB.Projectile{ pos, dir, ech, graine } + FB.Placer(sys, pos, dir) a chaque image + FB.Fin(sys) : boule pilotee par le code appelant
--   FB.Impact(pos, { ech, graine, age })      FB.Vider()
--   Reglages : FB.EXPO (exposition), FB.HALO (bloom), FB.OPA (opacite sur fond clair), FB.FOND (0 = fond noir, comparaison)
local S = ARK_KATON_KT
local FB = S.FBX or {}
S.FBX = FB
local sqrt, cos, sin, floor, ceil, min, max, exp, abs, pi = math.sqrt, math.cos, math.sin, math.floor, math.ceil, math.min, math.max, math.exp, math.abs, math.pi
local RAD = pi / 180

FB.K = 3                        -- echelle du champ, rouge (= K de gen_tex_fbx.py) : 8 bits sRGB -> pas le plus fin = 0,0009 HDR
FB.KG = 0.5                     -- echelle du champ, vert (petites valeurs : elles decident orange ou jaune ; 1 : bandes, 0,25 : pointes vertes perdues)
FB.EXPO = FB.EXPO or 13.33      -- exposition d'Unreal (EV100 = -4, mesuree sur la carte de demo)
FB.HALO = FB.HALO or { 0.03, 0.02, 0.03 }   -- bloom (largeur 1280) : 1/4 d'image (sigma ~10 px), 1/16 (~42 px), 1/64 (~166 px)
FB.OPA = FB.OPA or { 0.6, 1.6 } -- opacite du feu sur le fond : couverture, luminance (0,5 R + 0,5 V de l'image du feu)
FB.FOND = FB.FOND or 1
FB.ECH = 0.394
FB.CHAUD = FB.CHAUD or { 2.5, 1.0 }      -- fond clair filtre en chaud sous les lueurs (gain, force) : pas de rose sur le ciel
FB.FLASH_DEPART = FB.FLASH_DEPART or 0.45 -- taille du flash rond du depart (Glow_Start du projectile) : il mangeait l'image de pres
FB.MARQUES = FB.MARQUES or {}
FB.DECAL_IMPACT = FB.DECAL_IMPACT or 64       -- uu (comme CameraOffset de Niagara) : les sprites d impact passent devant la cible touchee
FB.S0, FB.XMAX = 0.02, 4096     -- codage de la table du tonemapper (gen_tex_fbx.py)
local CPMAX, FLASH_EMAX = 23.9, 1.19      -- energie max cuite dans fbx_coeur / emissif max de fbx_flash
FB.SYS = FB.SYS or {}
FB.SANS = FB.SANS or {}                       -- reglage : emetteurs coupes (essais), ex. FB.SANS.glow = true
local SANS = FB.SANS

-- ================================================================== courbes du pack (cles Unreal : temps, valeur, mode, tangente entree, sortie)
local function Courbe(cles)
    local n = #cles
    local function f(x)
        if x <= cles[1][1] then return cles[1][2] end
        if x >= cles[n][1] then return cles[n][2] end
        for i = 1, n - 1 do
            local a, b = cles[i], cles[i + 1]
            if x <= b[1] then
                local dt = b[1] - a[1]
                local p = (x - a[1]) / dt
                if a[3] == "L" then return a[2] + (b[2] - a[2]) * p end
                local m0, m1 = a[5] * dt, b[4] * dt
                local p2 = p * p
                local p3 = p2 * p
                return (2 * p3 - 3 * p2 + 1) * a[2] + (p3 - 2 * p2 + p) * m0 + (-2 * p3 + 3 * p2) * b[2] + (p3 - p2) * m1
            end
        end
        return cles[n][2]
    end
    local T = {}
    for i = 0, 128 do T[i] = f(i / 128) end
    return function(x)
        if x <= 0 then return T[0] end
        if x >= 1 then return T[128] end
        local k = x * 128
        local i = floor(k)
        return T[i] + (T[i + 1] - T[i]) * (k - i)
    end
end
local C = {
    t_glow = Courbe({ { 0, 0, "C", 1.981191, 1.981191 }, { 1, 1, "L", 0, 0 } }),                                   -- Glow, Glow01
    a_031 = Courbe({ { 0, 0, "C", 0, 0 }, { 0.3, 1, "C", 0, 0 }, { 1, 0, "L", 0, 0 } }),                         -- alpha des M_Glow
    a_start = Courbe({ { 0, 1, "C", -0.702, -0.702 }, { 1, 0, "L", 0, 0 } }),                                     -- Core_Start
    t_flash = Courbe({ { 0, 0, "C", 0, 0 }, { 0.1, 1.5, "C", -3.04, -3.04 }, { 1, 0, "C", 0, 0 } }),             -- Glow_Start, Flash
    dissout = Courbe({ { 0, 1, "C", 0, 0 }, { 1, 0, "C", 0, 0 } }),                                               -- Trail : DynParam disolve
    l_ruban = Courbe({ { 0, 0, "C", 6.202, 6.202 }, { 0.1, 0.675, "C", 0, 0 }, { 1, 0, "L", 0, 0 } }),            -- Trail : largeur
    t_etin = Courbe({ { 0, 0, "C", 0, 0 }, { 0.5, 1, "C", 0, 0 }, { 1, 0, "L", 0, 0 } }),                         -- etincelles, eclats
    t_fb = Courbe({ { 0, 0.7, "C", 5.43, 5.43 }, { 0.5, 0.9, "C", 0.641, 0.641 }, { 1, 1, "L", 0, 0 } }),         -- Flipbook
    a_fb = Courbe({ { 0, 0, "C", 5.744, 5.744 }, { 0.5, 1, "C", 0, 0 } }),
    t_hit = Courbe({ { 0, 0.2, "C", 0, 0 }, { 1, 1, "C", 1.596, 1.596 } }),                                       -- Glow_Start003
    p_hit = Courbe({ { 0, 0.5, "C", 0, 0 }, { 1, 5, "C", 9.738, 9.738 } }),                                       -- disolve_power
    t_empty = Courbe({ { 0, 0, "C", 2.486, 2.486 }, { 1, 1, "L", 0, 0 } }),                                       -- Empty, Empty001
    a_empty = Courbe({ { 0, 44, "C", 5.744, 5.744 }, { 0.1, 0.45, "L", 0, 0 }, { 0.5, 1, "C", 0, 0 } }),
    a_flash = Courbe({ { 0, 0, "C", 0, 0 }, { 0.5, 0.2, "C", 0, 0 }, { 1, 0, "L", 0, 0 } }),
}
FB.COURBES = C

-- hasard deterministe (le banc et l'apercu hors jeu redonnent la meme image)
local function Rng(g)
    local s = floor(g or 1) % 2147483646 + 1
    return function(a, b)
        s = (s * 16807) % 2147483647
        local r = (s - 1) / 2147483646
        if a then return a + (b - a) * r end
        return r
    end
end
local function H1(k, s) local x = sin(k * 127.1 + s * 311.7) * 43758.5453 return x - floor(x) end

-- ================================================================== tampon de quads (une couche = un materiau)
local MAT = {}
local function M(n)
    local m = MAT[n]
    if not m then m = Material("slayn/arkaia/arkaia_katon/fbx/" .. n) MAT[n] = m end
    return m
end
local PO, TC, CO, AV
local V1 = Vector()
local Q, NQ = {}, 0                              -- quads de la couche (materiau translucide : « over » comme le pack)
local QA, NQA = {}, 0                            -- quads de l'energie au-dela de K (meme texture, variante additive « _add »)
local CUR
local function Vider(B, N)
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    local i0 = 0
    while i0 < N do
        local nb = min(6000, N - i0)
        mesh.Begin(MATERIAL_QUADS, nb)
        for q = i0, i0 + nb - 1 do
            local b = q * 24
            local r, g, bl, a = B[b + 21], B[b + 22], B[b + 23], B[b + 24]
            for k = 0, 3 do
                local o = b + k * 5
                V1:SetUnpacked(B[o + 1], B[o + 2], B[o + 3]) PO(V1) TC(0, B[o + 4], B[o + 5]) CO(r, g, bl, a) AV()
            end
        end
        mesh.End()
        i0 = i0 + nb
    end
end
local function Plein()
    if NQ > 0 then render.SetMaterial(M(CUR)) Vider(Q, NQ) NQ = 0 end
    if NQA > 0 then render.SetMaterial(M(CUR .. "_add")) Vider(QA, NQA) NQA = 0 end
end
local function Couche(nom) CUR = nom end
-- couleur HDR -> sommet (emissif / K, encode gamma 2.2 : le jeu repasse le sommet en lineaire). Au-dela de K : teinte gardee, couche
-- translucide a 1 + jusqu'a 3 passes additives (l'energie en trop compte pour le halo et les traits fins).
local G22 = 1 / 2.2
-- ITMS = 1 / echelle tonemap HDR du jeu : UnlitGeneric multiplie sa sortie par cette echelle (exposition auto) ; on la retire des
-- sommets pour que le champ garde la meme echelle meme quand l'exposition monte (ecran noir : x 5) -> pas d'ecretage
local ITMS, BCOV = 1, 255
local function Enc(v) v = v * ITMS if v <= 0 then return 0 end if v >= 1 then return 255 end return 255 * v ^ G22 end
local function Col(r, g) return r, g end         -- les sprites recoivent l'emissif HDR du pack tel quel
local function Teinte(er, eg)
    local r, g = er / FB.K, eg / FB.KG
    local m = max(r, g)
    if m <= 1 then return Enc(r), Enc(g), 0 end
    r, g = r / m, g / m
    local reste = m - 1
    local nx = min(12, ceil(reste - 1e-6))             -- jusqu a 13 K = 52 HDR (etincelles 44, eclats 150 ecretes)
    local f = min(reste, nx) / nx
    return Enc(r), Enc(g), nx, Enc(r * f), Enc(g * f)
end
-- quad : P (pivot), R et U (unitaires), largeur w et hauteur h (unites GMod), pivot (pu, pv), case de texture (u0, v0, u1, v1)
local function QuadB(B, n, px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, r, g, b, a)
    local b0 = n * 24
    local xa, xb, ya, yb = -pu * w, (1 - pu) * w, pv * h, (pv - 1) * h
    B[b0 + 1], B[b0 + 2], B[b0 + 3], B[b0 + 4], B[b0 + 5] = px + rx * xa + ux * ya, py + ry * xa + uy * ya, pz + rz * xa + uz * ya, u0, v0
    B[b0 + 6], B[b0 + 7], B[b0 + 8], B[b0 + 9], B[b0 + 10] = px + rx * xb + ux * ya, py + ry * xb + uy * ya, pz + rz * xb + uz * ya, u1, v0
    B[b0 + 11], B[b0 + 12], B[b0 + 13], B[b0 + 14], B[b0 + 15] = px + rx * xb + ux * yb, py + ry * xb + uy * yb, pz + rz * xb + uz * yb, u1, v1
    B[b0 + 16], B[b0 + 17], B[b0 + 18], B[b0 + 19], B[b0 + 20] = px + rx * xa + ux * yb, py + ry * xa + uy * yb, pz + rz * xa + uz * yb, u0, v1
    B[b0 + 21], B[b0 + 22], B[b0 + 23], B[b0 + 24] = r, g, b, a
end
local function Quad(...) QuadB(Q, NQ, ...) NQ = NQ + 1 end
local function QuadA(...) QuadB(QA, NQA, ...) NQA = NQA + 1 end
local CX, CY, CZ = 0, 0, 0                      -- camera de l'image en cours
-- base face camera (haut du monde), tournee de rot (radians)
local function Base(px, py, pz, rot)
    local fx, fy, fz = px - CX, py - CY, pz - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    if rot and rot ~= 0 then
        local c, s = cos(rot), sin(rot)
        return rx * c + ux * s, ry * c + uy * s, uz * s, ux * c - rx * s, uy * c - ry * s, uz * c
    end
    return rx, ry, 0, ux, uy, uz
end
-- base alignee sur l'axe A (le haut de la texture suit A), face camera autour de A
local function BaseAxe(px, py, pz, ax, ay, az)
    local fx, fy, fz = px - CX, py - CY, pz - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local d = ax * fx + ay * fy + az * fz
    local ux, uy, uz = ax - fx * d, ay - fy * d, az - fz * d
    l = sqrt(ux * ux + uy * uy + uz * uz)
    if l < 1e-4 then return Base(px, py, pz) end
    ux, uy, uz = ux / l, uy / l, uz / l
    return fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux, ux, uy, uz
end
-- sprite : emissif HDR (er, eg), b = 255 (couverture) ; passes = repetitions pour un alpha > 1 du pack (opacite = clamp(alpha x texture))
local function Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, er, eg, b, al)
    local r, g, nx, ra, ga = Teinte(er, eg)
    local n = ceil(al - 1e-6)
    if n > 5 then n = 5 end
    local a = 255 * min(1, al / n)
    if b > 0 then b = BCOV * b / 255 end                    -- b < 255 : couverture partielle (flash : pas de voile gris sur le ciel)
    for _ = 1, n do Quad(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, r, g, b, a) end
    local aa = 255 * min(1, al)
    for _ = 1, nx do QuadA(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, ra, ga, 0, aa) end
end
local function Sprite(px, py, pz, w, h, rot, u0, v0, u1, v1, er, eg, b, al)
    if w <= 0 or h <= 0 then return end
    if al <= 0.002 then
        if al ~= 0 then return end
        local rx, ry, rz, ux, uy, uz = Base(px, py, pz, rot)            -- alpha 0 demande : un quad (alpha pose ensuite par l'appelant)
        Quad(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, 0.5, 0.5, u0, v0, u1, v1, 0, 0, 0, 0)
        return
    end
    local rx, ry, rz, ux, uy, uz = Base(px, py, pz, rot)
    Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, 0.5, 0.5, u0, v0, u1, v1, er, eg, b, al)
end
local function SpriteAxe(px, py, pz, ax, ay, az, w, h, pu, pv, u0, v0, u1, v1, er, eg, b, al)
    if al <= 0.002 or w <= 0 or h <= 0 then return end
    local rx, ry, rz, ux, uy, uz = BaseAxe(px, py, pz, ax, ay, az)
    Poser(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, pu, pv, u0, v0, u1, v1, er, eg, b, al)
end
-- grand sprite rond pousse vers la camera (CameraOffset) de la moitie de sa taille : il passe devant le sol au lieu d'etre coupe net
local function SpriteDevant(px, py, pz, w, rot, u0, v0, u1, v1, er, eg, b, al)
    local ox, oy, oz = CX - px, CY - py, CZ - pz
    local dd = sqrt(ox * ox + oy * oy + oz * oz) + 1e-6
    local off = min(w * 0.5, dd * 0.5)
    local k = (dd - off) / dd
    Sprite(px + ox / dd * off, py + oy / dd * off, pz + oz / dd * off, w * k, w * k, rot, u0, v0, u1, v1, er, eg, b, al)
end
-- sprite deja code (couleur de sommet 0..255), repete n fois : coeur additif cuit
local function SpriteAxeBrut(px, py, pz, ax, ay, az, w, h, u0, v0, u1, v1, r, g, n)
    if w <= 0 or h <= 0 then return end
    local rx, ry, rz, ux, uy, uz = BaseAxe(px, py, pz, ax, ay, az)
    for _ = 1, n do Quad(px, py, pz, rx, ry, rz, ux, uy, uz, w, h, 0.5, 0.5, u0, v0, u1, v1, r, g, 0, 255) end
end
local function Case8(k)                              -- planche 8 x 8 (FlipBook d'Unreal : de gauche a droite, de haut en bas)
    k = max(0, min(63, floor(k)))
    local u0, v0 = (k % 8) / 8, floor(k / 8) / 8
    return u0, v0, u0 + 0.125, v0 + 0.125
end
local function Case4(k)
    k = max(0, min(15, floor(k)))
    local u0, v0 = (k % 4) / 4, floor(k / 4) / 4
    return u0, v0, u0 + 0.25, v0 + 0.25
end

-- bruit de rotationnel (CurlNoiseForce : force 250, defilement (0.2, 0.5, 1)) : champ lisse a divergence nulle, en uu
local function Curl(x, y, z, t, gr)
    local f = 0.031
    x, y, z = x * f + gr, y * f + gr * 1.7, z * f + gr * 2.3
    return 0.5 * (sin(y + 0.5 * t) - cos(z * 1.3 + t)), 0.5 * (sin(z + 0.2 * t) - cos(x * 1.1 + 2.1 + 0.5 * t)), 0.5 * (sin(x + 0.7 + t) - cos(y * 0.9 + 0.2 * t))   -- norme ~1
end

-- ================================================================== NS_Projectile_3
local function Nouveau(o)
    local p = {
        proj = true, t = o.age or 0, ech = o.ech or FB.ECH, rng = Rng(o.graine or 7), gr = H1(o.graine or 7, 3) * 50,
        ruban = {}, fb = {}, fb1 = {}, et = {}, acc = { 0, 0, 0, 0 }, vivant = true, lum = 0,      -- SpawnRemainder initial = 0 (module SpawnRate)
    }
    local pos, dir = o.pos or Vector(), o.dir or Vector(1, 0, 0)
    p.x, p.y, p.z = pos.x, pos.y, pos.z
    p.px, p.py, p.pz = p.x, p.y, p.z
    local l = dir:Length()
    p.dx, p.dy, p.dz = dir.x / l, dir.y / l, dir.z / l
    FB.NLUM = ((FB.NLUM or 0) + 1) % 64
    p.lum = 4000 + FB.NLUM
    FB.SYS[#FB.SYS + 1] = p
    return p
end
function FB.Projectile(o) return Nouveau(o or {}) end
function FB.Placer(p, pos, dir)
    p.x, p.y, p.z = pos.x, pos.y, pos.z
    if dir then
        local l = dir:Length()
        if l > 1e-6 then p.dx, p.dy, p.dz = dir.x / l, dir.y / l, dir.z / l end
    end
end
function FB.Fin(p) p.vivant = false end          -- comme l'acteur detruit du blueprint : tout le systeme disparait d'un coup
function FB.Lancer(o)
    local d = o.arrivee - o.depart
    local L = d:Length()
    local p = Nouveau({ pos = o.depart, dir = d, ech = o.ech, graine = o.graine })
    p.auto = { ox = o.depart.x, oy = o.depart.y, oz = o.depart.z, L = L, v = o.vitesse or 1000 * p.ech, t0 = o.t0 or CurTime(),
        impact = o.impact ~= false, cb = o.SurImpact, fin = o.arrivee }
    p.t = -1e9
    return p
end

local function MajProjectile(p, dt, now)
    if p.auto then
        local a = p.auto
        local ta = now - a.t0
        if ta < 0 then p.t = ta return end
        local s = ta * a.v
        if s >= a.L then
            p.vivant = false
            if a.impact then FB.Impact(a.fin, { ech = p.ech, graine = floor(p.gr * 1000) + 3, age = (s - a.L) / a.v }) end
            if a.cb then a.cb(a.fin) end
            return
        end
        if p.t < 0 then dt = ta end                               -- premier pas : la boule part de l'origine
        p.t = ta
        p.px, p.py, p.pz = p.x, p.y, p.z
        p.x, p.y, p.z = a.ox + p.dx * s, a.oy + p.dy * s, a.oz + p.dz * s
        if dt >= ta then p.px, p.py, p.pz = a.ox, a.oy, a.oz end
    else
        p.t = p.t + dt
    end
    if dt <= 0 then return end
    local e, R = p.ech, p.rng
    local function Emettre(i, taux, vie, f)
        local n = p.acc[i] + taux * dt
        local k = floor(n)
        p.acc[i] = n - k
        for j = 1, k do
            local fr = j / k
            f(p.px + (p.x - p.px) * fr, p.py + (p.y - p.py) * fr, p.pz + (p.z - p.pz) * fr, dt * (1 - fr))
        end
    end
    -- vieillissement (avant les naissances de ce pas : une particule nee ce pas a un age de 0 a dt)
    for _, L in ipairs({ p.ruban, p.fb, p.fb1 }) do
        local vie = L == p.ruban and 0.5 or 0.3
        local j = 0
        local ia = 4
        for i = 1, #L do
            local q = L[i]
            q[ia] = q[ia] + dt
            if q[ia] < vie then j = j + 1 L[j] = q end
        end
        for i = #L, j + 1, -1 do L[i] = nil end
    end
    local et, j = p.et, 0
    local dr = exp(-2 * dt)
    for i = 1, #et do
        local q = et[i]
        q[7] = q[7] + dt
        if q[7] < q[8] then
            local cx, cy, cz = Curl(q[1] / e, q[2] / e, q[3] / e, now, p.gr)
            q[4], q[5], q[6] = (q[4] + cx * 250 * e * dt) * dr, (q[5] + cy * 250 * e * dt) * dr, (q[6] + cz * 250 * e * dt) * dr
            q[1], q[2], q[3] = q[1] + q[4] * dt, q[2] + q[5] * dt, q[3] + q[6] * dt
            j = j + 1
            et[j] = q
        end
    end
    for i = #et, j + 1, -1 do et[i] = nil end
    -- Trail / Trail001 : rubans (80 /s, vie 0,5 s), points immobiles (decalage (5, 0, 0))
    local ru = p.ruban
    Emettre(1, 80, 0.5, function(x, y, z, ag)
        ru[#ru + 1] = { x + p.dx * 5 * e, y + p.dy * 5 * e, z + p.dz * 5 * e, ag }
    end)
    -- Flipbook (20 /s) et Flipbook001 (15 /s) : flammes 8x8 semees sur place, vie 0,3 s
    Emettre(2, 20, 0.3, function(x, y, z, ag) p.fb[#p.fb + 1] = { x, y, z, ag, R(50, 120), R(0, 2 * pi) } end)
    Emettre(3, 15, 0.3, function(x, y, z, ag) p.fb1[#p.fb1 + 1] = { x, y, z, ag, R(43.5991, 89.5908), R(0, 2 * pi) } end)
    -- Particle : etincelles (42 /s pendant la 1re seconde : EmitterState Once, 1 s), cone de 45 deg vers l'arriere, 100-250 uu/s
    if p.t < 1 then
        Emettre(4, 42, 1, function(x, y, z, ag)
            local th = math.acos(1 - R() * (1 - cos(45 * RAD)))
            local ph = R(0, 2 * pi)
            local sp = R(100, 250) * (1 - 0.7 * th / (45 * RAD)) * e
            -- base autour de -dir
            local ax, ay, az = -p.dx, -p.dy, -p.dz
            local bx, by, bz = ay, -ax, 0
            local bl = sqrt(bx * bx + by * by)
            if bl < 1e-4 then bx, by, bz = 1, 0, 0 else bx, by = bx / bl, by / bl end
            local cx, cy, cz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
            local st, ct, sp2, cp = sin(th), cos(th), sin(ph), cos(ph)
            local vx, vy, vz = (ax * ct + (bx * cp + cx * sp2) * st) * sp, (ay * ct + (by * cp + cy * sp2) * st) * sp, (az * ct + (bz * cp + cz * sp2) * st) * sp
            p.et[#p.et + 1] = { x, y, z, vx, vy, vz, ag, R(0.5, 1), R(1, 6) }
        end)
    end
end

-- ruban croise (MultiPlane 2) : pts du plus recent au plus ancien ; texture cuite en fonction de l'age (u = age / vie : la dissolution
-- suit chaque sommet), 16 images de 1/16 s pour le defilement de T_Trail_Fire (u - t), fondu entre 2 images
local function Ruban(p, now)
    local ru = p.ruban
    local n = #ru
    if n < 2 then return end
    local e = p.ech
    local PX, PY, PZ, W, U = {}, {}, {}, {}, {}
    for k = 1, n do
        local q = ru[n + 1 - k]
        PX[k], PY[k], PZ[k] = q[1], q[2], q[3]
        local a = min(1, q[4] / 0.5)
        W[k] = 150 * e * C.l_ruban(a) * 0.5
        U[k] = 0.5 / 512 + a * (1 - 1 / 512)
    end
    local cg = Enc(0.0361 * FB.K / FB.KG)                     -- vert du ruban = 5,42 / 150 du rouge
    local cr = Enc(1)
    local cb = BCOV * 0.25          -- couverture faible : le 2e plan (horizontal) ne teinte pas le sol clair en aplat (film k4)
    local ph = (now % 1) * 16
    local f0 = floor(ph)
    local fr = ph - f0
    for plan = 1, FB.PLANS or 2 do
        local NX, NY, NZ = {}, {}, {}
        local ox, oy, oz
        for k = 1, n do
            local a, b = max(k - 1, 1), min(k + 1, n)
            local tx, ty, tz = PX[a] - PX[b], PY[a] - PY[b], PZ[a] - PZ[b]
            local vx, vy, vz = CX - PX[k], CY - PY[k], CZ - PZ[k]
            local qx, qy, qz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
            if plan == 2 then qx, qy, qz = ty * qz - tz * qy, tz * qx - tx * qz, tx * qy - ty * qx end
            local l = sqrt(qx * qx + qy * qy + qz * qz)
            if l < 1e-6 then qx, qy, qz = ox or 0, oy or 0, oz or 1 else qx, qy, qz = qx / l, qy / l, qz / l end
            if ox and qx * ox + qy * oy + qz * oz < 0 then qx, qy, qz = -qx, -qy, -qz end
            ox, oy, oz = qx, qy, qz
            NX[k], NY[k], NZ[k] = qx * W[k], qy * W[k], qz * W[k]
        end
        for c = 0, 1 do
            local im, al = (f0 + c) % 16, c == 0 and 1 or fr
            if al > 0.01 then
                local v0, v1 = im / 16 + 0.5 / 2048, (im + 1) / 16 - 0.5 / 2048
                local a = 255 * al
                for k = 1, n - 1 do
                    if W[k] > 0 or W[k + 1] > 0 then
                        -- 6 bandes dans la largeur (WidthSegmentationCount = 6 du pack) : pas de cassure de la texture sur les trapezes
                        for j = 0, 5 do
                            local s0, s1 = j / 6 * 2 - 1, (j + 1) / 6 * 2 - 1
                            local va, vb = v1 + (v0 - v1) * j / 6, v1 + (v0 - v1) * (j + 1) / 6
                            local b0 = NQ * 24
                            Q[b0 + 1], Q[b0 + 2], Q[b0 + 3], Q[b0 + 4], Q[b0 + 5] = PX[k] + NX[k] * s0, PY[k] + NY[k] * s0, PZ[k] + NZ[k] * s0, U[k], va
                            Q[b0 + 6], Q[b0 + 7], Q[b0 + 8], Q[b0 + 9], Q[b0 + 10] = PX[k] + NX[k] * s1, PY[k] + NY[k] * s1, PZ[k] + NZ[k] * s1, U[k], vb
                            Q[b0 + 11], Q[b0 + 12], Q[b0 + 13], Q[b0 + 14], Q[b0 + 15] = PX[k + 1] + NX[k + 1] * s1, PY[k + 1] + NY[k + 1] * s1, PZ[k + 1] + NZ[k + 1] * s1, U[k + 1], vb
                            Q[b0 + 16], Q[b0 + 17], Q[b0 + 18], Q[b0 + 19], Q[b0 + 20] = PX[k + 1] + NX[k + 1] * s0, PY[k + 1] + NY[k + 1] * s0, PZ[k + 1] + NZ[k + 1] * s0, U[k + 1], va
                            Q[b0 + 21], Q[b0 + 22], Q[b0 + 23], Q[b0 + 24] = cr, cg, cb, a
                            NQ = NQ + 1
                        end
                    end
                end
            end
        end
    end
end

local function DessinerProjectile(p, now)
    local t = p.t
    if t < 0 then return end
    local e = p.ech
    local x, y, z, dx, dy, dz = p.x, p.y, p.z, p.dx, p.dy, p.dz
    -- Trail + Trail001 (tri -4 / -2)
    if not SANS.trail then Couche("fbx_trainee") Ruban(p, now) Plein() end
    -- Core_Glow (tri -1) : halo allonge, MI_Glow_Inst (masque de la comete), (15, 0, .2) x alpha 0,01
    Couche("fbx_tete_halo")
    if not SANS.core_glow then local r, g = Col(15, 0) SpriteAxe(x, y, z, dx, dy, dz, 158.6 * e, 256.8 * e, 0.5, 0.21, 0, 0, 1, 1, r, g, 255, 0.01) end
    Plein()
    -- Flipbook / Flipbook001 (tri -1) : planche 8x8 jouee une fois sur la vie, rotation aleatoire
    Couche("fbx_fil_b")
    do
        local r, g = Col(15, 0)
        for _, q in ipairs(SANS.flipbook and {} or p.fb) do
            local a = q[4] / 0.3
            local u0, v0, u1, v1 = Case8(a * 64)
            local w = q[5] * e * C.t_fb(a)
            Sprite(q[1], q[2], q[3], w, w, q[6], u0, v0, u1, v1, r, g, 255, C.a_fb(a))
        end
        r, g = Col(1, 0.0794)
        for _, q in ipairs(SANS.flipbook001 and {} or p.fb1) do
            local a = q[4] / 0.3
            local u0, v0, u1, v1 = Case8(a * 64)
            local w = q[5] * e * C.t_fb(a)
            Sprite(q[1], q[2], q[3], w, w, q[6], u0, v0, u1, v1, r, g, 255, 2 * C.a_fb(a))
        end
    end
    Plein()
    -- Core / Core_Trail / Core_Start (tri 0) : M_Prijectile, sprites alignes sur la direction, pivot (0.5, 0.21 / 0.2)
    Couche("fbx_tete")
    do
        local ph = (now % 1) * 16
        local f0 = floor(ph)
        local fr = ph - f0
        for c = 0, 1 do
            local u0, v0, u1, v1 = Case4((f0 + c) % 16)
            local k = c == 0 and 1 or fr
            if t >= 0.15 then
                local r, g = Col(15, 0.002)
                if not SANS.core then SpriteAxe(x, y, z, dx, dy, dz, 117 * e, 151.3 * e, 0.5, 0.21, u0, v0, u1, v1, r, g, 255, k) end
                r, g = Col(15, 0.0207)
                if not SANS.core_trail then SpriteAxe(x, y, z, dx, dy, dz, 30.4419 * e, 113.7 * e, 0.5, 0.2, u0, v0, u1, v1, r, g, 255, k) end
            end
            if t < 0.2 and not SANS.core_start then
                local a = t / 0.2
                local r, g = Col(10, 0.0137)
                SpriteAxe(x, y, z, dx, dy, dz, 100 * e * (2 - a), 210 * e * (0.4 + 0.6 * a), 0.5, 0.2, u0, v0, u1, v1, r, g, 255, k * C.a_start(a))
            end
        end
    end
    Plein()
    Couche("fbx_glow")
    -- Glow01 : 8 /s, vie 0,25 s, recule a 120 uu/s (espace local), (1, .0771) x .5 x 5
    if not SANS.glow01 then
        local r, g = Col(1, 0.0771)
        local k1 = floor(t * 8)
        for k = k1, k1 - 2, -1 do
            local ag = t - k / 8
            if k >= 1 and ag >= 0 and ag < 0.25 then
                local a = ag / 0.25
                local w = (129.6 + (154.3 - 129.6) * H1(k, p.gr)) * e * C.t_glow(a)
                local o = 120 * ag * e
                Sprite(x - dx * o, y - dy * o, z - dz * o, w, w, 0, 0, 0, 1, 1, r, g, 255, 2.5 * C.a_031(a))
            end
        end
    end
    -- Glow_Start : flash rond du depart (0,25 s), 387,2 x {0:0, .1:1.5, 1:0}, (3, .2467)
    if t < 0.25 and not SANS.glow_start then
        local a = t / 0.25
        local r, g = Col(3, 0.2467)
        local w = 387.2 * e * C.t_flash(a) * FB.FLASH_DEPART
        SpriteDevant(x, y, z, w, 0, 0, 0, 1, 1, r, g, 255, C.a_031(a))
    end
    -- Particle : etincelles (44, 0, 0)
    if not SANS.particle then
        local r, g = Col(44, 0)
        for _, q in ipairs(p.et) do
            local a = q[7] / q[8]
            local w = q[9] * e * C.t_etin(a)
            Sprite(q[1], q[2], q[3], w, w, 0, 0, 0, 1, 1, r, g, 255, C.a_031(a))
        end
    end
    -- Glow (tri 1) : 1 /s, vie 2 s, 189,8 uu, (2, .035) x alpha 2
    if not SANS.glow then
        local r, g = Col(2, 0.035)
        local k1 = floor(t)
        for k = k1, k1 - 1, -1 do
            local ag = t - k
            if k >= 1 and ag < 2 then
                local a = ag / 2
                local w = 189.8 * e * C.t_glow(a)
                SpriteDevant(x, y, z, w, 0, 0, 0, 1, 1, r, g, 255, 2 * C.a_031(a))
            end
        end
    end
    Plein()
    -- Mesh_Core / Mesh_Core001 (tri 2) : coeur 3D (sphere M_Fire_Core) refait en sprite additif cuit (energie premultipliee)
    Couche("fbx_coeur")
    do
        local ph = (now % 2) * 8
        local u0, v0, u1, v1 = Case4(floor(ph) % 16)
        local en = CPMAX / FB.K
        local n = min(6, ceil(en - 1e-6))
        local r = Enc(en / n)
        if t >= 0.15 and not SANS.mesh_core then
            local o = 5.2607 * e
            SpriteAxeBrut(x - dx * o, y - dy * o, z - dz * o, dx, dy, dz, 20 * e, 26 * e, u0, v0, u1, v1, r, Enc(en / n * 0.045 * FB.K / FB.KG), n)
        end
        if t < 0.3 then
            local s = 1 - t / 0.3
            local o = 1.6181 * e
            SpriteAxeBrut(x - dx * o, y - dy * o, z - dz * o, dx, dy, dz, 30 * e * s, 40 * e * s, u0, v0, u1, v1, r, Enc(en / n * 0.045 * 4.374 / 14.9112 * FB.K / FB.KG), n)
        end
    end
    Plein()
    -- Light : lumiere dynamique orange (ColorAdd (10000, 500, 0))
    if DynamicLight and p.vivant then
        local d = DynamicLight(p.lum)
        if d then
            d.pos = Vector(x, y, z)
            d.r, d.g, d.b = 255, 70, 12
            d.brightness = FB.LUM_FORCE or 4
            d.Decay = 2000
            d.Size = (FB.LUM_TAILLE or 1300) * e
            d.DieTime = CurTime() + 0.1
        end
    end
end

-- ================================================================== NS_Projectile_Hit_3
function FB.Impact(pos, o)
    o = o or {}
    local e = o.ech or FB.ECH
    local R = Rng(o.graine or 11)
    local im = { impact = true, t = o.age or 0, ech = e, x = pos.x, y = pos.y, z = pos.z, gr = R(0, 50), et = {}, ec = {}, vivant = true,
        rf = R(0, 2 * pi), r1 = R(0, 2 * pi), r2 = R(0, 2 * pi), wf = R(200, 250) }
    FB.NLUM = ((FB.NLUM or 0) + 1) % 64
    im.lum = 4100 + FB.NLUM
    local function Dir()
        local zz = R(-1, 1)
        local a = R(0, 2 * pi)
        local s = sqrt(1 - zz * zz)
        return cos(a) * s, sin(a) * s, zz
    end
    for i = 1, 28 do                       -- Glow_Start001 : etincelles rondes
        local vx, vy, vz = Dir()
        local sp = R(100, 250) * e
        im.et[i] = { pos.x, pos.y, pos.z, vx * sp, vy * sp, vz * sp, 0, R(0.7, 1.5), R(1, 6) * 2.5 }      -- x 2,5 : visibles comme les points du pack
    end
    for i = 1, 28 do                       -- Glow_Start002 : eclats alignes sur la vitesse
        local vx, vy, vz = Dir()
        local sp = R(100, 250) * e
        im.ec[i] = { pos.x, pos.y, pos.z, vx * sp, vy * sp, vz * sp, 0, R(0.2, 0.4), R(0.5, 1), R(15, 40) }
    end
    -- fumee sombre (ajout : le pack n'en a pas) : 3 bouffees qui montent et se dissipent apres l'explosion
    im.fu = {}
    for i = 1, 3 do
        local a = R(0, 2 * pi)
        im.fu[i] = { cos(a) * R(10, 40) * e, sin(a) * R(10, 40) * e, R(0, 2 * pi), R(0.9, 1.25), R(0.15, 0.4) }
    end
    -- marque brulee au sol (si le sol est proche)
    if util and util.TraceLine then
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 8), endpos = pos - Vector(0, 0, 160), mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit and tr.HitPos then
            local n = tr.HitNormal or Vector(0, 0, 1)
            if n:Length() < 0.5 then n = Vector(0, 0, 1) end
            im.sol = { tr.HitPos.x + n.x * 0.6, tr.HitPos.y + n.y * 0.6, tr.HitPos.z + n.z * 0.6, n.x, n.y, n.z, R(0, 2 * pi) }
            FB.MARQUES[#FB.MARQUES + 1] = { im.sol, CurTime() - (im.t or 0), e }
        end
    end
    -- petite secousse de camera pres du choc
    if S.Secouer and EyePos then
        local d = EyePos():Distance(pos)
        if d < 900 then S.Secouer(1.5 + 7 * (1 - d / 900), 0.4) end
    end
    FB.SYS[#FB.SYS + 1] = im
    if (im.t or 0) > 0 then local t0 = im.t im.t = 0 FB.MajImpact(im, t0, CurTime()) end
    return im
end
function FB.MajImpact(im, dt, now)
    im.t = im.t + dt
    if im.t > 2.7 then im.vivant = false return end
    local e = im.ech
    local d25, d2 = exp(-2.5 * dt), exp(-2 * dt)
    for _, q in ipairs(im.et) do
        q[7] = q[7] + dt
        if q[7] < q[8] then
            local cx, cy, cz = Curl(q[1] / e, q[2] / e, q[3] / e, now, im.gr)
            q[4], q[5], q[6] = (q[4] + cx * 250 * e * dt) * d25, (q[5] + cy * 250 * e * dt) * d25, (q[6] + cz * 250 * e * dt) * d25
            q[1], q[2], q[3] = q[1] + q[4] * dt, q[2] + q[5] * dt, q[3] + q[6] * dt
        end
    end
    for _, q in ipairs(im.ec) do
        q[7] = q[7] + dt
        if q[7] < q[8] then
            q[4], q[5], q[6] = q[4] * d2, q[5] * d2, q[6] * d2
            q[1], q[2], q[3] = q[1] + q[4] * dt, q[2] + q[5] * dt, q[3] + q[6] * dt
        end
    end
end
local function DessinerImpact(im, now)
    local t, e, x, y, z = im.t, im.ech, im.x, im.y, im.z
    -- lueur au sol a l'impact (ajout demande par Toshi : le pack n'a pas de lumiere dans NS_Projectile_Hit_3)
    if DynamicLight and t < 0.4 and FB.LUMIERE_IMPACT ~= false then
        local d = DynamicLight(im.lum)
        if d then
            local k = 1 - t / 0.4
            d.pos = Vector(x, y, z + 10)
            d.r, d.g, d.b = 255, 100, 25
            d.brightness = 3.5 * k * k
            d.Decay = 2500
            d.Size = 520 * e * (0.7 + 0.3 * k)
            d.DieTime = CurTime() + 0.1
        end
    end
    -- decalage vers la camera (CameraOffset) : l'explosion passe devant la cible touchee au lieu d'etre coupee par elle ;
    -- les tailles sont corrigees pour garder la meme taille a l'ecran
    local ox, oy, oz = CX - x, CY - y, CZ - z
    local dd = sqrt(ox * ox + oy * oy + oz * oz) + 1e-6
    local off = min(FB.DECAL_IMPACT * e, dd * 0.5)
    ox, oy, oz = ox / dd * off, oy / dd * off, oz / dd * off
    x, y, z = x + ox, y + oy, z + oz
    e = e * (dd - off) / dd
    -- braise chaude au sol (ajout) : lueur orange a plat sous le choc, 1,2 s
    if im.sol and t < 1.2 and not SANS.sol then
        local s = im.sol
        local k = 1 - t / 1.2
        local nx, ny, nz = s[4], s[5], s[6]
        local ax, ay, az = ny * 0 - nz * 1, nz * 0 - nx * 0, nx * 1 - ny * 0          -- n x (0, 1, 0)
        local l = sqrt(ax * ax + ay * ay + az * az)
        if l < 1e-3 then ax, ay, az, l = 1, 0, 0, 1 end
        ax, ay, az = ax / l, ay / l, az / l
        local bx, by, bz = ny * az - nz * ay, nz * ax - nx * az, nx * ay - ny * ax
        local c, sn = cos(s[7]), sin(s[7])
        local rx, ry, rz = ax * c + bx * sn, ay * c + by * sn, az * c + bz * sn
        local ux, uy, uz = bx * c - ax * sn, by * c - ay * sn, bz * c - az * sn
        local w = 120 * im.ech * (0.7 + 0.3 * (1 - k))
        Couche("fbx_glow")
        local r, g, nx2, ra, ga = Teinte(1.3 * k * k, 0.09 * k * k)
        Quad(s[1], s[2], s[3], rx, ry, rz, ux, uy, uz, w, w, 0.5, 0.5, 0, 0, 1, 1, r, g, 0, 255 * min(1, k * 1.5))
        for _ = 1, nx2 do QuadA(s[1], s[2], s[3], rx, ry, rz, ux, uy, uz, w, w, 0.5, 0.5, 0, 0, 1, 1, ra, ga, 0, 255 * min(1, k * 1.5)) end
        Plein()
    end
    -- fumee sombre qui se dissipe (ajout) : couche noire « over » du champ (assombrit le fond, rien sur fond noir)
    if t > 0.15 and not SANS.fumee then
        Couche("fbx_fumee")
        for _, f in ipairs(im.fu) do
            local a = (t - 0.15 - f[5] * 0.5) / 2.4
            if a > 0 and a < 1 then
                local w = 400 * e * f[4] * (0.75 + 0.6 * a)
                local al = 0.9 * min(1, a * 5) * (1 - a) ^ 1.3
                Sprite(x + f[1], y + f[2], z + 12 * e / 0.394 * (t - 0.15) + 8, w, w, f[3] + 0.3 * t, 0, 0, 1, 1, 0, 0, 255, al)
            end
        end
        Plein()
    end
    -- Flash (tri -1) : M_Flash, 200-250 x {0:0, .1:1.5, 1:0}, rotation 16 deg/s, (10, .258), alpha {0:0, .5:.2, 1:0} x 5
    if t < 0.3 and not SANS.flash then
        local a = t / 0.3
        Couche("fbx_flash")
        local r, g = Col(10 * FLASH_EMAX, 0.258 * FLASH_EMAX)
        local w = im.wf * e * C.t_flash(a)
        Sprite(x, y, z, w, w, im.rf + 16 * RAD * t, 0, 0, 1, 1, r, g, 40, min(1, 5 * C.a_flash(a)))
        Plein()
    end
    Couche("fbx_glow")
    -- Glow_Start : flash rond 250 x {0:0, .1:1.5, 1:0}, (15, .1351), 0,25 s
    if t < 0.25 and not SANS.i_glow then
        local a = t / 0.25
        local r, g = Col(15, 0.1351)
        local w = 250 * e * C.t_flash(a)
        Sprite(x, y, z, w, w, 0, 0, 0, 1, 1, r, g, 255, C.a_031(a))
    end
    -- Glow_Start001 : 28 etincelles (150, 2.12), alpha x 3
    if not SANS.i_etincelles then
        local r, g = Col(150, 2.1219)
        for _, q in ipairs(im.et) do
            if q[7] < q[8] then
                local a = q[7] / q[8]
                local w = q[9] * e * C.t_etin(a)
                Sprite(q[1] + ox, q[2] + oy, q[3] + oz, w, w, 0, 0, 0, 1, 1, r, g, 255, 3 * C.a_031(a))
            end
        end
    end
    -- Glow_Start002 : 28 eclats alignes sur la vitesse, (0,5-1) x (15-40), (150, 12.6), alpha x 5
    if not SANS.i_eclats then
        local r, g = Col(150, 12.6061)
        for _, q in ipairs(im.ec) do
            if q[7] < q[8] then
                local a = q[7] / q[8]
                local k = C.t_etin(a)
                SpriteAxe(q[1] + ox, q[2] + oy, q[3] + oz, q[4], q[5], q[6], q[9] * e * k, q[10] * e * k, 0.5, 0.5, 0, 0, 1, 1, r, g, 255, 5 * C.a_031(a))
            end
        end
    end
    Plein()
    -- Glow_Start003 : etoile M_Hit, 360 x {0:.2, 1:1}, (150, 11), masque T_Mask_hit ^ (0,5 -> 5)
    if t < 0.3 and not SANS.hit then
        local a = t / 0.3
        Couche("fbx_hit")
        local r, g = Col(150, 10.9968)
        local w = 360 * e * C.t_hit(a)
        local lv = (C.p_hit(a) - 0.5) / 4.5 * 15
        local l0 = floor(lv)
        local fr = lv - l0
        for c = 0, 1 do
            local k = c == 0 and 1 or fr
            if l0 + c <= 15 and k > 0.01 then
                local u0, v0, u1, v1 = Case4(l0 + c)
                Sprite(x, y, z, w, w, 0, u0, v0, u1, v1, r, g, 255, k * C.a_031(a))
            end
        end
        Plein()
    end
    -- Empty / Empty001 : explosion en planche 8x8 (T_Magic_particle_Baker0Texture_9), 1,65 s
    if t < 1.65 and not SANS.explosion then
        local a = t / 1.65
        Couche("fbx_fil_c")
        local u0, v0, u1, v1 = Case8(a * 64)
        local r, g = Col(25, 1.0747)
        local w = 350 * e * C.t_empty(a)
        Sprite(x, y, z, w, w, im.r1, u0, v0, u1, v1, r, g, 255, 1.5 * C.a_empty(a))
        r, g = Col(1.5, 0.0645)
        w = 300 * e * C.t_empty(a)
        Sprite(x, y, z, w, w, im.r2, u0, v0, u1, v1, r, g, 255, 2)
        Plein()
    end
end

-- ================================================================== simulation et rendu (une passe pour tous les systemes)
local DERNIER
function FB.Etape()
    local now = CurTime()
    local dt = DERNIER and min(max(now - DERNIER, 0), 0.1) or 0
    if DERNIER == now then return end
    DERNIER = now
    local L = FB.SYS
    local n0 = #L
    local nl = {}
    for i = 1, n0 do
        local s = L[i]
        if s.vivant then
            if s.proj then MajProjectile(s, dt, now) else FB.MajImpact(s, dt, now) end
        end
        if s.vivant then nl[#nl + 1] = s end
    end
    for i = n0 + 1, #L do nl[#nl + 1] = L[i] end            -- impacts nes pendant ce pas
    FB.SYS = nl
end
function FB.Vider() for i = #FB.SYS, 1, -1 do FB.SYS[i] = nil end end

local function Champ()
    local now = CurTime()
    local L = {}
    for _, s in ipairs(FB.SYS) do
        if s.vivant and (s.impact or s.t >= 0) then
            local dx, dy, dz = s.x - CX, s.y - CY, s.z - CZ
            s.d2 = dx * dx + dy * dy + dz * dz
            L[#L + 1] = s
        end
    end
    table.sort(L, function(a, b) return a.d2 > b.d2 end)             -- du plus loin au plus proche (tri des translucides)
    for _, s in ipairs(L) do
        if s.proj then DessinerProjectile(s, now) else DessinerImpact(s, now) end
    end
end
FB.Champ = Champ

-- ------------------------------------------------------------------ chaine de rendu (jeu)
local RTQ, RTT4, RTS, RTT16, RTT64, RTU64, MHDR, MP, TAILLE
local function Quad2D(w, h)
    local ex, ey, u0, v0, u1, v1 = 1 + 8 / w, 1 + 8 / h, -3.5 / w, -3.5 / h, 1 + 4.5 / w, 1 + 4.5 / h
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    mesh.Begin(MATERIAL_QUADS, 1)
    V1:SetUnpacked(-ex, -ey, 0) PO(V1) TC(0, u0, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, -ey, 0) PO(V1) TC(0, u1, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, ey, 0) PO(V1) TC(0, u1, v0) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(-ex, ey, 0) PO(V1) TC(0, u0, v0) CO(255, 255, 255, 255) AV()
    mesh.End()
end
local function MatFlou(nom, src, ajout, c0, c1)
    local m = CreateMaterial("ArkFbx_" .. nom .. "_" .. TAILLE, "screenspace_general", {
        ["$pixshader"] = "ark_fbx_flou_ps30", ["$vertexshader"] = "ark_passe_vs30",
        ["$basetexture"] = src:GetName(), ["$texture1"] = ajout:GetName(),
        ["$linearread_basetexture"] = "1", ["$linearread_texture1"] = "1", ["$linearwrite"] = "1",
        ["$ignorez"] = "1", ["$cull"] = "0", ["$depthtest"] = "0",
        ["$c0_x"] = tostring(c0[1]), ["$c0_y"] = tostring(c0[2]), ["$c0_z"] = tostring(c0[3]), ["$c0_w"] = tostring(c0[4]),
        ["$c1_x"] = tostring(c1[1]), ["$c1_y"] = tostring(c1[2]), ["$c1_z"] = tostring(c1[3]), ["$c1_w"] = "0",
    })
    m:SetTexture("$basetexture", src)
    m:SetTexture("$texture1", ajout)
    for i, v in ipairs(c0) do m:SetFloat("$c0_" .. ({ "x", "y", "z", "w" })[i], v) end
    for i, v in ipairs(c1) do m:SetFloat("$c1_" .. ({ "x", "y", "z", "w" })[i], v) end
    return m
end
local function Init()
    local sw, sh = ScrW(), ScrH()
    local cle = sw .. "x" .. sh
    if TAILLE == cle then return MHDR ~= false end
    TAILLE = cle
    if not GetRenderTargetEx then MHDR = false return false end
    local m = Material("slayn/arkaia/arkaia_katon/fbx/fbx_hdr")
    if not m or m:IsError() then MHDR = false print("[ark_katon] fireball : shader fbx_hdr absent") return false end
    local fl = bit.bor(4, 8, 256, 512)
    local qw, qh = ceil(sw / 4), ceil(sh / 4)
    local s16w, s16h = ceil(sw / 16), ceil(sh / 16)
    RTQ = GetRenderTargetEx("ArkFbxQ_" .. cle, qw, qh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    RTT4 = GetRenderTargetEx("ArkFbxT4_" .. cle, qw, qh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    RTS = GetRenderTargetEx("ArkFbxS_" .. cle, s16w, s16h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    RTT16 = GetRenderTargetEx("ArkFbxT16_" .. cle, s16w, s16h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    local s64w, s64h = ceil(sw / 64), ceil(sh / 64)
    RTT64 = GetRenderTargetEx("ArkFbxT64_" .. cle, s64w, s64h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    RTU64 = GetRenderTargetEx("ArkFbxU64_" .. cle, s64w, s64h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
    local fb1 = render.GetScreenEffectTexture(1)
    local mf = sw / 1280                                     -- taille du halo proportionnelle a la largeur (comme Unreal)
    local g1, g2, g3 = max(FB.HALO[1], 1e-4), max(FB.HALO[2], 1e-4), max(FB.HALO[3], 1e-4)
    MP = {
        { RTQ, MatFlou("r1", fb1, fb1, { 0, 0, g1 * FB.K, g1 * FB.KG }, { 1 / sw, 1 / sh, 1 }) },     -- champ -> 1/4, x g1 (HDR)
        { RTS, MatFlou("r2", RTQ, RTQ, { 0, 0, g2 / g1, g2 / g1 }, { 1 / qw, 1 / qh, 1 }) },             -- 1/4 -> 1/16, x g2
        { RTT64, MatFlou("r3", RTS, RTS, { 0, 0, g3 / g2, g3 / g2 }, { 1 / s16w, 1 / s16h, 1 }) },       -- 1/16 -> 1/64, x g3
        { RTU64, MatFlou("th", RTT64, RTT64, { mf / s64w, 0, 1, 0 }, { 1, 1, 0 }) },                  -- flou 1/64 horizontal
        { RTT64, MatFlou("tv", RTU64, RTU64, { 0, mf / s64h, 1, 0 }, { 1, 1, 0 }) },                  -- flou 1/64 vertical
        { RTT16, MatFlou("sh", RTS, RTS, { mf / s16w, 0, 1, 0 }, { 1, 1, 0 }) },                      -- flou 1/16 horizontal
        { RTS, MatFlou("sv", RTT16, RTT64, { 0, mf / s16h, 1, 1 }, { 1, 1, 0 }) },                    -- flou 1/16 vertical + 1/64
        { RTT4, MatFlou("qh", RTQ, RTQ, { mf / qw, 0, 1, 0 }, { 1, 1, 0 }) },                         -- flou 1/4 horizontal
        { RTQ, MatFlou("qv", RTT4, RTS, { 0, mf / qh, 1, 1 }, { 1, 1, 0 }) },                         -- flou 1/4 vertical + le reste
    }
    m:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
    m:SetTexture("$texture1", fb1)
    m:SetTexture("$texture2", RTQ)
    MHDR = m
    print("[ark_katon] fireball : chaine HDR prete " .. cle)
    return true
end
FB.NTMS = 0
function FB.Rendu()
    if not Init() then return end
    local sw, sh = ScrW(), ScrH()
    local tms = 1
    if render.GetToneMappingScaleLinear then
        local v = render.GetToneMappingScaleLinear()
        if v and v.x and v.x > 0.02 then tms = v.x end
    end
    FB.TMS = tms
    ITMS = 1 / tms
    BCOV = 255 * min(1, ITMS) ^ G22
    if (FB.TLOG or 0) < CurTime() then                    -- journal du banc : echelle tonemap HDR du jeu (le champ en depend)
        FB.TLOG = CurTime() + 2
        print(string.format("[ark_katon] fireball tms %.3f systemes %d", tms, #FB.SYS))
    end
    render.UpdateScreenEffectTexture(0)                       -- image du jeu sans le feu
    render.Clear(0, 0, 0, 0, false, false)                    -- couleur seulement : la profondeur cache le feu derriere les murs
    local ok, err = pcall(Champ)
    NQ, NQA = 0, 0
    if not ok and not FB.ERR then FB.ERR = true print("[ark_katon] fireball " .. tostring(err)) end
    render.UpdateScreenEffectTexture(1)                       -- champ
    for _, ps in ipairs(MP) do
        render.PushRenderTarget(ps[1])
        render.SetMaterial(ps[2])
        Quad2D(ps[1]:Width(), ps[1]:Height())
        render.PopRenderTarget()
    end
    local m = MHDR
    m:SetFloat("$c0_x", FB.K) m:SetFloat("$c0_y", FB.EXPO) m:SetFloat("$c0_z", 1) m:SetFloat("$c0_w", FB.FOND) m:SetFloat("$c2_x", FB.KG) m:SetFloat("$c2_y", FB.HALO_CIEL or 0.85) m:SetFloat("$c3_x", FB.CHAUD[1]) m:SetFloat("$c3_y", FB.CHAUD[2]) m:SetFloat("$c3_z", FB.CHAUD[3] or 0.02) m:SetFloat("$c3_w", FB.CHAUD[4] or 0.35)
    m:SetFloat("$c1_x", FB.OPA[1]) m:SetFloat("$c1_y", FB.OPA[2]) m:SetFloat("$c1_z", FB.S0) m:SetFloat("$c1_w", 1 / (math.log(1 + FB.XMAX / FB.S0) / math.log(2)))
    render.SetMaterial(m)
    Quad2D(sw, sh)
end

-- marques brulees au sol (dessinees dans la scene AVANT le champ : elles font partie du fond) ; s'effacent en 6 s
local MAT_BRULE
function FB.Marques()
    local L = FB.MARQUES
    if #L == 0 then return end
    local now = CurTime()
    MAT_BRULE = MAT_BRULE or Material("slayn/arkaia/arkaia_katon/kt/kt_brule")
    local j = 0
    for i = 1, #L do
        local m = L[i]
        if now - m[2] < 6.5 then j = j + 1 L[j] = m end
    end
    for i = #L, j + 1, -1 do L[i] = nil end
    if j == 0 then return end
    render.SetMaterial(MAT_BRULE)
    PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    mesh.Begin(MATERIAL_QUADS, j)
    for i = 1, j do
        local s, t, e = L[i][1], now - L[i][2], L[i][3]
        local al = min(1, t / 0.12) * (1 - max(0, min(1, (t - 3.5) / 3)))
        local nx, ny, nz = s[4], s[5], s[6]
        local ax, ay, az = -nz, 0, nx
        local l = sqrt(ax * ax + az * az)
        if l < 1e-3 then ax, ay, az, l = 1, 0, 0, 1 end
        ax, ay, az = ax / l, ay / l, az / l
        local bx, by, bz = ny * az - nz * ay, nz * ax - nx * az, nx * ay - ny * ax
        local c, sn = cos(s[7]), sin(s[7])
        local r = 60 * e * (0.85 + 0.15 * min(1, t / 0.3))
        local rx, ry, rz = (ax * c + bx * sn) * r, (ay * c + by * sn) * r, (az * c + bz * sn) * r
        local ux, uy, uz = (bx * c - ax * sn) * r, (by * c - ay * sn) * r, (bz * c - az * sn) * r
        local a = 200 * al
        V1:SetUnpacked(s[1] - rx + ux, s[2] - ry + uy, s[3] - rz + uz) PO(V1) TC(0, 0, 0) CO(255, 255, 255, a) AV()
        V1:SetUnpacked(s[1] + rx + ux, s[2] + ry + uy, s[3] + rz + uz) PO(V1) TC(0, 1, 0) CO(255, 255, 255, a) AV()
        V1:SetUnpacked(s[1] + rx - ux, s[2] + ry - uy, s[3] + rz - uz) PO(V1) TC(0, 1, 1) CO(255, 255, 255, a) AV()
        V1:SetUnpacked(s[1] - rx - ux, s[2] - ry - uy, s[3] - rz - uz) PO(V1) TC(0, 0, 1) CO(255, 255, 255, a) AV()
    end
    mesh.End()
end
-- distorsion de chaleur (Distortion de NS_Projectile_Hit_3, simplifiee) : 3 sprites Refract qui gonflent, apres la composition
local MAT_DIST
function FB.Distorsion()
    if FB.DISTORSION == false then return end
    local n = 0
    for _, s in ipairs(FB.SYS) do if s.impact and s.t < 1 then n = n + 1 end end
    if n == 0 then return end
    if MAT_DIST == nil then
        MAT_DIST = Material("slayn/arkaia/arkaia_katon/fbx/fbx_distorsion")
        if not MAT_DIST or (MAT_DIST.IsError and MAT_DIST:IsError()) then MAT_DIST = false end
    end
    if not MAT_DIST then return end
    if render.UpdateRefractTexture then render.UpdateRefractTexture() end
    render.SetMaterial(MAT_DIST)
    for _, im in ipairs(FB.SYS) do
        if im.impact and im.t < 1 then
            local a = im.t / 1
            local al = a < 0.26 and a / 0.26 or (a < 0.49 and 1 or (1 - a) / 0.51)
            for k = 1, 3 do
                local w = (300 + 50 * k) * im.ech * C.t_glow(min(1, a * (0.8 + 0.15 * k)))
                Sprite(im.x, im.y, im.z, w, w, k * 2.1 + im.t * 0.4, 0, 0, 1, 1, 0, 0, 0, 0)
                local b0 = (NQ - 1) * 24
                if NQ > 0 then Q[b0 + 21], Q[b0 + 22], Q[b0 + 23], Q[b0 + 24] = 255, 255, 255, 255 * al * 0.8 end
            end
        end
    end
    if NQ > 0 then Vider(Q, NQ) NQ = 0 end
    NQA = 0
end

hook.Add("PostDrawTranslucentRenderables", "ArkKatonFBX", function(prof, ciel, ciel3d)
    if prof or ciel or ciel3d then return end
    FB.Etape()
    FB.Marques()
    local vide = #FB.SYS == 0
    if vide and FB.FOND ~= 0 then return end
    local cam = EyePos()
    CX, CY, CZ = cam.x, cam.y, cam.z
    if ARK_MOCK_FBX then ARK_MOCK_FBX(Champ, FB) NQ, NQA = 0, 0 FB.Distorsion() return end
    FB.Rendu()
    FB.Distorsion()
end)
hook.Add("PostCleanupMap", "ArkKatonFBX", function() FB.Vider() end)

