-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/mines/10_poste.lua
-- client/mines/10_poste.lua : fenêtre du panneau du champ de mines ([E] sur lbdh_entr_mines_champ).
-- Sans exercice : choix du niveau (3 cartes), consigne et outils selon le camp, réglages du champ pour le staff,
-- bouton Commencer. Pendant l'exercice : trouvées / traitées / temps restant, bouton Rendre le champ.
-- Le client propose ; le serveur vérifie tout (champ, distance, niveau, champ libre, perm du staff).
local E = LBDH_ENTR
local K = E.UI
local M = E.Mines
local UI = Limule.UI
local A = E.A
local S = UI.S

local function L(cle, vars) return Limule.L("lbdh_entr.mines." .. cle, vars) end

M.ChoixNiveau = M.ChoixNiveau or 1

-- Multiplicateur lisible : 0.8 -> « 0,8 », 1 -> « 1 », 1.25 -> « 1,25 » (séparateur décimal de la langue).
function M.FormatMult(x)
    local t = string.format("%.2f", tonumber(x) or 1)
    t = t:gsub("0+$", "")
    t = t:gsub("%.$", "")
    return (t:gsub("%.", L("virgule")))
end

-- Bloc de texte replié : la hauteur suit la largeur. getTexte() relu au dessin.
local function paragraphe(parent, getTexte, px, poids, colCle, bas)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, S(bas or 10))
    p.PerformLayout = function(s, w)
        local h = K.Paragraphe(getTexte(), px, poids, 0, 0, w, nil, false)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    p.Paint = function(s, w)
        K.Paragraphe(getTexte(), px, poids, 0, 0, w, UI.Colors[colCle or "Text"])
    end
    return p
end

local function entete(parent, texte, haut)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(26))
    p:DockMargin(0, S(haut or 0), 0, S(4))
    p.Paint = function() K.Texte(texte, 15, 700, 0, 0, UI.Colors.Text3) end
    return p
end

-- === Carte de niveau ==================================================================

local function carteNiveau(parent, n, data)
    local N = M.Niveaux[n]
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(10))
    local desc = function()
        local special = Limule.I18n.Known["lbdh_entr.mines.niv." .. n .. "_" .. data.camp]
        return special and L("niv." .. n .. "_" .. data.camp) or L("niv." .. n .. ".desc")
    end
    local pied = function()
        return L("duree", { t = K.Duree(N.temps) }) .. "  ·  " .. L("mult", { m = M.FormatMult(N.mult) })
    end
    b.PerformLayout = function(s, w)
        local h = S(16) + S(26) + K.Paragraphe(desc(), 15, 500, 0, 0, w - S(90), nil, false) + S(8) + S(20) + S(14)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local choisi = M.ChoixNiveau == n
        local hov = UI.Anim(s, "h", (s:IsHovered() and s:IsEnabled()) and 1 or 0, 16)
        local sel = UI.Anim(s, "s", choisi and 1 or 0, 14)
        local fond = UI.Mix(C.Surface1, C.Accent, 0.04 + 0.08 * sel + 0.03 * hov)
        K.Cadre(0, 0, w, h, S(10), fond, choisi and C.Accent or (hov > 0.5 and C.Line2 or C.Line))
        -- pastille du numéro
        local cx, cy = S(38), S(16) + S(22)
        UI.Dot(cx, cy, S(44), choisi and C.Accent or C.Surface3)
        K.TexteMid(tostring(n), 25, 700, cx, cy, choisi and C.OnAccent or C.Text, TEXT_ALIGN_CENTER)
        local x = S(76)
        -- le numéro est dans la pastille : le titre ne donne que le nom du niveau
        K.TexteMid(L("niv." .. n .. ".nom"), 19, 700, x, S(16) + S(12), C.Text)
        local hd = K.Paragraphe(desc(), 15, 500, x, S(16) + S(28), w - x - S(14), C.Text2)
        K.Texte(pied(), 15, 600, x, S(16) + S(28) + hd + S(8), choisi and C.Accent or C.Text3)
        return true
    end
    b.DoClick = function()
        if M.ChoixNiveau ~= n then
            M.ChoixNiveau = n
            K.Son("choix")
        end
    end
    return b
end

-- === Réglages du staff ==================================================================

