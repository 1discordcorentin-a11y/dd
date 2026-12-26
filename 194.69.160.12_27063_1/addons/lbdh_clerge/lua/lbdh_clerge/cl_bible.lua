-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_bible.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · lecteur de la Bible (client)
    ---------------------------------------------------------------------------
    Une seule vue, comme un livre ouvert : à gauche les prières, les signets et
    les 73 livres ; à droite la page (parchemin), le chapitre courant, les
    versets. Cliquer un verset le sélectionne (Maj + clic : une suite de
    versets) ; « Lire à voix haute » les fait lire aux joueurs autour.

    Le texte arrive du serveur un chapitre à la fois et reste en cache ; le
    chapitre suivant est demandé d'avance pour que la page tourne sans attente.
    La position de lecture et les signets sont gardés d'une session à l'autre
    (cookies du client).

    Refait le 10/11 avec LimuleLib v3 : fenêtre de K.Fenetre (cl_theme.lua),
    recherche en LimuleUIEntry, liste des livres, versets et grille des
    chapitres dans des LimuleUIScroll, boutons LimuleUIButton, info-bulles de
    la lib. Avant : DFrame, DButton peints à la main, DTextEntry, DLabel,
    DIconLayout, titres en capitales.
    La page reste un parchemin écrit à l'encre (contenu d'époque : K.Papier,
    écriture à empattements, rubriques rouges) ; ses boutons sont ceux de la
    lib, teintés papier et encre. Même disposition ; les boutons de l'en-tête
    de la page sont passés sur la ligne du chapitre, pour que le titre d'un
    livre ait toute la largeur (ils recouvraient les titres longs).
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI
local B = L.Bible

L.Lecteur = L.Lecteur or {}
local Lc = L.Lecteur

--[[---------------------------------------------------------------------------
    ÉTAT DE LECTURE
-----------------------------------------------------------------------------]]

local etat = {
    livre     = cookie.GetNumber("lbdh_bible_livre", 50), -- saint Jean par défaut
    chapitre  = cookie.GetNumber("lbdh_bible_chap", 1),
    priere    = nil,   -- index dans L.Prieres quand on lit une prière
    latin     = false,
    recitant  = cookie.GetString("lbdh_bible_recitant", "1") == "1", -- voix enregistrée
    selection = nil,   -- { debut, fin } en numéros de verset
    ancre     = nil,
}

if not B.Valide(etat.livre, etat.chapitre) then etat.livre, etat.chapitre = 50, 1 end

local function memoriser()
    cookie.Set("lbdh_bible_livre", etat.livre)
    cookie.Set("lbdh_bible_chap", etat.chapitre)
end

function Lc.Livre() return etat.livre end

function Lc.Reference()
    if etat.priere then return L.Prieres[etat.priere].nom end
    return B.Titre(etat.livre) .. " — chapitre " .. etat.chapitre
end

--[[---------------------------------------------------------------------------
    SIGNETS (cookie « livre:chapitre;livre:chapitre »)
-----------------------------------------------------------------------------]]

