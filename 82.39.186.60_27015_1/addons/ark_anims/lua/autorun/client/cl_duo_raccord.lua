-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_duo_raccord.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── DUOS : RACCORD DES MAINS ENTRE DEUX TAILLES (client) ─────────────────────
--
--  Les animations sont faites pour deux personnes de même taille. Dès que les tailles diffèrent, la distance réglée par
--  le serveur ne suffit plus : la main du grand passe au-dessus de celle du petit. Pendant un contact, on recalcule donc
--  le bras (épaule, coude, main) pour que la main arrive où elle doit :
--    main contre main : chacun fait la moitié du chemin, ou moins s'il a le bras trop court ;
--    main sur un os   : la main suit l'épaule, la nuque ou le poignet de l'autre, à sa taille à lui.
--  L'écart voulu entre la main et sa cible se lit à chaque image dans les deux poses ramenées à taille 1 : une main qui
--  tape dans le dos continue de taper. À tailles égales, la correction est nulle : on voit l'animation telle quelle.
--  Le bras change aussi avec la tenue (de 20 à 24 u à taille 1) : cet écart se lit avec les bras des deux persos sur
--  lesquels les animations sont réglées, jamais avec ceux de la tenue portée.
--
--  Le calcul se fait dans BuildBonePositions, posé sur les deux joueurs le temps de la séance et seulement pour un duo
--  qui déclare des contacts. La main garde son orientation : la paume reste contre la paume.

local D = ARK_DUO
if not D then return end

local cvRaccord = CreateClientConVar("ark_duo_raccord", "1", false, false, "0 = duos sans raccord des mains (comparaison)", 0, 1)

