-- oink.industries
-- lua source: addons/ark_guerre/lua/ark_guerre/cl_guerre.lua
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

if SERVER then return end

-- ============================================================================
--  /GUERRE (v2) — l'ecran et le HUD.
--
--  UNE fenetre, qui montre ce qui compte maintenant :
--   - ACCUEIL   : lancer une guerre (adversaire, entrainement ou reelle,
--                 reglages replies), guerres en cours, palmares, historique ;
--   - GUERRE    : le defi a accepter, ou les deux camps (barre des effectifs,
--                 ecart, equilibrage, rejoindre, lancer), puis le combat ;
--   - FIN       : vainqueur, MVP, statistiques de chacun.
--  Le HUD des participants tient en haut de l'ecran, sous la boussole :
--  score, temps, combattants restants (pastilles), son etat. Les autres
--  joueurs voient une ligne : guerre en preparation (rejoindre) ou en cours.
--
--  L'ecran n'invente rien : le serveur envoie l'etat et verifie chaque
--  action ; ici on cache seulement les boutons qu'on ne peut pas utiliser.
--  ARK_UI est nil quand ce fichier est lu : pris a l'ouverture. Aucun objet
--  cree dans les Paint (anneau de couleurs, textes refaits une fois par
--  seconde ou a la reception).
-- ============================================================================

ARK_GUERRE = ARK_GUERRE or {}
local G = ARK_GUERRE
local A = G.A

G.Client = G.Client or {}
local C = G.Client
C.loin = C.loin or {}

local RNDX = include("rndx.lua")
local UI
local K = ScrH() / 1080
local function S(v) return math.max(1, math.floor(v * K)) end

local floor, max, min, clamp = math.floor, math.max, math.min, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local E_DEFI, E_RASS, E_COMPTE, E_COMBAT, E_FIN = G.E_DEFI, G.E_RASSEMBLEMENT, G.E_COMPTE, G.E_COMBAT, G.E_FIN

local F_DISPLAY, F_H1, F_H2 = "ArkUI_Display", "ArkUI_H1", "ArkUI_H2"
local F_BODY, F_BODYB, F_SMALL, F_TINY = "ArkUI_Body", "ArkUI_BodyB", "ArkUI_Small", "ArkUI_Tiny"
local F_NUM, F_NUMBIG = "ArkUI_Num", "ArkUI_NumBig"

-- Le compte a rebours : une seule police a nous, nom libre (verifie).
local function Polices()
    surface.CreateFont("ArkGuerre_Compte", { font = "Chinese Rocks Rg", size = S(130), weight = 500, antialias = true, extended = true })
end
Polices()

-- Couleurs de brouillon : un anneau, chaque appel prend la suivante.
local ANNEAU, ia = {}, 0
for i = 1, 32 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 32 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end
local NOIR = Color(0, 0, 0)

local GRAD_L = Material("vgui/gradient-l")
local GRAD_R = Material("vgui/gradient-r")
local MATS = {}
local function Embleme(village)
    local chemin = G.EMBLEMES[village]
    if not chemin then return nil end
    MATS[village] = MATS[village] or Material(chemin, "smooth mips")
    return MATS[village]
end

local function Ombre(texte, police, x, y, col, ax, ay)
    SimpleText(texte, police, x + 1, y + 1, CA(NOIR, min(200, col.a or 255)), ax, ay)
    SimpleText(texte, police, x, y, col, ax, ay)
end

-- ── Le fil ──────────────────────────────────────────────────────────────────
local function Action(code, ecrire)
    net.Start(G.NET_ACTION)
        net.WriteUInt(code, G.BITS_ACTION)
        if ecrire then ecrire() end
    net.SendToServer()
end

local function ActionGuerre(code, ecrire)
    local id = C.w and C.w.id or 0
    Action(code, function()
        net.WriteUInt(id, 16)
        if ecrire then ecrire() end
    end)
end

local OuvrirFenetre, Rafraichir, FermerFenetre   -- plus bas

-- ── L'etat recu ─────────────────────────────────────────────────────────────
local function Compter(w)
    w.n, w.ng, w.actifs, w.reserve = { 0, 0 }, { { 0, 0, 0 }, { 0, 0, 0 } }, { 0, 0 }, { 0, 0 }
    for _, l in ipairs(w.lignes) do
        if l.reserve then
            w.reserve[l.camp] = w.reserve[l.camp] + 1
        else
            w.n[l.camp] = w.n[l.camp] + 1
            w.ng[l.camp][l.g] = w.ng[l.camp][l.g] + 1
            if not l.hors then w.actifs[l.camp] = w.actifs[l.camp] + 1 end
        end
    end
end

net.Receive(G.NET_ETAT, function()
    if not net.ReadBool() then
        C.w = nil
        if C.mode == "guerre" then FermerFenetre() end
        return
    end
    local now = CurTime()
    local w = { recu = now }
    w.id = net.ReadUInt(16)
    w.sorte = net.ReadString()
    w.reel = net.ReadBool()
    w.etat = net.ReadUInt(3)
    w.echeance = now + net.ReadFloat()
    w.duree = net.ReadUInt(6)
    w.renforts = net.ReadUInt(4)
    local r = net.ReadFloat()
    w.tRenforts = (r > 0) and (now + r) or nil
    w.lieu = net.ReadString()
    w.auto = net.ReadBool()
    w.camps = {}
    for c = 1, 2 do
        w.camps[c] = { nom = net.ReadString(), village = net.ReadString(), teinte = net.ReadUInt(3), score = net.ReadUInt(8) }
        w.camps[c].col = G.Teinte(w.camps[c].teinte)
        w.camps[c].NOM = string.upper(w.camps[c].nom)
    end
    w.chef = { net.ReadBool(), net.ReadBool() }
    w.staff = net.ReadBool()
    w.ouvert = net.ReadUInt(2)
    w.lignes, w.parIdx = {}, {}
    local moi = IsValid(LocalPlayer()) and LocalPlayer():EntIndex() or -1
    for i = 1, net.ReadUInt(7) do
        local l = {
            nom = net.ReadString(), idx = net.ReadUInt(G.BITS_JOUEUR), camp = net.ReadUInt(2), g = net.ReadUInt(2),
            hors = net.ReadBool(), reserve = net.ReadBool(), ko = net.ReadUInt(6), chutes = net.ReadUInt(4),
        }
        w.lignes[i] = l
        if l.idx > 0 then w.parIdx[l.idx] = l end
        if l.idx == moi then w.moi = l end
    end
    w.fil = {}
    for i = 1, net.ReadUInt(3) do
        local t, c, age = net.ReadString(), net.ReadUInt(2), net.ReadFloat()
        w.fil[i] = { texte = t, camp = c, t = now - age }
    end
    Compter(w)
    local avant = C.w
    C.w = w
    C.textes = nil
    if w.moi then C.appel = nil end
    -- les moments forts, une fois chacun
    if w.moi and (not avant or avant.id ~= w.id or avant.etat ~= w.etat) then
        if w.etat == E_COMPTE then
            surface.PlaySound("ambient/alarms/warningbell1.wav")
            C.dernierBip = nil
        elseif w.etat == E_COMBAT then
            C.flash = now + 1.8
            surface.PlaySound("ambient/alarms/warningbell1.wav")
        end
    end
    if w.moi and avant and avant.id == w.id and avant.moi and not avant.moi.hors and w.moi.hors then
        surface.PlaySound("buttons/combine_button_locked.wav")
    end
    if C.ouvrirId == w.id then
        C.ouvrirId = nil
        OuvrirFenetre("guerre")
    elseif IsValid(C.f) and C.mode == "guerre" then
        Rafraichir()
    end
end)

