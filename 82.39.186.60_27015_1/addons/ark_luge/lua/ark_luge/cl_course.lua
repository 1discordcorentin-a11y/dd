-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_course.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- CE QUE L'ÉCRAN SAIT DE LA COURSE. Tout arrive du serveur ; ici on range, on allume et on éteint les affichages.

if SERVER then return end

local L = ARK_LUGE
local PH, N = L.PHASE, L.NET

L.Etat = L.Etat or { phase = 0, inscrits = {} }      -- la course au comptoir
-- Une clé = la course (0 au comptoir, 1 à 7 pour les autres) et le numéro du coureur. Au comptoir, c'est son numéro.
L.Piste = L.Piste or {}                              -- [clé] = coureur en piste
L.Rangs = L.Rangs or {}                              -- les places de la course qu'on regarde, dans l'ordre
L.RangDe = L.RangDe or {}                            -- [numéro] = place
L.EntDe = L.EntDe or {}                              -- [clé] = joueur, gardé même descendu de sa luge : le classement le nomme encore
L.Suivi = L.Suivi or nil                             -- clé du coureur suivi par le spectateur
L.Courses = L.Courses or {}                          -- [course] = { T, go, kart, rangs, rangDe }

local function LireCle() return net.ReadUInt(3) * 64 + net.ReadUInt(6) end

--- Le coureur que tient ce joueur, s'il est en piste.
function L.Moi()
    local lp = LocalPlayer()
    return IsValid(lp) and L.Coureurs[lp] or nil
end
--- Le coureur que montre l'écran : soi-même, ou celui qu'on regarde.
function L.Vu()
    local moi = L.Moi()
    if moi then return moi, true end
    return L.Suivi and L.Piste[L.Suivi] or nil, false
end

-- ── Allumer, éteindre ───────────────────────────────────────────────────────

local allume = false
--- La course que montre l'écran donne ses places et sa piste ; sans elle, celle du comptoir.
local function Montrer()
    local vu = L.Vu()
    local q = L.Courses[vu and vu.salle or 0]
    L.Rangs, L.RangDe = q and q.rangs or {}, q and q.rangDe or {}
    q = q or select(2, next(L.Courses))
    if q then L.Go, L.TracePiste = q.go, q.T end
end

--- Les affichages n'existent que s'il y a des coureurs, la caméra et le HUD que si l'on court ou regarde.
function L.Veiller()
    local il = next(L.Piste) ~= nil
    if il ~= allume then
        allume = il
        if L.AllumerLuges then L.AllumerLuges(il) end
        if L.AllumerDecor then L.AllumerDecor(il) end
    end
    Montrer()
    local vu = L.Vu()
    if L.AllumerCamera then L.AllumerCamera(vu ~= nil) end
    if L.AllumerHud then L.AllumerHud(vu ~= nil) end
    if L.AllumerKart then L.AllumerKart(vu and vu.kart and vu.salle or nil) end
    L.VeillerConduite()
end

--- Un joueur jamais vu par cet écran n'existe pas encore ici : on réessaie tant qu'il manque quelqu'un.
local function Rattacher()
    local manque = false
    for _, c in pairs(L.Piste) do
        if not IsValid(c.ply) then
            local p = Entity(c.ent)
            if IsValid(p) and p:IsPlayer() then
                c.ply = p
                L.Coureurs[p] = c
                if p == LocalPlayer() then L.Veiller() end
            else
                manque = true
            end
        end
    end
    if not manque then timer.Remove("ARK_Luge_Rattacher") end
end

local function Sortir(n)
    local c = L.Piste[n]
    if not c then return end
    L.Piste[n] = nil
    if c.ply then L.Coureurs[c.ply] = nil end
    if L.OublierLuge then L.OublierLuge(c) end
end

--- Une course se vide : la sienne seulement.
local function Vider(salle)
    for cle, c in pairs(L.Piste) do if c.salle == salle then Sortir(cle) end end
    for cle in pairs(L.EntDe) do if math.floor(cle / 64) == salle then L.EntDe[cle] = nil end end
    L.Courses[salle] = nil
    if next(L.Piste) == nil then timer.Remove("ARK_Luge_Rattacher") end
end

-- ── Recevoir ────────────────────────────────────────────────────────────────

