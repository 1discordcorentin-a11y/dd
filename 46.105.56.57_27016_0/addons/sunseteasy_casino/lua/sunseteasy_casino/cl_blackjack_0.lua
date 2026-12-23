-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/cl_blackjack.lua
--[[
    Blackjack, côté joueur : cartes et jetons posés sur le tapis, vue de près, choix, sons.
    Le serveur envoie l'état complet de la table ; on le compare au précédent pour faire glisser et retourner les cartes.
    Une table vide ne coûte rien. Une table qui joue : trois dessins (jetons, ombres, cartes) gardés en mémoire entre deux mouvements.
]]
local V = SunsetCasinoBati
local J = V.BJ
local NET = "SunsetCasino.Blackjack"
local PLANCHE = Material("models/sunseteasy/casino/cartes_jeu")
local PLEINE = Material("models/sunseteasy/casino/jetons_jeu") -- la même planche sans transparence : les jetons ont du relief
local DOS, OMBRE, DESSUS, TRANCHE, ROND = 52, 53, 54, 60, 67 -- cases de la planche (_outils/casino/jeux_cartes.py)
local LC, HC = 3.4, 4.76 -- taille d'une carte
local Z = V.TapisZ
local LR, LV, LB = 228, 220, 202 -- lumière de la salle
local sin, cos, rad, floor, min, max = math.sin, math.cos, math.rad, math.floor, math.min, math.max

V.TablesVues = V.TablesVues or {} -- numéro -> { etat, cartes, jetons... }
local B = V.TablesVues
local ecran, iMise = nil, 1

local function son(nom, i, fort, hauteur, delai)
    local function jouer() sound.Play("sunseteasy_casino/" .. nom .. ".wav", V.MondeTable(i, 0, 8, 40), 60, hauteur or 100, fort) end
    if delai and delai > 0 then timer.Simple(delai, jouer) else jouer() end
end

-- ------------------------------------------------------------ où va chaque chose (repère de la table)
local COTES = {}
for k, q in ipairs(V.PlacesBJ) do
    local s, c = sin(rad(q[1])), cos(rad(q[1]))
    COTES[k] = { s = s, c = c, dir = math.atan2(-c, -s) } -- dir : du joueur vers la banque
end
-- Carte n d'une main de nb cartes ; place k, main m sur nm
local function lieuCarte(k, m, nm, n, nb)
    local q = COTES[k]
    local o, a -- vers la droite du joueur, vers la banque
    if nm == 2 then -- deux mains côte à côte : en cascade, les chiffres restent lisibles
        o = (m == 1 and -3.4 or 1.9) + min(1.25, 1.5 / max(1, nb - 1)) * (n - 1)
        a = nb > 2 and min(.85, 2.6 / (nb - 1)) * (nb - n) or 0
    else
        o = min(1.25, 7 / max(1, nb - 1)) * (n - 1 - (nb - 1) / 2)
        a = .3 * (n - 1)
    end
    return 24.2 * q.s - q.c * o - q.s * a, -12 + 23.4 * q.c + q.s * o - q.c * a, q.dir
end
local function lieuBanque(n, nb)
    local pas = min(3.7, 15 / max(1, nb - 1))
    return (nb - 1) / 2 * pas - (n - 1) * pas, -7.6, -math.pi / 2
end
-- Mise de la main m ; gain = la pile posée à côté
local function lieuMise(k, m, nm, gain)
    local q = COTES[k]
    local o = nm == 2 and (m == 1 and -2 or 2) or 0
    if gain then o = o + (nm == 2 and m == 1 and -3.2 or 3.3) end
    return 30.5 * q.s - q.c * o, -12 + 30 * q.c + q.s * o
end

-- ------------------------------------------------------------ cartes en mouvement
local GLISSE, TOURNE = .38, .22
local function ou(o, t) -- position, direction et hauteur d'une carte à l'instant t
    local q = min(1, max(0, (t - o.t0) / o.d))
    local e = 1 - (1 - q) ^ 3
    local tour = (o.h1 - o.h0 + math.pi) % (2 * math.pi) - math.pi
    return o.x0 + (o.x1 - o.x0) * e, o.y0 + (o.y1 - o.y0) * e, o.h0 + tour * e, o.z + sin(q * math.pi) * 1.1
