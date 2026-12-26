-- oink.industries
-- lua source: addons/lbdh_setspawn_batch/lua/lbdh_setspawn_batch/cl_menu.lua
--[[ LBDH - Spawns de jobs en masse : menu du staff. CLIENT.

     Ouverture : !setspawns / /setspawns sans argument (message lbdh_ssb_open), ou la commande console
     lbdh_setspawns (utile si les commandes de chat sont indisponibles).

     Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       - la zone de collage est un LimuleUIEntry sur plusieurs lignes, la recherche un champ de la lib ;
       - les deux listes déroulantes sont des LimuleUISelect, les boutons des LimuleUIButton, la croix un
         LimuleUIIconButton, la liste des jobs un LimuleUIScroll ;
       - le cadre, les cartes et les textes sont dessinés par UI.RoundRect, UI.DrawIcon, UI.Text et UI.TextMid,
         couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20) ;
       - la confirmation passe par UI.Confirm, le retour d'action par Limule.Notify (envoyé par le serveur).
     Avant : DFrame, DComboBox, DListView, DLabel, polices Roboto et Consolas, palette en dur, Derma_Query.
     Sans la lib v3, la commande répond dans le chat (les commandes de chat avec arguments marchent toujours).

     Reprise du 10/11 après relecture : voile lu dans UI.Colors.Veil, texte d'attente de la recherche traduit,
     son de fermeture, Échap par OnPauseMenuShow (plus de clignotement du menu du jeu), une ligne cochée le
     reste tant qu'elle est affichée, symbole de camp retiré du nom des jobs, privilège demandé avant
     d'ouvrir par la console.

     Même disposition qu'avant. À gauche la zone de collage : on y jette la liste des jobs telle qu'on l'a (une
     commande par ligne, des « /setspawn xxx » recopiés, une énumération à virgules, avec ou sans commentaires) ;
     la ligne du dessous dit en direct combien de jobs sont reconnus et lesquels ne le sont pas. À droite tous
     les jobs du serveur, filtrables : un clic coche une ligne, un double-clic ajoute sa commande à la liste,
     le bouton ajoute toutes les lignes cochées. En bas l'action, la position, les boutons et le rapport.

     Rien n'est décidé ici : le texte part tel quel au serveur, qui le ré-analyse et vérifie le privilège. ]]

local M = LBDH_SetSpawnBatch

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISelect" }
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Mix and UI.Alpha and UI.Anim
        and UI.Sound and UI.Confirm) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Deux cas lui échappent,
     traduits ici : la fenêtre d'UI.Confirm, qui coupe ses textes en lignes avant de les dessiner, et le texte
     d'attente d'un champ, que le moteur dessine lui-même. ]]
local function Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--[[ Nom d'un job sans le symbole de camp en tête (✠, ✪) : Manrope ne les a pas, ils sortent en petit rectangle.
     Même remède que l'armurerie (V.JobLabel de limule_kits). Traduit d'abord : la version anglaise connaît le
     nom entier, symbole compris. Le camp reste lisible dans la colonne des commandes. ]]
local function NomAffiche(job)
    local nom = Tr(tostring(job.name or ""))
    for _ = 1, 3 do
        local s = string.gsub(nom, "^[\226-\239][\128-\191][\128-\191]%s*", "")
        if s == nom then break end
        nom = s
    end
    nom = string.Trim(nom)
    return nom ~= "" and nom or job.command
end

