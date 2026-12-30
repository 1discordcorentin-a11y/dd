-- oink.industries
-- lua source: addons/ark_convoi/lua/ark_convoi/cl_convoi_traceur.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE TRACEUR DE CONVOI, côté client : ce que voit celui qui trace.
--
--  · la partie en cours, LISSÉE telle que le convoi la suivra, posée sur le
--    sol, en cyan ; un tronçon trop raide pour un chariot en orange ;
--  · les autres parties déjà sauvées du même convoi, en fond : le tronc en
--    blanc, la branche de Konoha en rouge, celle de Kiri en bleu, avec
--    l'embranchement et les deux bastions marqués d'un pilier ;
--  · les points posés, les points de contrôle en or ;
--  · où tomberait le prochain point (au viseur) ;
--  · un panneau : convoi, partie, longueur, contrôles, enregistrement en
--    cours, et les touches.
--
-- La partie en cours arrive DÉJÀ LISSÉE par le serveur (deux fois par seconde
-- pendant qu'on marche) : ce qui est dessiné est exactement le chemin du convoi.
--
-- Tout se calcule à la RÉCEPTION (vecteurs, couleurs, textes) : le dessin ne
-- fait que lire, sans rien allouer.

local C = ARK_CONVOI
local RNDX = include("rndx.lua")

local CLASSE_TRACEUR = "ark_convoi_traceur"
local PORTEE2 = 4500 * 4500     -- on ne dessine que la route proche
local ETIQ2 = 2500 * 2500

local LASER = Material("trails/laser")
local GLOW = Material("sprites/light_glow02_add")

local COL_LIGNE  = Color(80, 200, 255, 230)
local COL_PENTE  = Color(255, 160, 60, 240)
local COL_ECART  = Color(255, 70, 70, 240)
local COL_POINT  = Color(200, 235, 255, 255)
local COL_CP     = Color(232, 168, 72, 255)
local COL_DEPART = Color(90, 230, 130, 255)
local COL_ARRIVE = Color(255, 90, 90, 255)
local COL_SUIVI  = Color(255, 255, 255, 160)
local COL_ENREG  = Color(255, 70, 70)
local COL_VERRE  = Color(17, 25, 30, 200)
local COL_LIGNE_UI = Color(232, 238, 246, 30)
local COL_TEXTE  = Color(232, 238, 246)
local COL_DOUX   = Color(168, 182, 194)
local COL_OR     = Color(232, 168, 72)
-- les parties sauvées, en fond
local COL_FOND = { tronc = Color(235, 235, 235, 120), konoha = Color(231, 76, 60, 150), kiri = Color(52, 152, 219, 150) }
local COL_FOURCHE = Color(255, 220, 120, 255)

surface.CreateFont("ArkConvoi.Etiquette", { font = "Chinese Rocks Rg", size = 64, weight = 500, extended = true, antialias = true })

local T = {
    nom = "", partie = "tronc", enreg = false, modifie = false, pas = 0, points = {}, fin = nil, sauvees = {},
    V = {}, couleurs = {}, P = {}, couleursP = {}, tailles = {}, piliers = {},
    longueur = 0, ncp = 0, nAlertes = 0, txt = {},
}
C.Trace = T
C.RoutesConnues = C.RoutesConnues or {}
local FOND = { V = {}, piliers = {} }   -- [partie] = { vecteurs }, piliers des parties sauvées
local BASTIONS = {}                     -- les deux bastions, balisés pendant le tracé d'une branche

local function Tient()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == CLASSE_TRACEUR
end

-- ── Réception : tout se prépare ici ─────────────────────────────────────────
local function Pilier(p, haut, col, txt)
    return { bas = Vector(p.x, p.y, p.z + 8), haut = Vector(p.x, p.y, p.z + haut), col = col, txt = txt }
end

local function Preparer()
    local pts = T.points
    local ech, longueur = C.Echantillonner(pts)
    local alertes = C.Alertes(pts)
    T.longueur = longueur
    T.V, T.couleurs = {}, {}
    for k, e in ipairs(ech) do
        T.V[k] = Vector(e.x, e.y, e.z + 6)
        local a = alertes[e.i]
        T.couleurs[k] = (a == "pente" and COL_PENTE) or COL_LIGNE
    end
    local branche = T.partie ~= "tronc"
    local village = C.PARTIE_VILLAGE[T.partie]
    -- aucune branche encore sauvée : celle-ci prendra le nom du bastion où l'on arrive
    local libre = branche and not (T.sauvees.konoha or T.sauvees.kiri)
    -- le bastion près duquel la branche s'arrête en ce moment : on le dit sur
    -- le pilier, pour savoir AVANT de sauver quelle branche ce sera
    local arrivee
    if branche and #pts >= 2 then
        local v, d = C.BastionLePlusProche(pts[#pts])
        if v and d <= C.BASTION_LOIN then arrivee = v end
    end
    T.P, T.couleursP, T.tailles, T.piliers = {}, {}, {}, {}
    local ncp, n = 0, #pts
    for i, p in ipairs(pts) do
        T.P[i] = Vector(p.x, p.y, p.z + 8)
        if i == 1 then
            T.couleursP[i], T.tailles[i] = branche and COL_FOURCHE or COL_DEPART, 48
            T.piliers[#T.piliers + 1] = Pilier(p, 220, T.couleursP[i], branche and "EMBRANCHEMENT" or "DÉPART")
        elseif i == n then
            T.couleursP[i], T.tailles[i] = COL_ARRIVE, 48
            local txt = "EMBRANCHEMENT"
            if branche then
                txt = arrivee and ("ARRIVÉE : BASTION " .. string.upper(arrivee))
                    or (libre and "FIN DE LA BRANCHE" or ("VERS LE BASTION " .. string.upper(village)))
            end
            T.piliers[#T.piliers + 1] = Pilier(p, 220, COL_ARRIVE, txt)
        elseif p.cp then
            ncp = ncp + 1
            T.couleursP[i], T.tailles[i] = COL_CP, 40
            T.piliers[#T.piliers + 1] = Pilier(p, 180, COL_CP, "CONTRÔLE " .. ncp)
        else
            T.couleursP[i], T.tailles[i] = COL_POINT, 18
        end
    end
    T.ncp = ncp
    local na = 0
    for _ in pairs(alertes) do na = na + 1 end
    T.nAlertes = na
    -- l'étape, et ce qu'il faut faire maintenant
    local etape, quoi
    local vers = libre and "un bastion, Konoha ou Kiri (la branche prendra son nom)" or ("le bastion de " .. tostring(village))
    if not branche then
        etape = "ÉTAPE 1 SUR 3 : LE TRONC COMMUN"
        if T.enreg then quoi = "Marchez jusqu'à l'embranchement, puis clic gauche pour arrêter."
        elseif #pts <= 1 then quoi = "Au départ du convoi : clic gauche, puis marchez jusqu'à l'embranchement."
        elseif T.modifie then quoi = "Arrivé à l'embranchement ? Clic droit, puis SAUVER ET CONTINUER."
        else quoi = "Tronc sauvé : clic droit pour passer aux branches." end
    else
        etape = (T.sauvees.konoha or T.sauvees.kiri) and not (T.sauvees.konoha and T.sauvees.kiri)
            and "ÉTAPE 3 SUR 3 : LA DERNIÈRE BRANCHE" or "ÉTAPE 2 SUR 3 : UNE BRANCHE"
        if T.enreg then quoi = "Marchez jusqu'à " .. vers .. ", puis clic gauche."
        elseif #pts <= 1 then quoi = "Allez au pilier doré (embranchement), clic gauche, marchez jusqu'à " .. vers .. "."
        elseif T.modifie and arrivee then
            quoi = "Bastion de " .. arrivee .. " atteint : clic droit, puis SAUVER ET CONTINUER."
        elseif T.modifie then quoi = "Arrivé au bastion ? Clic droit, puis SAUVER ET CONTINUER."
        else quoi = "Branche sauvée." end
    end
    T.txt = {
        nom = (T.nom ~= "" and string.upper(T.nom) or "NOUVEAU CONVOI") .. "  ·  "
            .. (arrivee and ("BRANCHE DE " .. string.upper(arrivee)) or (libre and "BRANCHE" or string.upper(C.PARTIE_NOM[T.partie]))),
        etape = etape,
        stats = ("%d m  ·  %d contrôle%s%s"):format(C.Metres(longueur), ncp, ncp > 1 and "s" or "",
            T.modifie and "  ·  non sauvé" or ""),
        enreg = T.enreg and "● ENREGISTREMENT : marchez, le convoi suivra vos pas"
            or ((#pts <= 1) and "Clic gauche pour enregistrer, puis marchez"
            or "Clic gauche pour reprendre depuis la fin du tracé"),
        alertes = na > 0 and ("%d passage%s très raide%s pour un chariot (en orange)"):format(na, na > 1 and "s" or "", na > 1 and "s" or "") or nil,
        aide = quoi,
    }
    -- les deux bastions, balisés de loin pendant le tracé d'une branche
    BASTIONS = {}
    local b = branche and C.Bastions()
    for v, q in pairs(b or {}) do
        local col = v == "Konoha" and COL_FOND.konoha or COL_FOND.kiri
        BASTIONS[#BASTIONS + 1] = { bas = Vector(q.x, q.y, q.z), haut = Vector(q.x, q.y, q.z + 6000), col = col,
            etiq = Vector(q.x, q.y, q.z + 260), txt = "BASTION " .. string.upper(v) }
    end
end

local function PreparerFond(parties)
    FOND.V, FOND.piliers = {}, {}
    for _, cle in ipairs(C.PARTIES) do
        local pts = parties and parties[cle]
        if istable(pts) and #pts >= 2 then
            local ech = C.Echantillonner(pts)
            local V = {}
            for k, e in ipairs(ech) do V[k] = Vector(e.x, e.y, e.z + 4) end
            FOND.V[cle] = V
            local fin = pts[#pts]
            if cle == "tronc" then
                FOND.piliers[#FOND.piliers + 1] = Pilier(pts[1], 260, COL_DEPART, "DÉPART DU CONVOI")
                FOND.piliers[#FOND.piliers + 1] = Pilier(fin, 300, COL_FOURCHE, "EMBRANCHEMENT")
            else
                FOND.piliers[#FOND.piliers + 1] = Pilier(fin, 300, COL_FOND[cle], "BASTION " .. string.upper(C.PARTIE_VILLAGE[cle]))
            end
            for _, p in ipairs(pts) do
                if p.cp then FOND.piliers[#FOND.piliers + 1] = Pilier(p, 160, COL_CP, "CONTRÔLE") end
            end
        end
    end
end

local function RecevoirBrouillon(t)
    if not istable(t) then return end
    T.nom = tostring(t.nom or "")
    T.partie = C.PARTIE_ID[t.partie] and t.partie or "tronc"
    T.enreg, T.modifie = t.enreg == true, t.modifie == true
    T.sauvees = istable(t.sauvees) and t.sauvees or {}
    T.pas = tonumber(t.pas) or 0
    local pts = {}
    for i, p in ipairs(istable(t.points) and t.points or {}) do
        pts[i] = { x = tonumber(p.x) or 0, y = tonumber(p.y) or 0, z = tonumber(p.z) or 0, cp = p.cp == true or nil }
    end
    T.points = pts
    T.fin = istable(t.fin) and Vector(tonumber(t.fin.x) or 0, tonumber(t.fin.y) or 0, (tonumber(t.fin.z) or 0) + 8) or nil
    Preparer()
    if C.MenuRafraichir then C.MenuRafraichir() end
end

net.Receive(C.NET_ROUTES, function()
    local l = {}
    for i = 1, net.ReadUInt(8) do
        local r = { nom = net.ReadString(), parties = {} }
        for _, cle in ipairs(C.PARTIES) do
            if net.ReadBool() then
                r.parties[cle] = { points = net.ReadUInt(11), metres = net.ReadUInt(16), cp = net.ReadUInt(8), par = net.ReadString() }
            end
        end
        l[i] = r
    end
    C.RoutesConnues = l
    if C.MenuRafraichir then C.MenuRafraichir() end
end)

if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive(C.NET_BROUILLON, RecevoirBrouillon)
    ARK_BIGNET.Receive(C.NET_CONTEXTE, function(t)
        PreparerFond(istable(t) and t.parties or nil)
    end)
end

-- ── Le dessin dans le monde ─────────────────────────────────────────────────
local ANG_ETIQ = Angle(0, 0, 90)
local capEtiq, capPour = 0, 0

local function Piliers(liste, oeil)
    render.SetMaterial(LASER)
    for _, pl in ipairs(liste) do
        if pl.bas:DistToSqr(oeil) < PORTEE2 * 4 then render.DrawBeam(pl.bas, pl.haut, 14, 0, 1, pl.col) end
    end
    for _, pl in ipairs(liste) do
        if pl.haut:DistToSqr(oeil) < ETIQ2 then
            cam.Start3D2D(pl.haut, ANG_ETIQ, 0.12)
                draw.SimpleText(pl.txt, "ArkConvoi.Etiquette", 0, -30, pl.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Convoi_Traceur", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or not Tient() then return end
    local oeil = EyePos()
    local now = RealTime()
    if now >= capPour then capPour, capEtiq = now + 0.1, EyeAngles().y - 90 end
    ANG_ETIQ.y = capEtiq

    -- les autres parties du convoi, en fond (pas celle qu'on retrace)
    render.SetMaterial(LASER)
    for cle, V in pairs(FOND.V) do
        if cle ~= T.partie then
            local col = COL_FOND[cle]
            for k = 1, #V - 1 do
                if V[k]:DistToSqr(oeil) < PORTEE2 then render.DrawBeam(V[k], V[k + 1], 5, 0, 1, col) end
            end
        end
    end
    if #FOND.piliers > 0 then Piliers(FOND.piliers, oeil) end

    -- la partie en cours, lissée
    local V, cols = T.V, T.couleurs
    if #V > 1 then
        render.SetMaterial(LASER)
        for k = 1, #V - 1 do
            if V[k]:DistToSqr(oeil) < PORTEE2 then
                render.DrawBeam(V[k], V[k + 1], 7, 0, 1, cols[k])
            end
        end
    end

    -- les points posés
    render.SetMaterial(GLOW)
    for i, p in ipairs(T.P) do
        if p:DistToSqr(oeil) < PORTEE2 then
            local s = T.tailles[i]
            render.DrawSprite(p, s, s, T.couleursP[i])
        end
    end

    if #T.piliers > 0 then Piliers(T.piliers, oeil) end

    -- les bastions : une colonne de lumière visible de loin
    if #BASTIONS > 0 then
        render.SetMaterial(LASER)
        for _, bs in ipairs(BASTIONS) do render.DrawBeam(bs.bas, bs.haut, 60, 0, 1, bs.col) end
        for _, bs in ipairs(BASTIONS) do
            if bs.etiq:DistToSqr(oeil) < ETIQ2 then
                cam.Start3D2D(bs.etiq, ANG_ETIQ, 0.2)
                    draw.SimpleText(bs.txt, "ArkConvoi.Etiquette", 0, -30, bs.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                cam.End3D2D()
            end
        end
    end

    -- pendant l'enregistrement : le lien entre le chemin et vos pieds ;
    -- à l'arrêt : où reprendre
    local der = T.P[#T.P]
    if T.enreg and der then
        render.SetMaterial(LASER)
        render.DrawBeam(der, LocalPlayer():GetPos(), 4, 0, 1, COL_ENREG)
    elseif T.fin then
        render.SetMaterial(GLOW)
        render.DrawSprite(T.fin, 64, 64, COL_SUIVI)
    end
end)

-- ── Le panneau ──────────────────────────────────────────────────────────────
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
local TOUCHES = {
    "Clic gauche : démarrer / arrêter l'enregistrement",
    "Clic droit : menu (sauver, effacer 10 m, parties)",
    "R : point de contrôle là où vous êtes",
}

hook.Add("HUDPaint", "ARK_Convoi_Traceur", function()
    if not Tient() then return end
    local x, y, w = S(22), S(22), S(560)
    local h = S(202) + #TOUCHES * S(22) + (T.txt.alertes and S(26) or 0)
    RNDX.DrawBlur(x, y, w, h, nil, S(16), S(16), S(16), S(16))
    RNDX.Draw(S(16), x, y, w, h, COL_VERRE)
    RNDX.DrawOutlined(S(16), x, y, w, h, COL_LIGNE_UI, 1)
    draw.SimpleText("TRACEUR DE CONVOI", "ArkUI_Tiny", x + S(20), y + S(14), COL_DOUX)
    draw.SimpleText(T.txt.nom or "", "ArkUI_H2", x + S(20), y + S(34), COL_OR)
    draw.SimpleText(T.txt.stats or "", "ArkUI_BodyB", x + S(20), y + S(70), T.modifie and COL_PENTE or COL_TEXTE)
    draw.SimpleText(T.txt.etape or "", "ArkUI_Tiny", x + S(20), y + S(100), COL_OR)
    draw.SimpleText(T.txt.aide or "", "ArkUI_Small", x + S(20), y + S(122), COL_TEXTE)
    draw.SimpleText(T.txt.enreg or "", "ArkUI_Small", x + S(20), y + S(150), T.enreg and COL_ENREG or COL_DOUX)
    local ty = y + S(182)
    if T.txt.alertes then
        draw.SimpleText(T.txt.alertes, "ArkUI_Small", x + S(20), ty, COL_PENTE)
        ty = ty + S(26)
    end
    for i, t in ipairs(TOUCHES) do
        draw.SimpleText(t, "ArkUI_Tiny", x + S(20), ty + (i - 1) * S(22), COL_DOUX)
    end
end)

-- ── Le menu : partie, sauver, charger, supprimer ────────────────────────────
local function Envoyer(action, a, b, nombre)
    net.Start(C.NET_ACTION)
        net.WriteUInt(action, 3)
        if a then net.WriteString(a) end
        if b then net.WriteString(b) end
        if nombre then net.WriteUInt(nombre, 12) end
    net.SendToServer()
end

-- Un geste qui remplace les points en cours demande confirmation s'ils ne sont
-- pas sauvés.
local function SiPerte(UI, quoi, fn)
    if not T.modifie then fn() return end
    UI.Confirm{ title = quoi, text = "Le tracé en cours n'est pas sauvé : il sera perdu.",
        confirm = "CONTINUER", danger = true, onConfirm = fn }
end

local menu
net.Receive(C.NET_MENU, function()
    local UI = ARK_UI
    if not UI then return end
    if IsValid(menu) then menu:Remove() end
    local f = UI.Frame{ title = "TRACEUR DE CONVOI", sub = game.GetMap(), w = 700, h = 760, accent = UI.GOLD }
    menu = f
    local corps = f.Body

    local ligne = vgui.Create("DPanel", corps)
    ligne:Dock(TOP) ligne:SetTall(UI.S(46)) ligne:DockMargin(0, 0, 0, UI.S(UI.SP.md))
    ligne.Paint = nil
    local nom = UI.Input(ligne, "Nom du convoi (vide = automatique)", { host = f })
    nom:Dock(FILL)
    nom:SetValue(T.nom or "")
    local bSauver = UI.Button(ligne, "SAUVER ET CONTINUER", { style = "primary", w = 240, onClick = function()
        Envoyer(C.ACTION.SAUVER, nom:GetValue())
        f:Remove()
    end })
    bSauver:Dock(RIGHT) bSauver:DockMargin(UI.S(UI.SP.sm), 0, 0, 0)

    -- les gestes qui ne sont plus sur l'arme
    local gestes = vgui.Create("DPanel", corps)
    gestes:Dock(TOP) gestes:SetTall(UI.S(44)) gestes:DockMargin(0, 0, 0, UI.S(UI.SP.md))
    gestes.Paint = nil
    local bEff = UI.Button(gestes, "EFFACER LES 10 DERNIERS MÈTRES", { style = "ghost", w = 330, onClick = function()
        Envoyer(C.ACTION.EFFACER)
        f:Remove()
    end })
    bEff:Dock(LEFT)
    local bCp = UI.Button(gestes, "POINT DE CONTRÔLE ICI", { style = "ghost", onClick = function()
        Envoyer(C.ACTION.CONTROLE)
        f:Remove()
    end })
    bCp:Dock(FILL) bCp:DockMargin(UI.S(UI.SP.sm), 0, 0, 0)

    -- l'étape en cours, en clair
    local etape = vgui.Create("DPanel", corps)
    etape:Dock(TOP) etape:SetTall(UI.S(48)) etape:DockMargin(0, 0, 0, UI.S(UI.SP.md))
    etape.Paint = function(_, w, h)
        draw.SimpleText(T.txt.etape or "", UI.F("Tiny"), 0, 0, UI.GOLD)
        draw.SimpleText(T.txt.aide or "", UI.F("Small"), 0, UI.S(20), UI.TEXT)
    end

    local dyn = vgui.Create("DPanel", corps)
    dyn:Dock(FILL)
    dyn.Paint = nil

    C.MenuRafraichir = function()
        if not IsValid(dyn) then C.MenuRafraichir = nil return end
        dyn:Clear()

        -- la partie tracée
        local parts = vgui.Create("DPanel", dyn)
        parts:Dock(TOP) parts:SetTall(UI.S(46)) parts:DockMargin(0, 0, 0, UI.S(UI.SP.sm))
        parts.Paint = nil
        for i = #C.PARTIES, 1, -1 do
            local cle = C.PARTIES[i]
            local b = UI.Button(parts, string.upper(C.PARTIE_NOM[cle]), {
                style = (T.partie == cle) and "primary" or "ghost", w = 210,
                onClick = function()
                    if T.partie == cle then return end
                    SiPerte(UI, "CHANGER DE PARTIE", function() Envoyer(C.ACTION.PARTIE, nom:GetValue(), cle) end)
                end })
            b:Dock(i == 1 and FILL or RIGHT)
            if i > 1 then b:DockMargin(UI.S(UI.SP.sm), 0, 0, 0) end
        end

        local aide = vgui.Create("DPanel", dyn)
        aide:Dock(TOP) aide:SetTall(UI.S(64)) aide:DockMargin(0, 0, 0, UI.S(UI.SP.md))
        aide.Paint = function(_, w, h)
            draw.SimpleText("1. Tronc commun : du départ neutre jusqu'à l'embranchement.", UI.F("Tiny"), 0, 0, UI.MUTED)
            draw.SimpleText("2. Les branches : de l'embranchement jusqu'à un bastion. Elles prennent son nom.", UI.F("Tiny"), 0, UI.S(20), UI.MUTED)
            draw.SimpleText("SAUVER ET CONTINUER sauve la partie et ouvre la suivante.", UI.F("Tiny"), 0, UI.S(40), UI.MUTED)
        end

        local bNouveau = UI.Button(dyn, "EFFACER LE TRACÉ DE CETTE PARTIE", { style = "ghost", onClick = function()
            UI.Confirm{ title = "EFFACER", text = "Effacer le tracé en cours ? Ce qui est sauvé ne bouge pas.",
                confirm = "EFFACER", danger = true, onConfirm = function() Envoyer(C.ACTION.NOUVEAU) end }
        end })
        bNouveau:Dock(TOP) bNouveau:DockMargin(0, 0, 0, UI.S(UI.SP.lg))

        local liste = UI.Scroll(dyn)
        liste:Dock(FILL)
        if #C.RoutesConnues == 0 then
            UI.Empty(liste, "Aucun convoi sauvé", "Clic gauche, marchez le tronc commun, puis SAUVER")
            return
        end
        for _, r in ipairs(C.RoutesConnues) do
            local complet = r.parties.tronc and r.parties.konoha and r.parties.kiri
            local tete = UI.Row(liste, { h = 54, accent = complet and UI.SUCCESS or UI.GOLD })
            tete.PaintInner = function(_, w, h)
                draw.SimpleText(string.upper(r.nom), UI.F("BodyB"), UI.S(18), h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(complet and "prêt à lancer" or "incomplet", UI.F("Tiny"), UI.S(220), h * 0.5,
                    complet and UI.SUCCESS or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local bSup = UI.Button(tete, "SUPPRIMER", { style = "danger", w = 130, h = 36, onClick = function()
                UI.Confirm{ title = "SUPPRIMER LE CONVOI", text = ("Supprimer « %s » et ses trois parties ? C'est définitif."):format(r.nom),
                    confirm = "SUPPRIMER", danger = true, onConfirm = function() Envoyer(C.ACTION.SUPPRIMER, r.nom, "") end }
            end })
            bSup:Dock(RIGHT) bSup:DockMargin(UI.S(UI.SP.sm), UI.S(9), UI.S(12), UI.S(9))

            for _, cle in ipairs(C.PARTIES) do
                local pa = r.parties[cle]
                local row = UI.Row(liste, { h = 50 })
                local info = pa and ("%d points  ·  %d m  ·  %d contrôle%s%s"):format(pa.points, pa.metres, pa.cp,
                    pa.cp > 1 and "s" or "", pa.par ~= "" and ("  ·  " .. pa.par) or "") or "à tracer"
                row.PaintInner = function(_, w, h)
                    draw.SimpleText(C.PARTIE_NOM[cle], UI.F("Small"), UI.S(36), h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(info, UI.F("Tiny"), UI.S(200), h * 0.5, pa and UI.MUTED or UI.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local bCh = UI.Button(row, pa and "CHARGER" or "TRACER", { w = 120, h = 34, onClick = function()
                    SiPerte(UI, "CHARGER", function()
                        if pa then Envoyer(C.ACTION.CHARGER, r.nom, cle) else Envoyer(C.ACTION.PARTIE, r.nom, cle) end
                        nom:SetValue(r.nom)
                    end)
                end })
                bCh:Dock(RIGHT) bCh:DockMargin(0, UI.S(8), UI.S(12), UI.S(8))
            end
        end
    end
    C.MenuRafraichir()
end)

