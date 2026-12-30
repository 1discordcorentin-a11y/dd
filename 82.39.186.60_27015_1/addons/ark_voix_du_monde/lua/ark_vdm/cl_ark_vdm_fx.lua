-- oink.industries
-- lua source: addons/ark_voix_du_monde/lua/ark_vdm/cl_ark_vdm_fx.lua
--[[
    Arkaia — Voix du Monde : le noyau lumineux

    Portage fidele de LightFx.java et SageCore.java du mod Great Sage.
    Les constantes, les formules et l'ordre des couches sont repris tels quels ;
    seules les primitives de dessin changent (surface.* au lieu de GuiGraphics).

    Deux differences imposees par le moteur :
      - les trois textures sont pre-generees en PNG au lieu d'etre construites
        a l'execution ; les formules de degrade sont identiques ;
      - la rotation de GMod tourne dans l'autre sens que celle de Minecraft,
        les angles sont donc negatifs a l'appel.

    NE PAS REECRIRE CE FICHIER. C'est un portage fidele suivi d'une quinzaine
    d'allers-retours de reglage avec Slayn sur les couleurs, les timings et
    l'animation de sortie. Un « equivalent » redessine a partir d'une
    description ne retombera pas dessus.
]]

ArkVDM = ArkVDM or {}
local T = ArkVDM

--------------------------------------------------------------------------------
-- Textures
--------------------------------------------------------------------------------

local MAT_GLOW = Material("ark_vdm/ark_vdm_glow.png", "smooth")
local MAT_BEAM = Material("ark_vdm/ark_vdm_beam.png", "smooth")
local MAT_RING = Material("ark_vdm/ark_vdm_ring.png", "smooth")

--------------------------------------------------------------------------------
-- Couleurs, decomposees une fois pour toutes.
-- Rien n'alloue de Color() dans le chemin de rendu.
--------------------------------------------------------------------------------

--[[
    Palette relevee sur l'image de reference.

    Le mod d'origine tire vers le vert menthe (0xDFFCEC). La Voix du Monde de
    la serie est doree : coeur blanc chaud, corps ambre, anneaux or, et un
    halo turquoise seulement en peripherie.
]]
T.GOLD      = { 255, 196, 106 }   -- structure : rayons, orbites, ossature
T.GOLD_DEEP = { 232, 146,  44 }   -- ambre profond : poussieres, halo externe
T.EMBER     = { 208, 104,  24 }   -- braise, le point le plus chaud du degrade
T.WHITE     = { 255, 255, 255 }   -- coeur de l'etoile, sommets

-- Plus aucun vert : le turquoise des poussieres est remplace par de l'ambre.
T.SAGE      = T.GOLD
T.SAGE_DEEP = T.GOLD_DEEP

--[[
    Raretes reharmonisees dans la palette doree.

    Le mod utilisait un arc-en-ciel : vert pour "intrinsic", bleu pour
    "resistance", bleute pour "common". L'orbite du milieu prenant cette
    couleur, un KG de rarete moyenne faisait virer le noyau au vert.

    Ici la hierarchie se lit sur la temperature : du blanc incandescent pour
    le plus rare, jusqu'au bronze pour le plus commun. Aucune sortie de gamme.
]]
T.TIER_COLORS = {
    ultimate   = { 255, 244, 214 },   -- blanc incandescent
    unique     = { 255, 208, 128 },   -- or vif
    extra      = { 255, 178,  72 },   -- ambre
    intrinsic  = { 236, 148,  48 },   -- cuivre
    common     = { 206, 162, 110 },   -- bronze pale
    resistance = { 208, 104,  24 },   -- braise
}

--[[
    Une seule couleur pour toutes les raretes.

    Le mod donnait une teinte differente par rarete, et l'orbite du milieu la
    prenait : le noyau changeait de couleur selon le KG. On garde l'or pour
    tout le monde, l'hologramme est identique a chaque annonce.

    DEMANDE EXPLICITE DE SLAYN : « je veux pas de difference sur les raretes ».
    La table TIER_COLORS reste ci-dessus, deja reharmonisee dans les tons
    chauds : il suffit de retablir le lookup pour reactiver la distinction.
    Ne pas la reactiver sans qu'il le demande.
]]
T.TIER_UNIFORM = true

