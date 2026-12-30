-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_excalibur_rendu.lua
-- ═══════════════════════════════════════════════════════════════
--  EXCALIBUR (rang S) — le dessin
-- ═══════════════════════════════════════════════════════════════
--
-- Une grande epee de chakra droite, translucide, bleue et blanche, prise dans
-- un amas de filaments qui partent de la garde ; au sol, une rupture lineaire
-- sur toute la longueur de la lame, avec gerbes, fronts de pression, debris
-- et effets d'ecran. Les etats et le reseau vivent dans cl_expert_excalibur.lua ;
-- ce fichier ne fait que dessiner ce qu'on lui donne.
--
-- LE COUT. Tout est dessine a chaque image pour chaque Excalibur visible :
--  · aucun Vector, Angle, Color ni table cree ici par image — des constantes
--    de fichier et des scratchs mutes en place, un par site de dessin ;
--  · des populations FIXES (table BUDGET) : le nombre de rubans, de points et
--    de sprites ne depend ni du temps ni de la distance ;
--  · au-dela de BUDGET.detail les couches fines tombent, au-dela de
--    BUDGET.loin plus rien n'est dessine (distance mesuree a la LAME ou a la
--    LIGNE, pas au lanceur : l'objet fait blade_length de long) ;
--  · au plus BUDGET.rendus Excalibur dessinees dans la meme image.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert or not K.Expert.ExcaliburGeo then return end
local X = K.Expert
local G = X.ExcaliburGeo
X.ExcaliburVisuel = X.ExcaliburVisuel or {}
local V = X.ExcaliburVisuel

local sin, cos, floor, min, max, sqrt, exp, pi = math.sin, math.cos, math.floor, math.min, math.max, math.sqrt, math.exp, math.pi
local Lisse = G.Lisse
local Section = G.Section
local PROFIL = G.PROFIL
local NPROFIL = #PROFIL
local LARGEUR_MODELE = G.MODELE_LARGEUR

local BUDGET = {
    rendus = 3, detail = 2500, loin = 6000,
    filaments = 40, filamentsLoin = 20, pasFilament = 16,
    flammes = 16, pasFlamme = 12, eclairs = 5, pasEclair = 12, braises = 64,
    courants = 7, pasCourant = 12, arcs = 5, pasArc = 7,
    spirales = 6, pasSpirale = 20, poussieres = 48, pasAnneau = 48,
    pasGerbe = 14, gerbeTous = 6, decharges = 12, pasDecharge = 8, fumees = 48,
    rochers = 14, etincelles = 80, traits = 32,
}
V.BUDGET = BUDGET

local RUBAN = Material(X.Materiau.excalibur_ribbon)
local FLAMME = Material(X.Materiau.excalibur_flame)
local HALO = Material(X.Materiau.excalibur_halo)
local FUMEE = Material("particle/particle_smokegrenade")
-- Un volume de chakra uni : sans la texture de la lame, teinte et opacite
-- posees par la modulation de rendu (le modele n'a pas de couleur de sommet).
local COQUE = CreateMaterial("arkaia_kenexpert_excalibur_coque", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$model"] = "1", ["$translucent"] = "1",
    ["$vertexalpha"] = "0", ["$vertexcolor"] = "0", ["$additive"] = "0",
    ["$nocull"] = "0", ["$ignorez"] = "0", ["$nofog"] = "0",
})

-- Valeurs pseudo-aleatoires fixes, calculees une fois.
local GRAINE = {}
for i = 1, 1400 do GRAINE[i] = (sin(i * 127.1) * 43758.5453) % 1 end
local function Graine(i) return GRAINE[i] or (sin(i * 127.1) * 43758.5453) % 1 end
V.Graine = Graine
-- Bruit qui change a chaque pas de temps : jamais mis en cache.
local function Bruit(x) return (sin(x) * 43758.5453) % 1 end
local function Pow(x, e) return x > 0 and x ^ e or 0 end
local function Env40(u) return Pow(sin(pi * min(max(u, 0), 1)), 0.4) end
local function Env55(u) return Pow(sin(pi * u), 0.55) end

-- ── Le repere de la lame, pour l'image en cours ──────────────────────────
-- Prise (G), axe (A), cote vers le tranchant (S), epaisseur (U). La lame vit
-- dans le plan vertical de la frappe : c'est le repere de sh_expert_excalibur.lua.
local GX, GY, GZ = 0, 0, 0
local AX, AY, AZ = 0, 0, 1
local SX, SY, SZ = 1, 0, 0
local UX, UY, UZ = 0, 1, 0
local LEN, WID, ECH = 0, 0, 0
local P1, P2 = Vector(), Vector()
local function Pt(v, d, s, e)
    v:SetUnpacked(GX + AX * d + SX * s + UX * e, GY + AY * d + SY * s + UY * e, GZ + AZ * d + SZ * s + UZ * e)