net.Receive(G.NET_ACCUEIL, function()
    local a = {}
    a.peutVillage = net.ReadBool()
    a.village = net.ReadString()
    a.accepteurs = net.ReadUInt(5)
    a.occupe = net.ReadBool()
    a.autreOccupe = net.ReadBool()
    a.chefEscouade = net.ReadBool()
    a.escouades = {}
    for i = 1, net.ReadUInt(5) do
        a.escouades[i] = { sid = net.ReadString(), nom = net.ReadString(), village = net.ReadString(),
                           taille = net.ReadUInt(4), occupe = net.ReadBool() }
    end
    a.enCours = {}
    local now = CurTime()
    for i = 1, net.ReadUInt(3) do
        a.enCours[i] = { id = net.ReadUInt(16), titre = net.ReadString(), reel = net.ReadBool(), etat = net.ReadUInt(3),
                         t1 = net.ReadUInt(3), t2 = net.ReadUInt(3), s1 = net.ReadUInt(8), s2 = net.ReadUInt(8),
                         echeance = now + net.ReadFloat() }
    end
    if net.ReadBool() then
        a.pal = { g = net.ReadUInt(16), v = net.ReadUInt(16), mvp = net.ReadUInt(16), ko = net.ReadUInt(16) }
    end
    a.histo = {}
    for i = 1, net.ReadUInt(4) do
        a.histo[i] = { fin = net.ReadUInt(32), sorte = net.ReadString(), reel = net.ReadBool(), camp1 = net.ReadString(),
                       camp2 = net.ReadString(), t1 = net.ReadUInt(3), t2 = net.ReadUInt(3), s1 = net.ReadUInt(8),
                       s2 = net.ReadUInt(8), gagnant = net.ReadUInt(2), mvp = net.ReadString(), mvpKo = net.ReadUInt(8),
                       duree = net.ReadUInt(16) }
    end
    C.accueil = a
    -- le choix par defaut : l'autre village si on peut, sinon une escouade
    local ch = C.choix
    if not ch then
        ch = { reel = false, duree = G.DUREE_DEFAUT, renforts = 0, lieu = "", auto = true, avance = false }
        C.choix = ch
    end
    if ch.sorte == G.SORTE_ESCOUADE then
        local encore = false
        for _, e in ipairs(a.escouades) do if e.sid == ch.cible then encore = true end end
        if not encore then ch.sorte = nil end
    end
    if not ch.sorte then
        if a.peutVillage then ch.sorte, ch.cible = G.SORTE_VILLAGE, ""
        elseif a.chefEscouade and a.escouades[1] then ch.sorte, ch.cible = G.SORTE_ESCOUADE, a.escouades[1].sid end
    end
    -- l'accueil n'arrive que sur demande (/guerre, bouton) : il remplace ce qui est affiche
    OuvrirFenetre("accueil")
end)

net.Receive(G.NET_ANNONCE, function()
    local genre = net.ReadUInt(3)
    local id = net.ReadUInt(16)
    local titre, sous, msg = net.ReadString(), net.ReadString(), net.ReadString()
    local restant = net.ReadFloat()
    local x = { id = id, nom1 = net.ReadString(), nom2 = net.ReadString() }
    x.t1, x.t2 = net.ReadUInt(3), net.ReadUInt(3)
    x.s1, x.s2 = net.ReadUInt(8), net.ReadUInt(8)
    x.fin = CurTime() + restant
    if genre == 7 then   -- /guerre : ouvrir la fenetre sur cette guerre
        if C.w and C.w.id == id then OuvrirFenetre("guerre") else C.ouvrirId = id end
        return
    end
    if genre == 6 then   -- le score, pour ceux qui regardent de loin
        if not (C.w and C.w.id == id and C.w.moi) then C.loin[id] = x end
        return
    end
    if genre == G.ANN_RASSEMBLEMENT and not (C.w and C.w.moi) then C.appel = x end
    if genre == G.ANN_DEBUT then
        if C.appel and C.appel.id == id then C.appel = nil end
        if not (C.w and C.w.id == id and C.w.moi) then C.loin[id] = x end
    end
    if genre == G.ANN_FIN or genre == G.ANN_ANNULEE then
        C.loin[id] = nil
        if C.appel and C.appel.id == id then C.appel = nil end
    end
    if titre == "" then return end
    local contreMoi = genre == G.ANN_DEFI
    if ARK_ANNONCE and ARK_ANNONCE.Push then
        ARK_ANNONCE.Push({ title = titre, subtitle = sous, message = msg, key = "guerre:" .. id, duration = 8,
            theme = contreMoi and ARK_ANNONCE.THEME_ALERTE or ARK_ANNONCE.THEME_PARCHEMIN })
    else
        chat.AddText(Color(232, 168, 72), "[Guerre] ", Color(232, 238, 246), titre .. " · " .. msg)
        surface.PlaySound("buttons/bell1.wav")
    end
end)

net.Receive(G.NET_FIN, function()
    local f = {}
    f.id = net.ReadUInt(16)
    f.sorte = net.ReadString()
    f.reel = net.ReadBool()
    f.motif = net.ReadString()
    f.gagnant = net.ReadUInt(2)
    f.duree = net.ReadFloat()
    f.camps = {}
    for c = 1, 2 do
        f.camps[c] = { nom = net.ReadString(), village = net.ReadString(), teinte = net.ReadUInt(3),
                       score = net.ReadUInt(8), effectif = net.ReadUInt(7) }
        f.camps[c].col = G.Teinte(f.camps[c].teinte)
    end
    if net.ReadBool() then
        f.mvp = { nom = net.ReadString(), camp = net.ReadUInt(2), ko = net.ReadUInt(6), chutes = net.ReadUInt(4) }
    end
    f.compte = net.ReadBool()
    f.lignes = {}
    local moi = IsValid(LocalPlayer()) and LocalPlayer():EntIndex() or -1
    for i = 1, net.ReadUInt(7) do
        local l = { nom = net.ReadString(), idx = net.ReadUInt(G.BITS_JOUEUR), camp = net.ReadUInt(2),
                    ko = net.ReadUInt(6), chutes = net.ReadUInt(4), hors = net.ReadBool() }
        f.lignes[i] = l
        if l.idx == moi then f.moi = l end
    end
    C.fin = f
    C.loin[f.id] = nil
    if f.moi then
        surface.PlaySound((f.gagnant == f.moi.camp) and "ambient/alarms/warningbell1.wav" or "buttons/bell1.wav")
    end
    if f.moi or (IsValid(C.f) and C.mode == "guerre") then OuvrirFenetre("fin") end
end)

-- ── Petites briques de l'ecran ──────────────────────────────────────────────
local function Bouton(parent, texte, style, x, y, w, h, onClick, actif)
    local b = UI.Button(parent, texte, { style = style, onClick = onClick, enabled = actif ~= false })
    b:SetPos(x, y)
    b:SetSize(w, h)
    return b
end

--- Une puce a choisir (mode, duree, renforts) : pilule, active en or.
local function Puce(parent, texte, x, y, w, h, actif, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.Hover = 0
    b.Paint = function(self, pw, ph)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        local on = actif()
        RNDX.Draw(S(8), 0, 0, pw, ph, on and CA(UI.GOLD, 255) or CA(UI.SURFACE_3, 120 + 80 * self.Hover))
        if not on then RNDX.DrawOutlined(S(8), 0, 0, pw, ph, CA(UI.BORDER, 255), 1) end
        SimpleText(texte, F_SMALL, pw * 0.5, ph * 0.5, on and CA(NOIR, 255) or UI.TEXT, TA_C, TA_C)
    end
    b.DoClick = function()
        surface.PlaySound("ui/buttonclickrelease.wav")
        onClick()
    end
    return b
end

local function Titre(parent, texte, x, y)
    local l = vgui.Create("DPanel", parent)
    l:SetPos(x, y)
    l:SetSize(S(400), S(20))
    l.Paint = function() SimpleText(texte, F_TINY, 0, S(10), UI.MUTED, TA_L, TA_C) end
    return l
end

--- Une pastille de camp : l'embleme du village, sinon un rond de sa couleur.
local function Marque(village, sorte, col, x, y, taille, alpha)
    local m = (sorte == G.SORTE_VILLAGE) and Embleme(village) or nil
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, alpha or 255)
        surface.DrawTexturedRect(x, y, taille, taille)
    else
        RNDX.Draw(taille * 0.5, x + taille * 0.2, y + taille * 0.2, taille * 0.6, taille * 0.6, CA(col, alpha or 255))
    end
end

local GROUPES_COURTS = { "BG", "TKJ", "HC" }

-- ── ACCUEIL ─────────────────────────────────────────────────────────────────
local function Defier()
    local ch = C.choix
    if not ch or not ch.sorte then return end
    Action(A.DEFIER, function()
        net.WriteString(ch.sorte)
        net.WriteString(ch.cible or "")
        net.WriteBool(ch.reel and ch.sorte ~= G.SORTE_INTERNE)
        net.WriteUInt(ch.duree, 6)
        net.WriteUInt(ch.renforts, 4)
        net.WriteString(ch.lieu or "")
        net.WriteBool(ch.auto)
    end)
end