local PORTEE = 700        -- u : au-delà, l'écart ne se voit pas
local ALLONGE = 0.985     -- part du bras utilisable (jamais tendu à fond : le coude claquerait)
local ERREUR = 45         -- u : au-delà, les deux ne sont pas en place, on ne corrige rien
-- bras, avant-bras et main (jusqu'aux phalanges) de A et de B, à taille 1, dans les réglages
D.BRAS = { { 10.76, 10.56, 3.61 }, { 10.76, 11.22, 3.82 } }

local sqrt, min, max, abs = math.sqrt, math.min, math.max, math.abs
local Lisse = D.Lisse
local FrameNumber = FrameNumber

-- ── os d'un bras, par modèle ──────────────────────────────────────────────
-- pour chaque côté : épaule, coude, main, et les os à emmener avec chacun
local squelettes = {}
local function Squelette(ent)
    local mdl = ent:GetModel() or ""
    local q = squelettes[mdl]
    if q ~= nil then return q end
    q = { os = {} }
    for _, c in ipairs({ "R", "L" }) do
        local S = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_UpperArm")
        local E = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_Forearm")
        local H = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_Hand")
        if S and E and H then
            local K = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_Finger2")
            local b = { S = S, E = E, H = H, K = K, bras = {}, avant = {}, main = {} }
            for i = 0, ent:GetBoneCount() - 1 do
                local p, garde = i, 0
                while p and p >= 0 and garde < 64 do
                    if p == H then b.main[#b.main + 1] = i break end
                    if p == E then b.avant[#b.avant + 1] = i break end
                    if p == S then b.bras[#b.bras + 1] = i break end
                    p, garde = ent:GetBoneParent(p), garde + 1
                end
            end
            q[c] = b
        end
    end
    squelettes[mdl] = q
    return q
end

local function Os(ent, q, nom)
    local i = q.os[nom]
    if i == nil then
        i = ent:LookupBone(nom) or false
        q.os[nom] = i
    end
    return i
end

-- ── calcul du bras ────────────────────────────────────────────────────────
-- rotation la plus courte qui amène la direction a sur la direction b (unitaires), puis E vers F : matrice 4x4
local mRot = Matrix()
local function Rotation(ax, ay, az, bx, by, bz, ex, ey, ez, fx, fy, fz)
    local c = ax * bx + ay * by + az * bz
    if c < -0.95 then return nil end
    local vx, vy, vz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
    local k = 1 / (1 + c)
    local r11, r12, r13 = c + vx * vx * k, vx * vy * k - vz, vx * vz * k + vy
    local r21, r22, r23 = vy * vx * k + vz, c + vy * vy * k, vy * vz * k - vx
    local r31, r32, r33 = vz * vx * k - vy, vz * vy * k + vx, c + vz * vz * k
    mRot:SetUnpacked(
        r11, r12, r13, fx - (r11 * ex + r12 * ey + r13 * ez),
        r21, r22, r23, fy - (r21 * ex + r22 * ey + r23 * ez),
        r31, r32, r33, fz - (r31 * ex + r32 * ey + r33 * ez),
        0, 0, 0, 1)
    return mRot
end

--- Coude et main d'un bras dont la main doit aller en (gx, gy, gz). Le coude reste du côté où l'animation l'a mis.
--- Rend ex, ey, ez, hx, hy, hz.
function D.Bras(sx, sy, sz, ex, ey, ez, hx, hy, hz, gx, gy, gz)
    local ux, uy, uz = ex - sx, ey - sy, ez - sz
    local l1 = sqrt(ux * ux + uy * uy + uz * uz)
    local wx, wy, wz = hx - ex, hy - ey, hz - ez
    local l2 = sqrt(wx * wx + wy * wy + wz * wz)
    local nx, ny, nz = gx - sx, gy - sy, gz - sz
    local dist = sqrt(nx * nx + ny * ny + nz * nz)
    if l1 < 0.1 or l2 < 0.1 or dist < 0.1 then return nil end
    nx, ny, nz = nx / dist, ny / dist, nz / dist
    -- jamais plus tendu que ce que fait déjà l'animation, ou que l'allonge permise
    local dx, dy, dz = hx - sx, hy - sy, hz - sz
    local brut = sqrt(dx * dx + dy * dy + dz * dz)
    dist = min(dist, max(brut, (l1 + l2) * ALLONGE))
    dist = max(dist, abs(l1 - l2) + 0.5)
    -- côté du coude : la part de (coude - épaule) perpendiculaire à la nouvelle direction
    local p = ux * nx + uy * ny + uz * nz
    local cx, cy, cz = ux - nx * p, uy - ny * p, uz - nz * p
    local c = sqrt(cx * cx + cy * cy + cz * cz)
    if c < 0.01 then
        cx, cy, cz, c = 0, 0, -1, 1
        p = -nz
        cx, cy, cz = -nx * p, -ny * p, -1 - nz * p
        c = sqrt(cx * cx + cy * cy + cz * cz)
        if c < 0.01 then return nil end
    end
    local le = (l1 * l1 + dist * dist - l2 * l2) / (2 * dist)
    local h = sqrt(max(0, l1 * l1 - le * le)) / c
    return sx + nx * le + cx * h, sy + ny * le + cy * h, sz + nz * le + cz * h,
        sx + nx * dist, sy + ny * dist, sz + nz * dist
end

local function Poser(ent, liste, R)
    for i = 1, #liste do
        local m = ent:GetBoneMatrix(liste[i])
        if m then ent:SetBoneMatrix(liste[i], R * m) end
    end
end

local function Plier(ent, b, gx, gy, gz)
    local mS, mE, mH = ent:GetBoneMatrix(b.S), ent:GetBoneMatrix(b.E), ent:GetBoneMatrix(b.H)
    if not (mS and mE and mH) then return end
    local S, E, H = mS:GetTranslation(), mE:GetTranslation(), mH:GetTranslation()
    local sx, sy, sz, ex, ey, ez, hx, hy, hz = S.x, S.y, S.z, E.x, E.y, E.z, H.x, H.y, H.z
    local fx, fy, fz, ix, iy, iz = D.Bras(sx, sy, sz, ex, ey, ez, hx, hy, hz, gx, gy, gz)
    if not fx then return end
    local l1 = sqrt((ex - sx) ^ 2 + (ey - sy) ^ 2 + (ez - sz) ^ 2)
    local l2 = sqrt((hx - ex) ^ 2 + (hy - ey) ^ 2 + (hz - ez) ^ 2)
    local R = Rotation((ex - sx) / l1, (ey - sy) / l1, (ez - sz) / l1, (fx - sx) / l1, (fy - sy) / l1, (fz - sz) / l1,
        sx, sy, sz, sx, sy, sz)
    if not R then return end
    Poser(ent, b.bras, R)
    R = Rotation((hx - ex) / l2, (hy - ey) / l2, (hz - ez) / l2, (ix - fx) / l2, (iy - fy) / l2, (iz - fz) / l2,
        ex, ey, ez, fx, fy, fz)
    if R then Poser(ent, b.avant, R) end
    -- la main est seulement déplacée : son orientation reste celle de l'animation
    R = Rotation(1, 0, 0, 1, 0, 0, hx, hy, hz, ix, iy, iz)
    Poser(ent, b.main, R)
end

-- ── poids des contacts ────────────────────────────────────────────────────
--- Force d'un contact à l'instant x de la phase ph (0 à 1).
function D.PoidsContact(c, ph, x, duree)
    if c.ph ~= ph then return 0 end
    local t0, t1 = c.t0 or 0, c.t1 or duree
    local m0, m1 = c.m0 or 0, c.m1 or 0
    if x < t0 then return m0 > 0 and Lisse((x - t0 + m0) / m0) or 0 end
    if x > t1 then return m1 > 0 and 1 - Lisse((x - t1) / m1) or 0 end
    return 1
end

-- ── relevés bruts ─────────────────────────────────────────────────────────
-- Les os de l'un sont calculés avant ou après ceux de l'autre : chacun note les siens AVANT correction, et lit les
-- derniers notés par l'autre (au pire ceux de l'image précédente, sur des mains presque immobiles).
local function Noter(t, cle, v)
    local e = t[cle]
    if not e then e = {} t[cle] = e end
    e[1], e[2], e[3], e[4] = v.x, v.y, v.z, FrameNumber()
end

local function NoterOs(t, cle, ent, os, axe)
    local m = ent:GetBoneMatrix(os)
    if not m then return end
    Noter(t, cle, m:GetTranslation())
    if axe then
        -- la matrice porte la taille du joueur : son axe n'est pas unitaire
        local e, v = t[cle], m:GetForward()
        local l = sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
        e[5], e[6], e[7] = v.x / l, v.y / l, v.z / l
    end
end

-- le poignet là où il serait pour que les phalanges arrivent comme avec le bras des réglages, dans la même pose
local REGLEE = { R = "RH", L = "LH" }
local function NoterReglee(t, cote, ent, b, bras, taille)
    local mS, mE, mH = ent:GetBoneMatrix(b.S), ent:GetBoneMatrix(b.E), ent:GetBoneMatrix(b.H)
    if not (mS and mE and mH) then return end
    local S, E, H = mS:GetTranslation(), mE:GetTranslation(), mH:GetTranslation()
    local l1, l2 = E:Distance(S), H:Distance(E)
    local k1, k2 = 1, 1
    if l1 > 0.1 and l2 > 0.1 then k1, k2 = bras[1] * taille / l1, bras[2] * taille / l2 end
    local e = t[REGLEE[cote]]
    if not e then e = {} t[REGLEE[cote]] = e end
    e[1] = S.x + (E.x - S.x) * k1 + (H.x - E.x) * k2
    e[2] = S.y + (E.y - S.y) * k1 + (H.y - E.y) * k2
    e[3] = S.z + (E.z - S.z) * k1 + (H.z - E.z) * k2
    e[4] = FrameNumber()
    local mK = b.K and ent:GetBoneMatrix(b.K)
    if not mK then return end
    local K = mK:GetTranslation()
    local l3 = K:Distance(H)
    if l3 < 0.1 then return end
    local k3 = bras[3] * taille / l3 - 1
    e[1], e[2], e[3] = e[1] + (K.x - H.x) * k3, e[2] + (K.y - H.y) * k3, e[3] + (K.z - H.z) * k3
end

-- le vecteur (x, y, z) tourné comme un os passé de la direction de o à celle de f
local function Suivre(o, f, x, y, z)
    local ax, ay, az, bx, by, bz = o[5], o[6], o[7], f[5], f[6], f[7]
    local c = ax * bx + ay * by + az * bz
    if c > 0.9999 or c < -0.95 then return x, y, z end
    local vx, vy, vz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
    local k = (vx * x + vy * y + vz * z) / (1 + c)
    return c * x + vy * z - vz * y + vx * k, c * y + vz * x - vx * z + vy * k, c * z + vx * y - vy * x + vz * k
end

local function Lire(t, cle)
    local e = t[cle]
    if e and FrameNumber() - e[4] <= 2 then return e end
end

-- écart voulu entre un point de A et un point de B (B moins A, monde, taille 1), lu dans les deux poses du moment ;
-- `cale` le retouche (avant, droite, haut, vus de A) quand l'animation laisse les mains loin l'une de l'autre
local function Ecart(s, pa, pb, cale)
    local oa, ob = Lire(s.brut[1], "O"), Lire(s.brut[2], "O")
    if not (oa and ob) then return nil end
    local ta, tb = s.taille[1], s.taille[2]
    local x, y, z = s.versX + (pb[1] - ob[1]) / tb - (pa[1] - oa[1]) / ta,
        s.versY + (pb[2] - ob[2]) / tb - (pa[2] - oa[2]) / ta,
        (pb[3] - ob[3]) / tb - (pa[3] - oa[3]) / ta
    if not cale then return x, y, z end
    return x + cale[1] * s.axeX + cale[2] * s.axeY, y + cale[1] * s.axeY - cale[2] * s.axeX, z + cale[3]
end

-- ramène le point p à portée de l'épaule
local function Portee(p, S, l)
    local dx, dy, dz = p[1] - S[1], p[2] - S[2], p[3] - S[3]
    local dist = sqrt(dx * dx + dy * dy + dz * dz)
    if dist <= l or dist < 0.01 then return end
    local k = l / dist
    p[1], p[2], p[3] = S[1] + dx * k, S[2] + dy * k, S[3] + dz * k
end

local qa, qb = {}, {}
--- Où vont les deux mains d'un contact paume contre paume : au milieu, puis ramenées à portée de chaque bras.
--- HA, HB mains ; SA, SB épaules ; la, lb allonges ; (ex, ey, ez) = main de B moins main de A, voulu.
--- Rend deux points (tables réemployées).
function D.Rejoindre(HA, HB, SA, SB, la, lb, ex, ey, ez)
    for c = 1, 3 do
        local e = c == 1 and ex or (c == 2 and ey or ez)
        qa[c] = (HA[c] + HB[c] - e) * 0.5
    end
    for _ = 1, 6 do
        Portee(qa, SA, la)
        qb[1], qb[2], qb[3] = qa[1] + ex, qa[2] + ey, qa[3] + ez
        Portee(qb, SB, lb)
        qa[1], qa[2], qa[3] = qb[1] - ex, qb[2] - ey, qb[3] - ez
    end
    Portee(qa, SA, la)
    return qa, qb
end

local function Longueur(b, ent)
    local mS, mE, mH = ent:GetBoneMatrix(b.S), ent:GetBoneMatrix(b.E), ent:GetBoneMatrix(b.H)
    if not (mS and mE and mH) then return nil end
    local E = mE:GetTranslation()
    return E:Distance(mS:GetTranslation()) + E:Distance(mH:GetTranslation())
end

local but = { R = {}, L = {} }
local EPAULE = { R = "RS", L = "LS" }
local function Corriger(s, r, ent)
    local q = Squelette(ent)
    local contacts = s.d.contacts
    local moi, lui, taille = s.brut[r], s.brut[3 - r], s.taille
    local role = r == 1 and "a" or "b"

    -- 1. mes os, avant toute correction
    Noter(moi, "O", ent:GetPos())
    for k = 1, #contacts do
        if s.poids[k] > 0 then
            local c = contacts[k]
            local cote = c.main and c.r == role and c.main or (not c.main and (r == 1 and c.a or c.b))
            if cote and q[cote] then
                NoterOs(moi, cote, ent, q[cote].H)
                NoterOs(moi, EPAULE[cote], ent, q[cote].S)
                NoterReglee(moi, cote, ent, q[cote], D.BRAS[r], taille[r])
                s.allonge[r] = Longueur(q[cote], ent) or s.allonge[r]
            elseif c.main then
                local os = Os(ent, q, c.os)
                if os then NoterOs(moi, c.os, ent, os, true) end
            end
        end
    end

    -- 2. où mes mains doivent aller (somme des contacts, chacun à son poids)
    but.R.n, but.L.n = 0, 0
    for k = 1, #contacts do
        local w = s.poids[k]
        if w > 0 then
            local c = contacts[k]
            local cote, H, gx, gy, gz
            if c.main then
                if c.r == role then
                    cote = c.main
                    H = Lire(moi, cote)
                    local o, h = Lire(lui, c.os), Lire(moi, REGLEE[cote])
                    if H and h and o then
                        local ex, ey, ez = Ecart(s, r == 1 and h or o, r == 1 and o or h, c.cale)
                        if ex then
                            local t = r == 1 and -taille[2] or taille[1]      -- main moins os, à la taille de l'autre
                            -- l'os là où il est vraiment : un bras que l'autre vient lui-même de corriger a bougé et
                            -- tourné, la main qui le tient tourne avec lui
                            local f = Lire(s.final[3 - r], c.os)
                            if f then ex, ey, ez = Suivre(o, f, ex, ey, ez) else f = o end
                            gx, gy = f[1] + ex * t, f[2] + ey * t
                            -- `haut` : le petit ne lève les bras qu'en partie (il serre à la taille) ; le grand, lui, descend
                            local monte = f[3] + ez * t - H[3]
                            gz = H[3] + monte * (monte > 0 and c.haut or 1)
                        end
                    end
                end
            else
                cote = r == 1 and c.a or c.b
                H = Lire(moi, cote)
                local HA, HB = Lire(s.brut[1], c.a), Lire(s.brut[2], c.b)
                local SA, SB = Lire(s.brut[1], EPAULE[c.a]), Lire(s.brut[2], EPAULE[c.b])
                local ha, hb = Lire(s.brut[1], REGLEE[c.a]), Lire(s.brut[2], REGLEE[c.b])
                if HA and HB and SA and SB and ha and hb and s.allonge[1] and s.allonge[2] then
                    local ex, ey, ez = Ecart(s, ha, hb, c.cale)
                    if ex then
                        local t = (taille[1] + taille[2]) * 0.5
                        local pa, pb = D.Rejoindre(HA, HB, SA, SB, s.allonge[1] * ALLONGE, s.allonge[2] * ALLONGE, ex * t, ey * t, ez * t)
                        local p = r == 1 and pa or pb
                        gx, gy, gz = p[1], p[2], p[3]
                    end
                end
            end
            if gx and H then
                local dx, dy, dz = gx - H[1], gy - H[2], gz - H[3]
                if dx * dx + dy * dy + dz * dz < ERREUR * ERREUR then
                    local b = but[cote]
                    if b.n == 0 then b[1], b[2], b[3] = H[1], H[2], H[3] end
                    b.n = b.n + 1
                    b[1], b[2], b[3] = b[1] + dx * w, b[2] + dy * w, b[3] + dz * w
                end
            end
        end
    end
    if but.R.n > 0 and q.R then Plier(ent, q.R, but.R[1], but.R[2], but.R[3]) end
    if but.L.n > 0 and q.L then Plier(ent, q.L, but.L[1], but.L[2], but.L[3]) end

    -- 3. mes os que l'autre tient, une fois mes bras corrigés
    for k = 1, #contacts do
        local c = contacts[k]
        if s.poids[k] > 0 and c.main and c.r ~= role then
            local os = Os(ent, q, c.os)
            if os then NoterOs(s.final[r], c.os, ent, os, true) end
        end
    end
end

-- ── pose et retrait ───────────────────────────────────────────────────────
local averti = false
local function Attacher(s, r, p)
    s.rappel[r] = p:AddCallback("BuildBonePositions", function(ent)
        if s.libre or not s.actif then return end
        local ok, err = pcall(Corriger, s, r, ent)
        if not ok and not averti then
            averti = true
            ErrorNoHalt("[Duo] raccord des mains : " .. tostring(err) .. "\n")
        end
    end)
    s.sur[r] = p
end

function D.Detacher(s)
    if not s.rappel then return end
    for r = 1, 2 do
        if s.rappel[r] and IsValid(s.sur[r]) then s.sur[r]:RemoveCallback("BuildBonePositions", s.rappel[r]) end
    end
    s.rappel, s.actif = nil, false
end

--- Une fois par image : force de chaque contact, et pose du calcul sur les deux joueurs.
function D.Raccords(s, ph, x, duree)
    local contacts = s.d.contacts
    if not contacts then return end
    if not s.rappel then
        local sens = D.SENS[s.d.sens] or D.SENS.face
        local axe = math.rad(s.cap[1] - sens[1])
        s.axeX, s.axeY = math.cos(axe), math.sin(axe)
        -- de l'origine de A à celle de B, à taille 1 (`cote` : B vers la droite de A)
        local loin, droite = s.d.dA + s.d.dB, s.d.cote or 0
        s.versX, s.versY = loin * s.axeX + droite * s.axeY, loin * s.axeY - droite * s.axeX
        s.rappel, s.sur, s.poids, s.allonge, s.taille = {}, {}, {}, {}, { 1, 1 }
        s.brut, s.final = { {}, {} }, { {}, {} }
    end
    local un = false
    for k = 1, #contacts do
        local w = ph and D.PoidsContact(contacts[k], ph, x, duree) or 0
        s.poids[k] = w
        if w > 0 then un = true end
    end
    local a, b = s.j[1], s.j[2]
    s.actif = un and cvRaccord:GetBool() and IsValid(a) and IsValid(b) and (s.apercu
        or not a:IsDormant() and not b:IsDormant() and EyePos():DistToSqr(a:GetPos()) < PORTEE * PORTEE)
    if not s.actif then return end
    for r = 1, 2 do
        local p = s.j[r]
        s.taille[r] = D.Taille(p)
        if s.sur[r] ~= p then Attacher(s, r, p) end
    end
end