end
-- Points d'un ruban dessine en deux passes.
local PTS, LARG = {}, {}
for i = 1, 32 do PTS[i] = Vector(); LARG[i] = 0 end

-- Couleurs : une par site de dessin.
local C_GAINE, C_FLAMME, C_ECLAIR, C_BRAISE = Color(55, 150, 255), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local C_FIL, C_TRANCHANT, C_DOS, C_COURANT, C_ARC = Color(0, 0, 0), Color(135, 221, 255), Color(135, 222, 255), Color(0, 0, 0), Color(190, 238, 255)
local C_SPIRALE, C_POUSSIERE, C_ANNEAU1, C_ANNEAU2 = Color(0, 0, 0), Color(160, 225, 255), Color(55, 170, 255), Color(165, 225, 255)
local C_GUIDE = Color(0, 0, 0)
local GUIDE_OK, GUIDE_KO = Color(85, 210, 255, 140), Color(245, 85, 75, 140)
local FIL_LUEUR, FIL_COEUR, FIL_BLANC = Color(25, 125, 255, 50), Color(70, 200, 255, 195), Color(180, 237, 255, 185)
local C_LUEUR1, C_LUEUR2, C_GERBE, C_HALO = Color(50, 140, 255), Color(205, 245, 255), Color(0, 0, 0), Color(160, 230, 255)
local C_FRONT, C_DECHARGE, C_FUMEE = Color(165, 225, 255), Color(170, 225, 255), Color(65, 110, 150)
local ANG_LAME, ANG_ROCHER = Angle(0, 0, 90), Angle(0, 0, 0)
local ECHELLE, BMIN, BMAX = Vector(1, 1, 1), Vector(), Vector()

--- Distance (au carre) du point e au segment [a, b].
local function DistSegment2(ex, ey, ez, ax, ay, az, bx, by, bz)
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local l2 = dx * dx + dy * dy + dz * dz
    local q = l2 > 0 and ((ex - ax) * dx + (ey - ay) * dy + (ez - az) * dz) / l2 or 0
    if q < 0 then q = 0 elseif q > 1 then q = 1 end
    local px, py, pz = ax + dx * q - ex, ay + dy * q - ey, az + dz * q - ez
    return px * px + py * py + pz * pz
end
V.DistSegment2 = DistSegment2

-- ── La lame ───────────────────────────────────────────────────────────────

local function Coque(s, t, power)
    local m = s.modele
    if not IsValid(m) then return end
    m:SetPos(P1)
    m:SetAngles(ANG_LAME)
    -- La matrice propre a CE modele, reposee seulement quand la taille change.
    if s.echL ~= LEN or s.echW ~= WID then
        s.echL, s.echW = LEN, WID
        ECHELLE:SetUnpacked(LEN / G.MODELE_LONGUEUR, WID / LARGEUR_MODELE, WID / LARGEUR_MODELE)
        s.matrice:Identity(); s.matrice:Scale(ECHELLE)
        m:EnableMatrix("RenderMultiply", s.matrice)
        BMIN:SetUnpacked(-WID, -2 * WID, -WID); BMAX:SetUnpacked(LEN + WID, 2 * WID, WID)
        m:SetRenderBounds(BMIN, BMAX)
    end
    local blend = render.GetBlend()
    local r, g, b = render.GetColorModulation()
    render.MaterialOverride(COQUE)
    render.SetColorModulation(28 / 255, 120 / 255, 235 / 255)
    render.SetBlend((0.38 + 0.025 * sin(t * 4.6)) * power)
    local ok = pcall(m.DrawModel, m)
    render.MaterialOverride()
    render.SetColorModulation(r, g, b)
    render.SetBlend(blend)
    if not ok then s.modele = nil; m:Remove() end
end

-- La gaine : deux voiles lumineux sur les faces, qui relient les flammes.
local function Gaine(t, force)
    render.SetMaterial(RUBAN)
    for face = -1, 1, 2 do
        render.StartBeam(NPROFIL)
        for i = 1, NPROFIL do
            local st = PROFIL[i]
            local u, w = st[1], st[2] / LARGEUR_MODELE
            Pt(P1, LEN * u, 0, face * WID * 0.15)
            C_GAINE.a = 100 * force * (0.85 + 0.15 * sin(t * 4 - u * 13))
            render.AddBeam(P1, WID * (w * 2.6 + 0.5) * Env55(u) * 0.36, u, C_GAINE)
        end
        render.EndBeam()
    end
end