function T.TierColor(tier)
    if T.TIER_UNIFORM then return T.GOLD end
    return T.TIER_COLORS[tier or ""] or T.GOLD
end

--------------------------------------------------------------------------------
-- Primitives
--------------------------------------------------------------------------------

local function Sprite(mat, x, y, w, h, angDeg, col, alpha)
    if alpha <= 0.004 or w < 0.4 or h < 0.4 then return end
    surface.SetMaterial(mat)
    surface.SetDrawColor(col[1], col[2], col[3], math.Clamp(alpha * 255, 0, 255))
    -- angle negatif : GMod tourne dans le sens inverse de Minecraft
    surface.DrawTexturedRectRotated(x, y, w, h, -angDeg)
end

local function Glow(x, y, w, h, col, alpha)
    Sprite(MAT_GLOW, x, y, w, h, 0, col, alpha)
end

local function Beam(x, y, length, thickness, angDeg, col, alpha)
    Sprite(MAT_BEAM, x, y, length, thickness, angDeg, col, alpha)
end

local function Ray(x, y, length, thickness, angDeg, col, alpha)
    local rad = math.rad(angDeg)
    Beam(x + math.cos(rad) * length * 0.5, y + math.sin(rad) * length * 0.5,
         length, thickness, angDeg, col, alpha)
end

local function Ring(x, y, radiusX, radiusY, col, alpha)
    Sprite(MAT_RING, x, y, radiusX * 2, radiusY * 2, 0, col, alpha)
end

T.Glow, T.Beam, T.Ray, T.Ring = Glow, Beam, Ray, Ring

function T.BeginAdditive()
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
end

function T.EndAdditive()
    render.OverrideBlend(false)
end

--------------------------------------------------------------------------------
-- L'icosaedre : 12 sommets, 20 faces, 30 aretes.
-- Construit une seule fois au chargement.
--------------------------------------------------------------------------------

local PHI = 1.618034

local VERTS = {
    { -1, PHI, 0 }, { 1, PHI, 0 }, { -1, -PHI, 0 }, { 1, -PHI, 0 },
    { 0, -1, PHI }, { 0, 1, PHI }, { 0, -1, -PHI }, { 0, 1, -PHI },
    { PHI, 0, -1 }, { PHI, 0, 1 }, { -PHI, 0, -1 }, { -PHI, 0, 1 },
}
for _, p in ipairs(VERTS) do
    local len = math.sqrt(p[1] * p[1] + p[2] * p[2] + p[3] * p[3])
    p[1], p[2], p[3] = p[1] / len, p[2] / len, p[3] / len
end

-- Indices repris du Java, decales de 1 (Lua compte a partir de 1)
local FACES = {
    {1,12,6},{1,6,2},{1,2,8},{1,8,11},{1,11,12},{2,6,10},{6,12,5},{12,11,3},
    {11,8,7},{8,2,9},{4,10,5},{4,5,3},{4,3,7},{4,7,9},{4,9,10},{5,10,6},
    {3,5,12},{7,3,11},{9,7,8},{10,9,2},
}

