-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_nuee_papillon.lua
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

-- TRANSFORMATION NUEE PAPILLON : le rendu (client). Logique : autorun/sub_nuee_papillon.lua.
--
-- Meme famille que la Zone Papillon : ses papillons, sa planche, ses ailes. Aucun papillon n'est une entite ni une
-- particule : ils sont cuits par VOLS dans des maillages, en Z.BATT positions d'ailes, et le Lua ne calcule qu'une matrice
-- par vol. Une nuee = 50 dessins au plus (2 ailes de 16 vols, 1 corps, 10 morceaux
-- de trainee, 6 vols detaches, l'anneau de la coupe).
-- Le corps du joueur n'est pas efface d'un coup : un plan de coupe le mange des pieds au visage, la main droite d'abord ;
-- un anneau de papillons suit la coupe et la cache. Au retour, le plan redescend : le visage d'abord, les pieds en dernier.

local N = ARK_NUEE
local sin, cos, sqrt, floor, min, max, rad, pi = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.rad, math.pi
local TAU = pi * 2

local CADENCE = 4.6             -- battements des petites ailes par seconde
local TAILLE = 0.30             -- la nuee est l'aile du Grand Papillon reduite : 5 m d'envergure
local LOTS = 16
local AILES = LOTS * 2 + 1      -- les deux ailes et le corps
local TRESSES, MORCEAUX = 2, 5  -- trainees, morceaux par trainee
N.FUITES = 6                    -- vols qui se detachent du bord des ailes
local SUIVIS = AILES + TRESSES * MORCEAUX
N.VOLS = SUIVIS + N.FUITES
N.AILES = AILES
local PAS_TRAINEE = 44          -- un morceau de trainee tous les 44 u : 6 m en tout
local HAUT_COUPE = 82           -- hauteur parcourue par le plan de coupe (u)
local DISSOUT, RETOUR = N.T_DISSOLUTION, N.T_RETOUR
local MUE_A, MUE_B, ENVOL = N.MUE_A, N.MUE_B, N.ENVOL

local function Doux(k) if k <= 0 then return 0 elseif k >= 1 then return 1 end return k * k * (3 - 2 * k) end
N.Doux = Doux

-- ── Geometrie (Lua pur) ─────────────────────────────────────────────────────────────────────────────────────────────

--- Les vols d'une aile : un papillon sur deux de la Zone Papillon, plus grands que l'echelle pour se lire de loin.
function N.Aile(Z)
    local lots, rnd = Z.Aile(), Z.Graine(515)
    for i = 1, #lots do
        local L, q = lots[i], {}
        L.a, L.b = L.a * TAILLE, L.b * TAILLE
        for k = 1, #L.pap, 2 do
            local p = L.pap[k]
            p[1], p[2], p[3], p[7] = p[1] * TAILLE, p[2] * TAILLE, p[3] * TAILLE, p[7] * 0.46
            -- contour vivant : chacun un peu a cote de sa place, un sur cinq vole nettement au-dessus ou dehors
            local large = rnd() < 0.2 and 7 or 2.2
            p[1], p[2], p[3] = p[1] + rnd(-large, large), p[2] + rnd(-large, large), p[3] + rnd(-large, large)
            q[#q + 1] = p
        end
        L.pap = q
    end
    return lots
end

function N.Corps(Z)
    local l = {}
    for i, p in ipairs(Z.Corps()) do
        if i % 2 == 0 then
            p[1], p[2], p[3], p[7] = p[1] * 0.34, p[2] * 0.34, p[3] * 0.34, p[7] * 0.42
            l[#l + 1] = p
        end
    end
    return l
end

--- Les vols du bord : la moitie des vols d'une aile, les plus loin du corps.
function N.Bords(lots)
    local l = {}
    for i = 1, LOTS do l[i] = i end
    table.sort(l, function(a, b) return lots[a].a > lots[b].a end)
    for i = LOTS, LOTS / 2 + 1, -1 do l[i] = nil end
    return l
end

--- Un morceau de trainee : papillons en file, serres, tous vers +x.
function N.Tresse(Z, graine)
    local rnd, l = Z.Graine(graine * 733 + 19), {}
    for i = 1, 12 do
        l[i] = { rnd(-27, 27), rnd(-9, 9), rnd(-8, 8), rnd(-0.5, 0.5), rnd(-0.25, 0.35), rnd(-0.5, 0.5), rnd(4.2, 7),
            i % 4 == 0 and 2 or i % 4 == 1 and 1 or 0, rnd(), rad(rnd(38, 60)), rnd(0.9, 1) }
    end
    return l
end

--- Quelques papillons epars, detaches du bord d'une aile.
function N.Fuite(Z)
    local rnd, l = Z.Graine(88), {}
    for i = 1, 6 do
        l[i] = { rnd(-17, 17), rnd(-15, 15), rnd(-11, 11), rnd(-0.9, 0.9), rnd(-0.3, 0.5), rnd(-0.6, 0.6), rnd(5, 7.5),
            i % 3, rnd(), rad(rnd(38, 60)), rnd(0.9, 1) }
    end
    return l
end

--- L'anneau de la coupe : de petits papillons serres sur un disque, la ou le corps se defait.
function N.Lisere(Z)
    local rnd, l = Z.Graine(2024), {}
    for i = 1, 46 do
        local a, r = i * 2.39996, 3 + 15 * sqrt(i / 46)
        l[i] = { cos(a) * r * 0.85, sin(a) * r, rnd(-4, 5), rnd(0, TAU), rnd(-0.6, 0.9), rnd(-0.8, 0.8), rnd(3.4, 5.8),
            i % 5 == 0 and 2 or i % 5 < 3 and 0 or 1, rnd(), rad(rnd(38, 62)), rnd(0.9, 1) }
    end
    return l
end

-- ── Ou en est-elle ──────────────────────────────────────────────────────────────────────────────────────────────────

--- Part du corps defaite a l'heure `now` : 0 entiere, 1 plus rien. r0, r1 : debut et fin du retour (0 : pas encore).
function N.Coupe(t0, r0, r1, now)
    local d = min(1, max(0, (now - t0 - MUE_A) / (MUE_B - MUE_A)))
    if r0 > 0 then
        d = min(1, max(0, (r0 - t0 - MUE_A) / (MUE_B - MUE_A)))
        -- au retour, elle se pose d'abord, faite de papillons ; puis le visage, et le reste. Coup recu : tout de suite.
        local q = (now - r0) / max(0.05, r1 - r0)
        d = d * (1 - Doux(r1 - r0 < 1 and q or (q - 0.40) / 0.52))
    end
    return d
end

--- Place du vol `i` a l'heure `now`, relative aux pieds du joueur. N.P recoit : position (1-3), avant (4-6), dessus (7-9),
--- echelle (10, 0 : ne pas dessiner), miroir (11).
--- e = { t0, r0, r1, cap (rad), cabre (rad), roulis (rad), allure (0-1) } ; e.hx, e.hy, e.hz, e.hn : trajet parcouru,
--- du plus recent au plus ancien, relatif aux pieds, un point tous les 12 u.
N.P = {}
local P = N.P
function N.Placer(e, lots, i, now)
    local t, r0 = now - e.t0, e.r0
    local r = r0 > 0 and (now - r0) / max(0.05, e.r1 - r0) or 0
    P[10] = 0
    if r >= 1 then return end
    if i > SUIVIS then
        -- un petit vol quitte le bord d'une aile, reste en arriere, rejoint la trainee et s'efface ; puis un autre
        local j = i - SUIVIS
        local c = t * 0.62 + j / N.FUITES
        local tour = floor(c)
        c = c - tour
        local ech = min(1, c * 7) * (1 - c) ^ 0.7 * Doux((t - DISSOUT - 0.4) / 0.6) * (1 - Doux(r * 2.5))
        if ech <= 0.03 then return end
        local bord = e.bords[(tour * 5 + j * 3) % #e.bords + 1]
        N.Placer(e, lots, j % 2 == 0 and bord or bord + LOTS, now)
        if P[10] <= 0 then return end
        local recul = (40 + 110 * e.allure) * c ^ 1.4
        local a = c * 7 + j
        P[1] = P[1] * (1 - 0.45 * c) - cos(e.cap) * recul + cos(a) * 9 * c
        P[2] = P[2] * (1 - 0.45 * c) - sin(e.cap) * recul + sin(a) * 9 * c
        P[3] = P[3] + (44 - P[3]) * 0.6 * c + sin(a * 1.3) * 10 * c
        P[4], P[5], P[6] = P[4] + (cos(e.cap) - P[4]) * c, P[5] + (sin(e.cap) - P[5]) * c, P[6] * (1 - c)
        P[10] = ech
        return
    end
    if i > AILES then
        -- les trainees : deux files qui s'enroulent l'une autour de l'autre, sur le chemin deja parcouru
        local ech = e.allure * (1 - Doux(r * 1.6)) * Doux((t - DISSOUT) / 0.6)
        if ech <= 0.03 or e.hn < 4 then return end
        local j = i - AILES - 1
        local file, m = j % TRESSES, floor(j / TRESSES)
        local s = (34 + m * PAS_TRAINEE) / 12 + 1
        if s + 2 > e.hn then return end
        local k = floor(s)
        local q = s - k
        local x, y, z = e.hx[k] + (e.hx[k + 1] - e.hx[k]) * q, e.hy[k] + (e.hy[k + 1] - e.hy[k]) * q, e.hz[k] + (e.hz[k + 1] - e.hz[k]) * q
        local fx, fy, fz = e.hx[k - 1] - e.hx[k + 2], e.hy[k - 1] - e.hy[k + 2], e.hz[k - 1] - e.hz[k + 2]
        local l = sqrt(fx * fx + fy * fy) + 1e-6
        local a = m * 1.05 + t * 2.4 + file * pi
        local ray = 13 + m * 2.5
        local c, d = cos(a) * ray, sin(a) * ray * 0.75
        P[1], P[2], P[3] = x - fy / l * c, y + fx / l * c, z + 38 + d
        P[4], P[5], P[6] = fx, fy, fz
        P[7], P[8], P[9] = -fy * 0.3 * cos(a) / l, fx * 0.3 * cos(a) / l, 1
        P[10], P[11] = ech * (1 - m * 0.11), 1
        return
    end
    -- la naissance : les vols quittent le corps dans l'ordre ou il se defait, des pieds au visage
    local rangd = (i * 7 % AILES) / AILES
    local nait = MUE_A + 0.05 + rangd * (MUE_B - MUE_A - 0.1)
    local x = t - nait
    if x <= 0 or (r0 > 0 and e.t0 + nait > r0) then return end
    local cy, sy = cos(e.cap), sin(e.cap)
    -- ils tournent autour d'elle et montent : une colonne vivante, de plus en plus large
    local a = i * 2.39996 + x * 4.6
    local ray = 9 + 52 * Doux(x / 0.9) + 14 * x
    local bx, by, bz = cos(a) * ray, sin(a) * ray, 6 + rangd * 58 + 58 * x
    -- au depart, la main droite : les premiers sortent de ce cote
    local main = (1 - rangd) * (1 - Doux(x / 0.5)) * 9
    bx, by = bx + sy * main, by - cy * main
    local fx, fy, fz = -sin(a), cos(a), 0.35
    local hx, hy, hz = cos(a) * 0.4, sin(a) * 0.4, 1
    local ech, miroir = 0.35 + 0.65 * Doux(x / 0.45), 1
    -- le papillon de papillons : dresse pour que ses ailes se voient de derriere, penche dans les virages
    local g = Doux((t - ENVOL - 0.10 - 0.30 * ((i * 5 % AILES) / AILES)) / 0.75)
    if g > 0 then
        local tang = rad(40) + e.cabre
        local ct, st, cr, sr = cos(tang), sin(tang), cos(e.roulis), sin(e.roulis)
        local ax, ay, az = cy * ct, sy * ct, st                  -- axe du corps, vers la tete
        local nx, ny, nz = -cy * st, -sy * st, ct                -- dessus
        local wx, wy, wz = sy, -cy, 0                            -- vers la droite
        -- roulis autour de l'axe du corps
        wx, wy, wz, nx, ny, nz = wx * cr + nx * sr, wy * cr + ny * sr, wz * cr + nz * sr, nx * cr - wx * sr, ny * cr - wy * sr, nz * cr - wz * sr
        local bat = cos(t * (0.95 + 0.5 * e.allure) * TAU)
        local ox, oy, oz = 0, 0, 54 - 5 * bat
        local gx, gy, gz, qx, qy, qz, ux, uy, uz = ox, oy, oz, ax, ay, az, nx, ny, nz
        local mir = 1
        -- l'envol : les ailes s'ouvrent moitie plus grandes, puis reviennent a leur taille
        local q = (t - ENVOL - 0.25) / 1.5
        local ouvre = q > 0 and q < 1 and 1 + 0.55 * sin(q * pi) or 1
        if i < AILES then
            local cote = i <= LOTS and 1 or -1
            local L = lots[cote == 1 and i or i - LOTS]
            -- les pointes suivent le mouvement en retard : l'aile se tord, elle ne claque pas comme une planche
            local phi = rad(12) + rad(34) * cos(t * (0.95 + 0.5 * e.allure) * TAU - L.a * 0.0085)
            local c, s = cos(phi), sin(phi)
            local vx, vy, vz = wx * cote * c + nx * s, wy * cote * c + ny * s, wz * cote * c + nz * s
            ux, uy, uz = nx * c - wx * cote * s, ny * c - wy * cote * s, nz * c - wz * cote * s
            -- une onde court du bord d'attaque vers l'arriere, forte au bord, nulle a la racine
            local onde = sin(t * 7.2 - L.b * 0.055 + L.a * 0.03) * 7.5 * (L.a / 97) ^ 1.5
            local la, lb = L.a * ouvre, L.b * ouvre
            gx, gy, gz = ox + vx * la + ax * lb + ux * onde, oy + vy * la + ay * lb + uy * onde, oz + vz * la + az * lb + uz * onde
            local ca, sa = cos(L.angle), sin(L.angle)
            qx, qy, qz = vx * ca + ax * sa, vy * ca + ay * sa, vz * ca + az * sa
            mir = -cote
        end
        bx, by, bz = bx + (gx - bx) * g, by + (gy - by) * g, bz + (gz - bz) * g
        fx, fy, fz = fx + (qx - fx) * g, fy + (qy - fy) * g, fz + (qz - fz) * g
        hx, hy, hz = hx + (ux - hx) * g, hy + (uy - hy) * g, hz + (uz - hz) * g
        ech = ech + (ouvre - ech) * g
        if g > 0.5 then miroir = mir end
    end
    -- le retour : trois rubans tournent autour d'elle et se referment, du visage aux pieds
    if r > 0 then
        local rang = floor((i - 1) / 3) / (AILES / 3)
        local lent = e.r1 - r0 >= 1
        local q = Doux((r - rang * 0.42) / 0.55)
        if q >= 0.98 then P[10] = 0 return end
        if q > 0 then
            local b = (i % 3) * TAU / 3 + e.cap + r * 7.5 + rang * 2.2
            local rr = lent and 135 - 124 * q ^ 0.8 or 60 - 50 * q
            local tx, ty, tz = cos(b) * rr, sin(b) * rr, (lent and 72 + 60 * (1 - q) or 72) - 62 * rang - 6 * q
            local p = Doux(q / 0.45)
            bx, by, bz = bx + (tx - bx) * p, by + (ty - by) * p, bz + (tz - bz) * p
            fx, fy, fz = fx + (-sin(b) - fx) * p, fy + (cos(b) - fy) * p, fz + (-0.15 - fz) * p
            hx, hy, hz = hx + (cos(b) * 0.5 - hx) * p, hy + (sin(b) * 0.5 - hy) * p, hz + (1 - hz) * p
            ech = ech * (1 - 0.75 * Doux((q - 0.45) / 0.5))
        end
    end
    P[1], P[2], P[3], P[4], P[5], P[6], P[7], P[8], P[9], P[10], P[11] = bx, by, bz, fx, fy, fz, hx, hy, hz, ech, miroir
end

if not CLIENT then return end

-- ── Client ──────────────────────────────────────────────────────────────────────────────────────────────────────────
local MAT = Material("slayn/arkaia/arkaia_zone_papillon/papillons")
local actifs = {}               -- [joueur] = true (tenu par ARK_FxScan)
local etats = {}                -- [joueur] = etat du rendu
N.etats = etats
local HAUTZ = Vector(0, 0, 1)

-- ── maillages, cuits a la premiere nuee, PAR_IMAGE a la fois ────────────────────────────────────────────────────────
local PAR_IMAGE = 8
local lots, bords, vols, tresses, fuite, lisere = nil, nil, {}, {}, {}, {}
local file, faits

local function Preparer()
    if file ~= nil then return end
    local Z = ARK_ZPAPILLON
    if not (Z and Z.Papillon and Z.Mailler) then return end
    file, faits = {}, 0
    local function Vol(pap, b)
        local t = {}
        for i = 1, #pap do Z.Papillon(t, pap[i], b) end
        return Z.Mailler(t)
    end
    local function Dire(f) file[#file + 1] = f end
    lots = N.Aile(Z)
    bords = N.Bords(lots)
    local corps, bord, epars = N.Corps(Z), N.Lisere(Z), N.Fuite(Z)
    for b = 1, Z.BATT do Dire(function() lisere[b] = Vol(bord, b) end) end
    for i = 1, LOTS do
        vols[i] = {}
        for b = 1, Z.BATT do Dire(function() vols[i][b] = Vol(lots[i].pap, b) end) end
    end
    for b = 1, Z.BATT do Dire(function() fuite[b] = Vol(epars, b) end) end
    vols[LOTS + 1] = {}
    for b = 1, Z.BATT do Dire(function() vols[LOTS + 1][b] = Vol(corps, b) end) end
    for g = 1, 2 do
        local pap = N.Tresse(Z, g)
        tresses[g] = {}
        for b = 1, Z.BATT do Dire(function() tresses[g][b] = Vol(pap, b) end) end
    end
    N.PreparerScene(Z, Dire, Vol)
end

local function Construire()
    if not file then return end
    for _ = 1, PAR_IMAGE do
        faits = faits + 1
        local f = file[faits]
        if not f then file = false return end
        f()
    end
end

-- ── le corps qui se defait ──────────────────────────────────────────────────────────────────────────────────────────
-- Le corps, la tete et les cheveux sont des modeles separes : chacun est dessine a travers le meme plan de coupe, par son
-- RenderOverride. Le dessin d'origine (visage, coiffure) est garde et rendu a la fin.
local proprio = setmetatable({}, { __mode = "k" })      -- [piece] = etat
local garde = setmetatable({}, { __mode = "k" })        -- [piece] = RenderOverride d'origine
local NORMALE = Vector()

local function Dessin(self, flags)
    local e = proprio[self]
    local avant = garde[self]
    if not e then
        self.RenderOverride = avant
        if avant then avant(self, flags) else self:DrawModel(flags) end
        return
    end
    if e.coupe >= 0.99 then return end
    if e.coupe <= 0.01 then
        if avant then avant(self, flags) else self:DrawModel(flags) end
        return
    end
    NORMALE:SetUnpacked(e.nx, e.ny, e.nz)
    local coupait = render.EnableClipping(true)
    render.PushCustomClipPlane(NORMALE, e.nd)
    -- protege : une erreur ici laisserait tout l'ecran coupe
    local ok, err
    if avant then ok, err = pcall(avant, self, flags) else ok, err = pcall(self.DrawModel, self, flags) end
    render.PopCustomClipPlane()
    render.EnableClipping(coupait)
    if not ok then ErrorNoHalt("[ArkNuee] " .. tostring(err) .. "\n") end
end

local function Couvrir(e, ent)
    if not IsValid(ent) then return end
    if ent.RenderOverride ~= Dessin then
        garde[ent] = ent.RenderOverride
        ent.RenderOverride = Dessin
    end
    proprio[ent] = e
end

local function Decouvrir(e)
    for ent, x in pairs(proprio) do
        if x == e then
            proprio[ent] = nil
            if IsValid(ent) and ent.RenderOverride == Dessin then ent.RenderOverride = garde[ent] end
            garde[ent] = nil
        end
    end
    for ent in pairs(e.armes) do
        if IsValid(ent) then ent:SetNoDraw(false) end
        e.armes[ent] = nil
    end
    if e.cosmetiques then
        e.cosmetiques = nil
        if IsValid(e.ply) then e.ply.ArkCosmetiquesCaches = nil end
    end
end

--- Une fois par image : la tete peut etre recreee a tout moment. Les enfants sont relus cinq fois par seconde.
local function Habiller(e, ply, now)
    Couvrir(e, ply)
    local tete = ply.ARKHead
    if IsValid(tete) then
        Couvrir(e, tete)
        Couvrir(e, tete.ArkCheveux)
    end
    if now >= e.enfants then
        e.enfants = now + 0.2
        for _, c in ipairs(ply:GetChildren()) do
            if IsValid(c) and not c:IsWeapon() and not c:IsPlayer() and c:IsEffectActive(EF_BONEMERGE) then Couvrir(e, c) end
        end
        local w = ply:GetActiveWeapon()
        if e.coupe > 0.3 and IsValid(w) and not e.armes[w] and not w:GetNoDraw() then
            e.armes[w] = true
            w:SetNoDraw(true)
        end
    end
    -- masque, chapeau, accessoires, arme de dos : ils partent quand la coupe les atteint
    local cache = e.coupe > 0.55
    if cache and not e.cosmetiques and not ply.ArkCosmetiquesCaches then
        e.cosmetiques = true
        ply.ArkCosmetiquesCaches = true
    elseif not cache and e.cosmetiques then
        e.cosmetiques = nil
        ply.ArkCosmetiquesCaches = nil
    end
end

-- en vol, plus rien du corps, ni de ce qui se dessine avec lui
hook.Add("PrePlayerDraw", "ArkNuee_Corps", function(ply)
    local e = etats[ply]
    if e and e.coupe >= 0.99 then return true end
end)

-- ── vie d'une nuee ──────────────────────────────────────────────────────────────────────────────────────────────────

local CORNIX, SOLS = "slayn/arkaia/arkaia_cornix/", "arkaia/details_20261030/"

local function Oublier(ply)
    local e = etats[ply]
    if not e then return end
    Decouvrir(e)
    etats[ply] = nil
end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool("ArkNuee", actifs, Preparer)
end

local function Naitre(ply, t0, now)
    local DEPART = N.SONS_DEPART
    local e = { ply = ply, t0 = t0, r0 = 0, r1 = 0, coupe = 0, cap = rad(ply:EyeAngles().y), cabre = 0, roulis = 0, allure = 0,
        hx = {}, hy = {}, hz = {}, px = {}, py = {}, pz = {}, hn = 0, enfants = 0, armes = {}, son = 1, vent = 0, graine = ply:EntIndex(),
        nx = 0, ny = 0, nz = 1, nd = 0, lum = 1, lumT = 0 }
    while DEPART[e.son] and DEPART[e.son][1] < now - t0 - 0.4 do e.son = e.son + 1 end
    etats[ply] = e
    return e
end

--- Le chemin parcouru, un point tous les 12 u, le plus recent en tete.
local MAX_PTS = 26
local function Suivre(e, p)
    local n = e.hn
    if n > 0 then
        local dx, dy, dz = p.x - e.px[1], p.y - e.py[1], p.z - e.pz[1]
        local d2 = dx * dx + dy * dy + dz * dz
        if d2 > 400 * 400 then e.hn, n = 0, 0
        elseif d2 < 144 then return end
        -- image lente : plusieurs points d'un coup, sinon la trainee s'etire
        local pas = n > 0 and min(MAX_PTS, floor(sqrt(d2) / 12)) or 0
        if pas > 0 then
            local ax, ay, az, q = e.px[1], e.py[1], e.pz[1], 12 / sqrt(d2)
            for k = min(MAX_PTS, n + pas), pas + 1, -1 do e.px[k], e.py[k], e.pz[k] = e.px[k - pas], e.py[k - pas], e.pz[k - pas] end
            for k = 1, pas do
                local s = (pas - k + 1) * q
                e.px[k], e.py[k], e.pz[k] = ax + dx * s, ay + dy * s, az + dz * s
            end
            e.hn = min(MAX_PTS, n + pas)
            return
        end
    end
    e.px[1], e.py[1], e.pz[1], e.hn = p.x, p.y, p.z, 1
end

local function Maj(ply, e, now, dt)
    local t = now - e.t0
    e.coupe = N.Coupe(e.t0, e.r0, e.r1, now)
    local vel = ply:GetVelocity()
    local vh = sqrt(vel.x * vel.x + vel.y * vel.y)
    local but = vh > 60 and math.atan2(vel.y, vel.x) or rad(ply:EyeAngles().y)
    if e.coupe < 0.98 then but = rad(ply:EyeAngles().y) end
    -- cap, roulis dans les virages, cabre devant un obstacle : tout est adouci, rien ne claque
    local d = (but - e.cap + pi) % TAU - pi
    local av = e.cap
    e.cap = e.cap + d * (1 - math.exp(-dt * 7))
    local tourne = dt > 0 and (e.cap - av) / dt or 0
    e.roulis = e.roulis + (math.Clamp(tourne * 0.32, -0.75, 0.75) - e.roulis) * (1 - math.exp(-dt * 4))
    e.cabre = e.cabre + (math.Clamp(vel.z / 480, -0.8, 1) * 0.5 - e.cabre) * (1 - math.exp(-dt * 6))
    e.allure = e.allure + (math.Clamp((vh - 120) / 260, 0, 1) - e.allure) * (1 - math.exp(-dt * 4))
    -- le plan de coupe : penche vers la main droite, il monte des pieds au visage
    local cy, sy = cos(e.cap), sin(e.cap)
    e.nx, e.ny, e.nz = -sy * 0.42, cy * 0.42, 0.907
    e.bas = -14 + (HAUT_COUPE + 14) * e.coupe
    -- les sons partent de la nuee et la suivent
    local s = N.SONS_DEPART[e.son]
    if s and t >= s[1] then
        e.son = e.son + 1
        if e.r0 == 0 then ply:EmitSound(s[2], s[3], s[4], s[5], CHAN_AUTO) end
    end
    if e.r0 == 0 and t > DISSOUT + 0.5 and now >= e.vent then
        e.vent = now + 1.45
        ply:EmitSound(CORNIX .. "cornix_rasemottes.wav", 74, 84 + (e.graine * 7 + floor(t)) % 9, 0.25 + 0.35 * e.allure, CHAN_AUTO)
    end
    if e.r0 > 0 and not e.rentre then
        e.rentre = true
        if e.vite and now - e.r0 < 0.6 then
            ply:EmitSound(CORNIX .. "cornix_dispersion.wav", 76, 128, 0.5, CHAN_AUTO)
            ply:EmitSound(SOLS .. "feuilles_douces.wav", 70, 104, 0.6, CHAN_AUTO)
        end
    end
end

hook.Add("Think", "ArkNuee", function()
    if next(actifs) == nil and next(etats) == nil then return end
    Construire()
    local now, dt = CurTime(), FrameTime()
    for ply in pairs(actifs) do
        if IsValid(ply) and not etats[ply] then
            local t0 = ply:GetNWFloat("ArkNueeT0", 0)
            if t0 > 0 and now - t0 < 60 then Naitre(ply, t0, now) end
        end
    end
    for ply, e in pairs(etats) do
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("ArkNuee", false) then
            Oublier(ply)
        else
            local t0 = ply:GetNWFloat("ArkNueeT0", 0)
            if t0 ~= e.t0 then
                Oublier(ply)
            else
                e.r0, e.r1 = ply:GetNWFloat("ArkNueeR0", 0), ply:GetNWFloat("ArkNueeR1", 0)
                if e.r1 < e.r0 then e.r1 = e.r0 + RETOUR end
                e.vite = e.r0 > 0 and e.r1 - e.r0 < 1
                Maj(ply, e, now, dt)
                N.Temps(ply, e, now)
                Habiller(e, ply, now)
                Suivre(e, ply:GetPos())
            end
        end
    end
end)

-- la camera recule un peu, le temps du vol : on voit la nuee entiere (chemin commun, cl_ark_camera.lua)
ARK_CAM_RECUL = ARK_CAM_RECUL or {}
ARK_CAM_RECUL.nuee_papillon = function(ply)
    local e = etats[ply]
    return e and e.r0 == 0 and e.coupe > 0.5 and 150 or 0
end

-- ── dessin ──────────────────────────────────────────────────────────────────────────────────────────────────────────
local M = Matrix()
N.M = M
local TEINTE, CENTRE = Vector(1, 1, 1), Vector()

local function Poser(x, y, z, fx, fy, fz, hx, hy, hz, s, miroir)
    local l = sqrt(fx * fx + fy * fy + fz * fz) + 1e-9
    fx, fy, fz = fx / l, fy / l, fz / l
    local cx, cy, cz = hy * fz - hz * fy, hz * fx - hx * fz, hx * fy - hy * fx
    l = sqrt(cx * cx + cy * cy + cz * cz)
    if l < 1e-4 then cx, cy, cz, l = -fy, fx, 0, max(1e-4, sqrt(fx * fx + fy * fy)) end
    cx, cy, cz = cx / l, cy / l, cz / l
    hx, hy, hz = fy * cz - fz * cy, fz * cx - fx * cz, fx * cy - fy * cx
    local m = s * miroir
    M:SetUnpacked(fx * s, cx * m, hx * s, x, fy * s, cy * m, hy * s, y, fz * s, cz * m, hz * s, z, 0, 0, 0, 1)
end

local function Montrer(im)
    cam.PushModelMatrix(M)
    im:Draw()
    cam.PopModelMatrix()
end
N.Poser, N.Montrer = Poser, Montrer

--- Un vol sur combien, a la distance de niveau `niv` (3 pres, 2, 1) pour la nuee de rang `rang`. La forme reste entiere
--- pour la plus proche.
function N.Part(rang, niv, petit)
    if niv <= 0 then return 0 end
    local pas = niv >= 2 and 1 or 2
    if petit or rang > 3 then pas = pas * 2 end
    return pas
end

hook.Add("PostDrawOpaqueRenderables", "ArkNuee", function(profondeur, ciel, ciel3d)
    if (next(etats) == nil and N.Souffles() == 0) or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    if not lots or MAT:IsError() then return end
    local LOD = ARK_SUIKO and ARK_SUIKO.LOD
    if not LOD then return end
    local now, reel, oeil, avant = CurTime(), RealTime(), EyePos(), EyeVector()
    local petit, rang = LOD.Petit(), 0
    for ply, e in pairs(etats) do
        if IsValid(ply) and not ply:IsDormant() then
            local o = ply:GetPos()
            local niv = LOD.Niveau(oeil, o, 120)
            if niv > 0 and LOD.EnVue(oeil, avant, o, 460) then
                rang = rang + 1
                if reel >= e.lumT then
                    e.lumT = reel + 0.4
                    CENTRE:SetUnpacked(o.x, o.y, o.z + 50)
                    local l = render.ComputeLighting(CENTRE, HAUTZ)
                    e.lum = min(1, 0.42 + (l.x + l.y + l.z) / 3 * 1.25)
                end
                TEINTE:SetUnpacked(e.lum, e.lum, e.lum)
                MAT:SetVector("$color", TEINTE)
                render.SetMaterial(MAT)
                for k = 1, e.hn do e.hx[k], e.hy[k], e.hz[k] = e.px[k] - o.x, e.py[k] - o.y, e.pz[k] - o.z end
                e.bords = bords
                local pas = N.Part(rang, niv, petit)
                for i = 1, N.VOLS do
                    if i % pas == 0 or i == AILES then
                        N.Placer(e, lots, i, now)
                        if P[10] > 0.03 then
                            local v = i > SUIVIS and fuite or i > AILES and tresses[i % 2 + 1] or i == AILES and vols[LOTS + 1] or vols[(i - 1) % LOTS + 1]
                            local im = v[floor(((now * CADENCE + i * 0.37) % 1) * 8) + 1]
                            if im then
                                Poser(o.x + P[1], o.y + P[2], o.z + P[3], P[4], P[5], P[6], P[7], P[8], P[9], P[10], P[11])
                                Montrer(im)
                            end
                        end
                    end
                end
                -- l'anneau de papillons sur la coupe du corps
                if e.coupe < 0.99 then
                    local im = lisere[floor((now * CADENCE % 1) * 8) + 1]
                    if im then
                        local a = now * 1.7
                        local large = 0.75 + 0.45 * sin(min(1, e.coupe * 1.1) * pi)
                        Poser(o.x, o.y, o.z + e.bas / e.nz, cos(a), sin(a), 0, e.nx, e.ny, e.nz, large, 1)
                        Montrer(im)
                    end
                end
                N.DessinerScene(ply, e, o, now, niv, petit or rang > 2)
                N.DessinerVent(e, o, now, rang > 2 and 1 or niv)
            end
        end
    end
    if N.Souffles() > 0 then
        render.SetMaterial(MAT)
        N.DessinerSouffles(now, oeil, avant, LOD, false)
        N.DessinerSouffles(now, oeil, avant, LOD, true)
    end
end)

-- le plan de coupe suit la position dessinee : pose juste avant le dessin des joueurs
hook.Add("PreDrawOpaqueRenderables", "ArkNuee_Plan", function()
    for ply, e in pairs(etats) do
        if IsValid(ply) and e.bas then
            local o = ply:GetPos()
            e.nd = o.x * e.nx + o.y * e.ny + (o.z + e.bas / e.nz) * e.nz
        end
    end
end)

