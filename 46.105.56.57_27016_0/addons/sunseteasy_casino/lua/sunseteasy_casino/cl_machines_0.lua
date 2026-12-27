-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/cl_machines.lua
--[[
    Machines à sous, côté joueur : rouleaux, vue de près, boutons, sons.
    Rien n'est dessiné pour une machine libre (elle garde l'image de son modèle). Une machine occupée coûte une vingtaine de rectangles,
    et seulement si on est à moins de 800 u. Gain : chaque ligne gagnante se trace à son tour, ses symboles sautent, puis toutes ensemble.
]]
local V = SunsetCasinoBati
local NET = "SunsetCasino.Machine"
local CHEMIN = "models/sunseteasy/casino/"
local NETTE, FLOUE, SYMB = Material(CHEMIN .. "rouleaux"), Material(CHEMIN .. "rouleaux_flou"), Material(CHEMIN .. "symboles")
local UNI = CreateMaterial("SunsetCasinoUni", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1" })
local OR, BLANC, GRIS, ROUGE, VERT = Color(255, 213, 110), Color(255, 255, 255), Color(204, 209, 232), Color(255, 93, 108), Color(120, 255, 140)
local NOIR, NUIT = Color(6, 6, 12), Color(14, 8, 16)

V.MachinesActives = V.MachinesActives or {} -- numéro -> { ply, arrets, avant, t0, temps, duree, attente, x, cases, lignes, pas, mise }
local A = V.MachinesActives
local ecran -- la vue de près
local iMise, auto = 1, false

local function son(nom, p, fort, hauteur) sound.Play("sunseteasy_casino/" .. nom .. ".wav", p, 62, hauteur or 100, fort) end
local function chezMoi(a) return a.ply == LocalPlayer() end

-- ------------------------------------------------------------ messages du serveur
local ouvrir
local function nouvelle(i, ply)
    local arrets = {}
    for k = 1, 5 do arrets[k] = math.random(V.Arrets) end
    A[i] = { ply = ply, arrets = arrets, cases = {}, x = 0, mise = 0, depuis = CurTime() }
    return A[i]
end

net.Receive(NET, function()
    local op, i = net.ReadUInt(2), net.ReadUInt(6)
    if op == V.OP_ASSIS then
        local ply = net.ReadEntity()
        local a = nouvelle(i, ply)
        a.lieu = V.MondeMachine(i, 0, 10, 48)
        if IsValid(ply) and chezMoi(a) then ouvrir(i) end
    elseif op == V.OP_TOUR then
        local ply, m, t, arrets = net.ReadEntity(), net.ReadUInt(4), V.Machine(i).type, {}
        for k = 1, t.video and 5 or 3 do arrets[k] = net.ReadUInt(5) end
        local a = A[i] or nouvelle(i, ply)
        a.ply, a.lieu = ply, V.MondeMachine(i, 0, 10, 48)
        a.avant, a.arrets, a.mise = a.arrets, arrets, V.Mises[m] or 0
        a.x, a.cases, a.lignes = V.Evaluer(t, arrets)
        a.temps, a.duree, a.attente = V.Temps(t, arrets)
        a.t0, a.sonne, a.fini, a.part, a.montre, a.compte = CurTime(), 0, false, nil, 0, 0
        a.pas = #a.lignes > 5 and .38 or .56 -- secondes par ligne gagnante
        a.course = {}
        for k = 1, #arrets do -- distance parcourue par chaque rouleau : part du dessin d'avant, finit pile sur l'arrêt
            local n = (a.avant[k] - arrets[k]) % V.Arrets
            n = n + V.Arrets * math.max(0, math.Round((a.temps[k] * 17 - n) / V.Arrets))
            a.course[k] = n < 8 and n + V.Arrets or n
        end
        local moi = chezMoi(a)
        son(t.video and "bouton" or "levier", a.lieu, moi and .8 or .25)
        son("tour", a.lieu, moi and .5 or .15)
    elseif op == V.OP_LEVE then
        if A[i] then A[i].part = CurTime() end
    elseif op == V.OP_REFUS then
        if i == 0 then
            notification.AddLegacy("Cette machine est occupée.", NOTIFY_ERROR, 3)
        elseif IsValid(ecran) then
            ecran.refus, auto = RealTime(), false
        end
    end
end)

-- ------------------------------------------------------------ déroulé : sons, fin de tour, machines quittées
local GAMME = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16 }
local function tempsCompte(a) return a.x >= 50 and 3.2 or a.x >= 10 and 1.8 or .6 end
hook.Add("Think", "SunsetCasinoBati.Machines", function()
    if not next(A) then return end
    local t = CurTime()
    for i, a in pairs(A) do
        if a.t0 and not a.fini then
            local d, moi = t - a.t0, chezMoi(a)
            while a.sonne < #a.temps and d >= a.temps[a.sonne + 1] do
                a.sonne = a.sonne + 1
                son("arret", a.lieu, moi and .75 or .22, 96 + a.sonne * 3)
                if a.attente[a.sonne + 1] then son("suspense", a.lieu, moi and .6 or .2, 100 + (a.sonne - 2) * 12) end
            end
            if d >= a.duree then
                a.fini = true
                if a.x >= 10 then
                    son(a.x >= 50 and "gros_lot" or "gain_moyen", a.lieu, moi and .85 or .35)
                elseif a.x > 1 and #a.lignes == 1 then
                    son("gain_petit", a.lieu, moi and .85 or .35)
                elseif a.x > 0 and #a.lignes == 1 then
                    son("piece", a.lieu, moi and .6 or .2)
                end
                if moi and IsValid(ecran) then ecran:Fin(a) end
            end
        elseif a.fini and a.x > 0 then
            local d, moi = t - a.t0 - a.duree, chezMoi(a)
            if #a.lignes > 1 and a.montre < #a.lignes and d >= a.montre * a.pas then -- chaque ligne sonne un peu plus haut que la précédente
                a.montre = a.montre + 1
                son("ligne", a.lieu, moi and .7 or .2, math.min(220, 100 * 2 ^ (GAMME[(a.montre - 1) % #GAMME + 1] / 12)))
            end
            if moi and a.x > 1 and d < tempsCompte(a) and d > a.compte then -- l'argent qui monte
                a.compte = d + .075
                son("compte", a.lieu, .35, 100 + 70 * d / tempsCompte(a))
            end
        end
        local libre = a.part or (not IsValid(a.ply) and t)
        if not libre and t > a.depuis + 2 and not a.ply:IsDormant() and not a.ply:InVehicle() then libre = t end
        if libre and (not a.t0 or t > a.t0 + a.duree + (a.x > 0 and 3 or .6)) then A[i] = nil end
    end
end)

-- ------------------------------------------------------------ dessin sur la machine
-- Distance qui reste au rouleau (en symboles) après d secondes : départ progressif, vitesse constante, petit rebond à l'arrêt
local ELAN = .2
local function reste(course, fin, d)
    local v = course / (fin - ELAN / 2)
    if d <= 0 then return course, 0 end
    if d < ELAN then return course - v * d * d / (2 * ELAN), v * d / ELAN end
    if d < fin then return v * (fin - d), v end
    d = d - fin
    if d > .4 then return 0, 0 end
    return -math.min(v, 15) / 45 * math.sin(45 * d) * math.exp(-13 * d), 0
end

-- Points d'une machine dans la map, calculés une seule fois
local formes = {}
local function forme(i)
    local f = formes[i]
    if f then return f end
    local t = V.Machine(i).type
    local F = t.video and V.FormeVideo or V.FormeClassique
    f = { bords = {}, cases = {}, vue = F.vue, centres = {}, colonnes = {}, traits = {} }
    local haut = 0
    for k = 2, #F.profil do haut = haut + math.sqrt((F.profil[k][2] - F.profil[k - 1][2]) ^ 2 + (F.profil[k][3] - F.profil[k - 1][3]) ^ 2) end
    f.haut = haut -- hauteur de l'écran en suivant sa courbe
    local function point(x, w, e) -- un point du profil, à e unités devant
        local P = F.profil
        local k = 1
        while k < #P - 1 and w > P[k + 1][1] do k = k + 1 end
        local a, b = P[k], P[k + 1]
        local q = (w - a[1]) / (b[1] - a[1])
        local dy, dz = b[2] - a[2], b[3] - a[3]
        local n = math.sqrt(dy * dy + dz * dz)
        return V.MondeMachine(i, x, a[2] + dy * q + dz / n * e, a[3] + dz * q - dy / n * e)
    end
    f.point = point
    local droite = V.MondeMachine(i, -1, 0, 0) - V.MondeMachine(i, 0, 0, 0)
    f.dx, f.dy = droite.x, droite.y
    for j, x in ipairs(F.x) do
        local b = {}
        for k, p in ipairs(F.profil) do
            b[k] = { V.MondeMachine(i, x[1], p[2], p[3]), V.MondeMachine(i, x[2], p[2], p[3]), p[1] }
        end
        f.bords[j] = b
        -- chaque case : son fond et son cadre, coupés aux plis de l'écran
        for ligne = 1, t.video and 4 or 1 do
            local w1 = t.video and 1 - (ligne - 1) / 4 or .5 + .5 / F.vue
            local w0 = t.video and 1 - ligne / 4 or .5 - .5 / F.vue
            local plis = { w0 }
            for _, p in ipairs(F.profil) do if p[1] > w0 + .005 and p[1] < w1 - .005 then plis[#plis + 1] = p[1] end end
            plis[#plis + 1] = w1
            local fond, cadre, e = {}, {}, .32
            local function bandeau(q, xa, xb, wa, wb, d) q[#q + 1] = { point(xa, wa, d), point(xb, wa, d), point(xb, wb, d), point(xa, wb, d) } end
            for k = 1, #plis - 1 do
                bandeau(fond, x[1], x[2], plis[k], plis[k + 1], .05)
                bandeau(cadre, x[1], x[1] - e, plis[k], plis[k + 1], .08)
                bandeau(cadre, x[2] + e, x[2], plis[k], plis[k + 1], .08)
            end
            bandeau(cadre, x[1], x[2], w0, w0 + .018, .08)
            bandeau(cadre, x[1], x[2], w1 - .018, w1, .08)
            f.cases[j * 10 + ligne] = { fond, cadre }
            local xm, wm, l = (x[1] + x[2]) / 2, (w0 + w1) / 2, math.abs(x[1] - x[2])
            local bas, tete = point(xm, wm - .05, .22), point(xm, wm + .05, .22)
            local n = math.sqrt((tete.x - bas.x) ^ 2 + (tete.y - bas.y) ^ 2 + (tete.z - bas.z) ^ 2)
            f.centres[j * 10 + ligne] = { p = point(xm, wm, .22), x = xm, w = wm, l = l * (t.video and .965 or .98), ux = (tete.x - bas.x) / n, uy = (tete.y - bas.y) / n, uz = (tete.z - bas.z) / n }
        end
        local fond, cadre, e = {}, {}, .38 -- la colonne entière : éclair à l'arrêt, cadre quand elle se fait attendre
        for k = 1, #F.profil - 1 do
            local wa, wb = F.profil[k][1], F.profil[k + 1][1]
            fond[k] = { point(x[1], wa, .06), point(x[2], wa, .06), point(x[2], wb, .06), point(x[1], wb, .06) }
            cadre[#cadre + 1] = { point(x[1], wa, .1), point(x[1] - e, wa, .1), point(x[1] - e, wb, .1), point(x[1], wb, .1) }
            cadre[#cadre + 1] = { point(x[2] + e, wa, .1), point(x[2], wa, .1), point(x[2], wb, .1), point(x[2] + e, wb, .1) }
        end
        for _, w in ipairs({ { 0, .02 }, { .98, 1 } }) do cadre[#cadre + 1] = { point(x[1], w[1], .1), point(x[2], w[1], .1), point(x[2], w[2], .1), point(x[1], w[2], .1) } end
        f.colonnes[j] = { fond, cadre }
    end
    formes[i] = f
    return f
end

local OMBRE_C, OMBRE_V = { 110, 211, 247, 247, 211, 110 }, { 120, 251, 251, 120 }
local function rouleau(i, a, t, f, flou, d)
    local U0, U1 = (t.colonne * 128 + (t.video and 0 or 2)) / 1024, (t.colonne * 128 + (t.video and 128 or 126)) / 1024
    local ombre = t.video and OMBRE_V or OMBRE_C
    for j, b in ipairs(f.bords) do
        local r, v = 0, 0
        if a.t0 then r, v = reste(a.course[j], a.temps[j], d) end
        if (v > 9) == flou then
            local haut = a.arrets[j] - 1 + r -- premier symbole visible en haut de la vitre
            if not t.video then haut = haut + .5 - f.vue / 2 end
            for k = 1, #b - 1 do
                local p, q = b[k], b[k + 1]
                local vp, vq = (haut + f.vue * (1 - p[3])) / V.Arrets, (haut + f.vue * (1 - q[3])) / V.Arrets
                local cp, cq = ombre[k], ombre[k + 1]
                mesh.Position(p[1]) mesh.TexCoord(0, U0, vp) mesh.Color(cp, cp, cp, 255) mesh.AdvanceVertex()
                mesh.Position(p[2]) mesh.TexCoord(0, U1, vp) mesh.Color(cp, cp, cp, 255) mesh.AdvanceVertex()
                mesh.Position(q[2]) mesh.TexCoord(0, U1, vq) mesh.Color(cq, cq, cq, 255) mesh.AdvanceVertex()
                mesh.Position(q[1]) mesh.TexCoord(0, U0, vq) mesh.Color(cq, cq, cq, 255) mesh.AdvanceVertex()
            end
        end
    end
end

-- ------------------------------------------------------------ gains : rectangles rassemblés, puis dessinés en deux fois
local COUL = { { 255, 50, 76 }, { 20, 170, 255 }, { 70, 220, 60 }, { 255, 176, 0 }, { 176, 70, 255 }, { 255, 112, 10 }, { 0, 214, 180 }, { 255, 60, 180 }, { 70, 110, 255 }, { 190, 220, 0 } }
local function plein(Q, L, r, g, b, alpha)
    for _, q in ipairs(L) do Q[#Q + 1] = { q[1], q[2], q[3], q[4], r, g, b, alpha } end
end
-- SUNSET PERF 22/12/2026 : comme plein(), mais les rectangles sont gardes avec la liste et seule leur couleur change. Pour les
-- cases seulement : une liste ne doit etre ajoutee qu'une fois par dessin.
local function pleinGarde(Q, L, r, g, b, alpha)
    local G = L.garde
    if not G then
        G = {}
        for k, q in ipairs(L) do G[k] = { q[1], q[2], q[3], q[4] } end
        L.garde = G
    end
    for k = 1, #G do
        local q = G[k]
        q[5], q[6], q[7], q[8] = r, g, b, alpha
        Q[#Q + 1] = q
    end
end
local function poser(m, Q)
    if #Q == 0 then return end
    render.SetMaterial(m)
    mesh.Begin(MATERIAL_QUADS, #Q)
        for _, q in ipairs(Q) do
            local u0, v0, u1, v1 = q[9] or 0, q[10] or 0, q[11] or 0, q[12] or 0
            local r, g, b, a = q[5], q[6], q[7], q[8]
            mesh.Position(q[1]) mesh.TexCoord(0, u0, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
            mesh.Position(q[2]) mesh.TexCoord(0, u1, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
            mesh.Position(q[3]) mesh.TexCoord(0, u1, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
            mesh.Position(q[4]) mesh.TexCoord(0, u0, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        end
    mesh.End()
end

-- Un symbole par-dessus sa case, agrandi et penché
local function symbole(S, f, cle, num, taille, angle)
    local c = f.centres[cle]
    local l, ca, sa = c.l * taille / 2, math.cos(angle), math.sin(angle)
    local function coin(a, b) -- a vers la droite, b vers le haut
        a, b = (a * ca - b * sa) * l, (a * sa + b * ca) * l
        return Vector(c.p.x + f.dx * a + c.ux * b, c.p.y + f.dy * a + c.uy * b, c.p.z + c.uz * b)
    end
    local u, v = num % 8 / 8, math.floor(num / 8) / 4
    S[#S + 1] = { coin(-1, -1), coin(1, -1), coin(1, 1), coin(-1, 1), 255, 255, 255, 255, u, v, u + .125, v + .25 }
end

-- Le trait d'une ligne gagnante, dessiné de gauche à droite (q = 0 à 1) ; suit la courbe de l'écran
local TRAITS = { { .74, .26 }, { .40, .62, 0 }, { .29, 1 }, { .09, .9, 255 } } -- demi-largeur, opacité, gris imposé (sinon la couleur de la ligne)
-- SUNSET PERF 22/12/2026 : une fois tracée en entier, la ligne ne bouge plus : ses rectangles sont gardés dans la forme de la
-- machine (par ligne, longueur et couleur), seule l'opacité change.
local function trait(U, f, l, n, q, c, force)
    local fini = q >= 1
    local garde = fini and f.traits[l]
    garde = garde and garde[n]
    if garde and garde.c == c then
        for _, r in ipairs(garde) do
            r[8] = 255 * r.op * force
            U[#U + 1] = r
        end
        return
    end
    garde = fini and { c = c } or nil
    local P, long = {}, 0
    for k = 0, n + 1 do
        local m = f.centres[math.Clamp(k, 1, n) * 10 + l[math.Clamp(k, 1, n)]]
        P[k + 1] = { m.x + (k == 0 and m.l * .5 or k > n and -m.l * .5 or 0), m.w * f.haut }
        if k > 0 then
            local a, b = P[k], P[k + 1]
            b[3] = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
            long = long + b[3]
        end
    end
    for couche, T in ipairs(TRAITS) do
        local reste, e = long * q, T[1]
        for k = 2, #P do
            local a, b = P[k - 1], P[k]
            if reste <= 0 then break end
            local r = math.min(1, reste / b[3])
            reste = reste - b[3]
            local dx, dw = (b[1] - a[1]) / b[3], (b[2] - a[2]) / b[3]
            local x0, w0, x1, w1 = a[1] - dx * e * .4, a[2] - dw * e * .4, a[1] + (b[1] - a[1]) * r + dx * e * .4, a[2] + (b[2] - a[2]) * r + dw * e * .4
            local nx, nw = -dw * e, dx * e
            local H = f.haut
            local R, G, B = c[1], c[2], c[3]
            if T[3] then R, G, B = T[3], T[3], T[3] end
            U[#U + 1] = { f.point(x0 - nx, (w0 - nw) / H, .28 + couche * .02), f.point(x1 - nx, (w1 - nw) / H, .28 + couche * .02), f.point(x1 + nx, (w1 + nw) / H, .28 + couche * .02), f.point(x0 + nx, (w0 + nw) / H, .28 + couche * .02), R, G, B, 255 * T[2] * force }
            if garde then
                U[#U].op = T[2]
                garde[#garde + 1] = U[#U]
            end
        end
    end
    if garde then
        f.traits[l] = f.traits[l] or {}
        f.traits[l][n] = garde
    end
end

-- La ligne montrée en ce moment : son rang (nil = toutes ensemble) et depuis combien de temps
local function enCours(a, d)
    local n = #a.lignes
    if n < 2 then return nil, d end
    d = d % (n * a.pas + 1.6)
    if d < n * a.pas then return math.floor(d / a.pas) + 1, d % a.pas end
    return nil, d - n * a.pas
end

local function effets(i, a, t, f, d, pres)
    local U, S, D = {}, {}, {} -- dessous, symboles, traits
    if not a.fini then
        for j = 1, #f.bords do
            local q = d - a.temps[j]
            if q >= 0 and q < .2 then plein(U, f.colonnes[j][1], 255, 246, 214, 120 * (1 - q / .2)) end -- éclair à l'arrêt
            if a.attente[j] and q < 0 and d > a.temps[j - 1] then
                local p = .5 + .5 * math.sin(d * 22)
                plein(U, f.colonnes[j][2], 255, 150 + 90 * p, 30 + 60 * p, 255)
                plein(U, f.colonnes[j][1], 255, 190, 60, 26 + 30 * p)
                for k = 1, j - 1 do plein(U, f.colonnes[k][1], 0, 0, 0, 70) end
            end
        end
    elseif a.x > 0 then
        d = d - a.duree
        local rang, depuis = enCours(a, d)
        local une = #a.lignes == 1
        local saute = {} -- case -> { depuis combien de temps, couleur, symbole }
        for r, L in ipairs(a.lignes) do
            if not rang or rang == r then
                local l = t.video and V.Lignes[L[1]] or V.LigneSeule
                for k = 1, L[2] do saute[k * 10 + l[k]] = { depuis - (k - 1) * .055, COUL[(L[1] - 1) % #COUL + 1], L[4] } end
            end
        end
        local p = .5 + .5 * math.sin(d * 8)
        for cle, c in pairs(f.cases) do
            local s = saute[cle]
            if s then
                local C, q = rang and s[2] or { 255, 200, 70 }, math.Clamp(s[1] / .1, 0, 1)
                local m = .26 + .14 * p
                pleinGarde(U, c[1], 255 + (C[1] - 255) * m, 250 + (C[2] - 250) * m, 236 + (C[3] - 236) * m, 255)
                pleinGarde(U, c[2], C[1], C[2], C[3], 255 * q)
            elseif t.video then
                pleinGarde(U, c[1], 0, 0, 0, 165 * math.min(1, d / .12))
            end
        end
        if pres then
            for r, L in ipairs(a.lignes) do
                if not rang or rang == r then
                    trait(D, f, t.video and V.Lignes[L[1]] or V.LigneSeule, L[2], rang and math.min(1, depuis / .2) or une and math.min(1, d / .25) or 1, COUL[(L[1] - 1) % #COUL + 1], rang and 1 or une and 1 or .55 + .35 * p)
                end
            end
        end
        for cle, s in pairs(saute) do
            local q, taille, angle = s[1], 1.02, 0
            if q > 0 then
                taille = 1.06 + .05 * math.sin(d * 8) + .34 * math.exp(-5.5 * q) * math.sin(math.min(math.pi, q * 15))
                angle = a.x >= 10 and .09 * math.sin(d * 9 + cle) or .16 * math.exp(-5 * q) * math.sin(q * 26)
            end
            symbole(S, f, cle, t.symboles[s[3]], taille, angle)
        end
    end
    poser(UNI, U)
    poser(SYMB, S)
    poser(UNI, D)
end

surface.CreateFont("SunsetCasino.Chiffres", { font = "Montserrat Bold", size = 78, weight = 700, extended = true, antialias = true })
surface.CreateFont("SunsetCasino.Moyen", { font = "Montserrat Bold", size = 56, weight = 700, extended = true, antialias = true })
surface.CreateFont("SunsetCasino.Libelle", { font = "Montserrat Bold", size = 38, weight = 700, extended = true, antialias = true })

-- Petits textes de l'écran : crédit, gain, mise, gros lot
local PX = .02
local L_ECRAN = 22.6 / PX
local function textes(i, a, t, gain)
    local F, rot = V.FormeVideo, V.Machine(i).rot
    local c = F.chiffres
    cam.Start3D2D(V.MondeMachine(i, 11.3, c.y, c.z), Angle(0, rot + 180, 90 - c.pente), PX)
        local h = c.haut / PX
        local function boite(x, nom, txt, coul)
            local l = .29 * L_ECRAN
            draw.RoundedBox(10, x * L_ECRAN - l / 2, h * .08, l, h * .87, OR)
            draw.RoundedBox(8, x * L_ECRAN - l / 2 + 5, h * .08 + 5, l - 10, h * .87 - 10, NOIR)
            draw.SimpleText(nom, "SunsetCasino.Libelle", x * L_ECRAN, h * .28, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local police = "SunsetCasino.Libelle"
            for _, f in ipairs({ "SunsetCasino.Chiffres", "SunsetCasino.Moyen" }) do -- la plus grande police qui tient
                surface.SetFont(f)
                if surface.GetTextSize(txt) < l - 24 then police = f break end
            end
            draw.SimpleText(txt, police, x * L_ECRAN, h * .65, coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local moi = chezMoi(a)
        local mise = moi and not (a.t0 and not a.fini) and V.Mises[iMise] or a.mise
        boite(.19, "CRÉDIT", moi and V.Argent(LocalPlayer():getDarkRPVar("money") or 0) or "JOUEUR", OR)
        boite(.5, "GAIN", V.Argent(gain), gain > 0 and VERT or OR)
        boite(.81, "MISE", V.Argent(mise), OR)
    cam.End3D2D()
    c = F.lot
    cam.Start3D2D(V.MondeMachine(i, 11.3, c.y, c.z), Angle(0, rot + 180, 90 - c.pente), PX)
        local h2, txt = c.haut / PX, V.Argent(math.max(mise, V.Mises[1]) * t.gains[1][5])
        surface.SetFont("SunsetCasino.Chiffres")
        local w = surface.GetTextSize(txt) + 60
        draw.RoundedBox(18, L_ECRAN / 2 - w / 2, 2, w, h2 - 4, OR)
        draw.RoundedBox(15, L_ECRAN / 2 - w / 2 + 6, 8, w - 12, h2 - 16, NUIT)
        draw.SimpleText(txt, "SunsetCasino.Chiffres", L_ECRAN / 2, h2 / 2, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- Temps laissé après un tour avant que le suivant parte tout seul : on voit chaque ligne une fois, et l'argent finit de monter
local function pause(a)
    if a.x <= 0 then return .25 end
    return math.max(#a.lignes > 1 and #a.lignes * a.pas + .5 or .9, tempsCompte(a) + (a.x >= 10 and 1.2 or .3))
end

-- Argent qui monte après un gain
local function gagne(a)
    if not a.t0 or not a.fini then return 0 end
    local g = math.floor(a.mise * a.x + .5)
    return math.floor(g * math.min(1, (CurTime() - a.t0 - a.duree) / tempsCompte(a)))
end

-- Appelé par le morceau du décor qui porte les machines ("jeuxhall" ou "jeuxsalle")
function V.DessinerMachines(zone)
    if not next(A) then return end
    local oeil, vue = EyePos(), EyeVector()
    for i, a in pairs(A) do
        local m = V.Machine(i)
        if (m.z < 700) == (zone == "jeuxhall") then
            local dist = (oeil.x - m.x) ^ 2 + (oeil.y - m.y) ^ 2
            -- SUNSET PERF 22/12/2026 : rien pour une machine entierement derriere la camera (elle tient dans 128 u autour de son pied)
            if dist < 640000 and (m.x - oeil.x) * vue.x + (m.y - oeil.y) * vue.y + (m.z - oeil.z) * vue.z > -128 then
                local t, f, d = m.type, forme(i), a.t0 and CurTime() - a.t0 or 99
                local nj, nk, flous = #f.bords, #f.bords[1] - 1, 0
                if a.t0 and d < a.duree then
                    for j = 1, nj do
                        local _, v = reste(a.course[j], a.temps[j], d)
                        if v > 9 then flous = flous + 1 end
                    end
                end
                if flous < nj then
                    render.SetMaterial(NETTE)
                    mesh.Begin(MATERIAL_QUADS, (nj - flous) * nk)
                        rouleau(i, a, t, f, false, d)
                    mesh.End()
                end
                if flous > 0 then
                    render.SetMaterial(FLOUE)
                    mesh.Begin(MATERIAL_QUADS, flous * nk)
                        rouleau(i, a, t, f, true, d)
                    mesh.End()
                end
                if a.t0 and (not a.fini or a.x > 0) then effets(i, a, t, f, d, dist < 160000) end
                if t.video and dist < 90000 then textes(i, a, t, gagne(a)) end
            end
        end
    end
end

-- ------------------------------------------------------------ vue de près
local function jouer()
    local a = A[ecran.i]
    if not a or (a.t0 and not a.fini) or RealTime() < (ecran.prochain or 0) then return end
    ecran.prochain = RealTime() + .25
    ecran.gros, ecran.fete = nil, {}
    net.Start(NET)
    net.WriteUInt(iMise, 4)
    net.SendToServer()
end

local function changerMise(n)
    n = math.Clamp(n, 1, #V.Mises)
    if n == iMise then return end
    iMise = n
    surface.PlaySound("sunseteasy_casino/bouton.wav")
end

local ACTIONS = {
    jouer = jouer,
    mise = function() changerMise(iMise % #V.Mises + 1) end,
    double = function()
        for n = iMise + 1, #V.Mises do
            if V.Mises[n] >= V.Mises[iMise] * 2 then return changerMise(n) end
        end
    end,
    max = function()
        local n = 1
        for k, m in ipairs(V.Mises) do if LocalPlayer():canAfford(m) then n = k end end
        changerMise(n)
    end,
}
local NOMS = { jouer = "Jouer", mise = "Changer la mise", double = "Doubler la mise", max = "Mise maximum" }

local GAUCHE, DROITE, MILIEU = Material("vgui/gradient-l"), Material("vgui/gradient-r"), Material("gui/center_gradient")
local function icone(s, x, y, l, alpha)
    surface.SetMaterial(SYMB)
    surface.SetDrawColor(255, 255, 255, 255 * alpha)
    surface.DrawTexturedRectUV(x, y, l, l, (s % 8) / 8, math.floor(s / 8) / 4, (s % 8 + 1) / 8, (math.floor(s / 8) + 1) / 4)
end

function ouvrir(i)
    local p = V.OuvrirVue(V.MondeMachine(i, 0, 59, 61.5), V.MondeMachine(i, 0, 9, 55.6), 72, function(ply)
        local x, y, z = V.LocalMachine(i, ply:GetPos()) -- debout entre la caméra et la machine
        return x > -26 and x < 26 and y > 18 and y < 80 and z > -40 and z < 70
    end)
    ecran = p
    p.i, p.fete, auto = i, {}, false
    local t = V.Machine(i).type
    local bords = { V.MondeMachine(i, 15, 12, 50), V.MondeMachine(i, -15, 12, 50) }
    local boutons = {}
    for k, b in ipairs(t.video and V.BoutonsVideo or V.BoutonsClassique) do
        boutons[k] = { b[1], V.MondeMachine(i, b[2].x, b[2].y, b[2].z), V.MondeMachine(i, b[2].x + b[3], b[2].y, b[2].z) }
    end

    function p:Think()
        local a = A[self.i]
        if not a or not IsValid(a.ply) or not chezMoi(a) or a.part or (RealTime() > self.depuis + 2 and not LocalPlayer():InVehicle()) then return self:Remove() end
        local neuf, bas = self:Appui(KEY_SPACE)
        if self:Appui(KEY_ENTER) then
            auto = not auto
            surface.PlaySound("sunseteasy_casino/bouton.wav")
            if auto and not a.t0 then neuf = true end
        end
        if neuf or ((bas or auto) and a.fini and CurTime() > a.t0 + a.duree + pause(a)) then jouer() end -- Espace maintenu ou Entrée : les tours s'enchaînent
        if self:Appui(KEY_LEFT) then changerMise(iMise - 1) end
        if self:Appui(KEY_RIGHT) then changerMise(iMise + 1) end
    end
    function p:OnMouseWheeled(s) changerMise(iMise + s) return true end
    function p:OnMousePressed(b) if b == MOUSE_LEFT and self.survol then ACTIONS[self.survol]() end end
    function p:Fin(a)
        if a.x <= 0 then return end
        self.gros = { RealTime(), a }
        for k = 1, a.x >= 50 and 110 or a.x >= 10 and 48 or a.x > 1 and 10 or 0 do -- gerbe de pièces et de symboles gagnants
            local s = (k % 3 == 0) and t.symboles[a.lignes[#a.lignes][4]] or 9
            self.fete[k] = { x = 0, y = 0, vx = math.Rand(-.34, .34), vy = -math.Rand(.55, 1.25), l = math.Rand(.55, 1.15), t = math.Rand(0, 6), part = a.x >= 10 and math.Rand(0, a.x >= 50 and 2.6 or 1.1) or math.Rand(0, .25), s = s }
        end
    end

    function p:Paint(l, h)
        local E, a = Sunset and Sunset.Epure, A[self.i]
        if not E or not a then return end
        local vis = math.min(1, (RealTime() - self.depuis) / .6)
        -- les côtés s'assombrissent : on ne voit plus que sa machine, et les textes se lisent
        local g, d = math.Clamp(math.Round(bords[1]:ToScreen().x), 0, l), math.Clamp(math.Round(bords[2]:ToScreen().x), 0, l)
        local g2, d2 = math.Round(g * .55), math.Round(d + (l - d) * .45)
        surface.SetDrawColor(6, 5, 12, 235 * vis)
        surface.DrawRect(0, 0, g2, h)
        surface.DrawRect(d2, 0, l - d2, h)
        surface.SetMaterial(GAUCHE)
        surface.DrawTexturedRect(g2, 0, g - g2, h)
        surface.SetMaterial(DROITE)
        surface.DrawTexturedRect(d, 0, d2 - d, h)
        -- bouton de la machine sous la souris
        local mx, my, pres = gui.MouseX(), gui.MouseY(), nil
        self.survol = nil
        for _, b in ipairs(boutons) do
            local c, d = b[2]:ToScreen(), b[3]:ToScreen()
            local r, q = math.abs(d.x - c.x) * 1.25, math.Distance(mx, my, c.x, c.y)
            if c.visible and q < r and (not pres or q < pres) then pres, self.survol = q, b[1] end
        end
        self:SetCursor(self.survol and "hand" or "arrow")
        if self.survol then E.Texte(NOMS[self.survol], Sunset:CreateFont("Bold", 15), mx, my - E.U(34), E.cTexte, TEXT_ALIGN_CENTER) end

        -- gain : le montant de la ligne montrée à côté d'elle, le total au-dessus de la machine
        local G, dt = self.gros, FrameTime()
        local milieu = (g + d) / 2
        if G and G[2] == a and a.fini then
            local depuis, x = RealTime() - G[1], a.x
            local c = math.Clamp(depuis / tempsCompte(a), 0, 1)
            local monte = x * c -- le titre change pendant que ça monte
            local titre = monte >= 50 and "GROS LOT !" or monte >= 25 and "Énorme !" or monte >= 10 and "Superbe !" or x > 1 and "Gagné !" or x == 1 and "Mise rendue" or "Petit gain"
            if titre ~= G.titre then G.titre, G.choc = titre, RealTime() end
            local choc = math.max(0, 1 - (RealTime() - G.choc) / .28)
            local grand = x >= 10
            local y = h * (grand and .15 or .13)
            if grand then -- rayons qui tournent derrière le montant
                local force = math.min(1, depuis * 3) * (.75 + .25 * math.sin(depuis * 5))
                draw.NoTexture()
                for k = 0, 11 do
                    local an, e = depuis * .5 + k * math.pi / 6, .11
                    local R = h * (x >= 50 and .46 or .34)
                    surface.SetDrawColor(255, 200, 90, (k % 2 == 0 and 34 or 18) * force)
                    surface.DrawPoly({ { x = milieu, y = y + E.U(40) }, { x = milieu + math.cos(an - e) * R, y = y + E.U(40) + math.sin(an - e) * R }, { x = milieu + math.cos(an + e) * R, y = y + E.U(40) + math.sin(an + e) * R } })
                end
            end
            local alpha = math.min(1, depuis * 8)
            local haut = E.U(grand and 170 or x == 1 and 60 or 110)
            surface.SetMaterial(MILIEU)
            surface.SetDrawColor(6, 5, 12, 235 * alpha)
            surface.DrawTexturedRect(milieu - (d - g) * .85, y - E.U(grand and 48 or 32), (d - g) * 1.7, haut)
            E.Texte(titre, Sunset:CreateFont("Bold", (grand and 44 or 28) + 4 * math.Round(choc * (grand and 5 or 3))), milieu, y, x > 1 and E.cOr or E.cTexte, TEXT_ALIGN_CENTER, nil, alpha)
            if x ~= 1 then
                E.Texte("+ " .. V.Argent(gagne(a)), Sunset:CreateFont("Bold", grand and 64 or 40), milieu, y + E.U(grand and 58 or 40), E.cVert, TEXT_ALIGN_CENTER, nil, alpha)
                if x > 1 then E.Texte("x " .. (math.Round(monte, x >= 10 and 0 or 1)), Sunset:CreateFont("Bold", grand and 26 or 18), milieu, y + E.U(grand and 104 or 68), E.cTexte, TEXT_ALIGN_CENTER, nil, alpha) end
            end
            -- la ligne en cours
            local rang, q = enCours(a, CurTime() - a.t0 - a.duree)
            local L = rang and a.lignes[rang]
            if L then
                local l2 = V.Lignes[L[1]]
                local p2 = forme(self.i).centres[L[2] * 10 + l2[L[2]]].p:ToScreen()
                local C = COUL[(L[1] - 1) % #COUL + 1]
                local bond = math.max(0, 1 - q / .18)
                E.Texte("+ " .. V.Argent(math.floor(a.mise * L[3] + .5)), Sunset:CreateFont("Bold", 32 + 4 * math.Round(bond * 4)), p2.x, p2.y + E.U(38), Color(255, 255, 255), TEXT_ALIGN_CENTER, nil, math.min(1, q * 12))
            end
        end
        for k, q in pairs(self.fete) do -- pièces et symboles lancés du bas de l'écran de la machine, qui retombent
            q.part = q.part - dt
            if q.part <= 0 then
                q.x, q.y, q.vy = q.x + q.vx * dt, q.y + q.vy * dt, q.vy + 1.5 * dt
                local w = E.U(52) * q.l
                local s = q.s == 9 and math.abs(math.cos(RealTime() * 5 + q.t)) or 1 -- les pièces tournent
                surface.SetMaterial(SYMB)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRectUV(milieu + q.x * h - w * s / 2, h * .72 + q.y * h - w / 2, w * s, w, q.s % 8 / 8, math.floor(q.s / 8) / 4, (q.s % 8 + 1) / 8, (math.floor(q.s / 8) + 1) / 4)
                if q.y > .4 then self.fete[k] = nil end
            end
        end

        -- à gauche : la mise et les touches
        local grand, gros, petit = Sunset:CreateFont("Bold", 22), Sunset:CreateFont("Bold", 40), Sunset:CreateFont("Bold", 15)
        local rouge = self.refus and RealTime() - self.refus < 2
        local x, y = math.max(E.U(40), g * .3), h * .5 - E.U(130)
        E.Trait(x - E.U(16), y - E.U(14), E.U(252), E.cOr, vis)
        E.Texte("Mise", grand, x, y, E.cTexte, nil, nil, vis)
        E.Texte(V.Argent(V.Mises[iMise]), gros, x, y + E.U(38), rouge and E.cRouge or E.cOr, nil, nil, vis)
        E.Texte(rouge and "Pas assez d'argent" or ("Tu as " .. V.Argent(LocalPlayer():getDarkRPVar("money") or 0)), petit, x, y + E.U(72), rouge and E.cRouge or E.cGris, nil, nil, vis)
        for k, s in ipairs({ { "ESPACE", "Jouer" }, { "ENTRÉE", auto and "Arrêter les tours" or "Tours à la suite" }, { "MOLETTE", "Changer la mise" }, { "E", "Se lever" } }) do
            local yy = y + E.U(86 + 38 * k)
            E.Texte(s[2], petit, x + E.Touche(x, yy, s[1], 13, vis) + E.U(8), yy, k == 2 and auto and E.cVert or E.cTexte, nil, nil, vis)
        end

        -- à droite : ce que la machine paie
        local n, pas = #t.symboles, E.U(46)
        local X, Y = d + (l - d) * .3, h * .5 - pas * (n + 1) / 2
        E.Trait(X - E.U(16), Y - E.U(14), pas * (n + 1) + E.U(36), E.cOr, vis)
        E.Texte(t.nom, grand, X, Y, E.cOr, nil, nil, vis)
        if t.video then
            for k = 3, 5 do E.Texte(k .. " pareils", petit, X + E.U(66 + (k - 3) * 84), Y + E.U(28), E.cGris, nil, nil, vis) end
        end
        for s, gain in ipairs(t.gains) do
            local yy = Y + pas * s + E.U(12)
            icone(t.symboles[s], X, yy - E.U(19), E.U(38), vis)
            if t.video then
                for k = 3, 5 do if gain[k] then E.Texte("x " .. gain[k], petit, X + E.U(66 + (k - 3) * 84), yy, k == 5 and E.cOr or E.cTexte, nil, nil, vis) end end
            else
                icone(t.symboles[s], X + E.U(40), yy - E.U(19), E.U(38), vis)
                icone(t.symboles[s], X + E.U(80), yy - E.U(19), E.U(38), vis)
                E.Texte("x " .. gain, petit, X + E.U(136), yy, E.cOr, nil, nil, vis)
            end
        end
        E.Texte(t.video and "Depuis la gauche, sur 10 lignes" or "Deux pareils à gauche : mise rendue", petit, X, Y + pas * (n + 1) + E.U(10), E.cGris, nil, nil, vis)
    end
end

function V.Invites.machines(moi)
    local i = V.MachineVisee(moi)
    if not i then return end
    local prise = A[i] and not A[i].part
    return (prise and "Occupée : " or "Jouer : ") .. V.Machine(i).type.nom, prise
end

