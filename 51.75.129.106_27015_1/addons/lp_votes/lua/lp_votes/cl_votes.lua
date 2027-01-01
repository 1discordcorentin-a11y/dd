-- oink.industries
-- lua source: addons/lp_votes/lua/lp_votes/cl_votes.lua
--[[-------------------------------------------------------------------------
    lp_votes : fenêtre « Votez pour Liberty Paris » (client)
    Gauche : vote + solde de points. Droite : catalogue (argent, gilets, armes).
    Ouverte à l'arrivée (une fois en jeu et sans autre menu ouvert) et avec !voter (ou !vote, /voter).
    Le client n'affiche que ce que le serveur lui dit ; chaque achat est revérifié par le serveur.
---------------------------------------------------------------------------]]
local V = LPVotes
local C = V.Config
local K = C.Couleurs

surface.CreateFont("LPVotes.Titre",  { font = "Manrope", size = 30, weight = 800, extended = true })
surface.CreateFont("LPVotes.Grand",  { font = "Manrope", size = 52, weight = 800, extended = true })
surface.CreateFont("LPVotes.Section",{ font = "Manrope", size = 15, weight = 800, extended = true })
surface.CreateFont("LPVotes.Nom",    { font = "Manrope", size = 19, weight = 700, extended = true })
surface.CreateFont("LPVotes.Texte",  { font = "Manrope", size = 16, weight = 500, extended = true })
surface.CreateFont("LPVotes.Petit",  { font = "Manrope", size = 14, weight = 500, extended = true })
surface.CreateFont("LPVotes.Bouton", { font = "Manrope", size = 17, weight = 800, extended = true })
surface.CreateFont("LPVotes.Billet", { font = "Manrope", size = 15, weight = 800, extended = true })

V.Client = V.Client or { pret = false, points = 0, total = 0, prochain = -1, recu = 0, jeton = true, pseudo = "" }
local S = V.Client
local fenetre

local function duree(s)
    s = math.max(0, math.floor(s))
    local h, m = math.floor(s / 3600), math.floor(s % 3600 / 60)
    if h > 0 then return string.format("%d h %02d", h, m) end
    if m > 0 then return string.format("%d min", m) end
    return s .. " s"
end

local function resteVote()
    if S.prochain < 0 then return -1 end
    return math.max(0, S.prochain - (RealTime() - S.recu))
end

local function survol(pnl, a, b) return pnl:IsHovered() and b or a end