local function ConstruireAccueil(body, bw, bh)
    local a = C.accueil
    local ch = C.choix
    local gauche = floor(bw * 0.54)
    local x2 = gauche + S(22)
    local w2 = bw - x2
    local peut = a.peutVillage or a.chefEscouade

    -- ── colonne gauche : lancer une guerre ──
    Titre(body, "LANCER UNE GUERRE", 0, 0)
    local y = S(26)
    if not peut then
        local info = vgui.Create("DPanel", body)
        info:SetPos(0, y)
        info:SetSize(gauche, S(120))
        info.Paint = function(self, w, h)
            RNDX.Draw(S(12), 0, 0, w, h, UI.SURFACE_2)
            SimpleText("Les hauts gradés lancent les guerres de village,", F_SMALL, S(16), S(30), UI.TEXT, TA_L, TA_C)
            SimpleText("les chefs d'escouade défient d'autres escouades.", F_SMALL, S(16), S(54), UI.TEXT, TA_L, TA_C)
            SimpleText("Quand une guerre se prépare, /guerre vous y inscrit.", F_SMALL, S(16), S(88), UI.MUTED, TA_L, TA_C)
        end
    else
        -- les adversaires : une carte par choix
        local cartes = {}
        if a.peutVillage then
            local autre = G.Autre(a.village)
            cartes[#cartes + 1] = { sorte = G.SORTE_VILLAGE, cible = "", titre = string.upper(autre),
                sous = a.autreOccupe and "Déjà en guerre" or (a.accepteurs > 0 and (a.accepteurs .. " haut" .. (a.accepteurs > 1 and "s" or "") .. " gradé" .. (a.accepteurs > 1 and "s" or "") .. " en ligne pour accepter") or "Aucun haut gradé en ligne"),
                village = autre, teinte = G.TEINTE_VILLAGE[autre], ok = a.accepteurs > 0 and not a.autreOccupe and not a.occupe }
            cartes[#cartes + 1] = { sorte = G.SORTE_INTERNE, cible = "", titre = "ENTRE NOUS",
                sous = a.village .. " en deux camps, équilibrés pour vous", village = a.village, teinte = 3, ok = not a.occupe }
        end
        if a.chefEscouade then
            for _, e in ipairs(a.escouades) do
                cartes[#cartes + 1] = { sorte = G.SORTE_ESCOUADE, cible = e.sid, titre = "ESCOUADE " .. string.upper(string.match(e.nom, "^(%S+)") or e.nom),
                    sous = e.occupe and "Déjà en guerre" or (e.taille .. " membre" .. (e.taille > 1 and "s" or "") .. " · " .. (e.village ~= "" and e.village or "sans village")),
                    village = e.village, teinte = G.TEINTE_VILLAGE[e.village] or 4, ok = not e.occupe, escouade = true }
            end
            if #a.escouades == 0 and not a.peutVillage then
                cartes[#cartes + 1] = { titre = "AUCUNE ESCOUADE", sous = "Aucune autre escouade en ligne", teinte = 4, ok = false }
            end
        end
        local defil = UI.Scroll(body)
        local hc = S(64)
        -- reglages ouverts : deux cartes visibles (les autres defilent), sinon quatre
        local nVisible = min(#cartes, ch.avance and 2 or 4)
        defil:SetPos(0, y)
        defil:SetSize(gauche, nVisible * (hc + S(8)))
        for _, k in ipairs(cartes) do
            local b = vgui.Create("DButton", defil)
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, S(4), S(8))
            b:SetTall(hc)
            b.Hover = 0
            local col = G.Teinte(k.teinte)
            b.Paint = function(self, w, h)
                self.Hover = UI.Approach(self.Hover, (self:IsHovered() and k.ok) and 1 or 0, FrameTime(), 14)
                local sel = k.sorte ~= nil and ch.sorte == k.sorte and (ch.cible or "") == k.cible
                RNDX.Draw(S(12), 0, 0, w, h, CA(sel and UI.SURFACE_3 or UI.SURFACE_2, 255))
                if sel then RNDX.DrawOutlined(S(12), 0, 0, w, h, CA(UI.GOLD, 255), 2)
                elseif self.Hover > 0.01 then RNDX.DrawOutlined(S(12), 0, 0, w, h, CA(UI.BORDER_2, 255 * self.Hover), 1) end
                Marque(k.village, k.escouade and G.SORTE_ESCOUADE or (k.sorte == G.SORTE_VILLAGE and G.SORTE_VILLAGE or "x"),
                    col, S(14), floor((h - S(36)) / 2), S(36), k.ok and 255 or 90)
                SimpleText(k.titre, F_H2, S(64), S(22), k.ok and UI.TEXT or UI.DIM, TA_L, TA_C)
                SimpleText(k.sous, F_TINY, S(64), S(44), k.ok and UI.MUTED or UI.DIM, TA_L, TA_C)
            end
            b.DoClick = function()
                if not k.ok or not k.sorte then surface.PlaySound("common/wpn_denyselect.wav") return end
                surface.PlaySound("ui/buttonclickrelease.wav")
                ch.sorte, ch.cible = k.sorte, k.cible
                if k.sorte == G.SORTE_INTERNE then ch.reel = false end
            end
        end
        y = y + nVisible * (hc + S(8)) + S(6)

        -- entrainement ou reelle
        Titre(body, "MODE", 0, y)
        y = y + S(24)
        local pw = floor((gauche - S(8)) / 2)
        Puce(body, "Entraînement", 0, y, pw, S(36), function() return not ch.reel end, function() ch.reel = false end)
        Puce(body, "Guerre réelle", pw + S(8), y, pw, S(36), function() return ch.reel end, function()
            if ch.sorte == G.SORTE_INTERNE then surface.PlaySound("common/wpn_denyselect.wav") return end
            ch.reel = true
        end)
        y = y + S(42)
        local expl = vgui.Create("DPanel", body)
        expl:SetPos(0, y)
        expl:SetSize(gauche, S(22))
        expl.Paint = function()
            local t = ch.reel and "Mort et perte d'équipement normales. Le score est tenu."
                or "Personne ne meurt, rien ne se perd : on tombe, on se relève hors combat."
            SimpleText(t, F_TINY, 0, S(11), ch.reel and UI.DANGER or UI.MUTED, TA_L, TA_C)
        end
        y = y + S(30)

        -- reglages replies
        local reg = vgui.Create("DButton", body)
        reg:SetText("")
        reg:SetPos(0, y)
        reg:SetSize(gauche, S(24))
        reg.Paint = function(self, w, h)
            local t = (ch.avance and "▾ " or "▸ ") .. "Réglages : " .. ch.duree .. " min"
                .. (ch.renforts > 0 and (" · renforts HC à " .. ch.renforts .. " min") or "")
                .. ((ch.lieu or "") ~= "" and (" · " .. ch.lieu) or " · sur place")
                .. (ch.auto and "" or " · sans équilibrage")
            SimpleText(t, F_SMALL, 0, h * 0.5, self:IsHovered() and UI.TEXT or UI.MUTED, TA_L, TA_C)
        end
        reg.DoClick = function()
            ch.avance = not ch.avance
            surface.PlaySound("ui/buttonclickrelease.wav")
            C.sig = nil
            Rafraichir()
        end
        y = y + S(30)
        if ch.avance then
            local function Ligne(label, valeurs, cle, suffixe)
                local l = vgui.Create("DPanel", body)
                l:SetPos(0, y)
                l:SetSize(S(120), S(30))
                l.Paint = function() SimpleText(label, F_TINY, 0, S(15), UI.MUTED, TA_L, TA_C) end
                local px = S(120)
                for _, v in ipairs(valeurs) do
                    Puce(body, (v == 0 and cle == "renforts") and "ensemble" or (v .. suffixe), px, y, S(74), S(28),
                        function() return ch[cle] == v end, function() ch[cle] = v end)
                    px = px + S(80)
                end
                y = y + S(34)
            end
            Ligne("Durée", G.DUREES, "duree", " min")
            Ligne("Renforts HC", G.RENFORTS, "renforts", " min")
            local l = vgui.Create("DPanel", body)
            l:SetPos(0, y)
            l:SetSize(S(120), S(30))
            l.Paint = function() SimpleText("Lieu", F_TINY, 0, S(15), UI.MUTED, TA_L, TA_C) end
            local cb = vgui.Create("DComboBox", body)
            cb:SetPos(S(120), y)
            cb:SetSize(S(314), S(28))
            cb:SetValue((ch.lieu or "") ~= "" and ch.lieu or "Sur place")
            cb:AddChoice("Sur place", "")
            for _, lieu in ipairs(G.Lieux()) do cb:AddChoice(lieu.nom, lieu.nom) end
            cb.OnSelect = function(_, _, _, v) ch.lieu = v or "" end
            y = y + S(34)
            local le = vgui.Create("DPanel", body)
            le:SetPos(0, y)
            le:SetSize(S(120), S(30))
            le.Paint = function() SimpleText("Équilibre", F_TINY, 0, S(15), UI.MUTED, TA_L, TA_C) end
            Puce(body, "au lancement", S(120), y, S(154), S(28), function() return ch.auto end, function() ch.auto = true end)
            Puce(body, "à la main", S(280), y, S(154), S(28), function() return not ch.auto end, function() ch.auto = false end)
            y = y + S(36)
        end

        -- le bouton
        local texte = "CHOISISSEZ UN ADVERSAIRE"
        if ch.sorte == G.SORTE_VILLAGE then texte = "DÉFIER " .. string.upper(G.Autre(a.village))
        elseif ch.sorte == G.SORTE_INTERNE then texte = "OUVRIR LE RASSEMBLEMENT"
        elseif ch.sorte == G.SORTE_ESCOUADE then texte = "DÉFIER L'ESCOUADE" end
        Bouton(body, texte, "primary", 0, bh - S(48), gauche, S(48), Defier, ch.sorte ~= nil)
    end

    -- ── colonne droite : en cours, palmares, historique ──
    local y2 = 0
    if #a.enCours > 0 then
        Titre(body, "EN COURS", x2, y2)
        y2 = y2 + S(24)
        for _, x in ipairs(a.enCours) do
            local r = vgui.Create("DPanel", body)
            r:SetPos(x2, y2)
            r:SetSize(w2, S(40))
            r.Paint = function(self, w, h)
                RNDX.Draw(S(10), 0, 0, w, h, UI.SURFACE_2)
                RNDX.Draw(S(2), 0, S(8), S(3), h - S(16), CA(G.Teinte(x.t1), 255))
                SimpleText(UI.Clip(x.titre, F_SMALL, w - S(120)), F_SMALL, S(14), h * 0.5, UI.TEXT, TA_L, TA_C)
                local d = (x.etat == E_COMBAT) and (x.s1 .. " - " .. x.s2) or G.NOMS_ETATS[x.etat] or ""
                SimpleText(d, F_SMALL, w - S(12), h * 0.5, x.etat == E_COMBAT and UI.GOLD or UI.MUTED, TA_R, TA_C)
            end
            y2 = y2 + S(46)
        end
        y2 = y2 + S(6)
    end

    Titre(body, "VOTRE PALMARÈS", x2, y2)
    y2 = y2 + S(24)
    local pal = vgui.Create("DPanel", body)
    pal:SetPos(x2, y2)
    pal:SetSize(w2, S(66))
    local stats = { { "GUERRES", "g" }, { "VICTOIRES", "v" }, { "MVP", "mvp" }, { "KO", "ko" } }
    pal.Paint = function(self, w, h)
        RNDX.Draw(S(12), 0, 0, w, h, UI.SURFACE_2)
        local cw = w / 4
        for i, s in ipairs(stats) do
            local v = a.pal and a.pal[s[2]] or nil
            SimpleText(v and tostring(v) or "-", F_NUM, cw * (i - 0.5), S(26), (s[2] == "mvp" and v and v > 0) and UI.GOLD or UI.TEXT, TA_C, TA_C)
            SimpleText(s[1], F_TINY, cw * (i - 0.5), S(52), UI.MUTED, TA_C, TA_C)
        end
    end
    y2 = y2 + S(78)

    Titre(body, "DERNIÈRES GUERRES", x2, y2)
    y2 = y2 + S(24)
    local hl = UI.Scroll(body)
    hl:SetPos(x2, y2)
    hl:SetSize(w2, bh - y2)
    if #a.histo == 0 then
        local v = vgui.Create("DPanel", hl)
        v:Dock(TOP)
        v:SetTall(S(60))
        v.Paint = function(self, w, h)
            RNDX.Draw(S(10), 0, 0, w, h, CA(UI.SURFACE_2, 160))
            SimpleText("Aucune guerre pour l'instant.", F_SMALL, w * 0.5, h * 0.5 - S(8), UI.MUTED, TA_C, TA_C)
            SimpleText("La première écrira l'histoire.", F_TINY, w * 0.5, h * 0.5 + S(12), UI.DIM, TA_C, TA_C)
        end
    end
    for _, x in ipairs(a.histo) do
        local r = vgui.Create("DPanel", hl)
        r:Dock(TOP)
        r:DockMargin(0, 0, S(4), S(6))
        r:SetTall(S(52))
        local date = os.date("%d/%m %H:%M", x.fin)
        local c1, c2 = G.Teinte(x.t1), G.Teinte(x.t2)
        r.Paint = function(self, w, h)
            RNDX.Draw(S(10), 0, 0, w, h, UI.SURFACE_2)
            local g1, g2 = x.gagnant == 1, x.gagnant == 2
            SimpleText(x.camp1, F_BODYB, S(12), S(17), g1 and c1 or UI.MUTED, TA_L, TA_C)
            SimpleText(x.s1 .. " - " .. x.s2, F_BODYB, w * 0.5, S(17), UI.TEXT, TA_C, TA_C)
            SimpleText(x.camp2, F_BODYB, w - S(12), S(17), g2 and c2 or UI.MUTED, TA_R, TA_C)
            local bas = date .. " · " .. G.TexteMode(x.reel) .. (x.mvp ~= "" and (" · MVP " .. x.mvp) or "")
            SimpleText(UI.Clip(bas, F_TINY, w - S(24)), F_TINY, S(12), S(38), UI.DIM, TA_L, TA_C)
        end
    end
end

-- ── GUERRE ──────────────────────────────────────────────────────────────────
local function TexteEtat(w, now)
    local reste = G.TexteDuree(w.echeance - now)
    if w.etat == E_DEFI then return ((w.chef[2] and not w.chef[1]) and "Défi reçu" or "Défi envoyé") .. " · réponse sous " .. reste end
    if w.etat == E_RASS then return "Rassemblement · " .. reste .. " pour lancer" end
    if w.etat == E_COMPTE then return "Départ dans " .. math.ceil(max(0, w.echeance - now)) end
    if w.etat == E_COMBAT then return "Combat · " .. reste end
    return "Terminée"
end

--- La barre des effectifs : A contre B, d'un coup d'oeil, et l'ecart.
local function PeindreBalance(self, pw, ph)
    local w = C.w
    if not w then return end
    RNDX.Draw(S(12), 0, 0, pw, ph, UI.SURFACE_2)
    local n1, n2 = w.n[1], w.n[2]
    local combat = w.etat == E_COMBAT
    if combat then n1, n2 = w.actifs[1], w.actifs[2] end
    local tot = max(1, n1 + n2)
    local bx, by, bwid, bh = S(70), S(14), pw - S(140), S(14)
    local split = floor(bwid * ((n1 + n2 == 0) and 0.5 or (n1 / tot)))
    RNDX.Draw(S(7), bx, by, bwid, bh, CA(UI.INPUT, 255))
    if n1 > 0 then RNDX.Draw(S(7), bx, by, split, bh, CA(w.camps[1].col, 235), (n2 > 0) and (RNDX.NO_TR + RNDX.NO_BR) or nil) end
    if n2 > 0 then RNDX.Draw(S(7), bx + split, by, bwid - split, bh, CA(w.camps[2].col, 235), (n1 > 0) and (RNDX.NO_TL + RNDX.NO_BL) or nil) end
    Ombre(tostring(n1), F_NUM, S(16), by + bh * 0.5, CA(w.camps[1].col, 255), TA_L, TA_C)
    Ombre(tostring(n2), F_NUM, pw - S(16), by + bh * 0.5, CA(w.camps[2].col, 255), TA_R, TA_C)
    -- par groupe de rang
    local y = by + bh + S(20)
    local t1 = string.format("BG %d · TKJ %d · HC %d", w.ng[1][1], w.ng[1][2], w.ng[1][3])
    local t2 = string.format("BG %d · TKJ %d · HC %d", w.ng[2][1], w.ng[2][2], w.ng[2][3])
    SimpleText(t1, F_TINY, bx, y, UI.MUTED, TA_L, TA_C)
    SimpleText(t2, F_TINY, bx + bwid, y, UI.MUTED, TA_R, TA_C)
    -- l'ecart, ou l'egalite
    local msg, col
    if combat then
        msg, col = "combattants debout", UI.MUTED
    elseif n1 == n2 and n1 > 0 then
        msg, col = "Effectifs égaux", UI.SUCCESS
    elseif n1 ~= n2 then
        local grand = n1 > n2 and 1 or 2
        msg = "Écart : +" .. math.abs(n1 - n2) .. " " .. w.camps[grand].nom
        col = UI.WARN
    else
        msg, col = "En attente des premiers inscrits", UI.MUTED
    end
    SimpleText(msg, F_SMALL, pw * 0.5, y, col, TA_C, TA_C)
end

local function MenuLigne(l)
    local w = C.w
    if not w or not (w.chef[1] or w.chef[2] or w.staff) or l.idx == 0 then return end
    if w.etat < E_RASS or w.etat > E_COMBAT then return end
    local cible = Entity(l.idx)
    if not IsValid(cible) then return end
    local m = DermaMenu()
    local function Op(op)
        ActionGuerre(A.CHANGER, function()
            net.WriteUInt(l.idx, G.BITS_JOUEUR)
            net.WriteUInt(op, 2)
        end)
    end
    if w.sorte == G.SORTE_INTERNE and (w.chef[1] or w.staff) and (w.etat ~= E_COMBAT or LocalPlayer():IsSuperAdmin()) then
        m:AddOption("Changer de camp", function() Op(1) end)
    end
    if w.chef[l.camp] or w.staff then
        if l.reserve or w.etat ~= E_COMBAT then
            m:AddOption(l.reserve and "Remettre au combat" or "Mettre en réserve", function() Op(3) end)
        end
        if l ~= w.moi then m:AddOption("Retirer de la guerre", function() Op(2) end) end
    end
    m:Open()
end

local function Colonne(body, x, y, cw, ch, camp)
    local w = C.w
    local col = w.camps[camp].col
    local entete = vgui.Create("DPanel", body)
    entete:SetPos(x, y)
    entete:SetSize(cw, S(30))
    entete.Paint = function(self, pw, ph)
        local ww = C.w
        if not ww then return end
        RNDX.Draw(S(2), 0, ph - S(2), pw, S(2), CA(col, 200))
        SimpleText(ww.camps[camp].NOM, F_H2, 0, ph * 0.45, col, TA_L, TA_C)
        local r = ww.reserve[camp]
        local t = ww.n[camp] .. " combattant" .. (ww.n[camp] > 1 and "s" or "") .. (r > 0 and (" · " .. r .. " en réserve") or "")
        if ww.etat == E_COMBAT then t = ww.actifs[camp] .. " debout · " .. ww.camps[camp].score .. " KO" end
        SimpleText(t, F_TINY, pw, ph * 0.45, UI.MUTED, TA_R, TA_C)
    end
    local liste = UI.Scroll(body)
    liste:SetPos(x, y + S(36))
    liste:SetSize(cw, ch - S(36))
    local n = 0
    for _, l in ipairs(w.lignes) do
        if l.camp == camp then
            n = n + 1
            local r = vgui.Create("DButton", liste)
            r:SetText("")
            r:Dock(TOP)
            r:DockMargin(0, 0, S(4), S(4))
            r:SetTall(S(30))
            r.Hover = 0
            local estMoi = l == w.moi
            r.Paint = function(self, pw, ph)
                self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
                RNDX.Draw(S(8), 0, 0, pw, ph, CA(estMoi and UI.SURFACE_3 or UI.SURFACE_2, 200 + 55 * self.Hover))
                if estMoi then RNDX.Draw(S(2), 0, S(6), S(3), ph - S(12), CA(UI.GOLD, 255)) end
                local a = (l.hors or l.reserve) and 120 or 255
                SimpleText(GROUPES_COURTS[l.g] or "BG", F_TINY, S(12), ph * 0.5, CA(l.g == 3 and UI.GOLD or UI.MUTED, a), TA_L, TA_C)
                SimpleText(UI.Clip(l.nom, F_SMALL, pw - S(150)), F_SMALL, S(48), ph * 0.5, CA(UI.TEXT, a), TA_L, TA_C)
                local etat
                if l.reserve then etat = "réserve"
                elseif l.idx == 0 then etat = "absent"
                elseif l.hors then etat = "hors combat" end
                if etat then SimpleText(etat, F_TINY, pw - S(12), ph * 0.5, CA(l.hors and UI.DANGER or UI.DIM, 220), TA_R, TA_C)
                elseif l.ko > 0 then SimpleText(l.ko .. " KO", F_SMALL, pw - S(12), ph * 0.5, UI.GOLD, TA_R, TA_C) end
            end
            r.DoRightClick = function() MenuLigne(l) end
            r.DoClick = function() MenuLigne(l) end
        end
    end
    if n == 0 then
        local v = vgui.Create("DPanel", liste)
        v:Dock(TOP)
        v:SetTall(S(40))
        v.Paint = function(self, pw, ph)
            SimpleText("Personne pour l'instant", F_SMALL, pw * 0.5, ph * 0.5, UI.DIM, TA_C, TA_C)
        end
    end
end

local function ConstruireDefi(body, bw, bh)
    local w = C.w
    local recoit = w.chef[2] and not w.chef[1]
    local p = vgui.Create("DPanel", body)
    p:SetPos(0, S(110))
    p:SetSize(bw, S(220))
    p.Paint = function(self, pw, ph)
        local ww = C.w
        if not ww then return end
        RNDX.Draw(S(14), 0, 0, pw, ph, UI.SURFACE_2)
        local t1 = recoit and (ww.camps[1].NOM .. " VOUS DÉFIE") or ("DÉFI ENVOYÉ À " .. ww.camps[2].NOM)
        SimpleText(t1, F_H1, pw * 0.5, S(44), UI.TEXT, TA_C, TA_C)
        local r = G.TexteMode(ww.reel) .. " · " .. ww.duree .. " min" .. (ww.renforts > 0 and (" · renforts HC à " .. ww.renforts .. " min") or "")
            .. (ww.lieu ~= "" and (" · " .. ww.lieu) or " · sur place")
        SimpleText(r, F_BODY, pw * 0.5, S(84), ww.reel and UI.DANGER or UI.GOLD, TA_C, TA_C)
        SimpleText(ww.reel and "Mort et perte d'équipement normales." or "Personne ne meurt, rien ne se perd.", F_SMALL, pw * 0.5, S(114), UI.MUTED, TA_C, TA_C)
        local reste = G.TexteDuree(ww.echeance - CurTime())
        SimpleText((recoit and "Réponse attendue sous " or "En attente de la réponse · ") .. reste, F_SMALL, pw * 0.5, S(150), UI.DIM, TA_C, TA_C)
    end
    if recoit then
        local bwid = S(220)
        Bouton(body, "ACCEPTER", "primary", floor(bw * 0.5) - bwid - S(6), S(350), bwid, S(48), function()
            ActionGuerre(A.REPONDRE, function() net.WriteBool(true) end)
        end)
        Bouton(body, "REFUSER", "ghost", floor(bw * 0.5) + S(6), S(350), bwid, S(48), function()
            ActionGuerre(A.REPONDRE, function() net.WriteBool(false) end)
        end)
    else
        Bouton(body, "ANNULER LE DÉFI", "ghost", floor(bw * 0.5) - S(130), S(350), S(260), S(44), function()
            ActionGuerre(A.ANNULER)
        end)
    end
end

local function ConstruireGuerre(body, bw, bh)
    local w = C.w
    -- l'entete : les deux camps, le score, l'etat
    local tete = vgui.Create("DPanel", body)
    tete:SetPos(0, 0)
    tete:SetSize(bw, S(96))
    tete.Paint = function(self, pw, ph)
        local ww = C.w
        if not ww then return end
        local now = CurTime()
        for c = 1, 2 do
            local k = ww.camps[c]
            local gx = (c == 1) and 0 or (pw - S(64))
            Marque(k.village, ww.sorte, k.col, gx, S(8), S(64))
            local tx = (c == 1) and S(78) or (pw - S(78))
            SimpleText(k.NOM, F_H1, tx, S(28), k.col, c == 1 and TA_L or TA_R, TA_C)
            local sous = (ww.sorte == G.SORTE_INTERNE) and k.village or (c == 1 and "Lance le défi" or "Défié")
            SimpleText(sous, F_TINY, tx, S(56), UI.DIM, c == 1 and TA_L or TA_R, TA_C)
        end
        if ww.etat >= E_COMPTE then
            Ombre(ww.camps[1].score .. "  -  " .. ww.camps[2].score, F_NUMBIG, pw * 0.5, S(32), UI.TEXT, TA_C, TA_C)
        else
            SimpleText("CONTRE", F_H2, pw * 0.5, S(32), UI.DIM, TA_C, TA_C)
        end
        local mode = G.TexteMode(ww.reel)
        SimpleText(mode .. " · " .. TexteEtat(ww, now), F_SMALL, pw * 0.5, S(72), ww.reel and UI.DANGER or UI.GOLD, TA_C, TA_C)
    end
    if w.etat == E_DEFI then
        ConstruireDefi(body, bw, bh)
        return
    end
    -- la balance des effectifs
    local bal = vgui.Create("DPanel", body)
    bal:SetPos(0, S(106))
    bal:SetSize(bw, S(64))
    bal.Paint = PeindreBalance
    -- les deux camps
    local yl = S(180)
    local hl = bh - yl - S(62)
    local cw = floor((bw - S(20)) / 2)
    Colonne(body, 0, yl, cw, hl, 1)
    Colonne(body, cw + S(20), yl, cw, hl, 2)

    -- en bas : ce qu'on peut faire maintenant
    local yb = bh - S(48)
    local droite = bw
    local function ADroite(texte, style, larg, fn, actif)
        droite = droite - larg
        Bouton(body, texte, style, droite, yb, larg, S(48), fn, actif)
        droite = droite - S(10)
    end
    local chef = w.chef[1] or w.chef[2]
    if w.etat == E_RASS then
        if w.chef[1] then
            ADroite("LANCER LA GUERRE", "primary", S(250), function() ActionGuerre(A.LANCER) end, w.n[1] > 0 and w.n[2] > 0)
        end
        if chef and w.n[1] ~= w.n[2] then
            ADroite("ÉQUILIBRER", "ghost", S(170), function() ActionGuerre(A.EQUILIBRER) end)
        end
        if w.moi then
            ADroite("QUITTER", "ghost", S(130), function() ActionGuerre(A.QUITTER) end)
            -- entre nous : chacun peut passer dans l'autre camp jusqu'au compte a rebours
            -- (le chef a deja « Changer de camp » sur chaque ligne, et plus de place en bas)
            if w.sorte == G.SORTE_INTERNE and not w.chef[1] then
                local autre = 3 - w.moi.camp
                ADroite("PASSER CHEZ " .. w.camps[autre].NOM, "ghost", S(230), function()
                    ActionGuerre(A.CHANGER, function()
                        net.WriteUInt(LocalPlayer():EntIndex(), G.BITS_JOUEUR)
                        net.WriteUInt(1, 2)
                    end)
                end)
            end
        elseif w.ouvert == 3 and not w.chef[1] then
            -- entre nous : on choisit son camp (le serveur ne le change plus a l'equilibrage)
            for c = 2, 1, -1 do
                ADroite("REJOINDRE " .. w.camps[c].NOM, "primary", S(220), function()
                    ActionGuerre(A.REJOINDRE, function() net.WriteUInt(c, 2) end)
                end)
            end
        elseif w.ouvert > 0 then
            local nomCamp = (w.ouvert == 3) and "UN CAMP" or w.camps[w.ouvert].NOM
            ADroite("REJOINDRE " .. nomCamp, "primary", S(280), function()
                ActionGuerre(A.REJOINDRE, function() net.WriteUInt(0, 2) end)
            end)
        end
        if chef then
            ADroite(w.chef[1] and "ANNULER" or "SE RETIRER", "danger", S(140), function()
                UI.Confirm({ title = "Annuler la guerre ?", text = "Tous les inscrits sont prévenus.", confirm = "ANNULER", danger = true,
                    onConfirm = function() ActionGuerre(A.ANNULER) end })
            end)
        end
    elseif w.etat == E_COMBAT and chef and w.sorte ~= G.SORTE_INTERNE then
        ADroite("ABANDONNER", "danger", S(170), function()
            UI.Confirm({ title = "Abandonner ?", text = "Votre camp perd la guerre.", confirm = "ABANDONNER", danger = true,
                onConfirm = function() ActionGuerre(A.ANNULER) end })
        end)
    elseif w.etat == E_COMBAT and chef then
        ADroite("ARRÊTER", "danger", S(140), function()
            UI.Confirm({ title = "Arrêter l'entraînement ?", text = "Le score actuel décide.", confirm = "ARRÊTER", danger = true,
                onConfirm = function() ActionGuerre(A.ANNULER) end })
        end)
    end
    if w.staff and not chef and w.etat < E_FIN then
        ADroite("ARRÊTER (STAFF)", "danger", S(210), function()
            UI.Confirm({ title = "Arrêter cette guerre ?", text = "Avant le combat : annulée. Pendant : le score décide.",
                confirm = "ARRÊTER", danger = true, onConfirm = function() ActionGuerre(A.ANNULER) end })
        end)
    end
    -- a gauche : une phrase qui dit ou on en est
    local info = vgui.Create("DPanel", body)
    info:SetPos(0, yb)
    info:SetSize(max(S(100), droite), S(48))
    info.Paint = function(self, pw, ph)
        local ww = C.w
        if not ww then return end
        local t
        if ww.etat == E_RASS then
            if ww.moi then t = ww.moi.reserve and "Vous êtes en réserve." or ("Inscrit avec " .. ww.camps[ww.moi.camp].nom .. ".")
            elseif ww.ouvert == 0 then t = "Inscriptions réservées aux deux groupes." end
            if ww.chef[1] then t = (t and (t .. " ") or "") .. (ww.auto and (ww.sorte == G.SORTE_INTERNE and "Équilibrage au lancement, camps choisis gardés." or "Équilibrage au lancement.") or "") end
        elseif ww.etat == E_COMPTE then t = "Placez-vous : le combat commence."
        elseif ww.etat == E_COMBAT then
            if ww.moi and ww.moi.hors then t = "Hors combat : vous suivez la fin de la guerre."
            elseif ww.moi then t = "Un KO vous met hors combat jusqu'à la fin." end
        end
        if t then SimpleText(UI.Clip(t, F_SMALL, pw - S(8)), F_SMALL, 0, ph * 0.5, UI.MUTED, TA_L, TA_C) end
    end
end

-- ── FIN ─────────────────────────────────────────────────────────────────────
local function ConstruireFin(body, bw, bh)
    local f = C.fin
    local tete = vgui.Create("DPanel", body)
    tete:SetPos(0, 0)
    tete:SetSize(bw, S(150))
    local titre = (f.gagnant == 0) and "ÉGALITÉ" or ("VICTOIRE : " .. string.upper(f.camps[f.gagnant].nom))
    local colT = (f.gagnant == 0) and UI.TEXT or f.camps[f.gagnant].col
    local sous = G.TexteMode(f.reel) .. " · " .. G.TexteDuree(f.duree) .. " de combat · "
        .. f.camps[1].effectif .. " contre " .. f.camps[2].effectif .. " · " .. f.motif
    local monBilan
    if f.moi then
        monBilan = ((f.gagnant == f.moi.camp) and "Victoire" or (f.gagnant == 0 and "Égalité" or "Défaite"))
            .. " · " .. f.moi.ko .. " KO · " .. f.moi.chutes .. " chute" .. (f.moi.chutes > 1 and "s" or "")
            .. (f.compte and " · compté au palmarès" or "")
    end
    tete.Paint = function(self, pw, ph)
        Ombre(titre, F_DISPLAY, pw * 0.5, S(26), colT, TA_C, TA_C)
        SimpleText(sous, F_SMALL, pw * 0.5, S(62), UI.MUTED, TA_C, TA_C)
        for c = 1, 2 do
            local k = f.camps[c]
            local cx = pw * 0.5 + (c == 1 and -1 or 1) * S(150)
            Marque(k.village, f.sorte, k.col, cx - S(22), S(84), S(44), (f.gagnant == 0 or f.gagnant == c) and 255 or 110)
        end
        Ombre(f.camps[1].score .. "  -  " .. f.camps[2].score, F_NUMBIG, pw * 0.5, S(106), UI.TEXT, TA_C, TA_C)
        if monBilan then SimpleText(monBilan, F_SMALL, pw * 0.5, S(140), UI.GOLD, TA_C, TA_C) end
    end
    -- le MVP
    local mv = vgui.Create("DPanel", body)
    mv:SetPos(0, S(160))
    mv:SetSize(bw, S(64))
    mv.Paint = function(self, pw, ph)
        RNDX.Draw(S(12), 0, 0, pw, ph, UI.SURFACE_2)
        if not f.mvp then
            SimpleText("Pas de MVP : aucun KO.", F_BODY, pw * 0.5, ph * 0.5, UI.MUTED, TA_C, TA_C)
            return
        end
        RNDX.Draw(S(2), 0, S(10), S(3), ph - S(20), CA(UI.GOLD, 255))
        SimpleText("MVP", F_H1, S(22), ph * 0.5, UI.GOLD, TA_L, TA_C)
        SimpleText(f.mvp.nom, F_H2, S(96), ph * 0.5 - S(10), UI.TEXT, TA_L, TA_C)
        SimpleText(f.camps[f.mvp.camp].nom, F_TINY, S(96), ph * 0.5 + S(14), f.camps[f.mvp.camp].col, TA_L, TA_C)
        SimpleText(f.mvp.ko .. " KO · " .. f.mvp.chutes .. " chute" .. (f.mvp.chutes > 1 and "s" or ""), F_BODYB, pw - S(18), ph * 0.5, UI.TEXT, TA_R, TA_C)
    end
    -- les statistiques de chacun, par camp
    local cw = floor((bw - S(20)) / 2)
    for c = 1, 2 do
        local x = (c == 1) and 0 or (cw + S(20))
        local entete = vgui.Create("DPanel", body)
        entete:SetPos(x, S(236))
        entete:SetSize(cw, S(26))
        entete.Paint = function(self, pw, ph)
            RNDX.Draw(S(2), 0, ph - S(2), pw, S(2), CA(f.camps[c].col, 200))
            SimpleText(string.upper(f.camps[c].nom), F_H2, 0, ph * 0.45, f.camps[c].col, TA_L, TA_C)
            SimpleText("KO        CHUTES", F_TINY, pw - S(4), ph * 0.45, UI.MUTED, TA_R, TA_C)
        end
        local liste = UI.Scroll(body)
        liste:SetPos(x, S(268))
        liste:SetSize(cw, bh - S(268) - S(58))
        for _, l in ipairs(f.lignes) do
            if l.camp == c then
                local r = vgui.Create("DPanel", liste)
                r:Dock(TOP)
                r:DockMargin(0, 0, S(4), S(3))
                r:SetTall(S(26))
                local estMoi = l == f.moi
                r.Paint = function(self, pw, ph)
                    if estMoi then RNDX.Draw(S(6), 0, 0, pw, ph, CA(UI.GOLD, 40)) end
                    SimpleText(UI.Clip(l.nom, F_SMALL, pw - S(130)), F_SMALL, S(8), ph * 0.5, estMoi and UI.GOLD or UI.TEXT, TA_L, TA_C)
                    SimpleText(tostring(l.ko), F_BODYB, pw - S(84), ph * 0.5, l.ko > 0 and UI.TEXT or UI.DIM, TA_C, TA_C)
                    SimpleText(tostring(l.chutes), F_BODYB, pw - S(22), ph * 0.5, UI.DIM, TA_C, TA_C)
                end
            end
        end
    end
    Bouton(body, "FERMER", "ghost", bw - S(180), bh - S(48), S(180), S(48), function() FermerFenetre() end)
    Bouton(body, "HISTORIQUE", "ghost", bw - S(370), bh - S(48), S(180), S(48), function()
        C.fin = nil
        Action(A.OUVRIR)
    end)
end

-- ── La fenetre ──────────────────────────────────────────────────────────────
local function Signature()
    if C.mode == "accueil" then return "a" .. tostring(C.accueil) .. tostring(C.choix and C.choix.avance) end
    if C.mode == "fin" then return "f" .. tostring(C.fin) end
    local w = C.w
    if not w then return "vide" end
    -- la liste se refait a chaque etat recu (inscriptions, KO) : quelques dizaines de lignes
    return "g" .. tostring(w)
end

function Rafraichir()
    local f = C.f
    if not IsValid(f) then return end
    local sig = Signature()
    if sig == C.sig then return end
    C.sig = sig
    local body = f.Body
    body:Clear()
    local bw, bh = body:GetWide(), body:GetTall()
    if C.mode == "accueil" and C.accueil then
        C.opts.title = "GUERRE"
        C.opts.sub = (C.accueil.village ~= "" and C.accueil.village or "Arkaïa") .. " · défier un groupe, rejoindre, palmarès"
        ConstruireAccueil(body, bw, bh)
    elseif C.mode == "fin" and C.fin then
        C.opts.title = "FIN DE LA GUERRE"
        C.opts.sub = C.fin.camps[1].nom .. " contre " .. C.fin.camps[2].nom
        ConstruireFin(body, bw, bh)
    elseif C.mode == "guerre" and C.w then
        C.opts.title = "GUERRE"
        C.opts.sub = C.w.camps[1].nom .. " contre " .. C.w.camps[2].nom .. " · " .. G.TexteMode(C.w.reel)
        ConstruireGuerre(body, bw, bh)
    end
end

function FermerFenetre()
    if IsValid(C.f) then C.f:Remove() end
end

function OuvrirFenetre(mode)
    UI = ARK_UI
    if not (UI and UI.Frame and UI.Button and UI.Scroll) then return end
    C.mode = mode
    if IsValid(C.f) then
        C.sig = nil
        Rafraichir()
        return
    end
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    K = ScrH() / 1080
    C.opts = { title = "GUERRE", sub = " ", w = 920, h = 640, accent = UI.GOLD }
    local f = UI.Frame(C.opts)
    C.f = f
    C.sig = nil
    f.OnRemove = function(self)
        if C.f == self then
            C.f = nil
            Action(A.FERMER)
        end
    end
    -- l'ecran se tient a jour tout seul (comptes a rebours peints a chaque image)
    Rafraichir()
end

-- ── LE HUD ──────────────────────────────────────────────────────────────────
--
--  Sous la boussole, sans cadre : un voile sombre aux bords fondus, le score
--  en grand, le temps au milieu, une pastille par combattant (pleine debout,
--  vide hors combat). Textes refaits une fois par seconde.
local Y_HUD = 96

local function Voile(cx, y, demiL, h, a)
    surface.SetDrawColor(0, 0, 0, a)
    surface.SetMaterial(GRAD_R)
    surface.DrawTexturedRect(cx - demiL, y, demiL, h)
    surface.SetMaterial(GRAD_L)
    surface.DrawTexturedRect(cx, y, demiL, h)
end

local function Pastilles(w, camp, cx, y, sens)
    local d, pas = S(9), S(13)
    local i = 0
    local col = w.camps[camp].col
    for _, l in ipairs(w.lignes) do
        if l.camp == camp and not l.reserve then
            local x = cx + sens * (i * pas) - (sens < 0 and d or 0)
            if l.hors then
                RNDX.DrawOutlined(d * 0.5, x, y, d, d, CA(col, 150), 1)
            else
                RNDX.Draw(d * 0.5, x, y, d, d, CA(col, 255))
            end
            i = i + 1
            if i >= 40 then break end
        end
    end
end

local CHIFFRES = {}
for i = 1, 30 do CHIFFRES[i] = tostring(i) end

local function TextesHUD(w, now)
    local t = C.textes
    local s = floor(w.echeance - now)
    if t and t.s == s then return t end
    t = { s = s }
    t.temps = G.TexteDuree(w.echeance - now)
    t.mode = G.TexteMode(w.reel)
    t.rassTitre = "GUERRE · RASSEMBLEMENT " .. t.temps
    t.rass1 = w.camps[1].NOM .. "  " .. w.n[1]
    t.rass2 = w.n[2] .. "  " .. w.camps[2].NOM
    t.score = { tostring(w.camps[1].score), tostring(w.camps[2].score) }
    if w.moi and w.moi.g == 3 and w.tRenforts and now < w.tRenforts then
        t.statut = "VOS RENFORTS ENTRENT DANS " .. G.TexteDuree(w.tRenforts - now)
        t.statutCol = UI.GOLD
    elseif w.moi and w.moi.hors then
        t.statut = "HORS COMBAT"
        t.statutCol = UI.DANGER
    elseif w.moi and w.moi.reserve then
        t.statut = "EN RÉSERVE"
        t.statutCol = UI.MUTED
    end
    C.textes = t
    return t
end

local function HUDGuerre(w, now)
    local sw = ScrW()
    local cx = floor(sw * 0.5)
    local y = S(Y_HUD)
    local t = TextesHUD(w, now)
    if w.etat == E_RASS then
        Voile(cx, y - S(4), S(300), S(52), 150)
        Ombre(t.rassTitre, F_SMALL, cx, y + S(10), UI.GOLD, TA_C, TA_C)
        Ombre(t.rass1, F_H2, cx - S(14), y + S(32), w.camps[1].col, TA_R, TA_C)
        Ombre(t.rass2, F_H2, cx + S(14), y + S(32), w.camps[2].col, TA_L, TA_C)
        SimpleText("·", F_H2, cx, y + S(32), UI.MUTED, TA_C, TA_C)
        return
    end
    -- compte a rebours et combat : le bandeau des scores
    Voile(cx, y - S(6), S(330), S(t.statut and 82 or 66), 170)
    Ombre(t.temps, F_NUM, cx, y + S(14), (w.etat == E_COMBAT and w.echeance - now < 60) and UI.DANGER or UI.TEXT, TA_C, TA_C)
    SimpleText(t.mode, F_TINY, cx, y + S(36), w.reel and UI.DANGER or UI.MUTED, TA_C, TA_C)
    for c = 1, 2 do
        local k = w.camps[c]
        local sens = (c == 1) and -1 or 1
        local sx = cx + sens * S(58)
        Ombre(t.score[c], F_NUMBIG, sx, y + S(16), k.col, c == 1 and TA_R or TA_L, TA_C)
        Ombre(k.NOM, F_TINY, cx + sens * S(120), y + S(4), CA(k.col, 230), c == 1 and TA_R or TA_L, TA_C)
        Pastilles(w, c, cx + sens * S(58), y + S(42), sens)
        if w.moi and w.moi.camp == c then
            RNDX.Draw(S(2), (c == 1) and (sx - S(44)) or sx, y + S(56), S(44), S(2), CA(UI.GOLD, 230))
        end
    end
    if t.statut then Ombre(t.statut, F_TINY, cx, y + S(68), t.statutCol, TA_C, TA_C) end
    -- le compte a rebours
    if w.etat == E_COMPTE then
        local r = math.ceil(max(0, w.echeance - now))
        if r ~= C.dernierBip and r <= 3 and r > 0 then
            C.dernierBip = r
            surface.PlaySound("buttons/blip1.wav")
        end
        local ph = (w.echeance - now) % 1
        Ombre(CHIFFRES[r] or "", "ArkGuerre_Compte", cx, ScrH() * 0.36, CA(UI.TEXT, 120 + 135 * ph), TA_C, TA_C)
        Ombre("PLACEZ-VOUS", F_H2, cx, ScrH() * 0.36 + S(84), UI.GOLD, TA_C, TA_C)
    end
    if C.flash and now < C.flash then
        local a = clamp((C.flash - now) / 0.8, 0, 1)
        Ombre("COMBAT !", "ArkGuerre_Compte", cx, ScrH() * 0.36, CA(UI.GOLD, 255 * a), TA_C, TA_C)
    end
    -- les derniers KO, a droite sous le logo
    local fx, fy = sw - S(32), S(118)
    local n = 0
    for i = #w.fil, 1, -1 do
        local f = w.fil[i]
        local age = now - f.t
        if age < 8 and n < 4 then
            local a = clamp((8 - age) / 1.5, 0, 1) * 255
            local col = (f.camp > 0) and w.camps[f.camp].col or UI.MUTED
            Ombre(f.texte, F_SMALL, fx, fy + n * S(22), CA(col, a), TA_R, TA_C)
            n = n + 1
        end
    end
end

local function LigneLoin(texte, col, y)
    local cx = floor(ScrW() * 0.5)
    Voile(cx, y - S(12), S(260), S(26), 140)
    Ombre(texte, F_SMALL, cx, y, col, TA_C, TA_C)
end

hook.Add("HUDPaint", "ARK_Guerre_HUD", function()
    UI = UI or ARK_UI
    if not UI or not UI.GOLD then return end
    local now = CurTime()
    local w = C.w
    if w and w.moi and w.etat >= E_RASS and w.etat <= E_COMBAT then
        HUDGuerre(w, now)
        return
    end
    -- invite a rejoindre (rassemblement de son groupe)
    local y = S(Y_HUD + 8)
    local ap = C.appel
    if ap then
        if now > ap.fin then C.appel = nil
        else
            local s = floor(ap.fin - now)
            if ap.s ~= s then   -- texte refait une fois par seconde
                ap.s = s
                ap.texte = "GUERRE EN PRÉPARATION · " .. ap.nom1 .. " contre " .. ap.nom2
                    .. " · /guerre pour rejoindre · " .. G.TexteDuree(s)
            end
            LigneLoin(ap.texte, UI.GOLD, y)
            y = y + S(28)
        end
    end
    -- les guerres en cours ailleurs : une ligne de score
    for id, x in pairs(C.loin) do
        if now > x.fin + 5 then
            C.loin[id] = nil
        else
            local s = floor(x.fin - now)
            if x.s ~= s then
                x.s = s
                x.texte = "⚔ " .. x.nom1 .. "  " .. x.s1 .. " - " .. x.s2 .. "  " .. x.nom2 .. " · " .. G.TexteDuree(s)
            end
            LigneLoin(x.texte, UI.TEXT, y)
            y = y + S(28)
        end
    end
end)

-- Reperes au-dessus des tetes : les allies toujours (jusqu'a 3 500 u), les
-- adversaires seulement a vue. Un hors combat d'entrainement voit tout le
-- monde (il suit la fin de la guerre).
local vues, vuesProchain = {}, 0
hook.Add("HUDPaint", "ARK_Guerre_Reperes", function()
    local w = C.w
    if not w or not w.moi or (w.etat ~= E_COMBAT and w.etat ~= E_COMPTE) then return end
    UI = UI or ARK_UI
    if not UI then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local now = CurTime()
    local oeil = lp:EyePos()
    local toutVoir = w.moi.hors and not w.reel
    local maj = now >= vuesProchain
    if maj then vuesProchain = now + 0.3 end
    local d = S(10)
    for idx, l in pairs(w.parIdx) do
        if not l.hors and not l.reserve and l ~= w.moi then
            local e = Entity(idx)
            if IsValid(e) and e:Alive() and not e:GetNoDraw() then
                local ami = l.camp == w.moi.camp
                local dist2 = e:GetPos():DistToSqr(oeil)
                local ok = ami and dist2 < 3500 * 3500
                if not ok and (toutVoir or dist2 < 2500 * 2500) then
                    if toutVoir then
                        ok = true
                    else
                        if maj then
                            local tr = util.TraceLine({ start = oeil, endpos = e:EyePos(), filter = { lp, e }, mask = MASK_VISIBLE })
                            vues[idx] = not tr.Hit
                        end
                        ok = vues[idx] == true
                    end
                end
                if ok then
                    local p = e:EyePos()
                    p.z = p.z + 16
                    local sc = p:ToScreen()
                    if sc.visible then
                        local col = w.camps[l.camp].col
                        RNDX.Draw(d * 0.5, sc.x - d * 0.5, sc.y - d * 0.5, d, d, CA(col, ami and 230 or 255))
                        if not ami then RNDX.DrawOutlined(d * 0.5 + S(3), sc.x - d * 0.5 - S(3), sc.y - d * 0.5 - S(3), d + S(6), d + S(6), CA(col, 200), 1) end
                    end
                end
            end
        end
    end
end)

-- La balise du lieu, si un terrain a ete choisi.
local BALISE_MAT = Material("sprites/physbeam")
local HALO_MAT = Material("sprites/light_glow02_add")
local COULEUR_BALISE = Color(255, 196, 90, 230)
local lieuCache = {}
hook.Add("PostDrawTranslucentRenderables", "ARK_Guerre_Balise", function(bDepth, bSky)
    if bDepth or bSky then return end
    local w = C.w
    if not w or not w.moi or w.lieu == "" or (w.etat ~= E_COMBAT and w.etat ~= E_COMPTE) then return end
    if ARK_VueRefraction and ARK_VueRefraction() then return end
    local l = lieuCache[w.lieu]
    if l == nil then
        local x = G.Lieu(w.lieu)
        l = x and { pied = x.centre + Vector(0, 0, 40), haut = x.centre + Vector(0, 0, 3000), centre = x.centre } or false
        lieuCache[w.lieu] = l
    end
    if not l then return end
    render.SetMaterial(BALISE_MAT)
    render.DrawBeam(l.centre, l.haut, 60, 0, 1, COULEUR_BALISE)
    render.SetMaterial(HALO_MAT)
    render.DrawSprite(l.pied, 220, 220, COULEUR_BALISE)
end)

hook.Add("OnScreenSizeChanged", "ARK_Guerre_Ecran", function()
    K = ScrH() / 1080
    Polices()
    C.textes = nil
    if IsValid(C.f) then
        local mode = C.mode
        C.f:Remove()
        OuvrirFenetre(mode)
    end
end)

-- /guerre se tape dans le chat (serveur) ; la console a aussi sa commande.
concommand.Add("ark_guerre_menu", function() Action(A.OUVRIR) end)

print("[ARK GUERRE] /guerre v2 chargé (client)")