-- Les flammes de chakra : chacune enracinee dans la lame, qui s'en ecarte.
local function Flammes(t, force)
    local n, pas = BUDGET.flammes, BUDGET.pasFlamme
    render.SetMaterial(FLAMME)
    for i = 1, n do
        local base = 0.065 + Graine(i + 109) * 0.71
        local reach = 0.13 + 0.12 * Graine(i + 141)
        local phase = t * (1.8 + 0.7 * Graine(i + 237)) + i * 1.93
        local vie = 0.62 + 0.38 * sin(phase) ^ 2
        local largeur = WID * (0.48 + 0.24 * Graine(i + 96)) * vie * 0.6
        local violet = i % 3 == 0
        render.StartBeam(pas + 1)
        for j = 0, pas do
            local f = j / pas
            local u = min(0.985, base + f * reach)
            local w = Section(u) / LARGEUR_MODELE
            local a = i * 2.39996 + f * (1.5 + 0.5 * sin(phase)) - t * 0.45
            local lick = sin(pi * f) * (0.7 + 0.3 * sin(phase + f * 5))
            local r = WID * (w * 0.9 + 2.35 * lick) * Env55(u)
            Pt(P1, LEN * u, cos(a) * r, sin(a) * r * 0.8)
            if violet then C_FLAMME.r, C_FLAMME.g = 145 + 65 * f, 60 + 80 * f
            else C_FLAMME.r, C_FLAMME.g = 55 + 90 * f, 140 + 90 * f end
            C_FLAMME.b, C_FLAMME.a = 255, 210 * force
            render.AddBeam(P1, largeur * Pow(sin(pi * f), 0.6), f - t * 0.12, C_FLAMME)
        end
        render.EndBeam()
    end
end

-- Les decharges : grandes branches irregulieres qui cassent le contour.
local function Eclairs(t, force, q)
    local n, pas = BUDGET.eclairs, BUDGET.pasEclair
    local tick = floor(t * 11)
    render.SetMaterial(RUBAN)
    for i = 1, n do
        local first = 0.08 + Graine(i + 700) * 0.42
        local reach = 0.25 + Graine(i + 740) * 0.25
        local angle = i * 2.39996 + t * 0.15
        local ca, sa = cos(angle), sin(angle)
        local alpha = (0.45 + 0.55 * sin(t * 4.3 + i) ^ 2) * force
        for j = 0, pas do
            local f = j / pas
            local u = min(0.98, first + reach * f)
            local w = Section(u) / LARGEUR_MODELE
            local r = WID * (w + (0.9 + 1.6 * sin(pi * f)) + (Bruit(i * 13 + j * 71 + tick * 17) - 0.5) * 1.25) * Env55(u)
            Pt(PTS[j + 1], LEN * u, ca * r, sa * r)
        end
        for passe = 1, 2 do
            if passe == 1 then C_ECLAIR.r, C_ECLAIR.g, C_ECLAIR.b, C_ECLAIR.a = 75, 100, 255, 75 * alpha
            else C_ECLAIR.r, C_ECLAIR.g, C_ECLAIR.b, C_ECLAIR.a = 190, 240, 255, 240 * alpha end
            local base = (passe == 1 and 42 or 8) * (0.4 + 0.6 * q)
            render.StartBeam(pas + 1)
            for j = 0, pas do
                local f = j / pas
                render.AddBeam(PTS[j + 1], base * Pow(sin(pi * f), 0.25), f, C_ECLAIR)
            end
            render.EndBeam()
        end
    end
end

-- Les braises : de courts traits aspires vers la lame.
local function Braises(t, force, q)
    render.SetMaterial(RUBAN)
    for i = 1, BUDGET.braises do
        local f = (t * (0.34 + 0.23 * Graine(i + 453)) + Graine(i + 198)) % 1
        local u = 0.08 + Graine(i + 967) * 0.82
        local w = Section(u) / LARGEUR_MODELE
        local a = i * 2.39996 + f * 2.5 - t * 0.55
        local r = WID * (w * 0.85 + (1 - f) * 3.2) * Env55(u)
        local vs, vu = cos(a), sin(a) * 0.8
        local d = LEN * u + LEN * 0.045 * (1 - f)
        local k = r + 18 + 55 * q
        Pt(P1, d, vs * r, vu * r)
        Pt(P2, d + 15 + 40 * q, vs * k, vu * k)
        C_BRAISE.r, C_BRAISE.g, C_BRAISE.b, C_BRAISE.a = 180, 175 + 65 * f, 255, 210 * force * sin(pi * f)
        render.DrawBeam(P1, P2, 2 + 4 * q, 0, 1, C_BRAISE)
    end
end

