-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_jugement_sable.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- JUGEMENT DE SABLE, rendu. Voir autorun/sub_jugement_sable.lua pour le deroule.
-- Toutes les formes sont des maillages fixes construits une fois, par tranches ; chaque image ne fait que les placer par des
-- matrices. Du simple sable, beige et mat : sa matiere est a elle, jamais l'or du Sakin. Rien ne depend du code du Sakin, qui
-- change ; seuls ses fichiers son (article Workshop 9) sont joues. Le sable coule par deux textures qui defilent a des vitesses differentes.
local J = ARK_JUGEMENT
local CurTime, IsValid, SysTime = CurTime, IsValid, SysTime
local sin, cos, min, max, sqrt, floor, abs = math.sin, math.cos, math.min, math.max, math.sqrt, math.floor, math.abs
local clamp, Rand = math.Clamp, math.Rand
local TAU = math.pi * 2
local REF = 600                 -- rayon de zone pour lequel les formes sont taillees (u)
local SOUS = 215                -- le milieu de l'anneau de sable est a cette distance SOUS les pieds du lanceur : il le domine, en entier (u)
local MER = J.HAUTEUR - SOUS    -- hauteur de l'anneau a ciel ouvert, celle des formes
local N_COL = 13                 -- coulees
local T_POINTE = 0.75           -- les pointes percent la mer ce temps avant l'impact (s)
local T_CHUTE = 0.28            -- puis s'abattent (s)
local LOIN2, MOYEN2, PRES2 = 4500 ^ 2, 2900 ^ 2, 1500 ^ 2

local function Doux(x)
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    return x * x * (3 - 2 * x)
end
local function Vite(x)
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    x = 1 - x
    return 1 - x * x * x
end

-- ══ LE RELIEF DU SOL ════════════════════════════════════════════════════════════════════════════════════════════════
-- Le terrain est releve une fois (angles x rayons), puis un maillage de NA_NI anneaux l'epouse et s'etale avec le sable.
local NA_NI, NA_NJ, NA_SA, NA_SR, NA_H = 14, 45, 28, 8, 5       -- anneaux, angles ; releve : angles, rayons ; epaisseur (u)
local TR_RES = {}
local TR = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = TR_RES }
local function Sol(x, y, z)
    TR.start:SetUnpacked(x, y, z + 60)
    TR.endpos:SetUnpacked(x, y, z - 300)
    util.TraceLine(TR)
    if TR_RES.Hit and not TR_RES.StartSolid then return TR_RES.HitPos.z end
    return z
end
-- Au bord d'un a-pic, la couche passait droit du haut au bas : l'arete du rocher la percait. Le haut est prolonge jusqu'au
-- releve suivant, sans depasser la hauteur du centre ; puis, dans les seules cases raides, on mesure ce qui depasse encore.
local function Aretes(n)
    local sol, haut, plus = n.sol, {}, {}
    local raide, lim = 1.5 * n.rmax / NA_SR, n.z + 60
    for ia = 0, NA_SA - 1 do
        for ir = 1, NA_SR do
            local z, m = sol[ia * NA_SR + ir], nil
            for da = -1, 1 do
                for dr = -2, da == 0 and -1 or 0 do
                    local q = ir + dr
                    local v = q <= 0 and n.z or sol[(ia + da) % NA_SA * NA_SR + q]
                    if v <= lim and v - z > raide and v > (m or -math.huge) then m = v end
                end
            end
            haut[ia * NA_SR + ir] = m
        end
    end
    for k, v in pairs(haut) do sol[k] = v end
    for ia = 0, NA_SA - 1 do
        local ib = (ia + 1) % NA_SA
        for ir = 1, NA_SR - 1 do
            local k1, k3 = ia * NA_SR + ir, ib * NA_SR + ir
            local z1, z2, z3, z4 = sol[k1], sol[k1 + 1], sol[k3], sol[k3 + 1]
            local h = max(z1, z2, z3, z4)
            if h - min(z1, z2, z3, z4) > raide * 0.5 then
                local manque = 0
                for q = 0, 8 do
                    local wa, wr = 0.2 + 0.3 * (q % 3), 0.2 + 0.3 * floor(q / 3)
                    local a, d = (ia + wa) / NA_SA * TAU, n.rmax * (ir + wr) / NA_SR
                    local z = Sol(n.x + cos(a) * d, n.y + sin(a) * d, h)
                    local za, zb = z1 + (z2 - z1) * wr, z3 + (z4 - z3) * wr
                    if TR_RES.Hit and not TR_RES.StartSolid and z <= lim then manque = max(manque, z - (za + (zb - za) * wa)) end
                end
                if manque > 4 then
                    manque = min(manque, 160)
                    for _, k in ipairs({ k1, k1 + 1, k3, k3 + 1 }) do plus[k] = max(plus[k] or 0, manque) end
                end
            end
        end
    end
    for k, v in pairs(plus) do sol[k] = sol[k] + v end
end
local LIBRES = {}       -- grilles rendues, reprises au lancer suivant : 630 vecteurs de moins a creer
local function Relever(pos, rmax)
    local g = table.remove(LIBRES)
    if not g then
        g = { P = {}, U = {}, V = {}, L = {}, ni = NA_NI, nj = NA_NJ }
        for k = 1, NA_NI * NA_NJ do g.P[k], g.U[k], g.V[k], g.L[k] = Vector(), 0, 0, 255 end
    end
    local n = { x = pos.x, y = pos.y, z = pos.z, rmax = rmax, r = 0, a = 0, sol = {}, L = g.L, g = g, ph = Rand(0, TAU) }
    for ia = 0, NA_SA - 1 do
        local a, z = ia / NA_SA * TAU, pos.z
        for ir = 1, NA_SR do
            local d = rmax * ir / NA_SR
            z = Sol(pos.x + cos(a) * d, pos.y + sin(a) * d, z)
            n.sol[ia * NA_SR + ir] = z
        end
    end
    Aretes(n)
    return n
end
local function Rendre(n)
    for _, m in pairs(n.garde or {}) do m:Destroy() end
    n.garde = nil
    if #LIBRES < 8 then LIBRES[#LIBRES + 1] = n.g end
end
-- Hauteur relevee entre quatre points : `fa` en angles, `fr` en rayons.
local function Entre(n, fa, fr)
    fa = fa % NA_SA
    if fa >= NA_SA then fa = 0 end              -- un angle a peine negatif rend le tour complet
    local i0, k0, sol = floor(fa), min(NA_SR - 1, floor(fr)), n.sol
    local i1, wa, wr = (i0 + 1) % NA_SA, fa - i0, fr - k0
    local a0 = k0 == 0 and n.z or sol[i0 * NA_SR + k0]
    local b0 = k0 == 0 and n.z or sol[i1 * NA_SR + k0]
    local za = a0 + (sol[i0 * NA_SR + k0 + 1] - a0) * wr
    return za + (b0 + (sol[i1 * NA_SR + k0 + 1] - b0) * wr - za) * wa
end
local function SolZ(n, x, y)
    local dx, dy = x - n.x, y - n.y
    return Entre(n, math.atan2(dy, dx) / TAU * NA_SA, min(sqrt(dx * dx + dy * dy) / n.rmax * NA_SR, NA_SR - 0.001))
end
local PX, PY, PZ = {}, {}, {}
--- Etale la nappe jusqu'au rayon `r`, 40 fois par seconde au plus ; `a` : 1 posee, 0 effacee. Au rayon final elle est figee
--- (n.fixe) : son dessin tient alors dans un maillage garde, voir Nappe.
local function Etaler(n, r, a, fini)
    n.a = a
    r = min(r, n.rmax)
    if n.fixe or a <= 0.01 or r < 4 then return end
    local t = CurTime()
    if not fini and (abs(r - n.r) < 3 or t < (n.quand or 0)) then return end
    n.r, n.quand, n.fixe = r, t + 0.025, fini
    local P, U, V, L = n.g.P, n.g.U, n.g.V, n.L
    for j = 0, NA_NJ - 1 do
        local th = TAU * (j % (NA_NJ - 1)) / (NA_NJ - 1)
        local ct, st = cos(th), sin(th)
        -- bord irregulier : la nappe avance par langues
        local rj = r * (0.86 + 0.09 * sin(3 * th + n.ph) + 0.05 * sin(7 * th - n.ph * 2))
        for i = 0, NA_NI - 1 do
            local f = i / (NA_NI - 1)
            local rr = rj * f
            local x, y, k = n.x + ct * rr, n.y + st * rr, i * NA_NJ + j + 1
            -- epaisse au centre, ridee par le vent, elle plonge sous le sol au bord
            local ride = sin(x * 0.052 + y * 0.021 + 1.6 * sin(y * 0.017 + n.ph)) + 0.5 * sin(y * 0.071 - x * 0.03)
            local z = Entre(n, th / TAU * NA_SA, rr / n.rmax * NA_SR) + (NA_H + 1.9 * ride) * (1 - f * f * f) + 1.5
            PX[k], PY[k], PZ[k] = x, y, z
            P[k]:SetUnpacked(x, y, z)
            U[k], V[k] = x / 190, y / 190
        end
    end
    -- ombre douce du relief, calculee ici une fois et gardee
    for i = 0, NA_NI - 1 do
        local ia, ib = min(i + 1, NA_NI - 1) * NA_NJ, max(i - 1, 0) * NA_NJ
        for j = 0, NA_NJ - 1 do
            local ja, jb = (j + 1) % (NA_NJ - 1), (j - 1) % (NA_NJ - 1)
            local p, q, s, t = ia + j + 1, ib + j + 1, i * NA_NJ + ja + 1, i * NA_NJ + jb + 1
            local ax, ay, az = PX[p] - PX[q], PY[p] - PY[q], PZ[p] - PZ[q]
            local cx, cy, cz = PX[s] - PX[t], PY[s] - PY[t], PZ[s] - PZ[t]
            local nx, ny, nz = ay * cz - az * cy, az * cx - ax * cz, ax * cy - ay * cx
            local l = sqrt(nx * nx + ny * ny + nz * nz)
            if l < 1e-4 then nx, ny, nz, l = 0, 0, 1, 1 end
            if nz < 0 then l = -l end
            L[i * NA_NJ + j + 1] = 255 * clamp(0.9 + 0.75 * (nx * -0.45 + ny * -0.6) / l + 0.1 * (nz / l - 1), 0.62, 1)
        end
    end
