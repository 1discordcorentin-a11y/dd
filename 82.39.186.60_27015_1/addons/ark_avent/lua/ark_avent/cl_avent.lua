-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/cl_avent.lua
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

--  Calendrier de l'Avent, client : état reçu du serveur, matériaux, polices,
--  notification de connexion. L'écran est dans cl_ecran.lua, les deux vues dans
--  cl_portes.lua (classique) et cl_sapin.lua (VIP), l'ouverture dans cl_tirage.lua.

local A = ARK_AVENT

local NET_ETAT, NET_DEMANDER, NET_OUVRIR, NET_RESULTAT = "ARK_Avent_Etat", "ARK_Avent_Demander", "ARK_Avent_Ouvrir", "ARK_Avent_Resultat"

-- Horloge des animations : le temps du jeu (et pas l'horloge murale), pour que
-- tout reste fluide même quand le moteur tourne à cadence fixe (prise vidéo).
function A.T() return UnPredictedCurTime() end

-- ── Matériaux (chargés une fois) ─────────────────────────────────
local mats = {}
function A.M(nom)
    local m = mats[nom]
    if m then return m end
    m = Material(A.MAT .. nom .. ".png", "smooth mips")
    -- image absente (article Workshop en retard, nom erroné) : jamais le damier « error » à l'écran
    if m:IsError() and nom ~= "ico_cadeau" then m = A.M("ico_cadeau") end
    mats[nom] = m
    return m
end

-- ── Polices ──────────────────────────────────────────────────────
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
A.S = S
local function Polices()
    surface.CreateFont("ArkAvent_Num",    { font = "Cinzel", size = S(66), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_NumM",   { font = "Cinzel", size = S(44), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_NumP",   { font = "Cinzel", size = S(30), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_NumG",   { font = "Cinzel", size = S(150), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_Titre",  { font = "Chinese Rocks Rg", size = S(74), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_TitreM", { font = "Chinese Rocks Rg", size = S(44), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_Onglet", { font = "Chinese Rocks Rg", size = S(26), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_Carte",  { font = "Chinese Rocks Rg", size = S(27), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_Chiffre",{ font = "Chakra Petch", size = S(44), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_ChiffreP",{ font = "Chakra Petch", size = S(24), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkAvent_Minuteur",{ font = "Chakra Petch", size = S(36), weight = 700, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Avent_Polices", Polices)

-- ── État reçu ────────────────────────────────────────────────────
-- A.Etat = { jp, auj, sec, vip, vipActif, lancement, recu,
--            cal = { [c] = { rattrapages, ouvertes = { [j] = { lot, info } }, nbOuvertes, apercus = { [j] = { poids, lots } } } } }

local function LireLot()
    return {
        nom = net.ReadString(), note = net.ReadString(),
        type = A.TYPES[net.ReadUInt(4)] or "objet", rang = A.RANGS[net.ReadUInt(3)] or "commun",
        icone = net.ReadString(), possede = net.ReadBool(),
    }
end

--- Une case : ses trois cadeaux, ou quatre avec le repêché (seconde chance sur un cadeau manqué, tirage seulement).
function A.LireCase()
    local j = net.ReadUInt(5)
    local n = net.ReadUInt(3)
    local poids, lots = {}, {}
    for i = 1, n do poids[i] = net.ReadUInt(7) end
    for i = 1, n do lots[i] = LireLot() end
    -- offerts à tous ceux qui ouvrent la case, en plus du tirage (case 24, 24/12/2026)
    local plus = {}
    for i = 1, net.ReadUInt(2) do plus[i] = LireLot() end
    -- cases 24 et 25 (24/12/2026) : plus de tirage, les trois cadeaux sont pour le joueur
    local tout = net.ReadBool()
    return j, { poids = poids, lots = lots, plus = plus, tout = tout }
end

net.Receive(NET_ETAT, function()
    local e = { recu = RealTime(), cal = {} }
    e.jp = net.ReadUInt(32)
    e.auj = net.ReadUInt(7)
    e.sec = net.ReadUInt(24)
    e.afk = net.ReadBool()
    e.vip = net.ReadUInt(2)
    e.vipActif = net.ReadBool()
    e.lancement = net.ReadUInt(5)
    local ouvrir, toast = net.ReadBool(), net.ReadBool()
    local cal = { ouvertes = {}, apercus = {}, nbOuvertes = 0 }
    cal.rattrapages = net.ReadUInt(3)
    for _ = 1, net.ReadUInt(5) do
        local j = net.ReadUInt(5)
        local lot = net.ReadUInt(3)
        cal.ouvertes[j] = { lot = lot, info = LireLot() }
        if j <= A.DERNIER then cal.nbOuvertes = cal.nbOuvertes + 1 end
    end
    for _ = 1, net.ReadUInt(5) do
        local j, def = A.LireCase()
        cal.apercus[j] = def
    end
    e.cal[A.CLASSIQUE] = cal
    A.Etat = e
    if ouvrir then A.OuvrirEcran() end
    if IsValid(A.Ecran) then A.Ecran:Rafraichir() end
    if toast and not IsValid(A.Ecran) then A.Toast() end
end)

--- Secondes jouées aujourd'hui, à la seconde près entre deux envois du serveur.
function A.Secondes()
    local e = A.Etat
    if not e then return 0 end
    if e.afk then return e.sec end   -- AFK : le serveur ne compte pas, le compte à rebours s'arrête
    return e.sec + math.max(0, RealTime() - e.recu)
end

-- Temps de jeu renvoyé par le serveur chaque minute : le compte à rebours ne dérive jamais.
net.Receive("ARK_Avent_Temps", function()
    local sec, afk = net.ReadUInt(24), net.ReadBool()
    local e = A.Etat
    if not e then return end
    e.sec, e.afk, e.recu = sec, afk, RealTime()
end)

local ouvertesTmp = {}
--- Règle partagée appliquée à l'état reçu (affichage seulement : le serveur refait tout).
function A.OuvrableClient(_, j)
    local e = A.Etat
    if not e then return false, "…" end
    local cal = e.cal[A.CLASSIQUE]
    for k in pairs(ouvertesTmp) do ouvertesTmp[k] = nil end
    for k in pairs(cal.ouvertes) do ouvertesTmp[k] = true end
    return A.Ouvrable({ auj = e.auj, sec = A.Secondes(), ouvertes = ouvertesTmp, nbOuvertes = cal.nbOuvertes,
                        rattrapages = cal.rattrapages, vip = e.vipActif }, j)
end

function A.MinutesRestantes(raison)
    local seuil = raison == "temps_rattrapage" and A.SEUIL_RATTRAPAGE or A.SEUIL_JOUR
    return math.max(1, math.ceil((seuil - A.Secondes()) / 60))
end

function A.Demander()
    net.Start(NET_DEMANDER) net.SendToServer()
end

--- `choix` : 1 à 3 pour un VIP qui choisit son cadeau, 0 sinon (tirage par le serveur).
function A.EnvoyerOuverture(j, choix)
    net.Start(NET_OUVRIR)
    net.WriteUInt(j, 5) net.WriteUInt(choix or 0, 2)
    net.SendToServer()
end

net.Receive(NET_RESULTAT, function()
    local j = net.ReadUInt(5)
    if net.ReadBool() then
        local lotIdx = net.ReadUInt(3)
        local choisi = net.ReadBool()
        local _, def = A.LireCase()
        if A.SurResultat then A.SurResultat(j, lotIdx, def, choisi) end
    else
        local msg = net.ReadString()
        if A.SurRefus then A.SurRefus(j, msg) end
    end
end)

concommand.Add("ark_avent", function() A.Demander() end, nil, "Ouvre le calendrier de l'Avent")

-- Pas de touche dédiée : le sapin (E) et !calendrier suffisent (Slayn, 01/12 : « sur un sapin et avec !calendrier
-- c'est bon »).

local JOURS_SEM = { "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche" }
local JOURS_COURT = { "lun.", "mar.", "mer.", "jeu.", "ven.", "sam.", "dim." }
--- Jour de la semaine d'une case de décembre 2026 (le 1er est un mardi).
function A.JourSemaine(j, court)
    -- 1 → mardi (index 2), 6 → dimanche (7), 7 → lundi (1)
    return (court and JOURS_COURT or JOURS_SEM)[(j % 7) + 1]
end

-- ── Notification de connexion (dessinée dans le HUD, sans panneau) ─────
local toast
local scT = Color(0, 0, 0)
local function CT(r, g, b, a) scT.r, scT.g, scT.b, scT.a = r, g, b, a return scT end

function A.Toast()
    local e = A.Etat
    if not e or e.auj < 1 or e.auj > A.FERMETURE then return end
    local ok, raison = A.OuvrableClient(A.CLASSIQUE, math.min(e.auj, A.DERNIER))
    local texte
    if ok then
        texte = e.auj <= A.DERNIER and string.format("La case du %d décembre t'attend%s", e.auj, e.vipActif and " · VIP : sans attente" or "")
            or "Une case t'attend"
    elseif raison == "temps" then
        texte = string.format("Ta case du jour s'ouvre dans %d min de jeu", A.MinutesRestantes(raison))
    else
        return
    end
    toast = { texte = texte, debut = RealTime() }
    surface.PlaySound(A.SONS.carillon)
end

hook.Add("HUDPaint", "ARK_Avent_Toast", function()
    if not toast then return end
    local t = RealTime() - toast.debut
    if t > 8 then toast = nil return end
    if IsValid(A.Ecran) then return end
    local UI = ARK_UI
    if not UI then return end
    local k = math.min(1, t / 0.4) * math.min(1, (8 - t) / 0.5)
    local w, h = S(640), S(74)
    local x, y = ScrW() / 2 - w / 2, S(110) - (1 - k) * S(30)
    UI.Blur(x, y, w, h, nil, h / 2, h / 2, h / 2, h / 2)
    UI.Draw(h / 2, x, y, w, h, CT(10, 20, 34, 190 * k))
    UI.Out(h / 2, x, y, w, h, CT(159, 220, 255, 90 * k), 1)
    surface.SetDrawColor(255, 255, 255, 255 * k)
    surface.SetMaterial(A.M("coffre_rouge_ferme"))
    surface.DrawTexturedRect(x + S(10), y - S(8), S(92), S(92))
    draw.SimpleText("Calendrier de l'Avent", "ArkAvent_Onglet", x + S(112), y + S(12), CT(238, 246, 255, 255 * k))
    draw.SimpleText(toast.texte, UI.F("Small"), x + S(112), y + S(42), CT(185, 205, 226, 255 * k))
    local cap = "!calendrier"
    surface.SetFont(UI.F("Tiny"))
    local cw = surface.GetTextSize(cap) + S(16)
    UI.Draw(S(6), x + w - cw - S(22), y + h / 2 - S(13), cw, S(26), CT(255, 255, 255, 22 * k))
    draw.SimpleText(cap, UI.F("Tiny"), x + w - cw / 2 - S(22), y + h / 2, CT(238, 246, 255, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