-- L'amas de filaments : un faisceau continu de longs brins bleus, cyan et
-- blancs, qui partent de la garde, s'ecartent autour de la section et
-- ondulent jusqu'a des pointes decalees. Lueur et coeur suivent le meme trace.
local function Filaments(t, power, nombre)
    local pas = BUDGET.pasFilament
    render.SetMaterial(RUBAN)
    for i = 1, nombre do
        local phase = i * 2.39996
        local finish = 0.94 + 0.12 * Graine(i + 331)
        local spread = 0.35 + 0.65 * Graine(i + 271)
        local pulse = 0.8 + 0.2 * sin(t * 2.8 + phase) ^ 2
        local variation = 1 - 0.55 * Graine(i + 97)
        for j = 0, pas do
            local f = j / pas
            local u = 0.018 + (finish - 0.018) * f
            local half = Section(u) * ECH
            local taper = Pow(sin(pi * f), 0.45)
            local radius = (half * 1.4 + WID * 0.65) * spread * min(1, f * 8) * taper
            local angle = phase + f * 0.4 + 0.24 * sin(f * 11 - t * 2.1 + phase)
            local wave = 0.24 * sin(f * 11 + phase - t * 2.1)
            Pt(PTS[j + 1], LEN * u, (cos(angle) + wave) * radius, (sin(angle) - wave) * radius * 0.7)
            LARG[j + 1] = taper * variation * pulse
        end
        for passe = 1, 2 do
            local c = passe == 1 and FIL_LUEUR or (i % 6 == 0 and FIL_BLANC or FIL_COEUR)
            local bw = WID * (passe == 1 and 0.12 or 0.023)
            C_FIL.r, C_FIL.g, C_FIL.b = c.r, c.g, c.b
            render.StartBeam(pas + 1)
            for j = 1, pas + 1 do
                local lw = LARG[j]
                C_FIL.a = c.a * power * lw
                render.AddBeam(PTS[j], bw * lw, (j - 1) / pas - t * 0.55, C_FIL)
            end
            render.EndBeam()
        end
    end
end

-- Les deux tranchants et le dos : la silhouette de l'epee dans le volume.
local function Silhouette(t, power)
    render.SetMaterial(RUBAN)
    local we = max(1, WID * 0.035)
    for bord = -1, 1, 2 do
        render.StartBeam(NPROFIL)
        for i = 1, NPROFIL do
            local st = PROFIL[i]
            local u = st[1]
            Pt(P1, LEN * u, bord * st[2] * ECH, 0)
            C_TRANCHANT.a = 215 * power * (0.82 + 0.18 * sin(t * 5.8 - u * 14) ^ 2)
            render.AddBeam(P1, we * Env40(u), u - t * 0.2, C_TRANCHANT)
        end
        render.EndBeam()
    end
    local wd = max(1, WID * 0.012)
    C_DOS.a = 115 * power
    for face = -1, 1, 2 do
        render.StartBeam(NPROFIL)
        for i = 1, NPROFIL do
            local st = PROFIL[i]
            local u = st[1]
            Pt(P1, LEN * u, 0, face * st[3] * ECH)
            render.AddBeam(P1, wd * Env40(u), u - t * 0.5, C_DOS)
        end
        render.EndBeam()
    end
end

-- Courants de la garde vers la pointe, et petites decharges collees a la lame.
local function Courants(t, power)
    local pas = BUDGET.pasCourant
    local wc = max(1, WID * 0.022)
    render.SetMaterial(RUBAN)
    for i = 1, BUDGET.courants do
        local head = (t * (0.66 + 0.2 * Graine(i + 45)) + Graine(i + 71)) % 1
        local face = i % 2 == 0 and 1 or -1
        render.StartBeam(pas + 1)
        for j = 0, pas do
            local f = j / pas
            local u = min(max(0.065 + (head - 0.2 + f * 0.2) * 0.925, 0.065), 0.99)
            local half, thick = Section(u)
            half, thick = half * ECH, thick * ECH
            local taper = sin(pi * f) * Env40(u)
            Pt(P1, LEN * u, half * sin(u * 13 + i * 2.39996 - t * 3.2) * 0.65, face * (thick + WID * 0.025))
            C_COURANT.r, C_COURANT.g, C_COURANT.b, C_COURANT.a = 105 + 115 * f, 205 + 40 * f, 255, 200 * power * taper
            render.AddBeam(P1, wc * taper, f, C_COURANT)
        end
        render.EndBeam()
    end
    local pasA = BUDGET.pasArc
    local tick = floor(t * 16)
    local wa = max(1, WID * 0.011)
    for i = 1, BUDGET.arcs do
        local first = 0.12 + Graine(i + 200) * 0.66
        local alpha = sin(pi * ((t * 2.1 + Graine(i + 31)) % 1)) ^ 4 * power
        local face = i % 2 == 0 and 1 or -1
        C_ARC.a = 165 * alpha
        render.StartBeam(pasA + 1)
        for j = 0, pasA do
            local f = j / pasA
            local u = first + f * 0.15
            local half, thick = Section(u)
            local noise = (Bruit(i * 79 + j * 47 + tick * 13) - 0.5) * 0.26 * sin(pi * f)
            Pt(P1, LEN * u, half * ECH * (sin(i * 2.39) + noise) * 0.72, face * (thick * ECH + WID * 0.035))
            render.AddBeam(P1, wa * sin(pi * f), f, C_ARC)
        end
        render.EndBeam()
    end