end

-- ══ SONS ET MODE FPS ════════════════════════════════════════════════════════════════════════════════════════════════
-- nom = { niveau (dB), portee (u), volume }. Passe la portee, rien n'est joue ; le volume baisse sur le dernier tiers.
local SONS = {
    pyramide_gronde = { 88, 4500, 1 }, sablier_vague = { 84, 3000, 1 }, pyramide_blocs = { 86, 4000, 0.9 },
    cercueil_leve = { 78, 2300, 0.8 }, pyramide_chute = { 86, 4000, 0.9 }, pyramide_pose = { 88, 4500, 1 },
    cercueil_eclat = { 88, 4000, 1 }, cercueil_serre = { 82, 2800, 1 }, pyramide_avalanche = { 90, 5000, 1 },
    combo_tombeau = { 90, 4500, 1 }, phalange_pas_1 = { 72, 1700, 0.6 },
}
local function Son(nom, x, y, z, haut, vol)
    local s, pos, now = SONS[nom], Vector(x, y, z), CurTime()
    local d = pos:Distance(EyePos())
    if d > s[2] or s.quand and now >= s.quand and now - s.quand < 0.06 then return end      -- jamais deux fois au meme instant
    s.quand = now
    sound.Play("slayn/arkaia/arkaia_sakin/" .. nom .. ".wav", pos, s[1], (haut or 100) + Rand(-3, 3), s[3] * (vol or 1) * clamp((1 - d / s[2]) * 3, 0, 1))
end
--- Vrai si le joueur a choisi un mode FPS : pas de particules, moins de passes.
local allege = false
local function LireMode()
    local c = ARK_FPS and ARK_FPS.Choix and ARK_FPS.Choix()
    allege = c == "boost" or c == "ultra"
end
hook.Add("InitPostEntity", "Ark_JugementModeFps", LireMode)
hook.Add("ARK_FPS_Change", "Ark_JugementModeFps", LireMode)
timer.Simple(1, LireMode)

-- ══ LES FORMES ══════════════════════════════════════════════════════════════════════════════════════════════════════
-- Le beige du sable selon le ton (0 creux, 1 crete), pose aux sommets : aucune texture a attendre.
local TEINTES = {}
do
    local K = { { 0, 62, 50, 37 }, { 0.3, 112, 93, 70 }, { 0.5, 160, 138, 107 }, { 0.7, 201, 180, 146 }, { 1, 228, 211, 180 } }
    for i = 0, 32 do
        local t = i / 32
        for k = 1, #K - 1 do
            local a, b = K[k], K[k + 1]
            if t <= b[1] then
                local f = (t - a[1]) / (b[1] - a[1])
                TEINTES[i] = Color(a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f)
                break
            end
        end
    end
end
local graine = 11
local function R(a, b)
    graine = (graine * 16807) % 2147483647
    return a + (b - a) * (graine / 2147483647)