local function reglages(parent, data)
    local C0 = M.Champ
    local boite = vgui.Create("Panel", parent)
    boite:Dock(TOP)
    boite:DockMargin(0, S(6), 0, 0)
    boite:DockPadding(S(16), S(12), S(16), S(14))
    boite.Paint = function(s, w, h) K.Carte(0, 0, w, h) end

    entete(boite, L("reglages"))
    paragraphe(boite, function() return L("reglages_desc") end, 15, 500, "Text2", 8)

    local vals = { largeur = data.largeur, profondeur = data.profondeur }
    local function ligne(cle, min, max)
        local p = vgui.Create("Panel", boite)
        p:Dock(TOP)
        p:SetTall(S(36))
        local sl = vgui.Create("LimuleUISlider", p)
        sl:SetMinMax(min, max):SetDecimals(0):SetValue(vals[cle])
        sl:SetFormat(function(v) return L("metres", { n = v }) end)
        sl.OnChange = function(_, v) vals[cle] = v end
        p.PerformLayout = function(s, w, h)
            sl:SetPos(S(110), 0)
            sl:SetSize(w - S(110), h)
        end
        p.Paint = function(s, w, h) K.TexteMid(L(cle), 15, 600, 0, h / 2, UI.Colors.Text) end
    end
    ligne("largeur", C0.LargeurMin, C0.LargeurMax)
    ligne("profondeur", C0.ProfondeurMin, C0.ProfondeurMax)

    -- aide sur sa propre ligne (repliée), puis le bouton seul à droite
    paragraphe(boite, function() return L("sauver_aide") end, 15, 500, "Text3", 0):DockMargin(0, S(8), 0, 0)
    local bas = vgui.Create("Panel", boite)
    bas:Dock(TOP)
    bas:SetTall(S(34))
    bas:DockMargin(0, S(8), 0, 0)
    local ok = K.Bouton(bas, L("appliquer"), function()
        if not IsValid(data.champ) then return K.Son("refus") end
        A.Net.SendToServer("mines.regler", { champ = data.champ, largeur = vals.largeur, profondeur = vals.profondeur })
    end, { variant = "secondary", icone = "ruler", petit = true })
    bas.PerformLayout = function(s, w, h) ok:SetPos(w - ok:GetWide(), math.Round((h - ok:GetTall()) / 2)) end
    -- hauteur calculée (en-tête, textes repliés à la largeur, deux curseurs, aide, bouton, marges)
    boite.PerformLayout = function(s, w)
        local lw = w - S(32)
        local h = S(12) + S(30) + K.Paragraphe(L("reglages_desc"), 15, 500, 0, 0, lw, nil, false) + S(8)
            + S(36) * 2 + S(8) + K.Paragraphe(L("sauver_aide"), 15, 500, 0, 0, lw, nil, false)
            + S(8) + S(34) + S(14)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
end

-- === Outils (colonne de droite) ===========================================================

local OUTILS = {
    { icone = "headphones", titre = function(c) return L("outil.detecteur_" .. c) end,
      desc = function(c) return L("outil.detecteur_desc_" .. c) end },
    { icone = "ruler", titre = function() return L("outil.sonde") end, desc = function() return L("outil.sonde_desc") end },
    { icone = "wrench", titre = function() return L("outil.mine") end, desc = function() return L("outil.mine_desc") end },
    { icone = "footprints", titre = function() return L("outil.pied") end, desc = function() return L("outil.pied_desc") end },
}

local function ligneOutil(parent, o, camp)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, S(10))
    p.PerformLayout = function(s, w)
        local h = math.max(S(40), S(24) + K.Paragraphe(o.desc(camp), 15, 500, 0, 0, w - S(54), nil, false))
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    p.Paint = function(s, w)
        local C = UI.Colors
        UI.RoundRect(0, 0, S(40), S(40), S(10), UI.Mix(C.Surface2, C.Accent, 0.12))
        UI.DrawIcon(o.icone, S(20), S(20), 20, C.Accent, "bold")
        K.Texte(o.titre(camp), 19, 600, S(54), 0, C.Text)
        K.Paragraphe(o.desc(camp), 15, 500, S(54), S(24), w - S(54), C.Text2)
    end
end

-- === Fenêtre ==============================================================================