end

--- Pose le repere de la lame de l'etat s a l'instant t. Rend la puissance
--- (0 = rien a dessiner) et la croissance.
local function Repere(s, t, now)
    local T = s.T
    local age = s.contact and (now - s.contact) or -1
    local power = Lisse((t - T.lameDebut) / max(T.lamePleine - T.lameDebut, 0.001)) * (1 - Lisse(age / G.DISSOLUTION))
    if power <= 0 then return 0 end
    local p = s.p
    if not IsValid(p) then return 0 end
    local len, wid, q = G.Dimensions(T, t, s.longueur, s.largeur)
    local phi = G.Elevation(T, t, s.longueur)
    local yaw = s.yawVue
    local r = math.rad(yaw)
    local fx, fy = cos(r), sin(r)
    local rp = math.rad(phi)
    local cp, sp = cos(rp), sin(rp)
    AX, AY, AZ = fx * cp, fy * cp, sp
    SX, SY, SZ = fx * sp, fy * sp, -cp
    UX, UY, UZ = fy, -fx, 0
    LEN, WID, ECH = len, wid, wid / LARGEUR_MODELE
    -- La prise suit la main ; sans os lisible, le point de la trajectoire.
    local m = s.os and s.os >= 0 and p:GetBoneMatrix(s.os)
    local pos = m and m:GetTranslation()
    if pos then
        GX, GY, GZ = pos.x, pos.y, pos.z
    else
        local o = p:GetPos()
        GX, GY, GZ = o.x + fx * G.PRISE_AVANT, o.y + fy * G.PRISE_AVANT, o.z + G.PRISE_HAUT
    end
    P1:SetUnpacked(GX, GY, GZ)
    ANG_LAME.p, ANG_LAME.y, ANG_LAME.r = -phi, yaw, 90
    return power, q
end

local function Lame(s, t, now, ex, ey, ez)
    local power, q = Repere(s, t, now)
    if power <= 0 then return false end
    local d2 = DistSegment2(ex, ey, ez, GX, GY, GZ, GX + AX * LEN, GY + AY * LEN, GZ + AZ * LEN)
    if d2 > BUDGET.loin * BUDGET.loin then return false end
    local proche = d2 <= BUDGET.detail * BUDGET.detail
    Coque(s, t, power)
    local force = power * 0.35 * (0.25 + 0.75 * q)
    Gaine(t, force)
    if proche then
        Flammes(t, force)
        Eclairs(t, force, q)
        Braises(t, force, q)
    end
    Filaments(t, power, proche and BUDGET.filaments or BUDGET.filamentsLoin)
    Silhouette(t, power)
    if proche then Courants(t, power) end
    return true
end

-- ── L'aura de charge, autour du lanceur ───────────────────────────────────

local function Anneau(cx, cy, cz, rayon, largeur, col, age, incl)
    local pas = BUDGET.pasAnneau
    render.SetMaterial(RUBAN)
    render.StartBeam(pas + 1)
    for i = 0, pas do
        local a = i / pas * pi * 2
        P1:SetUnpacked(cx + cos(a) * rayon, cy + sin(a) * rayon, cz + (incl and sin(a * 3 + age) * incl or 0))
        render.AddBeam(P1, largeur, i / pas, col)
    end
    render.EndBeam()
end