end
-- Une forme : des sommets { x, y, z, u, v, ao } et des triangles. `ao` : 0 au creux, 1 sur la crete. L'eclairage de chaque
-- sommet choisit sa place dans la texture `coulee` (paliers au bord dechire) : le defilement de la texture fait couler le sable.
local VERTS, TRIS_F, CX, CY, CZ
local FIN = 1           -- finesse : 1 = forme complete, moins = ebauche de meme silhouette
local function Maille(n, mini) return max(mini, floor(n * FIN + 0.5)) end
local TEXU, TEXV = 150, 260     -- une repetition des textures, en travers et le long du flux (u)
local function Sommet3(x, y, z, u, v, ao)
    VERTS[#VERTS + 1] = { x, y, z, u, v, ao }
    return #VERTS
end
--- Relie une grille de sommets G[i][j], i de 0 a ni, j de 0 a nj.
local function Grille(G, ni, nj, envers)
    for i = 0, ni - 1 do
        J.Souffler()
        for j = 0, nj - 1 do
            local a, b, c, d = G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1]
            if envers then b, d = d, b end
            TRIS_F[#TRIS_F + 1] = { a, b, c }
            TRIS_F[#TRIS_F + 1] = { a, c, d }
        end
    end
end

--- Un banc de sable : une masse epaisse a bosses et a cretes, plus lourde dessous. Demi-longueur L, demi-largeur l.
local function Banc(L, l, dessus, dessous, nb, sub, ox, oy, cap)
    sub = Maille(sub, 4)
    ox, oy = ox or 0, oy or 0
    local cc, sc = cos(cap or 0), sin(cap or 0)
    -- des bosses reparties sur la sphere ; la plus haute l'emporte : les plis entre elles sont francs
    local B = {}
    for k = 1, nb do
        local z = 1 - 2 * (k - 0.5) / nb
        local a, r = k * 2.39996 + R(-0.25, 0.25), sqrt(1 - z * z)
        B[k] = { cos(a) * r, sin(a) * r, z, R(0.66, 1.08), R(1.25, 2.3) }
    end
    local function Point(x, y, z)
        local d = sqrt(x * x + y * y + z * z)
        x, y, z = x / d, y / d, z / d
        local h = 0
        for k = 1, nb do
            local b = B[k]
            local c = x * b[1] + y * b[2] + z * b[3]
            local ecart = sqrt(max(0, 2 - 2 * c)) * b[5]
            if ecart < 1 then h = max(h, b[4] * (1 - ecart ^ 1.5)) end
        end
        local rr = 0.6 + 0.42 * h
        local px, py = x * rr * L, y * rr * l
        return Sommet3(ox + cc * px - sc * py, oy + sc * px + cc * py, z * rr * (z > 0 and dessus or dessous) * (0.8 + 0.4 * h), px / TEXU, py / TEXV + 0.4 * px / TEXV, h)
    end
    -- sphere a six faces : une grille par face, les coins se rejoignent
    for f = 1, 6 do
        local G = {}
        for i = 0, sub do
            G[i] = {}
            for j = 0, sub do
                local a, b = math.tan((i / sub - 0.5) * 1.5708), math.tan((j / sub - 0.5) * 1.5708)
                if f == 1 then G[i][j] = Point(1, a, b) elseif f == 2 then G[i][j] = Point(-1, a, b)
                elseif f == 3 then G[i][j] = Point(a, 1, b) elseif f == 4 then G[i][j] = Point(a, -1, b)
                elseif f == 5 then G[i][j] = Point(a, b, 1) else G[i][j] = Point(a, b, -1) end
            end
        end
        Grille(G, sub, sub, f == 2 or f == 3 or f == 6)
    end
end

--- L'anneau : un cyclone de sable, ouvert en son milieu. Le lanceur se tient dans l'oeil, visible d'en bas comme d'en haut, et
--- voit le combat sous lui. Un tore epais a gros rouleaux couches dans le sens du tourbillon. Rc : rayon moyen ; W : demi-largeur.
local function Cyclone(Rc, W, dessus, dessous, ni, nj, nb)
    ni, nj = Maille(ni, 44), Maille(nj, 10)
    local B, ph = {}, R(0, TAU)
    for k = 1, nb do      -- les rouleaux, repartis sur toute la peau : angle, tour de section, force, taille
        B[k] = { (k * 0.6180339) % 1 * TAU, (k - 0.5) / nb * TAU, R(0.5, 1), R(0.7, 1.3) }
    end
    local G = {}
    for i = 0, ni do
        G[i] = {}
        J.Souffler()
        local a = i % ni / ni * TAU
        local bras = 0.92 + 0.26 * abs(sin(a * 2.5 + ph)) ^ 1.6
        for j = 0, nj do
            local s = j % nj / nj * TAU
            local cs, ss = cos(s), sin(s)
            local h = 0
            for k = 1, nb do
                local b = B[k]
                local db = (s - b[2] + math.pi) % TAU - math.pi
                local da = (a - b[1] - 0.22 * db + math.pi) % TAU - math.pi        -- couches en vis
                local x, y = da * Rc / 150, db * (W + dessous) * 0.5 / 105
                local e = sqrt(x * x + y * y) / b[4]
                if e < 1 then h = max(h, b[3] * sqrt(1 - e * e)) end
            end
            local g = 0.6 + 0.5 * h
            local d = Rc + W * cs * g * (cs > 0 and bras or 1)
            local z = (ss > 0 and dessus or dessous) * ss * g
            local aa = a + 0.5 * (d / Rc - 1)
            G[i][j] = Sommet3(cos(aa) * d, sin(aa) * d, z, i / ni * 24, i / ni * 9 + 0.35 * sin(s), h)
        end
    end
    Grille(G, ni, nj)
end

--- Une coulee : un tube tordu a plusieurs cordes. `rayon(t)` et t de 0 (bas) a 1 (haut).
local function Coulee(haut, ni, nj, cordes, tours, rayon, relief, dents)
    ni, nj = Maille(ni, 12), Maille(nj, 7)
    local P, ph, F = {}, R(0, TAU), {}
    for c = 0, cordes - 1 do F[c] = R(0.7, 1.15) end       -- d'abord les cordes : les memes sur l'ebauche
    for i = 0, ni - 1 do P[i] = R(-1, 1) end
    local G = {}
    for i = 0, ni do
        G[i] = {}
        local a = i / ni * TAU
        for j = 0, nj do
            local t = j / nj
            local q = (a / TAU * cordes + t * tours * cordes + ph) % cordes
            local c = floor(q)
            local crete = 1 - abs(2 * (q - c) - 1) ^ 1.7
            local r = rayon(t) * (1 - relief + relief * crete * F[c]) * (1 + 0.2 * (1 - t) ^ 9 * (0.5 * P[i % ni] + sin(a * 3 + ph) + 0.6 * sin(a * 7 + 2 * ph)))
            local z = haut * t
            if j == 0 then z = z + dents * P[i % ni] end
            -- la texture part d'une hauteur differente sur chaque face et chaque coulee : aucune bande a la meme hauteur partout
            -- l'axe ondule un peu : la coulee n'est pas un tuyau
            local ox, oy = 9 * sin(t * 5 + ph), 9 * cos(t * 4 + ph)
            G[i][j] = Sommet3(ox + cos(a) * r, oy + sin(a) * r, z, i / ni, z * 0.42 / TEXV + ph / TAU + 0.12 * sin(a * 2 + ph), crete)
        end
    end
    Grille(G, ni, nj)
end

-- { nom, contour (u), flux, fabrique } ; flux : ROULE (lent), TOMBE, MONTE. Le flux LAMBEAUX prend la texture `filets`.
local ROULE, TOMBE, MONTE = 1, 2, 3
local FABRIQUE = {
    -- hauteur 1 : etiree du sol aux pieds du lanceur
    { "trombe", 0, MONTE, function()
        Coulee(J.HAUTEUR, 40, 20, 5, 0.9, function(t) return (24 + 62 * (1 - t) ^ 2.2) * min(1, (1 - t) / 0.08 + 0.02) ^ 0.5 end, 0.36, 0)
    end },
    { "socle", 1.8, ROULE, function() Banc(74, 68, 13, 30, 24, 11) end },
}
FABRIQUE[#FABRIQUE + 1] = { "mer1", 2, ROULE, function() Cyclone(660, 370, 95, 130, 150, 28, 150) end }
FABRIQUE[#FABRIQUE + 1] = { "mer2", 2, ROULE, function() Cyclone(610, 240, 60, 95, 120, 20, 95) end }
-- le pilier du milieu : une lance pendant la chute, effilee aux deux bouts
FABRIQUE[#FABRIQUE + 1] = { "pieu", 0, TOMBE, function()
    Coulee(MER + 10, 24, 14, 5, 0.6, function(t) return 52 * t ^ 0.55 * (1 - t ^ 4) + 3 end, 0.24, 0)
end }
for v = 1, 3 do
    -- une coulee qui tombe de la mer : large en haut, serree, puis evasee au sol ; hauteur MER
    FABRIQUE[#FABRIQUE + 1] = { "coulee" .. v, 0, TOMBE, function()
        Coulee(MER + 10, 28, 16, 3 + v % 2, R(0.2, 0.35), function(t) return 36 + 52 * (1 - t) ^ 3.2 + 34 * t ^ 5 end, 0.2, 0)
    end }
    -- la meme (memes cordes), detachee de la mer : son sommet s'effile au lieu de finir en vase
    FABRIQUE[#FABRIQUE + 1] = { "finie" .. v, 0, TOMBE, function()
        Coulee(MER + 10, 28, 16, 3 + v % 2, R(0.2, 0.35), function(t) return (36 + 52 * (1 - t) ^ 3.2) * (1 - t ^ 6) + 0.5 end, 0.2, 0)
    end, "coulee" .. v }
    -- la meme en chemin : effilee vers le bas
    FABRIQUE[#FABRIQUE + 1] = { "goutte" .. v, 0, TOMBE, function()
        Coulee(MER + 10, 24, 14, 3 + v % 2, R(0.2, 0.35), function(t) return 38 * t ^ 0.6 + 32 * t ^ 5 end, 0.22, 0)
    end }
end
-- les lambeaux autour des coulees et des jets : sans contour, bord franc de la texture
local SANS_CONTOUR = { voile = true, voileh = true, voileg = true }
local function Voile(haut, ni, nj, r, tours, repet)
    local G = {}
    for i = 0, ni do
        G[i] = {}
        for j = 0, nj do
            local t = j / nj
            local a = i / ni * TAU + t * tours
            local q = r(t) * (1 + 0.1 * sin(a * 3 + t * 7))
            G[i][j] = Sommet3(cos(a) * q, sin(a) * q, haut * t, i / ni * repet, haut * t / 760 + i / ni, 1)   -- en vis : pas de bande a plat
        end
    end
    Grille(G, ni, nj)
end
FABRIQUE[#FABRIQUE + 1] = { "voile", 0, TOMBE, function()
    for q = 0, 1 do Voile(MER + 10, 14, 8, function(t) return 38 + 8 * q + (56 + 14 * q) * (1 - t) ^ 3 - 16 * t ^ 4 end, 0.5 - 0.3 * q, 1) end
end }
FABRIQUE[#FABRIQUE + 1] = { "voileg", 0, TOMBE, function()
    for q = 0, 1 do Voile(MER + 10, 14, 8, function(t) return 6 + (34 + 8 * q) * t ^ 0.6 - 18 * t ^ 4 end, 0.5 - 0.3 * q, 1) end
end }
FABRIQUE[#FABRIQUE + 1] = { "voileh", 0, MONTE, function()
    for q = 0, 1 do Voile(J.HAUTEUR, 22, 16, function(t) return 28 + 9 * q + (68 + 20 * q) * (1 - t) ^ 1.9 end, 3.4 + q, 1) end
end }
-- FORMES se remplit forme par forme : d'abord les ebauches (quelques millisecondes en tout), puis les formes completes qui les
-- remplacent. Un joueur qui vient d'entrer voit donc toujours le nuage et les colonnes.
J.ebauches = false
local FORMES, pret, co, limite = {}, false, nil, 0
function J.Souffler()
    if co and coroutine.running() == co and SysTime() > limite then
        local v, f, g = VERTS, TRIS_F, graine
        coroutine.yield()
        VERTS, TRIS_F, graine = v, f, g
    end
end
local PAQUET = 6000             -- sommets par envoi, multiple de 3
local function Envoyer(t)
    J.Souffler()
    local m = Mesh()
    m:BuildFromTriangles(t)
    return m
end
local LX, LY, LZ = -0.45, -0.5, 0.74
local function Graine(nom)          -- la meme pour l'ebauche et la forme complete
    local g = 7
    for i = 1, #nom do g = (g * 31 + nom:byte(i)) % 2147483647 end
    return g
end
local function Fabriquer(f)
        VERTS, TRIS_F, graine = {}, {}, Graine(f[5] or f[1])
        f[4]()
        local S, T = VERTS, TRIS_F
        -- normale de chaque coin : les sommets au meme endroit partagent la leur (coutures, faces de la sphere)
        local coins, N = {}, {}
        for i, s in ipairs(S) do
            if i % 200 == 0 then J.Souffler() end
            local c = floor(s[1] * 2 + 0.5) .. ":" .. floor(s[2] * 2 + 0.5) .. ":" .. floor(s[3] * 2 + 0.5)
            local n = coins[c]
            if not n then n = { 0, 0, 0 } coins[c] = n end
            N[i] = n
        end
        for i, t in ipairs(T) do
            if i % 200 == 0 then J.Souffler() end
            local a, b, c = S[t[1]], S[t[2]], S[t[3]]
            local ux, uy, uz, vx, vy, vz = b[1] - a[1], b[2] - a[2], b[3] - a[3], c[1] - a[1], c[2] - a[2], c[3] - a[3]
            local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
            for k = 1, 3 do local n = N[t[k]] n[1], n[2], n[3] = n[1] + nx, n[2] + ny, n[3] + nz end
        end
        for _, n in pairs(coins) do
            local d = max(1e-3, sqrt(n[1] * n[1] + n[2] * n[2] + n[3] * n[3]))
            n[1], n[2], n[3] = n[1] / d, n[2] / d, n[3] / d
        end
        local r = { flux = f[3], voile = SANS_CONTOUR[f[1]], sable = {}, trait = {}, contour = {}, n = #T }
        for a = 1, #T, PAQUET / 3 do
            local o, g, c = {}, {}, {}
            for i = a, min(#T, a + PAQUET / 3 - 1) do
                if i % 100 == 0 then J.Souffler() end
                local t = T[i]
                for _, q in ipairs({ t[1], t[3], t[2] }) do       -- sens horaire vu de dehors
                    local s, n, k = S[q], N[q], #o + 1
                    local p = Vector(s[1], s[2], s[3])
                    if r.voile then
                        o[k] = { pos = p, u = s[4], v = s[5] }
                    else
                        local clair = n[1] * LX + n[2] * LY + n[3] * LZ
                        local ton = r.flux == ROULE and 0.62 + (clair < 0 and 0.13 or 0.22) * clair + 0.4 * (s[6] - 0.62) or 0.62 + 0.24 * clair + 0.46 * (s[6] - 0.5)
                        if r.flux == ROULE then
                            o[k] = { pos = p, u = clamp(ton, 0.05, 0.95), v = s[5] + s[4] * 0.21 }
                        else          -- sable qui tombe : filets et vagues peints, l'ombre est portee par le sommet
                            local l = clamp(255 * (0.36 + 0.92 * ton), 120, 255)
                            o[k] = { pos = p, u = s[4], v = s[5], color = Color(l, l * (0.965 + 0.035 * l / 255), l * (0.92 + 0.08 * l / 255)) }
                        end
                        g[k] = { pos = p, u = s[4], v = s[5] }
                        local e = f[2]
                        c[k] = { pos = Vector(s[1] + n[1] * e, s[2] + n[2] * e, s[3] + n[3] * e), u = 0, v = 0 }
                    end
                end
            end
            r.sable[#r.sable + 1] = Envoyer(o)
            if r.flux == ROULE then r.trait[#r.trait + 1] = Envoyer(g) end
            if f[2] > 0 then r.contour[#r.contour + 1] = Envoyer(c) end
        end
        local avant = FORMES[f[1]]
        FORMES[f[1]] = r
        if avant then
            for _, cle in ipairs({ "sable", "trait", "contour" }) do for _, m in ipairs(avant[cle]) do m:Destroy() end end
        end
end
local ESSENTIEL = { trombe = true, mer1 = true, goutte1 = true, coulee1 = true }
local SECOURS = { goutte2 = "goutte1", goutte3 = "goutte1", coulee2 = "coulee1", coulee3 = "coulee1", finie1 = "coulee1", finie2 = "coulee1", finie3 = "coulee1", mer2 = "mer1", pieu = "goutte1" }
local function Construire()
    FIN = 0.4
    -- la trombe, la nappe, une goutte et une coulee d'abord : de quoi tout montrer ; les variantes ensuite
    for tour = 1, 2 do
        for _, f in ipairs(FABRIQUE) do
            if not SANS_CONTOUR[f[1]] and (ESSENTIEL[f[1]] or false) == (tour == 1) then Fabriquer(f) end
        end
    end
    J.ebauches = true
    FIN = 1
    for _, f in ipairs(FABRIQUE) do Fabriquer(f) end
    VERTS, TRIS_F = nil, nil
end
local function Tranche(budget)
    if pret then return true end
    limite = SysTime() + budget
    co = co or coroutine.create(Construire)
    local ok, err = coroutine.resume(co)
    if not ok then
        ErrorNoHalt("[ArkJugement] formes : " .. tostring(err) .. "\n")
        pret = true
    elseif coroutine.status(co) == "dead" then
        pret = true
    end
    return pret
end
local function Preparer(budget)
    if pret then return end
    hook.Add("Think", "ArkJugement_Formes", function()
        -- ebauches pendant un lancer : jusqu'a un tiers de l'image, pour etre la avant le nuage ; le reste ensuite, doucement
        if Tranche(J.ebauches and min(budget, 0.003) or budget < 0.003 and budget or clamp(FrameTime() * 0.33, budget, 0.014)) then hook.Remove("Think", "ArkJugement_Formes") end
    end)
end
-- D'avance, sans a-coup, des qu'un porteur de la technique est sur le serveur.
timer.Create("ArkJugement_Formes", 1, 0, function()
    if not GetGlobalBool("ArkJugementFormes", false) then return end
    timer.Remove("ArkJugement_Formes")
    Preparer(0.0015)
end)
function J.Formes() return pret and FORMES or nil end
function J.FormesEnCours() return FORMES end

-- ══ LES LANCERS EN COURS ════════════════════════════════════════════════════════════════════════════════════════════
local VUS = {}                  -- lancers affiches
local matPlein = CreateMaterial("ArkJugementPlein1", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})
local matContour = CreateMaterial("ArkJugementContour1", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$color"] = "[0.17 0.13 0.09]" })
-- Les traces qui ne bougent plus : un maillage garde, dont seule l'opacite change.
local matTrace = CreateMaterial("ArkJugementTrace1", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1", ["$alpha"] = "1",
})
-- Textures propres a la technique (article Workshop) ; pas encore recues : le sable reste uni, sans nappe ni fissures.
local function Tex(nom, shader, params, suite)
    params["$basetexture"] = "slayn/arkaia/arkaia_jugement_sable/arkaia_jugement_" .. nom
    local m = CreateMaterial("ArkJugement_" .. nom .. "_" .. (suite or 0), shader, params)
    local t = m:GetTexture("$basetexture")
    if t and not t:IsError() then return m end
end
local function Fondu() return { ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1", ["$alpha"] = "1" } end
-- un materiau par flux : { sable, grain (la mer seule), lambeaux }, et la vitesse de chaque couche (repetitions par seconde ; + : vers le bas)
local FLUX = {}
for i, d in ipairs({ { 0.05, 0.08, 0 }, { 1.5, 0, 1.9 }, { -1.1, 0, -1.5 } }) do
    local coulee = Tex(i == ROULE and "coulee" or "chute", "UnlitGeneric", i == ROULE and {} or { ["$vertexcolor"] = "1" }, i)
    FLUX[i] = {
        d = d,
        propre = coulee ~= nil,
        sable = coulee or CreateMaterial("ArkJugementUni1", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$color"] = "[0.72 0.62 0.47]" }),
        trait = i == ROULE and Tex("poudre", "Modulate", { ["$mod2x"] = "1" }, i) or nil,
        voile = Tex("filets", "UnlitGeneric", { ["$alphatest"] = "1", ["$alphatestreference"] = "0.5", ["$nocull"] = "1" }, i),
    }
end
local mTex, vTex = Matrix(), Vector()
local function Defiler(m, vitesse, now)
    if not m then return end
    vTex:SetUnpacked(0, (now * vitesse) % 1, 0)
    mTex:Identity() mTex:Translate(vTex)
    m:SetMatrix("$basetexturetransform", mTex)
end
local matSol = Tex("sol", "UnlitGeneric", Fondu())
local matFissures = Tex("fissures", "UnlitGeneric", Fondu())
local matVolute = Tex("volute", "UnlitGeneric", Fondu())
local matJet = Tex("jet", "UnlitGeneric", Fondu())
local matGrain = Tex("grain", "UnlitGeneric", Fondu()) or matPlein
-- La nuit, une matiere non eclairee sort delavee, presque blanche : le sable s'assombrit avec l'heure, sans changer de famille.
-- Les anneaux au sol (matPlein) restent clairs : ils previennent.
local SABLES, noirceur, nuitVue = {}, 0, 0
for _, m in pairs({ a = matSol, b = matFissures, c = matVolute, d = matJet, e = matGrain ~= matPlein and matGrain or nil }) do SABLES[#SABLES + 1] = m end
for i = 1, #FLUX do
    if FLUX[i].propre then SABLES[#SABLES + 1] = FLUX[i].sable end
    SABLES[#SABLES + 1] = FLUX[i].voile
end
local vNuit = Vector()
local function Nuit()
    local t = RealTime()
    if t < nuitVue then return end
    nuitVue = t + 0.25
    local N = ARK_JOUR_NUIT
    local h = N and N.Heure and GetGlobalBool("ark_cycle_ok", false) and N.Heure() or 12
    -- nuit pleine de 20 h 30 a 5 h, jour plein de 7 h a 18 h 30 (comme le Sakin)
    local n = h >= 12 and clamp((h - 18.5) / 2, 0, 1) or clamp((7 - h) / 2, 0, 1)
    if abs(n - noirceur) < 0.01 then return end
    noirceur = n
    vNuit:SetUnpacked(1 - 0.42 * n, 1 - 0.46 * n, 1 - 0.5 * n)
    for i = 1, #SABLES do local m = SABLES[i] m:SetVector("$color", vNuit) end
end
local Monter

--- Appele par l'entite des qu'elle arrive chez ce joueur.
function J.Ouvrir(e)
    VUS[#VUS + 1] = { e = e, faits = {} }
    Preparer(0.006)
    Monter()
end

-- Les valeurs de l'entite, copiees une fois arrivees : si elle disparait, l'effet finit proprement.
local function Lire(v)
    local e = v.e
    if e:GetRayon() <= 0 or e:GetDebut() <= 0 then return false end
    local p = e:GetPos()
    v.x, v.y, v.z, v.r, v.re, v.t0 = p.x, p.y, p.z, e:GetRayon(), e:GetRayonExplosion(), e:GetDebut()
    v.h = J.Haut(e)
    v.tImp, v.tExp, v.tFin = J.HeureImpact(e), J.HeureExplosion(e), J.HeureFin(e)
    v.nappe = Relever(p, v.r * 1.3)
    graine = e:EntIndex() * 7919 + 13
    v.cols = {}
    for i = 1, N_COL do
        -- une au milieu, sous le lanceur ; les autres tombent de l'anneau, sur deux tours
        local r = i == 1 and 0 or v.r * (i % 2 == 0 and 0.6 or 0.9)
        local a = i * TAU / (N_COL - 1) + R(-0.14, 0.14)
        local x, y = v.x + cos(a) * r, v.y + sin(a) * r
        v.cols[i] = { x = x, y = y, z = SolZ(v.nappe, x, y), forme = "coulee" .. (i % 3 + 1), finie = "finie" .. (i % 3 + 1), goutte = "goutte" .. (i % 3 + 1), yaw = R(-30, 30), s = i == 1 and 2.1 or R(0.85, 1.25), d = i == 1 and 0 or R(-0.1, 0.1), centre = i == 1 }
    end
    -- l'anneau : deux rouleaux qui tournent a des vitesses differentes ; { forme, hauteur, depart, taille, tour (deg/s) }
    v.mer = { { "mer1", 0, 0.5, 1, -16 }, { "mer2", -82, 0.75, 0.86, -30 } }
    v.lu = true
    return true
end

local function Fermer(i)
    local v = VUS[i]
    if v.nappe then Rendre(v.nappe) v.nappe = nil end
    if v.em then v.em:Finish() end
    if v.ply and J.vols[v.ply] == v.e then J.vols[v.ply] = nil J.Decrocher() end
    table.remove(VUS, i)
end

-- ── grains : peu, et seulement de pres ─────────────────────────────────────────────────────────────────
local vP, vV = Vector(), Vector()
local G_GRAIN = Vector(0, 0, -620)
local function Grains(v, n, x, y, z, vit, haut)
    for _ = 1, n do
        local a, k = Rand(0, TAU), Rand(0.3, 1)
        vP:SetUnpacked(x + cos(a) * 20, y + sin(a) * 20, z + 10)
        vV:SetUnpacked(cos(a) * vit * k, sin(a) * vit * k, haut * Rand(0.5, 1.1))
        local p = v.em:Add(matGrain, vP)
        if not p then return end
        local s, c = Rand(2.5, 5), TEINTES[floor(Rand(14, 31))]
        p:SetVelocity(vV) p:SetDieTime(Rand(0.7, 1.3))
        p:SetStartAlpha(255) p:SetEndAlpha(0)
        p:SetStartSize(s) p:SetEndSize(s * 0.7)
        p:SetColor(c.r, c.g, c.b)
        p:SetGravity(G_GRAIN) p:SetAirResistance(10)
    end
end

local function Une(v, cle, quand, now)
    if v.faits[cle] or now < quand then return false end
    v.faits[cle] = true
    return now < quand + 0.4            -- arrive en cours de route : pas de rattrapage bruyant
end

local function Evenements(v, now, pres)
    local x, y, z = v.x, v.y, v.z
    if Une(v, "monte", v.t0, now) then
        Son("pyramide_gronde", x, y, z + 40, 100, 0.6)
        if pres then Grains(v, 26, x, y, z, 260, 420) end
    end
    if Une(v, "ouvre", v.t0 + 0.55, now) then Son("sablier_vague", x, y, z + v.h * 0.5, 92, 0.5) end
    if Une(v, "ferme", v.t0 + 1.7, now) then Son("pyramide_blocs", x, y, z + v.h * 0.65, 90, 0.6) end
    if Une(v, "pointes", v.tImp - T_POINTE, now) then Son("cercueil_leve", x, y, z + v.h * 0.65, 84) end
    if Une(v, "chute", v.tImp - T_CHUTE - 0.1, now) then Son("pyramide_chute", x, y, z + v.h * 0.4, 112, 0.6) end
    if Une(v, "impact", v.tImp, now) then
        Son("pyramide_pose", x, y, z + 40, 100, 0.75)
        Son("cercueil_eclat", x + v.r * 0.4, y, z + 40, 88, 0.5)
        if pres then
            for i = 1, #v.cols, 2 do local c = v.cols[i] Grains(v, 7, c.x, c.y, c.z, 240, 380) end
        end
    end
    if Une(v, "serre", v.tExp - 1.15, now) then Son("cercueil_serre", x, y, z + 60, 80) end
    if Une(v, "explose", v.tExp, now) then
        Son("pyramide_avalanche", x, y, z + 80)
        Son("combo_tombeau", x, y, z + 80, 94)
        if pres then
            Grains(v, 60, x, y, z + 40, 620, 900)
        end
    end
    if Une(v, "pose", v.tFin, now) then Son("phalange_pas_1", x, y, z + 10) end
end

local function Penser()
    local now, eye = CurTime(), EyePos()
    for i = #VUS, 1, -1 do
        local v = VUS[i]
        local e = v.e
        if IsValid(e) then
            if v.lu or Lire(v) then
                -- le lanceur peut arriver chez ce joueur apres l'entite
                if not v.ply and IsValid(e:GetLanceur()) then
                    v.ply = e:GetLanceur()
                    J.vols[v.ply] = e
                    J.Accrocher()
                end
                if not v.coupe and e:GetCoupe() > 0 then v.coupe = e:GetCoupe() end
                local a = e:GetArrivee()
                v.ax, v.ay, v.az = a.x, a.y, a.z
            elseif e:GetCreationTime() + 10 < now then
                Fermer(i)
            end
        elseif not v.lu then
            Fermer(i)
        elseif not v.coupe and now < v.tExp then
            v.coupe = now
        end
        if VUS[i] == v and v.lu then
            local fin = v.coupe and v.coupe + 1 or v.tFin + J.T_RESTE
            if now > fin then
                Fermer(i)
            else
                if v.ply and J.vols[v.ply] == e and (v.coupe or now > v.tFin + 0.2) then J.vols[v.ply] = nil J.Decrocher() end
                local dx, dy, dz = eye.x - v.x, eye.y - v.y, eye.z - v.z
                v.d2 = dx * dx + dy * dy + dz * dz
                if not v.coupe and v.d2 < LOIN2 then
                    local pres = v.d2 < MOYEN2 and not allege
                    if pres and not v.em then v.em = ParticleEmitter(Vector(v.x, v.y, v.z), false) end
                    Evenements(v, now, pres and v.em ~= nil)
                end
                -- le sable gagne le sol sous la zone, puis y rentre
                local k = Vite((now - v.t0 - 0.2) / 1.5)
                local a = 1 - Doux((now - v.tFin) / (J.T_RESTE - 0.3))
                if v.coupe then a = min(a, 1 - Doux((now - v.coupe) / 0.9)) end
                if v.d2 < LOIN2 then Etaler(v.nappe, v.r * 1.3 * k, a, k >= 1) end
            end
        end
    end
    if #VUS == 0 then Monter(true) end
end

-- ══ DESSIN ══════════════════════════════════════════════════════════════════════════════════════════════════════════
local PILE, MATS, nP = {}, {}, 0
local vM, aM = Vector(), Angle()
local function Poser(nom, x, y, z, yaw, sx, sz)
    local f = FORMES[nom] or FORMES[SECOURS[nom]]
    if not f or sx <= 0.01 or sz <= 0.01 then return end
    nP = nP + 1
    local m = MATS[nP]
    if not m then m = Matrix() MATS[nP] = m end
    m:Identity()
    vM:SetUnpacked(x, y, z) m:Translate(vM)
    aM:SetUnpacked(0, yaw, 0) m:Rotate(aM)
    vM:SetUnpacked(sx, sx, sz) m:Scale(vM)
    PILE[nP] = f
end
local function Passe(cle, voile)
    for q = 1, #FLUX do
        local m = voile and FLUX[q].voile or cle == "contour" and matContour or not voile and FLUX[q][cle]
        local pose = false
        for i = 1, m and nP or 0 do
            local f = PILE[i]
            if f.flux == q and (f.voile or false) == voile then
                if not pose then render.SetMaterial(m) pose = true end
                cam.PushModelMatrix(MATS[i])
                local l = f[cle]
                for k = 1, #l do l[k]:Draw() end
                cam.PopModelMatrix()
            end
        end
    end
end

-- Une animation peut lever le corps au-dessus de sa position (le coup de l'impact) : hauteur du pied le plus bas, lissee.
local PIEDS = { "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Toe0", "ValveBiped.Bip01_R_Toe0" }
local function Leve(v, p, now)
    local bas
    for i = 1, 4 do
        local os = v.ply:LookupBone(PIEDS[i])
        local q = os and v.ply:GetBonePosition(os)
        if q and (not bas or q.z < bas) then bas = q.z end
    end
    local but = bas and clamp(bas - p.z - 8, 0, 60) or 0
    v.leve = (v.leve or 0) + (but - (v.leve or 0)) * min(1, max(0, now - (v.leveT or now)) * 18)
    v.leveT = now
    return v.leve
end

-- Toutes les pieces d'un lancer a l'heure t.
local ICI = Vector()
local function Placer(v, now, eye)
    local x, y, z, s = v.x, v.y, v.z, v.r / REF
    local t = now - v.t0
    local reste = v.coupe and 1 - Doux((now - v.coupe) / 0.8) or 1          -- technique coupee : tout s'affaisse
    local apImp, apExp = now - v.tImp, now - v.tExp
    local comp = v.tExp - v.tImp

    -- la trombe qui le porte ; une fois en haut, elle retombe et s'etale au sol
    local H0 = v.h
    local ampleur = 1 + 0.6 * clamp((H0 - 440) / 710, 0, 1)          -- plus c'est haut, plus les colonnes sont larges
    local monte = Doux(t / J.T_MONTEE)
    -- la trombe et la mer suivent le corps tel qu'on le voit : celui d'un autre joueur est affiche un peu en retard
    if monte < 1 and IsValid(v.ply) then monte = min(monte, clamp((v.ply:GetPos().z - z) / H0, 0, 1)) end
    if t < J.T_MONTEE + 1.1 and apExp < 0 then
        local h = max(0.03, (H0 * monte - 6) / J.HAUTEUR) * reste
        local m = Doux((t - J.T_MONTEE - 0.15) / 0.9)
        if m < 0.985 then
            local zt, w = z, ampleur * (0.75 + 0.35 * monte) * (1 + 0.25 * m) * Vite(t / 0.25)
            Poser("trombe", x, y, zt, t * 210, w, h * (1 - m))
            Poser("voileh", x, y, zt, t * 290, w, h * (1 - m))
        end
    end
    if now < v.tFin + 0.35 and not v.coupe and IsValid(v.e) then
        -- sous ses pieds tels qu'on les voit : le corps d'un autre joueur est affiche un peu en retard
        local p = IsValid(v.ply) and v.ply:GetPos()
        if p then ICI:Set(p) ICI.z = ICI.z + Leve(v, p, now) else J.PlaceEnVol(v.e, now, ICI) end
        local k = Vite(t / 0.25) * (1 - Doux((now - v.tFin) / 0.35))
        Poser("socle", ICI.x, ICI.y, ICI.z - 13, t * 30, k * 1.3, k * 1.3)
    end

    -- l'anneau s'ouvre en tourbillon autour du lanceur jusqu'a deborder la zone ; apres l'impact il tourne de plus en plus vite,
    -- se resserre sur la zone de l'explosion et s'abat au sol : c'est lui qui eclate
    local q = clamp((apImp - 0.7) / (comp - 0.7), 0, 1)
    local chute = q ^ 2.6
    local eclat = clamp(apExp / 0.07, 0, 1)
    local serre = 1 + (v.re / v.r * 0.58 - 1) * q ^ 2.4          -- au sol, son bord est celui de l'explosion
    local zm = z + H0 - SOUS
    local bas = z + 60
    zm = zm - (zm - bas) * chute
    if t > 0.4 and eclat < 1 then
        local zs = min(zm, z + H0 * monte - SOUS * monte)          -- il monte avec le lanceur, toujours sous ses pieds
        for i = 1, #v.mer do
            local b = v.mer[i]
            local k = Vite((t - b[3]) / 1.35)
            if k > 0 then
                local w = s * b[4] * k * serre * reste * (1 + 0.25 * eclat)
                Poser(b[1], x, y, zs + b[2] * (1 - 0.8 * chute), (1 - k) * 160 + b[5] * t - 420 * q ^ 3, w, s * (0.6 + 0.4 * ampleur) * (0.35 + 0.65 * k) * (1 - 0.45 * chute) * (1 - 0.9 * eclat) * reste)
            end
        end
    end

    -- les coulees : une goutte pend, puis tout s'abat ; elles coulent encore, et l'anneau les ecrase en tombant
    if apImp > -T_POINTE - 0.15 and apExp < 0 then
        for i = 1, #v.cols do
            local c = v.cols[i]
            -- une coulee qui tombe sur l'oeil s'affine : jamais une dalle sur tout l'ecran
            local cx, cy = x + (c.x - x) * serre, y + (c.y - y) * serre          -- l'anneau les entraine en se resserrant
            local ex, ey = eye.x - cx, eye.y - cy
            local fin = c.centre and eye.z > z + 300 and 1 or clamp((sqrt(ex * ex + ey * ey) - 60) / 300, 0.1, 1)
            local tc = apImp - c.d
            -- le pilier du milieu entre dans le petit nuage ; les autres naissent dans l'anneau sans percer son bord, et une fois
            -- effilees (q > 0.1) y remontent : elles gardent leur epaisseur la ou elles en sortent
            local zh = c.centre and zm + (SOUS + (tc < 0 and -26 or 24) + (v.leve or 0)) * (1 - chute) or zm + (55 * Doux(q / 0.2) - 45) * (1 - chute)
            local haut = max(4, zh - c.z)
            local k = 0.24 * Doux((tc + T_POINTE) / 0.5)
            if tc > -T_CHUTE then local p = min(1, (tc + T_CHUTE) / T_CHUTE) k = k + (1 - k) * p * p end
            local w = c.s * (0.75 + 0.25 * ampleur) * fin * (0.45 + 0.55 * min(1, k * 1.2)) * (1 - 0.35 * q) * reste
            if k > 0.01 then
                local forme = c.centre and (tc < 0 and "pieu" or c.finie) or tc < 0 and c.goutte or q > 0.1 and c.finie or c.forme
                Poser(forme, cx, cy, zh - haut * k, c.yaw + 16 * t, w, haut * k / MER * reste)
                if fin > 0.5 and q <= 0.1 and not c.centre then Poser(tc < 0 and "voileg" or "voile", cx, cy, zh - haut * k, c.yaw - 60 * t, w, haut * k / MER * reste) end
            end
        end
    end
end

-- ── la poussiere : des volutes dessinees, face a l'oeil, en un seul envoi. Leur place se deduit de l'heure et de leur rang.
local HAS = {}
for i = 1, 256 do HAS[i] = R(0, 1) end
local function H(i) return HAS[i % 256 + 1] end
local V_MAX = 170
local vk = {}      -- part de vie ecoulee
local vx, vy, vz, vs, vn, vb, va, vd, ORD, nV = {}, {}, {}, {}, {}, {}, {}, {}, {}, 0
local function PlusLoin(a, b) return vd[a] > vd[b] end
local voileOeil = 1 -- part gardee des volutes : baisse quand l'oeil est dans l'explosion
local brun = 0 -- 0 : sable clair ; 1 : sable remue, plus brun
--- Une volute agee de t sur `vie` : elle gonfle vite, roule vers le dehors, puis se retracte. `taille` : demi-largeur (u).
local function Volute(v, eye, x, y, t, vie, taille, haut, i)
    if t <= 0 or t >= vie or nV >= V_MAX then return end
    local k = t / vie
    local w = taille * (0.4 + 0.6 * Vite(k / 0.35) + 0.25 * k)
    local z = SolZ(v.nappe, x, y) + w * 0.7 + haut * Vite(k)
    -- jamais un mur devant l'oeil : elle s'efface en approchant ; en fin de vie elle se dissipe
    local dx, dy, dz = eye.x - x, eye.y - y, eye.z - z
    local d2 = dx * dx + dy * dy + dz * dz
    local f = clamp((sqrt(d2) - w * 0.8 - 60) / 200, 0, 1) * (1 - Doux((k - 0.3) / 0.7)) * voileOeil
    if f < 0.03 then return end
    nV = nV + 1
    vx[nV], vy[nV], vz[nV], vs[nV], vn[nV], vb[nV], va[nV], vd[nV] = x, y, z, w, i, brun * (0.75 + 0.25 * H(i * 3)), 255 * f, d2
    vk[nV] = k
end
--- Une couronne de n volutes qui court du rayon r0 au rayon r1.
local BORD = 0.008      -- marge dans les images a quatre dessins
local function Ronde(v, eye, cx, cy, n, r0, r1, t, vie, taille, haut, g)
    if t <= 0 or t > vie * 1.3 then return end
    n, taille = floor(n * 0.6 + 0.5), taille * 1.55
    for i = 1, n do
        local h, q = H(i * 7 + g), H(i * 13 + g)
        local a = (i + 0.8 * q) / n * TAU
        local tt = t - 0.12 * h
        local r = r0 + (r1 - r0) * Vite(tt / (vie * 0.8)) * (0.72 + 0.4 * q)
        Volute(v, eye, cx + cos(a) * r, cy + sin(a) * r, tt, vie * (0.75 + 0.45 * h), taille * (0.6 + 0.7 * H(i * 5 + g)), haut * h, i + g)
    end
end
local function Volutes(v, now, eye)
    if not matVolute then return end
    nV, brun, voileOeil = 0, 0.25, 1
    local t, apImp, apExp = now - v.t0, now - v.tImp, now - v.tExp
    if v.coupe then
        Ronde(v, eye, v.x, v.y, 16, 40, v.r * 0.7, now - v.coupe, 0.95, 66, 20, 3)
    else
        Ronde(v, eye, v.x, v.y, 11, 40, 200, t, 1.4, 62, 12, 1)
        Ronde(v, eye, v.x, v.y, 7, 50, 100, t - 0.45, 1.3, 52, 10, 9)
        if apImp > 0 and apExp < 0.6 then
            local px, py = eye.x - v.x, eye.y - v.y
            voileOeil = 1 - 0.8 * (1 - clamp((sqrt(px * px + py * py) / v.r - 1.1) / 0.4, 0, 1)) * Doux((apImp - 0.05) / 0.25)
            for i = 1, #v.cols do
                local c = v.cols[i]
                Ronde(v, eye, c.x, c.y, 5, 30, 125 * c.s, apImp - c.d, 1.3, 62 * c.s, 14, i * 11)
                Ronde(v, eye, c.x, c.y, 2, 26, 60 * c.s, apImp - c.d - 0.6, 1.1, 46 * c.s, 10, i * 17)
            end
            Ronde(v, eye, v.x, v.y, 30, v.r * 0.55, v.r * 1.05, apImp, 1.7, 82, 12, 40)
        end
        if apExp > 0 then
            -- le dome : trois etages de poussiere au pied du mur, puis la vague rasante
            brun = 1
            local sj = v.re / 360
            local ox, oy = eye.x - v.x, eye.y - v.y
            voileOeil = 1 - 0.72 * (1 - clamp((sqrt(ox * ox + oy * oy) / v.re - 1.1) / 0.5, 0, 1)) * Doux((apExp - 0.2) / 0.4) * (1 - 0.6 * clamp((eye.z - v.z - 170) / 150, 0, 1))
            -- tout pres mais dehors : le spectacle d'abord, puis la vue revient vite
            voileOeil = voileOeil * (1 - 0.65 * (1 - clamp((sqrt(ox * ox + oy * oy) / v.re - 1.7) / 0.8, 0, 1)) * Doux((apExp - 0.6) / 0.45))
            brun = 0.15
            Ronde(v, eye, v.x, v.y, 9, v.re * 0.35, v.re * 0.55, apExp - 0.12, 1.5, 105 * sj, 170 * sj, 71)
            Ronde(v, eye, v.x, v.y, 15, v.re * 0.6, v.re * 0.95, apExp - 0.1, 1.4, 95 * sj, 110 * sj, 83)
            brun = 1
            Ronde(v, eye, v.x, v.y, 18, v.re * 0.75, v.re * 0.95, apExp - 0.08, 1.9, 105, 55, 25)
            Ronde(v, eye, v.x, v.y, 22, v.re * 0.85, v.re * 1.12, apExp - 0.04, 1.8, 120, 70, 45)
            Ronde(v, eye, v.x, v.y, 26, v.re * 0.7, v.re * 1.25, apExp, 1.8, 112, 20, 5)
            brun = 0.6
            Ronde(v, eye, v.x, v.y, 40, v.re * 0.8, v.r * 1.3, apExp, 2.1, 98, 8, 60)
        end
    end
    if nV == 0 then return end
    for i = 1, nV do ORD[i] = i end
    for i = nV + 1, #ORD do ORD[i] = nil end
    table.sort(ORD, PlusLoin)
    render.SetMaterial(matVolute)
    mesh.Begin(MATERIAL_QUADS, nV)
    for o = 1, nV do
        local i = ORD[o]
        local x, y, z, w, n, b = vx[i], vy[i], vz[i], vs[i], vn[i], vb[i]
        local cr, cg, cb = 255 - 16 * b, 255 - 18 * b, 255 - 21 * b
        local dx, dy = x - eye.x, y - eye.y
        local l = max(1, sqrt(dx * dx + dy * dy))
        -- elle roule vers le dehors : le dessus part du cote oppose au centre
        local px, py = dy / l, -dx / l
        local ro = ((x - v.x) * px + (y - v.y) * py > 0 and 1 or -1) * (0.9 * vk[i] + 0.25 * (n % 5 - 2))
        local co, si = cos(ro) * w, sin(ro) * w
        local ax, az, bx, bz = co * 1.25, -si * 1.25, si, co          -- demi-largeur et demi-hauteur tournees
        local u0, v0 = n % 2 * 0.5 + BORD, floor(n / 2) % 2 * 0.5 + BORD
        local u1, v1 = u0 + 0.5 - 2 * BORD, v0 + 0.5 - 2 * BORD
        if n % 3 == 0 then u0, u1 = u1, u0 end
        local e = ax - bx vP:SetUnpacked(x - px * e, y - py * e, z - az + bz) mesh.Position(vP) mesh.TexCoord(0, u0, v0) mesh.Color(cr, cg, cb, va[i]) mesh.AdvanceVertex()
        e = ax + bx vP:SetUnpacked(x + px * e, y + py * e, z + az + bz) mesh.Position(vP) mesh.TexCoord(0, u1, v0) mesh.Color(cr, cg, cb, va[i]) mesh.AdvanceVertex()
        e = ax - bx vP:SetUnpacked(x + px * e, y + py * e, z + az - bz) mesh.Position(vP) mesh.TexCoord(0, u1, v1) mesh.Color(cr, cg, cb, va[i]) mesh.AdvanceVertex()
        e = ax + bx vP:SetUnpacked(x - px * e, y - py * e, z - az - bz) mesh.Position(vP) mesh.TexCoord(0, u0, v1) mesh.Color(cr, cg, cb, va[i]) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- ── l'explosion : trois couronnes de panaches larges et serres. Ils jaillissent d'un coup, s'ouvrent en gerbe et retombent.
local COURONNES = { { 0.16, 3, 1250, 0.05 }, { 0.48, 7, 930, 0.13 }, { 0.78, 11, 620, 0.24 } }     -- rayon (part), nombre, hauteur, ouverture
local IMAGE = 0.115     -- duree d'une des 16 images de la gerbe (de vrais grains lances, qui se defont puis retombent en pluie)
-- Les panaches, du fond vers l'oeil : ils n'ecrivent pas la profondeur, la poussiere passe donc devant eux sans coupe nette.
local JC, JI, JD, JO = {}, {}, {}, {}
for c = 1, 3 do for i = 1, COURONNES[c][2] do JC[#JC + 1] = c JI[#JI + 1] = i JO[#JO + 1] = #JC end end
local N_JETS = #JC
local function JetPlusLoin(a, b)
    if JD[a] ~= JD[b] then return JD[a] > JD[b] end
    return a < b
end
local function Jets(v, now, eye)
    local t = now - v.tExp
    if not matJet or v.coupe or t <= 0 or t > 2.2 then return end
    local s = v.re / 360
    local ox, oy = eye.x - v.x, eye.y - v.y
    -- vu du dedans (victime, lanceur), le mur reste bas et retombe vite : l'ecran n'est jamais bouche longtemps
    local dedans = 1 - clamp((sqrt(ox * ox + oy * oy) / v.re - 1.1) / 0.5, 0, 1)
    local enHaut = clamp((eye.z - v.z - 170) / 150, 0, 1)            -- le lanceur, encore en l'air, voit la gerbe s'ouvrir sous lui
    local bas = 1 - (0.55 - 0.3 * enHaut) * dedans
    dedans = dedans * (1 - enHaut)
    for q = 1, N_JETS do
        local c, i = JC[q], JI[q]
        local C = COURONNES[c]
        local a, r = (i + 0.5 * H(i * 5 + c * 40 + 1)) / C[2] * TAU, v.re * C[1]
        local ex, ey = ox - cos(a) * r, oy - sin(a) * r
        JD[q] = ex * ex + ey * ey
    end
    table.sort(JO, JetPlusLoin)
    render.SetMaterial(matJet)
    render.OverrideDepthEnable(true, false)
    mesh.Begin(MATERIAL_QUADS, N_JETS * 2)
    for o = 1, N_JETS do
        local c, i = JC[JO[o]], JI[JO[o]]
        local C = COURONNES[c]
        do
            local g = i * 5 + c * 40
            local h1, h2, h3 = H(g), H(g + 1), H(g + 2)
            local te = (t - 0.045 * (c - 1) - 0.06 * h1) / IMAGE
            if te > 0 and te < 15 then
                local a = (i + 0.5 * h2) / C[2] * TAU
                local ca, sa = cos(a), sin(a)
                local r = v.re * (C[1] + 0.1 * (h3 - 0.5))
                local bx, by = v.x + ca * r, v.y + sa * r
                -- jamais un panache colle a l'oeil ; vu du dedans, il se dissipe vite
                local ex, ey = eye.x - bx, eye.y - by
                local l = max(1, sqrt(ex * ex + ey * ey))
                local vu = clamp((l - 110) / 220, 0, 1) * (1 - 0.9 * dedans * Doux((t - 0.3) / 0.5))
                if vu > 0.02 then
                    local haut = C[3] * s * (0.8 + 0.4 * h3) * bas * clamp(v.h / 1000, 0.6, 1)
                    local w = haut * 0.27 * (1 + 0.012 * te)
                    local penche = haut * (C[4] + 0.08 * h1)
                    local tx, ty = bx + ca * penche, by + sa * penche
                    local rx, ry = -ey / l * w, ex / l * w
                    if h2 > 0.5 then rx, ry = -rx, -ry end
                    local z0 = v.z - 0.05 * haut
                    local z1 = z0 + haut
                    local k = 255 * (1 - 0.10 * h3)
                    local f = floor(te)
                    -- l'image du moment, pleine, et la suivante qui monte par-dessus
                    for m = 0, 1 do
                        local g2 = f + m
                        local u0, v0 = g2 % 8 / 8 + 0.001, (i % 2 * 2 + floor(g2 / 8)) / 4 + 0.001
                        local u1, v1 = u0 + 0.123, v0 + 0.248
                        local al = 255 * vu * (m == 0 and 1 or te - f)
                        vP:SetUnpacked(tx - rx, ty - ry, z1) mesh.Position(vP) mesh.TexCoord(0, u0, v0) mesh.Color(k, k, k, al) mesh.AdvanceVertex()
                        vP:SetUnpacked(tx + rx, ty + ry, z1) mesh.Position(vP) mesh.TexCoord(0, u1, v0) mesh.Color(k, k, k, al) mesh.AdvanceVertex()
                        vP:SetUnpacked(bx + rx, by + ry, z0) mesh.Position(vP) mesh.TexCoord(0, u1, v1) mesh.Color(k, k, k, al) mesh.AdvanceVertex()
                        vP:SetUnpacked(bx - rx, by - ry, z0) mesh.Position(vP) mesh.TexCoord(0, u0, v1) mesh.Color(k, k, k, al) mesh.AdvanceVertex()
                    end
                end
            end
        end
    end
    mesh.End()
    render.OverrideDepthEnable(false, false)
end

-- Le sable ne se dessine ni dans le reflet de l'eau ni dans le ciel de la map.
local noms = setmetatable({}, { __mode = "k" })
local function Autre(bDepth, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU then return true end
    local rt = render.GetRenderTarget()
    if not rt then return false end
    local n = noms[rt]
    if not n then n = string.lower(rt:GetName() or "") noms[rt] = n end
    return n == "_rt_waterrefraction" or n == "_rt_waterreflection"
end

local function Opaque(bDepth, _, b3DSky)
    if Autre(bDepth, b3DSky) then return end
    local now, eye = CurTime(), EyePos()
    Nuit()
    for i = 1, #FLUX do
        local f = FLUX[i]
        Defiler(f.sable, f.d[1], now) Defiler(f.trait, f.d[2], now) Defiler(f.voile, f.d[3], now)
    end
    for i = 1, #VUS do
        local v = VUS[i]
        if v.lu and v.d2 and v.d2 < LOIN2 then
            nP = 0
            Placer(v, now, eye)
            if nP > 0 then
                local leger = allege
                Passe("sable", false)
                if v.d2 < PRES2 and not leger then Passe("trait", false) end
                if v.d2 < MOYEN2 then
                    if not leger then Passe("sable", true) end
                    render.CullMode(MATERIAL_CULLMODE_CW)
                    Passe("contour", false)
                    render.CullMode(MATERIAL_CULLMODE_CCW)
                end
            end
            Jets(v, now, eye)
            Volutes(v, now, eye)
        end
    end
end

-- ── les traces au sol : le bord exact de la zone, et le temps qui reste ─────────────────────────────────────────────
local PAS = 72
local CA, SA = {}, {}
for i = 0, PAS do CA[i], SA[i] = cos(i / PAS * TAU), sin(i / PAS * TAU) end
local function Sommet(x, y, z, r, g, b, a)
    vP:SetUnpacked(x, y, z)
    mesh.Position(vP) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
end
local bx, by, bc0, bs0, bc1, bs1, bz0, bz1       -- portion d'anneau en cours : aucune fermeture creee par image
local function BandeFixe(r0, r1, r, g, b, a0, a1)
    local x0, y0, x1, y1 = bx + bc0 * r0, by + bs0 * r0, bx + bc1 * r0, by + bs1 * r0
    local x2, y2, x3, y3 = bx + bc1 * r1, by + bs1 * r1, bx + bc0 * r1, by + bs0 * r1
    Sommet(x0, y0, bz0, r, g, b, a0) Sommet(x1, y1, bz1, r, g, b, a0) Sommet(x2, y2, bz1, r, g, b, a1)
    Sommet(x0, y0, bz0, r, g, b, a0) Sommet(x2, y2, bz1, r, g, b, a1) Sommet(x3, y3, bz0, r, g, b, a1)
end
--- Les bandes d'un anneau net pose sur le terrain, pour un maillage garde : trait clair borde de brun ; `l` : largeur du voile
--- clair vers le dedans.
local function Tracer(n, cx, cy, r, larg, pas, l)
    local saut = floor(PAS / pas)
    bx, by = cx, cy
    for i = 0, PAS - saut, saut do
        bc0, bs0, bc1, bs1 = CA[i], SA[i], CA[i + saut], SA[i + saut]
        bz0 = SolZ(n, cx + bc0 * r, cy + bs0 * r) + 7
        bz1 = SolZ(n, cx + bc1 * r, cy + bs1 * r) + 7
        if l > 0 then BandeFixe(r - larg - l, r - larg, 226, 208, 174, 0, 102) end
        BandeFixe(r - larg - 2.5, r - larg, 52, 40, 28, 255, 255)
        BandeFixe(r - larg, r + larg, 246, 236, 212, 255, 255)
        BandeFixe(r + larg, r + larg + 2.5, 52, 40, 28, 255, 255)
    end
end
--- Un anneau qui bouge, refait a chaque image dans matPlein : en rubans de 36 pas, car passe un millier de sommets ecrits par
--- image (mesure le 26/12) le jeu attend la carte graphique et l'image double. `larg` nulle : le voile seul.
local HZ = {}
local function Ruban(v, r0, r1, r, g, b, a0, a1)
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, PAS)
    for i = 0, PAS, 2 do
        local c, s = CA[i], SA[i]
        Sommet(v.x + c * r0, v.y + s * r0, HZ[i], r, g, b, a0) Sommet(v.x + c * r1, v.y + s * r1, HZ[i], r, g, b, a1)
    end
    mesh.End()
end
local function Anneau(v, r, larg, a, l)
    if a <= 0.02 or r < 6 then return end
    local f = 255 * a
    for i = 0, PAS, 2 do HZ[i] = SolZ(v.nappe, v.x + CA[i] * r, v.y + SA[i] * r) + 7 end
    if l > 0 then Ruban(v, r - larg - l, r - larg, 226, 208, 174, 0, f * 0.4) end
    if larg > 0 then
        Ruban(v, r - larg - 2.5, r - larg, 52, 40, 28, f, f)
        Ruban(v, r - larg, r + larg, 246, 236, 212, f, f)
        Ruban(v, r + larg, r + larg + 2.5, 52, 40, 28, f, f)
    end
end
--- Un maillage rempli une fois et garde avec la nappe du lancer ; Rendre le detruit.
local function Garder(n, cle, mat, triangles, remplir, ...)
    n.garde = n.garde or {}
    local m = n.garde[cle]
    if not m then
        m = Mesh(mat)
        mesh.Begin(m, MATERIAL_TRIANGLES, triangles)
        remplir(n, ...)
        mesh.End()
        n.garde[cle] = m
    end
    return m
end
local function Montrer(m, mat, a)
    mat:SetFloat("$alpha", a)
    render.SetMaterial(mat)
    m:Draw()
end
local function UnAnneau(n, r, larg, l) Tracer(n, n.x, n.y, r, larg, PAS, l) end
--- Le meme anneau immobile autour du centre : seule l'opacite change.
local function AnneauFixe(v, cle, r, larg, a, l)
    if a <= 0.02 then return end
    Montrer(Garder(v.nappe, cle, matTrace, PAS * (l > 0 and 4 or 3) * 2, UnAnneau, r, larg, l), matTrace, a)
end
local function PlacesColonnes(n, cols)
    for q = 1, #cols do Tracer(n, cols[q].x, cols[q].y, 44 * cols[q].s, 2.2, 24, 16) end
end

-- La nappe du terrain (relief calcule par Relever et Etaler) avec le sable de la technique : opaque au centre, elle se fond au bord.
local function CoinNappe(gr, L, k, r, g, b, a, ech)
    local l = L[k] / 255
    mesh.Position(gr.P[k]) mesh.TexCoord(0, gr.U[k] * ech, gr.V[k] * ech) mesh.Color(r * l, g * l, b * l, a) mesh.AdvanceVertex()
end
local function BordNappe(i, ni) return 255 * min(1, (1 - i / (ni - 1)) * 3.6) end
local function RemplirNappe(n, r, g, b, ech)
    local gr, L = n.g, n.L
    local ni, nj = gr.ni, gr.nj
    for i = 0, ni - 2 do
        local a0, a1 = BordNappe(i, ni), BordNappe(i + 1, ni)
        for j = 1, nj - 1 do
            local k0, k1 = i * nj + j, (i + 1) * nj + j
            CoinNappe(gr, L, k0, r, g, b, a0, ech) CoinNappe(gr, L, k1, r, g, b, a1, ech) CoinNappe(gr, L, k0 + 1, r, g, b, a0, ech)
            CoinNappe(gr, L, k0 + 1, r, g, b, a0, ech) CoinNappe(gr, L, k1, r, g, b, a1, ech) CoinNappe(gr, L, k1 + 1, r, g, b, a1, ech)
        end
    end
end
local function Nappe(n, cle, mat, r, g, b, a, ech)
    if not mat or n.a <= 0.01 or n.r < 4 or a <= 0.01 then return end
    local gr, L = n.g, n.L
    local ni, nj = gr.ni, gr.nj
    if n.fixe then
        Montrer(Garder(n, cle, mat, (ni - 1) * (nj - 1) * 2, RemplirNappe, r, g, b, ech), mat, n.a * a)
        return
    end
    mat:SetFloat("$alpha", n.a * a)
    render.SetMaterial(mat)
    for i = 0, ni - 2, 2 do          -- pendant qu'elle s'etale : une maille sur deux
        local i1 = min(i + 2, ni - 1)
        local a0, a1 = BordNappe(i, ni), BordNappe(i1, ni)
        mesh.Begin(MATERIAL_TRIANGLE_STRIP, nj - 1)
        for j = 1, nj, 2 do
            CoinNappe(gr, L, i * nj + j, r, g, b, a0, ech)
            CoinNappe(gr, L, i1 * nj + j, r, g, b, a1, ech)
        end
        mesh.End()
    end
end

local function Translucide(bDepth, _, b3DSky)
    if Autre(bDepth, b3DSky) then return end
    local now = CurTime()
    for i = 1, #VUS do
        local v = VUS[i]
        if v.lu and v.d2 and v.d2 < LOIN2 then
            local reste = v.coupe and 1 - Doux((now - v.coupe) / 0.4) or 1
            Nappe(v.nappe, "sol", matSol, 222, 204, 172, 1, 1)
            local avImp, avExp = v.tImp - now, v.tExp - now
            if avImp > 0 then
                -- avant l'impact : le bord de la zone, un anneau qui le rejoint a l'instant du coup, la place de chaque colonne
                local k = Vite((now - v.t0) / 0.7)
                if k >= 1 then AnneauFixe(v, "zone", v.r, 4.5, reste, 46) end
                render.SetMaterial(matPlein)
                if k < 1 then Anneau(v, v.r * k, 4.5, reste * k, 46) end
                Anneau(v, v.r * clamp(1 - avImp / (v.tImp - v.t0), 0, 1), 2, reste * 0.8, 0)
                if v.d2 < MOYEN2 then
                    local c = Doux((T_POINTE + 0.7 - avImp) / 0.35) * reste
                    if c > 0.02 then Montrer(Garder(v.nappe, "places", matTrace, #v.cols * 24 * 4 * 2, PlacesColonnes, v.cols), matTrace, c) end
                end
            elseif avExp > 0 then
                -- le sable se fissure de plus en plus ; un anneau se referme sur le centre a l'instant de l'explosion
                local k = 1 - avExp / (v.tExp - v.tImp)
                local bat = 0.72 + 0.28 * sin((1.2 + 3.2 * k * k) * k * TAU * 2.2)
                Nappe(v.nappe, "fissures", matFissures, 60, 45, 30, (0.3 + 0.7 * k) * reste, 0.55)
                local a = reste * (0.6 + 0.4 * bat) * min(1, k * 8)
                AnneauFixe(v, "explosion", v.re, 5.5, a, 0)
                render.SetMaterial(matPlein)
                Anneau(v, v.re - 5.5, 0, a, 70 + 150 * k)          -- son voile s'elargit : lui seul est refait
                Anneau(v, v.re * (1 - k), 3, reste, 0)
            end
        end
    end
end

-- ── camera du lanceur : elle prend du recul pour voir toute la zone, sans secousse ──────────────────────────────────
local function Recul(ply)
    local t = CurTime()
    local e = J.EnVol(ply, t)
    if not e then return 0 end
    return 260 * Doux((t - e:GetDebut()) / 1.3) * (1 - Doux((t - J.HeureExplosion(e) - 0.15) / (J.T_DESCENTE - 0.15)))
end

local monte = false
function Monter(non)
    if non then
        if not monte then return end
        monte = false
        hook.Remove("Think", "ArkJugement_Rendu")
        hook.Remove("PostDrawOpaqueRenderables", "ArkJugement_Rendu")
        hook.Remove("PostDrawTranslucentRenderables", "ArkJugement_Rendu")
        if ARK_CAM_RECUL then ARK_CAM_RECUL[J.JID] = nil end
        return
    end
    if monte then return end
    monte = true
    hook.Add("Think", "ArkJugement_Rendu", Penser)
    hook.Add("PostDrawOpaqueRenderables", "ArkJugement_Rendu", Opaque)
    hook.Add("PostDrawTranslucentRenderables", "ArkJugement_Rendu", Translucide)
    ARK_CAM_RECUL = ARK_CAM_RECUL or {}
    ARK_CAM_RECUL[J.JID] = Recul
end

