-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_tickets.lua
--[[-------------------------------------------------------------------------
    lp_moderation : tickets (client)
    Joueur : menu C « Appeler un admin » ou « !ticket » → fenêtre (catégorie +
      message) ; ensuite pastille en haut au centre (état du ticket) et fil de
      messages ; à la fermeture, note de la prise en charge (1 à 5).
    Staff : pages « Tickets » (liste, fil, prendre en charge, fermer) et
      « Statistiques » (direction) dans le panneau F6.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min
local M = LPMod.Panneau

local T = LPMod.Tickets or {}
LPMod.Tickets = T
T.liste = T.liste or {}

local P, L = {}, {}
local function polices()
    P.Titre = LPMod.Police("TkTitre", 800, 18)
    P.Nom   = LPMod.Police("TkNom", 700, 13)
    P.Texte = LPMod.Police("TkTexte", 600, 12)
    P.Petit = LPMod.Police("TkPetit", 600, 11)
    P.Bulle = LPMod.Police("TkBulle", 500, 13)
    P.Badge = LPMod.Police("TkBadge", 700, 10)
    P.Bouton= LPMod.Police("TkBouton", 700, 12)
    P.Pill  = LPMod.Police("TkPill", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMod.Tickets", polices)

local function moiSid() return IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or "" end
local function estStaff() return LPMod.Peut(LocalPlayer(), A.tickets) end
local function age(t)
    local s = math.max(0, os.time() - (t or os.time()))
    if s < 60 then return "à l'instant" end
    if s < 3600 then return floor(s / 60) .. " min" end
    return floor(s / 3600) .. " h " .. string.format("%02d", floor((s % 3600) / 60))
end
local function bouton(parent)
    local b = vgui.Create("DButton", parent) b:SetText("") b:SetCursor("hand") return b
end
local function petitBouton(parent, label, icone, couleur, action)
    local b = bouton(parent)
    local w = S(14) + (icone and (S(14) + S(8)) or 0) + H.Largeur(label, P.Bouton) + S(14)
    b:SetSize(w, S(32))
    b.Paint = function(self, pw, ph)
        local fond = couleur or (self:IsHovered() and C.ActifBord or C.Champ)
        if couleur and self:IsHovered() then fond = { min(255, couleur[1] + 20), min(255, couleur[2] + 20), min(255, couleur[3] + 20) } end
        H.Boite(0, 0, pw, ph, ph / 2, fond)
        local encre = (couleur == C.Bouton or couleur == C.Vert or couleur == C.Or) and C.Marine or C.Texte
        local ty = (ph - L.Bouton) / 2
        if not icone then
            H.Texte(H.Couper(label, P.Bouton, pw - S(16)), P.Bouton, pw / 2, ty, encre, 255, 1)
            return
        end
        H.Icone(icone, S(14) + S(7), ph / 2, S(14), encre)
        local tx = S(14) + S(14) + S(8)
        H.Texte(H.Couper(label, P.Bouton, pw - tx - S(8)), P.Bouton, tx, ty, encre)
    end
    b.DoClick = action
    return b
end
local function zoneTexte(parent, w, h, indication, maxCar, multiligne)
    local cadre = vgui.Create("DPanel", parent)
    cadre:SetSize(w, h)
    local e = vgui.Create("DTextEntry", cadre)
    e:SetPos(S(12), S(6))
    e:SetSize(w - S(24), h - S(12) - (maxCar and multiligne and (L.Petit + S(4)) or 0))
    e:SetFont(P.Texte)
    e:SetMultiline(multiligne == true)
    e:SetDrawLanguageID(false)
    e:SetUpdateOnType(true)
    local cT, cS = Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97)
    e.Paint = function(self) self:DrawTextEntryText(cT, cS, cT) end
    cadre.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, multiligne and S(10) or ph / 2, C.Champ, e:HasFocus() and C.Or or C.Bord)
        if e:GetValue() == "" and not e:HasFocus() then H.Texte(indication, P.Texte, S(14), multiligne and S(8) or (ph - L.Texte) / 2, C.TexteDoux) end
        if maxCar and multiligne then
            local n = utf8.len(e:GetValue()) or 0
            H.Texte(n .. "/" .. maxCar, P.Petit, pw - S(10), ph - S(6) - L.Petit, n > maxCar and C.Rouge or C.TexteDoux, 255, 2)
        end
    end
    cadre.OnMousePressed = function() e:RequestFocus() end
    cadre.saisie = e
    return cadre
end

-- fenêtre centrée avec voile ; renvoie (voile, fenêtre)
local function fenetre(w, h)
    local voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile:SetAlpha(0) voile:AlphaTo(255, 0.12, 0)
    voile.Paint = function(_, pw, ph) surface.SetDrawColor(6, 7, 9, 160) surface.DrawRect(0, 0, pw, ph) end
    voile.OnMousePressed = function() voile:Remove() end
    voile.Think = function()
        if not input.IsKeyDown(KEY_ESCAPE) then voile.echap, M.echapMenu = false, false return end
        if voile.echap then return end
        voile.echap = true
        if IsValid(M.menuActif) or M.echapMenu then return end
        if gui.IsGameUIVisible() then gui.HideGameUI() end
        voile:Remove()
    end
    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(w, h) f:Center()
    f.OnMousePressed = function() end
    return voile, f
end

---------------------------------------------------------------- fil de messages (partagé joueur / staff)
local function fil(parent, x, y, w, h, t, vueStaff)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(x, y) scroll:SetSize(w, h)
    if M and M.Defilement then M.Defilement(scroll) end
    local cw = w - S(14)
    local yy = S(4)
    for _, m in ipairs(t.messages) do
        local moi = (vueStaff and m.staff) or (not vueStaff and not m.staff)
        local lignes = H.Lignes(m.texte, P.Bulle, cw * 0.72 - S(24))
        local lw = 0
        for _, l in ipairs(lignes) do lw = max(lw, H.Largeur(l, P.Bulle)) end
        local entete = (m.staff and "Staff · " or "") .. m.nom .. "  ·  " .. os.date("%H:%M", m.t)
        lw = max(lw, H.Largeur(entete, P.Petit))
        local bw = lw + S(24)
        local bh = S(8) + L.Petit + S(4) + #lignes * (L.Bulle + S(3)) + S(8)
        local b = vgui.Create("DPanel", scroll)
        b:SetPos(moi and (cw - bw) or 0, yy)
        b:SetSize(bw, bh)
        b.Paint = function(_, pw, ph)
            H.Boite(0, 0, pw, ph, S(12), moi and C.Actif or C.Carte)
            H.Texte(entete, P.Petit, S(12), S(8), m.staff and C.Armure or C.TexteGris)
            local ly = S(8) + L.Petit + S(4)
            for _, l in ipairs(lignes) do H.Texte(l, P.Bulle, S(12), ly, C.Texte) ly = ly + L.Bulle + S(3) end
        end
        yy = yy + bh + S(8)
    end
    timer.Simple(0, function() if IsValid(scroll) then scroll:GetVBar():SetScroll(1e6) end end)
    t.vu = #t.messages
    return scroll
end

local function envoyerMessage(id, texte)
    texte = string.Trim(texte or "")
    if texte == "" then return end
    net.Start("LPMod.TicketMessage") net.WriteUInt(id, 32) net.WriteString(texte) net.SendToServer()
end
local function action(id, a, texte)
    net.Start("LPMod.TicketAction") net.WriteUInt(id, 32) net.WriteUInt(a, 4)
    if texte then net.WriteString(texte) end
    net.SendToServer()
end

-- exposés pour les cartes de tickets (cl_tickets_cartes.lua)
T.Fenetre, T.PetitBouton, T.ZoneTexte, T.Action, T.Age, T.P, T.L = fenetre, petitBouton, zoneTexte, action, age, P, L

---------------------------------------------------------------- joueur : création
function T.Clore(id)
    action(id, 2)
end

function T.Creer()
    if IsValid(T.fenetre) then T.fenetre:Remove() end
    local w, h = S(500), S(400)
    local voile, f = fenetre(w, h)
    T.fenetre = voile
    local signaler=petitBouton(f,"Plainte confidentielle",nil,nil,function()
        voile:Remove()
        M.Plainte()
    end)
    local centreTitre = S(22) + L.Titre / 2
    signaler:SetPos(w - S(24) - signaler:GetWide(), floor(centreTitre - signaler:GetTall() / 2))
    local cat = 1
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Contacter le staff", P.Titre, S(24), S(22), C.Texte)
        H.Texte("Choisis le sujet et explique ta demande : un membre du staff te répondra ici.", P.Texte, S(24), S(22) + L.Titre + S(6), C.TexteGris)
    end
    local x, y = S(24), S(22) + L.Titre + S(6) + L.Texte + S(18)
    for i, nom in ipairs(cfg.Tickets.Categories) do
        local bw = H.Largeur(nom, P.Bouton) + S(24)
        if x + bw > w - S(24) then x, y = S(24), y + S(36) end
        local b = bouton(f)
        b:SetPos(x, y) b:SetSize(bw, S(30))
        b.Paint = function(self, pw, ph)
            local actif = cat == i
            H.Boite(0, 0, pw, ph, ph / 2, actif and C.Bouton or (self:IsHovered() and C.Actif or C.Champ))
            H.Texte(nom, P.Bouton, pw / 2, (ph - L.Bouton) / 2, actif and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() cat = i end
        x = x + bw + S(6)
    end
    y = y + S(30) + S(14)
    local zt = zoneTexte(f, w - S(48), h - y - S(22) - S(40) - S(16), "Décris ta demande (joueur concerné, ce qui s'est passé…)", 600, true)
    zt:SetPos(S(24), y)
    zt.saisie:RequestFocus()
    local bw = (w - S(48) - S(10)) / 2
    local an = petitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    an:SetSize(bw, S(40)) an:SetPos(S(24), h - S(22) - S(40))
    local ok = petitBouton(f, "Envoyer", nil, C.Bouton, function()
        local texte = string.Trim(zt.saisie:GetValue() or "")
        if (utf8.len(texte) or 0) < 5 then H.Notifier("Décris ta demande en quelques mots.", 1) return end
        if (utf8.len(texte) or 0) > 600 then H.Notifier("Message trop long (600 caractères maximum).", 1) return end
        net.Start("LPMod.TicketCreer") net.WriteUInt(cat, 4) net.WriteString(texte) net.SendToServer()
        voile:Remove()
    end)
    ok:SetSize(bw, S(40)) ok:SetPos(S(24) + bw + S(10), h - S(22) - S(40))
end

---------------------------------------------------------------- joueur : fil de son ticket
function T.Fil(id)
    local t = T.liste[id]
    if not t then return T.Creer() end
    if IsValid(T.fenetre) then T.fenetre:Remove() end
    local w, h = S(520), S(540)
    local voile, f = fenetre(w, h)
    T.fenetre, T.filOuvert = voile, id
    f.Paint = function(_, pw, ph)
        local tk = T.liste[id]
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Ticket #" .. id .. " · " .. (cfg.Tickets.Categories[t.categorie] or "?"), P.Titre, S(24), S(22), C.Texte)
        local etat = tk and (tk.statut == "pris" and ("Pris en charge par " .. tk.staffNom) or ("En attente d'un staff · " .. age(tk.cree))) or "Fermé"
        H.Rond(S(24) + S(4), S(22) + L.Titre + S(6) + L.Texte / 2, S(4), (tk and tk.statut == "pris") and C.Vert or C.Faim)
        H.Texte(etat, P.Texte, S(24) + S(14), S(22) + L.Titre + S(6), C.TexteGris)
        H.Rect(0, S(22) + L.Titre + S(6) + L.Texte + S(14), pw, 1, C.F4Ligne)
    end
    local haut = S(22) + L.Titre + S(6) + L.Texte + S(15)
    local bas = S(22) + S(40) + S(12) + S(40)
    local function reconstruire()
        if IsValid(f.fil) then f.fil:Remove() end
        local tk = T.liste[id]
        if tk then f.fil = fil(f, S(20), haut + S(10), w - S(40), h - haut - bas - S(20), tk, false) end
    end
    f.Reconstruire = reconstruire
    T.filPanneau = f
    reconstruire()
    local zt = zoneTexte(f, w - S(48) - S(110), S(40), "Écris un message…", nil, false)
    zt:SetPos(S(24), h - S(22) - S(40) - S(12) - S(40))
    zt.saisie.OnEnter = function(self) envoyerMessage(id, self:GetValue()) self:SetText("") self:RequestFocus() end
    zt.saisie:RequestFocus()
    local env = petitBouton(f, "Envoyer", nil, C.Bouton, function() zt.saisie:OnEnter() end)
    env:SetSize(S(100), S(40)) env:SetPos(w - S(24) - S(100), h - S(22) - S(40) - S(12) - S(40))
    local bw = (w - S(48) - S(10)) / 2
    local fe = petitBouton(f, "Fermer la fenêtre", nil, nil, function() voile:Remove() end)
    fe:SetSize(bw, S(40)) fe:SetPos(S(24), h - S(22) - S(40))
    local cl = petitBouton(f, "Clore mon ticket", "check", { 64, 34, 42 }, function() action(id, 4) voile:Remove() end)
    cl:SetSize(bw, S(40)) cl:SetPos(S(24) + bw + S(10), h - S(22) - S(40))
end

function T.Ouvrir()
    if T.mien and T.liste[T.mien] then T.Fil(T.mien) else T.Creer() end
end

---------------------------------------------------------------- joueur : note après fermeture
local function noter(id, resultat, staffNom)
    if IsValid(T.fenetre) then T.fenetre:Remove() end
    local w, h = S(440), S(250)
    local voile, f = fenetre(w, h)
    T.fenetre = voile
    local survol = 0
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Ticket #" .. id .. " fermé", P.Titre, S(24), S(22), C.Texte)
        local l = H.Lignes((resultat ~= "" and resultat or "Ta demande a été traitée."), P.Texte, pw - S(48), 2)
        local ly = S(22) + L.Titre + S(8)
        for _, li in ipairs(l) do H.Texte(li, P.Texte, S(24), ly, C.TexteGris) ly = ly + L.Texte + S(4) end
        H.Texte(staffNom ~= "" and ("Comment s'est passée la prise en charge par " .. staffNom .. " ?") or "Comment s'est passée la prise en charge ?",
            P.Texte, S(24), S(110), C.Texte)
    end
    for i = 1, 5 do
        local b = bouton(f)
        b:SetSize(S(44), S(44))
        b:SetPos(w / 2 - S(5 * 50) / 2 + (i - 1) * S(50), S(138))
        b.Paint = function(self, pw, ph)
            if self:IsHovered() then survol = i elseif survol == i then survol = 0 end
            local on = i <= survol
            H.Boite(0, 0, pw, ph, ph / 2, on and C.Faim or C.Champ)
            H.Texte(tostring(i), P.Nom, pw / 2, (ph - L.Nom) / 2, on and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function()
            net.Start("LPMod.TicketAction") net.WriteUInt(id, 32) net.WriteUInt(5, 4) net.WriteUInt(i, 3) net.SendToServer()
            H.Notifier("Merci pour ta note !", 4, 3)
            voile:Remove()
        end
    end
    local p = petitBouton(f, "Passer", nil, nil, function() voile:Remove() end)
    p:SetSize(S(120), S(36)) p:SetPos((w - S(120)) / 2, h - S(22) - S(36))
end

---------------------------------------------------------------- pastille d'état (haut-centre)
hook.Add("HUDPaint", "LPMod.TicketPastille", function()
    local t = T.mien and T.liste[T.mien]
    if not t or IsValid(T.fenetre) then return end
    local nonLu = #t.messages > (t.vu or 0)
    local texte = "Ticket #" .. t.id .. " · " .. (t.statut == "pris" and ("pris en charge par " .. t.staffNom) or ("en attente · " .. age(t.cree)))
    if nonLu then texte = texte .. " · nouveau message" end
    local aide = "  ·  « " .. cfg.Tickets.CommandeChat .. " » ou menu C pour l'ouvrir"
    local w = S(14) + S(7) + S(8) + H.Largeur(texte, P.Pill) + H.Largeur(aide, P.Petit) + S(16)
    local h = S(32)
    local x, y = floor(ScrW() / 2 - w / 2), S(24)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("ticket", x, y, w, h, 0.5, 0) end
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, nonLu and C.Faim or C.Bord)
    H.Rond(x + S(14) + S(3.5), y + h / 2, S(3.5), t.statut == "pris" and C.Vert or C.Faim)
    local tw = H.Texte(texte, P.Pill, x + S(14) + S(7) + S(8), y + (h - L.Pill) / 2, C.Texte)
    H.Texte(aide, P.Petit, x + S(14) + S(7) + S(8) + tw, y + (h - L.Petit) / 2, C.TexteDoux)
    if disposition then disposition.Fin() end
end)

-- menu C : « Mon ticket » quand un ticket est actif ; « Appeler un admin » ouvre le ticket
hook.Add("LPHud_MenuC", "LPMod.Tickets", function(items)
    for _, it in ipairs(items) do
        if it.action == "calladmin" then
            it.fn = function() if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end T.Ouvrir() end
            it.label = function() return T.mien and T.liste[T.mien] and ("Mon ticket #" .. T.mien) or "Appeler un admin" end
        end
    end
end)

-- « !ticket » dans le chat (le serveur répond par LPMod.TicketOuvrir)
net.Receive("LPMod.TicketOuvrir", function() T.Ouvrir() end)

---------------------------------------------------------------- réseau
net.Receive("LPMod.TicketMaj", function()
    local t = {
        id = net.ReadUInt(32), statut = net.ReadString(), joueur = net.ReadEntity(), joueurNom = net.ReadString(),
        joueurSid = net.ReadString(), categorie = net.ReadUInt(4), priorite = net.ReadUInt(2), staffNom = net.ReadString(), staffSid = net.ReadString(),
        cree = net.ReadUInt(32), pris = net.ReadUInt(32), messages = {},
    }
    for _ = 1, net.ReadUInt(6) do
        t.messages[#t.messages + 1] = { t = net.ReadUInt(32), staff = net.ReadBool(), nom = net.ReadString(), texte = net.ReadString() }
    end
    local ancien = T.liste[t.id]
    t.vu = ancien and ancien.vu or 0
    if not ancien and estStaff() and t.joueurSid ~= moiSid() then surface.PlaySound("buttons/button17.wav") end
    T.liste[t.id] = t
    if t.joueurSid == moiSid() then T.mien = t.id end
    if T.filOuvert == t.id and IsValid(T.filPanneau) and IsValid(T.fenetre) then T.filPanneau.Reconstruire() end
    if T.RafraichirPage then T.RafraichirPage(t.id) end
    if T.RafraichirCartes then T.RafraichirCartes() end
end)

net.Receive("LPMod.TicketFin", function()
    local id, resultat, staffNom = net.ReadUInt(32), net.ReadString(), net.ReadString()
    local t = T.liste[id]
    T.liste[id] = nil
    if T.choisi == id then T.choisi = nil end
    if T.RafraichirPage then T.RafraichirPage() end
    if T.RafraichirCartes then T.RafraichirCartes() end
    if T.mien == id then
        T.mien = nil
        if t and t.joueurSid == moiSid() then noter(id, resultat, staffNom) end
    end
end)

---------------------------------------------------------------- staff : nombre de tickets en attente
function T.EnAttente()
    local n = 0
    for _, t in pairs(T.liste) do if t.statut == "ouvert" and t.joueurSid ~= moiSid() then n = n + 1 end end
    return n
end

---------------------------------------------------------------- staff : page « Tickets » du panneau
local function pageTickets(zone)
    local zw, zh = zone:GetSize()
    local lw = S(340)
    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(S(16), S(16)) liste:SetSize(lw - S(16), zh - S(30))
    M.Defilement(liste)
    local sep = vgui.Create("DPanel", zone)
    sep:SetPos(lw, 0) sep:SetSize(1, zh) sep.Paint = function(_, w, h) H.Rect(0, 0, 1, h, C.F4Ligne) end
    local droite = vgui.Create("EditablePanel", zone)
    droite:SetPos(lw + 1, 0) droite:SetSize(zw - lw - 1, zh)

    local function remplir()
        if not IsValid(liste) then return end
        liste:Clear()
        local l = {}
        for _, t in pairs(T.liste) do if t.joueurSid ~= moiSid() then l[#l + 1] = t end end
        table.sort(l, function(a, b)
            if (a.priorite or 1) ~= (b.priorite or 1) then return (a.priorite or 1) > (b.priorite or 1) end
            if (a.statut == "ouvert") ~= (b.statut == "ouvert") then return a.statut == "ouvert" end
            return a.id < b.id
        end)
        if #l == 0 then
            local v = vgui.Create("DPanel", liste) v:SetSize(lw - S(40), S(80))
            v.Paint = function(_, w) H.Texte("Aucun ticket en cours.", P.Texte, w / 2, S(30), C.TexteGris, 255, 1) end
        end
        local y = 0
        for _, t in ipairs(l) do
            local b = bouton(liste)
            b:SetPos(S(10), y) b:SetSize(lw - S(16) - S(24), S(62))
            b.Paint = function(self, w, h)
                local choisi = T.choisi == t.id
                if choisi then H.Boite(0, 0, w, h, S(10), C.Actif) elseif self:IsHovered() then H.Boite(0, 0, w, h, S(10), C.Survol) end
                local nw = H.Texte("#" .. t.id, P.Nom, S(12), S(10), C.Texte)
                H.Texte(cfg.Tickets.Categories[t.categorie] or "?", P.Texte, S(12) + nw + S(8), S(10) + (L.Nom - L.Texte) / 2, C.TexteGris)
                H.Texte(((t.priorite or 1)>1 and LPMod.Centre.priorites[t.priorite].." · " or "")..age(t.cree), P.Petit, w - S(12), S(11), C.TexteDoux, 255, 2)
                H.Texte(H.Couper(t.joueurNom, P.Texte, w - S(130)), P.Texte, S(12), S(10) + L.Nom + S(6), C.Texte)
                local etat = t.statut == "pris" and t.staffNom or "En attente"
                local c = t.statut == "pris" and C.Vert or C.Faim
                local ew = H.Largeur(etat, P.Badge) + S(14)
                H.Boite(w - S(12) - ew, S(10) + L.Nom + S(4), ew, S(18), S(9), c)
                H.Texte(etat, P.Badge, w - S(12) - ew / 2, S(10) + L.Nom + S(4) + (S(18) - L.Badge) / 2, { 255, 255, 255 }, 255, 1)
                if #t.messages > (t.vu or 0) and not choisi then H.Rond(S(4), h / 2, S(3), C.Faim) end
            end
            M.LierLigneJoueur(b, t.joueurSid, t.joueurNom)
            if t.statut == "pris" then
                local ew = H.Largeur(t.staffNom, P.Badge) + S(14)
                M.LienJoueur(b, b:GetWide() - S(12) - ew, S(10) + L.Nom + S(4), ew, S(18), t.staffSid, t.staffNom)
            end
            b.DoClick = function() T.choisi = t.id T.RafraichirPage() end
            y = y + S(66)
        end
    end

    local function detail()
        if not IsValid(droite) then return end
        droite:Clear()
        local t = T.choisi and T.liste[T.choisi]
        local w, h = droite:GetSize()
        local pad = S(24)
        if not t then
            droite.Paint = function(_, pw) H.Texte("Choisis un ticket dans la liste.", P.Texte, pw / 2, S(90), C.TexteGris, 255, 1) end
            return
        end
        M.LienJoueur(droite, pad, S(18) + L.Titre + S(4), H.Largeur(t.joueurNom, P.Texte), L.Texte, t.joueurSid, t.joueurNom)
        droite.Paint = function(_, pw)
            H.Texte("Ticket #" .. t.id .. " · " .. (cfg.Tickets.Categories[t.categorie] or "?"), P.Titre, pad, S(18), C.Texte)
            H.Texte(t.joueurNom .. "  ·  ouvert il y a " .. age(t.cree) .. (IsValid(t.joueur) and "" or "  ·  joueur déconnecté"),
                P.Texte, pad, S(18) + L.Titre + S(4), C.TexteGris)
        end
        -- actions
        local x, y = pad, S(18) + L.Titre + S(4) + L.Texte + S(12)
        local function ajouter(label, icone, couleur, fn)
            local b = petitBouton(droite, label, icone, couleur, fn)
            if x + b:GetWide() > w - pad then x, y = pad, y + S(38) end
            b:SetPos(x, y)
            x = x + b:GetWide() + S(6)
        end
        ajouter("Options", "file", nil, function() M.OptionsTicket(t) end)
        local mienStaff = t.staffSid == moiSid()
        if t.statut == "ouvert" or (not mienStaff and LPMod.Peut(LocalPlayer(), A.stats)) then
            ajouter("Prendre en charge", "check", C.Vert, function() action(t.id, 1) end)
        elseif mienStaff then
            ajouter("Relâcher", "back", nil, function() action(t.id, 3) end)
        end
        if LPMod.Peut(LocalPlayer(), A.metier) then
            ajouter("Métier", "job", nil, function() T.ChoisirMetier(t) end)
        end
        ajouter("Retour du ticket", "back", nil, function() T.Retours(t) end)
        if IsValid(t.joueur) then
            local function act(id, label, icone)
                local def = LPMod.ActionsParId[id]
                if def and LPMod.Peut(LocalPlayer(), def.acces) then ajouter(label, icone, nil, function() M.Executer(def, t.joueur) end) end
            end
            if LPMod.Peut(LocalPlayer(), "ulx goto") then
                ajouter("Aller vers", "arrow", nil, function() action(t.id, 6) M.Fermer() end)
            end
            if LPMod.Peut(LocalPlayer(), "ulx bring") then
                ajouter("Ramener", "back", nil, function()
                    if not IsValid(t.joueur) then return end
                    net.Start("LPMod.TicketAction")
                    net.WriteUInt(t.id, 32) net.WriteUInt(10, 4) net.WriteEntity(t.joueur)
                    net.SendToServer()
                end)
            end
            act("revive", "Réanimer", "health")
            act("spectate", "Observer", "eye")
            if LPMod.PeutZoneTicket(LocalPlayer(), t) then
                ajouter("Zone admin", "admin", nil, function() T.ZoneAdmin(t) end)
            end
            ajouter("Fiche staff", "admin", nil, function() M.OuvrirSur(t.joueur) end)
        end
        y = y + S(32) + S(12)
        -- fil + réponse + fermeture
        local basH = S(40) + S(10) + S(40) + S(18)
        fil(droite, pad - S(4), y, w - pad * 2 + S(8), h - y - basH, t, true)
        local zt = zoneTexte(droite, w - pad * 2 - S(110), S(40), "Répondre au joueur…", nil, false)
        zt:SetPos(pad, h - basH)
        zt.saisie.OnEnter = function(self) envoyerMessage(t.id, self:GetValue()) self:SetText("") end
        local env = petitBouton(droite, "Envoyer", nil, C.Bouton, function() zt.saisie:OnEnter() end)
        env:SetSize(S(100), S(40)) env:SetPos(w - pad - S(100), h - basH)
        local fe = petitBouton(droite, "Clôturer le ticket", "check", { 151, 34, 49 }, function() T.Clore(t.id) end)
        fe:SetSize(w - pad * 2, S(40)) fe:SetPos(pad, h - S(18) - S(40))
    end

    T.RafraichirPage = function(id)
        if not IsValid(zone) then T.RafraichirPage = nil return end
        remplir()
        if not id or id == T.choisi then detail() end
    end
    remplir()
    detail()
end

---------------------------------------------------------------- direction : page « Statistiques »
local stats = { periode = 2, lignes = nil }
local function pageStats(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    local function demander() stats.lignes = nil net.Start("LPMod.TicketsStats") net.WriteUInt(stats.periode, 3) net.SendToServer() end
    local x = pad
    for i, nom in ipairs({ "7 jours", "30 jours", "Tout" }) do
        local b = bouton(zone)
        local bw = H.Largeur(nom, P.Bouton) + S(24)
        b:SetPos(x, S(16)) b:SetSize(bw, S(30))
        b.Paint = function(self, w, h)
            local actif = stats.periode == i
            H.Boite(0, 0, w, h, h / 2, actif and C.Bouton or (self:IsHovered() and C.Actif or C.Champ))
            H.Texte(nom, P.Bouton, w / 2, (h - L.Bouton) / 2, actif and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() stats.periode = i demander() end
        x = x + bw + S(6)
    end
    local cols = { { "Membre du staff", 0 }, { "Tickets", 0.26 }, { "Fermés", 0.35 }, { "Attente moy.", 0.44 }, { "Note moy.", 0.56 },
        { "En service", 0.70 }, { "Sanctions", 0.80 }, { "Rembours.", 0.89 } }
    local tab = vgui.Create("DScrollPanel", zone)
    tab:SetPos(pad, S(16) + S(30) + S(20) + L.Petit + S(10))
    tab:SetSize(zw - pad * 2, zh - (S(16) + S(30) + S(20) + L.Petit + S(10)) - S(14))
    M.Defilement(tab)
    local tw = tab:GetWide() - S(16)
    zone.Paint = function()
        for _, c in ipairs(cols) do H.Texte(c[1], P.Petit, pad + S(12) + tw * c[2], S(16) + S(30) + S(20), C.TexteDoux) end
    end
    function stats.remplir()
        if not IsValid(tab) then return end
        tab:Clear()
        if not stats.lignes then
            local v = vgui.Create("DPanel", tab) v:SetSize(tw, S(60))
            v.Paint = function(_, w) H.Texte("Chargement…", P.Texte, w / 2, S(24), C.TexteGris, 255, 1) end
            return
        end
        if #stats.lignes == 0 then
            local v = vgui.Create("DPanel", tab) v:SetSize(tw, S(60))
            v.Paint = function(_, w) H.Texte("Aucun ticket sur cette période.", P.Texte, w / 2, S(24), C.TexteGris, 255, 1) end
            return
        end
        for i, l in ipairs(stats.lignes) do
            local r = vgui.Create("DPanel", tab)
            r:SetPos(0, (i - 1) * S(40)) r:SetSize(tw, S(38))
            M.LienJoueur(r, S(12), (S(38) - L.Nom) / 2, H.Largeur(H.Couper(l.nom, P.Nom, tw * 0.24), P.Nom), L.Nom, l.sid, l.nom)
            r.Paint = function(_, w, h)
                if i % 2 == 1 then H.Boite(0, 0, w, h, S(8), C.Carte) end
                local y = (h - L.Texte) / 2
                local function col(k) return S(12) + w * cols[k][2] end
                H.Texte(H.Couper(l.nom, P.Nom, w * 0.24), P.Nom, S(12), (h - L.Nom) / 2, C.Texte)
                H.Texte(tostring(l.total), P.Texte, col(2), y, C.Texte)
                H.Texte(tostring(l.fermes), P.Texte, col(3), y, C.Texte)
                H.Texte(l.total > 0 and age(os.time() - l.attente) or "—", P.Texte, col(4), y, C.TexteGris)
                H.Texte(l.notes > 0 and (string.format("%.1f/5", l.note) .. " (" .. l.notes .. ")") or "—", P.Texte, col(5), y,
                    l.notes > 0 and (l.note >= 4 and C.Vert or (l.note >= 2.5 and C.Faim or C.Rouge)) or C.TexteDoux)
                H.Texte(l.service > 0 and H.Duree(l.service) or "—", P.Texte, col(6), y, C.TexteGris)
                H.Texte(tostring(l.sanctions), P.Texte, col(7), y, l.sanctions > 0 and C.Texte or C.TexteDoux)
                H.Texte(l.remb > 0 and (l.remb .. " · " .. H.Argent(l.rembValeur)) or "0", P.Texte, col(8), y, l.remb > 0 and C.Texte or C.TexteDoux)
            end
        end
    end
    stats.remplir()
    demander()
end

net.Receive("LPMod.TicketsStats", function()
    local periode = net.ReadUInt(3)
    local lignes = {}
    for _ = 1, net.ReadUInt(7) do
        lignes[#lignes + 1] = { nom = net.ReadString(), sid = net.ReadString(), total = net.ReadUInt(20), fermes = net.ReadUInt(20),
            attente = net.ReadUInt(24), note = net.ReadFloat(), notes = net.ReadUInt(20), service = net.ReadUInt(32),
            sanctions = net.ReadUInt(20), remb = net.ReadUInt(20), rembValeur = net.ReadDouble() }
    end
    if periode ~= stats.periode then return end
    stats.lignes = lignes
    if stats.remplir then stats.remplir() end
end)

---------------------------------------------------------------- enregistrement des pages du panneau
M.PagesExtra = M.PagesExtra or {}
local function enregistrerPage(def)
    for i, p in ipairs(M.PagesExtra) do if p.id == def.id then M.PagesExtra[i] = def return end end
    M.PagesExtra[#M.PagesExtra + 1] = def
end
enregistrerPage({ id = "tickets", titre = "Tickets", icone = "chat", acces = A.tickets, construire = pageTickets, badge = T.EnAttente })
enregistrerPage({ id = "stats", titre = "Statistiques", icone = "timer", acces = A.stats, construire = pageStats })