-- bouton plat arrondi
local function bouton(parent, texte, fond, couleurTexte)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte, b.Fond, b.Encre = texte, fond, couleurTexte or K.Fond
    b.Paint = function(s, w, h)
        local f = s.Fond
        if s:GetDisabled() then f = K.Carte
        elseif s:IsHovered() then f = Color(math.min(f.r + 18, 255), math.min(f.g + 18, 255), math.min(f.b + 18, 255)) end
        draw.RoundedBox(8, 0, 0, w, h, f)
        draw.SimpleText(s.Texte, "LPVotes.Bouton", w / 2, h / 2, s:GetDisabled() and K.Gris or s.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- ---------------------------------------------------------------------------
-- Icônes
-- ---------------------------------------------------------------------------
local degradeHaut = Material("vgui/gradient-u")
local degradeBas  = Material("vgui/gradient-d")
local ICONE_L, ICONE_H = 104, 60

-- fond de vignette : bleu nuit avec un léger reflet en haut, liseré doré au survol
local function fondVignette(w, h, accent, survole)
    draw.RoundedBox(8, 0, 0, w, h, K.Panneau)
    surface.SetMaterial(degradeHaut)
    surface.SetDrawColor(accent.r, accent.g, accent.b, survole and 70 or 38)
    surface.DrawTexturedRect(0, 0, w, h)
    if survole then
        surface.SetDrawColor(K.Or.r, K.Or.g, K.Or.b, 120)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
end

-- billets dessinés : 1, 2 ou 3 billets selon le montant
local function billet(x, y, w, h, a)
    draw.RoundedBox(4, x, y, w, h, Color(52, 118, 82, a))
    draw.RoundedBox(3, x + 3, y + 3, w - 6, h - 6, Color(78, 156, 108, a))
    draw.RoundedBox(h / 2 - 5, x + w / 2 - (h / 2 - 5), y + 5, (h / 2 - 5) * 2, h - 10, Color(46, 104, 72, a))
    draw.SimpleText("€", "LPVotes.Billet", x + w / 2, y + h / 2, Color(222, 240, 226, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
local function iconeArgent(pnl, art, rang)
    pnl.Paint = function(s, w, h)
        local survole = s:GetParent():IsHovered() or s:GetParent():IsChildHovered()
        fondVignette(w, h, K.Vert, survole)
        local bw, bh = 54, 28
        local n = math.Clamp(rang, 1, 3)
        local x0, y0 = w / 2 - bw / 2 - (n - 1) * 4, h / 2 - bh / 2 + (n - 1) * 3
        for i = n, 1, -1 do billet(x0 + (i - 1) * 8, y0 - (i - 1) * 6, bw, bh, i == 1 and 255 or 200) end
    end
end

-- généré depuis formes.py (repère 100 x 60) : polygones convexes, sens horaire à l'écran
local FORMES = {
    pistolet = {
        { "p", { 16, 14, 82, 14, 84, 16, 84, 25, 16, 25 } },
        { "s", { 18, 17, 80, 17, 80, 18, 18, 18 } },
        { "p", { 20, 25, 76, 25, 76, 30, 20, 30 } },
        { "p", { 22, 30, 42, 30, 36, 53, 17, 53, 16, 50 } },
        { "s", { 24, 36, 37, 36, 35, 42, 22, 42 } },
        { "p", { 44, 30, 46, 30, 48, 35, 46, 35 } },
        { "p", { 41, 37, 56, 37, 56, 39, 41, 39 } },
        { "p", { 54, 30, 56, 30, 56, 39, 54, 39 } },
    },
    pm = {
        { "p", { 4, 19, 16, 19, 16, 27, 4, 27 } },
        { "p", { 16, 16, 76, 16, 78, 18, 78, 30, 16, 30 } },
        { "s", { 22, 19, 70, 19, 70, 21, 22, 21 } },
        { "p", { 78, 21, 94, 21, 94, 26, 78, 26 } },
        { "p", { 86, 18, 89, 18, 89, 21, 86, 21 } },
        { "p", { 38, 30, 50, 30, 48, 56, 36, 56 } },
        { "s", { 39, 46, 49, 46, 48.5, 49, 38.5, 49 } },
        { "p", { 52, 30, 54, 30, 55, 35, 53, 35 } },
        { "p", { 50, 38, 62, 38, 62, 40, 50, 40 } },
        { "p", { 60, 30, 62, 30, 62, 40, 60, 40 } },
    },
    fusil = {
        { "p", { 2, 23, 22, 20, 22, 32, 4, 38, 2, 36 } },
        { "p", { 22, 18, 60, 18, 60, 30, 22, 30 } },
        { "s", { 26, 21, 56, 21, 56, 23, 26, 23 } },
        { "p", { 60, 20, 80, 20, 80, 28, 60, 28 } },
        { "s", { 63, 23, 77, 23, 77, 25, 63, 25 } },
        { "p", { 80, 22, 98, 22, 98, 25, 80, 25 } },
        { "p", { 90, 17, 92, 17, 92, 22, 90, 22 } },
        { "p", { 38, 30, 45, 30, 42, 45, 35, 45 } },
        { "p", { 48, 30, 57, 30, 60, 40, 51, 41 } },
        { "p", { 51, 41, 60, 40, 64, 50, 56, 52 } },
    },
    gilet = {
        { "p", { 27, 12, 40, 12, 46, 24, 46, 54, 27, 54 } },
        { "p", { 60, 12, 73, 12, 73, 54, 54, 54, 54, 24 } },
        { "p", { 46, 24, 54, 24, 54, 54, 46, 54 } },
        { "s", { 30, 34, 70, 34, 70, 42, 30, 42 } },
        { "a", { 36, 35, 44, 35, 44, 41, 36, 41 } },
        { "a", { 56, 35, 64, 35, 64, 41, 56, 41 } },
        { "s", { 30, 46, 70, 46, 70, 48, 30, 48 } },
    },
    gilet_lourd = {
        { "p", { 27, 12, 40, 12, 46, 24, 46, 54, 27, 54 } },
        { "p", { 60, 12, 73, 12, 73, 54, 54, 54, 54, 24 } },
        { "p", { 46, 24, 54, 24, 54, 54, 46, 54 } },
        { "p", { 19, 14, 27, 12, 27, 26, 21, 28 } },
        { "p", { 73, 12, 81, 14, 79, 28, 73, 26 } },
        { "s", { 30, 28, 70, 28, 70, 31, 30, 31 } },
        { "s", { 30, 34, 70, 34, 70, 44, 30, 44 } },
        { "a", { 33, 35, 40, 35, 40, 43, 33, 43 } },
        { "a", { 46.5, 35, 53.5, 35, 53.5, 43, 46.5, 43 } },
        { "a", { 60, 35, 67, 35, 67, 43, 60, 43 } },
        { "s", { 30, 47, 70, 47, 70, 50, 30, 50 } },
    },
}

-- couleurs des silhouettes : p = principale, s = détails sombres, a = accent
local TEINTES = {
    arme        = { p = Color(236, 229, 214), s = Color(150, 142, 128), a = Color(198, 163, 94) },
    gilet       = { p = Color(98, 103, 116),  s = Color(52, 56, 66),    a = Color(170, 174, 186) },
    gilet_lourd = { p = Color(128, 140, 72),  s = Color(80, 90, 44),    a = Color(176, 186, 120) },
}

-- icône par défaut selon la rubrique ou le type (champ « icone » de l'article pour forcer)
local function formeArticle(art)
    if art.icone then return art.icone end
    if art.type == "entite" then return (art.classe or ""):find("lourd") and "gilet_lourd" or "gilet" end
    local sec = string.lower(art.section or "")
    if sec:find("mitrailleur") then return "pm" end
    if sec:find("fusil") then return "fusil" end
    return "pistolet"
end

-- polygones mis à l'échelle une fois par taille de vignette
local cache = {}
local function polygones(nom, w, h)
    local cle = nom .. w .. "x" .. h
    if cache[cle] then return cache[cle] end
    local k = math.min((w - 10) / 100, (h - 8) / 60)
    local dx, dy = (w - 100 * k) / 2, (h - 60 * k) / 2
    local res = {}
    for _, f in ipairs(FORMES[nom] or {}) do
        local pts, c = {}, f[2]
        for i = 1, #c, 2 do pts[#pts + 1] = { x = dx + c[i] * k, y = dy + c[i + 1] * k } end
        res[#res + 1] = { f[1], pts }
    end
    cache[cle] = res
    return res
end

local function dessinerForme(nom, w, h, teintes, decalage, ombre)
    draw.NoTexture()
    for _, f in ipairs(polygones(nom, w, h)) do
        local pts = f[2]
        if decalage then
            local d = {}
            for i, p in ipairs(pts) do d[i] = { x = p.x + decalage, y = p.y + decalage } end
            pts = d
        end
        local c = ombre or teintes[f[1]] or teintes.p
        surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
        surface.DrawPoly(pts)
    end
end

local function iconeForme(pnl, art, accent)
    local nom = formeArticle(art)
    local teintes = TEINTES[nom] or TEINTES.arme
    pnl.Paint = function(s, w, h)
        local survole = s:GetParent():IsHovered() or s:GetParent():IsChildHovered()
        fondVignette(w, h, accent, survole)
        dessinerForme(nom, w, h, teintes, 2, Color(0, 0, 0, 90))     -- ombre portée
        dessinerForme(nom, w, h, teintes)
    end
end

local function iconeArticle(parent, art, rangArgent)
    local v = vgui.Create("DPanel", parent)
    v:SetPos(12, 8) v:SetSize(ICONE_L, ICONE_H)
    v:SetMouseInputEnabled(false)
    if art.type == "argent" then
        iconeArgent(v, art, rangArgent)
    elseif art.type == "arme" then
        iconeForme(v, art, K.Rouge)
    else
        iconeForme(v, art, Color(90, 130, 210))
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Catalogue
-- ---------------------------------------------------------------------------
local function remplirCatalogue(liste)
    liste:Clear()
    local courante, rangArgent = nil, 0
    local compte = {}
    for _, art in ipairs(C.Catalogue) do compte[art.section] = (compte[art.section] or 0) + 1 end

    for i, art in ipairs(C.Catalogue) do
        if art.section ~= courante then
            courante = art.section
            local titre, nb, premier = art.section, compte[art.section], (i == 1)   -- copies locales (sinon toutes les rubriques afficheraient la dernière)
            local t = liste:Add("DPanel")
            t:Dock(TOP) t:SetTall(premier and 26 or 40) t:DockMargin(0, 0, 8, 6)
            t.Paint = function(_, w, h)
                draw.SimpleText(string.upper(titre), "LPVotes.Section", 2, h - 6, K.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                surface.SetFont("LPVotes.Section")
                local tw = surface.GetTextSize(string.upper(titre))
                draw.SimpleText(nb .. (nb > 1 and " articles" or " article"), "LPVotes.Petit", tw + 12, h - 6, K.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                surface.SetDrawColor(K.Or.r, K.Or.g, K.Or.b, 70)
                surface.DrawRect(0, h - 1, w, 1)
            end
        end
        if art.type == "argent" then rangArgent = rangArgent + 1 end

        local ligne = liste:Add("DPanel")
        ligne:Dock(TOP) ligne:SetTall(ICONE_H + 16) ligne:DockMargin(0, 0, 8, 6)
        ligne.Paint = function(s, w, h)
            local survole = s:IsHovered() or s:IsChildHovered()
            draw.RoundedBox(10, 0, 0, w, h, survole and K.Survol or K.Carte)
            local tx = 12 + ICONE_L + 16
            draw.SimpleText(art.nom, "LPVotes.Nom", tx, h / 2 - 11, K.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(art.desc or "", "LPVotes.Petit", tx, h / 2 + 12, K.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- prix en pastille + jauge de progression quand il manque des points
            local assez = S.points >= art.prix
            local px = w - 150 - 12
            surface.SetFont("LPVotes.Bouton")
            local txt = string.Comma(art.prix) .. (art.prix > 1 and " pts" or " pt")
            local pw = surface.GetTextSize(txt) + 22
            local py = assez and h / 2 - 13 or h / 2 - 19
            draw.RoundedBox(13, px - pw, py, pw, 26, assez and Color(K.Or.r, K.Or.g, K.Or.b, 40) or K.Panneau)
            draw.SimpleText(txt, "LPVotes.Bouton", px - pw / 2, py + 13, assez and K.Or or K.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if not assez then
                local f = math.Clamp(S.points / art.prix, 0, 1)
                draw.RoundedBox(2, px - pw, py + 32, pw, 4, K.Panneau)
                if f > 0 then draw.RoundedBox(2, px - pw, py + 32, math.max(4, pw * f), 4, K.Or) end
            end
        end
        iconeArticle(ligne, art, rangArgent)

        local b = vgui.Create("DButton", ligne)
        b:SetText("") b:SetSize(140, 40)
        ligne.PerformLayout = function(s, w, h) b:SetPos(w - b:GetWide() - 12, (h - b:GetTall()) / 2) end
        b.Paint = function(s, w, h)
            local assez = S.pret and S.points >= art.prix
            if not assez then
                draw.RoundedBox(8, 0, 0, w, h, K.Survol)
                draw.RoundedBox(7, 1, 1, w - 2, h - 2, K.Carte)
                local manque = math.max(art.prix - S.points, 0)
                draw.SimpleText("Encore " .. string.Comma(manque) .. (manque > 1 and " pts" or " pt"), "LPVotes.Petit", w / 2, h / 2, K.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end
            local f = s.Confirme and K.Vert or K.Or
            if s:IsHovered() then f = Color(math.min(f.r + 18, 255), math.min(f.g + 18, 255), math.min(f.b + 18, 255)) end
            draw.RoundedBox(8, 0, 0, w, h, f)
            draw.SimpleText(s.Confirme and "Confirmer ?" or "Échanger", "LPVotes.Bouton", w / 2, h / 2, K.Fond, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.Think = function(s)
            if s.Confirme and RealTime() > s.Confirme then s.Confirme = nil end
            local assez = S.pret and S.points >= art.prix
            s:SetCursor(assez and "hand" or "arrow")
        end
        b.DoClick = function(s)
            if not (S.pret and S.points >= art.prix) then return end
            if not s.Confirme then s.Confirme = RealTime() + 3 surface.PlaySound("ui/buttonclick.wav") return end
            s.Confirme = nil
            net.Start("LPVotes.Acheter") net.WriteUInt(i, 8) net.SendToServer()
            surface.PlaySound("ui/buttonclickrelease.wav")
        end
    end
end

function V.Ouvrir()
    if IsValid(fenetre) then fenetre:MakePopup() return end
    local W, H = math.min(1040, ScrW() - 40), math.min(640, ScrH() - 40)
    local f = vgui.Create("DFrame")
    fenetre = f
    f:SetSize(W, H) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:SetDraggable(false)
    f:SetAlpha(0) f:AlphaTo(255, 0.15)
    f:MakePopup()
    f.Paint = function(_, w, h)
        draw.RoundedBox(14, 0, 0, w, h, K.Fond)
        draw.RoundedBoxEx(14, 0, 0, 320, h, K.Panneau, true, false, true, false)
    end
    f.OnKeyCodePressed = function(s, k) if k == KEY_ESCAPE then s:Close() end end

    local fermer = vgui.Create("DButton", f)
    fermer:SetText("") fermer:SetSize(34, 34) fermer:SetPos(W - 46, 12)
    fermer.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, survol(s, K.Fond, K.Carte))
        draw.SimpleText("✕", "LPVotes.Nom", w / 2, h / 2, survol(s, K.Gris, K.Ivoire), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    fermer.DoClick = function() f:Close() end

    -- colonne gauche : vote + points
    local g = vgui.Create("DPanel", f)
    g:SetPos(0, 0) g:SetSize(320, H)
    g.Paint = function(_, w, h)
        local x = 28
        draw.SimpleText("LIBERTY PARIS", "LPVotes.Section", x, 34, K.Or)
        draw.SimpleText("Vote pour", "LPVotes.Titre", x, 56, K.Ivoire)
        draw.SimpleText("le serveur", "LPVotes.Titre", x, 88, K.Ivoire)
        draw.SimpleText("Chaque vote sur Top-Serveurs", "LPVotes.Texte", x, 134, K.Gris)
        draw.SimpleText("te rapporte " .. C.PointsParVote .. (C.PointsParVote > 1 and " points." or " point."), "LPVotes.Texte", x, 154, K.Gris)

        -- état du vote
        local r, txt, col = resteVote(), nil, K.Gris
        if not S.jeton then txt, col = "Vérification des votes inactive.", K.Rouge
        elseif not S.pret then txt = "Chargement de tes points…"
        elseif S.clic and RealTime() - S.clic < 300 then txt, col = "Vote en cours de vérification…", K.Ivoire
        elseif r == 0 or r == -1 then txt, col = "Tu peux voter maintenant !", K.Vert
        else txt = "Prochain vote dans " .. duree(r) end
        draw.SimpleText("PSEUDO STEAM PRÉREMPLI", "LPVotes.Section", x, 268, K.Gris)
        draw.RoundedBox(8, x, 288, w - 2 * x, 40, K.Carte)
        draw.SimpleText(S.pseudo ~= "" and S.pseudo or "…", "LPVotes.Nom", x + 12, 308, K.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(txt, "LPVotes.Petit", w / 2, 340, col, TEXT_ALIGN_CENTER)

        -- solde
        draw.RoundedBox(12, x, 372, w - 2 * x, 150, K.Carte)
        draw.SimpleText("TES POINTS", "LPVotes.Section", w / 2, 394, K.Gris, TEXT_ALIGN_CENTER)
        draw.SimpleText(S.pret and string.Comma(S.points) or "…", "LPVotes.Grand", w / 2, 446, K.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(S.total .. (S.total > 1 and " votes au total" or " vote au total"), "LPVotes.Petit", w / 2, 490, K.Gris, TEXT_ALIGN_CENTER)

        draw.SimpleText("Tape !voter pour rouvrir cette fenêtre.", "LPVotes.Petit", w / 2, h - 34, K.Gris, TEXT_ALIGN_CENTER)
    end

    local voter = bouton(g, "Voter sur Top-Serveurs", K.Or)
    voter:SetPos(28, 196) voter:SetSize(264, 56)

    voter.DoClick = function()
        if not S.pseudo or S.pseudo == "" then return end
        gui.OpenURL(C.URLVote .. "?pseudo=" .. V.Encoder(S.pseudo))
        S.clic = RealTime()
        net.Start("LPVotes.AVote") net.SendToServer()
    end

    -- colonne droite : catalogue
    local titre = vgui.Create("DPanel", f)
    titre:SetPos(348, 20) titre:SetSize(W - 348 - 60, 50)
    titre.Paint = function(_, w, h)
        draw.SimpleText("Boutique des votes", "LPVotes.Titre", 0, 4, K.Ivoire)
        draw.SimpleText("Échange tes points contre de l'argent, un gilet ou une arme.", "LPVotes.Petit", 0, 36, K.Gris)
    end

    local liste = vgui.Create("DScrollPanel", f)
    liste:SetPos(348, 88) liste:SetSize(W - 348 - 20, H - 88 - 20)
    local barre = liste:GetVBar()
    barre:SetWide(6) barre:SetHideButtons(true)
    barre.Paint = function() end
    barre.btnGrip.Paint = function(self, w, h) draw.RoundedBox(3, 0, 0, w, h, self:IsHovered() and K.Or or K.Gris) end
    remplirCatalogue(liste)
end

-- ---------------------------------------------------------------------------
-- Réseau
-- ---------------------------------------------------------------------------
local attenteAuto        -- ouverture automatique en attente (on attend que le joueur soit en jeu, sans menu)

net.Receive("LPVotes.Etat", function()
    S.pret     = net.ReadBool()
    S.points   = net.ReadUInt(32)
    S.total    = net.ReadUInt(32)
    S.prochain = net.ReadInt(32)
    S.recu     = RealTime()
    local ouvrir = net.ReadBool()
    S.jeton    = net.ReadBool()
    S.pseudo   = net.ReadString()
    if S.prochain > 0 then S.clic = nil end        -- vote compté : fin de « vérification en cours »
    if ouvrir and not IsValid(fenetre) then attenteAuto = RealTime() + 180 end
end)

net.Receive("LPVotes.Retour", function()
    local ok = net.ReadBool()
    net.ReadString()                               -- le message est aussi affiché par la notification DarkRP
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
end)

net.Receive("LPVotes.Annonce", function()
    local nom, pts = net.ReadString(), net.ReadUInt(16)
    chat.AddText(K.Or, "[Vote] ", K.Ivoire, nom, K.Gris, " a voté pour le serveur et gagne ", K.Or, pts .. (pts > 1 and " points" or " point"), K.Gris, ". Toi aussi : tape ", K.Ivoire, "!voter")
end)

-- ouverture différée : vivant, aucun curseur (création de personnage, F4, chat…), pas le menu Échap
timer.Create("LPVotes.Attente", 1, 0, function()
    if not attenteAuto then return end
    if RealTime() > attenteAuto then attenteAuto = nil return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or vgui.CursorVisible() or gui.IsGameUIVisible() then return end
    attenteAuto = nil
    V.Ouvrir()
end)

-- à l'arrivée : on prévient le serveur une fois que le joueur existe côté client
timer.Create("LPVotes.Arrivee", 2, 0, function()
    if not IsValid(LocalPlayer()) then return end
    timer.Remove("LPVotes.Arrivee")
    timer.Simple(3, function()
        net.Start("LPVotes.Demande") net.WriteBool(true) net.SendToServer()
    end)
end)

concommand.Add("lp_votes", function()
    net.Start("LPVotes.Demande") net.WriteBool(false) net.SendToServer()
end)