local function Aura(s, t, ex, ey, ez)
    local T = s.T
    if t >= T.impact then return false end
    local fade = Lisse(t / T.auraPleine) * (1 - Lisse((t - T.auraFonduDebut) / max(T.impact - T.auraFonduDebut, 0.001)))
    if fade <= 0 or not IsValid(s.p) then return false end
    local o = s.p:GetPos()
    local cx, cy, cz = o.x, o.y, o.z + 35
    local dx, dy, dz = cx - ex, cy - ey, cz - ez
    if dx * dx + dy * dy + dz * dz > BUDGET.detail * BUDGET.detail then return false end
    local q = Lisse((t - T.auraQ0) / max(T.auraQ1 - T.auraQ0, 0.001))
    local pas = BUDGET.pasSpirale
    render.SetMaterial(FLAMME)
    for i = 1, BUDGET.spirales do
        local a = i * 2.39996 + t * 0.45
        render.StartBeam(pas + 1)
        for j = 0, pas do
            local u = j / pas
            local rr = (70 + 200 * q) * (1 - u * 0.65)
            local th = a + u * 2 + sin(u * 9 + i) * 0.18
            P1:SetUnpacked(cx + cos(th) * rr, cy + sin(th) * rr, cz - 35 + u * (150 + 400 * q))
            C_SPIRALE.r, C_SPIRALE.g, C_SPIRALE.b, C_SPIRALE.a = 60 + 80 * u, 155 + 80 * u, 255, 105 * fade
            render.AddBeam(P1, (12 + 38 * q) * sin(pi * u), u, C_SPIRALE)
        end
        render.EndBeam()
    end
    render.SetMaterial(RUBAN)
    for i = 1, BUDGET.poussieres do
        local u = (t * (0.2 + 0.16 * Graine(i)) + Graine(i + 88)) % 1
        local a = i * 2.3999 + t * 0.25
        local r = (100 + 420 * q) * Pow(1 - u, 0.8)
        local z = cz - 30 + u * (160 + 500 * q)
        P1:SetUnpacked(cx + cos(a) * r, cy + sin(a) * r, z)
        P2:SetUnpacked(cx + cos(a) * r, cy + sin(a) * r, z + 8 + 35 * q)
        C_POUSSIERE.a = 190 * fade * sin(u * pi)
        render.DrawBeam(P1, P2, 2 + 3 * Graine(i + 1), 0, 1, C_POUSSIERE)
    end
    local og = s.origin
    C_ANNEAU1.a, C_ANNEAU2.a = 160 * fade, 105 * fade
    Anneau(og.x, og.y, og.z + 4, 100 + 250 * q, 18 + 45 * q, C_ANNEAU1, t, nil)
    Anneau(cx, cy, cz - 25, 70 + 155 * q, 10 + 20 * q, C_ANNEAU2, t, 22)
    return true
end

-- ── Le guide au sol (lanceur seulement, pendant la charge) ────────────────

local function Guide(s)
    local n = s.nGuide
    if n < 2 then return end
    local c = s.guideOk and GUIDE_OK or GUIDE_KO
    C_GUIDE.r, C_GUIDE.g, C_GUIDE.b, C_GUIDE.a = c.r, c.g, c.b, c.a
    render.SetMaterial(RUBAN)
    render.StartBeam(n)
    for i = 1, n do
        local v = s.guide[i]
        P1:SetUnpacked(v.x, v.y, v.z + 8)
        render.AddBeam(P1, 9, i / n, C_GUIDE)
    end
    render.EndBeam()
end

-- ── L'impact : la rupture lineaire ────────────────────────────────────────

local GRAVITE_ROCHER = 1650
V.GRAVITE_ROCHER = GRAVITE_ROCHER

local function Sommet(x, y, z, a)
    P1:SetUnpacked(x, y, z)
    mesh.Position(P1); mesh.Color(8, 16, 29, a); mesh.AdvanceVertex()
end

