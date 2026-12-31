-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_tickets_cartes.lua
--[[-------------------------------------------------------------------------
    lp_moderation : cartes de tickets à l'écran (staff) + zones admin (client)

    En haut à droite, pour le staff :
      - bandeau « Tickets en attente (N) » (toujours, même hors service) ;
      - une carte par ticket (joueur, sujet, message, état), en service ou non (1.9.3 ; Config.Tickets.CartesHorsService = false
        pour revenir à « en service seulement »), avec
        Prendre / Répondre / Fermer et les actions : Aller vers, Retour,
        Notifier, Zone admin, Amener un joueur.
    Les cartes sont cliquables quand le curseur est visible (maintenir C).
    Les notifications de lp_hud s'affichent sous les cartes.
    Page « Zones admin » du panneau F6 : y aller, enregistrer ma position, supprimer.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local T   = LPMod.Tickets
local M   = LPMod.Panneau
local floor, max, min = math.floor, math.max, math.min

local P, L = {}, {}
local function polices()
    P.Titre = LPMod.Police("TcTitre", 700, 13)
    P.Texte = LPMod.Police("TcTexte", 500, 12)
    P.Petit = LPMod.Police("TcPetit", 600, 11)
    P.Badge = LPMod.Police("TcBadge", 700, 10)
    P.Bouton= LPMod.Police("TcBouton", 700, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()

LPMod.ZonesClient = LPMod.ZonesClient or {}
local enAttenteZone
net.Receive("LPMod.Zones", function()
    local l = {}
    for i = 1, net.ReadUInt(8) do l[i] = { id = net.ReadUInt(32), nom = net.ReadString() } end
    LPMod.ZonesClient = l
    if M.zonesRemplir then M.zonesRemplir() end
    if enAttenteZone then
        local suite = enAttenteZone
        enAttenteZone = nil
        suite(l)
    end
end)

local masques = {}            -- cartes masquées localement (croix)
local replie = false          -- toutes les cartes repliées
local function moi() return LocalPlayer() end
local function moiSid() return IsValid(moi()) and moi():SteamID64() or "" end
local function bouton(parent) local b = vgui.Create("DButton", parent) b:SetText("") b:SetCursor("hand") return b end

---------------------------------------------------------------- petite fenêtre de choix (zones, joueurs)
local function choisir(titre, options, cb)
    if #options == 0 then return end
    local h = S(70) + #options * S(36)
    local voile, f = T.Fenetre(S(320), math.min(h, ScrH() - S(80)))
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.F4Bord)
        H.Texte(titre, P.Titre, S(18), S(18), C.Texte)
    end
    local sc = vgui.Create("DScrollPanel", f)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(sc) end
    sc:SetPos(S(12), S(48)) sc:SetSize(S(296), f:GetTall() - S(60))
    for i, o in ipairs(options) do
        local b = bouton(sc)
        b:SetPos(0, (i - 1) * S(36)) b:SetSize(S(280), S(32))
        b.Paint = function(self, w, hh)
            H.Boite(0, 0, w, hh, S(8), self:IsHovered() and C.Actif or C.Carte)
            H.Texte(H.Couper(o[1], P.Texte, w - S(24)), P.Texte, S(12), (hh - L.Texte) / 2, C.Texte)
        end
        b.DoClick = function() voile:Remove() cb(o[2]) end
    end
end

function T.ChoisirMetier(t)
    local def = LPMod.ActionsParId.changer_metier
    if not LPMod.Peut(moi(), def.acces) then return H.Notifier("Permission insuffisante.", 1) end
    local menu = M.Menu("Changer le métier de…", "job")
    local function ajouter(p, label)
        menu:AddOption(label, function()
            if not IsValid(p) then return H.Notifier("Joueur déconnecté.", 1) end
            M.Executer(def, p)
        end, "job")
    end
    ajouter(moi(), "Moi")
    if IsValid(t.joueur) and t.joueur ~= moi() then ajouter(t.joueur, "Ticket · " .. t.joueur:Nick()) end
    for _, p in ipairs(M.JoueursVisibles()) do
        if p ~= moi() and p ~= t.joueur then ajouter(p, p:Nick() .. " · #" .. p:UserID()) end
    end
    menu:Open()
end

function T.Retours(t)
    net.Start("LPMod.Retours")
    net.WriteUInt(t.id, 32)
    net.SendToServer()
end

net.Receive("LPMod.Retours", function()
    local id = net.ReadUInt(32)
    local options = { { "Tout le monde · ticket #" .. id, true } }
    for i = 1, net.ReadUInt(16) do
        local p = net.ReadEntity()
        if IsValid(p) then options[#options + 1] = { p == moi() and "Moi" or p:Nick() .. " · #" .. p:UserID(), p } end
    end
    choisir("Qui renvoyer ?", options, function(p)
        if p ~= true and not IsValid(p) then return H.Notifier("Joueur déconnecté.", 1) end
        net.Start("LPMod.TicketAction")
        net.WriteUInt(id, 32)
        net.WriteUInt(7, 4)
        net.WriteBool(p == true)
        if p ~= true then net.WriteEntity(p) end
        net.SendToServer()
    end)
end)

function T.ZoneAdmin(t)
    if not LPMod.PeutZoneTicket(moi(), t) then H.Notifier("Prends ce ticket pour utiliser la salle admin.", 1) return end
    if not IsValid(t.joueur) then H.Notifier("Le joueur n'est plus connecté.", 1) return end
    local function envoyer(id)
        net.Start("LPMod.TicketAction") net.WriteUInt(t.id, 32) net.WriteUInt(9, 4) net.WriteUInt(id, 32) net.SendToServer()
    end
    enAttenteZone = function(zones)
        if #zones == 0 then H.Notifier("Aucune salle sur cette carte. Le fondateur peut en créer via F6 → Zones admin.", 1) return end
        if #zones == 1 then envoyer(zones[1].id) return end
        local opts = {}
        for k, z in ipairs(zones) do opts[k] = { z.nom, z.id } end
        choisir("Quelle zone admin ?", opts, envoyer)
    end
    timer.Create("LPMod.AttenteZones", 3, 1, function()
        if enAttenteZone then enAttenteZone = nil H.Notifier("Liste indisponible, réessaie.", 1) end
    end)
    net.Start("LPMod.Zones") net.SendToServer()
end

-- fermeture directe (pas de motif demandé)
local function fermerTicket(id) T.Clore(id) end

---------------------------------------------------------------- cartes
local conteneur
-- Les contrôles restent de vrais panneaux VGUI. Ne pas transformer uniquement
-- leur peinture, sinon les boutons restent cliquables à leur ancien emplacement.
local zoom = 1
local function zoomCartes()
    local D = H.Disposition
    return math.min(D and D.Taille("tickets") or 1, (ScrW()-H.S(28))/H.S(380))
end
local function placerCartes()
    local w,h = conteneur:GetSize()
    local x,y = ScrW()-H.S(28)-w, H.S(24)
    if H.Disposition then x,y = H.Disposition.PositionPanneau("tickets",x,y,w,h) end
    conteneur:SetPos(x,y)
end

local function echelleCartes(n) return H.S(n*zoom) end
local textes, hauteurs, dernierZoom = {}, {}, nil
local function adapterPolices()
    if dernierZoom == zoom then return end
    dernierZoom = zoom
    for cle, def in pairs({Titre={700,13},Texte={500,12},Petit={600,11},Badge={700,10},Bouton={700,11}}) do
        textes[cle] = LPMod.Police("TcCarte"..cle, def[1], def[2]*zoom)
        hauteurs[cle] = H.Hauteur(textes[cle])
    end
end
local W = function() return echelleCartes(380) end

local function listeTickets()
    local l = {}
    for _, t in pairs(T.liste) do if t.joueurSid ~= moiSid() then l[#l + 1] = t end end
    table.sort(l, function(a, b)
        local am, bm = a.staffSid == moiSid(), b.staffSid == moiSid()
        if am ~= bm then return am end                         -- mes tickets d'abord
        if (a.statut == "ouvert") ~= (b.statut == "ouvert") then return a.statut == "ouvert" end
        return a.id < b.id
    end)
    return l
end

local ACTIONS = {
    { "Aller vers", "arrow", 6 }, { "Retour", "back", 7 }, { "Notifier", "bell", 8 },
    { "Réanimer", "health", "revive" }, { "Observer", "eye", "spectate" }, { "Métier", "job", "changer_metier" },
    { "Zone admin", "admin", 9 }, { "Amener joueur", "users", 10 }, { "Rembourser", "money", 11 },
}

local function carte(parent, t, y)
    local S, P, L = echelleCartes, textes, hauteurs
    local w = W()
    local mien = t.staffSid == moiSid()
    local gauche = floor(w * 0.6)
    local lignes = H.Lignes(t.messages[1] and t.messages[1].texte or "", P.Texte, gauche - S(28), 3)
    local hCorps = max(S(12) + #lignes * (L.Texte + S(3)) + S(8) + L.Petit + S(4) + L.Badge + S(12) + S(28) + S(12),
        S(10) + #ACTIONS * S(26) + (#ACTIONS - 1) * S(4) + S(12))
    local h = S(34) + hCorps
    local c = vgui.Create("EditablePanel", parent)
    c:SetPos(0, y) c:SetSize(w, h)
    c.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(12), C.Fond, mien and C.Vert or C.Bord)
        -- en-tête
        H.Boite(1, 1, pw - 2, S(33), S(11), C.Carte)
        H.Rect(1, S(20), pw - 2, S(14), C.Carte)
        local nw = H.Texte("#" .. t.id, P.Titre, S(14), (S(34) - L.Titre) / 2, C.TexteGris)
        H.Texte(H.Couper(t.joueurNom, P.Titre, pw - nw - S(150)), P.Titre, S(14) + nw + S(8), (S(34) - L.Titre) / 2, C.Texte)
        local cat = cfg.Tickets.Categories[t.categorie] or "?"
        local cw = H.Largeur(cat, P.Badge) + S(14)
        H.Boite(pw - S(36) - cw, (S(34) - S(18)) / 2, cw, S(18), S(9), C.Actif)
        H.Texte(cat, P.Badge, pw - S(36) - cw / 2, (S(34) - L.Badge) / 2, C.Texte, 255, 1)
        -- message
        local ly = S(34) + S(12)
        for _, l in ipairs(lignes) do H.Texte(l, P.Texte, S(14), ly, C.Texte) ly = ly + L.Texte + S(3) end
        ly = ly + S(8)
        local enAttente = t.statut == "ouvert"
        local etat = enAttente and ("En attente · " .. T.Age(t.cree)) or (mien and "Pris en charge par toi" or ("Pris par " .. t.staffNom))
        H.Rond(S(14) + S(3.5), ly + L.Petit / 2, S(3.5), enAttente and C.Faim or C.Vert)
        H.Texte(H.Couper(etat, P.Petit, gauche - S(40)), P.Petit, S(14) + S(13), ly, enAttente and C.Faim or C.Vert)
        if #t.messages > (t.vu or 0) then
            H.Texte("Nouveau message", P.Badge, S(14) + S(13), ly + L.Petit + S(4), C.Faim)
        end
        H.Rect(gauche, S(34) + S(10), 1, ph - S(34) - S(20), C.F4Ligne)
    end
    -- masquer la carte
    local x = bouton(c)
    x:SetSize(S(24), S(24)) x:SetPos(w - S(30), S(5))
    x.Paint = function(self, pw, ph)
        if self:IsHovered() then H.Boite(0, 0, pw, ph, ph / 2, C.Actif) end
        H.Icone("cross", pw / 2, ph / 2, S(12), C.TexteGris)
    end
    x.DoClick = function() masques[t.id] = true T.RafraichirCartes() end

    -- boutons principaux (sous le message)
    local by = h - S(12) - S(28)
    local function principal(px, label, couleur, fn, largeur)
        local b = bouton(c)
        b:SetPos(px, by) b:SetSize(largeur, S(28))
        b.Paint = function(self, pw, ph)
            local f = couleur
            if self:IsHovered() then f = { min(255, f[1] + 18), min(255, f[2] + 18), min(255, f[3] + 18) } end
            H.Boite(0, 0, pw, ph, ph / 2, f)
            H.Texte(label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, couleur == C.Bouton and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = fn
    end
    local lg = gauche - S(28)
    if not mien and (t.statut == "ouvert" or LPMod.Peut(moi(), A.stats)) then
        principal(S(14), "Prendre le ticket", { 46, 120, 78 }, function() T.Action(t.id, 1) end, lg)
    elseif mien then
        local demi = floor((lg - S(6)) / 2)
        principal(S(14), "Répondre", C.Bouton, function() T.choisi = t.id M.Page("tickets") end, demi)
        principal(S(14) + demi + S(6), "Fermer", { 120, 46, 54 }, function() fermerTicket(t.id) end, demi)
    else
        principal(S(14), "Voir le fil", C.Actif, function() T.choisi = t.id M.Page("tickets") end, lg)
    end

    -- actions (colonne de droite)
    local ax, aw = gauche + S(10), w - gauche - S(20)
    for i, a in ipairs(ACTIONS) do
        local b = bouton(c)
        b:SetPos(ax, S(34) + S(10) + (i - 1) * S(30)) b:SetSize(aw, S(26))
        b.Paint = function(self, pw, ph)
            H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and C.ActifBord or C.Champ)
            H.Icone(a[2], S(12) + S(6), ph / 2, S(12), C.Texte)
            H.Texte(a[1], P.Bouton, S(12) + S(12) + S(7), (ph - L.Bouton) / 2, C.Texte)
        end
        b.DoClick = function()
            if a[3] == "changer_metier" then
                T.ChoisirMetier(t)
            elseif a[3] == "spectate" or a[3] == "revive" then
                local def = LPMod.ActionsParId[a[3]]
                if not IsValid(t.joueur) then return H.Notifier("Joueur déconnecté.", 1) end
                if not LPMod.Peut(moi(), def.acces) then return H.Notifier("Permission insuffisante.", 1) end
                M.Executer(def, t.joueur)
            elseif a[3] == 7 then
                T.Retours(t)
            elseif a[3] == 9 then
                T.ZoneAdmin(t)
            elseif a[3] == 11 then
                if not LPMod.Remb then return end
                if not IsValid(t.joueur) then H.Notifier("Le joueur n'est plus connecté.", 1) return end
                LPMod.Remb.Ouvrir(t.joueur, t.id)
            elseif a[3] == 10 then
                local opts = {}
                for _, p in ipairs(M.JoueursVisibles()) do
                    if p ~= moi() and p ~= t.joueur then opts[#opts + 1] = { p:Nick() .. "  ·  " .. (p.SteamName and p:SteamName() or ""), p } end
                end
                if #opts == 0 then H.Notifier("Aucun autre joueur connecté.", 1) return end
                choisir("Amener quel joueur ?", opts, function(p)
                    if not IsValid(p) then return end
                    net.Start("LPMod.TicketAction") net.WriteUInt(t.id, 32) net.WriteUInt(10, 4) net.WriteEntity(p) net.SendToServer()
                end)
            else
                T.Action(t.id, a[3])
            end
        end
    end
    return h
end

local function construire()
    if not IsValid(conteneur) then return end
    conteneur:Clear()
    zoom = zoomCartes()
    adapterPolices()
    local S, P, L = echelleCartes, textes, hauteurs
    -- 1.9.3 (15/11) : cartes visibles aussi hors service (les actions sont revérifiées par le serveur : droit « tickets »)
    local enService = LPMod.EnService(moi()) or (cfg.Tickets == nil or cfg.Tickets.CartesHorsService ~= false)
    local l = listeTickets()
    -- aucun ticket : rien en haut à droite (le compteur reste en haut à gauche),
    -- les notifications reprennent leur place normale
    if (T.EnAttente() == 0 and not (enService and #l > 0)) then conteneur:SetSize(0, 0) conteneur:SetVisible(false) return end
    conteneur:SetVisible(true)
    local w = W()
    local y = 0
    -- bandeau
    local bandeau = vgui.Create("EditablePanel", conteneur)
    bandeau:SetSize(w, S(36))
    bandeau.Paint = function(_, pw, ph)
        local n = T.EnAttente()
        H.BoiteBord(0, 0, pw, ph, ph / 2, C.Fond, n > 0 and C.Faim or C.Bord)
        H.Rond(S(16) + S(3.5), ph / 2, S(3.5), n > 0 and C.Faim or C.Vert)
        local tw = H.Texte("Tickets en attente", P.Titre, S(16) + S(15), (ph - L.Titre) / 2, C.Texte)
        H.Texte("(" .. n .. ")", P.Titre, S(16) + S(15) + tw + S(6), (ph - L.Titre) / 2, n > 0 and C.Faim or C.TexteGris)
        local aide = not enService and "passe en service" or (not vgui.CursorVisible() and "maintiens C pour cliquer" or "")
        if aide ~= "" then H.Texte(aide, P.Petit, pw - S(44), (ph - L.Petit) / 2, C.TexteDoux, 255, 2) end
    end
    local rep = bouton(bandeau)
    rep:SetSize(S(26), S(26)) rep:SetPos(w - S(34), S(5))
    rep.Paint = function(self, pw, ph)
        H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and C.Actif or C.Champ)
        H.Icone(replie and "plus" or "cross", pw / 2, ph / 2, S(12), C.Texte)
    end
    rep.DoClick = function() replie = not replie construire() end
    y = S(36) + S(8)
    if enService and not replie then
        local montres = 0
        for _, t in ipairs(l) do
            if not masques[t.id] then
                if montres >= 3 or (montres > 0 and y + S(56) + #ACTIONS * S(30) + H.S(24) > ScrH()) then break end
                y = y + carte(conteneur, t, y) + S(8)
                montres = montres + 1
            end
        end
        local reste = 0
        for _, t in ipairs(l) do if not masques[t.id] then reste = reste + 1 end end
        reste = reste - montres
        if reste > 0 or next(masques) then
            local info = vgui.Create("DButton", conteneur)
            info:SetText("") info:SetPos(0, y) info:SetSize(w, S(26))
            info.Paint = function(self, pw, ph)
                local txt = (reste > 0 and ("+" .. reste .. " autre(s) ticket(s) · ") or "") .. "tout voir dans F6"
                H.Texte(txt, P.Petit, pw - S(10), (ph - L.Petit) / 2, self:IsHovered() and C.Texte or C.TexteGris, 255, 2)
            end
            info.DoClick = function() masques = {} M.Page("tickets") end
            y = y + S(26)
        end
    end
    conteneur:SetSize(w, y)
    placerCartes()
end

function T.RafraichirCartes()
    local doit = IsValid(moi()) and LPMod.Peut(moi(), A.tickets)
    if not doit then
        if IsValid(conteneur) then conteneur:Remove() end
        return
    end
    if not IsValid(conteneur) then
        conteneur = vgui.Create("EditablePanel")
        conteneur:SetMouseInputEnabled(not (H.Disposition and H.Disposition.Edition()))
        conteneur:SetKeyboardInputEnabled(false)
        conteneur.Paint = function() end
        conteneur.Think = function()
            if H.Disposition and H.Disposition.Edition() then
                if zoom ~= zoomCartes() then construire() else placerCartes() end
            end
        end
    end
    -- tickets fermés : on oublie leur masquage
    for id in pairs(masques) do if not T.liste[id] then masques[id] = nil end end
    construire()
end

-- état du service ou de la liste changé : reconstruire (vérifié 2 fois par seconde, sans coût réel)
local dernier = ""
timer.Create("LPMod.Cartes", 0.5, 0, function()
    if not IsValid(moi()) then return end
    local sig = tostring(LPMod.EnService(moi())) .. ":" .. tostring(LPMod.Peut(moi(), A.tickets)) .. ":" .. ScrW() .. "x" .. ScrH()
    for id, t in pairs(T.liste) do sig = sig .. ":" .. id .. t.statut .. #t.messages end
    if sig ~= dernier then dernier = sig T.RafraichirCartes() end
end)
hook.Add("LPHud_Echelle", "LPMod.Cartes", function() polices() dernierZoom = nil dernier = "" end)

hook.Add("LPHud_DispositionOuverte", "LPMod.Cartes", function()
    if IsValid(conteneur) then conteneur:SetMouseInputEnabled(false) end
end)
hook.Add("LPHud_DispositionFermee", "LPMod.Cartes", function()
    if IsValid(conteneur) then
        conteneur:SetMouseInputEnabled(true)
        T.RafraichirCartes()
    end
end)

-- les notifications de lp_hud passent sous les cartes
H.DecalageNotifs = function()
    if IsValid(conteneur) and conteneur:IsVisible() then
        local x,y = conteneur:GetPos()
        if x + conteneur:GetWide() > ScrW()-S(400) and y < S(100) then
            return y + conteneur:GetTall() + S(12) - S(24)
        end
    end
    return 0
end

---------------------------------------------------------------- page « Zones admin » du panneau
local function pageZones(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    local gerer = LPMod.Peut(moi(), A.zones)
    local y = S(18)
    zone.Paint = function()
        H.Texte("Points de rendez-vous du staff sur cette carte (" .. game.GetMap() .. ").", P.Texte, pad, y, C.TexteGris)
    end
    y = y + L.Texte + S(14)
    if gerer then
        local zt = T.ZoneTexte(zone, S(320), S(38), "Nom de la zone (ex. Salle admin 1)", nil, false)
        zt:SetPos(pad, y)
        local ajouter = T.PetitBouton(zone, "Enregistrer ma position", "plus", C.Bouton, function()
            local nom = string.Trim(zt.saisie:GetValue() or "")
            if #nom < 2 then H.Notifier("Donne un nom à la zone.", 1) return end
            net.Start("LPMod.ZoneGerer") net.WriteUInt(1, 3) net.WriteString(nom) net.SendToServer()
            zt.saisie:SetText("")
        end)
        ajouter:SetPos(pad + S(330), y + S(3))
        y = y + S(38) + S(16)
    end
    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(pad, y) liste:SetSize(zw - pad * 2, zh - y - S(14))
    M.Defilement(liste)
    function M.zonesRemplir()
        if not IsValid(liste) then return end
        liste:Clear()
        local zones = LPMod.ZonesClient
        if #zones == 0 then
            local v = vgui.Create("DPanel", liste) v:SetSize(zw - pad * 2 - S(16), S(60))
            v.Paint = function(_, w) H.Texte("Aucune zone admin. Place-toi à l'endroit voulu et enregistre ta position.", P.Texte, w / 2, S(22), C.TexteGris, 255, 1) end
            return
        end
        for i, z in ipairs(zones) do
            local r = vgui.Create("DPanel", liste)
            r:SetPos(0, (i - 1) * S(46)) r:SetSize(zw - pad * 2 - S(16), S(42))
            r.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(10), C.Carte)
                H.Icone("admin", S(14) + S(7), h / 2, S(14), C.TexteGris)
                H.Texte(z.nom, P.Titre, S(14) + S(14) + S(10), (h - L.Titre) / 2, C.Texte)
            end
            local x = r:GetWide() - S(8)
            if gerer then
                local sup = T.PetitBouton(r, "Supprimer", "cross", { 64, 34, 42 }, function()
                    net.Start("LPMod.ZoneGerer") net.WriteUInt(2, 3) net.WriteUInt(z.id, 32) net.SendToServer()
                end)
                x = x - sup:GetWide()
                sup:SetPos(x, S(5))
                x = x - S(6)
            end
            local va = T.PetitBouton(r, "Y aller", "arrow", nil, function()
                net.Start("LPMod.ZoneGerer") net.WriteUInt(3, 3) net.WriteUInt(i, 8) net.SendToServer()
                M.Fermer()
            end)
            va:SetPos(x - va:GetWide(), S(5))
        end
    end
    M.zonesRemplir()
end

M.PagesExtra = M.PagesExtra or {}
local def = { id = "zones", titre = "Zones admin", icone = "admin", acces = A.zones_tp, construire = pageZones }
local present = false
for i, p in ipairs(M.PagesExtra) do if p.id == "zones" then M.PagesExtra[i] = def present = true end end
if not present then M.PagesExtra[#M.PagesExtra + 1] = def end

