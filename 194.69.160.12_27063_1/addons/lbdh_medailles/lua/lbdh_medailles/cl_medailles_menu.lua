-- oink.industries
-- lua source: addons/lbdh_medailles/lua/lbdh_medailles/cl_medailles_menu.lua
--[[
    LBDH - Medailles : MENU DE LA DIRECTION (!medailles, console lbdh_medailles). CLIENT.
    Deux onglets. « Attribution » : les demandes d'affichage en attente (bandeau, s'il y en a), les joueurs
    connectes a gauche, le catalogue a cocher a droite, « Appliquer » et « Tout retirer » en bas.
    « Tableau de bord » : l'historique des ajouts et retraits. Le serveur verifie le droit a chaque ordre.

    Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
    lib v3, pas simplement les convertir ») :
      - onglets, filtres, boutons : LimuleUIButton ; croix et corbeille : LimuleUIIconButton ; les listes
        defilent dans des LimuleUIScroll ;
      - cadre, cartes, lignes et textes : UI.RoundRect, UI.DrawIcon, UI.Text / UI.TextMid / UI.TextMidFit /
        UI.Wrap, polices UI.Font aux tailles sures (13, 14, 20), sans capitales ; couleurs lues dans
        UI.Colors au dessin, tailles en UI.S (repere 1920x1080) ;
      - confirmations (refuser une demande, supprimer une medaille) : UI.Confirm, a la place de Derma_Query
        et du menu du clic droit.
    Avant : DFrame, DButton et DPanel peints a la main, polices Arial, palette lue dans LimuleLib v2.
    Le formulaire « Nouvelle médaille » est dans cl_medailles_form.lua. Sans la lib v3, la commande repond
    dans le chat.

    Le libelle d'une medaille s'ecrit sur trois lignes au plus dans sa carte (il debordait sur les voisines) :
    un mot plus large que la carte est coupe avec un tiret, un libelle plus long finit par « … » et se lit en
    entier dans l'info-bulle de la carte. La liste des joueurs se refait quand quelqu'un arrive ou part, le
    catalogue ne revient plus en haut a chaque attribution, et la fenetre se refait quand l'echelle ou la
    langue change.
]]

local M = LBDH_Medailles
local Tr = M.Tr

local COL_OR, COL_BLANC = Color(210, 160, 50), Color(239, 232, 216) -- repli chat seulement
local CROCHET = "LBDH_MedaillesMenu"

local frame
local state = {
    sid = nil, ply = nil, pending = {},
    msg = nil, msgGenre = nil, msgUntil = 0,
    tab = "attrib",   -- "attrib" (attribution) ou "log" (tableau de bord)
    cat = nil,        -- filtre de categorie du catalogue ; nil = toutes
}

-- Ligne d'etat en bas du menu : icone et couleur (nom dans UI.Colors) selon le genre.
local GENRES = {
    repos = { "info", "Text3" },
    info  = { "info", "Text2" },
    ok    = { "check-circle", "Ok" },
    warn  = { "warning", "Warn" },
    bad   = { "x-circle", "Bad" },
}

-- Message d'etat affiche en bas du menu. RIEN ne doit echouer en silence ici : l'admin doit lire ce qui
-- bloque (joueur non choisi, plafond atteint...).
local function SetMsg(txt, genre)
    state.msg = txt
    state.msgGenre = genre or "info"
    state.msgUntil = CurTime() + 6
end

local function InPending(id)
    for _, v in ipairs(state.pending) do if v == id then return true end end
    return false
end

-- Renvoie false si le plafond empeche de cocher.
local function TogglePending(id)
    local max = M.Config.MaxPerPlayer

    if InPending(id) then
        table.RemoveByValue(state.pending, id)
        return true
    end

    if max <= 1 then
        state.pending = { id }               -- radio : remplace
    else
        if #state.pending >= max then        -- plafond atteint
            SetMsg(string.format("Plafond atteint : %d médailles au plus par joueur. Décoche-en une d'abord.", max), "bad")
            return false
        end
        table.insert(state.pending, id)
    end
    return true