local EDGES = {}
do
    local seen = {}
    for _, f in ipairs(FACES) do
        for i = 1, 3 do
            local a, b = f[i], f[i % 3 + 1]
            local lo, hi = math.min(a, b), math.max(a, b)
            local key = lo * 100 + hi
            if not seen[key] then
                seen[key] = true
                EDGES[#EDGES + 1] = { lo, hi }
            end
        end
    end
end

-- Table de travail preallouee : la projection ne cree rien par frame.
local SCREEN = {}
for i = 1, #VERTS do SCREEN[i] = { 0, 0, 0 } end

local function Project(src, yaw, pitch, out)
    local cy, sy = math.cos(yaw), math.sin(yaw)
    local x =  src[1] * cy + src[3] * sy
    local z = -src[1] * sy + src[3] * cy
    local cp, sp = math.cos(pitch), math.sin(pitch)
    out[1] = x
    out[2] = src[2] * cp - z * sp
    out[3] = src[2] * sp + z * cp
end

-- Vecteur de travail pour les orbites
local SRC = { 0, 0, 0 }
local PT  = { 0, 0, 0 }

--------------------------------------------------------------------------------
-- Les cinq couches, dans l'ordre du mod
--------------------------------------------------------------------------------

local function Ease(t)
    local inv = 1 - math.Clamp(t, 0, 1)
    return 1 - inv * inv * inv
end
T.Ease = Ease

local function DrawRays(cx, cy, radius, time, build, alpha, voice, s)
    -- 22 dans le mod. A l'echelle du jeu ca fait des points isoles espaces de
    -- 100 px ; a 11 les rayons redeviennent des traits continus.
    local step = 11 * s
    for r = 0, 17 do
        local angle = math.pi * 2 * r / 18 + time * 7.0e-5
        local cos, sin = math.cos(angle), math.sin(angle)
        local drift = (time * 0.035) % 22 * s
        local reach = radius * (3.2 + voice * 0.9)
        local d = radius * 0.75 + drift
        while d < reach do
            local fade = 1 - d / reach
            Glow(cx + cos * d * build, cy + sin * d * build,
                 (3.4 + fade * 2 + voice * 2) * s, (3.4 + fade * 2 + voice * 2) * s,
                 T.SAGE, alpha * build * fade * 0.5)
            d = d + step
        end
    end
end

local function DrawOrbits(cx, cy, radius, time, build, alpha, accent, s)
    for ring = 0, 2 do
        local tilt = 0.5 + ring * 0.75
        local spin = time * (4.2e-4 - ring * 1.1e-4) * (ring % 2 == 0 and 1 or -1)
        local rr   = radius * (1.02 + ring * 0.16) * build
        local col  = (ring == 1) and accent or T.SAGE
        for i = 0, 53 do
            if i % 3 ~= 2 then
                local angle = math.pi * 2 * i / 54 + spin
                SRC[1], SRC[2], SRC[3] = math.cos(angle), 0, math.sin(angle)
                Project(SRC, ring * 1.1, tilt, PT)
                local w = 0.28 + 0.72 * (PT[3] + 1) * 0.5
                Glow(cx + PT[1] * rr, cy + PT[2] * rr, 4.2 * w * s, 4.2 * w * s,
                     col, alpha * build * 0.7 * w)
            end
        end
    end
end

local function DrawFrame(cx, cy, scale, time, build, alpha, s)
    local yaw   = time * 3.4e-4
    local pitch = 0.42 + math.sin(time * 2.1e-4) * 0.28
    for i = 1, #VERTS do Project(VERTS[i], yaw, pitch, SCREEN[i]) end

    for _, e in ipairs(EDGES) do
        local a, b = SCREEN[e[1]], SCREEN[e[2]]
        local ax, ay = cx + a[1] * scale, cy + a[2] * scale
        local bx, by = cx + b[1] * scale, cy + b[2] * scale
        local dx, dy = bx - ax, by - ay
        local length = math.sqrt(dx * dx + dy * dy)
        if length >= 0.5 then
            local depth  = (a[3] + b[3]) * 0.5
            local weight = 0.3 + 0.7 * (depth + 1) * 0.5
            local angle  = math.deg(math.atan2(dy, dx))
            Beam((ax + bx) * 0.5, (ay + by) * 0.5, length, 2.6 * weight * s,
                 angle, T.SAGE, alpha * build * 0.62 * weight)
        end
    end

    for i = 1, #SCREEN do
        local v = SCREEN[i]
        local w = 0.35 + 0.65 * (v[3] + 1) * 0.5
        Glow(cx + v[1] * scale, cy + v[2] * scale, 5.5 * w * s, 5.5 * w * s,
             T.WHITE, alpha * build * 0.55 * w)
    end
end

--[[
    Les anneaux concentriques.

    Le noyau du mod n'en a pas : LightFx fournit bien une texture d'anneau, mais
    SageCore ne l'appelle jamais. Or c'est ce qui structure l'image de reference
    — des cercles nets autour du coeur, la ou nos orbites ne donnent que des
    perles isolees.

    Ils sont legerement ovales et respirent en decale, pour ne pas ressembler a
    des cercles plaques.
]]
local function DrawRings(cx, cy, radius, time, build, alpha, voice, s)
    for i = 0, 2 do
        local base  = radius * (1.30 + i * 0.62) * build
        local pulse = 1 + 0.035 * math.sin(time / 620 + i * 2.1) + voice * 0.06
        local r     = base * pulse
        Ring(cx, cy, r, r * 0.93, T.GOLD, alpha * (0.34 - i * 0.08))
    end
end

local function DrawMotes(cx, cy, radius, time, alpha, s)
    for i = 0, 29 do
        local angle = i * 2.399963 + time * 1.3e-4 * (i % 3 + 1)
        local drift = (time / 4200 + i * 0.6180339) % 1
        local dist  = radius * (1.1 + drift * 1.9)
        local fade  = math.sin(drift * math.pi)
        -- Les poussieres refroidissent en s'eloignant : or pres du noyau,
        -- braise au bout de leur course.
        local col = (drift < 0.5) and T.GOLD_DEEP or T.EMBER
        Glow(cx + math.cos(angle) * dist, cy + math.sin(angle) * dist * 0.72,
             (3 + fade * 3) * s, (3 + fade * 3) * s,
             col, alpha * fade * 0.55)
    end
end

local function DrawStar(cx, cy, radius, time, build, alpha, voice, s)
    local pulse = 0.85 + 0.15 * math.sin(time / 240) + voice * 0.75
    -- 0.42 dans le mod : le coeur n'etait qu'un point. La reference montre un
    -- centre incandescent qui occupe une bonne part du disque.
    local size  = radius * 0.62 * build * pulse
    Glow(cx, cy, size * 2.4, size * 2.4, T.GOLD_DEEP, alpha * 0.34)
    Glow(cx, cy, size * 1.5, size * 1.5, T.GOLD,      alpha * 0.46)
    Glow(cx, cy, size * 0.8, size * 0.8, T.WHITE, alpha * (0.75 + voice * 0.25))
    for i = 0, 7 do
        local angle  = i * 45 + time * 0.002
        local length = (i % 2 == 0 and size * 3.4 or size * 1.7) * pulse
        Ray(cx, cy, length, 3.2 * s, angle, T.WHITE, alpha * build * 0.5)
    end
end

--------------------------------------------------------------------------------
-- Le noyau complet
--   s = facteur d'echelle ecran (les constantes du mod sont en pixels Minecraft)
--------------------------------------------------------------------------------

--[[
    La disparition, en trois temps.

    Le mod n'en a pas : son annonce glisse hors de l'ecran, point. Ici on
    applique le decoupage classique d'une animation d'impact.

        e = 0        l'annonce vit
        e < 0.22     IL SE RAMASSE   le noyau se contracte et blanchit
        e ~ 0.30     IL ECLATE       eclair, ondes, echardes radiales
        e > 0.55     IL SE DISSIPE   tout s'ecarte et s'eteint
        e = 1        plus rien

    La contraction avant l'explosion est ce qui rend le coup lisible : sans
    elle, l'onde part de nulle part et ne se remarque pas.
]]

-- Taille du noyau pendant la sortie. Sert aussi a l'entree, dans l'autre sens.
function T.ExitBuild(e)
    if e <= 0 then return 1 end
    -- Il se ramasse : de 1 a 0.78
    if e < 0.22 then return 1 - e end
    -- Puis il s'ecrase, en courbe quadratique pour que ce soit sec
    local p = math.Clamp((e - 0.22) / 0.30, 0, 1)
    local inv = 1 - p
    return 0.78 * inv * inv
end

function T.RenderExit(cx, cy, radius, e, s)
    if e <= 0.001 then return end

    -- --- 1. la contraction : le noyau blanchit juste avant de lacher --------
    if e < 0.26 then
        local charge = e / 0.26
        Glow(cx, cy, radius * (1.6 - charge * 0.7), radius * (1.6 - charge * 0.7),
             T.WHITE, charge * 0.55)
    end

    -- --- 2. l'eclair : bref, c'est lui qui donne le coup --------------------
    local flash = math.max(0, 1 - math.abs(e - 0.28) / 0.16)
    if flash > 0 then
        Glow(cx, cy, radius * 3.4 * flash, radius * 3.4 * flash, T.GOLD,  flash * 0.5)
        Glow(cx, cy, radius * 1.5 * flash, radius * 1.5 * flash, T.WHITE, flash * 0.85)
    end

    -- --- 3. trois ondes decalees : une seule ferait plat --------------------
    for i = 0, 2 do
        local retard = 0.22 + i * 0.10
        if e > retard then
            local p   = (e - retard) / (1 - retard)
            local inv = 1 - p
            local r   = radius * (0.9 + p * (3.4 + i * 1.5))
            Ring(cx, cy, r, r * 0.93,
                 (i == 1) and T.GOLD_DEEP or T.GOLD,
                 inv * inv * (0.55 - i * 0.13))
        end
    end

    -- --- 4. les echardes : elles partent en meme temps que l'onde -----------
    if e > 0.24 then
        local p   = (e - 0.24) / 0.76
        local inv = 1 - p
        for i = 0, 11 do
            local ang = i * 30 + 7
            local len = radius * (0.5 + p * 4.6)
            Ray(cx, cy, len, 2.8 * s * inv, ang, T.GOLD, inv * inv * 0.5)
        end
    end

    -- --- 5. les braises : projetees, elles ralentissent en s'eteignant ------
    if e > 0.26 then
        local p   = (e - 0.26) / 0.74
        local inv = 1 - p
        -- racine carree : rapides au depart, elles freinent ensuite
        local dist = radius * (1 + math.sqrt(p) * 3.6)
        for i = 0, 15 do
            local ang = i * 2.399963 + 0.7
            Glow(cx + math.cos(ang) * dist, cy + math.sin(ang) * dist * 0.82,
                 (2.5 + inv * 3) * s, (2.5 + inv * 3) * s,
                 (i % 2 == 0) and T.GOLD or T.EMBER, inv * inv * 0.6)
        end
    end
end

function T.RenderCore(cx, cy, radius, time, build, alpha, accent, voice, s)
    if alpha <= 0.004 then return end

    local eased  = Ease(build)
    local breath = 1 + voice * 0.14
    local scale  = radius * (0.15 + 0.85 * eased) * breath
    local lit    = alpha * (0.95 + voice * 0.5)

    --[[
        Le corps de l'orbe. Le mod n'en a pas : son interface se dessine sur le
        fond sombre d'un inventaire, ou l'additif ressort tout seul. En jeu, sur
        une scene eclairee, ces memes couches disparaissent et il ne reste que
        des traits fins.

        Ces trois disques posent la masse lumineuse que la reference montre :
        ambre large, or au centre, blanc chaud au coeur.
    ]]
    Glow(cx, cy, radius * 3.6 * breath, radius * 3.6 * breath, T.EMBER,     alpha * 0.22)
    Glow(cx, cy, radius * 2.3 * breath, radius * 2.3 * breath, T.GOLD_DEEP, alpha * 0.32)
    Glow(cx, cy, radius * 1.4 * breath, radius * 1.4 * breath, T.GOLD,      alpha * 0.34)

    DrawRays  (cx, cy, radius * breath, time, eased, lit, voice, s)
    DrawRings (cx, cy, radius * breath, time, eased, lit, voice, s)
    DrawOrbits(cx, cy, radius * breath, time, eased, lit, accent, s)
    DrawFrame (cx, cy, scale,           time, eased, lit, s)
    DrawMotes (cx, cy, radius,          time, alpha, s)
    DrawStar  (cx, cy, radius,          time, eased, alpha, voice, s)
end