local function Impact(s, age, ex, ey, ez)
    local vie = s.T.duree - s.T.impact
    if age < 0 or age > vie then return false end
    local L, n = s.ligne, s.n
    if n < 2 then return false end
    local a0, an = L[1], L[n]
    local d2 = DistSegment2(ex, ey, ez, a0.x, a0.y, a0.z, an.x, an.y, an.z)
    if d2 > BUDGET.loin * BUDGET.loin then return false end
    local proche = d2 <= BUDGET.detail * BUDGET.detail
    local cx, cy = s.cx, s.cy
    local life = 1 - Lisse((age - 2.1) / max(vie - 2.1, 0.001))
    local burst = (1 - exp(-age * 45)) * exp(-age * 1.4)

    -- La faille sombre sous l'energie, qui suit le terrain.
    local ouvre = 1 - exp(-age * 25)
    render.SetColorMaterial()
    mesh.Begin(MATERIAL_TRIANGLES, (n - 1) * 2)
    for i = 1, n - 1 do
        local a, b = L[i], L[i + 1]
        local wa, wb = (65 + Graine(i + 607) * 95) * ouvre, (65 + Graine(i + 608) * 95) * ouvre
        local al = 205 * life
        Sommet(a.x - cx * wa, a.y - cy * wa, a.z + 1, al)
        Sommet(b.x + cx * wb, b.y + cy * wb, b.z + 1, al)
        Sommet(b.x - cx * wb, b.y - cy * wb, b.z + 1, al)
        Sommet(a.x - cx * wa, a.y - cy * wa, a.z + 1, al)
        Sommet(a.x + cx * wa, a.y + cy * wa, a.z + 1, al)
        Sommet(b.x + cx * wb, b.y + cy * wb, b.z + 1, al)
    end
    mesh.End()

    -- Trois couches de lumiere le long de la ligne ; la plus large couvre la zone.
    render.SetMaterial(RUBAN)
    local large = s.demi * 1.444
    for couche = 1, 3 do
        local w = (couche == 1 and large or couche == 2 and 170 or 32) * (burst + 0.22 * life)
        local c = couche == 1 and C_LUEUR1 or C_LUEUR2
        c.a = (couche == 1 and 190 or 250) * life
        render.StartBeam(n)
        for i = 1, n do
            local v = L[i]
            local o = sin(i * 2.1) * 20
            P1:SetUnpacked(v.x + cx * o, v.y + cy * o, v.z + 3 + couche)
            render.AddBeam(P1, w, (i - 1) / (n - 1), c)
        end
        render.EndBeam()
    end

    -- Larges gerbes qui se rejoignent en un mur, pas une rangee de poteaux.
    local pas = BUDGET.pasGerbe
    for i = 1, n, BUDGET.gerbeTous do
        local o = L[i]
        local h = 3100 * (0.75 + 0.35 * Graine(i + 9)) * burst
        local w = 550 * (0.75 + 0.5 * Graine(i + 18))
        render.SetMaterial(FLAMME)
        for fan = -1, 1 do
            render.StartBeam(pas + 1)
            for j = 0, pas do
                local hh = j / pas
                local off = fan * h * hh * 0.24 + sin(hh * 8 + age * 4 + i) * w * 0.2 * hh
                P1:SetUnpacked(o.x + cx * off, o.y + cy * off, o.z + h * hh)
                C_GERBE.r, C_GERBE.g, C_GERBE.b, C_GERBE.a = 140 + 100 * hh, 220 + 30 * hh, 255, 235 * burst
                render.AddBeam(P1, w * (1.6 + 0.4 * fan) * Pow(sin(pi * hh), 0.6), hh, C_GERBE)
            end
            render.EndBeam()
        end
        render.SetMaterial(HALO)
        P1:SetUnpacked(o.x, o.y, o.z + 90)
        C_HALO.a = 190 * burst
        render.DrawSprite(P1, w * 3.8, w * 2.2, C_HALO)
    end

    if proche then
        -- Deux fronts de pression qui poussent de chaque cote de la faille.
        render.SetMaterial(RUBAN)
        if age < 1.25 then
            local vague = 1 - age / 1.25
            local dist = 100 + 1150 * Lisse(age / 1.1)
            for signe = -1, 1, 2 do
                render.StartBeam(n)
                for i = 1, n do
                    local v = L[i]
                    local u = (i - 1) / (n - 1)
                    local taper = Pow(sin(pi * u), 0.35)
                    P1:SetUnpacked(v.x + cx * signe * dist, v.y + cy * signe * dist, v.z + 18 + 110 * vague)
                    C_FRONT.a = 220 * vague * taper
                    render.AddBeam(P1, 140 * vague * taper, u, C_FRONT)
                end
                render.EndBeam()
            end
        end
        -- Decharges ramifiees entre la faille et les fronts.
        if age < 1.7 then
            local tick = floor(age * 13)
            local pd = BUDGET.pasDecharge
            local k = 1 - age / 1.7
            C_DECHARGE.a = 230 * k
            for i = 1, BUDGET.decharges do
                local v = L[1 + floor(Graine(i + 170) * (n - 1))]
                local signe = i % 2 == 0 and 1 or -1
                render.StartBeam(pd + 1)
                for j = 0, pd do
                    local f = j / pd
                    local jit = ((sin(i * 13 + j * 79 + tick * 17) * 43758.5453) % 1 - 0.5) * 180
                    local lat = signe * (150 + 650 * f)
                    P1:SetUnpacked(v.x + cx * lat + s.fx * jit, v.y + cy * lat + s.fy * jit,
                        v.z + 20 + sin(pi * f) * (120 + 180 * Graine(i)))
                    render.AddBeam(P1, 7 * k, f, C_DECHARGE)
                end
                render.EndBeam()
            end
        end
        -- Poussiere et fumee qui s'etalent de chaque cote.
        render.SetMaterial(FUMEE)
        C_FUMEE.a = 125 * life * min(1, age * 5)
        for i = 1, BUDGET.fumees do
            local v = L[1 + floor(Graine(i + 530) * (n - 1))]
            local signe = i % 2 == 0 and 1 or -1
            local dist = (50 + age * (200 + Graine(i + 58) * 220)) * signe
            local taille = (190 + Graine(i + 51) * 170) * (1 + age * 0.42)
            P1:SetUnpacked(v.x + cx * dist, v.y + cy * dist, v.z + 55 + age * (45 + Graine(i + 92) * 90))
            render.DrawSprite(P1, taille, taille * 0.8, C_FUMEE)
        end
    end

    -- Les blocs projetes : modeles visuels seulement, sans physique ni degats.
    local rochers = s.rochers
    if rochers then
        render.SetBlend(life)
        for i = 1, #rochers do
            local r = rochers[i]
            local m = r.modele
            if IsValid(m) then
                local fa = min(age, r.vol)
                P1:SetUnpacked(r.ox + r.vx * fa, r.oy + r.vy * fa,
                    max(r.sol, r.oz + 80 * r.echelle + r.monte * fa - GRAVITE_ROCHER * fa * fa * 0.5))
                ANG_ROCHER.p, ANG_ROCHER.y, ANG_ROCHER.r = r.ap + r.sp * fa, r.ay + r.sy * fa, r.ar + r.sr * fa
                m:SetPos(P1); m:SetAngles(ANG_ROCHER)
                m:DrawModel()
            end
        end
        render.SetBlend(1)
    end
    return true
