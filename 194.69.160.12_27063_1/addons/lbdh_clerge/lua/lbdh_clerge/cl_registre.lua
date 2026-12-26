-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_registre.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · registre paroissial (client)
    ---------------------------------------------------------------------------
    Une seule vue : recherche en haut, les lignes du registre (les plus
    récentes d'abord), et pour un prêtre le formulaire d'inscription en bas.
    Les ajouts d'autres prêtres arrivent en direct tant que la fenêtre est
    ouverte ; à la fermeture on prévient le serveur de ne plus rien envoyer.

    Refait le 10/11 avec LimuleLib v3 : fenêtre de K.Fenetre (cl_theme.lua),
    recherche et champs en LimuleUIEntry, liste en LimuleUIScroll, types d'acte
    et « Inscrire » en LimuleUIButton, croix d'une ligne en LimuleUIIconButton,
    question « Rayer… ? » par UI.Confirm (avant : Derma_Query). Lignes dessinées
    par UI.RoundRect et UI.TextMid, casse normale.
    Même disposition ; le nom de la paroisse est passé dans l'en-tête.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI

local R = { lignes = {}, total = 0 }

local function lireCompresse()
    local n = net.ReadUInt(16)
    if n == 0 then return nil end
    local data = util.Decompress(net.ReadData(n))
    return data and util.JSONToTable(data)
end

--[[---------------------------------------------------------------------------
    UNE LIGNE DU REGISTRE
-----------------------------------------------------------------------------]]

local function creerLigne(UI, liste, largeur, ligne)
    local S = UI.S
    local p = vgui.Create("Panel", liste)
    p:Dock(TOP)
    p:DockMargin(0, 0, S(6), S(6))

    local droite = R.peutRayer and S(46) or S(14)
    local policeNote = UI.Font(13, 500)
    -- texte du joueur : coupé tel quel, jamais traduit
    local note = (ligne.note and ligne.note ~= "") and UI.Wrap(ligne.note, policeNote, math.floor(largeur * 0.62)) or {}
    local pasNote = UI.LineH(policeNote) + S(1)
    p:SetTall(S(56) + #note * pasNote + (#note > 0 and S(6) or 0))

    local croix
    p.Paint = function(s, w, h)
        local Co = UI.Colors
        local hov = UI.Anim(s, "h", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 20)
        UI.RoundRect(0, 0, w, h, S(8), hov > 0 and UI.Mix(Co.Line, Co.Line2, hov) or Co.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, hov > 0 and UI.Mix(Co.Surface2, Co.Surface3, hov) or Co.Surface2)
        UI.RoundRect(S(8), S(10), S(4), h - S(20), S(2), Co.Accent)

        local f13 = UI.Font(13, 500)
        local gauche, fin = S(22), w - droite
        local dw = UI.TextMid("le " .. (ligne.d or "?"), f13, fin, S(18), Co.Text3, TEXT_ALIGN_RIGHT)
        UI.TextMidFit(s, ligne.t or "?", UI.Font(13, 700), gauche, S(18), fin - dw - S(16) - gauche, Co.Accent)
        local pw = 0
        if ligne.par and ligne.par ~= "" then
            pw = UI.TextMid("par " .. ligne.par, f13, fin, S(39), Co.Text3, TEXT_ALIGN_RIGHT) + S(16)
        end
        UI.TextMidFit(s, ligne.n or "", UI.Font(14, 700), gauche, S(39), fin - pw - gauche, Co.Text)

        for i, t in ipairs(note) do
            UI.Text(t, policeNote, gauche, S(52) + (i - 1) * pasNote, Co.Text2)
        end

        -- la croix ne se montre qu'au survol de la ligne
        if IsValid(croix) then
            local a = math.Round(255 * hov)
            if croix:GetAlpha() ~= a then croix:SetAlpha(a) end
        end
    end

    if R.peutRayer then
        croix = vgui.Create("LimuleUIIconButton", p)
        croix:SetIcon("x", 14)
        croix:SetTip(K.Tr("Rayer cette ligne"))
        croix:SetAlpha(0)
        p.PerformLayout = function(_, w)
            croix:SetPos(w - S(8) - croix:GetWide(), S(4))
        end
        -- rouge du thème au survol, relu à chaque dessin
        local peindre = vgui.GetControlTable("LimuleUIIconButton").Paint
        croix.Paint = function(s, w, h)
            s.hot = UI.Colors.Bad
            return peindre(s, w, h)
        end
        croix.DoClick = function()
            UI.Confirm({
                kind = "danger",
                title = K.Tr("Registre paroissial"),
                text = K.Tr("Rayer « " .. (ligne.t or "") .. " — " .. (ligne.n or "") .. " » du registre ?"),
                confirm = K.Tr("Rayer"),
                cancel = K.Tr("Annuler"),
                guard = false, -- une seule confirmation, comme avant
                onConfirm = function()
                    net.Start("lbdh_clerge_reg_suppr")
                        net.WriteEntity(R.ent)
                        net.WriteUInt(ligne.id or 0, 32)
                    net.SendToServer()
                end,
            })
        end
    end

    return p
end

--[[---------------------------------------------------------------------------
    FENÊTRE
-----------------------------------------------------------------------------]]

local function correspond(ligne, filtre)
    if filtre == "" then return true end
    local foin = string.lower((ligne.t or "") .. " " .. (ligne.n or "") .. " " .. (ligne.note or "") .. " " .. (ligne.par or ""))
    return string.find(foin, filtre, 1, true) ~= nil
end

local function remplir()
    local fr = K.Ouvertes.Registre
    if not IsValid(fr) or not IsValid(fr.liste) then return end
    local UI = K.v3()
    if not UI then return end
    local liste = fr.liste
    liste:Clear()

    local filtre = string.lower(fr.recherche:GetValue() or "")
    local n = 0
    for _, ligne in ipairs(R.lignes) do
        if correspond(ligne, filtre) then
            creerLigne(UI, liste, fr.largeurListe, ligne)
            n = n + 1
        end
    end

    if n == 0 then
        local vide = vgui.Create("Panel", liste)
        vide:Dock(TOP)
        vide:SetTall(UI.S(60))
        vide.Paint = function(_, w, h)
            UI.TextMid(#R.lignes == 0 and "Le registre est encore vierge." or "Aucune ligne ne correspond.",
                UI.Font(14, 500), w / 2, h / 2, UI.Colors.Text3, TEXT_ALIGN_CENTER)
        end
    end
end

local function ouvrir()
    local UI = K.v3()
    if not UI then return K.SansLib() end
    local S = UI.S

    local fr = K.Fenetre(UI, {
        cle = "Registre", w = 820, h = 720,
        icone = "notebook", titre = "Registre paroissial", aide = K.Paroisse(R.paroisse),
        refaire = ouvrir,
        surFermer = function()
            net.Start("lbdh_clerge_reg_fermer")
            net.SendToServer()
        end,
    })
    local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
    local dedans = W - 2 * pad

    -- Le registre retiré du monde (rangé, supprimé par le staff) : la fenêtre se ferme, comme la carte
    -- stratégique et la radio fixe (vu en jeu le 10/11 : elle restait ouverte sur un objet disparu).
    local penser = fr.Think
    fr.Think = function(s)
        if penser then penser(s) end
        if R.ent ~= nil and not IsValid(R.ent) and not s.ferme then s.Fermer() end
    end

    -- Recherche (le texte d'attente est dessiné par le moteur : traduit ici)
    local attente = K.Tr("Chercher parmi " .. R.total .. " acte(s)…")
    local recherche
    if UI.SearchField then
        recherche = UI.SearchField(fr, attente)
        recherche.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
    else
        recherche = vgui.Create("LimuleUIEntry", fr)
        recherche:SetPlaceholder(attente)
    end
    recherche.entry.LBDH_LangueBrut = true
    recherche.entry.AllowInput = function(e) return #e:GetValue() >= 60 end
    recherche:SetPos(bx + pad, fr.hautY)
    recherche:SetSize(dedans, S(38))
    recherche.noEnterSound = true
    recherche.OnChange = function() remplir() end
    fr.recherche = recherche

    local basListe = by + H - pad

    -- Formulaire (prêtres) : types d'acte en pastilles, puis noms, note et « Inscrire »
    if R.peutEcrire then
        local typeChoisi = L.Config.Registre.Types[1]
        local pastilles, parType = {}, {}
        local function marquer()
            for t, b in pairs(parType) do b:SetVariant(t == typeChoisi and "primary" or "secondary") end
        end
        for _, t in ipairs(L.Config.Registre.Types) do
            if t ~= "Messe" then
                local b = K.Bouton(UI, fr, t, "secondary", nil, nil, S(28))
                b.DoClick = function()
                    typeChoisi = t
                    marquer()
                end
                pastilles[#pastilles + 1] = b
                parType[t] = b
            end
        end
        marquer()

        local m = S(12)
        local hPastilles = K.Flot(UI, pastilles, 0, 0, dedans - 2 * m, S(28))
        local formH = m + hPastilles + S(10) + S(38) + m
        local fx, fy = bx + pad, by + H - pad - formH
        K.Flot(UI, pastilles, fx + m, fy + m, dedans - 2 * m, S(28))
        basListe = fy - S(12)
        fr.forme = { fx, fy, dedans, formH }

        local ly = fy + m + hPastilles + S(10)
        local inscrireW = S(140)
        local champsW = dedans - 2 * m - inscrireW - S(8)
        local nomsW = math.floor((champsW - S(8)) * 0.45)

        local noms = K.Champ(UI, fr, "Nom(s)", 120)
        noms:SetPos(fx + m, ly)
        noms:SetWide(nomsW)
        noms.OnChange = function(s) if s.error then s:SetError(false) end end

        local note = K.Champ(UI, fr, "Note (facultatif) : parrain, lieu…", 160)
        note:SetPos(fx + m + nomsW + S(8), ly)
        note:SetWide(champsW - nomsW - S(8))

        local inscrire = K.Bouton(UI, fr, "Inscrire", "primary", "pen-nib", inscrireW, S(38))
        inscrire:SetPos(fx + dedans - m - inscrireW, ly)

        local function envoyer()
            local n = string.Trim(noms:GetValue() or "")
            if n == "" then
                noms:SetError(true)
                noms:Focus()
                UI.Sound("error")
                return
            end
            net.Start("lbdh_clerge_reg_ajout")
                net.WriteEntity(R.ent)
                net.WriteString(typeChoisi)
                net.WriteString(n)
                net.WriteString(string.Trim(note:GetValue() or ""))
            net.SendToServer()
            noms:SetValue("")
            note:SetValue("")
        end
        inscrire.DoClick = envoyer
        noms.noEnterSound, note.noEnterSound = true, true
        noms.OnEnter, note.OnEnter = envoyer, envoyer
    end

    local ly = fr.hautY + S(38) + S(12)
    fr.liste = vgui.Create("LimuleUIScroll", fr)
    fr.liste:SetPos(bx + pad, ly)
    fr.liste:SetSize(dedans, basListe - ly)
    fr.largeurListe = dedans - S(8) -- barre de défilement

    -- carte du formulaire, sous ses champs
    local peindre = fr.Paint
    fr.Paint = function(s, w, h)
        peindre(s, w, h)
        if s.forme then K.Carte(UI, s.forme[1], s.forme[2], s.forme[3], s.forme[4]) end
    end

    remplir()
    return fr
end

net.Receive("lbdh_clerge_reg_ouvrir", function()
    R.paroisse   = net.ReadString()
    R.peutEcrire = net.ReadBool()
    R.peutRayer  = net.ReadBool()
    R.total      = net.ReadUInt(16)
    R.lignes     = lireCompresse() or {}

    -- Le registre visé : le plus proche du joueur (pour la vérif de distance serveur).
    local ply, meilleur, d = LocalPlayer(), nil, math.huge
    for _, e in ipairs(ents.FindByClass("ent_lbdh_registre")) do
        local dd = e:GetPos():DistToSqr(ply:GetPos())
        if dd < d then meilleur, d = e, dd end
    end
    R.ent = meilleur

    ouvrir()
end)

net.Receive("lbdh_clerge_reg_maj", function()
    local action = net.ReadString()

    if action == "ajout" then
        local ligne = lireCompresse()
        if istable(ligne) then
            table.insert(R.lignes, 1, ligne)
            R.total = R.total + 1
        end
    elseif action == "suppr" then
        local id = net.ReadUInt(32)
        for i, ligne in ipairs(R.lignes) do
            if ligne.id == id then table.remove(R.lignes, i) break end
        end
        R.total = math.max(0, R.total - 1)
    end

    remplir()
end)

