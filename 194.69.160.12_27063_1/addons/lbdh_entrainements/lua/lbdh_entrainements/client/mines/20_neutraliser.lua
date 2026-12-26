-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/mines/20_neutraliser.lua
-- client/mines/20_neutraliser.lua : fenêtre de neutralisation d'une mine dégagée ([E] sur la mine).
-- 1. Identifier : la liste des 7 mines (indices visibles aux niveaux 1 et 2). 2. Neutraliser : 7 gestes, un par
-- un ; le serveur répond à chacun (ce qu'on trouve, réussite, ou mine sautée) et tient le carnet. Le client ne
-- sait pas d'avance quels pièges porte la mine : il n'affiche que ce que le serveur a écrit.
local E = LBDH_ENTR
local K = E.UI
local M = E.Mines
local UI = Limule.UI
local A = E.A
local S = UI.S
local ETAT, TON = M.ETAT, M.TON

local function L(cle, vars) return Limule.L("lbdh_entr.mines." .. cle, vars) end

local etat      -- dernier état reçu (mines.mine) pour la fenêtre ouverte
local fen       -- la fenêtre
local attente = 0   -- CurTime() jusqu'auquel les boutons attendent la réponse du serveur
local dernierGeste = -10   -- CurTime() du dernier geste envoyé
-- Le serveur refuse deux gestes à moins de 0,5 s (20_jeu.lua) : les boutons restent grisés jusque-là, même si
-- la réponse arrive avant.
local ECART_GESTES = 0.55

local function fini() return etat and etat.etat ~= ETAT.REVELEE end
local function occupe() return CurTime() < attente end
-- La fenêtre ne vit que pendant l'exercice de mines (bandeau de la base) : abandon, panneau retiré, etc. la ferment.
local function enExercice() return K.Etat and K.Etat.session and K.Etat.jeu == "mines" end

-- Ligne de type : marges et place de l'icône (à droite, réservée : la hauteur ne bouge pas au choix).
local PAD_X, PAD_Y, ICONE_W = 16, 9, 30

local TONS = {
    [TON.INFO] = { "dot", "Text3" },
    [TON.OK] = { "check-circle", "Ok" },
    [TON.MAUVAIS] = { "x-circle", "Bad" },
    [TON.ALERTE] = { "warning-circle", "Warn" },
    [TON.CONSEIL] = { "info", "Accent" },
}

local COUL_ETAT = { [ETAT.REVELEE] = "Warn", [ETAT.NEUTRALISEE] = "Ok", [ETAT.DETRUITE] = "Ok",
    [ETAT.DETRUITE_HORS] = "Warn", [ETAT.SAUTEE] = "Bad" }

local function entete(parent, texte, haut)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(26))
    p:DockMargin(0, S(haut or 0), 0, S(6))
    p.Paint = function() K.Texte(texte, 15, 700, 0, 0, UI.Colors.Text3) end
    return p
end

-- === Identifier ===========================================================================