end

local function LoadPlayer(ply)
    if not IsValid(ply) then return end
    state.ply = ply
    state.sid = ply:SteamID64()
    state.pending = {}
    for _, id in ipairs(M.GetByPlayer(ply)) do
        table.insert(state.pending, id)
    end
    SetMsg(string.format("Joueur : %s. Coche les médailles puis Appliquer.", ply:Nick()), "info")
end

local function Apply(UI)
    if not state.sid then
        SetMsg("Choisis d'abord un joueur dans la colonne de gauche.", "bad")
        UI.Sound("error")
        return
    end
    net.Start("lbdh_medailles_set")
        net.WriteString(state.sid)
        net.WriteUInt(#state.pending, 8)
        for _, id in ipairs(state.pending) do net.WriteString(id) end
    net.SendToServer()

    local who = IsValid(state.ply) and state.ply:Nick() or state.sid
    if #state.pending > 0 then
        SetMsg(string.format("Appliqué : %d médaille(s) pour %s", #state.pending, who), "ok")
    else
        SetMsg(string.format("Toutes les médailles de %s ont été retirées", who), "ok")
    end
end

-- Ce qui est affiche : la liste n'est refaite que si cela change (le defilement est garde).
local function SignatureJoueurs()
    local t = {}
    for _, ply in ipairs(player.GetAll()) do t[#t + 1] = ply:EntIndex() .. ":" .. ply:Nick() end
    return table.concat(t, ";")
end

local function SignatureCatalogue()
    local t = { tostring(state.cat) }
    for _, e in ipairs(M.Catalog) do t[#t + 1] = e.id .. ":" .. e.label end
    return table.concat(t, ";")
end

--------------------------------------------------------------------------------
--                                  UI                                         --
--------------------------------------------------------------------------------
-- silencieux : la fenetre se refait sur place (demandes recues, echelle changee), sans fondu ni son.
local function OpenMenu(silencieux)
    if IsValid(frame) then frame:Remove() end
    frame = nil

    local UI = M.UIv3()
    if not UI then
        chat.AddText(COL_OR, "[MÉDAILLES] ", COL_BLANC, "Le menu demande LimuleLib v3.")
        return
    end

    local S = UI.S
    local pad, ecart = S(20), S(12)

    -- Demandes d'affichage achetees sur la boutique (sv_demandes.lua) : un bandeau en haut de
    -- l'attribution, les colonnes descendent d'autant.
    local demandes = M.DemandesStaff or {}
    local nDem = #demandes
    local bandCarteH = nDem > 0 and (S(42) + math.min(nDem, 3) * S(52) + S(4)) or 0
    local bandH = nDem > 0 and (bandCarteH + ecart) or 0

    local W = math.min(S(1100), ScrW() - S(40))
    local H = math.min(S(690) + bandH, ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local ongletsY = by + S(76)
    local contenuX, contenuY = bx + pad, ongletsY + S(32) + ecart
    local contenuW, contenuH = W - 2 * pad, by + H - pad - contenuY
    local colY, colH = contenuY + bandH, contenuH - bandH
    local gaucheW = S(260)
    local droiteX, droiteW = contenuX + gaucheW + ecart, contenuW - gaucheW - ecart
    local barreH = S(38)
    local droiteH = colH - barreH - ecart

    -- plein ecran : le voile couvre le jeu, la boite est centree dedans
    local fr = vgui.Create("EditablePanel")
    frame = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    if not silencieux then
        fr:SetAlpha(0)
        fr:AlphaTo(255, 0.16, 0)
    end

    local function Fermer()
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        if IsValid(M.Formulaire) then M.Formulaire:Remove() end
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    fr.OnRemove = function()
        if frame ~= nil and frame ~= fr then return end -- une fenetre plus recente a pris la place
        frame = nil
        hook.Remove("OnPauseMenuShow", CROCHET)
    end

    --[[ Echap : le menu du jeu ne s'ouvre pas, la fenetre se ferme. Le formulaire « Nouvelle médaille » et la
         confirmation d'UI.Confirm se ferment d'abord : leurs propres crochets s'en chargent, on ne touche a rien. ]]
    hook.Add("OnPauseMenuShow", CROCHET, function()
        if not (IsValid(frame) and frame.Fermer) then return end
        if IsValid(M.Formulaire) then return end
        local lib = Limule and Limule.UI
        if lib and IsValid(lib.Dialog) then return end
        frame.Fermer()
        return false
    end)

    local function Carte(C, w, h, fond)
        UI.RoundRect(0, 0, w, h, S(10), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, fond or C.Surface2)
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tete : icone dans un rond, titre, aide ; a droite le plafond par joueur
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("medal", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Médailles", UI.Font(20, 700), tx, by + pad + S(8), C.Text)
        UI.TextMid("Attribution des médailles affichées dans le chat et le Tab", UI.Font(13, 500),
            tx, by + pad + S(29), C.Text2)
        UI.TextMid(string.format("%d médailles au plus par joueur", M.Config.MaxPerPlayer), UI.Font(13, 500),
            bx + W - pad - S(28) - S(14), by + pad + r, C.Text3, TEXT_ALIGN_RIGHT)
    end
    -- un clic sur le voile ne fait rien : la fenetre se ferme par sa croix ou par Echap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    -- Onglets principaux : attribution / tableau de bord
    local ox = contenuX
    for _, t in ipairs({ { id = "attrib", label = "Attribution" }, { id = "log", label = "Tableau de bord" } }) do
        local b = M.Pastille(UI, fr, t.label, nil,
            function() return state.tab == t.id end,
            function()
                state.tab = t.id
                fr:Refresh()
            end)
        b:SetPos(ox, ongletsY)
        ox = ox + b:GetWide() + S(8)
    end

    ---------------------------------------------------------------------------
    -- Bandeau des demandes en attente (attribution seulement)
    ---------------------------------------------------------------------------
    local band = vgui.Create("Panel", fr)
    band:SetPos(contenuX, contenuY)
    band:SetSize(contenuW, bandCarteH)
    band.Paint = function(s, w, h)
        local C = UI.Colors
        Carte(C, w, h)
        UI.DrawIcon("tray", S(22), S(22), 16, C.AccentText)
        local tw = UI.TextMid(string.format("Demandes en attente (%d)", nDem), UI.Font(14, 700), S(38), S(22), C.Text)
        UI.TextMidFit(s, "Valider ajoute la médaille, même hors ligne. Refuser rend la demande au joueur.",
            UI.Font(13, 500), w - S(14), S(22), w - S(38) - tw - S(40), C.Text3, TEXT_ALIGN_RIGHT)
    end

    local bandScroll = vgui.Create("LimuleUIScroll", band)
    bandScroll:SetPos(S(10), S(42))
    bandScroll:SetSize(contenuW - S(20), math.max(0, bandCarteH - S(46)))

    local ligneDemW = contenuW - S(20) - (nDem > 3 and S(12) or 0)
    local validerW, refuserW = S(112), S(100)
    for _, d in ipairs(demandes) do
        local row = bandScroll:Add("Panel")
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(4))
        row:SetTall(S(48))
        local label = M.LabelOf(d.medal)
        local quand = os.date("%d/%m %H:%M", d.t or 0)
        local rem = (d.remarque ~= "" and d.remarque) or "Pas de remarque."
        local remX = S(520)
        local remW = math.max(S(60), ligneDemW - remX - validerW - refuserW - S(8) * 3)
        row.Paint = function(s, w, h)
            local C = UI.Colors
            local f13 = UI.Font(13, 500)
            UI.RoundRect(0, 0, w, h, S(8), C.Surface1)
            UI.TextMidFit(s, d.nom, UI.Font(14, 600), S(12), h / 2 - S(9), S(206), C.Text)
            UI.TextMid("Demandée le " .. quand, f13, S(12), h / 2 + S(10), C.Text3)
            M.DessinerDans(UI, d.medal, S(226) + S(30), h / 2, S(60), S(36))
            UI.TextMidFit(s, label, UI.Font(13, 600), S(298), h / 2, S(210), C.AccentText)
            UI.TextMidFit(s, rem, f13, remX, h / 2, remW, d.remarque ~= "" and C.Text2 or C.Text3)
        end

        local valider = vgui.Create("LimuleUIButton", row)
        valider:SetVariant("primary")
        valider:SetIcon("check")
        valider:SetLabel("Valider")
        valider:SetSize(validerW, S(34))
        valider:SetPos(ligneDemW - S(8) - refuserW - S(8) - validerW, S(7))
        valider.DoClick = function()
            M.Decider(d.id, true)
            SetMsg("Demande validée : " .. label .. " pour " .. d.nom .. ".", "ok")
        end

        local refuser = vgui.Create("LimuleUIButton", row)
        refuser:SetVariant("secondary")
        refuser:SetLabel("Refuser")
        refuser:SetSize(refuserW, S(34))
        refuser:SetPos(ligneDemW - S(8) - refuserW, S(7))
        refuser.DoClick = function()
            UI.Confirm({
                kind = "warn",
                title = Tr(string.format("Refuser la demande de %s ?", d.nom)),
                text = Tr(string.format("%s : la demande lui sera rendue.", Tr(label))),
                confirm = "Refuser",
                cancel = "Annuler",
                onConfirm = function()
                    M.Decider(d.id, false)
                    SetMsg("Demande refusée et rendue à " .. d.nom .. ".", "warn")
                end,
            })
        end
    end

    ---------------------------------------------------------------------------
    -- Colonne des joueurs
    ---------------------------------------------------------------------------
    local left = vgui.Create("Panel", fr)
    left:SetPos(contenuX, colY)
    left:SetSize(gaucheW, colH)
    left.Paint = function(_, w, h)
        local C = UI.Colors
        Carte(C, w, h)
        UI.TextMid("Joueurs connectés", UI.Font(14, 700), S(14), S(22), C.Text)
        UI.TextMid(tostring(player.GetCount()), UI.Font(13, 500), w - S(14), S(22), C.Text3, TEXT_ALIGN_RIGHT)
    end

    local plyScroll = vgui.Create("LimuleUIScroll", left)
    plyScroll:SetPos(S(8), S(42))
    plyScroll:SetSize(gaucheW - S(16), colH - S(50))

    local sigJoueurs
    local function RemplirJoueurs()
        sigJoueurs = SignatureJoueurs()
        plyScroll:Clear()
        for _, ply in ipairs(player.GetAll()) do
            local row = plyScroll:Add("DButton")
            row:SetText("")
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, S(2))
            row:SetTall(S(34))
            row.Paint = function(s, w, h)
                if not IsValid(ply) then return true end
                local C = UI.Colors
                local sel = state.ply == ply
                local hov = UI.Anim(s, "h", (s:IsHovered() and not sel) and 1 or 0, 20)
                if sel then
                    UI.RoundRect(0, 0, w, h, S(6), UI.Mix(C.Surface2, C.Accent, 0.16))
                elseif hov > 0 then
                    UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov))
                end
                local n = #M.GetByPlayer(ply)
                local reste = w - S(20)
                if n > 0 then
                    local tw = UI.TextMid(tostring(n), UI.Font(13, 600), w - S(10), h / 2, C.AccentText, TEXT_ALIGN_RIGHT)
                    UI.DrawIcon("medal", w - S(10) - tw - S(11), h / 2, 14, C.AccentText)
                    reste = reste - tw - S(28)
                end
                UI.TextMidFit(s, ply:Nick(), UI.Font(13, sel and 600 or 500), S(10), h / 2, reste, sel and C.Text or C.Text2)
                return true
            end
            row.DoClick = function()
                if not IsValid(ply) then return end
                UI.Sound("pick")
                LoadPlayer(ply)
            end
        end
    end

    ---------------------------------------------------------------------------
    -- Colonne du catalogue
    ---------------------------------------------------------------------------
    local right = vgui.Create("Panel", fr)
    right:SetPos(droiteX, colY)
    right:SetSize(droiteW, droiteH)

    local addBtn = vgui.Create("LimuleUIButton", right)
    addBtn:SetVariant("secondary")
    addBtn:SetIcon("plus")
    addBtn:SetLabel("Nouvelle médaille")
    addBtn:SetPos(droiteW - S(8) - addBtn:GetWide(), S(6))
    addBtn.DoClick = function()
        if not M.OuvrirFormulaire then return end
        M.OuvrirFormulaire(function(id, cat)
            SetMsg(string.format("Médaille « %s » créée dans %s.", id, Tr(M.CategoryLabel(cat))), "ok")
        end)
    end

    right.Paint = function(s, w, h)
        local C = UI.Colors
        Carte(C, w, h)
        local tw = UI.TextMid("Catalogue", UI.Font(14, 700), S(14), S(23), C.Text)
        local x = S(14) + tw + S(12)
        local dispo = w - x - addBtn:GetWide() - S(20)
        if IsValid(state.ply) then
            UI.TextMidFit(s, state.ply:Nick(), UI.Font(14, 600), x, S(23), dispo, C.AccentText)
        else
            UI.TextMidFit(s, "Choisis un joueur à gauche", UI.Font(13, 500), x, S(23), dispo, C.Text3)
        end
    end

    -- Filtre de categorie : toutes / US / Allemandes / Autres, avec le nombre de medailles de chacune.
    local function CountCat(catId)
        local n = 0
        for _, e in ipairs(M.Catalog) do
            if not catId or M.CategoryOf(e) == catId then n = n + 1 end
        end
        return n
    end

    local RemplirCatalogue -- defini plus bas
    local filtres = {}
    local function PoserFiltres()
        for _, b in ipairs(filtres) do if IsValid(b) then b:Remove() end end
        filtres = {}
        local liste = { { id = nil, label = "Toutes" } }
        for _, c in ipairs(M.Config.Categories) do liste[#liste + 1] = { id = c.id, label = c.label } end
        liste[#liste + 1] = { id = M.Config.OtherCategory.id, label = M.Config.OtherCategory.label }
        local fx = S(10)
        for _, ft in ipairs(liste) do
            local b = M.Pastille(UI, right, ft.label, CountCat(ft.id),
                function() return state.cat == ft.id end,
                function()
                    state.cat = ft.id
                    RemplirCatalogue()
                end)
            b:SetPos(fx, S(48))
            fx = fx + b:GetWide() + S(8)
            filtres[#filtres + 1] = b
        end
    end

    local catScroll = vgui.Create("LimuleUIScroll", right)
    catScroll:SetPos(S(10), S(90))
    catScroll:SetSize(droiteW - S(20), droiteH - S(98))

    local function Supprimer(entry)
        UI.Confirm({
            kind = "danger",
            title = Tr(string.format("Supprimer la médaille « %s » ?", Tr(entry.label))),
            text = Tr("Elle sera retirée de tous les joueurs qui la portent."),
            confirm = "Supprimer",
            cancel = "Annuler",
            onConfirm = function() M.RequestDelete(entry.id) end,
        })
    end

    local sigCatalogue
    function RemplirCatalogue()
        sigCatalogue = SignatureCatalogue()
        PoserFiltres()
        catScroll:Clear()
        catScroll:GetVBar():SetScroll(0)

        local montrees = {}
        for _, e in ipairs(M.Catalog) do
            if not state.cat or M.CategoryOf(e) == state.cat then montrees[#montrees + 1] = e end
        end

        if #montrees == 0 then
            local vide = catScroll:Add("Panel")
            vide:Dock(TOP)
            vide:SetTall(S(60))
            vide.Paint = function(_, _, h)
                local C = UI.Colors
                UI.DrawIcon("medal", S(13), h / 2, 16, C.Text3)
                UI.TextMid("Aucune médaille dans cette catégorie.", UI.Font(13, 500), S(30), h / 2, C.Text3)
            end
            return
        end

        -- les cartes se partagent la largeur (la barre de defilement garde sa place a droite)
        local gap = S(8)
        local dispo = droiteW - S(20) - S(12)
        local cols = math.max(1, math.floor((dispo + gap) / (S(132) + gap)))
        local cardW = math.floor((dispo - (cols - 1) * gap) / cols)
        local cardH = S(136)
        local police = UI.Font(13, 600)

        local conteneur = catScroll:Add("Panel")
        conteneur:Dock(TOP)
        conteneur:SetTall(math.ceil(#montrees / cols) * (cardH + gap))

        for i, entry in ipairs(montrees) do
            local card = vgui.Create("DButton", conteneur)
            card:SetText("")
            card:SetSize(cardW, cardH)
            card:SetPos(((i - 1) % cols) * (cardW + gap), math.floor((i - 1) / cols) * (cardH + gap))
            local lignes, coupe = M.Lignes(UI, Tr(entry.label), police, cardW - S(12), 3)
            -- libelle fini par « … » : le nom entier au survol (les variantes d'une meme croix se distinguent)
            if coupe then card.LimuleTip = Tr(entry.label) end
            card.Paint = function(s, w, h)
                local C = UI.Colors
                local on = InPending(entry.id)
                local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
                if on then
                    UI.RoundRect(0, 0, w, h, S(10), C.Accent)
                    UI.RoundRect(2, 2, w - 4, h - 4, S(10) - 2, UI.Mix(C.Surface1, C.Accent, 0.12))
                else
                    UI.RoundRect(0, 0, w, h, S(10), C.Line)
                    UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Surface1)
                    if hov > 0 then
                        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, UI.Alpha(C.Surface3, 255 * hov))
                    end
                end
                -- ratio du PNG respecte, contenu dans la carte ; estompe tant qu'aucun joueur n'est choisi
                M.DessinerDans(UI, entry.id, w / 2, S(44), w - S(20), S(54), state.sid and 255 or 90)
                local n, pas = #lignes, S(17)
                local ty = S(78) + math.floor((3 - n) * pas / 2)
                for k = 1, n do
                    UI.Text(lignes[k], police, w / 2, ty + (k - 1) * pas, on and C.AccentText or C.Text, TEXT_ALIGN_CENTER)
                end
                if on then UI.DrawIcon("check-circle", w - S(15), S(15), 16, C.AccentText, "fill") end
                return true
            end
            card.DoClick = function()
                if not state.sid then
                    SetMsg("Étape 1 : clique d'abord sur un joueur à gauche.", "bad")
                    UI.Sound("error")
                    return
                end
                UI.Sound(TogglePending(entry.id) and "click" or "error")
            end
            -- Suppression reservee aux medailles ajoutees en jeu (celles du code restent) :
            -- la corbeille en haut a gauche de la carte, ou un clic droit dessus.
            if entry.custom then
                card.DoRightClick = function() Supprimer(entry) end
                local corbeille = vgui.Create("LimuleUIIconButton", card)
                corbeille:SetIcon("trash", 14)
                corbeille:SetSize(S(24), S(24))
                corbeille:SetPos(S(4), S(4))
                corbeille:SetTip(Tr("Supprimer cette médaille"))
                corbeille.DoClick = function() Supprimer(entry) end
            end
        end
    end

    ---------------------------------------------------------------------------
    -- Barre d'action : boutons et ligne d'etat
    ---------------------------------------------------------------------------
    local bar = vgui.Create("Panel", fr)
    bar:SetPos(droiteX, by + H - pad - barreH)
    bar:SetSize(droiteW, barreH)

    local applyBtn = vgui.Create("LimuleUIButton", bar)
    applyBtn:SetVariant("primary")
    applyBtn:SetIcon("check")
    applyBtn:SetLabel("Appliquer")
    applyBtn:SetPos(0, 0)
    applyBtn:SetSize(S(150), barreH)
    applyBtn.DoClick = function() Apply(UI) end

    local clearBtn = vgui.Create("LimuleUIButton", bar)
    clearBtn:SetVariant("secondary")
    clearBtn:SetLabel("Tout retirer")
    clearBtn:SetPos(S(150) + S(8), 0)
    clearBtn:SetSize(S(130), barreH)
    clearBtn.DoClick = function()
        if not state.sid then
            SetMsg("Choisis d'abord un joueur dans la colonne de gauche.", "bad")
            UI.Sound("error")
            return
        end
        state.pending = {}
        SetMsg("Sélection vidée : clique Appliquer pour retirer les médailles.", "warn")
    end

    -- Zone d'etat : rappelle la marche a suivre, et affiche la raison exacte quand une action est refusee.
    local etatX = S(150) + S(8) + S(130) + S(16)
    bar.Paint = function(s, w, h)
        local C = UI.Colors
        local txt, genre
        if state.msg and CurTime() < state.msgUntil then
            txt, genre = state.msg, state.msgGenre
        elseif not state.sid then
            txt, genre = "Choisis un joueur, coche ses médailles, puis Appliquer.", "repos"
        else
            txt, genre = string.format("Sélection : %d / %d. Appliquer pour enregistrer.",
                #state.pending, M.Config.MaxPerPlayer), "repos"
        end
        local g = GENRES[genre] or GENRES.repos
        local col = C[g[2]]
        UI.DrawIcon(g[1], etatX + S(7), h / 2, 14, col)
        UI.TextMidFit(s, txt, UI.Font(13, 500), etatX + S(22), h / 2, w - etatX - S(22), col)
    end

    ---------------------------------------------------------------------------
    -- Tableau de bord : journal des ajouts et retraits
    ---------------------------------------------------------------------------
    local logPanel = vgui.Create("Panel", fr)
    logPanel:SetPos(contenuX, contenuY)
    logPanel:SetSize(contenuW, contenuH)
    logPanel.Paint = function(_, w, h)
        local C = UI.Colors
        Carte(C, w, h)
        UI.TextMid("Historique des attributions", UI.Font(14, 700), S(14), S(22), C.Text)
        UI.TextMid(string.format("%d entrée(s), la plus récente en haut", #M.LogEntries), UI.Font(13, 500),
            w - S(14), S(22), C.Text3, TEXT_ALIGN_RIGHT)
    end

    local logScroll = vgui.Create("LimuleUIScroll", logPanel)
    logScroll:SetPos(S(10), S(42))
    logScroll:SetSize(contenuW - S(20), contenuH - S(50))

    -- Une ligne du tableau de bord : quand, sur qui, par qui, quoi.
    local function AddLogRow(e)
        local row = logScroll:Add("Panel")
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(4))
        row:SetTall(S(46))

        local when = os.date("%d/%m %H:%M", e.t or 0)
        local addTxt, remTxt = {}, {}
        for _, id in ipairs(e.add or {}) do addTxt[#addTxt + 1] = Tr(M.LabelOf(id)) end
        for _, id in ipairs(e.rem or {}) do remTxt[#remTxt + 1] = Tr(M.LabelOf(id)) end
        local plus = #addTxt > 0 and table.concat(addTxt, ", ") or nil
        local moins = #remTxt > 0 and table.concat(remTxt, ", ") or nil

        row.Paint = function(s, w, h)
            local C = UI.Colors
            local f13 = UI.Font(13, 500)
            UI.RoundRect(0, 0, w, h, S(8), C.Surface1)
            UI.TextMid(when, f13, S(12), h / 2, C.Text3)
            UI.TextMidFit(s, e.target or "?", UI.Font(14, 600), S(112), h / 2 - S(9), S(200), C.Text)
            UI.TextMidFit(s, "par " .. (e.admin or "?"), f13, S(112), h / 2 + S(10), S(200), C.Text3)

            -- ajouts (vert) et retraits (rouge) : une ligne chacun, ou une seule au milieu
            local x, large = S(330), w - S(330) - S(34)
            local yPlus = (plus and moins) and (h / 2 - S(9)) or h / 2
            local yMoins = (plus and moins) and (h / 2 + S(10)) or h / 2
            if plus then
                UI.DrawIcon("plus", x + S(7), yPlus, 14, C.Ok)
                UI.TextMidFit(s, plus, f13, x + S(22), yPlus, large, C.Ok)
            end
            if moins then
                UI.DrawIcon("minus", x + S(7), yMoins, 14, C.Bad)
                UI.TextMidFit(s, moins, f13, x + S(22), yMoins, large, C.Bad)
            end
        end
    end

    local function RemplirJournal()
        logScroll:Clear()
        if #M.LogEntries == 0 then
            local vide = logScroll:Add("Panel")
            vide:Dock(TOP)
            vide:SetTall(S(60))
            vide.Paint = function(_, _, h)
                local C = UI.Colors
                UI.DrawIcon("clock-counter-clockwise", S(13), h / 2, 16, C.Text3)
                UI.TextMid("Aucune attribution enregistrée pour l'instant.", UI.Font(13, 500), S(30), h / 2, C.Text3)
            end
            return
        end
        for _, e in ipairs(M.LogEntries) do AddLogRow(e) end
    end

    ---------------------------------------------------------------------------
    -- Bascule d'onglet et rafraichissement
    ---------------------------------------------------------------------------
    -- tout = false : seulement ce qui a change (synchro recue pendant que le menu est ouvert).
    function fr:Refresh(tout)
        local attrib = (state.tab == "attrib")
        band:SetVisible(attrib and nDem > 0)
        left:SetVisible(attrib)
        right:SetVisible(attrib)
        bar:SetVisible(attrib)
        logPanel:SetVisible(not attrib)

        if not attrib then
            RemplirJournal()
            return
        end
        if tout or sigJoueurs ~= SignatureJoueurs() then RemplirJoueurs() end
        if tout or sigCatalogue ~= SignatureCatalogue() then RemplirCatalogue() end
    end

    -- Un joueur arrive ou part : la colonne de gauche suit (regardee deux fois par seconde).
    local prochain = 0
    fr.Think = function()
        local t = RealTime()
        if t < prochain then return end
        prochain = t + 0.5
        if state.tab == "attrib" and sigJoueurs ~= SignatureJoueurs() then RemplirJoueurs() end
    end

    fr:Refresh(true)

    -- refaite sous une fenetre deja ouverte : celle-ci repasse devant
    if IsValid(M.Formulaire) then M.Formulaire:MoveToFront() end
    if IsValid(UI.Dialog) then UI.Dialog:MoveToFront() end

    if not silencieux then UI.Sound("open") end
    return fr
end
LBDH_Medailles.OuvrirMenu = OpenMenu

-- La fenetre ouverte (apercu, autres addons) : nil si elle est fermee.
function LBDH_Medailles.FenetreMenu()
    return IsValid(frame) and frame or nil
end

net.Receive("lbdh_medailles_open", function() OpenMenu() end)

-- Le menu se rafraichit si la synchro change pendant qu'il est ouvert.
hook.Add("lbdh_medailles_changed", "lbdh_medailles_menu_refresh", function()
    if IsValid(frame) and frame.Refresh then frame:Refresh() end
end)

-- Une demande arrive ou part : le bandeau change de hauteur, on reconstruit la fenetre (l'etat du menu,
-- joueur choisi et selection, est garde). Pas pendant le fondu de fermeture : elle se rouvrirait.
hook.Add("lbdh_medailles_demandes_changed", "lbdh_medailles_menu_demandes", function()
    if IsValid(frame) and not frame.ferme then OpenMenu(true) end
end)

-- L'echelle de l'interface change : la fenetre se refait a la bonne taille, l'etat est garde.
-- La langue change (lbdh_langue) : pareil, les textes traduits a la construction (libelles des cartes coupes
-- en lignes, onglets, filtres) sont refaits dans la nouvelle langue.
local function Refaire()
    if not IsValid(frame) then return end
    timer.Simple(0, function()
        if IsValid(frame) and not frame.ferme then OpenMenu(true) end
    end)
end
hook.Add("Limule.UI.ScaleChanged", CROCHET, Refaire)
hook.Add("LBDH_LangueChangee", CROCHET, Refaire)

