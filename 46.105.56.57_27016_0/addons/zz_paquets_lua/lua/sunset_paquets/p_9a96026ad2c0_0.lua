-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_9a96026ad2c0.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/cl_ui.lua",[=[
-- Villa sur l'île : fenêtres et boutons communs aux menus (télé, ambiance, bar, jeux)
local V = SunsetVilla
local UI = {}
V.UI = UI
UI.FOND, UI.LIGNE, UI.CLAIR, UI.GRIS, UI.OR = Color(20, 23, 42, 246), Color(255, 255, 255, 14), Color(238, 240, 255), Color(158, 164, 196), Color(226, 182, 104)
local SOMBRE, OR2 = Color(26, 22, 14), Color(240, 200, 124)

function UI.U(n) return math.Round(n * math.max(.8, ScrH() / 1080)) end

local taille
function UI.Polices()
    if taille == ScrH() then return end
    taille = ScrH()
    for n, p in pairs({ Geant = { 46, 800 }, Titre = { 22, 800 }, Moyen = { 17, 600 }, Petit = { 15, 500 } }) do
        surface.CreateFont("SunsetVilla.M" .. n, { font = "Roboto", size = UI.U(p[1]), weight = p[2], extended = true, antialias = true })
    end
end

function UI.Couper(txt, police, l)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= l then return txt end
    while #txt > 1 and surface.GetTextSize(txt .. "...") > l do txt = V.Tronquer(txt, #txt - 1) end
    return txt .. "..."
end

