-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/cl_roulette.lua
--[[
    Roulette, côté joueur : plateau qui tourne, bille, jetons posés sur le tapis, panneau des derniers numéros, vue de près.
    La bille est calculée à l'envers depuis la case tirée par le serveur : elle finit toujours dessus, pour tout le monde en même temps.
    Le plateau, la bille, le panneau et les jetons sont gardés en mémoire : trois à cinq dessins par table, et rien à calculer quand rien ne bouge.
]]
local V = SunsetCasinoBati
local J = V.RL
local NET = "SunsetCasino.Roulette"
local CHEMIN = "models/sunseteasy/casino/"
local PLANCHE, PLEINE, ROUE = Material(CHEMIN .. "cartes_jeu"), Material(CHEMIN .. "jetons_jeu"), Material(CHEMIN .. "roulette_jeu")
local OMBRE, DESSUS, TRANCHE, BLANC, ROND = 53, 54, 60, 66, 67 -- cases de la planche (_outils/casino/jeux_cartes.py)
local Z, CX, CY = V.TapisZ, 32, 1 -- hauteur du tapis, centre de la roue (repère de la table)
local LR, LV, LB = 228, 220, 202 -- lumière de la salle
local sin, cos, rad, floor, min, max, pi = math.sin, math.cos, math.rad, math.floor, math.min, math.max, math.pi
local G = V.TapisRL

V.RoulettesVues = V.RoulettesVues or {} -- numéro -> { etat, suite (derniers numéros), dessins... }
local R = V.RoulettesVues
for i = 1, #V.TablesRL do
    R[i] = R[i] or { i = i, suite = {} }
    R[i].neuf = true
end
local ecran, iJeton = nil, 1

local function son(nom, i, fort, hauteur, x) sound.Play("sunseteasy_casino/" .. nom .. ".wav", V.RLT:Monde(i, x or -10, 4, 40), 62, hauteur or 100, fort) end

-- ------------------------------------------------------------ plateau et bille (angles dans le repère de la table, vus de dessus)
local TOUR, CASE = 2 * pi, 2 * pi / 37
local VITESSE = rad(32) -- le plateau tourne toujours, dans l'autre sens que la bille
local LANCE, BORD, CAPTE, POSE = .35, 6, 7.5, 8.6 -- secondes après la fermeture : bille lancée, elle quitte la piste, touche les cases, ne bouge plus
local V0, V1 = TOUR * 1.55, TOUR * .30 -- vitesse au départ et à la fin de la piste
local RANG = {}
for k, n in ipairs(V.SuiteRL) do RANG[n] = k - 1 end

function V.RotorRL(t) return t * VITESSE % TOUR end
local function pente(r) -- hauteur du centre de la bille posée à cette distance du centre
    if r > 12.35 then return .92 + (r - 12.35) * .5455 end
    return .52 + max(0, r - 10.2) * .186
end
local SAUTS = { { .50, 8, 4, 11.3, 9.7, 1.7 }, { .35, 4, 1, 9.7, 9, .9 }, { .25, 1, 0, 9, 8.7, .35 } } -- durée, cases restantes avant et après, rayon avant et après, hauteur
-- angle, rayon, hauteur de la bille à l'heure t ; t0 : fermeture des mises
function V.BilleRL(n, t0, t)
    local but = pi / 2 - RANG[n] * CASE
    local d = t0 and t - t0 or POSE
    if d >= CAPTE then -- elle saute de case en case, emportée par le plateau
        d = d - CAPTE
        for _, s in ipairs(SAUTS) do
            if d < s[1] then
                local q = d / s[1]
                local z0 = s[4] > 11 and pente(s[4]) or -.28
                return but + V.RotorRL(t) + (s[2] + (s[3] - s[2]) * q) * CASE, s[4] + (s[5] - s[4]) * q, z0 + (-.28 - z0) * q + s[6] * sin(q * pi)
            end
            d = d - s[1]
        end
        return but + V.RotorRL(t), 8.7, -.28
    end
    d = max(d, LANCE)
    local s, D = CAPTE - d, CAPTE - LANCE
    local a = but + V.RotorRL(t0 + CAPTE) + SAUTS[1][2] * CASE + V1 * s + (V0 - V1) * s * (s / D) ^ 1.3 / 2.3
    if d < BORD then return a, 15.7, pente(15.7) end
    local q = (d - BORD) / (CAPTE - BORD)
    local r = 15.7 - 4.4 * q ^ 1.6
    local choc = max(0, 1 - math.abs(r - 14.2) / .7) -- elle tape un losange
    return a, r, pente(r) + .55 * sin(choc * pi / 2)
end