local function lireSignets()
    local t = {}
    for l, c in string.gmatch(cookie.GetString("lbdh_bible_signets", ""), "(%d+):(%d+)") do
        l, c = tonumber(l), tonumber(c)
        if B.Valide(l, c) then t[#t + 1] = { l, c } end
    end
    return t
end

local function ecrireSignets(t)
    local parts = {}
    for _, s in ipairs(t) do parts[#parts + 1] = s[1] .. ":" .. s[2] end
    cookie.Set("lbdh_bible_signets", table.concat(parts, ";"))
end

local function aSignet(livre, chap)
    for i, s in ipairs(lireSignets()) do
        if s[1] == livre and s[2] == chap then return i end
    end
end

local function basculerSignet()
    local t = lireSignets()
    local i = aSignet(etat.livre, etat.chapitre)
    if i then table.remove(t, i) else table.insert(t, 1, { etat.livre, etat.chapitre }) end
    while #t > 20 do table.remove(t) end
    ecrireSignets(t)
end

--[[---------------------------------------------------------------------------
    CHAPITRES : demande au serveur, cache, préchargement
-----------------------------------------------------------------------------]]

local cache, ordreCache, attente = {}, {}, {}
local function cle(l, c) return l * 1000 + c end

function Lc.Demander(livre, chap)
    if not B.Valide(livre, chap) then return end
    local k = cle(livre, chap)
    if cache[k] or (attente[k] and attente[k] > RealTime()) then return end

    attente[k] = RealTime() + 5
    net.Start("lbdh_clerge_bible_req")
        net.WriteUInt(livre, 7)
        net.WriteUInt(chap, 8)
    net.SendToServer()
end

local function suivantDe(livre, chap, sens)
    chap = chap + sens
    if chap < 1 then
        livre = livre - 1
        if livre < 1 then return nil end
        chap = B.NbChapitres(livre)
    elseif chap > B.NbChapitres(livre) then
        livre = livre + 1
        if livre > #B.Livres then return nil end
        chap = 1
    end
    return livre, chap
end

local rafraichir -- défini avec la fenêtre

net.Receive("lbdh_clerge_bible_chap", function()
    local livre = net.ReadUInt(7)
    local chap = net.ReadUInt(8)
    local n = net.ReadUInt(16)

    local k = cle(livre, chap)
    attente[k] = nil
    if n == 0 then
        cache[k] = false -- absent du serveur
    else
        local texte = util.Decompress(net.ReadData(n)) or ""
        cache[k] = string.Explode("\n", texte)
    end

    ordreCache[#ordreCache + 1] = k
    while #ordreCache > 80 do cache[table.remove(ordreCache, 1)] = nil end

    if livre == etat.livre and chap == etat.chapitre and not etat.priere then
        if rafraichir then rafraichir() end
        local l2, c2 = suivantDe(livre, chap, 1)
        if l2 then Lc.Demander(l2, c2) end
    end
end)

--[[---------------------------------------------------------------------------
    NAVIGATION
-----------------------------------------------------------------------------]]

local function aller(livre, chap)
    if not B.Valide(livre, chap) then return end
    etat.livre, etat.chapitre, etat.priere = livre, chap, nil
    etat.selection, etat.ancre = nil, nil
    memoriser()
    Lc.Demander(livre, chap)
    if rafraichir then rafraichir(true) end
end

local function allerPriere(i)
    if not L.Prieres[i] then return end
    etat.priere = i
    etat.selection, etat.ancre = nil, nil
    if rafraichir then rafraichir(true) end
end

-- Ouvrir le livre à un chapitre ou à une prière (index dans L.Prieres).
Lc.Aller, Lc.AllerPriere = aller, allerPriere

function Lc.Tourner(sens)
    if etat.priere then
        local i = etat.priere + sens
        if L.Prieres[i] then allerPriere(i) end
        return
    end

    local l, c = suivantDe(etat.livre, etat.chapitre, sens)
    if l then aller(l, c) end
end

--[[---------------------------------------------------------------------------
    FENÊTRE
-----------------------------------------------------------------------------]]

local function fenetre()
    local fr = K.Ouvertes.Bible
    if IsValid(fr) and not fr.ferme then return fr end
end

function Lc.EstOuvert() return fenetre() ~= nil end

function Lc.Fermer()
    local fr = fenetre()
    if fr then fr.Fermer() end
end

function Lc.Basculer()
    if fenetre() then Lc.Fermer() else Lc.Ouvrir() end
end

-- Le papier de la page : la texture du livre (Workshop « Bible Mod ») si elle
-- est là, sinon la couleur du parchemin.
local parchemin = Material("bible/page1", "noclamp smooth")
local parcheminOK = not parchemin:IsError()

local function peutLire()
    return L.Peut(LocalPlayer(), "lecture")
end

-- Colonne de gauche : recherche, puis prières, signets, livres.
local function construireIndex(UI, fr, x, y, w, h)
    local S = UI.S
    local index = {}

    -- le texte d'attente est dessiné par le moteur : traduit ici
    local attenteTexte = K.Tr("Chercher un livre…")
    local recherche
    if UI.SearchField then
        recherche = UI.SearchField(fr, attenteTexte)
        recherche.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
    else
        recherche = vgui.Create("LimuleUIEntry", fr)
        recherche:SetPlaceholder(attenteTexte)
    end
    recherche.entry.LBDH_LangueBrut = true
    recherche.entry.AllowInput = function(e) return #e:GetValue() >= 30 end
    recherche.noEnterSound = true
    recherche:SetPos(x + S(10), y + S(10))
    recherche:SetSize(w - S(20), S(36))

    local liste = vgui.Create("LimuleUIScroll", fr)
    liste:SetPos(x + S(8), y + S(54))
    liste:SetSize(w - S(12), h - S(62))

    local function entree(texte, actif, fn, icone)
        local b = vgui.Create("DButton", liste)
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, S(4), S(1))
        b:SetTall(S(28))
        b.Paint = function(s, bw, bh)
            local Co = UI.Colors
            local on = actif()
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if on then
                UI.RoundRect(0, 0, bw, bh, S(6), UI.Mix(Co.Surface2, Co.Accent, 0.16))
                UI.RoundRect(S(2), S(6), S(3), bh - S(12), S(2), Co.Accent)
            elseif hov > 0 then
                UI.RoundRect(0, 0, bw, bh, S(6), UI.Alpha(Co.Surface3, 255 * hov))
            end
            local tx = S(12)
            if icone then
                UI.DrawIcon(icone, tx + S(7), bh / 2, 14, on and Co.Accent or Co.Text3)
                tx = tx + S(20)
            end
            UI.TextMidFit(s, texte, UI.Font(14, on and 700 or 500), tx, bh / 2, bw - tx - S(8),
                on and Co.Accent or (icone and Co.Text2 or Co.Text))
            return true
        end
        b.DoClick = function()
            UI.Sound("click")
            fn()
        end
    end

    local function section(texte, premiere)
        local p = vgui.Create("Panel", liste)
        p:Dock(TOP)
        p:DockMargin(S(4), premiere and 0 or S(10), 0, S(2))
        p:SetTall(S(22))
        p.Paint = function(_, _, ph)
            UI.TextMid(texte, UI.Font(13, 700), 0, ph / 2, UI.Colors.Text3)
        end
    end

    function index.Remplir()
        liste:Clear()
        local filtre = string.lower(recherche:GetValue() or "")
        local function garde(nom) return filtre == "" or string.find(string.lower(nom), filtre, 1, true) end

        local rien = true
        if filtre == "" or garde("prières") then
            section("Prières", true)
            for i, p in ipairs(L.Prieres) do
                entree(p.nom, function() return etat.priere == i end, function() allerPriere(i) end)
            end
            rien = false
        end

        local signets = lireSignets()
        if #signets > 0 and filtre == "" then
            section("Signets")
            for _, s in ipairs(signets) do
                entree(B.Reference(s[1], s[2]), function()
                    return not etat.priere and etat.livre == s[1] and etat.chapitre == s[2]
                end, function() aller(s[1], s[2]) end, "bookmark-simple")
            end
        end

        for _, part in ipairs({ { "Ancien Testament", 1, B.DebutNT - 1 }, { "Nouveau Testament", B.DebutNT, #B.Livres } }) do
            local premier = true
            for i = part[2], part[3] do
                local nom = B.Nom(i)
                if garde(nom) then
                    if premier then section(part[1], rien) premier = false end
                    entree(nom, function() return not etat.priere and etat.livre == i end, function() aller(i, 1) end)
                    rien = false
                end
            end
        end

        if rien then section("Aucun livre", true) end
    end

    recherche.OnChange = function() index.Remplir() end
    index.recherche = recherche
    index.Remplir()
    return index
end

-- Grille des chapitres (surimpression sur la page).
local function grilleChapitres(UI, page)
    if IsValid(page.Grille) then page.Grille:Remove() return end
    local S = UI.S
    local P = K.Papier

    local g = vgui.Create("Panel", page)
    g:SetPos(S(20), S(104))
    g:SetSize(page:GetWide() - S(40), page:GetTall() - S(124))
    g.Paint = function(_, w, h)
        UI.RoundRect(0, 0, w, h, S(6), P.bord)
        UI.RoundRect(1, 1, w - 2, h - 2, S(6) - 1, P.clair)
    end
    page.Grille = g

    local defil = vgui.Create("LimuleUIScroll", g)
    defil:SetPos(S(10), S(10))
    defil:SetSize(g:GetWide() - S(14), g:GetTall() - S(20))

    local bw, bh, ecart = S(44), S(34), S(6)
    local colonnes = math.max(1, math.floor((defil:GetWide() - S(10) + ecart) / (bw + ecart)))
    local nb = B.NbChapitres(etat.livre)

    local grille = vgui.Create("Panel", defil)
    grille:Dock(TOP)
    grille:SetTall(math.ceil(nb / colonnes) * (bh + ecart))

    for c = 1, nb do
        local b = K.BoutonPapier(K.Bouton(UI, grille, tostring(c), "secondary", nil, bw, bh), c == etat.chapitre)
        b:SetPos(((c - 1) % colonnes) * (bw + ecart), math.floor((c - 1) / colonnes) * (bh + ecart))
        b.DoClick = function()
            g:Remove()
            aller(etat.livre, c)
        end
    end
end

local function selectionnee(v)
    local s = etat.selection
    return s and v >= s.debut and v <= s.fin
end

local function cliquerVerset(v)
    local max = L.Config.Lecture.MaxVersets

    if input.IsShiftDown() and etat.ancre then
        local a, b = math.min(etat.ancre, v), math.max(etat.ancre, v)
        if b - a + 1 > max then
            if v > etat.ancre then b = a + max - 1 else a = b - max + 1 end
            K.Dire("Choisissez au plus " .. max .. " versets.", "WARN")
        end
        etat.selection = { debut = a, fin = b }
    elseif etat.selection and etat.selection.debut == v and etat.selection.fin == v then
        etat.selection, etat.ancre = nil, nil
    else
        etat.selection = { debut = v, fin = v }
        etat.ancre = v
    end
end

-- La page de droite (parchemin) : en-tête, versets ou prière, pied.
local function construirePage(UI, fr, index, x, y, w, h)
    local S = UI.S
    local P = K.Papier

    local page = vgui.Create("Panel", fr)
    page:SetPos(x, y)
    page:SetSize(w, h)
    page.Paint = function(_, pw, ph)
        if parcheminOK then
            surface.SetMaterial(parchemin)
            surface.SetDrawColor(255, 250, 240)
            surface.DrawTexturedRect(0, 0, pw, ph)
        else
            UI.RoundRect(0, 0, pw, ph, S(6), P.fond)
        end
        surface.SetDrawColor(P.bord)
        surface.DrawOutlinedRect(0, 0, pw, ph, 1)
    end

    local marge = S(24)
    local dedans = w - 2 * marge

    --------------------------------------------------------------------
    -- En-tête : le titre sur toute la largeur ; dessous, le chapitre à
    -- gauche et les boutons à droite
    --------------------------------------------------------------------

    local teteH = S(86)
    local tete = vgui.Create("Panel", page)
    tete:SetPos(marge, S(12))
    tete:SetSize(dedans, teteH)
    tete.Paint = function(s, tw, th)
        local titre, sous
        if etat.priere then
            local p = L.Prieres[etat.priere]
            titre = p.nom
            sous = etat.latin and "en latin" or "en français"
        else
            titre = B.Titre(etat.livre)
            sous = B.NbChapitres(etat.livre) > 1 and ("Chapitre " .. etat.chapitre .. " sur " .. B.NbChapitres(etat.livre)) or ""
        end
        -- traduit avant d'être coupé : un titre coupé ne serait plus reconnu par la version anglaise
        UI.DrawFit(s, K.Tr(titre), K.Polices.BibleTitre, 0, S(20), tw, P.encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.Text(sous, K.Polices.BibleSous, 0, S(62), P.rubrique, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(P.bord)
        surface.DrawRect(0, th - 1, tw, 1)
    end

    local bh = S(34)
    local function boutonTete(libelle, icone, largeur, aide, fn)
        local b = K.BoutonPapier(K.Bouton(UI, tete, libelle, "secondary", icone, largeur, bh))
        b.LimuleTip = K.Tr(aide)
        b.DoClick = fn
        return b
    end

    local bSuivant = boutonTete("", "caret-right", S(38), "Chapitre suivant (clic gauche)", function() Lc.Tourner(1) end)
    local bChap = boutonTete("Chapitres", nil, nil, "Aller à un chapitre", function() grilleChapitres(UI, page) end)
    local bPrecedent = boutonTete("", "caret-left", S(38), "Chapitre précédent (clic droit)", function() Lc.Tourner(-1) end)
    local bSignet = boutonTete("Marquer", "bookmark-simple", nil, "Signet", nil)
    local bLangue = boutonTete("Latin", nil, nil, "Langue de la prière", nil)

    -- De droite à gauche, comme avant : suivant, chapitres, précédent, signet, langue.
    local function ranger()
        local bx = dedans
        for _, b in ipairs({ bSuivant, bChap, bPrecedent, bSignet, bLangue }) do
            if b:IsVisible() then
                bx = bx - b:GetWide()
                b:SetPos(bx, S(44))
                bx = bx - S(6)
            end
        end
    end

    local function libelles()
        bSignet:SetLabel(aSignet(etat.livre, etat.chapitre) and "Marqué" or "Marquer")
        bLangue:SetLabel(etat.latin and "Français" or "Latin")
        ranger()
    end

    bSignet.DoClick = function()
        basculerSignet()
        index.Remplir()
        libelles()
    end
    bLangue.DoClick = function()
        etat.latin = not etat.latin
        if rafraichir then rafraichir(true) end
    end

    --------------------------------------------------------------------
    -- Pied : sélection et lecture à voix haute
    --------------------------------------------------------------------

    local piedH = S(58)
    local lecteur = peutLire()
    local lireW, quiW = S(184), S(158)

    local texteCoupe, lignesPied
    local pied = vgui.Create("Panel", page)
    pied:SetPos(marge, h - S(12) - piedH)
    pied:SetSize(dedans, piedH)
    pied.Paint = function(s, pw, ph)
        surface.SetDrawColor(P.bord)
        surface.DrawRect(0, 0, pw, 1)

        local texte
        if etat.priere then
            texte = peutLire() and "Lisez la prière à l'assemblée." or "Priez en silence."
        elseif etat.selection then
            local sel = etat.selection
            texte = "Sélection : " .. L.Couper(B.Reference(etat.livre, etat.chapitre, sel.debut, sel.fin), 34)
            if etat.recitant and peutLire() then
                local dispo = true
                for v = sel.debut, sel.fin do
                    if not L.VoixDuree(L.VoixBible(etat.livre, etat.chapitre, v)) then dispo = false break end
                end
                texte = texte .. (dispo and "  ·  lu par le récitant" or "  ·  pas de récitant ici")
            end
        else
            texte = "Cliquez un verset pour le choisir · Maj + clic : plusieurs (" .. L.Config.Lecture.MaxVersets .. " au plus)"
        end
        -- à gauche des boutons, sur deux lignes au plus (coupé une fois par texte, traduit avant)
        local police = K.Polices.BibleSous
        local place = lecteur and (pw - lireW - quiW - S(8) - S(14)) or pw
        if texte ~= texteCoupe then
            texteCoupe, lignesPied = texte, K.Couper(texte, police, place)
        end
        local n = math.min(#lignesPied, 2)
        local pas = S(21)
        local y0 = ph / 2 + S(2) - (n - 1) * pas / 2
        for i = 1, n do
            local ligne = lignesPied[i]
            if i == 2 and #lignesPied > 2 then ligne = UI.Ellipsis(ligne .. " …", police, place) end
            UI.Text(ligne, police, 0, y0 + (i - 1) * pas, P.encreDouce, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    if lecteur then
        local lire = K.Bouton(UI, pied, "Lire à voix haute", "primary", "megaphone", lireW, S(38))
        lire:SetPos(dedans - lireW, S(12))
        lire.DoClick = function()
            if not (etat.priere or etat.selection) then return end
            net.Start("lbdh_clerge_lire")
            if etat.priere then
                net.WriteUInt(1, 2)
                net.WriteUInt(etat.priere, 8) net.WriteUInt(0, 8)
                net.WriteUInt(0, 8) net.WriteUInt(0, 8)
                net.WriteBool(etat.latin)
            else
                local sel = etat.selection
                net.WriteUInt(0, 2)
                net.WriteUInt(etat.livre, 8) net.WriteUInt(etat.chapitre, 8)
                net.WriteUInt(sel.debut, 8) net.WriteUInt(sel.fin, 8)
                net.WriteBool(false)
            end
            net.WriteBool(etat.recitant)
            net.SendToServer()
        end
        local penser = lire.Think
        lire.Think = function(b)
            local pret = etat.priere ~= nil or etat.selection ~= nil
            if b:IsEnabled() ~= pret then b:SetEnabled(pret) end
            if penser then penser(b) end
        end

        -- Qui lit : le récitant (voix enregistrée, pack de contenu) ou le joueur au micro.
        local qui = K.BoutonPapier(K.Bouton(UI, pied, etat.recitant and "Voix : récitant" or "Voix : la vôtre",
            "secondary", "microphone", quiW, S(38)))
        qui:SetPos(dedans - lireW - S(8) - quiW, S(12))
        qui.LimuleTip = K.Tr("Qui lit à voix haute : le récitant (voix enregistrée) ou vous, au micro")
        qui.DoClick = function(b)
            etat.recitant = not etat.recitant
            cookie.Set("lbdh_bible_recitant", etat.recitant and "1" or "0")
            K.Libelle(b, etat.recitant and "Voix : récitant" or "Voix : la vôtre")
        end
    end

    --------------------------------------------------------------------
    -- Corps : versets
    --------------------------------------------------------------------

    local corpsY = S(12) + teteH + S(10)
    local corps = vgui.Create("LimuleUIScroll", page)
    corps:SetPos(marge, corpsY)
    corps:SetSize(w - marge - S(8), h - S(12) - piedH - S(4) - corpsY)

    -- barre de défilement (8), marge des versets (8), colonne des numéros (34)
    local largeurTexte = math.max(S(200), corps:GetWide() - S(8 + 8 + 34 + 6))
    local hl = S(30)

    local function message(texte)
        local m = vgui.Create("Panel", corps)
        m:Dock(TOP)
        m:SetTall(S(80))
        m.Paint = function(_, mw, mh)
            UI.Text(texte, K.Polices.BibleSous, mw / 2, mh / 2, P.encreDouce, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local function remplirVersets(versets)
        for v, texte in ipairs(versets) do
            if texte ~= "" then
                local lignes = K.Couper(texte, K.Polices.Verset, largeurTexte)
                local b = vgui.Create("DButton", corps)
                b:SetText("")
                b:Dock(TOP)
                b:DockMargin(0, 0, S(8), S(4))
                b:SetTall(#lignes * hl + S(6))
                b.Paint = function(s, bw, bhh)
                    if selectionnee(v) then
                        UI.RoundRect(0, 0, bw, bhh, S(4), P.selection)
                    elseif s:IsHovered() then
                        UI.RoundRect(0, 0, bw, bhh, S(4), P.survol)
                    end
                    UI.Text(tostring(v), K.Polices.NumVerset, S(26), S(8), P.rubrique, TEXT_ALIGN_RIGHT)
                    for i, t in ipairs(lignes) do
                        UI.Text(t, K.Polices.Verset, S(34), S(3) + (i - 1) * hl, P.encre)
                    end
                    return true
                end
                b.DoClick = function() cliquerVerset(v) end
            end
        end
    end

    local function remplirPriere(p)
        local texte = etat.latin and p.la or p.fr
        if not texte then
            message("Cette prière se dit en français.")
            texte = p.fr
        end
        local enLatin = etat.latin and p.la ~= nil
        for _, phrase in ipairs(texte) do
            local police = enLatin and K.Polices.LatinTexte or K.Polices.Verset
            local lignes = K.Couper(phrase, police, largeurTexte)
            local l = vgui.Create("Panel", corps)
            l:Dock(TOP)
            l:DockMargin(0, 0, S(8), S(8))
            l:SetTall(#lignes * hl + S(4))
            l.Paint = function()
                for i, t in ipairs(lignes) do
                    UI.Text(t, police, S(34), (i - 1) * hl, enLatin and P.rubrique or P.encre)
                end
            end
        end
    end

    function page.Remplir(auDebut)
        if IsValid(page.Grille) then page.Grille:Remove() end
        corps:Clear()

        bChap:SetVisible(not etat.priere and B.NbChapitres(etat.livre) > 1)
        bSignet:SetVisible(not etat.priere)
        local p = etat.priere and L.Prieres[etat.priere]
        bLangue:SetVisible(p and p.la ~= nil or false)
        libelles()

        if p then
            remplirPriere(p)
        else
            local versets = cache[cle(etat.livre, etat.chapitre)]
            if versets == nil then
                Lc.Demander(etat.livre, etat.chapitre)
                message("Le livre s'ouvre…")
            elseif versets == false then
                message("Ce chapitre est introuvable sur le serveur.")
            else
                remplirVersets(versets)
            end
        end

        if auDebut then corps:GetVBar():SetScroll(0) end
    end

    -- poignées pour les essais (aperçu sans GMod, lbdh_ui_cl)
    page.corps = corps
    page.boutons = { chapitres = bChap, signet = bSignet, langue = bLangue }
    return page
end

-- `refaire` : la fenêtre ouverte est remplacée (changement d'échelle), sans fondu ni son.
function Lc.Ouvrir(refaire)
    if fenetre() and refaire ~= true then return end
    local UI = K.v3()
    if not UI then return K.SansLib() end
    local S = UI.S

    local fr = K.Fenetre(UI, {
        cle = "Bible", w = 1180, h = 800,
        icone = "book-open-text", titre = "La Sainte Bible", aide = "Crampon 1923",
        refaire = function() Lc.Ouvrir(true) end,
        -- On referme si la bible quitte les mains (mort, changement d'arme).
        penser = function(s)
            local ply = LocalPlayer()
            local wep = IsValid(ply) and ply:GetActiveWeapon()
            if not IsValid(wep) or wep:GetClass() ~= "weapon_lbdh_bible" or not ply:Alive() then
                s.Fermer()
            end
        end,
        surFermer = function() rafraichir = nil end,
    })
    local bx, W, H, pad = fr.bx, fr.W, fr.H, fr.pad
    local y, h = fr.hautY, fr.by + H - pad - fr.hautY
    local dedans = W - 2 * pad
    local largeurIndex = math.floor(dedans * 0.25)
    local ix = bx + pad

    -- carte de la colonne de gauche, sous la recherche et la liste
    local peindre = fr.Paint
    fr.Paint = function(s, pw, ph)
        peindre(s, pw, ph)
        K.Carte(UI, ix, y, largeurIndex, h)
    end

    local index = construireIndex(UI, fr, ix, y, largeurIndex, h)
    local page = construirePage(UI, fr, index, ix + largeurIndex + S(14), y, dedans - largeurIndex - S(14), h)

    -- Le chapitre suivant ou précédent au clavier ; R referme le livre.
    fr.OnKeyCodePressed = function(_, touche)
        if touche == KEY_R then Lc.Fermer()
        elseif touche == KEY_RIGHT then Lc.Tourner(1)
        elseif touche == KEY_LEFT then Lc.Tourner(-1) end
    end

    -- Un clic sur un verset ne reconstruit rien : chaque verset dessine sa
    -- sélection lui-même (le défilement ne saute pas).
    rafraichir = function(auDebut)
        if IsValid(page) then page.Remplir(auDebut) end
    end

    fr.index, fr.page = index, page
    page.Remplir(true)
end

-- Préchargement à la prise en main : le chapitre en cours et le suivant.
hook.Add("PlayerSwitchWeapon", "LBDH_Clerge_BiblePrecharge", function(ply, _, nouvelle)
    if ply ~= LocalPlayer() or not IsValid(nouvelle) or nouvelle:GetClass() ~= "weapon_lbdh_bible" then return end
    Lc.Demander(etat.livre, etat.chapitre)
end)