-- txt : un texte, ou une fonction qui le donne. plein : vrai (ou une fonction) = bouton doré
function UI.Bouton(parent, txt, clic, plein)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte = txt
    b.DoClick = clic
    b.Paint = function(s, l, h)
        local v, p = s:IsHovered() and s:IsEnabled(), plein
        if isfunction(p) then p = p() end
        draw.RoundedBox(7, 0, 0, l, h, p and (v and OR2 or UI.OR) or Color(255, 255, 255, v and 30 or 15))
        draw.SimpleText(isfunction(s.Texte) and s.Texte() or s.Texte, "SunsetVilla.MMoyen", l / 2, h / 2, p and SOMBRE or s:IsEnabled() and UI.CLAIR or UI.GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- Une seule fenêtre de la villa à la fois. f.Dessin(panneau, largeur, hauteur) dessine le contenu.
local ouverte
function UI.Fermer() if IsValid(ouverte) then ouverte:Remove() end end
function UI.Fenetre(titre, l, h)
    UI.Fermer()
    UI.Polices()
    local u = UI.U
    local f = vgui.Create("DFrame")
    ouverte = f
    f:SetSize(u(l), u(h))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()
    f.OnKeyCodePressed = function(s, touche) if touche == KEY_ESCAPE then s:Remove() end end
    f.Paint = function(s, fl, fh)
        if not V.Decor() or not V.Dedans(V.Decor()) then s:Remove() return end
        draw.RoundedBox(12, 0, 0, fl, fh, UI.FOND)
        draw.SimpleText(titre, "SunsetVilla.MTitre", u(20), u(26), UI.CLAIR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if s.Dessin then s:Dessin(fl, fh) end
    end
    local x = UI.Bouton(f, "×", function() f:Remove() end)
    x:SetPos(u(l - 40), u(14))
    x:SetSize(u(26), u(26))
    return f
end

function UI.Poser(p, x, y, l, h) p:SetPos(UI.U(x), UI.U(y)) p:SetSize(UI.U(l), UI.U(h)) return p end

-- Nombre avec des espaces : 12 500
function UI.Nombre(n)
    local s = string.reverse(tostring(math.floor(n)))
    s = string.gsub(s, "(%d%d%d)", "%1 ")
    return string.Trim(string.reverse(s))
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_ambiance.lua",[=[
--[[
    Villa sur l'île : jour, coucher de soleil ou nuit, et mode soirée. Le réglage vaut pour tout le groupe, et seulement pour lui.
    Le serveur ne garde que quatre valeurs ; toutes les lumières sont faites sur le PC de chaque joueur (cl_ambiance.lua, cl_fete.lua).
    État du groupe : amb (ambiance), fete (heure de début, absent = pas de soirée), bpm (battements par minute), phase (heure d'un battement).
]]
local V = SunsetVilla
V.Ambiances = { { "jour", "Jour" }, { "soir", "Coucher de soleil" }, { "nuit", "Nuit" } }
V.BPM, V.BPMMin, V.BPMMax = 124, 60, 190
local CONNUE = {}
for _, a in ipairs(V.Ambiances) do CONNUE[a[1]] = true end

-- Nombre de battements depuis le début, à l'instant t : la partie entière change à chaque temps fort
function V.Battement(t, g)
    return (t - V.Lire(g, "phase", 0)) * V.Lire(g, "bpm", V.BPM) / 60
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Menu")
util.AddNetworkString("SunsetVilla.Maison")

-- Ouvre un menu de la villa chez ce joueur
function V.Menu(ply, nom, donnees)
    net.Start("SunsetVilla.Menu")
    net.WriteString(nom)
    net.WriteType(donnees)
    net.Send(ply)
end
-- Le réglage est pour tout le groupe : seul le propriétaire de la villa y touche
local RESERVE = "Seul le propriétaire de la villa peut changer l'ambiance."
function V.Ouvrir.maison(ply)
    if V.EstProprio(ply) then V.Menu(ply, "maison") else V.Avis(ply, RESERVE) end
end

local ORDRES = {}
function ORDRES.amb(g, v)
    if not CONNUE[v] then return end
    V.Ecrire(g, "amb", v)
    V.Ecrire(g, "avant", nil)
end
function ORDRES.fete(g)
    if V.Lire(g, "fete") then -- fin de soirée : on remet l'ambiance d'avant
        V.Ecrire(g, "fete", nil)
        if V.Lire(g, "avant") then V.Ecrire(g, "amb", V.Lire(g, "avant")) end
        V.Ecrire(g, "avant", nil)
        return
    end
    local amb = V.Lire(g, "amb", "jour")
    if amb ~= "nuit" then
        V.Ecrire(g, "avant", amb)
        V.Ecrire(g, "amb", "nuit")
    end
    if not V.Lire(g, "phase") then V.Ecrire(g, "phase", CurTime()) end
    V.Ecrire(g, "fete", CurTime())
end
-- Rythme choisi au bouton, ou tapé en cadence (v = battements par minute, t = heure du dernier coup)
function ORDRES.rythme(g, v, t)
    if not isnumber(v) or v ~= v then return end
    v = math.Clamp(math.Round(v, 1), V.BPMMin, V.BPMMax)
    local ici = CurTime()
    if not isnumber(t) or math.abs(t - ici) > 3 then -- on garde le battement en cours en place
        t = ici - (V.Battement(ici, g) % 1) * 60 / v
    end
    V.Ecrire(g, "bpm", v)
    V.Ecrire(g, "phase", t)
end

net.Receive("SunsetVilla.Maison", function(taille, ply)
    if taille > 8192 then return end -- un vrai ordre fait quelques dizaines d'octets (client modifié)
    local ordre, v, p = net.ReadString(), net.ReadType(), net.ReadType()
    local t = CurTime()
    if (ply.VillaMaison or 0) > t or not ORDRES[ordre] or not V.PeutMedia(ply) or not V.EstProprio(ply) then return end
    ply.VillaMaison = t + .25
    ORDRES[ordre](V.Groupe(ply), v, p)
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_arcade.lua",[=[
--[[
    Villa sur l'île : la borne d'arcade, un serpent. Le parcours des fruits et la vitesse dépendent seulement d'un nombre de départ :
    le joueur joue chez lui sans attendre le serveur, le serveur rejoue les mêmes virages un instant après et c'est son score qui compte.
    À deux, chacun joue à son tour avec les mêmes fruits ; le meilleur score gagne.
]]
local V = SunsetVilla
local A = {}
V.Arcade = A
A.L, A.H = 22, 15      -- cases
A.RETARD = .6          -- le serveur attend ce temps avant de jouer un pas, pour laisser arriver les virages
A.DIRS = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } } -- haut, droite, bas, gauche

local function hasard(s) s.g = (s.g * 16807) % 2147483647 return s.g end

local function fruit(s)
    local libre = {}
    for y = 1, A.H do for x = 1, A.L do if not s.occ[y * 64 + x] then libre[#libre + 1] = y * 64 + x end end end
    if not libre[1] then s.mort = true return end
    s.f = libre[hasard(s) % #libre + 1]
end

-- Durée du pas en cours : de plus en plus court
function A.Duree(s) return math.max(.068, .15 - .0022 * s.score) end

function A.Neuf(graine)
    local s = { g = graine, c = {}, occ = {}, dir = 2, score = 0, n = 0, t = 0, tete = 4 }
    for x = 1, 4 do s.c[x] = 7 * 64 + 4 + x s.occ[s.c[x]] = true end -- c : cases, de la queue (1er) à la tête
    s.queue = 1
    fruit(s)
    return s
end

-- Un pas. Un serpent de longueur L occupe c[queue] .. c[tete]
function A.Pas(s, dir)
    if s.mort then return end
    s.t = s.t + A.Duree(s)
    s.n = s.n + 1
    if dir and (dir - s.dir) % 2 ~= 0 then s.dir = dir end -- pas de demi-tour
    local d, q = A.DIRS[s.dir], s.c[s.tete]
    local x, y = q % 64 + d[1], math.floor(q / 64) + d[2]
    local n = y * 64 + x
    if n ~= s.f then
        s.occ[s.c[s.queue]] = nil
        s.c[s.queue] = nil
        s.queue = s.queue + 1
    end
    if x < 1 or x > A.L or y < 1 or y > A.H or s.occ[n] then s.mort = true return end
    s.tete = s.tete + 1
    s.c[s.tete], s.occ[n] = n, true
    if n == s.f then
        s.score = s.score + 1
        fruit(s)
    end
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Arcade")
local FICHIER = "sunset_villa_arcade.txt"
local record = util.JSONToTable(file.Read(FICHIER, "DATA") or "") or { nom = "", score = 0 }

--[[
    T : graine, depart (heure du premier pas, absent = attend « prêt »), tours = virages { pas, direction, ... }, scores = { s1, s2 },
    nouveau = numéro de celui qui a battu le record, limite = heure où le tour est perdu s'il n'a pas commencé
]]
hook.Add("SunsetVilla.Entre", "SunsetVilla.Arcade", function(_, g) if V.Lire(g, "rec") ~= record then V.Ecrire(g, "rec", record) end end) -- meilleur score du serveur

local J = V.Jeux.arcade
function J.debut(P)
    local T = P.T
    T.graine, T.scores, T.tours = math.random(1, 2 ^ 30), {}, {}
    T.limite = P.j2 and CurTime() + 60 or CurTime() + 120
end

local function finManche(P, score)
    local T, n = P.T, P.T.tour
    local nom = T.j[n].nom
    P.s = nil
    T.scores[n], T.depart, T.tours = score, nil, {}
    if score > (record.score or 0) then
        record = { nom = V.Tronquer(nom, 20), score = score }
        T.nouveau = n
        file.Write(FICHIER, util.TableToJSON(record))
        V.Ecrire(P.g, "rec", record)
    end
    if not P.j2 then return V.Finir(P) end
    if n == 1 then
        T.tour, T.limite = 2, CurTime() + 60
        return V.Publier(P)
    end
    local a, b = T.scores[1], T.scores[2]
    V.Finir(P, a > b and 1 or b > a and 2 or nil, a == b and "Égalité" or math.max(a, b) .. " à " .. math.min(a, b))
end

J.ordres = {
    pret = function(P, n, _, t)
        local T = P.T
        if T.tour ~= n or T.depart then return end
        T.depart, T.tours, T.limite = t + 1.2, {}, nil
        P.s, P.vir = A.Neuf(T.graine), {}
        V.Publier(P)
    end,
    tourner = function(P, n, v, t)
        local T, s = P.T, P.s
        if T.tour ~= n or not s or s.mort or not istable(v) or not isnumber(v[1]) or v[1] ~= v[1] or not A.DIRS[v[2]] then return end
        local pas = math.floor(v[1])
        if pas > s.n + 60 then return end
        if pas <= s.n then pas = s.n + 1 end -- arrivé trop tard : joué au prochain pas
        while P.vir[pas] do pas = pas + 1 end
        if pas > s.n + 60 then return end -- la file est pleine (client modifié) : un vrai joueur a 3 virages d'avance au plus
        P.vir[pas] = v[2]
        T.tours[#T.tours + 1], T.tours[#T.tours + 2] = pas, v[2]
        local L = V.Membres(P.g)
        if not L[1] then return end
        net.Start("SunsetVilla.Arcade")
        net.WriteUInt(pas, 16)
        net.WriteUInt(v[2], 3)
        net.Send(L)
    end,
}

function J.suivre(P, t)
    local T, s = P.T, P.s
    if s then
        while not s.mort and T.depart + s.t + A.Duree(s) + A.RETARD <= t do
            local p = s.n + 1
            A.Pas(s, P.vir[p])
            P.vir[p] = nil
        end
        if s.mort then finManche(P, s.score) end
    elseif T.limite and t > T.limite then
        if not P.j2 then return V.Finir(P) end
        finManche(P, 0)
    end
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_billard.lua",[=[
--[[
    Villa sur l'île : le billard américain. Le calcul des billes est ici, le même sur le serveur et chez les joueurs : le serveur n'envoie que
    le coup (direction, force, effet) et tout le monde voit rouler la même chose. Le serveur calcule aussi le coup et décide des points.
    Repère de la table : x dans la longueur, y dans la largeur, milieu = 0, 0. Mesures de deco_ile.py (billard).
]]
local V = SunsetVilla
local B = {}
V.Billard = B
B.X, B.Y, B.Z = -352, 212, 184.4 + 30.2                 -- milieu du tapis dans la villa
B.R = 1.36                                              -- rayon d'une bille
B.TETE = -22.6                                          -- place de la blanche
B.MAX, B.TEMPS = 340, 45                                -- vitesse maximum ; secondes pour jouer
local R, sqrt, floor, max, abs = B.R, math.sqrt, math.floor, math.max, math.abs
local NX, NY = 42.7, 20.7                               -- nez des bandes

-- Bandes : segments que les billes ne traversent pas (nez, puis les côtés coupés vers les poches)
local S = {}
local function seg(a, b, c, d) S[#S + 1] = { a, b, c, d } end
for _, sy in ipairs({ -1, 1 }) do
    for _, sx in ipairs({ -1, 1 }) do
        seg(sx * 5.1, sy * NY, sx * 39.1, sy * NY)
        seg(sx * 5.1, sy * NY, sx * 3.4, sy * 23.6)
        seg(sx * 39.1, sy * NY, sx * 41.2, sy * 23.8)
        seg(sx * NX, sy * 17.1, sx * 45.8, sy * 19.2)
    end
end
for _, sx in ipairs({ -1, 1 }) do seg(sx * NX, -17.1, sx * NX, 17.1) end
local POCHES = { { -45, -23, 4 }, { 0, -24.4, 3.5 }, { 45, -23, 4 }, { -45, 23, 4 }, { 0, 24.4, 3.5 }, { 45, 23, 4 } }
B.Poches, B.Bandes = POCHES, S

-- Triangle de départ. Valeurs arrondies au 1/256 : identiques après l'envoi sur le réseau.
local function rond(v) return floor(v * 256 + .5) / 256 end
B.Rond = rond
local ORDRE = { 1, 9, 2, 10, 8, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15 }
function B.Placer()
    local b, k = { x = {}, y = {} }, 0
    b.x[0], b.y[0] = rond(B.TETE), 0
    for i = 0, 4 do
        for j = 0, i do
            k = k + 1
            b.x[ORDRE[k]], b.y[ORDRE[k]] = rond(22.6 + i * R * 1.76), rond((j - i / 2) * R * 2.04)
        end
    end
    return b
end

-- Coup en cours : positions, vitesses, roulement (wx, wy = vitesse du bas de la bille si elle roulait)
function B.Lancer(b, dx, dy, force, effet)
    local s = { x = {}, y = {}, vx = {}, vy = {}, wx = {}, wy = {}, n = 0, tombees = {}, bandes = 0 }
    for i = 0, 15 do
        if b.x[i] then s.x[i], s.y[i], s.vx[i], s.vy[i], s.wx[i], s.wy[i] = b.x[i], b.y[i], 0, 0, 0, 0 end
    end
    s.vx[0], s.vy[0] = dx * force, dy * force
    s.wx[0], s.wy[0] = s.vx[0] * effet, s.vy[0] * effet
    return s
end

local PAS = 1 / 100
B.Pas = PAS
-- Avance le coup d'un centième de seconde. Rend faux quand tout est arrêté. Seulement + - * / et racine : même résultat partout.
function B.Avancer(s)
    local x, y, vx, vy, wx, wy = s.x, s.y, s.vx, s.vy, s.wx, s.wy
    local vite = 0
    for i = 0, 15 do
        if x[i] then
            local v2 = vx[i] * vx[i] + vy[i] * vy[i]
            if v2 > vite then vite = v2 end
        end
    end
    vite = sqrt(vite)
    local n = max(1, floor(vite * PAS / .5) + 1)
    local dt = PAS / n
    for _ = 1, n do
        for i = 0, 15 do
            if x[i] then
                local a, c = vx[i], vy[i]
                -- le bas de la bille glisse sur le tapis : elle finit par rouler
                local gx, gy = a - wx[i], c - wy[i]
                local g = sqrt(gx * gx + gy * gy)
                if g > .01 then
                    local f = 78 * dt / g
                    if f * 3.5 > 1 then f = 1 / 3.5 end
                    a, c = a - gx * f, c - gy * f
                    wx[i], wy[i] = wx[i] + gx * f * 2.5, wy[i] + gy * f * 2.5
                end
                local v = sqrt(a * a + c * c)
                if v > 0 then
                    local f = (4.2 + .16 * v) * dt / v
                    if f >= 1 or v < .35 and g < .5 then a, c, wx[i], wy[i] = 0, 0, 0, 0 else a, c, wx[i], wy[i] = a * (1 - f), c * (1 - f), wx[i] * (1 - f), wy[i] * (1 - f) end
                end
                vx[i], vy[i] = a, c
                x[i], y[i] = x[i] + a * dt, y[i] + c * dt
            end
        end
        for i = 0, 14 do
            if x[i] then
                for j = i + 1, 15 do
                    if x[j] then
                        local dx, dy = x[j] - x[i], y[j] - y[i]
                        local d2 = dx * dx + dy * dy
                        if d2 < 4 * R * R and d2 > 0 then
                            local d = sqrt(d2)
                            dx, dy = dx / d, dy / d
                            local e = R - d / 2
                            x[i], y[i], x[j], y[j] = x[i] - dx * e, y[i] - dy * e, x[j] + dx * e, y[j] + dy * e
                            local q = (vx[i] - vx[j]) * dx + (vy[i] - vy[j]) * dy
                            if q > 0 then
                                q = q * .975
                                vx[i], vy[i], vx[j], vy[j] = vx[i] - q * dx, vy[i] - q * dy, vx[j] + q * dx, vy[j] + q * dy
                                if i == 0 and not s.touchee then s.touchee = j end
                                if s.choc then s.choc(x[j], y[j], q, 1) end
                            end
                        end
                    end
                end
            end
        end
        for i = 0, 15 do
            local px, py = x[i], y[i]
            if px and (abs(px) > 37 or abs(py) > 18) then
                for _, p in ipairs(POCHES) do
                    if (px - p[1]) * (px - p[1]) + (py - p[2]) * (py - p[2]) < p[3] * p[3] then
                        if s.choc then s.choc(px, py, sqrt(vx[i] * vx[i] + vy[i] * vy[i]), 3, i, p) end
                        s.tombees[#s.tombees + 1] = i
                        x[i], y[i], px = nil, nil, nil
                        break
                    end
                end
                if px then
                    for _, q in ipairs(S) do
                        local ax, ay = q[1], q[2]
                        local ux, uy = q[3] - ax, q[4] - ay
                        local k = ((px - ax) * ux + (py - ay) * uy) / (ux * ux + uy * uy)
                        if k < 0 then k = 0 elseif k > 1 then k = 1 end
                        local nx, ny = px - ax - ux * k, py - ay - uy * k
                        local d2 = nx * nx + ny * ny
                        if d2 < R * R and d2 > 0 then
                            local d = sqrt(d2)
                            nx, ny = nx / d, ny / d
                            px, py = px + nx * (R - d), py + ny * (R - d)
                            local v = vx[i] * nx + vy[i] * ny
                            if v < 0 then
                                vx[i], vy[i] = vx[i] - 1.76 * v * nx, vy[i] - 1.76 * v * ny
                                wx[i], wy[i] = vx[i] * .6, vy[i] * .6
                                s.bandes = s.bandes + 1
                                if s.choc then s.choc(px, py, -v, 2) end
                            end
                        end
                    end
                    -- filet : jamais hors de la table
                    if abs(px) > 47 or abs(py) > 27 then px, py, vx[i], vy[i] = px > 0 and 40 or -40, py > 0 and 18 or -18, 0, 0 end
                    x[i], y[i] = px, py
                end
            end
        end
    end
    s.n = s.n + 1
    if s.n > 3000 then return false end
    for i = 0, 15 do
        if x[i] and (vx[i] ~= 0 or vy[i] ~= 0 or wx[i] ~= 0 or wy[i] ~= 0) then return true end
    end
    return false
end

-- Place libre pour une bille, au plus près de x, y
function B.Libre(b, x, y)
    for k = 0, 40 do
        for _, s in ipairs({ 1, -1 }) do
            local px, ok = x - s * k * .7, abs(x - s * k * .7) < 40
            for i = 0, 15 do
                if ok and b.x[i] and (b.x[i] - px) ^ 2 + (b.y[i] - y) ^ 2 < 4.4 * R * R then ok = false end
            end
            if ok then return rond(px), rond(y) end
        end
    end
    return rond(x), rond(y)
end

-- 1 = pleines (1 à 7), 2 = rayées (9 à 15)
function B.Camp(i) return i >= 1 and i <= 7 and 1 or i >= 9 and 2 or nil end
function B.Reste(b, camp)
    local n = 0
    for i = 1, 15 do if b.x[i] and B.Camp(i) == camp then n = n + 1 end end
    return n
end

if CLIENT then return end

--[[
    T : b = billes { x, y }, camp = { camp du joueur 1, du joueur 2 } (absent = table ouverte), coup = { dx, dy, f, e, t } pendant que ça roule,
    limite = heure où le tour passe, info = dernière nouvelle, no = numéro du coup
]]
local J = V.Jeux.billard
function J.debut(P)
    local T = P.T
    T.b, T.camp, T.no, T.info = B.Placer(), nil, 0, nil
    T.limite = P.j2 and CurTime() + B.TEMPS + 8 or nil
    P.casse, P.retards = true, { 0, 0 }
end

local function tour(P, change, info)
    local T = P.T
    if change then V.Passer(P) end
    T.info = info
    T.limite = P.j2 and CurTime() + B.TEMPS or nil
end

local function nomDe(P, n) return P.T.j[n].nom end

-- Toutes les billes sont arrêtées : fautes, points, tour suivant
local function juger(P, s)
    local T, n = P.T, P.T.tour
    T.coup, P.sim = nil, nil
    local blanche, noire, bonnes = false, false, 0
    local camp = T.camp and T.camp[n]
    local restait = camp and B.Reste(T.b, camp) or 99
    for _, i in ipairs(s.tombees) do if i == 0 then blanche = true elseif i == 8 then noire = true end end
    local b = { x = {}, y = {} }
    for i = 0, 15 do if s.x[i] then b.x[i], b.y[i] = rond(s.x[i]), rond(s.y[i]) end end
    T.b = b
    if blanche then b.x[0], b.y[0] = B.Libre(b, B.TETE, 0) end

    if not P.j2 then
        if noire or B.Reste(b, 1) + B.Reste(b, 2) == 0 then T.b = B.Placer() T.info = "Nouvelle partie" else T.info = blanche and "La blanche est tombée" or nil end
        return V.Publier(P)
    end

    if noire then
        if P.casse then -- à la casse, elle revient sur la table
            b.x[8], b.y[8] = B.Libre(b, 22.6, 0)
        else
            local gagne = restait == 0 and not blanche and s.touchee == 8
            return V.Finir(P, gagne and n or 3 - n, gagne and "la noire est rentrée" or nomDe(P, n) .. " a rentré la noire " .. (restait == 0 and "avec une faute" or "trop tôt"))
        end
    end
    local faute
    if blanche then faute = "la blanche est tombée"
    elseif not s.touchee then faute = "aucune bille touchée"
    elseif camp and restait > 0 and B.Camp(s.touchee) ~= camp then faute = "mauvaise bille touchée"
    elseif camp and restait == 0 and s.touchee ~= 8 then faute = "il fallait toucher la noire" end
    if not T.camp and not faute and not P.casse then
        for _, i in ipairs(s.tombees) do
            local c = B.Camp(i)
            if c then
                T.camp = n == 1 and { c, 3 - c } or { 3 - c, c }
                camp = c
                break
            end
        end
    end
    for _, i in ipairs(s.tombees) do if B.Camp(i) and (not camp or B.Camp(i) == camp) then bonnes = bonnes + 1 end end
    P.casse = false
    tour(P, faute or bonnes == 0, faute and "Faute de " .. nomDe(P, n) .. " : " .. faute or nil)
    V.Publier(P)
end

J.ordres = {
    -- v = { dx, dy (en 32768e), force (0 à 1000), effet (-100 à 100) }
    tirer = function(P, n, v, t)
        local T = P.T
        if T.phase ~= "jeu" or T.coup or (P.j2 and T.tour ~= n) or not istable(v) then return end
        for i = 1, 4 do if not isnumber(v[i]) or v[i] ~= v[i] or abs(v[i]) > 40000 then return end v[i] = floor(v[i]) end
        local l = sqrt(v[1] * v[1] + v[2] * v[2])
        if l < 30000 or l > 35000 then return end
        local f, e = math.Clamp(v[3], 10, 1000), math.Clamp(v[4], -100, 100)
        T.no = T.no + 1
        T.coup = { v[1], v[2], f, e, t + .15 }
        T.limite, T.info = nil, nil
        P.retards[n] = 0
        P.sim, P.calcule = B.Lancer(T.b, v[1] / 32768, v[2] / 32768, f / 1000 * B.MAX, e / 100), nil
        V.Publier(P)
    end,
    -- la queue du joueur qui vise, pour les autres : pas enregistrée, juste relayée
    viser = function(P, n, v, t)
        if P.T.coup or (P.j2 and P.T.tour ~= n) or (P.relais or 0) > t or not istable(v) or not isnumber(v[1]) or not isnumber(v[2]) then return end
        P.relais = t + .1
        local L = {}
        for _, ply in ipairs(V.Membres(P.g)) do if ply ~= P.j[n] then L[#L + 1] = ply end end
        if not L[1] then return end
        net.Start("SunsetVilla.Queue", true)
        net.WriteFloat(v[1])
        net.WriteFloat(math.Clamp(v[2], 0, 1))
        net.Send(L)
    end,
}
util.AddNetworkString("SunsetVilla.Queue")

function J.suivre(P, t)
    local T, s = P.T, P.sim
    if s then -- le coup est calculé en avance, par petits morceaux, et jugé quand les joueurs le voient finir
        if not P.calcule then
            for _ = 1, 60 do if not B.Avancer(s) then P.calcule = true break end end
        end
        if P.calcule and t >= T.coup[5] + s.n * PAS + .25 then juger(P, s) end
        return
    end
    if P.j2 and T.limite and t > T.limite then
        local n = T.tour
        P.retards[n] = P.retards[n] + 1
        if P.retards[n] >= 2 then return V.Finir(P, 3 - n, nomDe(P, n) .. " ne joue plus") end
        tour(P, true, nomDe(P, n) .. " n'a pas joué à temps")
        V.Publier(P)
    end
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_conso.lua",[=[
--[[
    Villa sur l'île : se servir au bar et dans le frigo. On reçoit un SWEP (lua/weapons/sunset_villa_conso.lua) à boire ou à manger,
    tenu en main comme une arme : il est donc caché avec le joueur pour les autres groupes. Il disparaît une fois fini ou en sortant.
    Ajouter un produit = une ligne ici + sa forme dans _outils/qg_dubai/conso.py (même ordre).
]]
local V = SunsetVilla
V.ClasseConso = "sunset_villa_conso"

-- boire : se boit, sinon se mange. n : nombre de gorgées ou de bouchées. faim : points de faim rendus en tout. ivre : ivresse du verre entier, 1 = trou noir (en moins : fait redescendre). bar, frigo : où on le trouve
V.Consos = {
    { id = "jus", nom = "Jus d'orange", boire = true, n = 4, faim = 15, bar = true, frigo = true },
    { id = "biere", nom = "Bière", boire = true, n = 5, faim = 10, ivre = .3, bar = true, frigo = true },
    { id = "cocktail", nom = "Cocktail", boire = true, n = 4, faim = 10, ivre = .4, bar = true },
    { id = "eau", nom = "Eau fraîche", boire = true, n = 4, faim = 5, ivre = -.15, bar = true, frigo = true },
    { id = "cafe", nom = "Café", boire = true, n = 3, faim = 5, ivre = -.25, bar = true, frigo = true },
    { id = "burger", nom = "Burger", n = 4, faim = 60, frigo = true },
    { id = "pizza", nom = "Part de pizza", n = 3, faim = 40, frigo = true },
    { id = "croissant", nom = "Croissant", n = 3, faim = 25, bar = true, frigo = true },
    { id = "donut", nom = "Donut", n = 3, faim = 25, frigo = true },
}
V.ConsoParId = {}
for i, c in ipairs(V.Consos) do c.i = i V.ConsoParId[c.id] = c end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Conso")

-- Dans un QG, seules les armes de cette liste peuvent être tenues : le produit en fait partie
local function permettre()
    local C = SunsetQG and SunsetQG.Config
    if C and C.Armes then C.Armes[V.ClasseConso] = true end
end
permettre()
hook.Add("InitPostEntity", "SunsetVilla.Conso", permettre)

function V.Ouvrir.bar(ply) ply.VillaLieu = "bar" V.Menu(ply, "conso", "bar") end
function V.Ouvrir.cuisine(ply) ply.VillaLieu = "frigo" V.Menu(ply, "conso", "frigo") end

function V.Servir(ply, id)
    local c = V.ConsoParId[id]
    if not c then return false end
    permettre()
    local w = ply:GetWeapon(V.ClasseConso)
    if not IsValid(w) then w = ply:Give(V.ClasseConso, true) end
    if not IsValid(w) then return false end
    w:Remplir(c.i)
    ply:SelectWeapon(V.ClasseConso)
    return true
end

-- Un peu de faim en moins à chaque bouchée (jauge du serveur), rien si le serveur n'a pas de faim
function V.Nourrir(ply, n)
    if not ply.getDarkRPVar or not ply.setSelfDarkRPVar then return end
    local e = ply:getDarkRPVar("Energy")
    if e then ply:setSelfDarkRPVar("Energy", math.Clamp(e + n, 0, 100)) end
end

local LIEUX = { bar = Vector(584, -349, 48), frigo = Vector(268, 300, 60) }
net.Receive("SunsetVilla.Conso", function(_, ply)
    local id, t = net.ReadString(), CurTime()
    local c, lieu, d = V.ConsoParId[id], ply.VillaLieu, V.Decor()
    if (ply.VillaConso or 0) > t or not c or not lieu or not c[lieu] or not d or not V.PeutMedia(ply) or ply:InVehicle() then return end
    if (ply:GetPos() - d:GetPos()):DistToSqr(LIEUX[lieu]) > 48400 then return end
    ply.VillaConso = t + .8
    V.Servir(ply, id)
end)

local function reprendre(ply)
    if IsValid(ply) and ply:HasWeapon(V.ClasseConso) then ply:StripWeapon(V.ClasseConso) end
end
hook.Add("SunsetVilla.Sort", "SunsetVilla.Conso", reprendre)
timer.Create("SunsetVilla.Conso", 3, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not V.Presents[ply] then reprendre(ply) end
    end
end)
-- Ni lâché, ni ramassé, ni rangé dans l'inventaire
hook.Add("canDropWeapon", "SunsetVilla.Conso", function(_, w) if IsValid(w) and w:GetClass() == V.ClasseConso then return false end end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_flechettes.lua",[=[
--[[
    Villa sur l'île : les fléchettes. Cinq volées de trois, le plus gros total gagne (à égalité, une volée de plus, deux fois au maximum).
    On vise à la souris, la main tremble un peu ; clic maintenu : un cercle se resserre puis s'élargit, on lâche quand il est petit.
    Le serveur mesure lui-même la durée de l'appui et tire la dispersion : le client n'envoie que l'endroit visé.
]]
local V = SunsetVilla
local F = {}
V.Flechettes = F
F.X, F.Y, F.Z = -464.3, 152, 246.4  -- milieu de la cible, qui regarde vers +x
F.VOLEES, F.TEMPS, F.TOUR = 5, 30, 1.15 -- secondes pour lancer ; durée d'un aller-retour du cercle
local ORDRE = { 20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5 }
local U = 34 / 768 -- unités par point de l'image de la cible

-- Points d'une fléchette plantée à u (vers la droite du joueur) et v (vers le haut) du milieu, et son nom
function F.Points(u, v)
    local r = math.sqrt(u * u + v * v) / U
    if r < 16 then return 50, "Plein centre" end
    if r < 32 then return 25, "Centre" end
    if r > 300 then return 0, "À côté" end
    local n = ORDRE[math.floor((math.deg(math.atan2(u, v)) + 369) / 18) % 20 + 1]
    if r > 280 then return n * 2, "Double " .. n end
    if r > 168 and r < 184 then return n * 3, "Triple " .. n end
    return n, tostring(n)
end

-- Taille du cercle après d secondes d'appui : 1 = large, 0 = serré
function F.Cercle(d) return .5 + .5 * math.cos(2 * math.pi * math.max(0, d) / F.TOUR) end
-- Écart type de la dispersion, en unités
function F.Ecart(c) return .34 + 4.4 * c ^ 1.2 end

if CLIENT then return end

--[[
    T : fl = fléchettes de la volée { u, v, points, heure }, tot = { total 1, total 2 }, volee, reste = fléchettes en main, derniere = texte,
    limite = heure où la volée passe
]]
local J = V.Jeux.flechettes
function J.debut(P)
    local T = P.T
    T.fl, T.tot, T.volee, T.reste, T.max = {}, { 0, 0 }, 1, 3, F.VOLEES
    T.limite = CurTime() + F.TEMPS + 8
    P.retards = { 0, 0 }
end

local function finVolee(P)
    local T = P.T
    P.pause = nil
    if not P.j2 or T.tour == 2 then
        if T.volee >= T.max then
            if not P.j2 then
                T.derniere = "Total : " .. T.tot[1]
                return V.Finir(P)
            end
            local a, b = T.tot[1], T.tot[2]
            if a ~= b then return V.Finir(P, a > b and 1 or 2, math.max(a, b) .. " à " .. math.min(a, b)) end
            if T.max >= F.VOLEES + 2 then return V.Finir(P, nil, "Égalité") end
            T.max = T.max + 1
        end
        T.volee = T.volee + 1
    end
    V.Passer(P)
    T.fl, T.reste, T.derniere = {}, 3, nil
    T.limite = CurTime() + F.TEMPS
    V.Publier(P)
end

J.ordres = {
    armer = function(P, n, _, t)
        if P.pause or P.T.tour ~= n or P.T.reste <= 0 then return end
        P.arme = t
    end,
    lancer = function(P, n, v, t)
        local T, d = P.T, P.arme and t - P.arme
        if P.pause or T.tour ~= n or T.reste <= 0 or not d or not istable(v) or not isnumber(v[1]) or not isnumber(v[2]) or v[1] ~= v[1] or v[2] ~= v[2] then return end
        P.arme = nil
        if d < .12 then return end
        -- le réseau décale un peu la mesure : on prend le meilleur moment à quatre centièmes près
        local c = math.min(F.Cercle(d - .04), F.Cercle(d), F.Cercle(d + .04))
        local e = F.Ecart(c)
        local r, a = e * math.sqrt(-2 * math.log(1 - math.random() * .98)), math.random() * 2 * math.pi
        local u, w = math.Clamp(v[1], -18, 18) + r * math.cos(a), math.Clamp(v[2], -18, 18) + r * math.sin(a)
        u, w = math.Round(math.Clamp(u, -26, 26), 2), math.Round(math.Clamp(w, -26, 26), 2)
        local pts, nom = F.Points(u, w)
        T.fl[#T.fl + 1] = { u, w, pts, t }
        T.reste = T.reste - 1
        T.tot[n] = T.tot[n] + pts
        T.derniere = nom
        T.limite = t + F.TEMPS
        P.retards[n] = 0
        if T.reste == 0 then P.pause, T.limite = t + 2.4, nil end
        V.Publier(P)
    end,
}

function J.suivre(P, t)
    local T = P.T
    if P.pause then
        if t > P.pause then finVolee(P) end
    elseif T.limite and t > T.limite then
        local n = T.tour
        P.retards[n] = P.retards[n] + 1
        if not P.j2 then return V.Finir(P) end
        if P.retards[n] >= 2 then return V.Finir(P, 3 - n, T.j[n].nom .. " ne joue plus") end
        finVolee(P)
    end
end
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_groupe.lua",[=[
--[[
    Villa sur l'île : un état à part pour chaque groupe.
    Tout ce qui change dans la villa (ambiance, soirée, feux, jets d'eau, télé, places prises, parties en cours) est rangé par groupe,
    et n'est envoyé qu'aux joueurs de ce groupe. Deux groupes au même endroit ne voient donc jamais les réglages de l'autre.
    Groupe = numéro de session du QG (addon sunseteasy_qg), ou 0 quand il n'y en a pas (essai en solo).
]]
local V = SunsetVilla

-- Coupe un texte à n octets, jamais au milieu d'un « é » ou d'un emoji : utf8.offset plante sur un caractère abîmé
function V.Tronquer(s, n)
    if #s <= n then return s end
    while n > 0 and bit.band(string.byte(s, n + 1), 0xC0) == 0x80 do n = n - 1 end
    return string.sub(s, 1, n)
end

function V.Groupe(ply)
    local Q = SunsetQG
    return Q and Q.SessionDe and Q.SessionDe(ply) or 0
end

-- Origine du décor, en trois nombres. Il ne bouge pas : relue seulement s'il change, et une fois par seconde.
-- (SUNSET PERF 21/12/2026 : avant, un Vector neuf à chaque question, plus de 1 000 par seconde rien que sur le serveur)
local vuPour, vuJusqua, ox, oy, oz = nil, 0, 0, 0, 0
function V.Origine(d)
    local t = RealTime()
    if d ~= vuPour or t > vuJusqua then
        local o = d:GetPos()
        vuPour, vuJusqua, ox, oy, oz = d, t + 1, o.x, o.y, o.z
    end
    return ox, oy, oz
end

-- Cette position est dans la villa (même boîte que les limites du décor)
function V.Contient(p)
    local d, a, b = V.Decor(), V.Min, V.Max
    if not d or not a then return false end
    local x0, y0, z0 = V.Origine(d)
    local x, y, z = p.x - x0, p.y - y0, p.z - z0
    return x > a.x and x < b.x and y > a.y and y < b.y and z > a.z and z < b.z
end

function V.DansZone(ply)
    if not V.Decor() then return false end
    return V.Contient(ply:GetPos())
end

-- SUNSET PERF 21/12/2026 : joueurs dans la villa ou tout près, des deux côtés (serveur : avec la présence, 5 fois par seconde ;
-- joueur : 4 fois par seconde). La nage, les pas, les lits, les remous et les soins ne regardent plus qu'eux, au lieu de la ville entière.
-- La marge (400 autour, 1 000 en hauteur) dépasse ce qu'on parcourt, ou tombe, entre deux passages.
V.Proches = V.Proches or setmetatable({}, { __mode = "k" }) -- la même table après un rechargement : sh_nage.lua la garde
local proches = V.Proches
local LARGE, HAUT = 400, 1000
local function majProches()
    local d, a, b = V.Decor(), V.Min, V.Max
    if not d or not a then
        for ply in pairs(proches) do proches[ply] = nil end
        return
    end
    local x0, y0, z0 = V.Origine(d)
    local x1, x2, y1, y2, z1, z2 = x0 + a.x - LARGE, x0 + b.x + LARGE, y0 + a.y - LARGE, y0 + b.y + LARGE, z0 + a.z - HAUT, z0 + b.z + HAUT
    for _, ply in player.Iterator() do
        local p = ply:GetPos()
        local x, y, z = p.x, p.y, p.z
        if x > x1 and x < x2 and y > y1 and y < y2 and z > z1 and z < z2 then
            proches[ply] = true
        elseif proches[ply] then
            proches[ply] = nil
            if CLIENT then ply.VillaMouille = nil end -- sorti de l'eau (remous, cl_effets.lua)
        end
    end
end

-- Le propriétaire du QG où se trouve ce joueur. Sans session (essai en solo, !villa) : un superadmin.
function V.EstProprio(ply)
    local Q = SunsetQG
    if Q and V.Groupe(ply) ~= 0 then
        if CLIENT then return Q.Etat ~= nil and Q.Etat.bMoi == true end
        return ply.SunsetQG ~= nil and ply:SteamID64() == ply.SunsetQG.proprio
    end
    return game.SinglePlayer() or ply:IsSuperAdmin()
end

-- Tracés : les joueurs ne comptent pas, ceux des autres groupes sont au même endroit sans qu'on les voie
function V.SansJoueurs(e) return not e:IsPlayer() end

if CLIENT then
    timer.Create("SunsetVilla.Proches", .25, 0, majProches)

    local moi = { g = -1, e = {} }
    local image, bon = -1, false -- l'état reçu est-il celui de mon groupe ? Vérifié une fois par image (une soirée fait plus de 1 000 lectures par image)

    -- Valeur dans l'état de mon groupe. Le premier nombre ne sert que côté serveur.
    function V.Lire(_, cle, defaut)
        local n = FrameNumber()
        if n ~= image then
            local ply = LocalPlayer()
            image, bon = n, IsValid(ply) and moi.g == V.Groupe(ply)
        end
        if not bon then return defaut end
        local v = moi.e[cle]
        if v == nil then return defaut end
        return v
    end

    net.Receive("SunsetVilla.Etat", function()
        local complet, g = net.ReadBool(), net.ReadUInt(32)
        if complet then
            moi = { g = g, e = {} }
            for _ = 1, net.ReadUInt(10) do
                local cle = net.ReadString()
                moi.e[cle] = net.ReadType()
            end
            image = -1
            hook.Run("SunsetVilla.Etat")
            return
        end
        local cle = net.ReadString()
        local v = net.ReadType()
        if g ~= moi.g then return end
        moi.e[cle] = v
        hook.Run("SunsetVilla.Etat", cle, v)
    end)
    return
end

util.AddNetworkString("SunsetVilla.Etat")

-- Petit message pour un joueur
function V.Avis(ply, txt)
    if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 5, txt) else ply:ChatPrint(txt) end
end

-- Un QG dont l'arrivée est dans la villa occupe toute la villa : étage, fond de la piscine et plage compris. Sans ça, le rayon
-- réglé dans /qgadmin (600 au départ) ferait sortir les joueurs de leur session dès qu'ils s'éloignent de l'arrivée.
local function agrandir()
    local Q = SunsetQG
    if not Q or not Q.DansLieu or Q.DansLieu == V.DansLieu then return end
    local origine = Q.DansLieu
    V.DansLieu = function(l, v)
        if l.arrivee and V.Contient(l.arrivee) then return V.Contient(v) end
        return origine(l, v)
    end
    Q.DansLieu = V.DansLieu
end
hook.Add("InitPostEntity", "SunsetVilla.Lieu", agrandir)
local etats = {}                                       -- groupe -> { clé = valeur }
local presents = setmetatable({}, { __mode = "k" })    -- joueur -> groupe dont il connaît l'état
local vides = {}                                       -- groupe -> depuis quand il n'y a plus personne
V.Etats, V.Presents = etats, presents

function V.Lire(g, cle, defaut)
    local e = etats[g]
    local v = e and e[cle]
    if v == nil then return defaut end
    return v
end

-- Joueurs de ce groupe, dans la villa
function V.Membres(g)
    local L = {}
    for ply, q in pairs(presents) do
        if q == g and IsValid(ply) then L[#L + 1] = ply end
    end
    return L
end

-- Change une valeur (nil = oubliée) et prévient le groupe. Une table est toujours renvoyée en entier.
function V.Ecrire(g, cle, v)
    local e = etats[g]
    if not e then
        if v == nil then return end
        e = {}
        etats[g] = e
    end
    if e[cle] == v and not istable(v) then return end
    e[cle] = v
    local L = V.Membres(g)
    if not L[1] then return end
    net.Start("SunsetVilla.Etat")
    net.WriteBool(false)
    net.WriteUInt(g, 32)
    net.WriteString(cle)
    net.WriteType(v)
    net.Send(L)
end

local function toutEnvoyer(ply, g)
    local e = etats[g] or {}
    net.Start("SunsetVilla.Etat")
    net.WriteBool(true)
    net.WriteUInt(g, 32)
    net.WriteUInt(table.Count(e), 10)
    for cle, v in pairs(e) do
        net.WriteString(cle)
        net.WriteType(v)
    end
    net.Send(ply)
end

-- Arrivée, départ ou changement de groupe
local function suivre(ply)
    local g = V.DansZone(ply) and V.Groupe(ply) or nil
    local avant = presents[ply]
    if g == avant then return end
    presents[ply] = g
    if avant then hook.Run("SunsetVilla.Sort", ply, avant) end
    if g then
        vides[g] = nil
        toutEnvoyer(ply, g)
        hook.Run("SunsetVilla.Entre", ply, g)
    end
end
V.Suivre = suivre

timer.Create("SunsetVilla.Presence", .2, 0, function()
    majProches()
    -- loin de la villa et pas noté dedans : rien à suivre
    for _, ply in player.Iterator() do if proches[ply] or presents[ply] then suivre(ply) end end
end)

hook.Add("PlayerDisconnected", "SunsetVilla.Presence", function(ply)
    local g = presents[ply]
    presents[ply] = nil
    if g then hook.Run("SunsetVilla.Sort", ply, g) end
end)

-- Groupe fini : on oublie ses réglages. Tant que sa session existe, on les garde.
timer.Create("SunsetVilla.Oubli", 5, 0, function()
    agrandir() -- un lua refresh du QG remet sa fonction d'origine
    local la, t = {}, CurTime()
    for ply, g in pairs(presents) do if IsValid(ply) then la[g] = true end end
    for g in pairs(etats) do
        local Q = SunsetQG
        if la[g] or (V.Decor() and g ~= 0 and Q and Q.Sessions and Q.Sessions[g]) then
            vides[g] = nil
        else
            vides[g] = vides[g] or t
            if not V.Decor() or t - vides[g] > 60 then
                etats[g], vides[g] = nil, nil
                hook.Run("SunsetVilla.Oubli", g)
            end
        end
    end
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_ivresse.lua",[=[
--[[
    Villa sur l'île : l'alcool. Chaque gorgée fait monter l'ivresse (sh_conso.lua), elle redescend toute seule ; l'eau et le café aident.
    Plus on a bu, plus la vue tangue, se dédouble et plus on marche de travers. À 1, trou noir de quelques secondes.
    Les effets s'arrêtent en sortant de la villa. Le serveur ne garde que deux nombres par joueur : le niveau et l'heure où il a été posé.
]]
local V = SunsetVilla
V.IvreDuree = 240 -- secondes pour passer de 1 à 0

-- 0 = sobre, 1 = trou noir
function V.Ivresse(ply)
    local n = ply:GetNW2Float("villa_ivre", 0)
    if n <= 0 then return 0 end
    return math.Clamp(n - (CurTime() - ply:GetNW2Float("villa_ivre_t", 0)) / V.IvreDuree, 0, 1)
end

if SERVER then
    local function poser(ply, n)
        ply:SetNW2Float("villa_ivre_t", CurTime())
        ply:SetNW2Float("villa_ivre", n)
    end

    -- n : ce que la gorgée ajoute (négatif pour l'eau et le café)
    function V.Boire(ply, n)
        local f = math.Clamp(V.Ivresse(ply) + n, 0, 1)
        poser(ply, f)
        if f < 1 or (ply.VillaNoir or 0) > CurTime() then return end
        ply.VillaNoir = CurTime() + 8
        V.Avis(ply, "Tu as trop bu...")
        ply:ScreenFade(SCREENFADE.OUT, color_black, 1.5, 2)
        timer.Simple(3.4, function()
            if not IsValid(ply) then return end
            ply:ScreenFade(SCREENFADE.IN, color_black, 2.5, .2)
            if V.Ivresse(ply) > 0 then poser(ply, .6) end
        end)
    end

    hook.Add("SunsetVilla.Sort", "SunsetVilla.Ivresse", function(ply) if IsValid(ply) and ply:GetNW2Float("villa_ivre", 0) > 0 then poser(ply, 0) end end)
    hook.Add("PlayerDeath", "SunsetVilla.Ivresse", function(ply) if ply:GetNW2Float("villa_ivre", 0) > 0 then poser(ply, 0) end end)
    return
end

local sin, max, min, rand = math.sin, math.max, math.min, math.Rand
local f, penche, avant = 0, false, { 0, 0 }
local hoquet, prochain = 0, 0

hook.Add("Think", "SunsetVilla.Ivresse", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local but = V.Decor() and ply:Alive() and V.Ivresse(ply) or 0
    if but == f then return end
    f = math.Approach(f, but, FrameTime() * .35)
end)
function V.MonIvresse() return f end

-- La vue tangue et les jambes suivent mal. On ajoute seulement l'écart depuis la dernière image : la visée ne dérive jamais.
hook.Add("CreateMove", "SunsetVilla.Ivresse", function(cmd)
    if f <= 0 then
        if penche then
            penche, avant = false, { 0, 0 }
            local a = cmd:GetViewAngles()
            a.r = 0
            cmd:SetViewAngles(a)
        end
        return
    end
    local ply, t, a = LocalPlayer(), RealTime(), cmd:GetViewAngles()
    if ply:InVehicle() or V.EnJeu() then return end
    local p = (sin(t * .83) + .5 * sin(t * 1.31 + 1)) * 2.6 * f
    local y = (sin(t * .57 + 2) + .5 * sin(t * 1.13)) * 5.5 * f
    if hoquet > t then p = p - sin((hoquet - t) / .28 * math.pi) * 3 * f end
    if not vgui.CursorVisible() then
        a.p = math.Clamp(a.p + p - avant[1], -89, 89)
        a.y = math.NormalizeAngle(a.y + y - avant[2])
    end
    avant[1], avant[2] = p, y
    a.r = (sin(t * .71 + .6) + .35 * sin(t * 1.7)) * 7 * f
    penche = true
    cmd:SetViewAngles(a)
    if ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local av, co = cmd:GetForwardMove(), cmd:GetSideMove()
    local v = max(math.abs(av), math.abs(co))
    if v > 0 then cmd:SetSideMove(co + sin(t * 1.05 + 1) * v * .75 * f) end
    if t > prochain then
        if prochain > 0 and f > .2 then
            hoquet = t + .28
            surface.PlaySound("npc/barnacle/barnacle_gulp2.wav")
        end
        prochain = t + rand(7, 18)
    end
end)

-- Image double qui tourne doucement, couleurs chaudes, bords flous
local double, COULEURS = nil, { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "SunsetVilla.Ivresse", function()
    if f <= .02 then return end
    local t, l, h = RealTime(), ScrW(), ScrH()
    DrawMotionBlur(1 - .74 * min(1, f * 1.15), .9, 0)
    COULEURS["$pp_colour_colour"], COULEURS["$pp_colour_contrast"], COULEURS["$pp_colour_addr"] = 1 + .35 * f, 1 + .06 * f, .02 * f
    DrawColorModify(COULEURS)
    if f > .22 then
        double = double or CreateMaterial("sunset_villa_double", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        render.UpdateScreenEffectTexture()
        local e = l * .03 * (f - .15)
        cam.Start2D()
        surface.SetMaterial(double)
        surface.SetDrawColor(255, 255, 255, 115)
        surface.DrawTexturedRect(sin(t * .9) * e, sin(t * .61 + 1) * e * .45, l, h)
        cam.End2D()
    end
    if f > .45 then DrawToyTown(2, h * .5 * f) end
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_jeux.lua",[=[
--[[
    Villa sur l'île : les parties (billard, fléchettes, borne d'arcade), seul ou à deux, avec une mise si on veut.
    Une partie appartient à un groupe : chaque groupe a son billard, sa cible et sa borne. Rien n'est posé dans la map, les billes et les
    fléchettes sont dessinées chez les joueurs du groupe.
    État du groupe : j_<jeu> = la partie en cours, d_<jeu> = un défi en attente.
    Le serveur décide de tout (coups, points, argent). Chaque jeu remplit V.Jeux[<jeu>] : debut(P), ordres, suivre(P, t).
]]
local V = SunsetVilla
V.Jeux = {
    billard = { id = "billard", nom = "Billard", c = Vector(-352, 212, 215) },
    flechettes = { id = "flechettes", nom = "Fléchettes", c = Vector(-400, 152, 215) },
    arcade = { id = "arcade", nom = "Borne d'arcade", c = Vector(-448, 290, 215) },
}
V.Mises = { 0, 500, 1000, 5000, 10000, 50000 }
V.DefiDuree = 60

function V.PartieDe(id, g) return V.Lire(g, "j_" .. id) end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Jeu")
local parties = {} -- groupe -> jeu -> P. P = { g, id, j = { joueur, joueur }, T = ce que voit le groupe }
-- T = { phase = "jeu" ou "fini", mise, tour = 1 ou 2, deux = vrai à deux, j = { { uid, nom }, { uid, nom } }, gagnant } + ce que chaque jeu ajoute
V.Parties = parties
local mise = {}
for _, m in ipairs(V.Mises) do mise[m] = true end

function V.Dire(ply, txt, genre)
    if not IsValid(ply) then return end
    if DarkRP and DarkRP.notify then DarkRP.notify(ply, genre or 0, 5, txt) else ply:ChatPrint("[Villa] " .. txt) end
end
local function argent(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or n .. " €" end

function V.Partie(g, id) return parties[g] and parties[g][id] end
function V.Publier(P) V.Ecrire(P.g, "j_" .. P.id, P.T) end

local function oublier(P)
    if parties[P.g] then parties[P.g][P.id] = nil end
    V.Ecrire(P.g, "j_" .. P.id, nil)
end

-- gagnant : 1, 2, ou rien (partie annulée ou égalité : chacun reprend sa mise). vite : effacée tout de suite, sans écran de fin
function V.Finir(P, gagnant, raison, vite)
    if P.finie then return end
    P.finie = true
    local T = P.T
    if P.j2 then
        local pot = T.mise * 2
        local a, b = P.j[1], P.j[2]
        if gagnant then
            local g, p = P.j[gagnant], P.j[3 - gagnant]
            if T.mise > 0 and IsValid(g) then g:addMoney(pot) end
            V.Dire(g, "Tu gagnes" .. (raison and " : " .. raison or " !") .. (T.mise > 0 and " Tu remportes " .. argent(pot) .. "." or ""))
            V.Dire(p, "Tu as perdu" .. (raison and " : " .. raison or "."))
            hook.Run("SunsetVilla.Pari", g, p, P.id, T.mise)
            if T.mise > 0 and DarkRP and DarkRP.log then DarkRP.log("[Villa] " .. T.j[1].nom .. " contre " .. T.j[2].nom .. " (" .. V.Jeux[P.id].nom .. ") : " .. argent(T.mise) .. " chacun, gagné par " .. T.j[gagnant].nom) end
        else
            for _, ply in ipairs({ a, b }) do
                if T.mise > 0 and IsValid(ply) then ply:addMoney(T.mise) end
                V.Dire(ply, (raison or "Égalité") .. (T.mise > 0 and " : tu reprends ta mise." or "."))
            end
        end
    end
    T.phase, T.gagnant, T.finA = "fini", gagnant, CurTime()
    V.Publier(P)
    timer.Simple(vite and 0 or P.j2 and 8 or 12, function() if V.Partie(P.g, P.id) == P then oublier(P) end end)
end

local function commencer(g, id, j1, j2, m)
    if V.Partie(g, id) then V.Partie(g, id).finie = true oublier(V.Partie(g, id)) end
    if m > 0 then j1:addMoney(-m) j2:addMoney(-m) end
    local P = { g = g, id = id, j = { j1, j2 }, j2 = j2 ~= nil }
    P.T = { phase = "jeu", mise = m, tour = 1, deux = P.j2, j = { { uid = j1:UserID(), nom = j1:Nick() }, j2 and { uid = j2:UserID(), nom = j2:Nick() } or nil } }
    parties[g] = parties[g] or {}
    parties[g][id] = P
    V.Jeux[id].debut(P)
    V.Publier(P)
    for _, ply in ipairs(P.j) do V.Menu(ply, "jouer", id) end
    return P
end
V.Commencer = commencer

-- Numéro du joueur dans cette partie
function V.Numero(P, ply) return P.j[1] == ply and 1 or P.j[2] == ply and 2 or nil end
function V.Passer(P) if P.j2 then P.T.tour = 3 - P.T.tour end end

local function occupe(ply) -- déjà dans une autre partie à deux
    for _, L in pairs(parties) do
        for _, P in pairs(L) do if not P.finie and P.j2 and V.Numero(P, ply) then return P end end
    end
end

local function pres(ply, id)
    local d = V.Decor()
    return d and (ply:GetPos() - d:GetPos()):DistToSqr(V.Jeux[id].c) < 90000
end

local function ouvrir(ply, g, id)
    local P = V.Partie(g, id)
    if P and not P.finie then
        if V.Numero(P, ply) then return V.Menu(ply, "jouer", id) end
        return V.Dire(ply, P.j2 and "Partie en cours : " .. P.T.j[1].nom .. " contre " .. P.T.j[2].nom .. "." or P.T.j[1].nom .. " joue, attends ton tour.")
    end
    local D = V.Lire(g, "d_" .. id)
    if D and D.fin > CurTime() and D.vers == ply:UserID() then return V.Menu(ply, "defi", { id = id, nom = D.nom, mise = D.mise }) end
    V.Menu(ply, "jeu", id)
end
for id in pairs(V.Jeux) do V.Ouvrir[id] = function(ply, g) ouvrir(ply, g, id) end end

local ORDRES = {}
function ORDRES.seul(ply, g, id)
    local P = V.Partie(g, id)
    if P and not P.finie then return end
    commencer(g, id, ply, nil, 0)
end
function ORDRES.defier(ply, g, id, v)
    if not istable(v) or not mise[v.mise] then return end
    local P, vers = V.Partie(g, id), Player(tonumber(v.uid) or 0)
    if P and not P.finie then return end
    if not IsValid(vers) or vers == ply or V.Presents[vers] ~= g then return V.Dire(ply, "Ce joueur n'est plus là.", 1) end
    if occupe(ply) or occupe(vers) then return V.Dire(ply, "Une partie est déjà en cours.", 1) end
    if v.mise > 0 then
        if not ply.canAfford then return V.Dire(ply, "Pas de mise possible ici.", 1) end
        if not ply:canAfford(v.mise) then return V.Dire(ply, "Tu n'as pas assez d'argent.", 1) end
    end
    local D = V.Lire(g, "d_" .. id)
    if D and D.fin > CurTime() and D.de ~= ply:UserID() then return V.Dire(ply, "Un défi attend déjà une réponse.", 1) end
    V.Ecrire(g, "d_" .. id, { de = ply:UserID(), nom = ply:Nick(), vers = vers:UserID(), mise = v.mise, fin = CurTime() + V.DefiDuree })
    local quoi = (id == "arcade" and "à la borne d'arcade" or id == "billard" and "au billard" or "aux fléchettes")
    V.Dire(vers, ply:Nick() .. " te défie " .. quoi .. (v.mise > 0 and " pour " .. argent(v.mise) or "") .. ". Va devant et appuie sur E.", 3)
    V.Dire(ply, "Défi envoyé à " .. vers:Nick() .. ".")
end
local function defi(ply, g, id)
    local D = V.Lire(g, "d_" .. id)
    if not D or D.vers ~= ply:UserID() then return end
    V.Ecrire(g, "d_" .. id, nil)
    return D.fin > CurTime() and D or nil, Player(D.de)
end
function ORDRES.refuser(ply, g, id)
    local D, de = defi(ply, g, id)
    if D then V.Dire(de, ply:Nick() .. " refuse le défi.", 1) end
end
function ORDRES.accepter(ply, g, id)
    local D, de = defi(ply, g, id)
    if not D then return V.Dire(ply, "Ce défi n'est plus valable.", 1) end
    local P = V.Partie(g, id)
    if P and not P.finie or not IsValid(de) or V.Presents[de] ~= g or occupe(de) or occupe(ply) then return V.Dire(ply, "Ce défi n'est plus valable.", 1) end
    if D.mise > 0 and not (ply:canAfford(D.mise) and de:canAfford(D.mise)) then
        for _, p in ipairs({ ply, de }) do V.Dire(p, "L'un de vous n'a pas assez d'argent.", 1) end
        return
    end
    commencer(g, id, de, ply, D.mise)
end
function ORDRES.abandonner(ply, g, id)
    local P = V.Partie(g, id)
    local n = P and not P.finie and V.Numero(P, ply)
    if n then V.Finir(P, P.j2 and 3 - n or nil, P.j2 and P.T.j[n].nom .. " abandonne", not P.j2) end
end

net.Receive("SunsetVilla.Jeu", function(taille, ply)
    if taille > 8192 then return end -- un vrai ordre fait quelques dizaines d'octets (client modifié)
    local id, ordre, v = net.ReadString(), net.ReadString(), net.ReadType()
    local J, t = V.Jeux[id], CurTime()
    if not J or not V.PeutMedia(ply) then return end
    local g = V.Groupe(ply)
    if J.ordres[ordre] then -- un coup : seulement par un joueur de la partie
        local P = V.Partie(g, id)
        local n = P and not P.finie and V.Numero(P, ply)
        if n then J.ordres[ordre](P, n, v, t) end
        return
    end
    if not ORDRES[ordre] or (ply.VillaJeu or 0) > t or not pres(ply, id) then return end
    ply.VillaJeu = t + .3
    ORDRES[ordre](ply, g, id, v)
end)

-- Départ d'un joueur : l'autre gagne. Plus personne : la partie est oubliée.
hook.Add("SunsetVilla.Sort", "SunsetVilla.Jeux", function(ply, g)
    for _, P in pairs(table.Copy(parties[g] or {})) do
        P = V.Partie(g, P.id)
        local n = P and not P.finie and V.Numero(P, ply)
        if n then V.Finir(P, P.j2 and 3 - n or nil, P.j2 and P.T.j[n].nom .. " est parti", not P.j2) end
    end
end)
timer.Create("SunsetVilla.Jeux", .1, 0, function()
    local t = CurTime()
    for _, L in pairs(parties) do
        for _, P in pairs(L) do
            if not P.finie then V.Jeux[P.id].suivre(P, t) end
        end
    end
end)
hook.Add("SunsetVilla.Oubli", "SunsetVilla.Jeux", function(g) parties[g] = nil end)
-- Arrêt du serveur en pleine partie : chacun reprend sa mise
hook.Add("ShutDown", "SunsetVilla.Jeux", function()
    for _, L in pairs(parties) do
        for _, P in pairs(L) do if not P.finie then V.Finir(P, nil, "Partie annulée") end end
    end
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_media.lua",[=[
--[[
    Villa sur l'île : la télé du salon et la chaîne hi-fi de la terrasse passent des vidéos YouTube, les mêmes pour tout le groupe.
    Le serveur ne garde que le numéro de la vidéo, l'heure de départ et la file d'attente ; chaque joueur la lit de son côté (cl_media.lua).
    État du groupe : m_<id> = { v = vidéo, t = titre, d = heure de départ, p = position en pause (-1 = lecture), n = dans la file },
    vol_<id> = volume, le même pour tout le monde.
    La chaîne hi-fi passe aussi des radios en direct : v = "radio:<id>".
]]
local V = SunsetVilla
V.FileMax = 20
V.VolumeDepart = 60
function V.VolumeMedia(id, g) return V.Lire(g, "vol_" .. id, V.VolumeDepart) end

-- Numéro d'une vidéo dans un lien YouTube, ou rien
function V.LireLien(txt)
    txt = string.Trim(tostring(txt or ""))
    if #txt > 300 then return end
    if string.match(txt, "^[%w_%-]+$") and #txt == 11 then return txt end
    if not string.find(string.lower(txt), "youtu", 1, true) then return end
    for _, motif in ipairs({ "[?&]v=([%w_%-]+)", "youtu%.be/([%w_%-]+)", "/shorts/([%w_%-]+)", "/live/([%w_%-]+)", "/embed/([%w_%-]+)" }) do
        local id = string.match(txt, motif)
        if id and #id == 11 then return id end
    end
end

-- Radios sans pub, lues par le moteur audio du jeu (donc aussi en 32 bits). Que du MP3 : l'AAC met près d'une minute à partir.
-- Vérifier les adresses : _outils/qg_dubai/radios.py
local FIP = "http://icecast.radiofrance.fr/fip"
V.Radios = {
    { id = "hiphop", nom = "Hip-hop", de = "FIP", url = FIP .. "hiphop-midfi.mp3" },
    { id = "electro", nom = "Électro", de = "FIP", url = FIP .. "electro-midfi.mp3" },
    { id = "groove", nom = "R'n'B, funk", de = "FIP", url = FIP .. "groove-midfi.mp3" },
    { id = "reggae", nom = "Reggae", de = "FIP", url = FIP .. "reggae-midfi.mp3" },
    { id = "pop", nom = "Pop", de = "Radio Swiss Pop", url = "http://stream.srg-ssr.ch/m/rsp/mp3_128" },
    { id = "rock", nom = "Rock", de = "FIP", url = FIP .. "rock-midfi.mp3" },
    { id = "francais", nom = "Francophone", de = "FIP", url = FIP .. "sacrefrancais-midfi.mp3" },
    { id = "cultes", nom = "Titres cultes", de = "FIP", url = FIP .. "cultes-midfi.mp3" },
    { id = "nouveautes", nom = "Nouveautés", de = "FIP", url = FIP .. "nouveautes-midfi.mp3" },
    { id = "jazz", nom = "Jazz", de = "Radio Swiss Jazz", url = "http://stream.srg-ssr.ch/m/rsj/mp3_128" },
    { id = "mix", nom = "Découverte", de = "Radio Paradise", url = "http://stream.radioparadise.com/mp3-128" },
    { id = "fip", nom = "Tous styles", de = "FIP", url = FIP .. "-midfi.mp3" },
}
local parCle = {}
for _, r in ipairs(V.Radios) do r.cle = "radio:" .. r.id parCle[r.cle] = r end
function V.RadioDe(video) return parCle[video or ""] end

-- Vidéo, heure de départ, position en pause (-1 = lecture), titre, nombre dans la file
local RIEN = {}
function V.EtatMedia(id, g)
    local m = V.Lire(g, "m_" .. id, RIEN)
    return m.v or "", m.d or 0, m.p or -1, m.t or "", m.n or 0
end

if CLIENT then return end

util.AddNetworkString("SunsetVilla.Media")
local M = {} -- groupe -> id -> { video, titre, duree, qui, file = { { video, qui } } }
local function media(g, id)
    M[g] = M[g] or {}
    M[g][id] = M[g][id] or { file = {} }
    return M[g][id]
end

local function ecrire(g, id, change)
    local video, depart, pause, titre = V.EtatMedia(id, g)
    local e = { v = video, d = depart, p = pause, t = titre, n = #media(g, id).file }
    for k, v in pairs(change) do e[k] = v end
    V.Ecrire(g, "m_" .. id, e)
end

local function lancer(g, id, video, qui)
    local m = media(g, id)
    if not video or video ~= m.video then m.titre, m.duree = "", nil end -- la même relancée : les lecteurs déjà ouverts ne redonnent ni titre ni durée
    local r = V.RadioDe(video)
    if r then m.titre, m.duree = "Radio " .. r.nom, 0 end -- en direct : pas de fin
    m.video, m.qui = video, qui
    ecrire(g, id, { v = video or "", d = CurTime() + (video and 1 or 0), p = -1, t = m.titre }) -- une seconde pour laisser la page s'ouvrir
end

function V.MediaSuivant(g, id)
    local s = table.remove(media(g, id).file, 1)
    lancer(g, id, s and s[1], s and s[2])
end

local function prevenir(ply, id, txt)
    if not IsValid(ply) then return end
    net.Start("SunsetVilla.Media")
    net.WriteString(id)
    net.WriteString(txt)
    net.Send(ply)
end
function V.OuvrirMedia(ply, id) prevenir(ply, id, "") end

-- Qui a le droit de toucher à la télé et à la musique : ceux qui sont dans la villa, pour leur groupe seulement
function V.PeutMedia(ply) return ply:Alive() and V.Presents[ply] == V.Groupe(ply) end

local ORDRES = {}
function ORDRES.lire(ply, g, id, txt)
    local video = V.MediaParNom[id].radios and V.RadioDe(txt) and txt or V.LireLien(txt)
    if not video then return prevenir(ply, id, "Ce n'est pas un lien YouTube.") end
    lancer(g, id, video, ply)
end
function ORDRES.file(ply, g, id, txt)
    local m, video = media(g, id), V.LireLien(txt)
    if not video then return prevenir(ply, id, "Ce n'est pas un lien YouTube.") end
    if not m.video or V.RadioDe(m.video) then return lancer(g, id, video, ply) end -- une radio ne finit jamais
    if #m.file >= V.FileMax then return prevenir(ply, id, "La file d'attente est pleine.") end
    m.file[#m.file + 1] = { video, ply }
    ecrire(g, id, {})
    prevenir(ply, id, "Ajouté à la file d'attente.")
end
function ORDRES.suivant(_, g, id) V.MediaSuivant(g, id) end
function ORDRES.stop(_, g, id) media(g, id).file = {} lancer(g, id) end
function ORDRES.pause(_, g, id)
    local video, depart, pause = V.EtatMedia(id, g)
    if video == "" then return end
    ecrire(g, id, pause >= 0 and { d = CurTime() - pause, p = -1 } or { p = math.max(0, CurTime() - depart) })
end
function ORDRES.volume(_, g, id, txt)
    local n = tonumber(txt)
    if not n or n ~= n then return end
    V.Ecrire(g, "vol_" .. id, math.Clamp(math.Round(n), 0, 100))
end
-- Durée et titre, donnés par le premier lecteur ouvert : « vidéo|durée|titre »
function ORDRES.info(_, g, id, txt)
    local m, video, duree, titre = media(g, id), string.match(txt, "^([%w_%-]+)|(%d+)|(.*)$")
    if not video or video ~= m.video or m.duree then return end
    m.duree = math.Clamp(tonumber(duree) or 0, 0, 6 * 3600)
    m.titre = V.Tronquer((string.gsub(titre, "%c", " ")), 120)
    ecrire(g, id, { t = m.titre })
end
-- Vidéo que YouTube refuse de lire ailleurs que chez lui : seulement si c'est celui qui l'a lancée qui le dit
function ORDRES.erreur(ply, g, id, txt)
    local m = media(g, id)
    if txt ~= m.video or m.duree or ply ~= m.qui then return end
    prevenir(ply, id, "YouTube refuse cette vidéo en dehors de son site. Essaie une autre.")
    V.MediaSuivant(g, id)
end
local FREIN = { info = "VillaInfo", erreur = "VillaInfo", volume = "VillaVolume" }

net.Receive("SunsetVilla.Media", function(_, ply)
    local id, ordre, txt = net.ReadString(), net.ReadString(), net.ReadString()
    if not V.MediaParNom[id] or not ORDRES[ordre] or #txt > 400 then return end
    local t, cle = CurTime(), FREIN[ordre] or "VillaOrdre"
    if (ply[cle] or 0) > t or not V.PeutMedia(ply) then return end
    ply[cle] = t + (ordre == "volume" and .1 or .3)
    ORDRES[ordre](ply, V.Groupe(ply), id, txt)
end)

timer.Create("SunsetVilla.Media", 1, 0, function()
    for g, L in pairs(M) do
        for id, m in pairs(L) do
            if m.video then
                local _, depart, pause = V.EtatMedia(id, g)
                if pause < 0 and (m.duree or 0) > 0 and CurTime() - depart > m.duree + 1.5 then V.MediaSuivant(g, id) end
            end
        end
    end
end)
hook.Add("SunsetVilla.Oubli", "SunsetVilla.Media", function(g) M[g] = nil end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_nage.lua",[=[
--[[
    Villa sur l'île : nager dans la piscine, patauger dans les bassins, se brûler sur les braseros.
    L'eau de la villa est un décor, pas de la vraie eau de map : ici on remplace la vitesse du joueur quand il a de l'eau
    jusqu'à la poitrine, et le moteur du jeu garde ses collisions. Tourne des deux côtés (serveur et prédiction du joueur).
    Avancer = nager où on regarde, Saut = remonter, S'accroupir = plonger. Face au bord, on sort tout seul.
]]
local V = SunsetVilla
local FLOTTE = 50   -- de l'eau au-dessus des pieds quand on flotte, la tête dehors
local NAGE = 40     -- à partir de là on nage, en dessous on marche
local min, max, abs, sqrt, exp, sin = math.min, math.max, math.abs, math.sqrt, math.exp, math.sin

-- z = surface. nage : assez profond pour nager. trou : le salon au milieu de la piscine
V.Eaux = {
    { x1 = -480, x2 = 340, y1 = -720, y2 = -330, z = 2, trou = { -190, 90, -660, -450 }, nage = true },
    { cx = 452, cy = -600, r = 55, z = 39.6 },
    { x1 = 690, x2 = 792, y1 = -570, y2 = -430, z = 2.5 },
    { cx = 0, cy = 552, r = 69, z = 14.5 },
    { x1 = -950, x2 = 1010, y1 = -950, y2 = -790, z = -50 },
}

-- Hauteur d'eau au-dessus du point x, y, z (repère de la villa), et le bassin
function V.Eau(x, y, z)
    for _, e in ipairs(V.Eaux) do
        if z < e.z and z > e.z - 120 then
            if e.r then
                if (x - e.cx) ^ 2 + (y - e.cy) ^ 2 < e.r * e.r then return e.z - z, e end
            elseif x > e.x1 and x < e.x2 and y > e.y1 and y < e.y2 then
                local t = e.trou
                if not (t and x > t[1] and x < t[2] and y > t[3] and y < t[4]) then return e.z - z, e end
            end
        end
    end
end

-- Pareil pour un joueur, à ses pieds
function V.EauDe(ply)
    local d = V.Decor()
    if not d then return end
    local p, ox, oy, oz = ply:GetPos(), V.Origine(d)
    return V.Eau(p.x - ox, p.y - oy, p.z - oz)
end

function V.Nageur(ply)
    if ply:InVehicle() or ply:IsOnGround() or ply:GetMoveType() ~= MOVETYPE_WALK then return false end
    local prof, e = V.EauDe(ply)
    return prof and e.nage and prof > NAGE - 4 or false
end

-- Un bord ou une marche devant : vitesse verticale pour passer dessus, ou rien
local function bord(ply, p, dx, dy, prof, g)
    local a, b = ply:GetHull()
    local t = { start = p, endpos = Vector(p.x + dx * 14, p.y + dy * 14, p.z), mins = a, maxs = b, mask = MASK_PLAYERSOLID, filter = V.SansJoueurs }
    local tr = util.TraceHull(t)
    if not tr.Hit or tr.StartSolid or abs(tr.HitNormal.z) > .4 or tr.HitNormal.x * dx + tr.HitNormal.y * dy > -.5 then return end
    t.endpos = Vector(p.x, p.y, p.z + prof + 16)
    local h = util.TraceHull(t).HitPos
    t.start, t.endpos = h, Vector(h.x + dx * 24, h.y + dy * 24, h.z)
    tr = util.TraceHull(t)
    if tr.Hit then return end
    t.start, t.endpos = tr.HitPos, Vector(tr.HitPos.x, tr.HitPos.y, p.z + 1)
    tr = util.TraceHull(t)
    if not tr.Hit or tr.HitNormal.z < .7 then return end
    local saut = tr.HitPos.z - p.z
    if saut < 2 then return end
    local vz = sqrt(2 * g * (saut + 6))
    return vz, vz / g + .12
end

-- Joueurs dans la villa ou tout près (sh_groupe.lua). Tous les autres (la ville entière) sortent d'ici sans aucun calcul.
-- Move : côté serveur seulement, pour ne pas toucher à la prédiction du joueur.
local proches = V.Proches

hook.Add("Move", "SunsetVilla.Nage", function(ply, mv)
    if SERVER and not proches[ply] then return end
    local d = V.Decor()
    if not d or ply:GetMoveType() ~= MOVETYPE_WALK or not ply:Alive() or ply:InVehicle() then return end
    local p, ox, oy, oz = mv:GetOrigin(), V.Origine(d)
    local prof, e = V.Eau(p.x - ox, p.y - oy, p.z - oz)
    local t, v = CurTime(), mv:GetVelocity()
    local s = ply.VillaSortie
    if s then -- en train de passer le bord : on garde l'élan vers l'avant
        if t < s[1] and t > s[1] - 2 then
            v.x, v.y = s[2], s[3]
            mv:SetVelocity(v)
            return
        end
        ply.VillaSortie = nil
    end
    if not prof or not e.nage or prof < NAGE then return end

    local dt = FrameTime()
    local pesanteur = ply:GetGravity()
    local g = GetConVar("sv_gravity"):GetFloat() * (pesanteur ~= 0 and pesanteur or 1)
    local ang = mv:GetMoveAngles()
    local av, dr = ang:Forward(), ang:Right()
    local f, c = mv:GetForwardSpeed(), mv:GetSideSpeed()
    local l = sqrt(f * f + c * c)
    if l > 1 then f, c = f / l, c / l else f, c = 0, 0 end
    local x, y, z = av.x * f + dr.x * c, av.y * f + dr.y * c, av.z * f
    if z > 0 and prof < FLOTTE + 8 or z < 0 and z > -.35 and prof < FLOTTE + 12 then z = 0 end -- à la surface on y reste, sauf si on regarde vraiment vers le bas
    if mv:KeyDown(IN_JUMP) then z = 1 elseif mv:KeyDown(IN_DUCK) then z = -1 end

    local plat = sqrt(x * x + y * y)
    if plat > .3 and z > -.5 and prof < FLOTTE + 14 then
        local vz, duree = bord(ply, p, x / plat, y / plat, prof, g)
        if vz then
            ply.VillaSortie = { t + duree, x / plat * 110, y / plat * 110 }
            ply:SetGroundEntity(NULL)
            mv:SetVelocity(Vector(x / plat * 110, y / plat * 110, max(vz, 150)))
            return
        end
    end

    local vite = mv:KeyDown(IN_SPEED) and 215 or 150
    local vz = z * vite * .8
    if z == 0 then vz = max(-50, min(55, (prof - FLOTTE) * 3)) + 2.5 * sin(t * 2.2) elseif z > 0 then vz = min(vz, (prof - NAGE - 4) * 6) end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK)))) -- ni saut ni accroupi du jeu de base
    if ply:IsOnGround() then
        if vz <= 5 then mv:SetMaxClientSpeed(90) return end -- au fond, on marche doucement
        ply:SetGroundEntity(NULL)
        v.z = 150 -- petite poussée pour décoller du fond
    else
        v.z = v.z + g * dt * .5
        v.z = v.z + (vz - v.z) * (1 - exp(-6 * dt))
    end
    local k = 1 - exp(-5 * dt)
    v.x, v.y = v.x + (x * vite - v.x) * k, v.y + (y * vite - v.y) * k
    v.z = v.z + g * dt * .5 -- le moteur enlèvera la pesanteur juste après
    mv:SetVelocity(v)
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
end)

hook.Add("CalcMainActivity", "SunsetVilla.Nage", function(ply)
    if not proches[ply] then return end
    if V.Decor() and V.Nageur(ply) then return ACT_MP_SWIM, -1 end
end)

-- Pas dans l'eau
hook.Add("PlayerFootstep", "SunsetVilla.Nage", function(ply)
    if not proches[ply] then return end
    local prof = V.EauDe(ply)
    if not prof or prof < 2 then return end
    ply:EmitSound(prof > 14 and "player/footsteps/wade" .. math.random(8) .. ".wav" or "player/footsteps/slosh" .. math.random(4) .. ".wav", 70, math.random(95, 106), .45)
    return true
end)

if CLIENT then return end

-- Plonger ne fait pas mal
hook.Add("GetFallDamage", "SunsetVilla.Nage", function(ply)
    local prof = V.EauDe(ply)
    if prof and prof > 20 then return 0 end
end)

-- ------------------------------------------------------------ les deux braseros brûlent
local FEUX = { { -645, -500, 43, -9 }, { -50, -575, 37, -3.5 } } -- x, y, rayon (élargi de la moitié du joueur), dessus
timer.Create("SunsetVilla.Bruler", .25, 0, function()
    local d = V.Decor()
    if not d then return end
    local ox, oy, oz = V.Origine(d)
    for ply in pairs(proches) do
        if IsValid(ply) and ply:Alive() and ply:GetMoveType() == MOVETYPE_WALK and not ply:InVehicle() then
            local p = ply:GetPos()
            local x, y, z = p.x - ox, p.y - oy, p.z - oz
            if z > -100 and z < 60 and y < -300 then
                if ply:IsOnFire() then
                    if (V.Eau(x, y, z) or 0) > 12 then ply:Extinguish() end -- l'eau éteint
                else
                    for _, f in ipairs(FEUX) do
                        if (x - f[1]) ^ 2 + (y - f[2]) ^ 2 < f[3] * f[3] and z > f[4] - 4 and z < f[4] + 34 then
                            ply:Ignite(2.5)
                            break
                        end
                    end
                end
            end
        end
    end
end)
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_places.lua",[=[
-- Écrit par _outils/qg_dubai/installer_test.py : x, y, dessus de l'assise, direction du regard
SunsetVilla = SunsetVilla or {}
SunsetVilla.Sieges = {
    { 97, 28.7, 29.9, 0 },
    { 97, 0, 29.9, 0 },
    { 97, -28.7, 29.9, 0 },
    { 352, 202, 42.8, 90 },
    { 392, 202, 42.8, 90 },
    { 432, 202, 42.8, 90 },
    { 536, 91, 31.9, 90 },
    { 536, 149, 31.9, -90 },
    { 568, 91, 31.9, 90 },
    { 568, 149, 31.9, -90 },
    { 600, 91, 31.9, 90 },
    { 600, 149, 31.9, -90 },
    { -436, 86, 29.4, 90 },
    { -436, 158, 29.4, -90 },
    { -392, 86, 29.4, 90 },
    { -392, 158, 29.4, -90 },
    { -348, 86, 29.4, 90 },
    { -348, 158, 29.4, -90 },
    { -695, 112, 29.4, 0 },
    { -616, 112, 29.4, -180 },
    { -549.4, 47.4, 29.4, 135 },
    { 666, 98, 204.4, 0 },
    { 602, 98, 204.4, -180 },
    { 623, 50, 201.4, -90 },
    { 645, 50, 201.4, -90 },
    { 351, -118.5, 201.9, -180 },
    { 351, -89.5, 201.9, -180 },
    { 698.5, -82.7, 201.4, 140 },
    { 604, 177, 202.2, 90 },
    { -599, 258, 204.4, 0 },
    { -649, 258, 204.4, -180 },
    { -666.5, 147.3, 201.4, 40 },
    { -612.7, 79, 201.6, -90 },
    { -640, 79, 201.6, -90 },
    { -667.3, 79, 201.6, -90 },
    { 546, -382, 34.4, 0 },
    { 546, -349, 34.4, 0 },
    { 546, -316, 34.4, 0 },
    { 640, -379, 19.2, -90 },
    { -403, -269, 19.7, -90 },
    { -353, -269, 19.7, -90 },
    { -249, -269, 19.7, -90 },
    { -199, -269, 19.7, -90 },
    { 157, -269, 19.7, -90 },
    { 207, -269, 19.7, -90 },
    { 84, -833, -28.9, -90 },
    { 134, -833, -28.9, -90 },
    { -699.2, -430.7, -10, -52 },
    { -722.7, -458.7, -10, -28 },
    { -732.8, -493.9, -10, -4 },
    { -727.7, -530.1, -10, 20 },
    { -708.3, -561.1, -10, 44 },
    { -678, -581.6, -10, 68 },
    { -641.9, -587.9, -10, 92 },
    { -606.4, -579.1, -10, 116 },
    { -577.6, -556.6, -10, 140 },
    { -560.4, -524.3, -10, 164 },
    { -557.9, -487.8, -10, -172 },
    { -570.4, -453.4, -10, -148 },
    { -595.8, -427, -10, -124 },
    { 410.5, -577.9, 17, -28 },
    { 406.8, -613, 17, 16 },
    { 428.5, -640.7, 17, 60 },
    { 463.4, -645.6, 17, 104 },
    { 491.9, -624.9, 17, 148 },
    { 498, -590.2, 17, -168 },
    { -152, -622, -4, 0 },
    { 52, -622, -4, 180 },
    { -152, -582, -4, 0 },
    { 52, -582, -4, 180 },
    { -152, -542, -4, 0 },
    { 52, -542, -4, 180 },
    { -152, -502, -4, 0 },
    { 52, -502, -4, 180 },
    { -112, -622, -4, 90 },
    { -72, -622, -4, 90 },
    { -32, -622, -4, 90 },
    { 8, -622, -4, 90 },
    { 724, -334, 24, -90 },
    { 754, -334, 24, -90 },
    { 784, -334, 24, -90 },
    { 739, -314, 42, -90 },
    { 769, -314, 42, -90 },
}
]=])
A("addons/sunseteasy_villa/lua/","sunseteasy_villa/sh_soins.lua",[=[
--[[
    Villa sur l'île : se reposer rend de la vie, petit à petit. Sauna, jacuzzi, bain du spa et lits.
    Le serveur soigne une fois par seconde ; le client affiche un petit rappel (cl_conso.lua).
]]
local V = SunsetVilla

-- vie : points rendus par seconde
V.Soins = {
    sauna = { vie = .5, texte = "Sauna" },
    jacuzzi = { vie = .7, texte = "Jacuzzi" },
    bain = { vie = .5, texte = "Bain" },
    lit = { vie = 1, texte = "Repos" },
}

-- Les quatre places allongées : c = là où on vise, siege = où se pose le corps, ang = corps à plat, la tête vers le nord
V.Lits = {}
for _, l in ipairs({ { 616, 156, 204.6 }, { 652, 156, 204.6 }, { -640, 316, 204.6 }, { -608, 316, 204.6 } }) do
    V.Lits[#V.Lits + 1] = { c = { l[1], l[2] - 30, l[3] }, siege = { l[1], l[2] - 84, l[3] }, ang = Angle(0, 0, -90) }
end

-- Le soin qui s'applique à ce joueur, ou rien
function V.SoinDe(ply)
    local d = V.Decor()
    if not d or not ply:Alive() then return end
    local v = ply:GetVehicle()
    if IsValid(v) and v:GetNW2Bool("villa_lit", false) then return V.Soins.lit end
    local p, o = ply:GetPos(), d:GetPos()
    local x, y, z = p.x - o.x, p.y - o.y, p.z - o.z
    if x > 704 and x < 806 and y > -394 and y < -290 and z > 0 and z < 110 then return V.Soins.sauna end
    if (x - 452) ^ 2 + (y + 600) ^ 2 < 3136 and z > -20 and z < 37 then return V.Soins.jacuzzi end
    if x > 690 and x < 792 and y > -570 and y < -430 and z > -60 and z < 0 then return V.Soins.bain end
end

if CLIENT then return end

timer.Create("SunsetVilla.Soins", 1, 0, function()
    for ply in pairs(V.Presents) do
        local s = IsValid(ply) and V.SoinDe(ply)
        if s and ply:Health() < ply:GetMaxHealth() then
            ply.VillaSoin = (ply.VillaSoin or 0) + s.vie
            local n = math.floor(ply.VillaSoin)
            if n > 0 then
                ply.VillaSoin = ply.VillaSoin - n
                ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + n))
            end
        elseif ply.VillaSoin then
            ply.VillaSoin = nil
        end
    end
end)
]=])
A("addons/sunseteasy_vip/lua/","sunseteasy_vip/sh_vip.lua",[=[
--[[
  sunseteasy_vip : le VIP à part du grade SAM (14/12/2026).

  POURQUOI. Avant, le VIP était un grade SAM (vipor, vipdiamond, viplegendary), au même titre que modo ou admin. Un
  joueur n'a qu'un grade SAM : un staff ne pouvait pas prendre le VIP sans perdre son grade de staff.
  Maintenant SAM ne garde que le grade de fonction (user et les grades du staff). Le VIP est rangé à part : table MySQL
  « sunset_vip » (même base que SAM, voir sv_vip.lua), et variable réseau « SunsetVIP » sur le joueur en jeu.

  POUR LES AUTRES ADDONS (serveur et client) :
    SunsetVIP.Grade(ply)          "vipor" | "vipdiamond" | "viplegendary" | nil        (aussi : ply:SunsetVIP())
    SunsetVIP.Niveau(ply)         0 (pas VIP), 1 (Or), 2 (Diamant), 3 (Légendaire)
    SunsetVIP.Est(ply, min)       vrai si VIP. min (facultatif) : un niveau (1 à 3) ou un nom de grade, au moins celui-là
    SunsetVIP.Nom(ply)            "VIP Or", "VIP Diamant", "VIP Légendaire" ou nil
    SunsetVIP.Dans(ply, liste)    pour une liste { grade = true } : vrai si le grade SAM OU le VIP du joueur y est
    SunsetVIP.Valeur(ply, t, plusPetit)
                                  pour un tableau { grade = nombre } : le meilleur des deux valeurs (grade SAM et VIP),
                                  la plus grande, ou la plus petite si plusPetit (une réduction : 0.5 = paie la moitié).
                                  nil si ni l'un ni l'autre n'y est.
    SunsetVIP.MeilleureCle(ply, t, plusPetit)
                                  la clé (grade SAM ou VIP) qui donne cette meilleure valeur ; le grade SAM si aucune
                                  des deux n'est un nombre. Pour un addon qui lit t[grade] puis d'autres tableaux.
    SunsetVIP.Cle(ply, t)         la clé à lire dans un tableau rangé par grade : le VIP s'il y est, sinon le grade SAM
    SunsetVIP.Essai(ply)          vrai si son VIP est l'essai gratuit de la boutique (7 jours, pas encore payé). Le
                                  site annonce que certains avantages n'y sont pas inclus (anti-troll) : c'est à chaque
                                  addon de les refuser avec cette fonction. Repère : la boutique écrit « essai gratuit »
                                  (SunsetVIP.MARQUE_ESSAI) dans la colonne « par » de la table ; le premier vrai paiement
                                  repose le VIP sans ce repère (14/12/2026).
  Un staff VIP a donc les deux : ses droits de staff, et les avantages de son VIP.

  LE GRADE SAM NE COMPTE PLUS COMME VIP (15/12/2026). Avant, un joueur encore en grade SAM « vipor » comptait comme VIP.
  Or FAdmin (DarkRP) garde sa propre liste de grades et la remet à chaque connexion : des VIP finis redevenaient VIP.
  Seule la table compte ; un grade VIP posé dans SAM est changé en VIP à part dans la seconde (voir sv_vip.lua).

  LES DROITS SAM DU VIP (15/12/2026). Un VIP est « user » dans SAM : il reçoit en plus ce que SAM donne à son grade VIP
  (menu SAM, grades vipor / vipdiamond / viplegendary : permission AdvDupe2, limites de props et de caméras) et ses
  métiers bWhitelist. Tout se règle donc encore dans ces deux menus. Voir la fin de ce fichier.
]]

SunsetVIP = SunsetVIP or {}

SunsetVIP.Grades = {
  vipor        = { niveau = 1, nom = "VIP Or",         couleur = Color(255, 225, 35) },
  vipdiamond   = { niveau = 2, nom = "VIP Diamant",    couleur = Color(35, 172, 255) },
  viplegendary = { niveau = 3, nom = "VIP Légendaire", couleur = Color(213, 28, 0) },
}

local Grades = SunsetVIP.Grades

-- Le repère de l'essai gratuit dans la colonne « par » (voir SunsetVIP.Essai)
SunsetVIP.MARQUE_ESSAI = "essai gratuit"

--- Le grade VIP du joueur, ou nil.
function SunsetVIP.Grade(ply)
  if not IsValid(ply) or not ply:IsPlayer() then return nil end
  local g = ply:GetNW2String("SunsetVIP", "")
  return Grades[g] and g or nil
end

function SunsetVIP.Niveau(ply)
  local g = SunsetVIP.Grade(ply)
  return g and Grades[g].niveau or 0
end

function SunsetVIP.Est(ply, min)
  local n = SunsetVIP.Niveau(ply)
  if n == 0 then return false end
  if isstring(min) then min = Grades[min] and Grades[min].niveau or 1 end
  return n >= (tonumber(min) or 1)
end

function SunsetVIP.Nom(ply)
  local g = SunsetVIP.Grade(ply)
  return g and Grades[g].nom or nil
end

function SunsetVIP.Dans(ply, liste)
  if not IsValid(ply) or not istable(liste) then return false end
  if liste[ply:GetUserGroup()] then return true end
  local g = SunsetVIP.Grade(ply)
  return g ~= nil and liste[g] and true or false
end

function SunsetVIP.MeilleureCle(ply, t, plusPetit)
  if not IsValid(ply) then return "user" end
  local ug = ply:GetUserGroup()
  local g = SunsetVIP.Grade(ply)
  if not g or not istable(t) or not isnumber(t[g]) then return ug end
  local a, b = t[ug], t[g]
  if not isnumber(a) then return g end
  if plusPetit then return b < a and g or ug end
  return b > a and g or ug
end

function SunsetVIP.Valeur(ply, t, plusPetit)
  if not IsValid(ply) or not istable(t) then return nil end
  local v = t[SunsetVIP.MeilleureCle(ply, t, plusPetit)]
  return isnumber(v) and v or nil
end

function SunsetVIP.Cle(ply, t)
  if not IsValid(ply) then return "user" end
  local g = SunsetVIP.Grade(ply)
  if g and istable(t) and t[g] ~= nil then return g end
  return ply:GetUserGroup()
end

function SunsetVIP.Essai(ply)
  return SunsetVIP.Grade(ply) ~= nil and ply:GetNW2Bool("SunsetVIPEssai", false)
end

local PLAYER = FindMetaTable("Player")
function PLAYER:SunsetVIP() return SunsetVIP.Grade(self) end

-- ------------------------------------------------------------------------------------ Les droits SAM et bWhitelist du VIP

-- Pas inclus dans l'essai gratuit (annoncé sur le site de la boutique)
SunsetVIP.PermissionsHorsEssai = { advdupe2 = true }

--- Ce que SAM donne au grade VIP du joueur. quoi : "permissions" ou "limits". On ne lit que les grades VIP, jamais
--- « user » dont ils héritent : un staff VIP ne récupère pas une permission que son grade de staff lui refuse.
function SunsetVIP.ReglageSAM(ply, quoi, cle)
  local g = SunsetVIP.Grade(ply)
  if not g or not sam or not sam.ranks or not sam.ranks.get_rank then return nil end
  for _ = 1, 4 do
    if not Grades[g] then return nil end
    local rang = sam.ranks.get_rank(g)
    if not rang then return nil end
    local t = rang.data and rang.data[quoi]
    if t and t[cle] ~= nil then return t[cle] end
    g = rang.inherit or ""
  end
  return nil
end

function SunsetVIP.PermissionSAM(ply, perm)
  if SunsetEvent and SunsetEvent.Permission(ply, perm) then return true end   -- accès event (sunseteasy_event)
  if SunsetVIP.ReglageSAM(ply, "permissions", perm) ~= true then return false end
  return not (SunsetVIP.PermissionsHorsEssai[perm] and SunsetVIP.Essai(ply))
end

--- La plus grande des limites (grade SAM, VIP, accès event). Négative : sans limite.
function SunsetVIP.LimiteSAM(ply, limite, genre)
  if not isnumber(limite) or limite < 0 then return limite end
  local v = SunsetVIP.ReglageSAM(ply, "limits", genre)
  if isnumber(v) and (v < 0 or v > limite) then limite = v end
  local e = SunsetEvent and SunsetEvent.Limite(ply, genre)
  if e and limite >= 0 and e > limite then limite = e end
  return limite
end

-- On enveloppe les fonctions de SAM et d'OpenPermissions (bWhitelist, bKeypads). Elles arrivent après nous, et SAM
-- comme le staffmod peuvent les redéfinir : on vérifie toutes les 10 s que notre version est toujours en place.
local function brancher()
  if isfunction(PLAYER.HasPermission) and PLAYER.HasPermission ~= SunsetVIP.fHasPermission then
    local base = PLAYER.HasPermission
    SunsetVIP.fHasPermission = function(self, perm)
      return base(self, perm) or SunsetVIP.PermissionSAM(self, perm)
    end
    PLAYER.HasPermission = SunsetVIP.fHasPermission
  end
  if isfunction(PLAYER.GetLimit) and PLAYER.GetLimit ~= SunsetVIP.fGetLimit then
    local base = PLAYER.GetLimit
    SunsetVIP.fGetLimit = function(self, genre)
      return SunsetVIP.LimiteSAM(self, base(self, genre), genre)
    end
    PLAYER.GetLimit = SunsetVIP.fGetLimit
  end
  local OP = OpenPermissions
  if istable(OP) and isfunction(OP.GetUserGroups) and OP.GetUserGroups ~= SunsetVIP.fGetUserGroups then
    local base = OP.GetUserGroups
    SunsetVIP.fGetUserGroups = function(self, ply, ...)
      local groupes = base(self, ply, ...)
      local g = SunsetVIP.Grade(ply)
      if not g or not istable(groupes) or groupes[g] then return groupes end
      local copie = { [g] = true }
      for k, v in pairs(groupes) do copie[k] = v end
      return copie
    end
    OP.GetUserGroups = SunsetVIP.fGetUserGroups
  end
end
SunsetVIP.Brancher = brancher

timer.Simple(5, brancher)
timer.Create("SunsetVIP.Brancher", 10, 0, brancher)
]=])
A("addons/sunseteasy_visuel/lua/","sunseteasy_visuel/cl_core.lua",[=[
--[[
    Sunset EasyRP - VISUEL
    cl_core.lua : etat des reglages + rendu des post-process.

    - Les valeurs viennent de SunsetVisuel.Config.Default (config serveur).
    - Ce que le joueur modifie dans le menu est stocke en LOCAL, uniquement
      pour les cles qui different du defaut (data/sunseteasy_visuel/settings.json).
      Consequence : si tu changes la config universelle, elle se propage
      immediatement a tout ce que le joueur n'a pas touche.
    - Rien n'est calcule par frame : la table "Active" (valeurs finales,
      dosage global applique) est reconstruite seulement quand un reglage change.
]]--

SunsetVisuel = SunsetVisuel or {}

local C = SunsetVisuel.Config

local SAVE_DIR  = "sunseteasy_visuel"
local SAVE_FILE = SAVE_DIR .. "/settings.txt"
local EXPORT_FILE = SAVE_DIR .. "/export.txt"

SunsetVisuel.Overrides = SunsetVisuel.Overrides or {}
SunsetVisuel.Active = SunsetVisuel.Active or {}
SunsetVisuel.Bypass = false

-- Index cle -> descripteur, pour les bornes / le dosage.
SunsetVisuel.ParamByKey = {}
for _, p in ipairs(SunsetVisuel.Params) do
    SunsetVisuel.ParamByKey[p.key] = p
end

-- Cles booleennes (toggles de groupe + master).
local BOOL_KEYS = { enabled = true }
for _, g in ipairs(SunsetVisuel.Groups) do
    if g.toggle then BOOL_KEYS[g.toggle] = true end
end
SunsetVisuel.BoolKeys = BOOL_KEYS

-- =====================================================================
--  Acces aux valeurs
-- =====================================================================

-- Outil de reglage : SUPERADMIN uniquement.
function SunsetVisuel.IsAdmin()
    local ply = LocalPlayer()
    return IsValid(ply) and ply:IsSuperAdmin()
end

-- Valeur brute (unite interne) : override local sinon config serveur.
function SunsetVisuel.Get(key)
    -- Config imposee : seul le on/off et le dosage restent au joueur.
    if C.ForceDefault and key ~= "enabled" and key ~= "intensity" then
        return C.Default[key]
    end

    local v = SunsetVisuel.Overrides[key]
    if v == nil then v = C.Default[key] end
    return v
end

local function clampParam(key, value)
    local p = SunsetVisuel.ParamByKey[key]
    if not p then return value end
    local lo, hi = p.min * p.scale, p.max * p.scale
    if lo > hi then lo, hi = hi, lo end
    return math.Clamp(value, lo, hi)
end

-- =====================================================================
--  Resolution : Overrides + defaut + dosage global -> Active
-- =====================================================================

function SunsetVisuel.Apply()
    local a = {}

    for key in pairs(C.Default) do
        a[key] = SunsetVisuel.Get(key)
    end

    local inten = math.Clamp(tonumber(a.intensity) or 1, 0, 1.5)

    for _, p in ipairs(SunsetVisuel.Params) do
        local v = tonumber(a[p.key]) or p.neutral
        if p.blend then
            v = p.neutral + (v - p.neutral) * inten
        end
        a[p.key] = clampParam(p.key, v)
    end

    -- Temperature -> decalage additif par canal (chaud = rouge, froid = bleu).
    local t = a.temperature or 0
    a._addr = math.max(0, t) * 0.001
    a._addg = 0
    a._addb = math.max(0, -t) * 0.001

    SunsetVisuel.Active = a
    SunsetVisuel.VignetteDirty = true
end

-- =====================================================================
--  Sauvegarde locale (uniquement les differences avec la config serveur)
-- =====================================================================

local function saveNow()
    local diff = {}
    local n = 0
    for key, def in pairs(C.Default) do
        local v = SunsetVisuel.Overrides[key]
        if v ~= nil and v ~= def then
            diff[key] = v
            n = n + 1
        end
    end

    if n == 0 then
        if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
        return
    end

    if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
    file.Write(SAVE_FILE, util.TableToJSON(diff))
end

local function scheduleSave()
    -- Debounce : on n'ecrit pas le fichier a chaque pixel de slider.
    timer.Create("SunsetVisuel_Save", 0.75, 1, saveNow)
end

function SunsetVisuel.Load()
    local raw = file.Read(SAVE_FILE, "DATA")
    local tbl = raw and util.JSONToTable(raw) or nil
    SunsetVisuel.Overrides = istable(tbl) and tbl or {}

    -- Nettoyage : on jette les cles inconnues (config qui a evolue).
    for key in pairs(SunsetVisuel.Overrides) do
        if C.Default[key] == nil then SunsetVisuel.Overrides[key] = nil end
    end

    SunsetVisuel.Apply()
end

-- =====================================================================
--  Modification
-- =====================================================================

local cvarLock = false

function SunsetVisuel.Set(key, value)
    if C.Default[key] == nil then return end

    if BOOL_KEYS[key] then
        value = value and true or false
    else
        value = tonumber(value)
        if not value then return end
        if key == "intensity" then
            value = math.Clamp(value, 0, 1.5)
        else
            value = clampParam(key, value)
        end
    end

    SunsetVisuel.Overrides[key] = value
    SunsetVisuel.Apply()
    scheduleSave()

    -- Miroir des convars du menu Options (sans reboucler).
    if not cvarLock then
        cvarLock = true
        if key == "enabled" then
            RunConsoleCommand("sunset_visuel_enabled", value and "1" or "0")
        elseif key == "intensity" then
            RunConsoleCommand("sunset_visuel_intensity", tostring(math.Round(value * 100)))
        end
        cvarLock = false
    end
end

-- Applique un preset (valeurs partielles fusionnees au defaut).
function SunsetVisuel.SetPreset(id)
    local preset
    for _, p in ipairs(SunsetVisuel.Presets) do
        if p.id == id then preset = p break end
    end
    if not preset then return false end

    for key, def in pairs(C.Default) do
        if key ~= "enabled" and key ~= "intensity" then
            local v = preset.values[key]
            if v == nil then v = def end
            SunsetVisuel.Overrides[key] = v
        end
    end

    SunsetVisuel.Apply()
    scheduleSave()
    return true
end

-- Retour complet a la config du serveur.
function SunsetVisuel.Reset()
    SunsetVisuel.Overrides = {}
    SunsetVisuel.Apply()
    saveNow()
    if not cvarLock then
        cvarLock = true
        RunConsoleCommand("sunset_visuel_enabled", C.Default.enabled and "1" or "0")
        RunConsoleCommand("sunset_visuel_intensity", tostring(math.Round((C.Default.intensity or 1) * 100)))
        cvarLock = false
    end
end

-- =====================================================================
--  Export de la config (pour la coller dans sh_config.lua)
-- =====================================================================

local function num2str(v)
    if math.abs(v - math.Round(v)) < 0.0001 then
        return tostring(math.Round(v))
    end
    local s = string.format("%.4f", v)
    s = string.gsub(s, "0+$", "")
    s = string.gsub(s, "%.$", "")
    return s
end

local function valueString(key)
    local v = SunsetVisuel.Get(key)
    if BOOL_KEYS[key] then return v and "true" or "false" end
    return num2str(tonumber(v) or 0)
end

function SunsetVisuel.Export()
    local out = {}
    local function add(s) out[#out + 1] = s end

    local function line(key, comment)
        local pad = string.rep(" ", math.max(1, 16 - #key))
        add(string.format("    %s%s= %s,%s", key, pad, valueString(key),
            comment and ("   -- " .. comment) or ""))
    end

    add("-- sunseteasy_visuel : config exportee le " .. os.date("%d/%m/%Y a %H:%M"))
    add("-- A coller a la place de C.Default dans lua/sunseteasy_visuel/sh_config.lua")
    add("C.Default = {")
    line("enabled")
    line("intensity", "dosage global")

    for _, g in ipairs(SunsetVisuel.Groups) do
        add("")
        add("    -- " .. g.label)
        if g.toggle then line(g.toggle) end
        for _, p in ipairs(SunsetVisuel.Params) do
            if p.group == g.id then line(p.key) end
        end
    end

    add("}")
    return table.concat(out, "\n")
end

-- =====================================================================
--  RENDU
-- =====================================================================

local colorTable = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
}

local function shouldRender()
    if SunsetVisuel.Bypass then return false end
    local a = SunsetVisuel.Active
    if not a or not a.enabled then return false end
    if not IsValid(LocalPlayer()) then return false end
    -- Pas de post-process dans les rendus secondaires (cameras, ecrans TV,
    -- render targets d'autres addons) : inutile et couteux.
    if render.GetRenderTarget() ~= nil then return false end
    return a
end

hook.Add("RenderScreenspaceEffects", "SunsetVisuel_PostProcess", function()
    local a = shouldRender()
    if not a then return end

    if a.motionblur and a.mbAdd > 0 then
        DrawMotionBlur(a.mbAdd, a.mbDraw, a.mbDelay)
    end

    if a.sunbeams and a.sunMultiply > 0 then
        local sun = util.GetSunInfo()
        if sun and sun.direction and (sun.obstruction or 1) < 1 then
            local screen = (EyePos() + sun.direction * 4096):ToScreen()
            if screen.visible then
                DrawSunbeams(a.sunDarken, a.sunMultiply * (1 - sun.obstruction),
                    a.sunSize, screen.x / ScrW(), screen.y / ScrH())
            end
        end
    end

    if a.bloom and a.bloomMultiply > 0 then
        DrawBloom(a.bloomDarken, a.bloomMultiply, a.bloomSize, a.bloomSize,
            math.floor(a.bloomPasses), 1, a.bloomR, a.bloomG, a.bloomB)
    end

    colorTable["$pp_colour_addr"] = a._addr
    colorTable["$pp_colour_addg"] = a._addg
    colorTable["$pp_colour_addb"] = a._addb
    colorTable["$pp_colour_brightness"] = a.brightness
    colorTable["$pp_colour_contrast"] = a.contrast
    colorTable["$pp_colour_colour"] = a.saturation
    colorTable["$pp_colour_mulr"] = a.tintR
    colorTable["$pp_colour_mulg"] = a.tintG
    colorTable["$pp_colour_mulb"] = a.tintB
    DrawColorModify(colorTable)

    if a.sharpen and a.sharpenContrast > 0 then
        DrawSharpen(a.sharpenContrast, a.sharpenDistance)
    end
end)

-- ---------------------------------------------------------------------
--  Vignette : 4 bandes degradees dessinees par tranches.
--  Les rectangles sont pre-calcules (pas de math par frame), et refaits
--  seulement si l'ecran ou les reglages changent.
-- ---------------------------------------------------------------------
local VIG_STEPS = 28
local vigRects = {}
local vigW, vigH = 0, 0

local function buildVignette()
    vigRects = {}
    vigW, vigH = ScrW(), ScrH()

    local a = SunsetVisuel.Active
    if not a or not a.vignette then return end

    local alpha = a.vignetteAlpha or 0
    if alpha <= 0 then return end

    local bandW = math.max(1, vigW * (a.vignetteSize or 0.28))
    local bandH = math.max(1, vigH * (a.vignetteSize or 0.28))
    local stepW = bandW / VIG_STEPS
    local stepH = bandH / VIG_STEPS

    for i = 0, VIG_STEPS - 1 do
        -- Attenuation quadratique : opaque au bord, transparent vers le centre.
        local f = (1 - i / VIG_STEPS) ^ 2
        local av = math.floor(255 * alpha * f)
        if av > 0 then
            local x = i * stepW
            local y = i * stepH
            vigRects[#vigRects + 1] = { x,                  0, stepW + 1, vigH, av } -- gauche
            vigRects[#vigRects + 1] = { vigW - x - stepW,   0, stepW + 1, vigH, av } -- droite
            vigRects[#vigRects + 1] = { 0,                  y, vigW, stepH + 1, av } -- haut
            vigRects[#vigRects + 1] = { 0, vigH - y - stepH, vigW, stepH + 1, av }   -- bas
        end
    end
end

hook.Add("HUDPaintBackground", "SunsetVisuel_Vignette", function()
    local a = shouldRender()
    if not a or not a.vignette then return end

    if SunsetVisuel.VignetteDirty or vigW ~= ScrW() or vigH ~= ScrH() then
        SunsetVisuel.VignetteDirty = false
        buildVignette()
    end

    for i = 1, #vigRects do
        local r = vigRects[i]
        surface.SetDrawColor(0, 0, 0, r[5])
        surface.DrawRect(r[1], r[2], r[3], r[4])
    end
end)

-- =====================================================================
--  Convars (menu Options du spawnmenu) + commandes
-- =====================================================================

if not ConVarExists("sunset_visuel_enabled") then
    CreateClientConVar("sunset_visuel_enabled", "1", false, false,
        "Active les filtres visuels Sunset (0 = rendu GMod d'origine).", 0, 1)
end
if not ConVarExists("sunset_visuel_intensity") then
    CreateClientConVar("sunset_visuel_intensity", "100", false, false,
        "Dosage global des filtres visuels Sunset, en % (0 = aucun effet).", 0, 150)
end

cvars.AddChangeCallback("sunset_visuel_enabled", function(_, _, new)
    if cvarLock then return end
    cvarLock = true
    SunsetVisuel.Overrides.enabled = (tonumber(new) or 1) >= 1
    SunsetVisuel.Apply()
    scheduleSave()
    cvarLock = false
end, "SunsetVisuel")

cvars.AddChangeCallback("sunset_visuel_intensity", function(_, _, new)
    if cvarLock then return end
    cvarLock = true
    SunsetVisuel.Overrides.intensity = math.Clamp((tonumber(new) or 100) / 100, 0, 1.5)
    SunsetVisuel.Apply()
    scheduleSave()
    cvarLock = false
end, "SunsetVisuel")

-- Chargement au demarrage du client.
SunsetVisuel.Load()

hook.Add("InitPostEntity", "SunsetVisuel_Init", function()
    -- Les convars refletent l'etat charge (le joueur peut les voir dans Options).
    cvarLock = true
    RunConsoleCommand("sunset_visuel_enabled", SunsetVisuel.Get("enabled") and "1" or "0")
    RunConsoleCommand("sunset_visuel_intensity",
        tostring(math.Round((tonumber(SunsetVisuel.Get("intensity")) or 1) * 100)))
    cvarLock = false
    SunsetVisuel.Apply()
end)

-- Ecriture du fichier d'export (utilise par le bouton du menu).
function SunsetVisuel.WriteExport()
    local txt = SunsetVisuel.Export()
    if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
    file.Write(EXPORT_FILE, txt)
    SetClipboardText(txt)
    return txt, "garrysmod/data/" .. EXPORT_FILE
end

-- =====================================================================
--  HDR : on le coupe chez le client (C.ForceNoHDR)
-- =====================================================================
--  L'auto-exposition HDR de GMod assombrit / eblouit la scene toute seule et
--  se bagarre avec les filtres (et avec le 3D2D). mat_hdr_level 0 = HDR coupe.
--  La convar est archivee cote client : une fois poussee, elle reste.

--  SUNSET 28/10/2026 : DESACTIVE. GMod bloque mat_hdr_level depuis le Lua
--  (RunConsoleCommand ET ConCommand : "Command is blocked!"), la commande n'a
--  donc jamais eu d'effet ; elle laissait seulement 3 erreurs Lua a chaque
--  connexion, chez presque tous les joueurs (233 dans clientside_errors.txt).
--  Le HDR ne peut etre coupe que par le joueur lui-meme (options video).
hook.Remove("InitPostEntity", "SunsetVisuel_NoHDR") -- version precedente (lua refresh)
]=])
A("addons/sunseteasy_visuel/lua/","sunseteasy_visuel/cl_menu.lua",[=[
--[[
    Sunset EasyRP - VISUEL
    cl_menu.lua : OUTIL DE REGLAGE (menu DHTML colle a droite de l'ecran).

    Particularite volontaire : le menu ne couvre QUE la bande de droite et
    n'assombrit pas le reste -> on voit la map changer en direct pendant
    qu'on bouge les sliders. Le bouton "Comparer" coupe tous les filtres
    tant qu'on le maintient (avant / apres).

    Style Sunset habituel (navy + degrade orange->corail).
    Ouverture : !visuel  |  console : sunset_visuel
]]--

SunsetVisuel = SunsetVisuel or {}

local C = SunsetVisuel.Config
local PANEL_W = 430

-- =====================================================================
--  Payload envoye au HTML
-- =====================================================================
local function buildPayload()
    local admin = SunsetVisuel.IsAdmin()
    local canTune = admin or not C.ForceDefault

    local groups = {}
    for _, g in ipairs(SunsetVisuel.Groups) do
        local items = {}
        if admin then
            for _, p in ipairs(SunsetVisuel.Params) do
                if p.group == g.id then
                    items[#items + 1] = {
                        key = p.key,
                        label = p.label,
                        min = p.min,
                        max = p.max,
                        unit = p.unit or "",
                        adv = p.adv and true or false,
                        help = p.help,
                        value = math.Round((tonumber(SunsetVisuel.Get(p.key)) or 0) / p.scale),
                    }
                end
            end
        end

        local toggle = nil
        if g.toggle and canTune then
            toggle = { key = g.toggle, value = SunsetVisuel.Get(g.toggle) and true or false }
        end

        -- Un groupe sans slider ni interrupteur n'a rien a montrer.
        if #items > 0 or toggle then
            groups[#groups + 1] = {
                id = g.id, label = g.label, icon = g.icon, note = g.note,
                toggle = toggle, items = items,
            }
        end
    end

    local presets = {}
    if canTune then
        for _, p in ipairs(SunsetVisuel.Presets) do
            presets[#presets + 1] = { id = p.id, label = p.label }
        end
    end

    return {
        admin = admin,
        forced = C.ForceDefault and true or false,
        enabled = SunsetVisuel.Get("enabled") and true or false,
        intensity = math.Round((tonumber(SunsetVisuel.Get("intensity")) or 1) * 100),
        groups = groups,
        presets = presets,
    }
end

-- =====================================================================
--  Gabarit HTML / CSS / JS
-- =====================================================================
local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--bg0:#0a0d1c;--card:#151a33;
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.04);--surf2:rgba(255,255,255,.08);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--green:#2ee6a8;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;font-size:13px;}
#app{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;
	background:linear-gradient(180deg,rgba(16,21,45,.97) 0%,rgba(9,12,26,.97) 100%);
	border-left:1px solid var(--line2);
	transform:translateX(105%);transition:transform .2s ease;}
body.show #app{transform:translateX(0);}

/* ---- Header ---- */
#head{padding:16px 18px 14px;border-bottom:1px solid var(--line);
	display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex:0 0 auto;}
#head h1{font-size:16px;font-weight:800;letter-spacing:.4px;
	background:linear-gradient(90deg,var(--g1),var(--g3));-webkit-background-clip:text;
	-webkit-text-fill-color:transparent;}
#head .sub{font-size:10px;color:var(--tx3);margin-top:4px;letter-spacing:2.2px;text-transform:uppercase;}
#close{width:30px;height:30px;border-radius:8px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:14px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}

/* ---- Contenu ---- */
#content{flex:1;overflow-y:auto;padding:14px 18px 4px;}
#content::-webkit-scrollbar{width:7px;}
#content::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}

.card{background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:12px 13px;margin-bottom:11px;}
.card.off .items{display:none;}
.chead{display:flex;align-items:center;justify-content:space-between;gap:10px;}
.chead .ttl{display:flex;align-items:center;gap:9px;font-size:12.5px;font-weight:700;letter-spacing:.3px;}
.chead .ic{width:21px;height:21px;border-radius:6px;flex:0 0 auto;display:flex;
	align-items:center;justify-content:center;font-size:10px;font-weight:800;color:#20121a;
	background:linear-gradient(140deg,var(--g1),var(--g3));}
.note{font-size:10.5px;color:var(--tx3);line-height:1.45;margin-top:8px;}
.items{margin-top:6px;}

/* ---- Ligne de reglage ---- */
.row{padding:9px 0 3px;border-top:1px solid rgba(255,255,255,.05);}
.row:first-child{border-top:none;}
.row .lab{display:flex;align-items:baseline;justify-content:space-between;gap:10px;margin-bottom:6px;}
.row .lab span{font-size:12px;color:var(--tx2);font-weight:600;}
.row .lab b{font-size:12px;color:var(--g1);font-weight:800;min-width:52px;text-align:right;}
.row .hlp{font-size:10.5px;color:var(--tx3);line-height:1.4;margin:-1px 0 6px;}
input[type=range]{-webkit-appearance:none;width:100%;height:4px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;display:block;}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:13px;height:13px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.5);}

/* ---- Interrupteur ---- */
.sw{width:40px;height:23px;border-radius:12px;background:rgba(255,255,255,.13);
	position:relative;cursor:pointer;flex:0 0 auto;transition:background .15s;}
.sw.on{background:linear-gradient(90deg,var(--g2),var(--g3));}
.sw .kn{position:absolute;top:3px;left:3px;width:17px;height:17px;border-radius:50%;
	background:#fff;transition:left .15s;box-shadow:0 1px 3px rgba(0,0,0,.4);}
.sw.on .kn{left:20px;}

/* ---- Master ---- */
#master{background:linear-gradient(120deg,rgba(255,122,72,.16),rgba(255,77,109,.07));
	border:1px solid rgba(255,146,96,.28);}
#master .chead .ttl{font-size:13.5px;}

/* ---- Presets ---- */
.presets{display:flex;flex-wrap:wrap;gap:6px;margin-top:9px;}
.pst{padding:7px 12px;border-radius:8px;font-size:11.5px;font-weight:700;cursor:pointer;
	border:1px solid var(--line2);color:var(--tx2);background:rgba(0,0,0,.22);transition:.12s;}
.pst:hover{color:#fff;border-color:var(--g2);}

/* ---- Pied ---- */
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.btnrow{display:flex;gap:8px;}
.btn{flex:1;text-align:center;padding:10px 12px;border-radius:9px;font-size:12px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf);
	transition:.12s;user-select:none;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.cmp:active,.btn.cmp.held{background:linear-gradient(90deg,var(--g2),var(--g3));color:#fff;border-color:transparent;}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;margin-top:9px;line-height:1.45;}
.adv{display:flex;align-items:center;justify-content:space-between;gap:10px;
	padding:9px 12px;border:1px solid var(--line);border-radius:10px;margin-bottom:11px;
	background:rgba(0,0,0,.18);}
.adv span{font-size:11.5px;font-weight:700;color:var(--tx2);letter-spacing:.3px;}
.hidden{display:none !important;}

/* ---- Modale export ---- */
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.9);
	display:none;flex-direction:column;padding:16px;}
#modal.open{display:flex;}
#modal h2{font-size:14px;font-weight:800;margin-bottom:4px;}
#modal .path{font-size:10.5px;color:var(--tx3);margin-bottom:10px;word-break:break-all;line-height:1.5;}
#modal pre{flex:1;overflow:auto;background:#05070f;border:1px solid var(--line);border-radius:10px;
	padding:11px;font-family:Consolas,monospace;font-size:10.5px;line-height:1.5;color:#cfd6ff;
	white-space:pre;}
#modal pre::-webkit-scrollbar{width:7px;height:7px;}
#modal pre::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}
#modal .btnrow{margin-top:11px;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1>REGLAGE VISUEL</h1>
			<div class="sub">Sunset EasyRP</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content"></div>
	<div id="foot">
		<div class="btnrow">
			<div class="btn cmp" id="cmp">Comparer</div>
			<div class="btn" id="reset">Reinitialiser</div>
		</div>
		<div class="btnrow" id="exportrow" style="margin-top:8px;">
			<div class="btn grad" id="export">Exporter la config</div>
		</div>
		<div class="hint">Maintiens <b>Comparer</b> pour voir l'image d'origine.<br>
			Echap ferme le menu : les reglages restent appliques.</div>
	</div>
</div>

<div id="modal">
	<h2>Config a coller dans sh_config.lua</h2>
	<div class="path" id="mpath"></div>
	<pre id="mtext"></pre>
	<div class="btnrow">
		<div class="btn grad" id="mclose">Fermer</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;
var showAdv = false;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}

function makeSwitch(on,cb){
	var sw=el('div','sw'+(on?' on':''));
	sw.innerHTML='<div class="kn"></div>';
	sw.onclick=function(e){
		e.stopPropagation();
		on=!on;sw.className='sw'+(on?' on':'');
		cb(on);
	};
	return sw;
}

function makeSlider(it){
	var row=el('div','row'+(it.adv?' advrow':''));
	if(it.adv&&!showAdv)row.classList.add('hidden');
	var lab=el('div','lab');
	var val=el('b',null,it.value+(it.unit||''));
	lab.appendChild(el('span',null,esc(it.label)));
	lab.appendChild(val);
	row.appendChild(lab);
	if(it.help)row.appendChild(el('div','hlp',esc(it.help)));
	var inp=document.createElement('input');
	inp.type='range';inp.min=it.min;inp.max=it.max;inp.step=1;inp.value=it.value;
	inp.oninput=function(){
		val.textContent=inp.value+(it.unit||'');
		fillTrack(inp);
		gmod.set(it.key,parseFloat(inp.value));
	};
	row.appendChild(inp);
	fillTrack(inp);
	return row;
}

function render(){
	var c=document.getElementById('content');
	c.innerHTML='';

	/* --- Carte principale : on/off + dosage --- */
	var master=el('div','card');master.id='master';
	var mh=el('div','chead');
	mh.appendChild(el('div','ttl','<div class="ic">V</div><div>Filtres visuels</div>'));
	mh.appendChild(makeSwitch(P.enabled,function(on){P.enabled=on;gmod.toggle('enabled',on);}));
	master.appendChild(mh);
	var mi=el('div','items');
	mi.appendChild(makeSlider({key:'intensity',label:'Intensite globale',min:0,max:150,unit:'%',
		value:P.intensity,help:'Dose tous les effets d\'un coup. 0 % = image d\'origine.'}));
	master.appendChild(mi);
	if(P.presets.length){
		var pr=el('div','presets');
		P.presets.forEach(function(p){
			var b=el('div','pst',esc(p.label));
			b.onclick=function(){gmod.action('preset',p.id);};
			pr.appendChild(b);
		});
		master.appendChild(pr);
	}
	c.appendChild(master);

	/* --- Interrupteur "reglages avances" --- */
	if(P.admin){
		var adv=el('div','adv');
		adv.appendChild(el('span',null,'REGLAGES AVANCES'));
		adv.appendChild(makeSwitch(showAdv,function(on){
			showAdv=on;
			[].forEach.call(document.querySelectorAll('.advrow'),function(r){
				if(on)r.classList.remove('hidden');else r.classList.add('hidden');
			});
			[].forEach.call(document.querySelectorAll('input[type=range]'),fillTrack);
		}));
		c.appendChild(adv);
	}

	/* --- Groupes --- */
	P.groups.forEach(function(g){
		var card=el('div','card');
		var head=el('div','chead');
		head.appendChild(el('div','ttl','<div class="ic">'+esc(g.icon||'*')+'</div><div>'+esc(g.label)+'</div>'));
		if(g.toggle){
			head.appendChild(makeSwitch(g.toggle.value,function(on){
				g.toggle.value=on;
				if(on)card.classList.remove('off');else card.classList.add('off');
				gmod.toggle(g.toggle.key,on);
			}));
			if(!g.toggle.value)card.classList.add('off');
		}
		card.appendChild(head);
		var box=el('div','items');
		g.items.forEach(function(it){box.appendChild(makeSlider(it));});
		if(g.note)box.appendChild(el('div','note',esc(g.note)));
		card.appendChild(box);
		c.appendChild(card);
	});

	if(P.forced&&!P.admin){
		c.appendChild(el('div','hint','Le rendu est impose par le serveur.<br>Tu peux seulement le couper ou le doser.'));
	}
}

/* -------- Pied de page -------- */
document.getElementById('close').onclick=function(){gmod.action('close','');};
document.getElementById('reset').onclick=function(){gmod.action('reset','');};
document.getElementById('export').onclick=function(){gmod.action('export','');};
if(!P.admin)document.getElementById('exportrow').classList.add('hidden');

var cmp=document.getElementById('cmp');
function cmpOn(){cmp.classList.add('held');gmod.action('bypass','1');}
function cmpOff(){cmp.classList.remove('held');gmod.action('bypass','0');}
cmp.onmousedown=cmpOn;
cmp.onmouseup=cmpOff;
cmp.onmouseleave=cmpOff;

/* -------- Modale export -------- */
document.getElementById('mclose').onclick=function(){document.getElementById('modal').classList.remove('open');};

/* -------- Rappels Lua -> JS -------- */
window.showExport=function(d){
	document.getElementById('mtext').textContent=d.text;
	document.getElementById('mpath').innerHTML='Copie dans le presse-papier + ecrite dans '+esc(d.path);
	document.getElementById('modal').classList.add('open');
};
window.refresh=function(p){P=p;render();};
window.closeUI=function(){document.body.classList.remove('show');};

document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('close','');});

render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================
local function pushPayload(pnl)
    local json = string.gsub(util.TableToJSON(buildPayload()), "</", "<\\/")
    pnl:QueueJavascript("if(window.refresh)refresh(" .. json .. ")")
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  En 32 bits, le DHTML lance un navigateur Chromium qui epuise la memoire
--  du jeu -> crash. Meme outil en VGUI (kit SunsetUI) : memes appels que le
--  pont JS (SunsetVisuel.Set, Bypass, Reset, SetPreset, WriteExport) et
--  meme payload (buildPayload), reconstruit apres reset / preset.
--  SunsetUI est resolu dans les fonctions (la lib peut se charger apres).
-- =====================================================================

-- Polices : peu de combinaisons (partagees avec le reste du kit)
local tLuaFontDefs = {
    h1 = { "Bold", 1 },
    b  = { "Bold", 0.78 },
    m  = { "Medium", 0.72 },
    s  = { "Medium", 0.62 },
    sb = { "Bold", 0.62 },
}
local tLuaFonts = {}

local function F(sKey)
    local sFont = tLuaFonts[sKey]
    if sFont then return sFont end
    local t = tLuaFontDefs[sKey] or tLuaFontDefs.m
    sFont = SunsetUI.Font(t[1], t[2])
    tLuaFonts[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SunsetVisuel:LuaFonts", function()
    tLuaFonts = {}
end)

-- Couleurs (creees une fois)
local cLuaTop    = Color(16, 21, 45, 248)  -- rgba(16,21,45,.97)
local cLuaBot    = Color(9, 12, 26, 248)   -- rgba(9,12,26,.97)
local cLuaFoot   = Color(6, 8, 18, 140)    -- rgba(6,8,18,.55)
local cLuaRow    = Color(255, 255, 255, 13)
local cLuaTrack  = Color(255, 255, 255, 36)
local cLuaRing   = Color(255, 122, 72, 128)
local cLuaSwOff  = Color(255, 255, 255, 33)
local cLuaKnobSh = Color(0, 0, 0, 90)
local cMasterL   = Color(52, 34, 42)       -- carte principale : degrade orange -> rose
local cMasterM   = Color(40, 27, 42)
local cMasterLn  = Color(81, 53, 53)
local cAdvBg     = Color(14, 17, 34)

-- Icones des groupes (le HTML affiche une lettre)
local tGroupIcons = {
    couleur = "eye", bloom = "zap", nettete = "target",
    vignette = "image", soleil = "sun", flou = "activity",
}

-- ---------------------------------------------------------------------
--  Slider maison (le kit n'en a pas) : valeurs entieres, glisser-deposer
-- ---------------------------------------------------------------------
local SLIDER = {}

function SLIDER:Init()
    self.iMin, self.iMax, self.iValue = 0, 100, 0
    self:SetCursor("hand")
end

function SLIDER:SetRange(iMin, iMax) self.iMin, self.iMax = iMin, iMax end
function SLIDER:SetValue(v) self.iValue = math.Clamp(math.Round(tonumber(v) or 0), self.iMin, self.iMax) end

function SLIDER:UpdateFromCursor()
    local w, h = self:GetSize()
    local iPad = math.floor(h / 2)
    local x = self:CursorPos()
    local f = math.Clamp((x - iPad) / math.max(w - iPad * 2, 1), 0, 1)
    local v = math.Round(self.iMin + f * (self.iMax - self.iMin))
    if v ~= self.iValue then
        self.iValue = v
        if self.OnValueChanged then self:OnValueChanged(v) end
    end
end

function SLIDER:OnMousePressed(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = true
    self:MouseCapture(true)
    self:UpdateFromCursor()
end

function SLIDER:OnMouseReleased(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = false
    self:MouseCapture(false)
end

function SLIDER:Think()
    if not self.bDrag then return end
    if not input.IsMouseDown(MOUSE_LEFT) then
        self.bDrag = false
        self:MouseCapture(false)
        return
    end
    self:UpdateFromCursor()
end

function SLIDER:Paint(w, h)
    local SUI = SunsetUI
    local iPad = math.floor(h / 2)
    local iTrack = math.max(2, math.Round(h * 0.2))
    local y = math.floor((h - iTrack) / 2)
    local iRange = self.iMax - self.iMin
    local f = iRange > 0 and (self.iValue - self.iMin) / iRange or 0
    local iFill = math.Round((w - iPad * 2) * f)
    local r = math.floor(iTrack / 2)
    draw.RoundedBox(r, iPad, y, w - iPad * 2, iTrack, cLuaTrack)
    if iFill > 0 then draw.RoundedBox(r, iPad, y, iFill, iTrack, SUI.Col.Acc2) end
    local iKnob = math.floor(h * 0.3)
    SUI.Disc(iPad + iFill, h / 2, iKnob + math.max(2, math.Round(iKnob * 0.45)), cLuaRing)
    SUI.Disc(iPad + iFill, h / 2, iKnob, SUI.Col.White)
    return true
end

vgui.Register("SunsetVisuel.Slider", SLIDER, "DPanel")

-- ---------------------------------------------------------------------
--  Interrupteur maison (le kit n'en a pas)
-- ---------------------------------------------------------------------
local SWITCH = {}

function SWITCH:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.bOn = false
    self.fAnim = 0
end

function SWITCH:SetOn(b)
    self.bOn = b and true or false
    self.fAnim = self.bOn and 1 or 0
end

function SWITCH:DoClick()
    SunsetUI.Sound("click")
    self.bOn = not self.bOn
    if self.OnToggle then self:OnToggle(self.bOn) end
end

function SWITCH:Paint(w, h)
    local SUI = SunsetUI
    self.fAnim = SUI.Approach(self.fAnim, self.bOn and 1 or 0, 16)
    local r = math.floor(h / 2)
    if self.fAnim > 0.5 then
        SUI.Gradient(r, 0, 0, w, h, SUI.Col.Acc2, nil, SUI.Col.Acc3)
    else
        draw.RoundedBox(r, 0, 0, w, h, cLuaSwOff)
    end
    local iKnob = math.floor(h / 2) - math.max(2, math.Round(h * 0.13))
    local cx = r + (w - r * 2) * self.fAnim
    SUI.Disc(cx, h / 2 + 1, iKnob, cLuaKnobSh)
    SUI.Disc(cx, h / 2, iKnob, SUI.Col.White)
    return true
end

vgui.Register("SunsetVisuel.Switch", SWITCH, "DButton")

-- ---------------------------------------------------------------------
--  Petits blocs de mise en page
-- ---------------------------------------------------------------------

-- Panneau "auto-hauteur" : suit la hauteur de ses enfants dockes en haut
local function autoHeight(v)
    function v:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end
end

-- Texte enveloppe (hauteur automatique)
local function luaText(vParent, sText, sFontKey, cColor, bCenter)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(1)
    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F(sFontKey)
        self.tLines = SunsetUI.Wrap(sText, sFont, w)
        self.iLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
        local iH = #self.tLines * self.iLine
        if h ~= iH then self:SetTall(iH) end
    end
    function v:Paint(w)
        local tLines = self.tLines
        if not tLines then return end
        local sFont = F(sFontKey)
        local x = bCenter and w / 2 or 0
        local iAlign = bCenter and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], sFont, x, (i - 1) * self.iLine, cColor, iAlign, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Rangee de boutons de largeur egale (dockee en haut)
local function buttonRow(vParent, iTall, iMarginTop)
    local SUI = SunsetUI
    local vRow = vParent:Add("DPanel")
    vRow:Dock(TOP)
    vRow:DockMargin(0, iMarginTop or 0, 0, 0)
    vRow:SetTall(iTall)
    function vRow:Paint() end
    function vRow:PerformLayout(w, h)
        local tKids = self:GetChildren()
        local n = #tKids
        if n == 0 then return end
        local iGap = SUI.R(0.4)
        local iW = math.floor((w - iGap * (n - 1)) / n)
        for i, v in ipairs(tKids) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(i == n and (w - (i - 1) * (iW + iGap)) or iW, h)
        end
    end
    return vRow
end

-- Slider -> valeur interne (memes regles que gmod.set du HTML)
local function setValueLua(sKey, fValue)
    if sKey == "intensity" then
        SunsetVisuel.Set("intensity", fValue / 100)
        return
    end
    local p = SunsetVisuel.ParamByKey[sKey]
    if not p then return end
    SunsetVisuel.Set(sKey, fValue * p.scale)
end

-- Ligne de reglage : libelle, valeur, aide optionnelle, slider
local function sliderRowLua(vParent, it, bFirst)
    local SUI = SunsetUI
    local C = SUI.Col
    local iLabH, iSlH = SUI.R(1.3), SUI.R(1.1)
    local sUnit = it.unit or ""
    local sVal = it.value .. sUnit

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(0.2) + iLabH + iSlH + SUI.R(0.4))

    local vSl = v:Add("SunsetVisuel.Slider")
    vSl:SetRange(it.min, it.max)
    vSl:SetValue(it.value)
    function vSl:OnValueChanged(iVal)
        it.value = iVal
        sVal = iVal .. sUnit
        setValueLua(it.key, iVal)
        if it.fnChanged then it.fnChanged(iVal) end
    end

    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local y = SUI.R(0.2) + iLabH
        if it.help then
            local sFont = F("s")
            self.tHelp = SUI.Wrap(it.help, sFont, w)
            self.iHelpLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
            y = y + #self.tHelp * self.iHelpLine + SUI.R(0.2)
        end
        vSl:SetPos(0, y)
        vSl:SetSize(w, iSlH)
        local iH = y + iSlH + SUI.R(0.4)
        if h ~= iH then self:SetTall(iH) end
    end

    function v:Paint(w)
        if not bFirst then
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
        end
        local cy = SUI.R(0.2) + iLabH / 2
        draw.SimpleText(it.label, F("m"), 0, cy, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sVal, F("b"), w, cy, C.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local tHelp = self.tHelp
        if tHelp then
            local sFont = F("s")
            local y = SUI.R(0.2) + iLabH
            for i = 1, #tHelp do
                draw.SimpleText(tHelp[i], sFont, 0, y + (i - 1) * self.iHelpLine, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
    end
    return v
end

-- Carte : en-tete (icone, titre, interrupteur optionnel), hauteur auto
local function cardLua(vParent, sIcon, sTitle, bToggle, fnToggle, bMaster)
    local SUI = SunsetUI
    local C = SUI.Col
    local iPad = SUI.R(0.75)
    local iHeadH = SUI.R(1.6)

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.55))
    v:DockPadding(iPad, iPad, iPad, iPad)
    autoHeight(v)

    function v:Paint(w, h)
        local r = SUI.R(0.6)
        if bMaster then
            draw.RoundedBox(r, 0, 0, w, h, cMasterLn)
            SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, cMasterM, cMasterL, nil)
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        end
    end

    local vHead = v:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    function vHead:Paint(w, h)
        local iBox = SUI.R(1.05)
        local y = (h - iBox) / 2
        SUI.Accent(SUI.R(0.3), 0, y, iBox, iBox)
        SUI.DrawIconC(sIcon, iBox / 2, h / 2, SUI.R(0.62), C.White)
        draw.SimpleText(sTitle, bMaster and F("b") or F("m"), iBox + SUI.R(0.5), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    if bToggle ~= nil then
        local vSw = vHead:Add("SunsetVisuel.Switch")
        vSw:SetOn(bToggle)
        vSw:SetSize(SUI.R(2), SUI.R(1.15))
        function vSw:OnToggle(bOn) fnToggle(bOn) end
        function vHead:PerformLayout(w, h)
            vSw:SetPos(w - vSw:GetWide(), math.floor((h - vSw:GetTall()) / 2))
        end
    end
    return v
end

local function openMenuLua()
    local SUI = SunsetUI
    local C = SUI.Col

    local P = buildPayload()
    local bShowAdv = false
    local iW = math.min(SUI.R(21), math.floor(ScrW() * 0.5))

    -- Bande droite : toute la hauteur, glisse depuis la droite, n'assombrit
    -- pas le reste de l'ecran (on voit la map changer en direct)
    local pnl = vgui.Create("EditablePanel")
    pnl:SetSize(iW, ScrH())
    pnl:SetPos(ScrW(), 0)
    pnl:MakePopup()
    pnl:MoveTo(ScrW() - iW, 0, 0.2, 0, 0.6)
    pnl.iRadius = 0 -- pour SunsetUI.Modal
    SUI.PushMenu(pnl)
    SunsetVisuel.Menu = pnl

    function pnl:Paint(w, h)
        SUI.GradientV(0, 0, 0, w, h, cLuaTop, cLuaBot)
        surface.SetDrawColor(C.Stroke2O)
        surface.DrawRect(0, 0, 1, h)
    end

    local function closeMenu()
        if not IsValid(pnl) or pnl.bClosing then return end
        SunsetVisuel.Bypass = false
        pnl.bClosing = true
        SUI.PopMenu(pnl)
        pnl:SetMouseInputEnabled(false)
        pnl:SetKeyboardInputEnabled(false)
        pnl:Stop()
        pnl:MoveTo(ScrW(), 0, 0.2, 0, -1, function()
            if IsValid(pnl) then pnl:Remove() end
        end)
    end
    SunsetVisuel.CloseMenu = closeMenu
    pnl.Close = closeMenu -- Echap (SunsetUI.CloseTop)

    function pnl:OnRemove()
        SUI.PopMenu(self)
        SunsetVisuel.Bypass = false
        if SunsetVisuel.Menu == self then SunsetVisuel.Menu = nil end
    end

    -- ---- En-tete ----
    local vHead = pnl:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3.6))
    local sSub = SUI.Upper("Sunset EasyRP")
    function vHead:Paint(w, h)
        local x, y = SUI.R(0.9), SUI.R(0.75)
        draw.SimpleText("RÉGLAGE VISUEL", F("h1"), x, y, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(sSub, F("sb"), x, y + draw.GetFontHeight(F("h1")) + SUI.R(0.15), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(1.6), SUI.R(1.6))
    function vClose:DoClick() closeMenu() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(0.9) - vClose:GetWide(), SUI.R(0.75))
    end

    -- ---- Pied (place reservee en bas pour l'avis "menu 32 bits") ----
    local vFoot = pnl:Add("DPanel")
    vFoot:Dock(BOTTOM)
    local iNotice = SUI.Notice32 and SUI.R(2.9) or 0
    vFoot:DockPadding(SUI.R(0.9), SUI.R(0.7), SUI.R(0.9), SUI.R(0.7) + iNotice)
    function vFoot:Paint(w, h)
        surface.SetDrawColor(cLuaFoot)
        surface.DrawRect(1, 0, w - 1, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, 0, w - 1, 1)
    end
    autoHeight(vFoot)

    -- ---- Contenu (docke en dernier : prend le reste) ----
    local vScroll = pnl:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vScroll:DockMargin(SUI.R(0.9), SUI.R(0.7), SUI.R(0.5), SUI.R(0.3))

    local render

    -- Reconstruit tout le contenu (comme render() du JS) en gardant le defilement
    render = function()
        if not IsValid(pnl) then return end
        local vBar = vScroll:GetVBar()
        local fScroll = vBar:GetScroll()
        vScroll:Clear()

        -- Carte principale : on/off + dosage + presets
        local vMaster = cardLua(vScroll, "eye", "Filtres visuels", P.enabled, function(bOn)
            P.enabled = bOn
            SunsetVisuel.Set("enabled", bOn)
        end, true)
        local vMI = vMaster:Add("DPanel")
        vMI:Dock(TOP)
        vMI:DockMargin(0, SUI.R(0.3), 0, 0)
        function vMI:Paint() end
        autoHeight(vMI)
        sliderRowLua(vMI, {
            key = "intensity", label = "Intensité globale", min = 0, max = 150, unit = "%",
            value = P.intensity, help = "Dose tous les effets d'un coup. 0 % = image d'origine.",
            fnChanged = function(iVal) P.intensity = iVal end,
        }, true)

        if #P.presets > 0 then
            local vFlow = vMaster:Add("DPanel")
            vFlow:Dock(TOP)
            vFlow:DockMargin(0, SUI.R(0.4), 0, 0)
            function vFlow:Paint() end
            for _, p in ipairs(P.presets) do
                local vChip = vFlow:Add("SUI.Chip")
                vChip:SetData(p.label)
                function vChip:DoClick()
                    if SunsetVisuel.SetPreset(tostring(p.id)) then
                        P = buildPayload()
                        timer.Simple(0, render) -- differe : la pastille cliquee est detruite par render
                    end
                end
            end
            -- Retour a la ligne des pastilles (flex-wrap du HTML)
            function vFlow:PerformLayout(w, h)
                if w <= 0 then return end
                local iGap = SUI.R(0.3)
                local x, y, iRowH = 0, 0, 0
                for _, vChild in ipairs(self:GetChildren()) do
                    local cw, ch = vChild:GetSize()
                    if x > 0 and x + cw > w then
                        x = 0
                        y = y + iRowH + iGap
                        iRowH = 0
                    end
                    vChild:SetPos(x, y)
                    x = x + cw + iGap
                    iRowH = math.max(iRowH, ch)
                end
                local iH = y + iRowH
                if h ~= iH then self:SetTall(iH) end
            end
        end

        -- Interrupteur "reglages avances"
        if P.admin then
            local vAdv = vScroll:Add("DPanel")
            vAdv:Dock(TOP)
            vAdv:DockMargin(0, 0, 0, SUI.R(0.55))
            vAdv:SetTall(SUI.R(2.3))
            local sAdv = SUI.Upper("Réglages avancés")
            function vAdv:Paint(w, h)
                SUI.BoxStroke(SUI.R(0.5), 0, 0, w, h, cAdvBg, C.StrokeO)
                draw.SimpleText(sAdv, F("sb"), SUI.R(0.6), h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local vSw = vAdv:Add("SunsetVisuel.Switch")
            vSw:SetOn(bShowAdv)
            vSw:SetSize(SUI.R(2), SUI.R(1.15))
            function vSw:OnToggle(bOn)
                bShowAdv = bOn
                timer.Simple(0, render)
            end
            function vAdv:PerformLayout(w, h)
                vSw:SetPos(w - SUI.R(0.6) - vSw:GetWide(), math.floor((h - vSw:GetTall()) / 2))
            end
        end

        -- Groupes
        for _, g in ipairs(P.groups) do
            local bOn, bToggle = true, nil
            if g.toggle then
                bOn = g.toggle.value and true or false
                bToggle = bOn
            end
            local vCard = cardLua(vScroll, tGroupIcons[g.id] or "settings", tostring(g.label or ""),
                bToggle, function(b)
                    g.toggle.value = b
                    SunsetVisuel.Set(tostring(g.toggle.key), b)
                    timer.Simple(0, render) -- carte coupee = reglages masques
                end)
            if bOn then
                local bFirst = true
                for _, it in ipairs(g.items) do
                    if not it.adv or bShowAdv then
                        local vRow = sliderRowLua(vCard, it, bFirst)
                        if bFirst then vRow:DockMargin(0, SUI.R(0.3), 0, 0) end
                        bFirst = false
                    end
                end
                if g.note then
                    local vNote = luaText(vCard, g.note, "s", C.Muted2)
                    vNote:DockMargin(0, SUI.R(0.4), 0, 0)
                end
            end
        end

        if P.forced and not P.admin then
            local vHint = luaText(vScroll, "Le rendu est imposé par le serveur.\nTu peux seulement le couper ou le doser.", "s", C.Muted2, true)
            vHint:DockMargin(0, 0, 0, SUI.R(0.5))
        end

        -- Defilement conserve (la toile n'a sa taille qu'apres la mise en page)
        timer.Simple(0.03, function()
            if IsValid(vScroll) then vScroll:GetVBar():SetScroll(fScroll) end
        end)
    end

    -- ---- Pied de page ----
    local vRow1 = buttonRow(vFoot, SUI.R(2.1))
    local vCmp = vRow1:Add("SUI.Button")
    vCmp:SetStyle("ghost")
    vCmp:SetFontSize(0.78)
    vCmp:SetLabel("Comparer")
    -- Comparer : maintenu = filtres coupes (avant / apres)
    local function cmpOff()
        if not vCmp.bHeld then return end
        vCmp.bHeld = false
        vCmp:SetStyle("ghost")
        SunsetVisuel.Bypass = false
    end
    function vCmp:OnDepressed()
        SUI.Sound("click")
        self.bHeld = true
        self:SetStyle("accent")
        SunsetVisuel.Bypass = true
    end
    function vCmp:OnReleased() cmpOff() end
    function vCmp:Think()
        if self.bHeld and (not input.IsMouseDown(MOUSE_LEFT) or not self:IsHovered()) then cmpOff() end
    end

    local vReset = vRow1:Add("SUI.Button")
    vReset:SetStyle("ghost")
    vReset:SetFontSize(0.78)
    vReset:SetLabel("Réinitialiser")
    function vReset:DoClick()
        SunsetVisuel.Reset()
        P = buildPayload()
        render()
    end

    if P.admin then
        local vRow2 = buttonRow(vFoot, SUI.R(2.1), SUI.R(0.4))
        local vExport = vRow2:Add("SUI.Button")
        vExport:SetStyle("accent")
        vExport:SetFontSize(0.78)
        vExport:SetLabel("Exporter la config")
        function vExport:DoClick()
            local sTxt, sPath = SunsetVisuel.WriteExport()
            sTxt = tostring(sTxt or "")

            -- Modale : texte a coller dans sh_config.lua
            local iMW = pnl:GetWide() - SUI.R(1.4)
            local iMH = math.floor(pnl:GetTall() * 0.8)
            local vCard, vOv = SUI.Modal(pnl, iMW, iMH)
            local iPad = SUI.R(0.9)
            vCard:DockPadding(iPad, iPad, iPad, iPad)

            local vTitle = vCard:Add("DPanel")
            vTitle:Dock(TOP)
            vTitle:SetTall(SUI.R(1.4))
            function vTitle:Paint(w, h)
                draw.SimpleText("Config à coller dans sh_config.lua", F("b"), 0, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local vPath = luaText(vCard, "Copiée dans le presse-papier + écrite dans " .. tostring(sPath or "?"), "s", C.Muted2)
            vPath:DockMargin(0, SUI.R(0.2), 0, SUI.R(0.6))

            local vBtnClose = vCard:Add("SUI.Button")
            vBtnClose:Dock(BOTTOM)
            vBtnClose:DockMargin(0, SUI.R(0.6), 0, 0)
            vBtnClose:SetTall(SUI.R(2.1))
            vBtnClose:SetStyle("accent")
            vBtnClose:SetFontSize(0.78)
            vBtnClose:SetLabel("Fermer")
            function vBtnClose:DoClick() vOv:Close() end

            -- Lecture seule : frappe refusee, toute modification annulee
            local vText = vCard:Add("SUI.Entry")
            vText:Dock(FILL)
            vText:SetMultiline(true)
            vText:SetFontSize(0.62)
            vText:SetFilter(function() return false end)
            vText:SetValue(sTxt)
            vText.vEntry:SetVerticalScrollbarEnabled(true)
            function vText:OnChange(sValue)
                if sValue ~= sTxt then self:SetValue(sTxt) end
            end
        end
    end

    local vHint = luaText(vFoot, "Maintiens Comparer pour voir l'image d'origine.\nÉchap ferme le menu : les réglages restent appliqués.", "s", C.Muted2, true)
    vHint:DockMargin(0, SUI.R(0.5), 0, 0)

    if SUI.Notice32 then SUI.Notice32(pnl) end

    render()
end

function SunsetVisuel.OpenMenu()
    -- Outil de reglage reserve aux SUPERADMIN : les joueurs passent par
    -- Q > Options > EasyRP Option pour couper ou doser les filtres.
    if not SunsetVisuel.IsAdmin() then return end

    if IsValid(SunsetVisuel.Menu) then
        SunsetVisuel.CloseMenu()
        return
    end

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même outil en Lua (VGUI), cf. section "VERSION LUA" plus haut.
    if SunsetUI and SunsetUI.UseLua() then
        openMenuLua()
        return
    end

    local json = string.gsub(util.TableToJSON(buildPayload()), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetVisuel.Menu = pnl

    local function closeMenu()
        if not IsValid(pnl) then return end
        SunsetVisuel.Bypass = false
        pnl:QueueJavascript("if(window.closeUI)closeUI()")
        timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
    end
    SunsetVisuel.CloseMenu = closeMenu

    -- Slider deplace : application immediate (unites d'affichage -> internes).
    pnl:AddFunction("gmod", "set", function(key, value)
        key = tostring(key)
        value = tonumber(value)
        if not value then return end

        if key == "intensity" then
            SunsetVisuel.Set("intensity", value / 100)
            return
        end

        local p = SunsetVisuel.ParamByKey[key]
        if not p then return end
        SunsetVisuel.Set(key, value * p.scale)
    end)

    pnl:AddFunction("gmod", "toggle", function(key, on)
        SunsetVisuel.Set(tostring(key), on and true or false)
    end)

    pnl:AddFunction("gmod", "action", function(name, arg)
        name = tostring(name)

        if name == "close" then
            closeMenu()

        elseif name == "bypass" then
            SunsetVisuel.Bypass = (tostring(arg) == "1")

        elseif name == "reset" then
            SunsetVisuel.Reset()
            pushPayload(pnl)

        elseif name == "preset" then
            if SunsetVisuel.SetPreset(tostring(arg)) then pushPayload(pnl) end

        elseif name == "export" then
            local txt, path = SunsetVisuel.WriteExport()
            local js = string.gsub(util.TableToJSON({ text = txt, path = path }), "</", "<\\/")
            pnl:QueueJavascript("if(window.showExport)showExport(" .. js .. ")")
        end
    end)

    pnl.OnRemove = function()
        SunsetVisuel.Bypass = false
        if SunsetVisuel.Menu == pnl then SunsetVisuel.Menu = nil end
    end
end

function SunsetVisuel.CloseMenu()
    if IsValid(SunsetVisuel.Menu) then SunsetVisuel.Menu:Remove() end
end

concommand.Add(C.ConCommand, function() SunsetVisuel.OpenMenu() end,
    nil, "Ouvre l'outil de reglage visuel Sunset.")

-- Ouverture demandee par le serveur (commande chat).
net.Receive("SunsetVisuel_Open", function()
    SunsetVisuel.OpenMenu()
end)
]=])