end

--- Dessine toutes les Excalibur actives, la sienne d'abord, dans la limite
--- du budget.
function V.Dessiner(actifs, now)
    local eye = EyePos()
    local ex, ey, ez = eye.x, eye.y, eye.z
    local rendus = 0
    local moi = actifs[LocalPlayer()]
    if moi then
        local t = now - moi.start
        if moi.estMoi and not moi.verrou and not moi.corpsFini then Guide(moi) end
        local vu = false
        if not moi.corpsFini then
            if Lame(moi, t, now, ex, ey, ez) then vu = true end
            if Aura(moi, t, ex, ey, ez) then vu = true end
        end
        if moi.contact and Impact(moi, now - moi.contact, ex, ey, ez) then vu = true end
        if vu then rendus = rendus + 1 end
    end
    for _, s in pairs(actifs) do
        if rendus >= BUDGET.rendus then break end
        if s ~= moi then
            local t = now - s.start
            local vu = false
            if not s.corpsFini then
                if Lame(s, t, now, ex, ey, ez) then vu = true end
                if Aura(s, t, ex, ey, ez) then vu = true end
            end
            if s.contact and Impact(s, now - s.contact, ex, ey, ez) then vu = true end
            if vu then rendus = rendus + 1 end
        end
    end
    return rendus
end

-- ── L'ecran ───────────────────────────────────────────────────────────────
-- Flash bleu, saturation, bloom et traits noirs effiles sur les bords, qui
-- laissent la cible visible. La secousse de camera vient du serveur
-- (util.ScreenShake) : aucune vue n'est remplacee ici.
local MODIF = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local TRAITS = {}
for i = 1, BUDGET.traits do
    local a = i * pi * 2 / BUDGET.traits + (Graine(i + 930) - 0.5) * 0.07
    TRAITS[i] = { dx = cos(a), dy = sin(a), longueur = 0.22 + 0.27 * Graine(i + 743),
        largeur = 2 + 8 * Graine(i + 882), alpha = 155 + 90 * Graine(i + 412), phase = i * 2.1,
        poly = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } } }
end
V.DUREE_ECRAN = 2.5

function V.Ecran(actifs, now)
    local age, k
    for _, s in pairs(actifs) do
        local f = s.forceEcran
        if s.contact and f and f > 0 then
            local a = now - s.contact
            if a >= 0 and a <= V.DUREE_ECRAN and (not age or a < age) then age, k = a, f end
        end
    end
    if not age then return false end
    local p = exp(-age * 2) * k
    local flash = exp(-age * 24) * k
    MODIF["$pp_colour_addg"] = 0.018 * p
    MODIF["$pp_colour_addb"] = 0.055 * p
    MODIF["$pp_colour_brightness"] = 0.055 * p + 0.12 * flash
    MODIF["$pp_colour_contrast"] = 1 + 0.7 * p
    MODIF["$pp_colour_colour"] = 1 + 1.5 * p
    DrawColorModify(MODIF)
    DrawBloom(0.55, 0.28 * p + 0.18 * flash, 3, 3, 1, 1, 0.35, 0.75, 1)
    local force = (1 - Lisse(age / 1.35)) * exp(-age * 0.7) * k
    if force <= 0 then return true end
    local w, h = ScrW(), ScrH()
    local cx, cy = w * 0.5, h * 0.46
    cam.Start2D()
    draw.NoTexture()
    for i = 1, BUDGET.traits do
        local tr = TRAITS[i]
        local dx, dy = tr.dx, tr.dy
        local bord = min(w * 0.55 / max(math.abs(dx), 0.001), h * 0.58 / max(math.abs(dy), 0.001))
        local l = bord * tr.longueur * force * (0.88 + 0.12 * sin(age * 38 + tr.phase))
        local lw = tr.largeur * (h / 720) * force
        local x, y = cx + dx * bord, cy + dy * bord
        local poly = tr.poly
        poly[1].x, poly[1].y = x - dy * lw, y + dx * lw
        poly[2].x, poly[2].y = cx + dx * (bord - l), cy + dy * (bord - l)
        poly[3].x, poly[3].y = x + dy * lw, y - dx * lw
        surface.SetDrawColor(0, 0, 0, tr.alpha * force)
        surface.DrawPoly(poly)
    end
    cam.End2D()
    return true
end