--[[ Aide dessinée dans la zone de collage tant qu'elle est vide : t = phrase, c = exemple à coller (police à
     chasse fixe), n = remarque à droite de l'exemple. ]]
local AIDE = {
    { t = "Colle ici ta liste de jobs. Tout ce qui suit fonctionne :" },
    {},
    { c = "specialite_all_mg" },
    { c = "specialite_all_funker" },
    {},
    { c = "/setspawn specialite_all_sturm" },
    { c = "!setspawn specialite_us_mg", n = "Préfixes / ! et commentaires ignorés" },
    {},
    { c = "specialite_us_radio, specialite_us_assault" },
    {},
    { c = "specialite_all_*", n = "Joker : tous les jobs qui commencent ainsi" },
}

-- Ligne de rapport : icône et couleur (nom dans UI.Colors) selon l'état.
local GENRES = {
    repos = { "info", "Text3" },
    envoi = { "paper-plane-tilt", "Text2" },
    ok    = { "check-circle", "Ok" },
    warn  = { "warning", "Warn" },
    bad   = { "x-circle", "Bad" },
}

local QUESTIONS = {
    [M.MODE_SET]    = "Remplacer le spawn de %d job(s) ?",
    [M.MODE_ADD]    = "Ajouter un spawn à %d job(s) ?",
    [M.MODE_REMOVE] = "Supprimer les spawns de %d job(s) ?",
}

local DELAI_SERVEUR = 1.1 -- le serveur refuse une deuxième application dans la seconde
local ATTENTE_MAX   = 10  -- secondes sans réponse avant de rendre la main

function M.OpenMenu(texte)
    local garde = isstring(texte) and texte or nil
    if IsValid(M.Menu) then
        -- rouvert pendant qu'il est ouvert : la liste déjà collée est gardée
        if not garde and IsValid(M.Menu.champ) then garde = M.Menu.champ:GetValue() end
        M.Menu:Remove()
    end

    local UI = UIv3()
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Spawns] ", color_white,
            "Le menu demande LimuleLib v3. Sans elle : /setspawns, /addspawns ou /removespawns suivis des commandes de jobs.")
        return
    end

    local S = UI.S
    local Minus = (Limule.String and Limule.String.Lower) or string.lower
    local pad, ecart = S(20), S(12)
    local W = math.min(S(1160), ScrW() - S(40))
    local H = math.min(S(700), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    -- trois zones sous l'en-tête : carte de gauche (collage), carte de droite (jobs), bandeau du bas (actions)
    local hautY = by + S(80)
    local basH = S(104)
    local basY = by + H - pad - basH
    local carteH = basY - ecart - hautY
    local droiteW = math.min(S(480), math.floor((W - 2 * pad - ecart) * 0.45))
    local gaucheW = W - 2 * pad - ecart - droiteW
    local gx = bx + pad
    local dx = gx + gaucheW + ecart

    -- liste des jobs dans la carte de droite : deux colonnes (nom, commande)
    local lx, ly, lw = dx + S(12), hautY + S(106), droiteW - S(24)
    local lh = carteH - S(106) - S(34) - S(12) - S(10)
    local ligneH = S(30)

    -- bandeau du bas
    local selX = bx + pad + S(14)
    local modeW, posW = S(290), S(180)
    local ctlY, ctlH = basY + S(32), S(38)
    local appW, vidW = S(150), S(100)

    local _, jobs = M.BuildJobIndex()

    -- la colonne des commandes prend la largeur de la plus longue (c'est elle qu'on recopie) ; le nom a le reste
    local col2
    do
        local mono, large = UI.Font(13, 400, { mono = true }), 0
        for _, job in ipairs(jobs) do large = math.max(large, UI.TextW(job.command, mono)) end
        col2 = lw - math.Clamp(large + S(20), S(140), math.floor(lw * 0.6))
    end

    local analyse = { tokens = {}, resolved = {}, unknown = {}, reconnus = "", inconnus = "" }
    local rapport = { genre = "repos", texte = "Le rapport d'application s'affichera ici." }
    local selection, visibles, filtre = {}, 0, ""
    local attente, envoiA = false, 0
    local champ, liste, appliquer, ajouter, selMode, selPos

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local fr = vgui.Create("EditablePanel")
    M.Menu = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.16, 0)

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        -- une liste déroulante encore ouverte se referme avec la fenêtre (sans son : celui de la fenêtre suffit)
        if IsValid(selMode) then selMode:CloseDrop(true) end
        if IsValid(selPos) then selPos:CloseDrop(true) end
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    local function Carte(C, x, y, w, h)
        UI.RoundRect(x, y, w, h, S(10), C.Line)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, C.Surface2)
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        local f13 = UI.Font(13, 500)
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("map-pin", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Spawns de jobs en masse", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Pose, ajoute ou efface le spawn de plusieurs jobs d'un coup", f13, tx, by + pad + S(29), C.Text2)

        -- carte de gauche : carte et position en haut, compteur en bas (la zone de collage est entre les deux)
        Carte(C, gx, hautY, gaucheW, carteH)
        local cy = hautY + S(21)
        UI.TextMid(string.format("Carte : %s", game.GetMap()), f13, gx + S(14), cy, C.Text2)
        local ply = LocalPlayer()
        if IsValid(ply) then
            local pos = ply:GetPos()
            UI.TextMid(string.format("Ta position : %d, %d, %d", math.Round(pos.x), math.Round(pos.y), math.Round(pos.z)),
                f13, gx + gaucheW - S(14), cy, C.Text3, TEXT_ALIGN_RIGHT)
        end

        cy = hautY + carteH - S(21)
        local x = gx + S(14)
        local nr, ni = #analyse.resolved, #analyse.unknown
        if #analyse.tokens == 0 then
            UI.DrawIcon("clipboard-text", x + S(7), cy, 14, C.Text3)
            UI.TextMid("Colle ta liste ci-dessus.", f13, x + S(22), cy, C.Text3)
        else
            local col = ni == 0 and C.Ok or (nr > 0 and C.Warn or C.Bad)
            UI.DrawIcon(ni == 0 and "check-circle" or (nr > 0 and "warning" or "x-circle"), x + S(7), cy, 14, col)
            local tw = UI.TextMid(analyse.reconnus, f13, x + S(22), cy, ni == 0 and C.Ok or C.Text)
            if ni > 0 then
                UI.TextMidFit(fr, analyse.inconnus, f13, x + S(22) + tw + S(14), cy,
                    gaucheW - S(28) - S(22) - tw - S(14), col)
            end
        end

        -- carte de droite : titre, nombre de jobs affichés, en-tête des deux colonnes
        Carte(C, dx, hautY, droiteW, carteH)
        cy = hautY + S(21)
        UI.TextMid("Jobs du serveur", UI.Font(14, 700), dx + S(14), cy, C.Text)
        UI.TextMid(visibles == #jobs and tostring(#jobs) or (visibles .. " / " .. #jobs), f13,
            dx + droiteW - S(14), cy, C.Text3, TEXT_ALIGN_RIGHT)
        cy = hautY + S(92)
        UI.TextMid("Job", f13, lx + S(10), cy, C.Text3)
        UI.TextMid("Commande", f13, lx + col2, cy, C.Text3)
        surface.SetDrawColor(C.Line)
        surface.DrawRect(lx, hautY + S(104), lw, 1)
        if visibles == 0 then
            UI.TextMid(filtre ~= "" and "Aucun job ne correspond." or "Aucun job sur ce serveur.", f13,
                lx + lw / 2, ly + math.floor(lh / 2), C.Text3, TEXT_ALIGN_CENTER)
        end

        -- bandeau du bas : libellés des deux listes, rapport
        Carte(C, bx + pad, basY, W - 2 * pad, basH)
        UI.TextMid("Action", f13, selX, basY + S(18), C.Text3)
        UI.TextMid("Position", f13, selX + modeW + ecart, basY + S(18), C.Text3)

        local g = GENRES[rapport.genre] or GENRES.repos
        local col = C[g[2]]
        cy = basY + basH - S(17)
        UI.DrawIcon(g[1], selX + S(7), cy, 14, col)
        local dispo = W - 2 * pad - S(28) - S(22)
        local tw = UI.TextMidFit(fr, rapport.texte, f13, selX + S(22), cy, dispo, col)
        if rapport.detail and dispo - tw > S(120) then
            UI.TextMidFit(fr, rapport.detail, f13, selX + S(22) + tw + S(14), cy, dispo - tw - S(14), C.Text2)
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    ---------------------------------------------------------------------------
    -- Carte de gauche : zone de collage
    ---------------------------------------------------------------------------

    champ = vgui.Create("LimuleUIEntry", fr)
    champ:SetMultiline(true)
    champ:SetMono(true)
    champ:SetPos(gx + S(12), hautY + S(40))
    champ:SetSize(gaucheW - S(24), carteH - S(40) - S(42))
    fr.champ = champ

    -- L'aide tient sur plusieurs lignes (le texte d'attente du champ n'en a qu'une) : dessinée tant qu'il est vide.
    local noteX = 0
    do
        local mono = UI.Font(13, 400, { mono = true })
        for _, l in ipairs(AIDE) do
            if l.n then noteX = math.max(noteX, UI.TextW(l.c, mono)) end
        end
        noteX = S(12) + noteX + S(24)
    end
    champ.PaintOver = function(s, _, h)
        if s:GetValue() ~= "" then return end
        local C = UI.Colors
        local f13, mono = UI.Font(13, 500), UI.Font(13, 400, { mono = true })
        local y, pas = S(10), S(20)
        for _, l in ipairs(AIDE) do
            if y + pas > h - S(6) then break end
            if l.t then UI.Text(l.t, f13, S(12), y, C.Text2) end
            if l.c then UI.Text(l.c, mono, S(12), y, C.Text3) end
            if l.n then UI.Text(l.n, f13, noteX, y, C.Text3) end
            y = y + pas
        end
    end

    -- État de l'analyse, partagé entre le compteur et le bouton « Appliquer ».
    local function Analyser()
        analyse.tokens = M.Parse(champ:GetValue())
        analyse.resolved, analyse.unknown = M.Resolve(analyse.tokens)
        local nr, ni = #analyse.resolved, #analyse.unknown
        analyse.reconnus = string.format("%d job(s) reconnu(s)", nr)
        if ni > 0 then
            local extrait = {}
            for i = 1, math.min(ni, 4) do extrait[i] = analyse.unknown[i] end
            analyse.inconnus = string.format("%d inconnu(s) : %s", ni,
                table.concat(extrait, ", ") .. (ni > 4 and (", +" .. (ni - 4)) or ""))
        else
            analyse.inconnus = ""
        end
        if IsValid(appliquer) then appliquer:SetEnabled(nr > 0 and not attente) end
    end
    fr.Analyser = Analyser
    champ.OnChange = Analyser

    ---------------------------------------------------------------------------
    -- Carte de droite : jobs du serveur
    ---------------------------------------------------------------------------

    -- le texte d'attente est dessiné par le moteur : la version anglaise ne le voit pas passer, on le traduit ici
    local attenteRecherche = Tr("Rechercher un job (nom ou commande)")
    local recherche
    if UI.SearchField then
        recherche = UI.SearchField(fr, attenteRecherche)
        recherche.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur à droite : toute la largeur au texte
    else
        recherche = vgui.Create("LimuleUIEntry", fr)
        recherche:SetPlaceholder(attenteRecherche)
    end
    recherche:SetPos(dx + S(12), hautY + S(40))
    recherche:SetSize(droiteW - S(24), S(34))
    recherche.noEnterSound = true

    liste = vgui.Create("LimuleUIScroll", fr)
    liste:SetPos(lx, ly)
    liste:SetSize(lw, lh)

    local function Ajouter(commandes)
        if #commandes == 0 then return end
        local t = champ:GetValue()
        if t ~= "" and not string.match(t, "\n$") then t = t .. "\n" end
        champ:SetValue(t .. table.concat(commandes, "\n") .. "\n")
        Analyser()
    end

    local function Ligne(job)
        local nom = NomAffiche(job)
        local b = vgui.Create("DButton", liste)
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(ligneH)
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local coche = selection[job.command]
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            if coche then
                UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
            elseif hov > 0 then
                UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
            end
            UI.TextMidFit(s, nom, UI.Font(13, 500), S(10), h / 2, col2 - S(22), coche and C.Text or C.Text2)
            UI.TextMidFit(s, job.command, UI.Font(13, 400, { mono = true }), col2, h / 2, w - col2 - S(8),
                coche and C.Accent or C.Text3)
            return true
        end
        b.DoClick = function()
            selection[job.command] = (not selection[job.command]) or nil
            UI.Sound("click")
        end
        b.DoDoubleClick = function()
            selection[job.command] = nil
            UI.Sound("pick")
            Ajouter({ job.command })
        end
    end

    --[[ Une ligne cochée le reste tant qu'elle est affichée ; celle que la recherche fait sortir de la liste est
         décochée : « Ajouter la sélection » n'ajoute jamais une ligne qu'on ne voit pas. (L'ancien menu, lui,
         décochait tout à chaque lettre tapée.) ]]
    local function Remplir(f)
        liste:Clear()
        liste:GetVBar():SetScroll(0)
        local gardees = {}
        visibles = 0
        filtre = Minus(string.Trim(f or ""))
        for _, job in ipairs(jobs) do
            if filtre == "" or string.find(job.command, filtre, 1, true)
                or string.find(Minus(job.name), filtre, 1, true) then
                visibles = visibles + 1
                if selection[job.command] then gardees[job.command] = true end
                Ligne(job)
            end
        end
        selection = gardees
    end
    Remplir("")
    recherche.OnChange = function(_, v) Remplir(v) end

    ajouter = vgui.Create("LimuleUIButton", fr)
    ajouter:SetVariant("secondary")
    ajouter:SetIcon("plus")
    ajouter:SetLabel("Ajouter la sélection")
    ajouter:SetPos(dx + S(12), hautY + carteH - S(12) - S(34))
    ajouter:SetSize(droiteW - S(24), S(34))
    ajouter:SetEnabled(false)
    ajouter.DoClick = function()
        local commandes = {}
        for _, job in ipairs(jobs) do
            if selection[job.command] then commandes[#commandes + 1] = job.command end
        end
        selection = {}
        Ajouter(commandes)
    end

    ---------------------------------------------------------------------------
    -- Bandeau du bas : action, position, boutons
    ---------------------------------------------------------------------------

    selMode = vgui.Create("LimuleUISelect", fr)
    selMode:SetOptions({
        { value = M.MODE_SET,    label = "Remplacer le spawn (/setspawn)" },
        { value = M.MODE_ADD,    label = "Ajouter un spawn (/addspawn)" },
        { value = M.MODE_REMOVE, label = "Supprimer les spawns" },
    })
    selMode:SetValue(M.MODE_SET)
    selMode:SetPos(selX, ctlY)
    selMode:SetSize(modeW, ctlH)

    selPos = vgui.Create("LimuleUISelect", fr)
    selPos:SetOptions({
        { value = M.POS_SELF, label = "Ma position" },
        { value = M.POS_AIM,  label = "Point visé" },
    })
    selPos:SetValue(M.POS_SELF)
    selPos:SetPos(selX + modeW + ecart, ctlY)
    selPos:SetSize(posW, ctlH)

    -- supprimer ne pose rien : la position ne sert pas
    selMode.OnSelect = function(_, v)
        local utile = v ~= M.MODE_REMOVE
        selPos:SetEnabled(utile)
        selPos:SetAlpha(utile and 255 or 110)
    end

    appliquer = vgui.Create("LimuleUIButton", fr)
    appliquer:SetVariant("primary")
    appliquer:SetIcon("check")
    appliquer:SetLabel("Appliquer")
    appliquer:SetPos(bx + W - pad - S(14) - appW, ctlY)
    appliquer:SetSize(appW, ctlH)
    fr.appliquer = appliquer

    local vider = vgui.Create("LimuleUIButton", fr)
    vider:SetVariant("secondary")
    vider:SetLabel("Vider")
    vider:SetPos(bx + W - pad - S(14) - appW - S(10) - vidW, ctlY)
    vider:SetSize(vidW, ctlH)
    vider.DoClick = function()
        champ:SetValue("")
        Analyser()
        champ:Focus()
    end

    ---------------------------------------------------------------------------
    -- Envoi et rapport
    ---------------------------------------------------------------------------

    -- SetBusy remet le bouton à la largeur de son libellé : on lui rend sa taille.
    local function Attendre(oui)
        attente = oui
        if not IsValid(appliquer) then return end
        appliquer:SetBusy(oui, "Envoi…")
        appliquer:SetSize(appW, ctlH)
        appliquer:SetEnabled(not oui and #analyse.resolved > 0)
    end

    local function Envoyer(mode, posMode)
        if attente or not IsValid(fr) then return end
        local data = util.Compress(string.sub(champ:GetValue(), 1, M.MaxTextLength))
        if not data or #data == 0 then return end

        net.Start("lbdh_ssb_apply")
            net.WriteUInt(mode, 3)
            net.WriteUInt(posMode, 3)
            net.WriteUInt(#data, 32)
            net.WriteData(data, #data)
        net.SendToServer()

        envoiA = RealTime()
        rapport = { genre = "envoi", texte = "Envoi en cours…" }
        Attendre(true)
        timer.Create("LBDH_SSB_Attente", ATTENTE_MAX, 1, function()
            if not IsValid(fr) or not attente then return end
            rapport = { genre = "bad", texte = "Pas de réponse du serveur." }
            Attendre(false)
        end)
    end

    appliquer.DoClick = function()
        if attente or #analyse.resolved == 0 then return end
        local mode = selMode:GetValue() or M.MODE_SET
        local posMode = selPos:GetValue() or M.POS_SELF
        local n, ni = #analyse.resolved, #analyse.unknown

        local detail
        if mode == M.MODE_REMOVE then
            detail = "Les spawns enregistrés sur cette carte pour ces jobs sont effacés."
        elseif posMode == M.POS_AIM then
            detail = mode == M.MODE_ADD and "Un spawn de plus est posé au point que tu vises."
                or "Les spawns actuels sont effacés et un seul est posé au point que tu vises."
        else
            -- les coordonnées sur leur ligne : la fenêtre ne les coupe pas en deux
            local ply = LocalPlayer()
            local pos = IsValid(ply) and ply:GetPos() or Vector()
            detail = (mode == M.MODE_ADD and "Un spawn de plus est posé à ta position :"
                or "Les spawns actuels sont effacés et un seul est posé à ta position :")
                .. string.format("\n%d, %d, %d", math.Round(pos.x), math.Round(pos.y), math.Round(pos.z))
        end

        UI.Confirm({
            kind = mode == M.MODE_REMOVE and "danger" or (mode == M.MODE_SET and "warn" or "info"),
            title = Tr(string.format(QUESTIONS[mode] or QUESTIONS[M.MODE_SET], n)),
            text = Tr(detail),
            note = ni > 0 and Tr(string.format("%d entrée(s) inconnue(s) seront ignorée(s).", ni)) or nil,
            noteIcon = "warning",
            confirm = "Appliquer",
            cancel = "Annuler",
            guard = false, -- une seule confirmation, comme avant
            onConfirm = function() Envoyer(mode, posMode) end,
        })
    end

    -- Réponse du serveur (message lbdh_ssb_result) : le rapport passe en bas du menu.
    fr.Resultat = function(applied, nUnknown, unknown, message)
        timer.Remove("LBDH_SSB_Attente")
        local detail
        if #unknown > 0 then
            detail = string.format("Inconnus : %s", table.concat(unknown, ", ")
                .. (nUnknown > #unknown and (", +" .. (nUnknown - #unknown)) or ""))
        end
        rapport = {
            genre = applied == 0 and "bad" or (nUnknown > 0 and "warn" or "ok"),
            texte = message ~= "" and message or "Terminé.",
            detail = detail,
        }
        -- le bouton reste en attente jusqu'à la fin du délai serveur : un deuxième envoi trop tôt serait ignoré
        timer.Simple(math.max(0, envoiA + DELAI_SERVEUR - RealTime()), function()
            if IsValid(fr) then Attendre(false) end
        end)
    end

    fr.OnRemove = function()
        timer.Remove("LBDH_SSB_Attente")
        if M.Menu == fr then M.Menu = nil end
    end

    fr.Think = function()
        -- Échap passe par le hook OnPauseMenuShow (bas du fichier), qui retient le menu du jeu. Ceci est le filet :
        -- si le menu du jeu s'est ouvert quand même, on le referme et on ferme la fenêtre.
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            Fermer()
            return
        end
        local coche = next(selection) ~= nil
        if ajouter:IsEnabled() ~= coche then ajouter:SetEnabled(coche) end
    end

    if garde and garde ~= "" then champ:SetValue(garde) end
    Analyser()
    champ:Focus()
    UI.Sound("open")
    return fr
end

-------------------------------------------------------------------------------
-- Ouverture et rapport
-------------------------------------------------------------------------------

local PRIVILEGE = "DarkRP_AdminCommands" -- le même que côté serveur (sv_apply.lua)

--[[ Console : le privilège est demandé ici par égard pour le joueur (ne pas lui laisser remplir une liste pour
     rien). Ce contrôle ne protège rien : le serveur revérifie le privilège à chaque application. Sans CAMI, le
     menu s'ouvre et le serveur tranchera. ]]
concommand.Add("lbdh_setspawns", function()
    local ply = LocalPlayer()
    if not (CAMI and CAMI.PlayerHasAccess and IsValid(ply)) then
        M.OpenMenu()
        return
    end
    CAMI.PlayerHasAccess(ply, PRIVILEGE, function(permis)
        if permis then
            M.OpenMenu()
            return
        end
        local L = Limule
        if L and L.Booted and not L.BootError and L.Notify and L.NOTIFY then
            L.Notify(nil, "Privilège insuffisant.", L.NOTIFY.ERROR, 5)
        else
            chat.AddText(Color(210, 160, 50), "[Spawns] ", color_white, "Privilège insuffisant.")
        end
    end)
end)

-- /setspawns sans argument : le serveur a déjà vérifié le privilège avant d'envoyer ce message.
net.Receive("lbdh_ssb_open", function()
    M.OpenMenu()
end)

--[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre se ferme (comme les fenêtres de la lib, sans clignotement).
     Si la confirmation d'UI.Confirm est ouverte, c'est elle qui se ferme d'abord : le hook de la lib s'en charge
     et retient le menu du jeu, on ne touche à rien. Pendant le fondu de fermeture, Échap reste retenu. ]]
hook.Add("OnPauseMenuShow", "LBDH_SetSpawnBatch", function()
    local fr = M.Menu
    if not (IsValid(fr) and fr.Fermer) then return end
    local UI = Limule and Limule.UI
    if UI and IsValid(UI.Dialog) then return end
    fr.Fermer()
    return false
end)

-- L'échelle de l'interface change : la fenêtre se refait à la bonne taille, la liste collée est gardée.
hook.Add("Limule.UI.ScaleChanged", "LBDH_SetSpawnBatch", function()
    if not IsValid(M.Menu) then return end
    timer.Simple(0, function()
        if IsValid(M.Menu) then M.OpenMenu() end
    end)
end)

local COL_TAG, COL_BAD, COL_GRIS = Color(210, 160, 50), Color(239, 95, 103), Color(150, 150, 155)

net.Receive("lbdh_ssb_result", function()
    net.ReadUInt(3) -- mode : déjà écrit dans le message
    local applied  = net.ReadUInt(16)
    local nUnknown = net.ReadUInt(16)
    local listed   = net.ReadUInt(8)

    local unknown = {}
    for i = 1, listed do unknown[i] = net.ReadString() end

    local message = net.ReadString()

    -- Détail en console (le résumé arrive aussi en notification, envoyée par le serveur).
    MsgC(COL_TAG, "[Spawns] ", color_white, message, "\n")
    for _, cmd in ipairs(unknown) do
        MsgC(COL_BAD, "  inconnu : ", color_white, cmd, "\n")
    end
    if nUnknown > listed then
        MsgC(COL_BAD, string.format("  ... et %d autre(s).\n", nUnknown - listed))
    end
    MsgC(COL_GRIS, string.format("  jobs traités : %d\n", applied))

    if IsValid(M.Menu) and M.Menu.Resultat then
        M.Menu.Resultat(applied, nUnknown, unknown, message)
    end
end)