end
local function face(o, t) -- 0 = dos, 1 = face
    if not o.tf then return o.f1 end
    return o.f0 + (o.f1 - o.f0) * min(1, max(0, (t - o.tf) / TOURNE))
end
local function vers(o, t, x, y, h)
    o.x0, o.y0, o.h0 = ou(o, t)
    o.x1, o.y1, o.h1, o.t0 = x, y, h, t
end

local function ranger(T, N, t, direct)
    local av, A = T.cartes, T.etat
    for k = 1, 5 do -- paire séparée : la deuxième carte devient la première de l'autre main
        local P, Q = A and A.places[k], N.places[k]
        if P and Q and #P.mains == 1 and #Q.mains == 2 then av[k .. "_2_1"], av[k .. "_1_2"] = av[k .. "_1_2"], nil end
    end
    local voulu, ordre = {}, {}
    local delai = N.phase == J.BANQUE and .6 or .05
    local function carte(cle, c, n, x, y, h)
        local o = av[cle]
        if not o then
            o = { c = c, f1 = c > 0 and 1 or 0 }
            if direct then
                o.x0, o.y0, o.h0, o.t0, o.d = x, y, h, t - 9, .1
            else
                o.x0, o.y0, o.h0, o.t0, o.d, o.f0 = 17, -14.5, rad(-160), t + delai, GLISSE, 0 -- sort du sabot
                if c > 0 then o.tf = o.t0 + .3 end
                son("carte", T.i, .5, math.random(94, 108), delai)
                delai = delai + (N.phase == J.BANQUE and V.BJ_CARTE or V.BJ_DONNE)
            end
            o.x1, o.y1, o.h1 = x, y, h
        else
            if math.abs(o.x1 - x) + math.abs(o.y1 - y) > .02 then vers(o, t, x, y, h) end
            if o.c ~= c then -- la carte cachée de la banque
                o.c, o.f0, o.f1, o.tf = c, 0, 1, t + .2
                son("carte", T.i, .5, 125, .2)
            end
        end
        o.z = Z + .1 + n * .05
        voulu[cle] = o
        ordre[#ordre + 1] = o
    end
    local n, encore = 1, true
    while encore do
        encore = false
        for k = 1, 5 do
            local P = N.places[k]
            for m, M in ipairs(P and P.mains or {}) do
                if M.cartes[n] then
                    encore = true
                    carte(k .. "_" .. m .. "_" .. n, M.cartes[n], n, lieuCarte(k, m, #P.mains, n, #M.cartes))
                end
            end
        end
        if N.banque[n] then
            encore = true
            carte("b_" .. n, N.banque[n], n, lieuBanque(n, #N.banque))
        end
        n = n + 1
    end
    -- cartes finies : vers la défausse, à gauche de la banque
    local sortie = 0
    for cle, o in pairs(av) do
        if not voulu[cle] and not direct then
            local f = face(o, t)
            vers(o, t, -25.2, -14.2, -math.pi / 2)
            o.t0, o.d, o.f0, o.f1, o.tf, o.part = t + sortie, .35, f, 0, t + sortie, t + sortie + .35
            sortie = sortie + .015
            ordre[#ordre + 1] = o
        end
    end
    if sortie > 0 then son("carte", T.i, .45, 80) end
    for _, o in ipairs(T.ordre) do -- une défausse déjà en route va au bout
        if o.part and t < o.part then ordre[#ordre + 1] = o end
    end
    T.cartes, T.ordre, T.fige = voulu, ordre, false
    T.fin = t
    for _, o in ipairs(ordre) do T.fin = max(T.fin, o.t0 + o.d, (o.tf or 0) + TOURNE) end
end

-- ------------------------------------------------------------ dessin
local tc, ts, tx, ty, tz -- la table en cours de dessin
local function surTable(i)
    local t = V.TableBJ(i)
    tc, ts, tx, ty, tz = t.c, t.s, t.x, t.y, t.z
end
local function monde(x, y, z) return Vector(tx + x * tc - y * ts, ty + x * ts + y * tc, tz + z) end
local function uv(k, u, v) return (k % 16 * 128 + 2 + u * 124) / 2048, (floor(k / 16) * 204 + 2 + v * 200) / 1024 end

-- Rectangle posé à plat, son haut tourné vers la direction h ; leve = hauteur du bord droit (carte qu'on retourne)
local function plat(S, x, y, z, h, l, ht, k, r, g, b, a, leve)
    local fx, fy = cos(h) * ht / 2, sin(h) * ht / 2
    local rx, ry = sin(h) * l / 2, -cos(h) * l / 2
    local zd = z + (leve or 0)
    local u0, v0 = uv(k, 0, 0)
    local u1, v1 = uv(k, 1, 1)
    S(monde(x + fx - rx, y + fy - ry, z), u0, v0, r, g, b, a)
    S(monde(x + fx + rx, y + fy + ry, zd), u1, v0, r, g, b, a)
    S(monde(x - fx + rx, y - fy + ry, zd), u1, v1, r, g, b, a)
    S(monde(x - fx - rx, y - fy - ry, z), u0, v1, r, g, b, a)
end

local function visible(o, t) return t >= o.t0 and (not o.part or t < o.part) end
local function cartes(T, t, S)
    for _, o in ipairs(T.ordre) do
        if visible(o, t) then
            local x, y, h, z = ou(o, t)
            local f = face(o, t)
            local c, s = math.abs(cos(f * math.pi)), sin(f * math.pi)
            plat(S, x, y, z - .02, h, LC * 1.55 * max(.3, c), HC * 1.4, OMBRE, 0, 0, 0, 120)
            plat(S, x, y, z, h, LC * max(.04, c), HC, f > .5 and o.c > 0 and o.c - 1 or DOS, LR, LV, LB, 255, LC * s)
        end
    end
end

local JETONS = V.Jetons
local function pile(S, x, y, montant, h) -- h : le haut du chiffre, vers la banque
    local z, r, dernier = Z + .03, 1.5, nil
    for _, q in ipairs(JETONS) do
        local n = min(8, floor(montant / q[1]))
        montant = montant - n * q[1]
        if n > 0 then
            local z1 = z + n * .34
            for j = 0, 7 do
                local a, b = rad(j * 45), rad(j * 45 + 45)
                local u0, v0 = uv(TRANCHE + q[2], j % 4 / 4, 0)
                local u1, v1 = uv(TRANCHE + q[2], (j % 4 + 1) / 4, n / 8)
                local f = .72 + .28 * cos(a + .39 - 1.2)
                local R, G, K = LR * f, LV * f, LB * f
                local xa, ya, xb, yb = x + r * cos(a), y + r * sin(a), x + r * cos(b), y + r * sin(b)
                S(monde(xa, ya, z1), u0, v0, R, G, K, 255)
                S(monde(xb, yb, z1), u1, v0, R, G, K, 255)
                S(monde(xb, yb, z), u1, v1, R, G, K, 255)
                S(monde(xa, ya, z), u0, v1, R, G, K, 255)
            end
            z, dernier = z1, q[2]
        end
    end
    if not dernier then return end
    for _, f in ipairs({ { 0, 1, 2, 3 }, { 0, 3, 4, 7 }, { 4, 5, 6, 7 } }) do
        for _, j in ipairs(f) do
            local a = rad(j * 45)
            local u, v = uv(DESSUS + dernier, .5 + .47 * sin(h - a), .5 - .47 * cos(h - a))
            S(monde(x + r * cos(a), y + r * sin(a), z), u, v, LR, LV, LB, 255)
        end
    end
end

-- S : jetons ; dessous : ombres des piles et rond allumé (l'un ou l'autre est nil)
local function jetons(T, S, dessous)
    local N = T.etat
    local function poser(x, y, montant, h)
        if S then pile(S, x, y, montant, h) else plat(dessous, x, y, Z + .03, 0, 6.4, 6.4, OMBRE, 0, 0, 0, 130) end
    end
    for k = 1, 5 do
        local P = N.places[k]
        if P then
            local moi = P.ply == LocalPlayer() and P.assis
            if dessous and (N.tour == k or (moi and N.phase <= J.MISES)) then -- le rond de celui qui doit jouer s'allume
                local x, y = lieuMise(k, 1, 1)
                plat(dessous, x, y, Z + .05, 0, 8.4, 8.4, ROND, 255, 205, 95, 255)
            end
            if P.mise > 0 then
                local x, y = lieuMise(k, 1, 1)
                poser(x, y, P.mise, COTES[k].dir)
            end
            for m, M in ipairs(P.mains) do
                if M.res ~= J.PERDU and M.res ~= J.SAUTE then
                    local x, y = lieuMise(k, m, #P.mains)
                    poser(x, y, M.mise, COTES[k].dir)
                    if M.res == J.GAGNE or M.res == J.BLACKJACK then
                        x, y = lieuMise(k, m, #P.mains, true)
                        poser(x, y, M.res == J.BLACKJACK and M.mise * 1.5 or M.mise, COTES[k].dir)
                    end
                end
            end
        end
    end
end

-- Garde un dessin immobile en mémoire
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

-- Appelé par le morceau du décor qui porte les tables ("jeuxtables")
function V.DessinsTables.blackjack()
    if not next(B) then return end
    local oeil, t = EyePos(), CurTime()
    for i, T in pairs(B) do
        local q = V.TableBJ(i)
        if (oeil.x - q.x) ^ 2 + (oeil.y - q.y) ^ 2 < 810000 then
            surTable(i)
            if T.jetonsVieux then
                T.jetonsVieux = nil
                T.mJetons = figer(T.mJetons, function(S) jetons(T, S) end)
                T.mOmbres = figer(T.mOmbres, function(S) jetons(T, nil, S) end)
            end
            if T.mJetons then
                render.SetMaterial(PLEINE)
                T.mJetons:Draw()
            end
            render.SetMaterial(PLANCHE)
            if T.mOmbres then T.mOmbres:Draw() end
            if t < T.fin then
                T.fige = false
                local n = 0
                for _, o in ipairs(T.ordre) do if visible(o, t) then n = n + 2 end end
                if n > 0 then
                    mesh.Begin(MATERIAL_QUADS, n)
                        cartes(T, t, direct)
                    mesh.End()
                end
            else
                if not T.fige then
                    T.fige = true
                    T.mCartes = figer(T.mCartes, function(S) cartes(T, t, S) end)
                end
                if T.mCartes then T.mCartes:Draw() end
            end
        end
    end
end

-- ------------------------------------------------------------ messages du serveur
local ouvrir
local function oublier(i)
    for _, m in ipairs({ "mJetons", "mOmbres", "mCartes" }) do
        if B[i][m] then B[i][m]:Destroy() end
    end
    B[i] = nil
end
-- Une table occupée donne des nouvelles toutes les 3 s ; sans nouvelles (on est parti loin), on l'oublie
timer.Create("SunsetCasinoBati.Blackjack", 4, 0, function()
    for i, T in pairs(B) do
        if CurTime() - T.vu > 12 then oublier(i) end
    end
end)
local function maPlace(N)
    for k = 1, 5 do
        local P = N.places[k]
        if P and P.assis and P.ply == LocalPlayer() then return k, P end
    end
end

net.Receive(NET, function()
    local i = net.ReadUInt(3)
    if i == 0 then
        if net.ReadUInt(2) == 1 then
            notification.AddLegacy("Cette table est complète.", NOTIFY_ERROR, 3)
        elseif IsValid(ecran) then
            ecran.refus = RealTime()
        end
        return
    end
    local N, cle = { phase = net.ReadUInt(3), tour = net.ReadUInt(3), main = net.ReadUInt(2), banque = {}, places = {} }, {}
    N.fin = net.ReadFloat()
    for k = 1, net.ReadUInt(4) do N.banque[k] = net.ReadUInt(6) end
    cle[1] = N.phase .. "/" .. N.tour .. "/" .. N.main .. "/" .. floor(N.fin * 10) .. "/" .. table.concat(N.banque, ".")
    for k = 1, 5 do
        if net.ReadBool() then
            local P = { ply = net.ReadEntity(), assis = net.ReadBool(), mise = net.ReadUInt(17), mains = {} }
            cle[#cle + 1] = k .. ":" .. tostring(P.ply) .. tostring(P.assis) .. P.mise
            for m = 1, net.ReadUInt(2) do
                local M = { mise = net.ReadUInt(17), res = net.ReadUInt(3), cartes = {} }
                for n = 1, net.ReadUInt(4) do M.cartes[n] = net.ReadUInt(6) end
                P.mains[m] = M
                cle[#cle + 1] = M.mise .. "/" .. M.res .. "/" .. table.concat(M.cartes, ".")
            end
            N.places[k] = P
        end
    end
    cle = table.concat(cle, "|")
    local t, T = CurTime(), B[i]
    if not T then
        T = { i = i, cartes = {}, ordre = {}, fin = 0 }
        B[i] = T
    end
    local neuf = not T.vu or t - T.vu > 8 -- on arrive : tout est déjà posé
    T.vu = t
    local k, P = maPlace(N)
    if cle ~= T.cle or neuf then
        local A = T.etat
        ranger(T, N, t, neuf)
        for j = 1, 5 do
            local X, Y = A and A.places[j], N.places[j]
            local a, b = X and X.mise or 0, Y and Y.mise or 0
            for _, M in ipairs(X and X.mains or {}) do a = a + M.mise end
            for _, M in ipairs(Y and Y.mains or {}) do b = b + M.mise end
            if b > a and not neuf then son("jetons", i, .6, math.random(96, 106)) end
        end
        T.etat, T.cle, T.jetonsVieux = N, cle, true
        if N.phase == J.FIN and P and not neuf and #P.mains > 0 then
            local mise, rendu, bj = 0, 0, false
            for _, M in ipairs(P.mains) do
                mise = mise + M.mise
                rendu = rendu + (M.res == J.BLACKJACK and floor(M.mise * 2.5) or M.res == J.GAGNE and M.mise * 2 or M.res == J.EGALITE and M.mise or 0)
                bj = bj or M.res == J.BLACKJACK
            end
            T.bilan = { RealTime(), rendu - mise, bj, rendu }
            if rendu > mise then son(bj and "gain_moyen" or "gain_petit", i, .8) elseif rendu == mise then son("piece", i, .5) end
        end
    end
    if k and not IsValid(ecran) then ouvrir(i, k) end
    if not next(N.places) and N.phase == J.LIBRE and t > T.fin and #T.ordre == 0 then -- plus personne : on oublie la table
        oublier(i)
    end
end)

-- ------------------------------------------------------------ vue de près
local BAS = Material("vgui/gradient-d")
local MOTS = { [J.PERDU] = "Perdu", [J.EGALITE] = "Égalité", [J.GAGNE] = "Gagné", [J.BLACKJACK] = "Blackjack", [J.SAUTE] = "Perdu" }

local function demander(op, m)
    if RealTime() < (ecran.prochain or 0) then return end
    ecran.prochain = RealTime() + .2
    net.Start(NET)
    net.WriteUInt(op, 3)
    net.WriteUInt(m or 0, 4)
    net.SendToServer()
end
local function changerMise(n)
    n = math.Clamp(n, 1, #V.MisesBJ)
    if n == iMise then return end
    iMise = n
    surface.PlaySound("sunseteasy_casino/bouton.wav")
end

-- Ce que je peux faire maintenant : { touche, texte, code, action }
local function choix(T, k)
    local N, P, L = T.etat, T.etat.places[k], {}
    if N.phase <= J.MISES then
        if P.mise == 0 then
            L[1] = { "-", nil, nil, function() changerMise(iMise - 1) end }
            L[2] = { "+", nil, nil, function() changerMise(iMise + 1) end }
            L[3] = { "ESPACE", "Miser", KEY_SPACE, function() demander(J.MISER, iMise) end }
        end
    elseif N.phase == J.JEU and N.tour == k and CurTime() >= T.fin - .1 then
        local M = P.mains[N.main]
        if M then
            local riche = LocalPlayer():canAfford(M.mise)
            L[1] = { "1", "Tirer", KEY_1, function() demander(J.TIRER) end }
            L[2] = { "2", "Rester", KEY_2, function() demander(J.RESTER) end }
            if #M.cartes == 2 and riche then
                L[3] = { "3", "Doubler", KEY_3, function() demander(J.DOUBLER) end }
                if #P.mains == 1 and V.PaireBJ(M.cartes) then L[4] = { "4", "Séparer", KEY_4, function() demander(J.SEPARER) end } end
            end
        end
    end
    return L
end

function ouvrir(i, place)
    local a = rad(V.PlacesBJ[place][1] * .5) -- un peu recentrée : tout le monde voit bien la banque
    local cx, cy = 60 * sin(a), -13 + 60 * cos(a)
    local p = V.OuvrirVue(V.MondeTable(i, cx, cy, 83), V.MondeTable(i, 2 * sin(a), 5, 36), 66, function(ply)
        local x, y, z = V.LocalTable(i, ply:GetPos()) -- trop près de la caméra
        return (x - cx) ^ 2 + (y - cy) ^ 2 < 620 and z > -40 and z < 90
    end)
    ecran = p

    function p:Think()
        local T = B[i]
        local k = T and T.etat and maPlace(T.etat)
        if not k or (RealTime() > self.depuis + 2 and not LocalPlayer():InVehicle()) then return self:Remove() end
        for _, c in ipairs(choix(T, k)) do
            if c[3] and self:Appui(c[3]) then c[4]() break end
        end
        if self:Appui(KEY_LEFT) then changerMise(iMise - 1) end
        if self:Appui(KEY_RIGHT) then changerMise(iMise + 1) end
    end
    function p:OnMouseWheeled(s) changerMise(iMise + s) return true end
    function p:OnMousePressed(b) if b == MOUSE_LEFT and self.survol then self.survol() end end

    function p:Paint(l, h)
        local E, T = Sunset and Sunset.Epure, B[i]
        local k = T and T.etat and maPlace(T.etat)
        if not E or not k then return end
        local N, t, moi = T.etat, CurTime(), LocalPlayer()
        local P = N.places[k]
        local vis = min(1, (RealTime() - self.depuis) / .6)
        local grand, moyen, petit = Sunset:CreateFont("Bold", 26), Sunset:CreateFont("Bold", 18), Sunset:CreateFont("Bold", 14)
        surface.SetDrawColor(6, 5, 12, 235 * vis)
        surface.SetMaterial(BAS)
        surface.DrawTexturedRect(0, floor(h * .74), l, h - floor(h * .74))

        -- totaux à côté des cartes, une fois retournées
        local function total(cle, nb)
            local L = {}
            for n = 1, nb do
                local o = T.cartes[cle .. n]
                if o and o.c > 0 and t >= (o.tf or o.t0) + TOURNE * .6 then L[#L + 1] = o.c end
            end
            if #L == 0 then return end
            local n, souple = V.TotalBJ(L)
            return souple and n < 21 and n - 10 .. " / " .. n or tostring(n), n
        end
        local function ecrire(x, y, z, txt, police, c)
            local q = V.MondeTable(i, x, y, z):ToScreen()
            if q.visible then E.Texte(txt, police, q.x, q.y, c, TEXT_ALIGN_CENTER, nil, vis) end
        end
        for j = 1, 5 do
            local Q = N.places[j]
            if Q then
                local q = COTES[j]
                for m, M in ipairs(Q.mains) do
                    local txt, n = total(j .. "_" .. m .. "_", #M.cartes)
                    if txt then
                        local x, y = lieuCarte(j, m, #Q.mains, (#M.cartes + 1) / 2, #M.cartes)
                        local c = n > 21 and E.cRouge or (N.tour == j and N.main == m) and E.cOr or E.cTexte
                        if M.res > 0 then
                            txt = M.res == J.BLACKJACK and MOTS[M.res] or n .. "  " .. MOTS[M.res]
                            c = (M.res == J.GAGNE or M.res == J.BLACKJACK) and E.cVert or M.res == J.EGALITE and E.cTexte or E.cRouge
                        elseif #M.cartes == 2 and #Q.mains == 1 and n == 21 then
                            txt, c = "Blackjack", E.cOr
                        end
                        -- au-dessus des cartes ; à côté quand on les voit de profil
                        local a, b = V.MondeTable(i, x, y, Z):ToScreen(), V.MondeTable(i, x - q.s * 3.9, y - q.c * 3.9, Z):ToScreen()
                        local dx, dy = b.x - a.x, b.y - a.y
                        local cote = math.abs(dx) > math.abs(dy) and (dx > 0 and TEXT_ALIGN_LEFT or TEXT_ALIGN_RIGHT) or TEXT_ALIGN_CENTER
                        local r = cote == TEXT_ALIGN_CENTER and 1 or .8
                        if a.visible and b.visible then E.Texte(txt, c == E.cOr and grand or moyen, a.x + dx * r, a.y + dy * r, c, cote, nil, vis) end
                    end
                end
                if j ~= k and IsValid(Q.ply) then ecrire(37.5 * q.s, -13 + 37.5 * q.c, Z + 3, Q.ply:Nick(), petit, E.cGris) end
            end
        end
        local txt, n = total("b_", #N.banque)
        if txt then
            local x = lieuBanque(1, #N.banque)
            ecrire(x + 4.2, -7.6, Z + .2, txt, moyen, n > 21 and E.cRouge or E.cTexte)
        end

        -- ce qui se passe
        local titre, c = nil, E.cTexte
        local F = T.bilan
        if N.phase == J.FIN and F and RealTime() - F[1] < V.BJ_FIN + 1 then
            if F[2] > 0 then titre, c = (F[3] and "Blackjack !  + " or "Gagné !  + ") .. V.Argent(F[4]), E.cVert -- mise comprise, comme l'argent reçu
            elseif F[2] == 0 then titre = "Égalité, mise rendue"
            elseif F[4] > 0 then titre, c = "Perdu  - " .. V.Argent(-F[2]), E.cRouge
            else titre, c = "La banque gagne", E.cRouge end
        elseif N.phase == J.LIBRE then titre = "Place ta mise"
        elseif N.phase == J.MISES then titre = (P.mise > 0 and "Distribution dans " or "Place ta mise : ") .. max(1, math.ceil(N.fin - t)) .. " s"
        elseif N.phase == J.BANQUE then titre = "La banque joue"
        elseif N.phase == J.JEU and N.tour == k then titre, c = "À toi de jouer", E.cOr
        elseif N.phase == J.JEU and N.tour > 0 and N.places[N.tour] and IsValid(N.places[N.tour].ply) then titre = "Au tour de " .. N.places[N.tour].ply:Nick()
        elseif N.phase == J.JEU and #P.mains == 0 then titre = "Tu joues à la prochaine donne" end
        if titre then E.Texte(titre, Sunset:CreateFont("Bold", 28), l / 2, floor(h * .105), c, TEXT_ALIGN_CENTER, nil, vis) end

        -- mes choix, en bas
        self.survol = nil
        local mx, my = gui.MouseX(), gui.MouseY()
        local y = floor(h * .915)
        local L = choix(T, k)
        local rouge = self.refus and RealTime() - self.refus < 2
        if N.phase <= J.MISES then
            E.Texte(rouge and "Pas assez d'argent" or "Mise " .. V.Argent(P.mise > 0 and P.mise or V.MisesBJ[iMise]), grand, l / 2, y - E.U(44), rouge and E.cRouge or E.cOr, TEXT_ALIGN_CENTER, nil, vis)
        elseif N.phase == J.JEU and N.tour == k and #L > 0 then
            local f = math.Clamp((N.fin - t) / V.BJ_TOUR, 0, 1)
            E.Barre(l / 2 - E.U(130), y - E.U(36), E.U(260), max(3, E.U(4)), f, f < .3 and E.cRouge or E.cOr, vis)
        end
        local large, ecart = -E.U(30), E.U(30)
        for _, q in ipairs(L) do
            q.l = E.LargeurTouche(q[1], 17) + (q[2] and E.U(9) + E.Largeur(q[2], Sunset:CreateFont("Bold", 20)) or 0)
            large = large + q.l + ecart
        end
        local x = l / 2 - large / 2
        for _, q in ipairs(L) do
            local dessus = mx > x - ecart / 2 and mx < x + q.l + ecart / 2 and my > y - E.U(24) and my < y + E.U(24)
            if dessus then self.survol = q[4] end
            local lt = E.Touche(x, y, q[1], 17, vis)
            if q[2] then E.Texte(q[2], Sunset:CreateFont("Bold", 20), x + lt + E.U(9), y, dessus and E.cOr or E.cTexte, nil, nil, vis) end
            x = x + q.l + ecart
        end
        self:SetCursor(self.survol and "hand" or "arrow")
        local bas = { { "MOLETTE", "Changer la mise" }, { "E", "Se lever" } }
        if N.phase > J.MISES or P.mise > 0 then table.remove(bas, 1) end
        large = -E.U(20)
        for _, q in ipairs(bas) do large = large + E.LargeurTouche(q[1], 12) + E.U(6) + E.Largeur(q[2], petit) + E.U(20) end
        x = l / 2 - large / 2
        for _, q in ipairs(bas) do
            x = x + E.Touche(x, floor(h * .965), q[1], 12, vis) + E.U(6)
            x = x + E.Texte(q[2], petit, x, floor(h * .965), E.cGris, nil, nil, vis) + E.U(20)
        end
    end
end

function V.Invites.blackjack(moi)
    local i, k = V.TableVisee(moi, function(i, k) return B[i] and B[i].etat and B[i].etat.places[k] ~= nil end)
    if not i then return end
    if not k then return "Table complète", true end
    return "Jouer au blackjack"
end