local function ligneType(parent, i)
    local T = M.Types[i]
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(6))
    local function indices() return etat and etat.niveau <= 2 end
    local function largeurTexte(w) return math.max(w - S(PAD_X) - S(ICONE_W) - S(12), S(40)) end
    -- hauteur : nom sur une ligne, indice replié à la largeur (niveaux 1-2)
    b.PerformLayout = function(s, w)
        local h = S(40)
        if indices() then
            h = S(PAD_Y) + UI.LineH(K.Font(19, 600)) + S(2)
                + K.Paragraphe(L("type." .. T.id .. ".indice"), 15, 500, 0, 0, largeurTexte(w), nil, false) + S(PAD_Y)
        end
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local choisi = etat and etat.ident == i
        local vrai = etat and etat.vrai == i
        local libre = etat and etat.ident == 0 and not occupe()
        local hov = UI.Anim(s, "h", (libre and s:IsHovered()) and 1 or 0, 16)
        local fond, bord, icone, col = C.Surface1, C.Line, nil, C.Text
        if vrai then
            fond, bord, icone, col = UI.Mix(C.Surface1, C.Ok, 0.12), C.Ok, "check-circle", C.Ok
        elseif choisi then
            fond, bord, icone, col = UI.Mix(C.Surface1, C.Bad, 0.12), C.Bad, "x-circle", C.Bad
        elseif etat and etat.ident ~= 0 then
            col = C.Text3
        else
            fond = UI.Mix(C.Surface1, C.Accent, 0.06 * hov)
            if hov > 0.5 then bord = C.Line2 end
        end
        K.Cadre(0, 0, w, h, S(10), fond, bord)
        local x, tw = S(PAD_X), largeurTexte(w)
        if icone then UI.DrawIcon(icone, w - S(12) - S(ICONE_W) / 2, h / 2, 18, col, "fill") end
        if indices() then
            local fNom = K.Font(19, 600)
            UI.DrawFit(s, L("type." .. T.id .. ".nom"), fNom, x, S(PAD_Y), tw, vrai and C.Text or col)
            K.Paragraphe(L("type." .. T.id .. ".indice"), 15, 500, x, S(PAD_Y) + UI.LineH(fNom) + S(2), tw, C.Text2)
        else
            UI.TextMidFit(s, L("type." .. T.id .. ".nom"), K.Font(19, 600), x, h / 2, tw, vrai and C.Text or col)
        end
        return true
    end
    b.DoClick = function()
        if not etat or etat.ident ~= 0 or occupe() or not enExercice() then return K.Son("refus") end
        K.Son("clic")
        attente = CurTime() + 1.5
        A.Net.SendToServer("mines.identifier", { session = etat.session, id = etat.id, type = i })
    end
    return b
end

-- === Neutraliser ==========================================================================

local function faite(i)
    if not etat then return nil end
    for k, a in ipairs(etat.faits) do if a == i then return k end end
    return nil
end

local function boutonAction(parent, i)
    local a = M.Actions[i]
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local actif = etat and etat.ident ~= 0 and not fini() and not occupe()
        local rang = faite(i)
        local hov = UI.Anim(s, "h", (actif and s:IsHovered()) and 1 or 0, 16)
        local teinte = a.danger and C.Bad or C.Accent
        local fond = UI.Mix(C.Surface1, teinte, (rang and 0.10 or 0.03) + 0.10 * hov)
        local bord = (hov > 0.5) and teinte or (rang and UI.Mix(C.Line, teinte, 0.5) or C.Line)
        K.Cadre(0, 0, w, h, S(10), fond, bord)
        local colIc = actif and teinte or C.Text3
        UI.RoundRect(S(12), h / 2 - S(17), S(34), S(34), S(9), UI.Mix(C.Surface2, teinte, actif and 0.16 or 0.05))
        UI.DrawIcon(a.icone, S(29), h / 2, 18, colIc, "bold")
        local x = S(58)
        local droite = rang and S(40) or S(12)
        local colT = actif and C.Text or C.Text2
        UI.DrawFit(s, L("action." .. a.id .. ".nom"), K.Font(15, 700), x, h / 2 - S(19), w - x - droite, colT)
        UI.DrawFit(s, L("action." .. a.id .. ".desc"), K.Font(15, 500), x, h / 2 + S(1), w - x - droite, C.Text3)
        if rang then
            UI.Dot(w - S(22), h / 2, S(24), UI.Mix(C.Surface2, teinte, 0.25))
            K.TexteMid(tostring(rang), 15, 700, w - S(22), h / 2, C.Text, TEXT_ALIGN_CENTER)
        end
        return true
    end
    b.DoClick = function()
        -- avant l'identification, le voile de la grille dit déjà pourquoi : pas de bulle en plus
        if not etat or etat.ident == 0 or fini() or occupe() or not enExercice() then return K.Son("refus") end
        K.Son(a.danger and "alerte" or "clic")
        dernierGeste = CurTime()
        attente = CurTime() + 1.2
        A.Net.SendToServer("mines.action", { session = etat.session, id = etat.id, action = i })
    end
    return b
end