local function ouvrirChoix(data)
    local f = K.Fenetre({
        titre = L("titre"),
        sousTitre = L("sous") .. " · " .. L("camp." .. data.camp),
        icone = "flag-pennant",
        largeur = 1040, hauteur = data.staff and 860 or 640,
    })
    local corps = f:Corps()
    M.ChoixNiveau = math.Clamp(M.ChoixNiveau or 1, 1, #M.Niveaux)

    -- pied : spécialité + Commencer
    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))
    pied:DockMargin(0, S(14), 0, 0)
    local occupe = data.occupe
    local libelle = occupe and L("occupe", { nom = occupe }) or L("commencer")
    local go = K.Bouton(pied, libelle, function(b)
        if not IsValid(data.champ) or b:IsBusy() then return end
        b:SetBusy(true)
        A.Net.SendToServer("mines.commencer", { champ = data.champ, niveau = M.ChoixNiveau })
        -- le serveur répond par le bandeau d'exercice, ou par une notification qui dit pourquoi il refuse
        f:Fermer()
    end, { variant = "primary", icone = "play" })
    go:SetBusy(false, "…")
    if occupe then go:SetEnabled(false) end
    pied.PerformLayout = function(s, w, h) go:SetPos(w - go:GetWide(), math.Round((h - go:GetTall()) / 2)) end
    pied.Paint = function(s, w, h)
        local C = UI.Colors
        local col = data.speOk and C.Ok or C.Text3
        UI.Dot(S(6), h / 2, S(10), col)
        UI.TextMidFit(s, data.speOk and L("spe_ok") or L("spe_non"), K.Font(15, 500), S(20), h / 2,
            w - go:GetWide() - S(40), C.Text2)
    end

    -- gauche : niveaux (+ réglages staff), défile si besoin (version staff : ~700 px de contenu en 1080p)
    local gauche = vgui.Create("LimuleUIScroll", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(440))
    gauche:DockMargin(0, 0, S(28), 0)
    entete(gauche, L("niveaux_titre"))
    for n = 1, #M.Niveaux do carteNiveau(gauche, n, data) end
    if data.staff then reglages(gauche, data) end

    -- droite : consigne, outils, source (défile si besoin)
    local droite = vgui.Create("LimuleUIScroll", corps)
    droite:Dock(FILL)
    entete(droite, L("consigne_titre"))
    paragraphe(droite, function() return L("consigne." .. data.camp) end, 19, 500, "Text", 16)
    entete(droite, L("outils_titre"))
    for _, o in ipairs(OUTILS) do ligneOutil(droite, o, data.camp) end
    paragraphe(droite, function() return L("source") end, 15, 500, "Text3", 4)

    return f
end

local function stat(parent, titre, valeur, frac)
    local p = vgui.Create("Panel", parent)
    p.Paint = function(s, w, h)
        local C = UI.Colors
        K.Carte(0, 0, w, h)
        local cx, cy = w / 2, S(58)
        if frac then
            K.Anneau(cx, cy, S(34), S(6), frac(), nil, UI.PanelAlpha(s))
        else
            UI.Dot(cx, cy, S(68), UI.Mix(C.Surface2, C.Accent, 0.12))
        end
        K.TexteMid(valeur(), 25, 700, cx, cy, C.Text, TEXT_ALIGN_CENTER)
        K.TexteMid(titre, 15, 600, cx, h - S(22), C.Text2, TEXT_ALIGN_CENTER)
    end
    return p
end

local function ouvrirEnCours(data)
    local f = K.Fenetre({
        titre = L("titre"),
        sousTitre = L("niveau", { n = data.niveau }) .. " · " .. L("niv." .. data.niveau .. ".nom"),
        icone = "flag-pennant",
        largeur = 640, hauteur = 430,
    })
    local corps = f:Corps()
    local finCl = CurTime() + data.reste
    local total = M.Niveaux[data.niveau] and M.Niveaux[data.niveau].temps or math.max(data.reste, 1)

    entete(corps, L("en_cours"), 4)
    local grille = vgui.Create("Panel", corps)
    grille:Dock(TOP)
    grille:SetTall(S(140))
    local cartes = {
        stat(grille, L("en_cours_trouvees"), function()
            return data.total > 0 and (data.trouvees .. " / " .. data.total) or tostring(data.trouvees)
        end),
        stat(grille, L("en_cours_traitees"), function() return tostring(data.traitees) end),
        stat(grille, L("en_cours_reste"), function()
            local r = math.max(0, math.ceil(finCl - CurTime()))
            return string.format("%d:%02d", math.floor(r / 60), r % 60)
        end, function() return math.max(0, finCl - CurTime()) / total end),
    }
    grille.PerformLayout = function(s, w, h)
        local gap = S(12)
        local cw = math.floor((w - gap * 2) / 3)
        for i, c in ipairs(cartes) do
            c:SetPos((i - 1) * (cw + gap), 0)
            c:SetSize(cw, h)
        end
    end

    paragraphe(corps, function() return L("rendre_desc") end, 15, 500, "Text2", 0):DockMargin(0, S(16), 0, 0)

    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))
    local continuer = K.Bouton(pied, L("continuer"), function() f:Fermer() end, { variant = "ghost" })
    local rendre = K.Bouton(pied, L("rendre"), function()
        UI.Confirm({
            kind = "warn",
            title = "lbdh_entr.mines.rendre_titre",
            text = "lbdh_entr.mines.rendre_desc",
            confirm = "lbdh_entr.mines.rendre_ok",
            width = 440,
            onConfirm = function()
                A.Net.SendToServer("mines.rendre", { session = data.session })
                if IsValid(f) then f:Fermer() end
            end,
        })
    end, { variant = "danger", icone = "flag-checkered" })
    pied.PerformLayout = function(s, w, h)
        rendre:SetPos(w - rendre:GetWide(), math.Round((h - rendre:GetTall()) / 2))
        continuer:SetPos(w - rendre:GetWide() - S(10) - continuer:GetWide(), math.Round((h - continuer:GetTall()) / 2))
    end
    return f
end

A.Net.Receive("mines.poste", function(data)
    if data.enCours then
        ouvrirEnCours(data)
    else
        ouvrirChoix(data)
    end
end)