-- ------------------------------------------------------------ fabrication des dessins
local function figer(ancien, remplir)
    if ancien then ancien:Destroy() end
    local t, q = {}, {}
    remplir(function(p, u, v, r, g, b, a)
        q[#q + 1] = { pos = p, u = u, v = v, color = Color(r, g, b, a) }
        if #q == 4 then
            for _, k in ipairs({ 1, 2, 3, 1, 3, 4 }) do t[#t + 1] = q[k] end
            q = {}
        end
    end)
    if #t == 0 then return end
    local m = Mesh()
    m:BuildFromTriangles(t)
    return m
end
local function direct(p, u, v, r, g, b, a)
    mesh.Position(p)
    mesh.TexCoord(0, u, v)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end

-- Texture du plateau (_outils/casino/jeux_roue.py) : la roue à gauche, des cases de 128 à droite
local function surRoue(x, y) return .25 + x / 49.4, .5 - y / 24.7 end
local function petite(k, u, v) return (1024 + k % 8 * 128 + 4 + u * 120) / 2048, (floor(k / 8) * 128 + 4 + v * 120) / 1024 end
local OR = 37
local function boule(S, x, y, z, r, n, rangs, k)
    local u, v = petite(k, .5, .5)
    local function point(i, j)
        local a, b = i / n * TOUR, (j / rangs - .5) * pi
        local nx, ny, nz = cos(a) * cos(b), sin(a) * cos(b), sin(b)
        local f = max(.32, min(1.08, .70 + .34 * nz + .16 * nx))
        S(Vector(x + nx * r, y + ny * r, z + nz * r), u, v, min(255, 246 * f), min(255, 240 * f), min(255, 226 * f), 255)
    end
    for i = 0, n - 1 do
        for j = 0, rangs - 1 do point(i, j) point(i + 1, j) point(i + 1, j + 1) point(i, j + 1) end
    end
end

local function plateau(S)
    local N = 37
    local function anneau(r0, z0, r1, z1, f, k) -- f : lumière ; k : case de la texture (sinon la roue vue de dessus)
        for j = 0, N - 1 do
            local a, b = pi / 2 + (j + .5) * CASE, pi / 2 + (j + 1.5) * CASE -- les traits entre les numéros tombent sur les coins
            for _, q in ipairs({ { a, r0, z0 }, { b, r0, z0 }, { b, r1, z1 }, { a, r1, z1 } }) do
                local x, y = q[2] * cos(q[1]), q[2] * sin(q[1])
                local u, v
                if k then u, v = petite(k, .5, q[2] == r0 and .15 or .7) else u, v = surRoue(x, y) end
                S(Vector(x, y, q[3]), u, v, min(255, LR * f), min(255, LV * f), min(255, LB * f), 255)
            end
        end
    end
    anneau(12.32, .42, 10.2, .10, 1) -- numéros
    anneau(10.2, .10, 10.2, -.66, .5)
    anneau(10.2, -.66, 7.5, -.74, .95) -- cases
    anneau(7.5, -.74, 7.5, .30, .62, OR)
    anneau(7.5, .30, 7.1, .34, 1.05, OR)
    anneau(7.1, .34, 4.6, 1.02, 1) -- cône
    anneau(4.6, 1.02, 2.2, 1.55, 1.08)
    N = 12 -- tourelle
    local vieux = CASE
    CASE = TOUR / N
    anneau(2.2, 1.55, 1.7, 2.1, .8, OR)
    anneau(1.7, 2.1, .75, 2.5, 1.05, OR)
    anneau(.75, 2.5, .6, 3.5, .7, OR)
    anneau(.6, 3.5, 1.05, 3.9, .85, OR)
    anneau(1.05, 3.9, .5, 4.5, 1.1, OR)
    anneau(.5, 4.5, 0, 4.62, 1.12, OR)
    CASE = vieux
    local u, v = petite(OR, .5, .3)
    local function quad(p1, p2, p3, p4, f) for _, p in ipairs({ p1, p2, p3, p4 }) do S(p, u, v, min(255, LR * f), min(255, LV * f), min(255, LB * f), 255) end end
    local function rayon(a, e) -- un point du rayon d'angle a
        local c, s = cos(a), sin(a)
        return function(r, o, z) return Vector(c * r - s * o * e, s * r + c * o * e, z) end
    end
    for k = 0, 36 do -- cloisons entre les cases
        local p = rayon(pi / 2 + (k + .5) * CASE, .055)
        quad(p(10.2, -1, .14), p(10.2, 1, .14), p(7.45, 1, .2), p(7.45, -1, .2), 1.1)
        quad(p(10.2, -1, .14), p(7.45, -1, .2), p(7.45, -1, -.74), p(10.2, -1, -.66), .62)
        quad(p(10.2, 1, .14), p(7.45, 1, .2), p(7.45, 1, -.74), p(10.2, 1, -.66), .72)
    end
    for k = 0, 3 do -- les quatre bras
        local p = rayon(k * pi / 2 + .4, .17)
        quad(p(.5, -1, 3.3), p(3, -1, 3.3), p(3, 1, 3.3), p(.5, 1, 3.3), 1.15)
        quad(p(.5, -1, 3.3), p(3, -1, 3.3), p(3, -1, 2.95), p(.5, -1, 2.95), .7)
        quad(p(.5, 1, 3.3), p(3, 1, 3.3), p(3, 1, 2.95), p(.5, 1, 2.95), .8)
        local b = p(3.1, 0, 3.12)
        boule(S, b.x, b.y, b.z, .42, 8, 5, OR)
    end
end

local ti -- la table en cours de dessin
local function monde(x, y, z) return V.RLT:Monde(ti, x, y, z) end
local function uv(k, u, v) return (k % 16 * 128 + 2 + u * 124) / 2048, (floor(k / 16) * 204 + 2 + v * 200) / 1024 end

-- Panneau des derniers numéros, sur ses deux faces
local PX, PY = 49.5, -28.4
local function panneau(S, L)
    for _, s in ipairs({ 1, -1 }) do
        local function tuile(k, x, z, c, f) -- x vers la droite de celui qui lit, depuis le milieu
            local y = PY + (1.45 + (k == 39 and .05 or .1)) * s
            for _, q in ipairs({ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }) do
                local u, v = petite(k, q[1], q[2])
                S(monde(PX - s * (x + (q[1] - .5) * c), y, z + (.5 - q[2]) * (k == 39 and 26.6 or c)), u, v, 255 * f, 255 * f, 255 * f, 255)
            end
        end
        tuile(39, 0, 60.4, 9.4, 1)
        if L[1] then tuile(L[1], 0, 69.4, 6.4, 1) end
        for k = 2, min(8, #L) do -- rouge à gauche, noir à droite, zéro au milieu
            local n = L[k]
            tuile(n, n == 0 and 0 or V.RougesRL[n] and -2.3 or 2.3, 64.2 - (k - 2) * 2.55, 2.5, .95 - k * .05)
        end
    end
end

-- Rectangle posé à plat
local function plat(S, x0, y0, x1, y1, z, k, r, g, b, a)
    local u0, v0 = uv(k, 0, 0)
    local u1, v1 = uv(k, 1, 1)
    if k == BLANC then
        u0, v0 = uv(k, .5, .5)
        u1, v1 = u0, v0
    end
    S(monde(x0, y0, z), u0, v0, r, g, b, a)
    S(monde(x1, y0, z), u1, v0, r, g, b, a)
    S(monde(x1, y1, z), u1, v1, r, g, b, a)
    S(monde(x0, y1, z), u0, v1, r, g, b, a)
end
local function rond(S, x, y, r, z, k, cr, cg, cb, a) plat(S, x + r, y - r, x - r, y + r, z, k, cr, cg, cb, a) end

local JETONS, GENRE = V.Jetons, {}
for _, q in ipairs(JETONS) do GENRE[q[1]] = q[2] end
local RJ, HJ = 1.08, .27 -- rayon et hauteur d'un jeton
local function pile(S, x, y, montant)
    local z, dernier = Z + .03, nil
    for _, q in ipairs(JETONS) do
        local n = min(8, floor(montant / q[1]))
        montant = montant - n * q[1]
        if n > 0 then
            local z1 = z + n * HJ
            for j = 0, 7 do
                local a, b = rad(j * 45), rad(j * 45 + 45)
                local u0, v0 = uv(TRANCHE + q[2], j % 4 / 4, 0)
                local u1, v1 = uv(TRANCHE + q[2], (j % 4 + 1) / 4, n / 8)
                local f = .72 + .28 * cos(a + .39 - 1.2)
                local r, g, k = LR * f, LV * f, LB * f
                local xa, ya, xb, yb = x + RJ * cos(a), y + RJ * sin(a), x + RJ * cos(b), y + RJ * sin(b)
                S(monde(xa, ya, z1), u0, v0, r, g, k, 255)
                S(monde(xb, yb, z1), u1, v0, r, g, k, 255)
                S(monde(xb, yb, z), u1, v1, r, g, k, 255)
                S(monde(xa, ya, z), u0, v1, r, g, k, 255)
            end
            z, dernier = z1, q[2]
        end
    end
    if not dernier then return end
    for _, f in ipairs({ { 0, 1, 2, 3 }, { 0, 3, 4, 7 }, { 4, 5, 6, 7 } }) do
        for _, j in ipairs(f) do
            local a = rad(j * 45) -- le chiffre se lit depuis les joueurs
            local u, v = uv(DESSUS + dernier, .5 - .47 * cos(a), .5 + .47 * sin(a))
            S(monde(x + RJ * cos(a), y + RJ * sin(a), z), u, v, LR, LV, LB, 255)
        end
    end
end

local function carre(n) -- coins de la case d'un numéro
    if n == 0 then return G.x + 2.9, G.y + G.c * .45, G.x, G.y + G.c * 2.55 end
    local k, j = floor((n - 1) / 3), 2 - (n - 1) % 3
    return G.x - k * G.c, G.y + j * G.c, G.x - (k + 1) * G.c, G.y + (j + 1) * G.c
end

-- Toutes les mises du tapis : [case] = total, et les miennes
local function cumul(N)
    local tout, moi = {}, {}
    for k = 1, 5 do
        local P = N.places[k]
        if P then
            for c, m in pairs(P.mises) do
                tout[c] = (tout[c] or 0) + m
                if P.ply == LocalPlayer() then moi[c] = true end
            end
        end
    end
    return tout, moi
end
local GAIN = 2.35 -- le gain se pose à côté de la mise gagnante
local function jetons(N, S)
    for c, m in pairs((cumul(N))) do
        local q = V.CasesRL[c]
        if N.phase ~= J.FIN then
            pile(S, q.x, q.y, m)
        elseif q.dans[N.num] then -- les mises perdues sont ramassées
            pile(S, q.x, q.y, m)
            pile(S, q.x - GAIN, q.y, m * q.gain)
        end
    end
    if N.phase ~= J.FIN then return end
    local x0, y0, x1 = carre(N.num) -- la quille dorée posée sur le numéro sorti
    local x, y = (x0 + x1) / 2, y0 + .9
    local u, v = uv(BLANC, .5, .5)
    local P = { { .62, 0, .7 }, { .62, .5, .95 }, { .3, .9, .75 }, { .26, 1.7, .85 }, { .42, 2.1, 1.05 }, { 0, 2.45, 1.2 } }
    for k = 1, #P - 1 do
        for j = 0, 7 do
            local a, b = rad(j * 45), rad(j * 45 + 45)
            for _, w in ipairs({ { a, P[k] }, { b, P[k] }, { b, P[k + 1] }, { a, P[k + 1] } }) do
                local f = w[2][3] * (.8 + .25 * cos(w[1] - 1.2))
                S(monde(x + w[2][1] * cos(w[1]), y + w[2][1] * sin(w[1]), Z + .02 + w[2][2]), u, v, min(255, 250 * f), min(255, 200 * f), min(255, 104 * f), 255)
            end
        end
    end
end
local function ombres(N, S)
    local tout, moi = cumul(N)
    if N.phase == J.FIN then
        local x0, y0, x1, y1 = carre(N.num)
        plat(S, x0, y0, x1, y1, Z + .03, BLANC, 255, 205, 80, 120)
    end
    for c in pairs(tout) do
        local q = V.CasesRL[c]
        if N.phase ~= J.FIN or q.dans[N.num] then
            rond(S, q.x - .15, q.y + .1, 2.1, Z + .035, OMBRE, 0, 0, 0, 130)
            if N.phase == J.FIN then rond(S, q.x - GAIN - .15, q.y + .1, 2.1, Z + .035, OMBRE, 0, 0, 0, 130) end
            if moi[c] then rond(S, q.x, q.y, 2.05, Z + .045, ROND, 255, 205, 95, 255) end
        end
    end
end

-- Ce que couvre la case visée, allumé sur le tapis
local function survol(c)
    local q, p = V.CasesRL[c], .5 + .5 * sin(RealTime() * 7)
    mesh.Begin(MATERIAL_QUADS, #q.nums + (q.cadre and 2 or 1))
        for _, k in ipairs(q.nums) do
            local x0, y0, x1, y1 = carre(k)
            plat(direct, x0, y0, x1, y1, Z + .05, BLANC, 255, 240, 190, 62 + 26 * p)
        end
        if q.cadre then plat(direct, q.cadre[1], q.cadre[2], q.cadre[3], q.cadre[4], Z + .05, BLANC, 255, 240, 190, 80 + 30 * p) end
        rond(direct, q.x, q.y, 1.5, Z + .06, ROND, 255, 255, 255, 235)
    mesh.End()
end

local mPlateau, mBille
-- SUNSET PERF 22/12/2026 : mêmes objets à chaque appel (PushModelMatrix copie la matrice). Même calcul que V.RLT:Monde
local mPose, vPose, aPose = Matrix(), Vector(), Angle()
local function poser(i, x, y, z, a)
    local q = V.RLT[i]
    vPose:SetUnpacked(q.x + x * q.c - y * q.s, q.y + x * q.s + y * q.c, q.z + z)
    aPose:SetUnpacked(0, math.deg(a) + q.rot, 0)
    mPose:SetTranslation(vPose)
    mPose:SetAngles(aPose)
    cam.PushModelMatrix(mPose)
end

-- Appelé par le morceau du décor qui porte les tables ("jeuxtables")
function V.DessinsTables.roulette()
    local oeil, t = EyePos(), CurTime()
    for i, T in ipairs(R) do
        local q, N = V.RLT[i], T.etat
        if (oeil.x - q.x) ^ 2 + (oeil.y - q.y) ^ 2 < 1960000 then
            ti = i
            if not mPlateau then
                mPlateau = figer(nil, plateau)
                mBille = figer(nil, function(S) boule(S, 0, 0, 0, .46, 12, 7, 38) end)
            end
            if T.neuf then
                T.neuf = nil
                local L = {}
                if N and N.phase == J.FIN then L[1] = N.num end
                for _, n in ipairs(T.suite) do L[#L + 1] = n end
                T.mPanneau = figer(T.mPanneau, function(S) panneau(S, L) end)
                T.mJetons = figer(T.mJetons, function(S) if N then jetons(N, S) end end)
                T.mOmbres = figer(T.mOmbres, function(S) if N then ombres(N, S) end end)
            end
            render.SetMaterial(ROUE)
            poser(i, CX, CY, Z, V.RotorRL(t))
                mPlateau:Draw()
            cam.PopModelMatrix()
            local lancee = N and N.phase >= J.ROUE
            if not lancee or t > N.t0 + LANCE then
                local a, r, z = V.BilleRL(lancee and N.num or T.suite[1] or 0, lancee and N.t0, t)
                poser(i, CX + r * cos(a), CY + r * sin(a), Z + z, 0)
                    mBille:Draw()
                cam.PopModelMatrix()
            end
            if T.mPanneau then T.mPanneau:Draw() end
            if T.mJetons then
                render.SetMaterial(PLEINE)
                T.mJetons:Draw()
            end
            local vise = IsValid(ecran) and ecran.i == i and ecran.vise
            if T.mOmbres or vise then
                render.SetMaterial(PLANCHE)
                if T.mOmbres then T.mOmbres:Draw() end
                if vise then survol(vise) end
            end
        end
    end
end

-- ------------------------------------------------------------ messages du serveur
local ouvrir
local function maPlace(N)
    for k = 1, 5 do
        local P = N and N.places[k]
        if P and P.assis and P.ply == LocalPlayer() then return k, P end
    end
end
-- Une table occupée donne des nouvelles toutes les 3 s ; sans nouvelles (on est parti loin), on oublie les joueurs
timer.Create("SunsetCasinoBati.Roulette", 4, 0, function()
    for _, T in ipairs(R) do
        if T.etat and CurTime() - T.vu > 14 then T.etat, T.cle, T.neuf = nil, nil, true end
    end
end)

net.Receive(NET, function()
    local i = net.ReadUInt(3)
    if i == 0 then
        local code = net.ReadUInt(2)
        if code == J.PLEIN then
            notification.AddLegacy("Cette table est complète.", NOTIFY_ERROR, 3)
        elseif IsValid(ecran) then
            ecran.refus, ecran.motif = RealTime(), code == J.MAXI and "Maximum " .. V.Argent(V.RL_MAX) .. " par tour" or "Pas assez d'argent"
            surface.PlaySound("sunseteasy_casino/bouton.wav")
        end
        return
    end
    local T, N, cle, mises = R[i], { phase = net.ReadUInt(2), fin = net.ReadFloat(), places = {} }, {}, 0
    if N.phase >= J.ROUE then N.num, N.t0 = net.ReadUInt(6), net.ReadFloat() end
    local suite = {}
    for k = 1, net.ReadUInt(4) do suite[k] = net.ReadUInt(6) end
    cle[1] = (N.phase < J.ROUE and 0 or N.phase) .. "/" .. (N.num or "") .. "/" .. table.concat(suite, ".")
    for k = 1, 5 do
        if net.ReadBool() then
            local P = { ply = net.ReadEntity(), assis = net.ReadBool(), pret = net.ReadBool(), mises = {}, total = 0 }
            for _ = 1, net.ReadUInt(6) do
                local c, m = net.ReadUInt(8), net.ReadUInt(9) * 50
                P.mises[c], P.total = m, P.total + m
                cle[#cle + 1] = k .. ":" .. c .. ":" .. m
            end
            mises = mises + P.total
            N.places[k] = P
        end
    end
    table.sort(cle)
    cle = table.concat(cle, "|")
    local t, A = CurTime(), T.etat
    local vieux = not T.vu or t - T.vu > 8 -- on arrive : pas de sons pour ce qui est déjà fait
    T.vu = t
    if cle ~= T.cle then
        T.cle, T.neuf = cle, true
        if not vieux and N.phase <= J.MISES and mises > (A and A.phase <= J.MISES and A.mises or 0) then son("jetons", i, .6, math.random(104, 116)) end
    end
    N.mises = mises
    T.suite, T.etat = suite, N
    local k, P = maPlace(N)
    if N.phase == J.ROUE and (not A or A.phase ~= J.ROUE) and t - N.t0 < 1.5 then son("bille", i, k and .9 or .5, 100, CX) end
    if N.phase == J.FIN and (not A or A.phase ~= J.FIN) and P and P.total > 0 and not vieux then
        local rendu = V.GainRL(P.mises, N.num)
        T.bilan = { RealTime(), rendu - P.total, P.total, V.DureeGain(rendu / P.total) } -- depuis, gain, mise, durée du montant qui monte
        if IsValid(ecran) and rendu > P.total then V.Fete(ecran, rendu / P.total, rendu >= P.total * 8) end
        if rendu > 0 then son(rendu >= P.total * 10 and "gain_moyen" or rendu > P.total and "gain_petit" or "piece", i, .8) end
    end
    if k and not IsValid(ecran) then ouvrir(i) end
end)

-- ------------------------------------------------------------ vue de près
local BAS, HAUT = Material("vgui/gradient-d"), Material("vgui/gradient-u")
local ROUGEC, VERTC = Color(255, 84, 92), Color(60, 220, 120)

local function changerJeton(n)
    n = math.Clamp(n, 1, #V.JetonsRL)
    if n == iJeton then return end
    iJeton = n
    surface.PlaySound("sunseteasy_casino/bouton.wav")
end
local function court(m)
    if m < 1000 then return tostring(m) end
    return (string.gsub(tostring(math.Round(m / 1000, 1)), "%.", ",")) .. "K"
end

function ouvrir(i)
    local function W(x, y, z) return V.RLT:Monde(i, x, y, z) end
    local TAPIS = { W(-6, 30, 85), W(-6, 6.5, Z), 66 }
    local SUR_ROUE, PRES = { W(30, 24, 68), W(31, 1, Z), 52 }, { W(32, 17.6, 67.5), W(32, 2, Z), 50 }
    local p = V.OuvrirVue(TAPIS[1], TAPIS[2], TAPIS[3], function(ply)
        local x, y, z = V.RLT:Local(i, ply:GetPos()) -- trop près de la caméra
        return z > -40 and z < 90 and ((x + 10) ^ 2 + (y - 32) ^ 2 < 700 or (x - 31) ^ 2 + (y - 26) ^ 2 < 620)
    end)
    ecran = p
    p.i, p.file, p.mode, p.vise = i, {}, TAPIS, false

    local function demander(op, c, j)
        if #p.file < 12 then p.file[#p.file + 1] = { op, c or 0, j or 0 } end
    end
    local function aller(m, duree)
        if p.mode == m then return end
        p.mode = m
        p:Aller(m[1], m[2], m[3], duree)
    end

    function p:Think()
        local N = R[i].etat
        local k, P = maPlace(N)
        if not k or (RealTime() > self.depuis + 2 and not LocalPlayer():InVehicle()) then return self:Remove() end
        if self.file[1] and RealTime() > (self.prochain or 0) then -- un message à la fois : le serveur ignore ce qui va trop vite
            self.prochain = RealTime() + .08
            local q = table.remove(self.file, 1)
            net.Start(NET)
            net.WriteUInt(q[1], 3)
            net.WriteUInt(q[2], 8)
            net.WriteUInt(q[3], 3)
            net.SendToServer()
        end
        -- la caméra suit la bille, puis revient au tapis
        local d = N.t0 and CurTime() - N.t0 or 0
        if N.phase == J.ROUE then
            self.joue = self.joue or P.total > 0
            if d > BORD - .6 then aller(PRES, 1.5) elseif d > .3 then aller(SUR_ROUE, 1.1) end
        elseif N.phase ~= J.FIN or d > V.RL_ROUE + .7 then
            aller(TAPIS, .9)
        end
        if self:Appui(KEY_SPACE) and not P.pret and (P.total > 0 or N.phase == J.FIN) then demander(J.PRET) end
        if N.phase <= J.MISES then
            if self:Appui(KEY_R) and P.total == 0 then demander(J.REMETTRE) end
            if self:Appui(KEY_BACKSPACE) and P.total > 0 then demander(J.EFFACER) end
        end
        for n = 1, #V.JetonsRL do if self:Appui(KEY_1 + n - 1) then changerJeton(n) end end
        if self:Appui(KEY_LEFT) then changerJeton(iJeton - 1) end
        if self:Appui(KEY_RIGHT) then changerJeton(iJeton + 1) end
    end
    function p:OnMouseWheeled(s) changerJeton(iJeton + s) return true end
    function p:OnMousePressed(b)
        if b == MOUSE_LEFT and self.survol then
            self.survol()
        elseif b == MOUSE_LEFT and self.vise then
            demander(J.POSER, self.vise, iJeton)
        elseif b == MOUSE_RIGHT and self.vise then
            demander(J.RETIRER, self.vise)
        end
    end

    -- Le point du tapis sous la souris : on part du dernier trouvé et on corrige en regardant où il tombe à l'écran
    function p:Viser(mx, my)
        local x, y = self.vx or -10, self.vy or 6
        for _ = 1, 8 do
            local a, b, c = W(x, y, Z):ToScreen(), W(x + .5, y, Z):ToScreen(), W(x, y + .5, Z):ToScreen()
            local ex, ey = mx - a.x, my - a.y
            if ex * ex + ey * ey < 1 then
                self.vx, self.vy = x, y
                return x, y
            end
            local bx, by, cx, cy = (b.x - a.x) * 2, (b.y - a.y) * 2, (c.x - a.x) * 2, (c.y - a.y) * 2
            local det = bx * cy - by * cx
            if math.abs(det) < 1e-6 then break end
            x, y = math.Clamp(x + (ex * cy - ey * cx) / det, -70, 50), math.Clamp(y + (bx * ey - by * ex) / det, -40, 26)
        end
        self.vx, self.vy = nil, nil
    end

    function p:Paint(l, h)
        local E, T = Sunset and Sunset.Epure, R[i]
        local N = T.etat
        local k, P = maPlace(N)
        if not E or not k then return end
        local t, vis = CurTime(), min(1, (RealTime() - self.depuis) / .6)
        local grand, moyen, petit = Sunset:CreateFont("Bold", 26), Sunset:CreateFont("Bold", 18), Sunset:CreateFont("Bold", 14)
        local ouvert, surTapis = N.phase <= J.MISES, self.mode == TAPIS
        local mx, my = gui.MouseX(), gui.MouseY()
        surface.SetDrawColor(6, 5, 12, 240 * vis)
        surface.SetMaterial(BAS)
        surface.DrawTexturedRect(0, floor(h * .72), l, h - floor(h * .72))
        surface.SetMaterial(HAUT)
        surface.DrawTexturedRect(0, 0, l, floor(h * .21))
        local function ecrire(x, y, z, txt, police, c)
            local q = W(x, y, z):ToScreen()
            if q.visible then E.Texte(txt, police, math.Clamp(q.x, E.U(90), l - E.U(90)), q.y, c, TEXT_ALIGN_CENTER, nil, vis) end
        end

        -- mes jetons : le montant ; au résultat, ce que chaque mise rapporte (partout : mise comprise, comme l'argent reçu)
        if surTapis then
            for c, m in pairs(P.mises) do
                local q = V.CasesRL[c]
                if N.phase == J.FIN then
                    if q.dans[N.num] then ecrire(q.x - GAIN / 2, q.y, Z + 4, "+ " .. V.Argent(m * (q.gain + 1)), moyen, E.cVert) end
                else
                    ecrire(q.x, q.y + 1.55, Z, court(m), petit, E.cOr)
                end
            end
            for j = 1, 5 do
                local Q, s = N.places[j], V.PlacesRL[j]
                if Q and j ~= k and IsValid(Q.ply) then ecrire(math.Clamp(s[1], -50, 30), 22, Z + 2, Q.ply:Nick() .. (Q.total > 0 and "  " .. V.Argent(Q.total) or ""), petit, Q.pret and E.cOr or E.cGris) end
            end
        end

        -- ce qui se passe
        local titre, c, gain = nil, E.cTexte, nil
        local F = T.bilan
        if N.phase == J.FIN then
            titre = "Le " .. V.DireRL(N.num)
            if F and P.total > 0 and RealTime() - F[1] < V.RL_FIN + 1 then
                if F[2] > 0 then gain = F
                elseif F[2] == 0 then titre = titre .. "   Mise rendue"
                else titre, c = titre .. "   Perdu  - " .. V.Argent(-F[2]), E.cRouge end
            end
        elseif N.phase == J.ROUE then titre = t - N.t0 < 2.5 and "Rien ne va plus" or nil
        elseif N.phase == J.LIBRE then titre = "Place tes jetons"
        elseif P.pret then titre = N.fin - t < 1 and "C'est parti" or "On attend les autres joueurs : " .. max(1, math.ceil(N.fin - t)) .. " s"
        else titre = (P.total > 0 and "La bille part dans " or "Place tes jetons : ") .. max(1, math.ceil(N.fin - t)) .. " s" end
        if gain then -- rayons quand le coup rapporte au moins 8 fois la mise
            local x = gain[2] / gain[3] + 1
            V.DessinGain(self, { depuis = gain[1], montant = gain[2] + gain[3], duree = gain[4], beau = x >= 8,
                mention = (x >= 18 and "Énorme !   " or x >= 8 and "Superbe !   " or "Gagné !   ") .. "x " .. math.Round(x, x >= 10 and 0 or 1) },
                l, h, h * .205, function(f) son("compte", i, .35, 100 + 70 * f) end)
        end
        V.DessinFete(self, l, h)
        if titre then E.Texte(titre, Sunset:CreateFont("Bold", 28), l / 2, floor(h * .105), c, TEXT_ALIGN_CENTER, nil, vis) end
        local L = T.suite
        if #L > 0 and N.phase ~= J.ROUE and not gain then -- derniers numéros
            local pas = E.U(38)
            local x = l / 2 - (#L - 1) * pas / 2
            for n, v in ipairs(L) do E.Texte(tostring(v), moyen, x + (n - 1) * pas, floor(h * .145), v == 0 and VERTC or V.RougesRL[v] and ROUGEC or E.cTexte, TEXT_ALIGN_CENTER, nil, vis * (n == 1 and 1 or .8 - n * .04)) end
        end

        -- en bas : les jetons, puis les touches
        self.survol, self.vise = nil, nil
        if ouvert then
            local d, ecart, yj = E.U(58), E.U(16), floor(h * .865)
            local x = floor(l / 2 - (#V.JetonsRL * (d + ecart) - ecart) / 2)
            for n = 1, #V.JetonsRL do
                local choisi = n == iJeton
                local dessus = mx > x - ecart / 2 and mx < x + d + ecart / 2 and my > yj - d * .75 and my < yj + d * .75
                if dessus then self.survol = function() changerJeton(n) end end
                local e = choisi and floor(d * .12) or 0
                local u0, v0 = uv(DESSUS + GENRE[V.JetonsRL[n]], 0, 0)
                local u1, v1 = uv(DESSUS + GENRE[V.JetonsRL[n]], 1, 1)
                surface.SetMaterial(PLANCHE)
                surface.SetDrawColor(255, 255, 255, 255 * vis * ((choisi or dessus) and 1 or .62))
                surface.DrawTexturedRectUV(x - e, yj - d / 2 - e * 2, d + e * 2, d + e * 2, u0, v0, u1, v1)
                x = x + d + ecart
            end
            local rouge = self.refus and RealTime() - self.refus < 2.2
            E.Texte(rouge and self.motif or P.total > 0 and "Misé " .. V.Argent(P.total) or "Jeton " .. V.Argent(V.JetonsRL[iJeton]), grand, l / 2, floor(h * .79), rouge and E.cRouge or E.cOr, TEXT_ALIGN_CENTER, nil, vis)
        end
        local touches = {}
        local function touche(cle, txt, f) touches[#touches + 1] = { cle, txt, f } end
        if ouvert then
            if P.total > 0 then
                if not P.pret then touche("ESPACE", "Lancer tout de suite", function() demander(J.PRET) end) end
                touche("CLIC DROIT", "Retirer")
                touche("RETOUR", "Tout effacer", function() demander(J.EFFACER) end)
            else
                touche("CLIC", "Poser un jeton")
                if self.joue then touche("R", "Remettre mes mises", function() demander(J.REMETTRE) end) end
            end
            touche("1 à " .. #V.JetonsRL, "Choisir le jeton")
        elseif N.phase == J.FIN and not P.pret and surTapis then
            touche("ESPACE", "Continuer", function() demander(J.PRET) end)
        end
        touche("E", "Se lever")
        local police = Sunset:CreateFont("Bold", 16)
        local large, yb = -E.U(26), floor(h * .95)
        for _, q in ipairs(touches) do
            q.l = E.LargeurTouche(q[1], 14) + E.U(7) + E.Largeur(q[2], police)
            large = large + q.l + E.U(26)
        end
        local x = l / 2 - large / 2
        for _, q in ipairs(touches) do
            local dessus = q[3] and mx > x - E.U(10) and mx < x + q.l + E.U(10) and my > yb - E.U(20) and my < yb + E.U(20)
            if dessus then self.survol = q[3] end
            local lt = E.Touche(x, yb, q[1], 14, vis)
            E.Texte(q[2], police, x + lt + E.U(7), yb, dessus and E.cOr or E.cTexte, nil, nil, vis)
            x = x + q.l + E.U(26)
        end

        -- la case visée : son nom et ce qu'elle rapporte
        if ouvert and surTapis and not self.survol and my < h * .80 then
            local tx, ty = self:Viser(mx, my)
            self.vise = tx and V.CaseRL(tx, ty) or nil
            if self.vise then
                local q, m = V.CasesRL[self.vise], P.mises[self.vise]
                E.Texte(q.nom, Sunset:CreateFont("Bold", 20), mx, my - E.U(60), E.cTexte, TEXT_ALIGN_CENTER)
                E.Texte((m and V.Argent(m) .. "  " or "") .. "x " .. q.gain + 1, moyen, mx, my - E.U(37), E.cOr, TEXT_ALIGN_CENTER)
            end
        end
        self:SetCursor((self.survol or self.vise) and "hand" or "arrow")
    end
end

function V.Invites.roulette(moi)
    local i, k = V.RLT:Visee(moi, function(i, k) return R[i].etat and R[i].etat.places[k] ~= nil end)
    if not i then return end
    if not k then return "Table complète", true end
    return "Jouer à la roulette"
end

