-- oink.industries
-- lua source: addons/lbdh_medailles/lua/lbdh_medailles/cl_mamedaille.lua
--[[
    LBDH - Medailles : MENU JOUEUR « Ma médaille » (!mamedaille). CLIENT.
    Disposition validee sur ebauche le 18/09 (variante A) : recherche, filtre par camp, grille des vraies
    medailles a gauche ; a droite la medaille choisie, l'apercu chat + Tab, la remarque pour l'equipe, l'envoi.
    Le serveur (sv_demandes.lua) decide de tout : credits, validite, doublons.

    Refait le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
    lib v3, pas simplement les convertir ») :
      - recherche et remarque : LimuleUIEntry (champ de recherche de la lib s'il existe) ;
      - filtres par camp, envoi, croix : LimuleUIButton et LimuleUIIconButton ; la grille defile dans un
        LimuleUIScroll ;
      - cadre, cartes, apercus et textes : UI.RoundRect, UI.DrawIcon, UI.Text / UI.TextMid / UI.Wrap, polices
        UI.Font aux tailles sures (13, 14, 20), sans capitales ; couleurs lues dans UI.Colors au dessin,
        tailles en UI.S (repere 1920x1080) ;
      - retours d'action : Limule.Notify.Show (LBDH_Medailles.Dire), sinon la ligne de chat d'avant.
    Avant : DFrame, DTextEntry et DButton peints a la main, polices Segoe UI / Bahnschrift, palette en dur,
    flou de LimuleLib v2. Sans la lib v3, la commande repond dans le chat.

    Echap ferme la fenetre (hook OnPauseMenuShow, pose a l'ouverture, retire a la fermeture).
]]

LBDH_Medailles = LBDH_Medailles or {}
LBDH_Medailles.Moi = LBDH_Medailles.Moi or { credits = 0, demandes = {} }
LBDH_Medailles.DemandesStaff = LBDH_Medailles.DemandesStaff or {}

local M = LBDH_Medailles
local Cfg = M.Config
local Tr = M.Tr

local COL_OR, COL_BLANC = Color(210, 160, 50), Color(239, 232, 216) -- repli chat seulement
local CROCHET = "LBDH_MaMedaille"

--------------------------------------------------------------------------------
--                                   ETAT                                      --
--------------------------------------------------------------------------------
local frame
local etat = { recherche = "", cat = nil, choix = nil, remarque = "" }

-- Camp par defaut : devine d'apres le modele du joueur.
local function CampParDefaut()
    local ply = LocalPlayer()
    local m = IsValid(ply) and string.lower(ply:GetModel() or "") or ""
    if string.find(m, "/wss/", 1, true) or string.find(m, "^models/ad/") then return "ALL" end
    return "US"
end

local function Normaliser(s)
    s = string.lower(tostring(s or ""))
    local accents = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
        ["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c",
        ["É"] = "e", ["È"] = "e" }
    for a, b in pairs(accents) do s = string.Replace(s, a, b) end
    return s
end

local function Filtrer()
    local q = Normaliser(string.Trim(etat.recherche))
    local out = {}
    for _, e in ipairs(M.Catalog or {}) do
        local okCat = (q ~= "") or (not etat.cat) or M.CategoryOf(e) == etat.cat
        local okTxt = (q == "") or string.find(Normaliser(e.label), q, 1, true)
        if okCat and okTxt then out[#out + 1] = e end
    end
    return out
end

local function Compter(catId)
    local n = 0
    for _, e in ipairs(M.Catalog or {}) do
        if M.CategoryOf(e) == catId then n = n + 1 end
    end
    return n
end

local function Longueur(t)
    return (utf8 and utf8.len(t)) or #t
end

-- Medaille calee a gauche sur x (case boxW x boxH centree sur cy). Renvoie la largeur dessinee.
local function MedailleAGauche(UI, id, x, cy, boxW, boxH)
    local mat = M.GetMaterial(id)
    if mat and not mat:IsError() then
        local iw = M.FitBox(mat, boxW, boxH)
        M.DessinerMat(mat, x + iw / 2, cy, boxW, boxH)
        return iw
    end
    local c = math.min(boxW, boxH)
    return M.DessinerDans(UI, id, x + c / 2, cy, boxW, boxH)
end

--------------------------------------------------------------------------------
--                                   MENU                                      --
--------------------------------------------------------------------------------
-- silencieux : la fenetre se refait sur place (donnees recues, echelle changee), sans fondu ni son.
local function Ouvrir(silencieux)
    if IsValid(frame) then frame:Remove() end
    frame = nil

    local UI = M.UIv3()
    if not UI then
        chat.AddText(COL_OR, "[MÉDAILLES] ", COL_BLANC, "Le menu demande LimuleLib v3.")
        return
    end
    if not etat.cat then etat.cat = CampParDefaut() end

    local S = UI.S
    local pad, ecart, cp = S(20), S(16), S(16)
    local W = math.min(S(1180), ScrW() - S(40))
    local H = math.min(S(760), ScrH() - S(40))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local hautY = by + S(80)
    local droiteW = S(360)
    local gaucheW = W - 2 * pad - ecart - droiteW
    local gx, dx = bx + pad, bx + W - pad - droiteW
    local carteH = by + H - pad - hautY
    local remarqueMax = Cfg.DemandeRemarqueMax or 160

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
        UI.Sound("close")
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
    end
    fr.Fermer = Fermer

    fr.OnRemove = function()
        if frame ~= nil and frame ~= fr then return end -- une fenetre plus recente a pris la place
        frame = nil
        hook.Remove("OnPauseMenuShow", CROCHET)
        timer.Remove("LBDH_MaMedaille_Envoi")
    end

    -- Echap : le menu du jeu ne s'ouvre pas, la fenetre se ferme.
    hook.Add("OnPauseMenuShow", CROCHET, function()
        if not (IsValid(frame) and frame.Fermer) then return end
        frame.Fermer()
        return false
    end)

    -- Ce que le joueur porte ou a deja demande (cartes grisees) : refait quand les donnees changent.
    local portees, demandees = {}, {}
    local function Recalculer()
        portees, demandees = {}, {}
        local ply = LocalPlayer()
        if IsValid(ply) and M.GetByPlayer then
            for _, id in ipairs(M.GetByPlayer(ply)) do portees[id] = true end
        end
        for _, d in ipairs(M.Moi.demandes or {}) do demandees[d.medal] = true end
    end
    fr.Recalculer = Recalculer
    Recalculer()

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        -- en-tete : icone dans un rond, titre, etat des demandes
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("medal", bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Ma médaille", UI.Font(20, 700), tx, by + pad + S(8), C.Text)

        local n = M.Moi.credits or 0
        local sous
        if n > 0 then
            sous = "Affichage de médaille  ·  " .. n .. (n > 1 and " demandes disponibles" or " demande disponible")
        elseif #M.Moi.demandes > 0 then
            sous = "Affichage de médaille  ·  demande en attente de validation"
        else
            sous = "Affichage de médaille  ·  aucune demande disponible"
        end
        UI.TextMid(sous, UI.Font(13, 500), tx, by + pad + S(29), n > 0 and C.AccentText or C.Text2)
    end
    -- un clic sur le voile ne fait rien : la fenetre se ferme par sa croix ou par Echap

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = Fermer

    ---------------------------------------------------------------- gauche
    -- le texte d'attente est dessine par le moteur : la version anglaise ne le voit pas passer, on le traduit ici
    local attenteRecherche = Tr("Rechercher une médaille…")
    local recherche
    if UI.SearchField then
        recherche = UI.SearchField(fr, attenteRecherche)
        recherche.entry:DockMargin(S(32), 0, S(8), 0) -- pas de compteur a droite : toute la largeur au texte
    else
        recherche = vgui.Create("LimuleUIEntry", fr)
        recherche:SetPlaceholder(attenteRecherche)
    end
    recherche:SetPos(gx, hautY)
    recherche:SetSize(gaucheW, S(38))
    recherche:SetValue(etat.recherche)
    recherche.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
    recherche.noEnterSound = true

    local grilleY = hautY + S(38) + S(10) + S(32) + S(12)
    local grille = vgui.Create("LimuleUIScroll", fr)
    grille:SetPos(gx, grilleY)
    grille:SetSize(gaucheW, by + H - pad - grilleY)

    local Reconstruire -- defini plus bas

    -- filtres par camp : seulement les categories qui ont des medailles
    local cats = {}
    for _, c in ipairs(Cfg.Categories or {}) do
        if Compter(c.id) > 0 then cats[#cats + 1] = c end
    end
    if Compter(Cfg.OtherCategory.id) > 0 then cats[#cats + 1] = Cfg.OtherCategory end
    local px = gx
    for _, c in ipairs(cats) do
        local b = M.Pastille(UI, fr, c.label, Compter(c.id),
            function() return etat.cat == c.id and string.Trim(etat.recherche) == "" end,
            function()
                etat.cat = c.id
                etat.recherche = ""
                recherche:SetValue("")
                Reconstruire()
            end)
        b:SetPos(px, hautY + S(38) + S(10))
        px = px + b:GetWide() + S(8)
    end

    ---------------------------------------------------------------- droite
    local envoyer
    local carte = vgui.Create("Panel", fr)
    carte:SetPos(dx, hautY)
    carte:SetSize(droiteW, carteH)

    local remarqueY, remarqueH = S(276), S(66)
    local boutonH, piedH = S(40), S(56)
    local boutonY = carteH - cp - piedH - S(10) - boutonH

    carte.Paint = function(s, w, h)
        local C = UI.Colors
        local f13, f14 = UI.Font(13, 500), UI.Font(14, 600)
        UI.RoundRect(0, 0, w, h, S(10), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Surface2)

        -- medaille choisie
        UI.TextMid("Médaille choisie", f13, cp, S(22), C.Text3)
        local cy = S(68)
        if etat.choix then
            M.DessinerDans(UI, etat.choix, cp + S(32), cy, S(64), S(54))
            local e = M.ById[etat.choix]
            local gros = UI.Font(14, 700)
            local lignes = M.Lignes(UI, Tr(e and e.label or etat.choix), gros, w - cp * 2 - S(78), 3)
            local n, pas = #lignes, S(19)
            for i = 1, n do
                UI.TextMid(lignes[i], gros, cp + S(78), cy - (n - 1) * pas / 2 + (i - 1) * pas, C.Text)
            end
        else
            UI.DrawIcon("medal", cp + S(9), cy, 18, C.Text3)
            UI.TextMid("Choisis une médaille dans la liste.", f13, cp + S(28), cy, C.Text3)
        end
        surface.SetDrawColor(C.Line)
        surface.DrawRect(cp, S(108), w - cp * 2, 1)

        -- apercu : la ligne de chat, puis la ligne du Tab
        UI.TextMid("Aperçu", f13, cp, S(128), C.Text3)
        local ply = LocalPlayer()
        local nick = IsValid(ply) and ply:Nick() or "Toi"

        local y = S(144)
        UI.RoundRect(cp, y, w - cp * 2, S(36), S(8), C.Surface1)
        local lx = cp + S(12)
        lx = lx + UI.TextMid("[21:04]", f13, lx, y + S(18), C.Text3) + S(8)
        if etat.choix then
            lx = lx + MedailleAGauche(UI, etat.choix, lx, y + S(18), S(44), S(22)) + S(8)
        end
        UI.TextMidFit(s, nick, f14, lx, y + S(18), w - cp - S(12) - lx, C.Text)

        y = S(186)
        UI.RoundRect(cp, y, w - cp * 2, S(42), S(8), C.Surface1)
        UI.RoundRect(cp + S(8), y + S(8), S(26), S(26), S(6), C.Surface3)
        UI.DrawIcon("user", cp + S(21), y + S(21), 16, C.Text3)
        local nx = cp + S(44)
        nx = nx + UI.TextMidFit(s, nick, f14, nx, y + S(21), w - cp * 2 - S(44) - S(84), C.Text) + S(10)
        if etat.choix then
            MedailleAGauche(UI, etat.choix, nx, y + S(21), S(60), S(24))
        end
        surface.SetDrawColor(C.Line)
        surface.DrawRect(cp, S(242), w - cp * 2, 1)

        -- remarque (le champ est pose dessous) et son compteur
        UI.TextMid("Remarque pour l'équipe (facultatif)", f13, cp, S(262), C.Text3)
        UI.TextMid(Longueur(etat.remarque) .. " / " .. remarqueMax, f13, w - cp, S(262), C.Text3, TEXT_ALIGN_RIGHT)

        -- demandes deja en attente
        local attente = M.Moi.demandes
        if #attente > 0 then
            local noms = {}
            for _, d in ipairs(attente) do
                local e = M.ById[d.medal]
                noms[#noms + 1] = Tr(e and e.label or d.medal)
            end
            local ay = remarqueY + remarqueH + S(12)
            UI.DrawIcon("hourglass-medium", cp + S(7), ay + S(9), 14, C.AccentText)
            local place = math.max(1, math.floor((boutonY - S(10) - ay) / S(18)))
            local lignes = M.Lignes(UI, Tr("En attente : ") .. table.concat(noms, ", "), f13, w - cp * 2 - S(22), place)
            for i, l in ipairs(lignes) do
                UI.Text(l, f13, cp + S(22), ay + (i - 1) * S(18), C.AccentText)
            end
        end

        -- pied : le delai de validation
        local pied = M.Lignes(UI, Tr("L'équipe vérifie et active l'affichage sous 72 h. Tu es prévenu en jeu dès que c'est fait."),
            f13, w - cp * 2, 3)
        local n = #pied
        for i = 1, n do
            UI.Text(pied[i], f13, cp, h - cp - n * S(18) + (i - 1) * S(18), C.Text3)
        end
    end

    local remarque = vgui.Create("LimuleUIEntry", carte)
    remarque:SetMultiline(true, 3)
    remarque:SetPos(cp, remarqueY)
    remarque:SetSize(droiteW - cp * 2, remarqueH)
    remarque:SetPlaceholder(Tr("Où et quand l'as-tu reçue ?"))
    remarque:SetValue(etat.remarque)
    remarque.entry.LBDH_LangueBrut = true -- texte du joueur : jamais traduit
    -- pas un caractere de plus que le maximum (le serveur recoupe de toute facon)
    remarque.entry.AllowInput = function(e, car)
        return Longueur(e:GetText() .. car) > remarqueMax
    end
    -- un collage (Ctrl+V) ne passe pas par AllowInput : le texte est recoupe ici, le compteur ne depasse jamais
    remarque.OnChange = function(s, v)
        v = tostring(v or "")
        if Longueur(v) > remarqueMax then
            v = Limule.String.Truncate(v, remarqueMax)
            s.entry:SetText(v) -- SetText ne rappelle pas OnChange
            s.entry:SetCaretPos(Longueur(v))
        end
        etat.remarque = v
    end

    local boutonW = droiteW - cp * 2
    envoyer = vgui.Create("LimuleUIButton", carte)
    envoyer.noClickSound = true
    local function EtatBouton()
        local dispo = (M.Moi.credits or 0) > 0
        -- grise, le bouton passe en gris : un libelle sombre sur l'accent estompe ne se lit pas
        envoyer:SetVariant(dispo and "primary" or "secondary")
        envoyer:SetIcon(dispo and "paper-plane-tilt" or nil)
        envoyer:SetLabel(dispo and "Envoyer la demande" or "Aucune demande disponible")
        envoyer:SetEnabled(dispo)
        -- SetLabel remet le bouton a la largeur de son libelle : on lui rend sa taille
        envoyer:SetPos(cp, boutonY)
        envoyer:SetSize(boutonW, boutonH)
    end
    EtatBouton()
    envoyer.DoClick = function(s)
        if s:IsBusy() or (M.Moi.credits or 0) <= 0 then return end
        if not etat.choix then
            M.Dire("Choisis d'abord une médaille dans la liste.", "WARN")
            return
        end
        UI.Sound("click")
        net.Start("lbdh_medailles_demande")
            net.WriteString(etat.choix)
            net.WriteString(etat.remarque or "")
        net.SendToServer()
        etat.choix, etat.remarque = nil, ""
        remarque:SetValue("")

        -- la reponse du serveur refait la fenetre ; sans reponse (envois trop rapproches), le bouton revient
        s:SetBusy(true, "Envoi…")
        s:SetSize(boutonW, boutonH)
        timer.Create("LBDH_MaMedaille_Envoi", 4, 1, function()
            if not IsValid(s) then return end
            s:SetBusy(false)
            s:SetSize(boutonW, boutonH)
        end)
    end

    ---------------------------------------------------------------- grille
    function Reconstruire()
        grille:Clear()
        grille:GetVBar():SetScroll(0)
        local liste = Filtrer()

        if #liste == 0 then
            local vide = grille:Add("Panel")
            vide:Dock(TOP)
            vide:SetTall(S(60))
            vide.Paint = function(_, _, h)
                local C = UI.Colors
                UI.DrawIcon("magnifying-glass", S(11), h / 2, 16, C.Text3)
                UI.TextMid("Aucune médaille ne correspond.", UI.Font(13, 500), S(28), h / 2, C.Text3)
            end
            return
        end

        local cols, gap = 4, S(10)
        local cw = math.floor((gaucheW - S(12) - gap * (cols - 1)) / cols)
        -- 3 lignes de libelle : « Agrafe de combat rapproché de la Luftwaffe » existe en argent, bronze et or,
        -- la fin du nom doit rester lisible.
        local ch = S(136)
        local police = UI.Font(13, 600)

        local conteneur = grille:Add("Panel")
        conteneur:Dock(TOP)
        conteneur:SetTall(math.ceil(#liste / cols) * (ch + gap))

        for i, e in ipairs(liste) do
            local b = vgui.Create("DButton", conteneur)
            b:SetText("")
            b:SetSize(cw, ch)
            b:SetPos(((i - 1) % cols) * (cw + gap), math.floor((i - 1) / cols) * (ch + gap))
            local lignes, coupe = M.Lignes(UI, Tr(e.label), police, cw - S(16), 3)
            if coupe then b.LimuleTip = Tr(e.label) end -- libelle fini par « … » : le nom entier au survol
            b.Paint = function(s, w, h)
                local C = UI.Colors
                local on = (etat.choix == e.id)
                local bloque = portees[e.id] or demandees[e.id]
                local hov = UI.Anim(s, "h", (s:IsHovered() and not bloque and not on) and 1 or 0, 18)
                if on then
                    UI.RoundRect(0, 0, w, h, S(10), C.Accent)
                    UI.RoundRect(2, 2, w - 4, h - 4, S(10) - 2, UI.Mix(C.Surface2, C.Accent, 0.12))
                else
                    UI.RoundRect(0, 0, w, h, S(10), C.Line)
                    UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Surface2)
                    if hov > 0 then
                        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, UI.Alpha(C.Surface3, 255 * hov))
                    end
                end
                M.DessinerDans(UI, e.id, w / 2, S(46), w - S(24), S(58), bloque and 90 or 255)
                local n, pas = #lignes, S(17)
                local ty = h - S(10) - n * pas
                for k = 1, n do
                    UI.Text(lignes[k], police, w / 2, ty + (k - 1) * pas,
                        on and C.AccentText or (bloque and C.Text3 or C.Text), TEXT_ALIGN_CENTER)
                end
                if bloque then
                    local porte = portees[e.id]
                    local col = porte and C.Ok or C.AccentText
                    local tag = Tr(porte and "Portée" or "Demandée")
                    local tw = UI.TextW(tag, police) + S(14)
                    UI.RoundRect(w - tw - S(6), S(6), tw, S(22), S(11), UI.Mix(C.Surface1, col, 0.18))
                    UI.TextMid(tag, police, w - S(6) - tw / 2, S(17), col, TEXT_ALIGN_CENTER)
                end
                return true
            end
            b.DoClick = function()
                if portees[e.id] or demandees[e.id] then
                    UI.Sound("refused")
                    return
                end
                UI.Sound("pick")
                etat.choix = e.id
            end
        end
    end

    recherche.OnChange = function(_, v)
        etat.recherche = v
        Reconstruire()
    end

    Reconstruire()
    if not silencieux then UI.Sound("open") end
    return fr
end
LBDH_Medailles.OuvrirMaMedaille = Ouvrir

-- La fenetre ouverte (apercu, autres addons) : nil si elle est fermee.
function LBDH_Medailles.FenetreMaMedaille()
    return IsValid(frame) and frame or nil
end

-- Une medaille attribuee ou retiree pendant que la fenetre est ouverte : les cartes grisees suivent.
hook.Add("lbdh_medailles_changed", "lbdh_mamedaille_refresh", function()
    if IsValid(frame) and frame.Recalculer then frame.Recalculer() end
end)

-- L'echelle de l'interface change : la fenetre se refait a la bonne taille, la saisie est gardee.
-- La langue change (lbdh_langue) : pareil, les textes traduits a la construction (libelles des cartes coupes
-- en lignes, filtres, textes d'attente des champs) sont refaits dans la nouvelle langue.
local function Refaire()
    if not IsValid(frame) then return end
    timer.Simple(0, function()
        if IsValid(frame) and not frame.ferme then Ouvrir(true) end
    end)
end
hook.Add("Limule.UI.ScaleChanged", CROCHET, Refaire)
hook.Add("LBDH_LangueChangee", CROCHET, Refaire)

--------------------------------------------------------------------------------
--                                  RESEAU                                     --
--------------------------------------------------------------------------------
net.Receive("lbdh_medailles_moi", function()
    local ouvrir = net.ReadBool()
    local credits = net.ReadUInt(8)
    local n = net.ReadUInt(8)
    local demandes = {}
    for _ = 1, n do
        demandes[#demandes + 1] = { medal = net.ReadString(), t = net.ReadUInt(32) }
    end
    local message = net.ReadString()
    local genre = net.ReadUInt(3) -- 0 (serveur d'avant le 10/11) : information

    LBDH_Medailles.Moi = { credits = credits, demandes = demandes }

    if message ~= "" then
        LBDH_Medailles.Dire(message, genre)
    end
    if ouvrir then
        Ouvrir()
    elseif IsValid(frame) and not frame.ferme then
        -- garde la recherche, le filtre et la remarque ; la grille se met a jour
        -- (pas pendant le fondu de fermeture : la fenetre se rouvrirait)
        Ouvrir(true)
    end
end)

net.Receive("lbdh_medailles_demandes_staff", function()
    local n = net.ReadUInt(8)
    local liste = {}
    for _ = 1, n do
        liste[#liste + 1] = {
            id = net.ReadString(), sid = net.ReadString(), nom = net.ReadString(),
            medal = net.ReadString(), remarque = net.ReadString(), t = net.ReadUInt(32),
        }
    end
    LBDH_Medailles.DemandesStaff = liste
    hook.Run("lbdh_medailles_demandes_changed")
end)

-- Validation / refus depuis le menu de la direction (cl_medailles_menu.lua).
function LBDH_Medailles.Decider(id, valide)
    net.Start("lbdh_medailles_decision")
        net.WriteString(id)
        net.WriteBool(valide and true or false)
    net.SendToServer()
end

