-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_gedo_rp_fx.lua
-- ark_fuinjutsu/cl_gedo_rp_fx.lua (19/12/2026) : la statue du SURGISSEMENT (sort RP), les effets autour d'elle (cl_gedo_rp.lua).
-- Concept v2 (retouches de la supervision du 19/12) : Labo_GMod\gedo_rp_lab\concept\rendus\v2_*.png.
--   · ANNONCE : une VRAIE FENTE court des mains du lanceur sous le groupe jusqu'au point de sortie : lèvres sombres qui s'écartent,
--     poussière qui monte tout du long, lueur violette au fond seulement (un filet), gravier qui saute au ras du sol ; le sol tremble.
--   · SOL : la brique de Suiko (ARK_SUIKO.SOL, cl_sol.lua) ouvre le sol en dalles soulevées ; un disque sombre fait le fond du trou.
--   · POUSSIÈRE gris-brun en bas (percée, mains, traction, onde du cri, retombée) ; bouffées blanches légères SEULEMENT en hauteur, qui
--     tournent lentement pendant la tenue ; rien d'opaque sur les joueurs.
--   · MAINS : poussière chassée vers l'extérieur sous chaque paume quand elles s'abattent.
--   · YEUX : un petit halo lilas sur chaque globe ouvert (lisible à 40 m) ; fermés, rien.
--   · OMBRE : longue, du pied de la statue vers le lanceur, sur les ennemis (la lumière vient de derrière elle).
--   · AURA : volutes violet-noir qui montent des épaules et du cou en s'enroulant ; AIR QUI TREMBLE sur la statue, à moins de 45 m.
--   · ONDE DU CRI : anneaux qui réfractent l'image ; anneau de poussière basse qui file jusqu'aux joueurs.
--   · PRESSION À L'ÉCRAN : à moins de 45 m, légère (désaturation ≤ 30 %, vignette ≤ 0,25) ; AUCUNE en mode combat, sous coups reçus, ni
--     pendant 8 s après un coup donné ou pris.
-- FPS (R.PLEIN = 90 m, R.VUE = 200 m) : poussière, aura, onde seulement en deçà de 90 m (moitié jusqu'à 150 m) ; au-delà la statue, ses
-- yeux et son ombre.
local F = ARK_FUINJUTSU
local R = F.GEDO_RP
local T = R.T
local Fx = R.Fx
local ACT = R.ACT
local L, Lisse, Sortie = R.L, R.Lisse, R.Sortie
local Clamp, sin, cos, max, min, Rand, random = math.Clamp, math.sin, math.cos, math.max, math.min, math.Rand, math.random
local HAUT = Vector(0, 0, 1)

local MAT_FOND = CreateMaterial("ark_gedorp_fond1", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1" })
local MAT_LUEUR = CreateMaterial("ark_gedorp_lueur1", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$additive"] = "1", ["$nocull"] = "1" })
local MAT_AIR = CreateMaterial("ark_gedorp_air1", "Refract", { ["$normalmap"] = "sprites/heatwave", ["$refractamount"] = "0.015",
    ["$nocull"] = "1", ["$bluramount"] = "0", ["$forcerefract"] = "1",
    Proxies = { AnimatedTexture = { animatedtexturevar = "$normalmap", animatedtextureframenumvar = "$bumpframe", animatedtextureframerate = "24" } } })
local MAT_ONDE = CreateMaterial("ark_gedorp_onde1", "Refract", { ["$normalmap"] = "effects/strider_bulge_normal", ["$refractamount"] = "0.08",
    ["$nocull"] = "1", ["$bluramount"] = "0", ["$forcerefract"] = "1" })
local MAT_HALO = Material("sprites/light_glow02_add")
local FUMEES = {}
for i = 1, 9 do FUMEES[i] = "particle/smokesprites_000" .. i end
local ECLATS = { "effects/fleck_cement1", "effects/fleck_cement2" }

-- part de l'effet selon la distance : 1 jusqu'à 90 m, 0,5 jusqu'à 150 m, rien au-delà
local function Part(s) return s.dist < R.PLEIN and 1 or (s.dist < 6000 and 0.5 or 0) end

-- ── la fissure qui court sous le groupe ──────────────────────────────────────────────────────────────────────────────
local trSol = { mask = MASK_SOLID_BRUSHONLY }
local function Ligne(s)
    local a, b = Vector(s.depart), s.site - s.fw * (110 * s.ech)
    local d = b - a
    d.z = 0
    local n = d:Length()
    if n < 64 then return {} end
    d:Normalize()
    local c = Vector(-d.y, d.x, 0)
    local ph1, ph2 = Rand(0, 6), Rand(0, 6)
    local pts = {}
    local pas = 40
    for i = 0, math.floor(n / pas) do
        local x = i * pas
        local p = a + d * x + c * (13 * sin(x / 97 + ph1) + 7 * sin(x / 31 + ph2) + Rand(-3, 3))
        trSol.start = p + HAUT * 120
        trSol.endpos = p - HAUT * 400
        local tr = util.TraceLine(trSol)
        if tr.Hit then pts[#pts + 1] = { tr.HitPos + tr.HitNormal * 1.5, c } end
    end
    return pts
end

local function Quad(a, b, c_, d, ca, cb, cc, cd)
    mesh.Position(a) mesh.Color(ca.r, ca.g, ca.b, ca.a) mesh.AdvanceVertex()
    mesh.Position(b) mesh.Color(cb.r, cb.g, cb.b, cb.a) mesh.AdvanceVertex()
    mesh.Position(c_) mesh.Color(cc.r, cc.g, cc.b, cc.a) mesh.AdvanceVertex()
    mesh.Position(d) mesh.Color(cd.r, cd.g, cd.b, cd.a) mesh.AdvanceVertex()
end
local C_NOIR, C_NOIR0, C_LUEUR = Color(8, 5, 10, 0), Color(8, 5, 10, 0), Color(0, 0, 0, 0)

-- nombre de points de la fente déjà ouverts : elle file des mains du lanceur vers le point de sortie
local function Revele(s, t)
    local pts = s.ligne
    if not pts or #pts < 2 then return 0 end
    return math.floor(Lisse(L(0.15, 2.6, t)) * (#pts - 1)) + 1
end

local function DessinerLigne(s, t)
    local pts = s.ligne
    if not pts or #pts < 2 or t > 5.2 then return end
    local fin = Revele(s, t)
    if fin < 2 then return end
    local a = 1 - L(3.4, 5.2, t)
    C_NOIR.a = 235 * a
    -- la fente : lèvres sombres qui s'écartent (3 puis 14 u de chaque côté), bord adouci ; plus étroite à sa pointe
    local w = 3 + 11 * Sortie(L(0.4, 3.0, t))
    render.SetMaterial(MAT_FOND)
    mesh.Begin(MATERIAL_QUADS, (fin - 1) * 3)
    for i = 1, fin - 1 do
        local p, q = pts[i], pts[i + 1]
        local wp, wq = w * Clamp((fin - i) / 4, 0.25, 1), w * Clamp((fin - i - 1) / 4, 0.25, 1)
        local cp, cq = p[2], q[2]
        Quad(p[1] - cp * (wp * 0.6), p[1] + cp * (wp * 0.6), q[1] + cq * (wq * 0.6), q[1] - cq * (wq * 0.6), C_NOIR, C_NOIR, C_NOIR, C_NOIR)
        Quad(p[1] - cp * wp, p[1] - cp * (wp * 0.6), q[1] - cq * (wq * 0.6), q[1] - cq * wq, C_NOIR0, C_NOIR, C_NOIR, C_NOIR0)
        Quad(p[1] + cp * (wp * 0.6), p[1] + cp * wp, q[1] + cq * wq, q[1] + cq * (wq * 0.6), C_NOIR, C_NOIR0, C_NOIR0, C_NOIR)
    end
    mesh.End()
    -- la lueur violette au fond seulement : un filet de 5 u au milieu
    local lu = (0.7 + 0.3 * sin(CurTime() * 9)) * a
    C_LUEUR.r, C_LUEUR.g, C_LUEUR.b, C_LUEUR.a = 60 * lu, 26 * lu, 105 * lu, 255
    render.SetMaterial(MAT_LUEUR)
    mesh.Begin(MATERIAL_QUADS, fin - 1)
    for i = 1, fin - 1 do
        local p, q = pts[i], pts[i + 1]
        Quad(p[1] - p[2] * 2.5, p[1] + p[2] * 2.5, q[1] + q[2] * 2.5, q[1] - q[2] * 2.5, C_LUEUR, C_LUEUR, C_LUEUR, C_LUEUR)
    end
    mesh.End()
end

-- ── l'ombre longue : du pied de la statue vers le lanceur, posée sur le sol (hauteurs relevées une fois, à l'ouverture) ──────────
local OMBRE_N = 12
local function Ombre(s)
    local e = s.ech
    local o = { pas = 1.5 * R.HAUT * e / OMBRE_N, demi = 150 * e, z = {} }
    for j = 0, OMBRE_N do
        local rang = {}
        for k, dl in ipairs({ -o.demi, 0, o.demi }) do
            local p = s.site + s.fw * (j * o.pas) + s.gauche * dl
            trSol.start = p + HAUT * 300
            trSol.endpos = p - HAUT * 700
            local tr = util.TraceLine(trSol)
            rang[k] = tr.Hit and tr.HitPos.z or (o.z[j - 1] and o.z[j - 1][k]) or s.site.z
        end
        o.z[j] = rang
    end
    return o
end

local function VO(x, y, z, a)
    mesh.Position(Vector(x, y, z + 3)) mesh.Color(6, 5, 9, a) mesh.AdvanceVertex()
end
local function DessinerOmbre(s)
    local o = s.ombre
    if not o then return end
    local h = max(0, R.HAUT - s.enf) * s.ech
    local lc = 1.45 * h                                   -- lumière à 35° derrière la statue
    if lc < 60 then return end
    local d0, lmax = 70 * s.ech, o.pas * OMBRE_N
    local N = 10
    local fw, gc = s.fw, s.gauche
    local prev
    render.SetMaterial(MAT_FOND)
    mesh.Begin(MATERIAL_QUADS, N * 2)
    for i = 0, N do
        local u = i / N
        local d = min(d0 + u * lc, lmax)
        local jf = d / o.pas
        local j = math.floor(jf)
        local f = jf - j
        local r0, r1 = o.z[j], o.z[min(j + 1, OMBRE_N)]
        local w = o.demi * (1 - 0.45 * u)
        local b = s.site + fw * d
        local cur = { b - gc * w, b, b + gc * w, Lerp(f, r0[1], r1[1]), Lerp(f, r0[2], r1[2]), Lerp(f, r0[3], r1[3]),
                      115 * min(u / 0.08, 1) * (1 - u ^ 1.6) }
        if prev then
            VO(prev[1].x, prev[1].y, prev[4], 0) VO(prev[2].x, prev[2].y, prev[5], prev[7])
            VO(cur[2].x, cur[2].y, cur[5], cur[7]) VO(cur[1].x, cur[1].y, cur[4], 0)
            VO(prev[2].x, prev[2].y, prev[5], prev[7]) VO(prev[3].x, prev[3].y, prev[6], 0)
            VO(cur[3].x, cur[3].y, cur[6], 0) VO(cur[2].x, cur[2].y, cur[5], cur[7])
        end
        prev = cur
    end
    mesh.End()
end

-- ── les yeux ouverts : un petit halo lilas sur chaque globe (l'iris non éclairé est dans cl_gedo_rp.lua) ─────────────────────
local C_HALO_OEIL = Color(150, 110, 255, 0)
local function DessinerYeux(s)
    local k = Clamp(s.oc or 0, 0, 1)
    local PP = F.GEDO and F.GEDO.PAUPIERES
    if k < 0.2 or not PP or not IsValid(s.mdl) then return end
    if not s.osYeux then
        s.osYeux = {}
        for _, p in ipairs(PP) do
            local id = p.globe and s.mdl:LookupBone(p.globe)
            if id then s.osYeux[#s.osYeux + 1] = id end
        end
    end
    local e = s.ech
    C_HALO_OEIL.a = 190 * k
    render.SetMaterial(MAT_HALO)
    for _, id in ipairs(s.osYeux) do
        local m = s.mdl:GetBoneMatrix(id)
        if m then render.DrawSprite(m:GetTranslation() + s.fw * (5 * e), 15 * e, 15 * e, C_HALO_OEIL) end
    end
end

-- ── le fond du trou ──────────────────────────────────────────────────────────────────────────────────────────────────
local SEG = 28
local CS, SN = {}, {}
for i = 0, SEG do CS[i], SN[i] = cos(i / SEG * math.pi * 2), sin(i / SEG * math.pi * 2) end
local C_CENTRE = Color(6, 3, 9, 0)
local function DessinerFond(s, t, tf)
    local k = L(T.annonce, T.annonce + 1.2, t) * (1 - L(tf + T.retombee - 1.8, tf + T.retombee, t))
    if k <= 0 then return end
    local r = 230 * s.ech
    local o = s.site + HAUT * 3
    C_CENTRE.a = 235 * k
    render.SetMaterial(MAT_FOND)
    mesh.Begin(MATERIAL_TRIANGLES, SEG)
    for i = 0, SEG - 1 do
        mesh.Position(o) mesh.Color(6, 3, 9, C_CENTRE.a) mesh.AdvanceVertex()
        mesh.Position(o + Vector(CS[i] * r, SN[i] * r, 0)) mesh.Color(6, 3, 9, 0) mesh.AdvanceVertex()
        mesh.Position(o + Vector(CS[i + 1] * r, SN[i + 1] * r, 0)) mesh.Color(6, 3, 9, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- ── l'onde du cri : anneau horizontal qui réfracte, bord à peine visible ──────────────────────────────────────────────
local function Anneau(o, r, l, mat, col)
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, SEG)
    for i = 0, SEG - 1 do
        local a1, a2 = Vector(CS[i], SN[i], 0), Vector(CS[i + 1], SN[i + 1], 0)
        mesh.Position(o + a1 * (r - l)) mesh.TexCoord(0, i / SEG, 0) mesh.Color(col.r, col.g, col.b, 0) mesh.AdvanceVertex()
        mesh.Position(o + a1 * r) mesh.TexCoord(0, i / SEG, 1) mesh.Color(col.r, col.g, col.b, col.a) mesh.AdvanceVertex()
        mesh.Position(o + a2 * r) mesh.TexCoord(0, (i + 1) / SEG, 1) mesh.Color(col.r, col.g, col.b, col.a) mesh.AdvanceVertex()
        mesh.Position(o + a2 * (r - l)) mesh.TexCoord(0, (i + 1) / SEG, 0) mesh.Color(col.r, col.g, col.b, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end
local C_BORD = Color(120, 110, 140, 0)
local C_BLANC = Color(255, 255, 255, 255)
local function DessinerOnde(s, t)
    local u = (t - T.cri) / 1.4
    if u <= 0 or u >= 1 or s.dist > R.PLEIN then return end
    local e = s.ech
    for _, h in ipairs({ 30, 180 }) do
        local r = (120 + 1050 * Sortie(u)) * e
        local o = s.site + HAUT * (h * e)
        render.UpdateRefractTexture()
        MAT_ONDE:SetFloat("$refractamount", 0.09 * (1 - u) ^ 1.5)
        Anneau(o, r, 70 * e, MAT_ONDE, C_BLANC)
        C_BORD.a = 40 * (1 - u)
        Anneau(o, r, 14 * e, MAT_LUEUR, C_BORD)
    end
end

-- ── particules ───────────────────────────────────────────────────────────────────────────────────────────────────────
-- Opacité en cloche, pas un fondu linéaire dès la naissance : le moteur mène l'alpha de Start à End sur la vie, donc une
-- boule de nuage qui naît à 200 n'est déjà plus qu'à 100 à mi-vie. Ici : pleine en 8 % de sa vie, tenue, puis s'efface
-- sur la dernière moitié. Une fonction par pic (une particule ne porte pas de champ Lua), relue 20 fois par seconde.
local VIES = {}
local function Vie(pic)
    pic = math.floor(pic / 10) * 10
    local f = VIES[pic]
    if f then return f end
    f = function(q)
        local u = Clamp(q:GetLifeTime() / q:GetDieTime(), 0, 1)
        local a = pic * min(u / 0.08, 1) * min((1 - u) / 0.5, 1)
        q:SetStartAlpha(a)
        q:SetEndAlpha(a)
        q:SetNextThink(CurTime() + 0.05)
    end
    VIES[pic] = f
    return f
end

local function Nuage(s, pos, vel, t0, t1, vie, gris, alpha)
    local p = s.em and s.em:Add(FUMEES[random(#FUMEES)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(0)
    p:SetEndAlpha(0)
    p:SetThinkFunction(Vie(alpha or 200))
    p:SetNextThink(CurTime())
    p:SetStartSize(t0)
    p:SetEndSize(t1)
    p:SetRoll(Rand(0, 360))
    p:SetRollDelta(Rand(-0.15, 0.15))
    p:SetColor(gris, gris, gris + 3)
    p:SetAirResistance(35)
    p:SetGravity(HAUT * 10)
    p:SetLighting(true)
    p:SetCollide(false)
end
local function Eclat(s, pos, vel, taille)
    local p = s.em and s.em:Add(ECLATS[random(2)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(Rand(1.6, 2.6))
    p:SetStartAlpha(255)
    p:SetEndAlpha(255)
    p:SetStartSize(taille)
    p:SetEndSize(taille)
    p:SetRoll(Rand(0, 360))
    p:SetRollDelta(Rand(-4, 4))
    p:SetColor(90, 80, 72)
    p:SetGravity(Vector(0, 0, -700))
    p:SetCollide(true)
    p:SetBounce(0.25)
    p:SetLighting(true)
end
local function Poussiere(s, pos, vel, t0, t1, vie, alpha, frein)       -- terre et poussière gris-brun (éclairée), au ras du sol
    local p = s.em and s.em:Add(FUMEES[random(#FUMEES)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(0)
    p:SetEndAlpha(0)
    p:SetThinkFunction(Vie(alpha or 170))
    p:SetNextThink(CurTime())
    p:SetStartSize(t0)
    p:SetEndSize(t1)
    p:SetRoll(Rand(0, 360))
    p:SetRollDelta(Rand(-0.2, 0.2))
    -- non éclairée : née au ras du sol, la particule prend la lumière DANS le sol et sort noire (banc du 19/12) ; on la
    -- teinte une fois par la lumière du lieu, prise à 3 m au-dessus du site
    if not s.lumSol then
        local c = render.GetLightColor(s.site + HAUT * 120)
        s.lumSol = Clamp(max(c.x, c.y, c.z) ^ 0.4545, 0.3, 1)
    end
    local g, k = random(-6, 6), s.lumSol
    p:SetColor((168 + g) * k, (152 + g) * k, (132 + g) * k)      -- terre sèche au jour (banc g2 : 122/108/92 faisait un mur sombre)
    p:SetAirResistance(frein or 40)
    p:SetGravity(HAUT * 4)
    p:SetLighting(false)
    p:SetCollide(false)
end
local function Fumee(s, pos, vel, t0, t1, vie, alpha, frange)         -- fumée d'aura violet-noir (non éclairée) ; frange : bord violet
    local p = s.em and s.em:Add(FUMEES[random(#FUMEES)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(0)
    p:SetEndAlpha(0)
    p:SetThinkFunction(Vie(alpha))
    p:SetNextThink(CurTime())
    p:SetStartSize(t0)
    p:SetEndSize(t1)
    p:SetRoll(Rand(0, 360))
    p:SetRollDelta(Rand(-0.9, 0.9))
    if frange then p:SetColor(70, 28, 115) else p:SetColor(20, 7, 32) end
    p:SetAirResistance(20)
    p:SetGravity(HAUT * 25)
    p:SetCollide(false)
end

-- un point sur la couronne du trou (rayon en part de R = 185 * échelle), à la hauteur z (unités du modèle)
local function Couronne(s, r0, r1, z0, z1, a0, a1)
    local a = Rand(a0 or 0, a1 or math.pi * 2)
    local r = Rand(r0, r1) * 185 * s.ech
    local d = s.fw * cos(a) + s.gauche * sin(a)
    return s.site + d * r + HAUT * (Rand(z0, z1) * s.ech), d
end

local function Prise(s, sg)
    local e = s.ech
    return s.site + s.fw * (R.PRISE.fw * e) + s.gauche * (R.PRISE.gc * sg * e) + HAUT * (30 * e)
end

local function Secouer(s, force, duree, portee, freq)
    util.ScreenShake(s.site, force, freq or 10, duree, portee or 3600)
end

-- ── blocs de roche lancés par la percée : rochers du jeu de base (HL2), côté client, sans physique ni collision ; montent,
-- retombent à l'endroit du sol sous leur point de chute, soulèvent un peu de poussière et s'effacent en 1,2 s ─────────────
local ROCS = { "models/props_wasteland/rockgranite03a.mdl", "models/props_wasteland/rockgranite03b.mdl",
    "models/props_wasteland/rockgranite03c.mdl", "models/props_wasteland/rockgranite02a.mdl",
    "models/props_wasteland/rockgranite02b.mdl", "models/props_wasteland/rockgranite02c.mdl" }
for _, m in ipairs(ROCS) do util.PrecacheModel(m) end
Fx.ROCS = ROCS
local G_ROC = 640
local C_ROC = Color(118, 102, 90, 255)
local trRoc = { mask = MASK_SOLID_BRUSHONLY }
-- les blocs sont créés UN PAR IMAGE pendant l'annonce (cachés), pas tous à la percée (banc g9 du 19/12 : 9 créations d'un coup
-- = 66 ms d'arrêt au moment où la statue perce)
local N_ROCS = 9
local function PreparerRocs(s)
    s.rocsPrets = s.rocsPrets or {}
    if s.rocsLances or #s.rocsPrets >= math.floor(N_ROCS * Part(s)) then return end
    local chemin = ROCS[#s.rocsPrets % #ROCS + 1]
    local m = ClientsideModel(chemin, RENDERGROUP_TRANSLUCENT)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m:SetPos(s.site)
    m:SetRenderMode(RENDERMODE_TRANSCOLOR)
    m:SetColor(C_ROC)
    m:DrawShadow(false)
    m.arkChemin = chemin
    s.rocsPrets[#s.rocsPrets + 1] = m
    timer.Simple(60, function() if IsValid(m) and m:GetNoDraw() then m:Remove() end end)   -- filet de sûreté
end
local function LancerRocs(s, n)
    s.rocs = s.rocs or {}
    s.rocsLances = true
    local e = s.ech
    for i = 1, n do
        local m = s.rocsPrets and s.rocsPrets[i]
        if not IsValid(m) then m = ClientsideModel(ROCS[random(#ROCS)], RENDERGROUP_TRANSLUCENT) end
        local chemin = IsValid(m) and (m.arkChemin or m:GetModel()) or ""
        if IsValid(m) then
            m:SetNoDraw(false)
            local p, d = Couronne(s, 0.15, 0.55, 0, 10)
            m:SetPos(p)
            m:SetAngles(AngleRand())
            m:SetModelScale((string.find(chemin, "02", 1, true) and Rand(0.55, 0.85) or Rand(1.0, 1.5)) * e / 2.6, 0)
            m:SetRenderMode(RENDERMODE_TRANSCOLOR)
            m:SetColor(C_ROC)
            m:DrawShadow(false)
            s.rocs[#s.rocs + 1] = { m = m, v = d * (Rand(70, 240) * e / 2.6) + HAUT * Rand(480, 760), w = AngleRand() * 0.8, a = 255 }
            timer.Simple(6, function() if IsValid(m) then m:Remove() end end)        -- filet de sûreté
        end
    end
    for i = n + 1, #(s.rocsPrets or {}) do                 -- préparés en trop (moitié au-delà de 90 m) : retirés tout de suite
        if IsValid(s.rocsPrets[i]) then s.rocsPrets[i]:Remove() end
    end
    s.rocsPrets = nil
end
local function BougerRocs(s, dt)
    local liste = s.rocs
    if not liste or dt <= 0 then return end
    for i = #liste, 1, -1 do
        local r = liste[i]
        local m = r.m
        if not IsValid(m) then
            table.remove(liste, i)
        elseif r.pose then
            r.a = r.a - 255 * dt / 1.2
            if r.a <= 0 then m:Remove() table.remove(liste, i)
            else C_ROC.a = r.a m:SetColor(C_ROC) C_ROC.a = 255 end
        else
            local p = m:GetPos() + r.v * dt
            r.v.z = r.v.z - G_ROC * dt
            if r.v.z < 0 and not r.sol then                   -- au sommet : le sol sous le point de chute, cherché une fois
                local h = max(p.z - s.site.z, 1)
                local tc = math.sqrt(2 * h / G_ROC)
                local x = p + Vector(r.v.x, r.v.y, 0) * tc
                trRoc.start = Vector(x.x, x.y, p.z)
                trRoc.endpos = Vector(x.x, x.y, s.site.z - 600)
                local tr = util.TraceLine(trRoc)
                r.sol = tr.Hit and tr.HitPos.z or s.site.z
            end
            if r.sol and p.z <= r.sol then
                p.z = r.sol
                r.pose = true
                Poussiere(s, p, VectorRand() * 40 + HAUT * 30, 40 * s.ech / 2.6, 150 * s.ech / 2.6, Rand(1.5, 2.2), 90)
            end
            m:SetPos(p)
            m:SetAngles(m:GetAngles() + r.w * dt)
        end
    end
end
local function RetirerRocs(s)
    for _, r in ipairs(s.rocs or {}) do if IsValid(r.m) then r.m:Remove() end end
    for _, m in ipairs(s.rocsPrets or {}) do if IsValid(m) then m:Remove() end end
    s.rocs, s.rocsPrets = nil, nil
end

-- ── événements ───────────────────────────────────────────────────────────────────────────────────────────────────────
function Fx.Evenement(s, nom)
    local q = Part(s)
    local e = s.ech
    if nom == "percee" then
        Secouer(s, 9, 1.4, 4000, 12)
        for _ = 1, math.floor(22 * q) do
            local p, d = Couronne(s, 0.5, 1.0, 8, 40)
            Poussiere(s, p, d * Rand(120, 260) + HAUT * Rand(40, 120), Rand(160, 230) * e / 2.6, Rand(460, 620) * e / 2.6, Rand(5, 7), 115)
        end
        for _ = 1, math.floor(30 * q) do
            local p, d = Couronne(s, 0.1, 0.6, 5, 30)
            Eclat(s, p, d * Rand(60, 260) + HAUT * Rand(350, 750), Rand(7, 15) * e / 2.6)
        end
        LancerRocs(s, math.floor(N_ROCS * q))
    elseif nom == "jaillit" then
        Secouer(s, 5, 0.8, 3200, 10)
    elseif nom == "agrippe" then
        for _, sg in ipairs({ 1, -1 }) do
            local function Coup()
                if not ACT[s.id] then return end
                Secouer(s, 7, 0.9, 3600, 9)
                local p = Prise(s, sg)
                local dir = p - s.site                       -- chassée vers l'extérieur, sous la paume
                dir.z = 0
                dir:Normalize()
                local cote = Vector(-dir.y, dir.x, 0)
                for _ = 1, math.floor(6 * q) do              -- les mains restent lisibles : poussière légère, chassée vers l'extérieur
                    Poussiere(s, p + VectorRand() * 25 * e + HAUT * (6 * e), dir * Rand(160, 340) + cote * Rand(-140, 140) + HAUT * Rand(10, 40),
                        90 * e / 2.6, Rand(300, 420) * e / 2.6, Rand(3.2, 4.6), 110, 55)
                end
                for _ = 1, math.floor(10 * q) do Eclat(s, p, dir * Rand(60, 200) + VectorRand() * 90 + HAUT * Rand(150, 300), Rand(5, 10) * e / 2.6) end
            end
            if sg == 1 then Coup() else timer.Simple(0.3, Coup) end
        end
    elseif nom == "yeux" then
        Secouer(s, 4, 0.6, 4000, 14)
    elseif nom == "cri" then
        Secouer(s, 12, 2.2, 4800, 12)
        for _ = 1, math.floor(34 * q) do                      -- onde de pression : poussière basse qui file jusqu'aux joueurs
            local p, d = Couronne(s, 0.55, 0.8, 2, 14, -1.4, 1.4)
            Poussiere(s, p, d * Rand(750, 1000) + HAUT * Rand(5, 25), Rand(110, 160) * e / 2.6, Rand(420, 560) * e / 2.6, Rand(2.6, 3.4), 150, 22)
        end
    elseif nom == "souffle" then
        if s.dist < 2000 then Secouer(s, 0.7, 1.2, 2000, 5) end
        local m = s.mdl
        local id = IsValid(m) and m:LookupBone("face02")
        local tete = id and m:GetBonePosition(id)
        if tete and q > 0 then
            for _ = 1, 2 do
                Nuage(s, tete + s.fw * (70 * e), s.fw * Rand(90, 140) - HAUT * 20, 90 * e / 2.6, 300 * e / 2.6, Rand(2.6, 3.4), random(232, 246), 70)
            end
        end
    elseif nom == "retombee" then
        Secouer(s, 5, 2.2, 3600, 8)
    end
end

-- ── chaque image : émissions continues, tremblements ─────────────────────────────────────────────────────────────────
local function Debit(s, cle, par_s, fn)
    local acc = (s.acc[cle] or 0) + FrameTime() * par_s
    while acc >= 1 do acc = acc - 1 fn() end
    s.acc[cle] = acc
end

function Fx.Image(s, t, tf)
    local q = Part(s)
    local e = s.ech
    BougerRocs(s, FrameTime())
    if t < T.annonce and not s.rocsLances then PreparerRocs(s) end
    -- le sol gronde de plus en plus pendant l'annonce, puis à chaque traction
    if t < T.annonce then
        local k = math.floor(t / 0.5)
        if k ~= s.trem then s.trem = k Secouer(s, 0.8 + 2.4 * (t / T.annonce), 0.7, 2600, 6) end
    elseif t > T.agrippe and t < T.hisse then
        local k = math.floor((t - T.agrippe) / 0.7)
        if k ~= s.trem then s.trem = k Secouer(s, 2.6, 0.8, 3000, 7) end
    end
    if q <= 0 then return end
    local nf = (t < 3.4) and Revele(s, t) or 0
    if nf > 1 then                                                             -- la fente : poussière tout du long, gravier au ras du sol
        local pts = s.ligne
        Debit(s, "fente", 10 * q, function()
            local pt = pts[random(nf)]
            Poussiere(s, pt[1] + HAUT * 4, HAUT * Rand(25, 60) + pt[2] * Rand(-30, 30), 30, Rand(90, 150), Rand(1.8, 2.6), 110, 60)
        end)
        Debit(s, "gravier", 14 * q, function()
            local pt = pts[random(nf)]
            Eclat(s, pt[1] + HAUT * 2, HAUT * Rand(110, 200) + VectorRand() * 40, Rand(2, 4))
        end)
    end
    if t > T.agrippe and t < T.hisse then                                     -- terre qui fume et pierres qui tombent pendant la traction
        Debit(s, "hisse", 3 * q, function()
            local p, d = Couronne(s, 0.35, 0.9, 5, 40)
            Poussiere(s, p, d * Rand(30, 90) + HAUT * Rand(40, 110), Rand(150, 220) * e / 2.6, Rand(420, 560) * e / 2.6, Rand(5, 7), 110)
        end)
        Debit(s, "pierres", 6 * q, function()
            local p = s.site + VectorRand() * 120 * e + HAUT * Rand(150, 300) * e
            Eclat(s, p, VectorRand() * 60, Rand(6, 13) * e / 2.6)
        end)
    end
    if t > T.cri_fin and t < tf then                                          -- tenue : bouffées blanches légères, en hauteur, qui tournent
        Debit(s, "tenue", 1.2 * q, function()
            local p, d = Couronne(s, 0.55, 1.0, 170, 330)
            local tg = Vector(-d.y, d.x, 0)
            Nuage(s, p, tg * Rand(30, 55) + HAUT * Rand(4, 12), Rand(150, 210) * e / 2.6, Rand(420, 540) * e / 2.6, Rand(7, 9), random(232, 248), 50)
        end)
    end
    if t > T.debout and t < tf + 1 and s.dist < R.PLEIN then                  -- aura violet-noir qui monte du buste et de la tête
        local m = s.mdl
        if not s.osAura then
            s.osAura = {}
            for _, nom in ipairs({ "l clavicle", "r clavicle", "neck" }) do
                local id = m:LookupBone(nom)
                if id then s.osAura[#s.osAura + 1] = id end
            end
        end
        -- volutes sur un ANNEAU tout autour des épaules et du dos (centre : clavicules et cou), à l'écart de la tête : fines en
        -- naissant, elles ne s'élargissent qu'au-dessus d'elle (supervision du 19/12 : de côté, un panache cachait la tête et les
        -- yeux) ; elles tournent autour du corps en montant et s'écartent un peu ; une sur trois fait la frange violette
        Debit(s, "aura", #s.osAura > 0 and 9 or 0, function()
            local c, n = Vector(0, 0, 0), 0
            for _, id in ipairs(s.osAura) do
                local mo = m:GetBoneMatrix(id)
                if mo then c:Add(mo:GetTranslation()) n = n + 1 end
            end
            if n == 0 then return end
            c:Mul(1 / n)
            local a = Rand(0, math.pi * 2)
            local r1 = s.gauche * cos(a) + s.fw * sin(a)
            local tg = s.fw * cos(a) - s.gauche * sin(a)
            local fr = random(3) == 1
            Fumee(s, c + r1 * (Rand(80, 100) * e) - HAUT * (15 * e), HAUT * Rand(95, 130) + r1 * Rand(25, 45) + tg * Rand(25, 40),
                Rand(70, 100) * e / 2.6 * (fr and 1.2 or 1), Rand(480, 620) * e / 2.6 * (fr and 1.2 or 1), Rand(2.4, 3.2), fr and 70 or 150, fr)
        end)
    end
    if t > tf and t < tf + 3.5 then                                           -- retombée : les nuages la couvrent
        Debit(s, "couvre", 10 * q, function()
            local p, d = Couronne(s, 0.15, 0.8, 10, 360 * (1 - L(tf, tf + T.retombee, t)) + 20)
            Poussiere(s, p, d * Rand(20, 60) + HAUT * Rand(-10, 30), Rand(220, 300) * e / 2.6, Rand(560, 720) * e / 2.6, Rand(5, 6.5), 130)
        end)
    end
end

-- ── ouverture et fermeture ───────────────────────────────────────────────────────────────────────────────────────────
-- la brique sol de Suiko se charge peut-être après ce fichier : lue au moment de servir
local function Brique() return ARK_SUIKO and ARK_SUIKO.SOL end
-- la forme « grande » se taille par morceaux, une image après l'autre (jamais d'à-coup au premier lancer)
local essais = 0
hook.Add("Think", "ArkGedoRP_Sol", function()
    local SOL = Brique()
    if not (SOL and SOL.Preparer) then
        essais = essais + 1
        if essais > 3000 then hook.Remove("Think", "ArkGedoRP_Sol") end
        return
    end
    if SOL.Preparer("grande") then hook.Remove("Think", "ArkGedoRP_Sol") end
end)

function Fx.Ouvrir(s)
    local SOL = Brique()
    s.acc = {}
    s.em = ParticleEmitter(s.site, false)
    s.ligne = (CurTime() - s.t0 < 4) and Ligne(s) or nil
    s.ombre = Ombre(s)
    -- le sol se referme 1,5 s après le début de la retombée : la statue a déjà rentré le plus gros (R.Profondeur en u³)
    if SOL and SOL.Ouvrir then
        local tf = s.fin - s.t0
        s.sol = SOL.Ouvrir({ pos = s.site, rayon = 185 * s.ech, forme = "grande", debut = s.t0, secousse = 0, teinte = { 100, 60, 160 },
            temps = { annonce = T.annonce, montee = 1.6, tenue = max(0, tf + 1.5 - T.annonce - 1.6), retombee = 4.5 } })
    end
end

function Fx.Retombee(s)
    local SOL = Brique()
    if s.sol and SOL and SOL.Regler then SOL.Regler(s.sol, s.fin + 1.5) end
end

function Fx.Fermer(s)
    local SOL = Brique()
    if s.em then s.em:Finish() s.em = nil end
    RetirerRocs(s)
    if s.sol and SOL and SOL.Fermer then SOL.Fermer(s.sol) end
end

-- ── dessin des effets (après les objets opaques : la statue est déjà là) ──────────────────────────────────────────────
hook.Add("PostDrawTranslucentRenderables", "ArkGedoRP", function(profondeur, ciel, ciel3d)
    if profondeur or ciel or ciel3d or next(ACT) == nil then return end
    local now = CurTime()
    for _, s in pairs(ACT) do
        if s.t and s.dist < R.VUE then
            local t, tf = s.t, s.tf
            if s.enf then DessinerOmbre(s) end
            DessinerLigne(s, t)
            DessinerFond(s, t, tf)
            DessinerOnde(s, t)
            DessinerYeux(s)
            -- halo très doux derrière la tête et air qui tremble autour du corps
            local k = L(T.debout, T.debout + 1.5, t) * (1 - L(tf, tf + 2.5, t))
            if k > 0 and s.dist < R.PLEIN and IsValid(s.mdl) then
                local e = s.ech
                local id = s.mdl:LookupBone("face02")
                local tete = id and s.mdl:GetBonePosition(id)
                if tete then
                    render.SetMaterial(MAT_HALO)
                    render.DrawSprite(tete - s.fw * (90 * e) + HAUT * (20 * e), 760 * e, 760 * e, Color(80, 40, 130, 22 * k))
                    if s.dist < 1800 then                          -- l'air tremble : à moins de 45 m, sur la statue seulement
                        render.UpdateRefractTexture()
                        MAT_AIR:SetFloat("$refractamount", 0.016 * k * (0.8 + 0.2 * sin(now * 1.7)))
                        render.SetMaterial(MAT_AIR)
                        render.DrawSprite(s.site + HAUT * (230 * e), 420 * e, 520 * e, C_BLANC)
                    end
                end
            end
        end
    end
end)

-- ── la pression à l'écran ────────────────────────────────────────────────────────────────────────────────────────────
local function Presence(t, tf)
    local k
    if t < T.annonce then k = 0.35 * L(0, T.annonce, t)
    elseif t < T.debout then k = 0.35 + 0.45 * L(T.annonce, T.debout, t)
    elseif t < T.cri_fin then k = 0.8 + 0.2 * (1 - L(T.cri + 0.6, T.cri_fin, t)) * L(T.bam - 0.2, T.bam, t)
    else k = 0.75 end
    return k * (1 - L(tf, tf + T.retombee, t))
end
R.Presence = Presence

local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
-- préchauffage (appelé une fois par session, dans une texture hors écran, par cl_gedo_rp.lua) : chaque effet dessiné une fois
-- DE LA MÊME FAÇON qu'au sort (maillages à couleur de sommet, réfraction après copie de l'image, vraies particules éclairées
-- et non éclairées), pour que textures et combinaisons de shaders soient prêtes au premier lancement vu. Un simple sprite par
-- matériau ne suffisait pas (banc g5 du 19/12 : 14 ms encore au premier dessin des effets).
function Fx.Prechauffer()
    local o = Vector(0, 0, 260)
    local dy, dz = Vector(0, 20, 0), Vector(0, 0, 20)
    for _, m in ipairs({ MAT_FOND, MAT_LUEUR }) do
        render.SetMaterial(m)
        mesh.Begin(MATERIAL_QUADS, 1)
        Quad(o, o + dy, o + dy + dz, o + dz, C_BLANC, C_BLANC, C_BLANC, C_BLANC)
        mesh.End()
        mesh.Begin(MATERIAL_TRIANGLES, 1)
        mesh.Position(o) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.Position(o + dy) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.Position(o + dz) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.End()
    end
    render.UpdateRefractTexture()
    Anneau(o, 30, 10, MAT_ONDE, C_BLANC)
    render.SetMaterial(MAT_AIR)
    render.DrawSprite(o, 40, 40, C_BLANC)
    render.SetMaterial(MAT_HALO)
    render.DrawSprite(o, 40, 40, C_BLANC)
    local em = ParticleEmitter(o, false)
    if not em then return end
    em:SetNoDraw(true)
    local liste = {}
    for _, c in ipairs(FUMEES) do liste[#liste + 1] = c end
    for _, c in ipairs(ECLATS) do liste[#liste + 1] = c end
    for _, c in ipairs(liste) do
        for _, eclaire in ipairs({ false, true }) do
            local p = em:Add(c, o)
            if p then
                p:SetDieTime(0.5) p:SetStartAlpha(255) p:SetEndAlpha(0) p:SetStartSize(20) p:SetEndSize(20)
                p:SetColor(255, 255, 255) p:SetLighting(eclaire)
            end
        end
    end
    em:Draw()
    em:Finish()
end

local DEG = { u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"), l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r") }
-- en combat, rien à l'écran : mode combat, coups reçus (Ark_InCombat), ou un coup donné ou pris il y a moins de 8 s
local COUP = 0
gameevent.Listen("player_hurt")
hook.Add("player_hurt", "ArkGedoRP", function(d)
    local lp = LocalPlayer()
    if not IsValid(lp) or not d then return end
    local moi = lp:UserID()
    if d.userid == moi or d.attacker == moi then COUP = CurTime() + 8 end
end)
local function EnCombat()
    local lp = LocalPlayer()
    if not IsValid(lp) then return true end
    return CurTime() < COUP or lp:GetNWBool("InCombatMode", false) or lp:GetNWBool("Ark_InCombat", false)
end
hook.Add("RenderScreenspaceEffects", "ArkGedoRP", function()
    if next(ACT) == nil or EnCombat() then return end
    local K = 0
    for _, s in pairs(ACT) do
        if s.t and s.dist < R.PRESSION then
            local prox = 1 - Lisse((s.dist - R.PRESSION / 3) / (R.PRESSION * 2 / 3))
            K = max(K, Presence(s.t, s.tf) * prox)
        end
    end
    if K < 0.01 then return end
    CM["$pp_colour_brightness"] = -0.05 * K
    CM["$pp_colour_contrast"] = 1 + 0.08 * K
    CM["$pp_colour_colour"] = 1 - 0.30 * K               -- désaturation : 30 % au plus
    CM["$pp_colour_addr"] = 0.004 * K
    CM["$pp_colour_addb"] = 0.012 * K
    DrawColorModify(CM)
    local w, h = ScrW(), ScrH()
    local a = 64 * K                                     -- vignette : 0,25 au plus
    cam.Start2D()
    surface.SetDrawColor(10, 4, 16, a)
    surface.SetMaterial(DEG.u) surface.DrawTexturedRect(0, 0, w, h * 0.22)
    surface.SetMaterial(DEG.d) surface.DrawTexturedRect(0, h * 0.78, w, h * 0.22)
    surface.SetMaterial(DEG.l) surface.DrawTexturedRect(0, 0, w * 0.16, h)
    surface.SetMaterial(DEG.r) surface.DrawTexturedRect(w * 0.84, 0, w * 0.16, h)
    cam.End2D()
end)