-- Gestes sur une seule colonne : nom et description tiennent sur une ligne chacun à 1080p (colonne ~600 px,
-- textes de 15 px de 330 px au plus) ; « Détruire sur place » à part, sous un écart plus grand.
local function grilleActions(parent)
    local g = vgui.Create("Panel", parent)
    g:Dock(TOP)
    local boutons = {}
    for i = 1, #M.Actions do boutons[i] = boutonAction(g, i) end
    g.PerformLayout = function(s, w)
        local gap, hl = S(8), S(52)
        local y = 0
        for i, b in ipairs(boutons) do
            if M.Actions[i].danger and i > 1 then y = y + S(8) end
            b:SetPos(0, y)
            b:SetSize(w, hl)
            y = y + hl + gap
        end
        local h = math.max(0, y - gap)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    return g
end

-- === Carnet ===============================================================================

local function carnet(parent)
    local defile = vgui.Create("LimuleUIScroll", parent)
    defile:Dock(FILL)
    local p = vgui.Create("Panel", defile)
    p:Dock(TOP)
    p.PerformLayout = function(s, w)
        local font = K.Font(15, 500)
        local lh = UI.LineH(font)
        local y = 0
        s.blocs = {}
        local journal = etat and etat.journal or {}
        if #journal == 0 then
            y = lh
        else
            for i, l in ipairs(journal) do
                local lignes = UI.Wrap(l.t, font, math.max(w - S(30), S(40)))
                s.blocs[i] = { y = y, lignes = lignes, lh = lh }
                y = y + #lignes * lh + S(8)
            end
        end
        if s:GetTall() ~= y then s:SetTall(y) end
    end
    p.Paint = function(s, w)
        local C = UI.Colors
        local journal = etat and etat.journal or {}
        local font = K.Font(15, 500)
        if #journal == 0 then
            draw.SimpleText(L("fen.carnet_vide"), font, 0, 0, C.Text3)
            return
        end
        for i, l in ipairs(journal) do
            local b = s.blocs and s.blocs[i]
            if b then
                local t = TONS[l.ton] or TONS[TON.INFO]
                local col = C[t[2]] or C.Text3
                local icy = b.y + b.lh / 2
                if t[1] == "dot" then UI.Dot(S(9), icy, S(6), col) else UI.DrawIcon(t[1], S(9), icy, 16, col, "fill") end
                local colT = l.ton == TON.MAUVAIS and C.Bad or (l.ton == TON.CONSEIL and C.Accent or C.Text)
                for k, ligne in ipairs(b.lignes) do draw.SimpleText(ligne, font, S(26), b.y + (k - 1) * b.lh, colT) end
            end
        end
    end
    defile.contenu = p
    return defile
end

-- === Fenêtre ==============================================================================