net.Receive(N.etat, function()
    local salle = net.ReadUInt(3)
    local e = { phase = net.ReadUInt(3), inscrits = {}, parts = {}, pot = 0, mise = 0, places = 0, heure = 0, v = 0, nom = "" }
    if e.phase > 0 then
        e.v, e.nom, e.kart, e.mise, e.places = net.ReadUInt(16), net.ReadString(), net.ReadBool(), net.ReadUInt(16), net.ReadUInt(6)
        e.heure, e.pot = net.ReadFloat(), net.ReadUInt(20)
        for i = 1, 3 do e.parts[i] = net.ReadUInt(7) end
        for i = 1, net.ReadUInt(6) do e.inscrits[i] = { n = net.ReadUInt(6), ent = net.ReadUInt(8) } end
    end
    if e.phase < PH.DEPART and L.Courses[salle] then
        Vider(salle)
        if L.Suivi and math.floor(L.Suivi / 64) == salle then L.Suivi = nil end
        L.Veiller()
    end
    if e.phase ~= PH.PODIUM and L.Podium and L.Podium.salle == salle then L.Podium = nil end
    if salle > 0 then return end                         -- les autres courses n'ont pas de panneau ici
    local avant = L.Etat
    L.Etat = e
    if L.PanneauChange then L.PanneauChange(avant, e) end
end)

net.Receive(N.depart, function()
    local salle, kart = net.ReadUInt(3), net.ReadBool()
    Vider(salle)
    if L.Podium and L.Podium.salle == salle then L.Podium = nil end
    local T, go = L.TraceDe(net.ReadString()), net.ReadFloat()
    if not T then return end
    L.Courses[salle] = { T = T, go = go, kart = kart, rangs = {}, rangDe = {} }
    for _ = 1, net.ReadUInt(6) do
        local n, ent, yaw, fini = net.ReadUInt(6), net.ReadUInt(8), net.ReadFloat(), net.ReadBool()
        local cle = salle * 64 + n
        L.EntDe[cle] = ent
        L.Piste[cle] = { n = n, cle = cle, salle = salle, ent = ent, T = T, go = go, st = L.EtatNeuf(yaw), anneau = {},
            fini = fini or nil, yaw = yaw, kart = kart or nil }
    end
    timer.Create("ARK_Luge_Rattacher", 0.5, 0, Rattacher)
    Rattacher()
    L.Veiller()
end)

net.Receive(N.sort, function()
    Sortir(LireCle())
    L.Veiller()
end)

net.Receive(N.classement, function()
    local salle, l, de = net.ReadUInt(3), {}, {}
    for i = 1, net.ReadUInt(6) do
        local r = { n = net.ReadUInt(6), av = net.ReadUInt(8) / 255, re = net.ReadUInt(10) / 10, po = net.ReadUInt(5), fini = net.ReadBool() }
        l[i], de[r.n] = r, i
        r.cle = salle * 64 + r.n
        local c = L.Piste[r.cle]
        if c and r.fini and not c.fini then c.fini = true end
    end
    local q = L.Courses[salle]
    if not q then return end
    q.rangs, q.rangDe = l, de
    local vu = L.Vu()
    if (vu and vu.salle or 0) ~= salle then return end
    if vu and L.RangDe[vu.n] and de[vu.n] and de[vu.n] ~= L.RangDe[vu.n] then
        L.PlaceChange = { de[vu.n] < L.RangDe[vu.n] and 1 or -1, RealTime() }
    end
    L.Rangs, L.RangDe = l, de
end)

net.Receive(N.arrivee, function()
    local p = { fin = net.ReadFloat(), pot = net.ReadUInt(20), salle = net.ReadUInt(3), l = {}, ouvert = RealTime() }
    for i = 1, net.ReadUInt(6) do
        p.l[i] = { n = net.ReadUInt(6), ent = net.ReadUInt(8), place = net.ReadUInt(6), temps = net.ReadFloat(), gain = net.ReadUInt(20) }
        p.l[i].nom = L.NomDe(p.l[i].ent)
        p.l[i].moi = p.l[i].ent == LocalPlayer():EntIndex()
    end
    L.Podium = p
    if L.AllumerPodium then L.AllumerPodium(p) end
end)

net.Receive(N.suivi, function()
    L.Suivi = net.ReadBool() and LireCle() or nil
    L.Veiller()
    if L.SuiviChange then L.SuiviChange() end
end)

net.Receive(N.ouvrir, function()
    local mj, actif, grille, pres, staff = net.ReadBool(), net.ReadBool(), net.ReadUInt(5), net.ReadBool(), net.ReadBool()
    if L.OuvrirPanneau then L.OuvrirPanneau(mj, actif, grille, pres, staff) end
end)

-- ── Demander ────────────────────────────────────────────────────────────────

function L.Demander(quoi, f)
    net.Start(N.demande)
        net.WriteUInt(quoi, 3)
        if f then f() end
    net.SendToServer()
end
function L.DemanderMJ(quoi, f)
    net.Start(N.mj)
        net.WriteUInt(quoi, 3)
        if f then f() end
    net.SendToServer()
end