local function ouvrir()
    fen = K.Fenetre({
        titre = L("fen.titre", { n = etat.id }),
        sousTitre = L("fen.sous", { c = etat.case }),
        icone = "wrench",
        largeur = 1080, hauteur = 880,
        onClose = function() fen = nil end,
    })
    local corps = fen:Corps()
    -- fin de session (abandon, panneau retiré, trop loin, fin) : plus rien à neutraliser, la fenêtre se ferme
    corps.Think = function()
        if IsValid(fen) and not enExercice() then fen:Fermer() end
    end

    -- pied : état de la mine + Fermer
    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))
    pied:DockMargin(0, S(12), 0, 0)
    local fermer = K.Bouton(pied, L("fen.fini"), function() if fen then fen:Fermer() end end,
        { variant = "secondary", icone = "check" })
    pied.PerformLayout = function(s, w, h) fermer:SetPos(w - fermer:GetWide(), math.Round((h - fermer:GetTall()) / 2)) end
    pied.Paint = function(s, w, h)
        if not etat then return end
        local C = UI.Colors
        local col = C[COUL_ETAT[etat.etat] or "Text3"]
        local texte = L("fen.etat." .. etat.etat)
        local f = K.Font(15, 700)
        local pw = UI.TextW(texte, f) + S(36)
        UI.Pill(0, h / 2 - S(15), pw, S(30), UI.Mix(C.Surface2, col, 0.18))
        UI.Dot(S(16), h / 2, S(8), col)
        UI.TextMid(texte, f, S(26), h / 2, C.Text)
        if fermer.variant ~= (fini() and "primary" or "secondary") then fermer:SetVariant(fini() and "primary" or "secondary") end
    end

    -- gauche : identifier (défile si les indices repliés dépassent la hauteur)
    local gauche = vgui.Create("LimuleUIScroll", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(400))
    gauche:DockMargin(0, 0, S(26), 0)
    entete(gauche, L("fen.etape1"))
    for i = 1, #M.Types do ligneType(gauche, i) end

    -- droite : neutraliser, puis le carnet
    local droite = vgui.Create("Panel", corps)
    droite:Dock(FILL)
    entete(droite, L("fen.etape2"))
    local g = grilleActions(droite)
    g.PaintOver = function(s, w, h)
        if etat and etat.ident == 0 then
            local C = UI.Colors
            K.Cadre(0, 0, w, h, S(10), UI.Alpha(C.Bg, 200))
            local texte, font = L("fen.verrou"), K.Font(19, 600)
            local tw = UI.TextW(texte, font)
            local x = math.Round((w - tw - S(28)) / 2)
            UI.DrawIcon("lock-simple", x + S(10), h / 2, 18, C.Text2, "bold")
            UI.TextMid(texte, font, x + S(28), h / 2, C.Text2)
        end
    end
    entete(droite, L("fen.carnet"), 16)
    fen.carnet = carnet(droite)
    return fen
end

local function rafraichir(ancien)
    if not IsValid(fen) then return end
    fen:SetTitre(L("fen.titre", { n = etat.id }), L("fen.sous", { c = etat.case }))
    -- réponse reçue : boutons rendus, mais pas avant que le serveur accepte le geste suivant
    attente = dernierGeste + ECART_GESTES
    local c = fen.carnet
    if IsValid(c) and IsValid(c.contenu) then
        c.contenu:InvalidateLayout(true)
        c:InvalidateLayout(true)
        timer.Simple(0, function()
            if IsValid(c) and c.GetVBar then
                local vb = c:GetVBar()
                if IsValid(vb) then vb:AnimateTo(c.contenu:GetTall(), 0.2) end
            end
        end)
    end
    for _, p in ipairs(fen:Corps():GetChildren()) do p:InvalidateLayout(true) end
    -- sons selon ce qui vient de se passer
    if ancien and ancien.etat ~= etat.etat then
        if etat.etat == ETAT.SAUTEE then K.Son("echec")
        elseif etat.etat == ETAT.NEUTRALISEE or etat.etat == ETAT.DETRUITE then K.Son("succes")
        else K.Son("alerte") end
    elseif ancien and ancien.ident == 0 and etat.ident ~= 0 then
        K.Son(etat.ident == etat.vrai and "succes" or "echec")
    elseif ancien and #etat.journal > #ancien.journal then
        local der = etat.journal[#etat.journal]
        K.Son(der and der.ton == TON.ALERTE and "alerte" or "indice")
    end
end

A.Net.Receive("mines.mine", function(d)
    local ancien = etat
    local meme = ancien and ancien.session == d.session and ancien.id == d.id
    if not d.ouvrir and not (meme and IsValid(fen)) then return end
    etat = d
    if d.ouvrir and not (meme and IsValid(fen)) then
        attente, dernierGeste = 0, -10
        ouvrir()
    else
        rafraichir(meme and ancien or nil)
    end
end)

-- Fin d'exercice : le serveur montre les mines manquées puis ouvre le débriefing. La fenêtre de mine se ferme
-- tout de suite (la session dure encore pendant la révélation : enExercice() ne suffit pas), les jalons s'effacent.
A.Net.Receive("mines.fin", function(d)
    if IsValid(fen) and etat and etat.session == d.session then fen:Fermer() end
    M.Jalons = {}
end)

