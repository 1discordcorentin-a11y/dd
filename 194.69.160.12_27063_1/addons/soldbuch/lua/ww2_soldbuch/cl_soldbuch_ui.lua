-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_soldbuch_ui.lua
--[[ ============================================================================
    WW2 SOLDBUCH — cl_soldbuch_ui.lua  (CLIENT — outils communs des fenêtres, LimuleLib v3)

    Refait le 10/11 : toutes les fenêtres du livret sont faites avec les composants de LimuleLib v3
    (LimuleUIButton, LimuleUIIconButton, LimuleUIEntry, LimuleUIScroll, LimuleUIToggle), dessinées par
    UI.RoundRect, UI.DrawIcon, UI.TextMid / UI.TextMidFit / UI.Wrap, couleurs de UI.Colors lues au dessin,
    tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24). Plus aucun appel à LimuleLib (v2),
    plus de DFrame, de DLabel, de DTextEntry nu, de Derma_Query, de Derma_StringRequest ni de DermaMenu.

    Ce fichier porte ce que les fenêtres partagent :
      - K.UIv3()      : la lib et ses composants sont là (sinon nil : rien ne s'ouvre, un message dans le chat) ;
      - K.Dire()      : notification de la lib, sinon une ligne dans le chat ;
      - K.Fenetre()   : cadre de la lib (boîte arrondie, icône dans un rond, titre, aide, croix), sons d'ouverture
                        et de fermeture, clic droit et Échap ;
      - K.Feuille()   : le même cadre autour d'une feuille de papier (formulaires et documents du livret) ;
      - K.Champ(), K.BoutonPapier(), K.Croix(), K.Texte(), K.Defile() : ce qu'on pose sur le papier.

    Le papier. Les pages du livret et ses formulaires imitent des documents d'époque : ils restent du papier
    crème écrit à l'encre, en Courier (imprimé) et en script (manuscrit). C'est le contenu, comme une image : ses
    mesures sont celles du document (pixels à 1920x1080), sa palette est fixe (K.P). Tout ce qui l'entoure et tout
    ce qu'on y manipule vient de la lib : cadre, boutons, champs, listes qui défilent, interrupteurs.

    Deux sortes de fenêtres, comme avant :
      - posées en bas à droite, sans voile : le livret se tient en main, on continue de marcher, de regarder et de
        parler (F3 rend ou reprend la souris, clic droit ferme une fenêtre à la fois) ;
      - au centre avec un voile (o.modal) : tracé de la signature, choix d'un tampon, menu radial.
============================================================================ ]]

WW2_SB = WW2_SB or {}
WW2_SB.K = WW2_SB.K or {}
local K = WW2_SB.K
local R = WW2_SB.R

------------------------------------------------------------------------
-- LA LIB
------------------------------------------------------------------------

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUIToggle" }

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
function K.UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.S and UI.Font and UI.RoundRect
        and UI.DrawIcon and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap and UI.LineH
        and UI.Ellipsis and UI.Mix and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm and UI.Prompt) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Ceux qui sont coupés en
     lignes avant d'être dessinés, les fenêtres d'UI.Confirm et d'UI.Prompt, les notifications et les textes
     d'attente des champs lui échappent : ils sont traduits ici. ]]
function K.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

local COL_TAG, COL_TEXTE = Color(180, 150, 90), Color(232, 226, 210)

-- Notification de LimuleLib v3 si elle tourne (renvoie true). genre : "INFO", "SUCCESS", "WARN" ou "ERROR".
function K.Notifier(texte, genre, duree, id)
    local L = Limule
    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
        L.Notify.Show(K.Tr(texte), L.NOTIFY[genre] or L.NOTIFY.INFO, duree, id)
        return true
    end
    return false
end

-- Message au joueur : la notification, sinon une ligne dans le chat.
function K.Dire(texte, genre, duree)
    if K.Notifier(texte, genre, duree) then return true end
    chat.AddText(COL_TAG, "[Soldbuch] ", COL_TEXTE, texte)
    return false
end

--[[ Nom d'un poste sans le symbole de camp en tête (✠, ✪) : Manrope ne les a pas, ils sortent en petit rectangle.
     Même remède que le courrier, l'armurerie et le menu des spawns. Traduit d'abord : la version anglaise connaît
     le nom entier, symbole compris. ]]
function K.SansSymbole(nom)
    nom = K.Tr(tostring(nom or ""))
    for _ = 1, 3 do
        local s = string.gsub(nom, "^[\226-\239][\128-\191][\128-\191]%s*", "")
        if s == nom then break end
        nom = s
    end
    return nom
end

-- Sans la lib v3 : rien ne s'ouvre, le joueur sait pourquoi (une fois toutes les cinq secondes au plus).
local prochainAvis = 0
function K.SansLib()
    if RealTime() < prochainAvis then return end
    prochainAvis = RealTime() + 5
    chat.AddText(COL_TAG, "[Soldbuch] ", COL_TEXTE, "Le livret militaire demande LimuleLib v3.")
end

------------------------------------------------------------------------
-- PALETTE DU PAPIER
-- Couleurs fixes du document (les mêmes objets à chaque image : UI.Mix et UI.Alpha gardent leurs mélanges en
-- mémoire par couleur, une couleur neuve à chaque dessin les ferait grossir pour rien).
------------------------------------------------------------------------

K.P = K.P or {
    papier      = Color(242, 232, 208),
    encre       = Color(44, 36, 22),
    encreDouce  = Color(92, 77, 55),
    encreBleue  = Color(26, 58, 106),
    encrePale   = Color(139, 125, 105),
    trait       = Color(70, 60, 45),
    creux       = Color(255, 252, 240),
    sepia       = Color(150, 60, 42),      -- encre rouge-sépia des feuilles (neutre entre les camps)
    ardoise     = Color(58, 78, 108),      -- encre des outils de gestion
    vert        = Color(40, 96, 52),
    rouge       = Color(150, 40, 32),
    axe         = Color(140, 36, 30),      -- accent du camp (tampon rouge / encre bleue)
    us          = Color(52, 78, 120),
}
local P = K.P

function K.Accent(side) return side == "us" and P.us or P.axe end

-- Encre d'un bouton ou d'une marque selon son rôle.
function K.EncreDe(genre, side)
    if genre == "send" then return P.vert end
    if genre == "danger" then return P.rouge end
    if genre == "admin" then return P.ardoise end
    if genre == "camp" then return K.Accent(side) end
    return P.sepia
end

------------------------------------------------------------------------
-- PLACE ET FERMETURE
------------------------------------------------------------------------

-- Fenêtre posée en bas à droite (livret tenu en main : la vue sur le jeu reste dégagée), toujours dans l'écran.
WW2_SB.UI_MARGIN = WW2_SB.UI_MARGIN or 24
function WW2_SB.PlaceBR(frame)
    if not IsValid(frame) then return end
    local m = WW2_SB.UI_MARGIN
    frame:SetPos(math.max(m, ScrW() - frame:GetWide() - m), math.max(m, ScrH() - frame:GetTall() - m))
end

--[[ Fermeture, une fenêtre à la fois : le clic droit et Échap ferment la même, dans le même ordre. D'abord une
     fenêtre au centre (priorité 0), puis le livret (1), puis les feuilles et les outils (2), la plus récente
     d'abord. Une fenêtre inscrite « sans clic droit » ne se ferme que par Échap, sa croix ou ses boutons (tracé de
     la signature, demande de contrôle : un clic droit donné pour ranger son livret ne doit pas y répondre).
     Échap passe par OnPauseMenuShow : le menu du jeu ne s'ouvre pas tant qu'une fenêtre du livret est ouverte ;
     le hook est posé à la première fenêtre et retiré quand la dernière se ferme. ]]
WW2_SB._closables = WW2_SB._closables or {}
WW2_SB._closeSeq  = WW2_SB._closeSeq or 0

local function Purger()
    local liste = WW2_SB._closables
    for i = #liste, 1, -1 do
        if not IsValid(liste[i].f) then table.remove(liste, i) end
    end
    if #liste == 0 then hook.Remove("OnPauseMenuShow", "WW2_SB.Fenetres") end
end

local function Prochaine(parEchap)
    Purger()
    local best
    for _, c in ipairs(WW2_SB._closables) do
        if (parEchap or not c.sansClicDroit)
            and (not best or c.prio < best.prio or (c.prio == best.prio and c.seq > best.seq)) then
            best = c
        end
    end
    return best
end

local function FermerUne(parEchap)
    local c = Prochaine(parEchap)
    if not c then return false end
    if c.f.Fermer then c.f.Fermer() else c.f:Remove() end
    return true
end

local function Echap()
    local UI = Limule and Limule.UI
    if UI and IsValid(UI.Dialog) then return end   -- une question de la lib (UI.Confirm, UI.Prompt) se ferme d'abord
    if FermerUne(true) then return false end
end

function WW2_SB.RegisterClosable(frame, prio, sansClicDroit)
    if not IsValid(frame) then return end
    for _, c in ipairs(WW2_SB._closables) do
        if c.f == frame then c.prio = prio or c.prio return end
    end
    WW2_SB._closeSeq = WW2_SB._closeSeq + 1
    WW2_SB._closables[#WW2_SB._closables + 1] = { f = frame, prio = prio or 2, seq = WW2_SB._closeSeq,
        sansClicDroit = sansClicDroit == true }
    hook.Add("OnPauseMenuShow", "WW2_SB.Fenetres", Echap)
end

function WW2_SB.UnregisterClosable(frame)
    local liste = WW2_SB._closables
    for i = #liste, 1, -1 do
        if liste[i].f == frame then table.remove(liste, i) end
    end
    Purger()
end

-- Clic droit : lu à la source (la fenêtre n'a pas forcément la souris), un clic = une fermeture.
local clicArme = false
hook.Add("Think", "WW2_SB_GlobalRMBClose", function()
    if input.IsMouseDown(MOUSE_RIGHT) then
        if clicArme then
            clicArme = false
            if #WW2_SB._closables > 0 then FermerUne(false) end
        end
    else
        clicArme = true
    end
end)

------------------------------------------------------------------------
-- FENÊTRE
------------------------------------------------------------------------

local ouvertes = {}   -- fenêtres uniques, par clé

--[[ Ouvre une fenêtre du livret.
     o = {
         W, H    = taille de la boîte en pixels écran (l'appelant ajoute ses marges en UI.S à la taille du papier),
         icone, titre, aide = en-tête (titre et aide : texte, ou fonction qui le rend),
         cle     = une seule fenêtre par clé : si elle est déjà ouverte, elle revient devant et c'est elle qui est
                   rendue, avec true (l'appelant sort sans rien reconstruire : une saisie en cours n'est jamais perdue),
         modal   = au centre avec un voile ; sinon posée en bas à droite, sans voile,
         prio    = ordre de fermeture (défaut 2 ; le livret 1 ; modal 0),
         sansClicDroit = le clic droit ne la ferme pas (Échap, la croix et ses boutons seulement),
         reserve = largeur gardée libre à droite du titre (boutons posés dans l'en-tête),
         muet    = pas de son d'ouverture (fenêtre refaite sur place),
         aideGauche = l'aide du mode (F3) à gauche de la bande basse au lieu du centre,
         peindre = function(boite, Co, w, h) : dessin propre à la fenêtre, après le cadre et l'en-tête,
     }
     Rend fr (EditablePanel) : fr.boite (le panneau où poser le contenu ; fr lui-même hors modal), fr.pad (marge),
     fr.tete (y sous l'en-tête), fr.bas (bande basse de l'aide F3), fr.Fermer(sansSon). fr.sbAide, si elle existe,
     rend la ligne d'aide dessinée en bas (posée par MakeActionForm / MakeFloating). ]]
function K.Fenetre(UI, o)
    local S = UI.S
    if o.cle then
        local deja = ouvertes[o.cle]
        if IsValid(deja) and not deja.ferme then
            deja:MoveToFront()
            deja:MakePopup()
            return deja, true
        end
        ouvertes[o.cle] = nil
    end

    local pad, tete = S(16), S(68)
    local W, H = math.min(o.W, ScrW() - S(16)), math.min(o.H, ScrH() - S(16))

    local fr = vgui.Create("EditablePanel")
    local boite = fr
    if o.modal then
        fr:SetPos(0, 0)
        fr:SetSize(ScrW(), ScrH())
        boite = vgui.Create("Panel", fr)
        boite:SetSize(W, H)
        boite:SetPos(math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2))
        fr.Paint = function(_, w, h)
            surface.SetDrawColor(UI.Alpha(UI.Colors.Veil, 110))
            surface.DrawRect(0, 0, w, h)
        end
        -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix, ses boutons ou Échap
    else
        fr:SetSize(W, H)
        WW2_SB.PlaceBR(fr)
    end
    fr:MakePopup()
    fr.boite, fr.pad, fr.tete, fr.bas, fr.W, fr.H = boite, pad, tete, S(26), W, H

    local croix = vgui.Create("LimuleUIIconButton", boite)
    croix:SetIcon("x", 16)
    croix:SetPos(W - pad - croix:GetWide(), pad + S(4))
    local fin = W - pad - croix:GetWide() - S(12) - (o.reserve or 0)

    -- Le panneau n'est détruit qu'à l'image suivante (son OnRemove aussi) : la fenêtre sort tout de suite de la
    -- liste des fenêtres uniques et de l'ordre de fermeture, pour qu'une réouverture immédiate la refasse.
    function fr.Fermer(sansSon)
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        if sansSon == true then fr.sansSon = true end
        if o.cle and ouvertes[o.cle] == fr then ouvertes[o.cle] = nil end
        WW2_SB.UnregisterClosable(fr)
        fr:SetVisible(false)
        fr:Remove()
    end
    croix.DoClick = function() fr.Fermer() end

    boite.Paint = function(s, w, h)
        local Co = UI.Colors
        UI.RoundRect(0, 0, w, h, S(12), Co.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, Co.Surface1)

        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(pad, pad, r * 2, r * 2, r, UI.Mix(Co.Surface1, Co.Accent, 0.16))
        UI.DrawIcon(o.icone or "file-text", pad + r, pad + r, 18, Co.Accent)
        local tx = pad + r * 2 + S(12)
        local titre = isfunction(o.titre) and o.titre() or o.titre or ""
        local aide = isfunction(o.aide) and o.aide() or o.aide
        if aide and aide ~= "" then
            UI.TextMidFit(s, titre, UI.Font(20, 700), tx, pad + S(8), fin - tx, Co.Text)
            UI.TextMidFit(s, aide, UI.Font(13, 500), tx, pad + S(29), fin - tx, Co.Text2)
        else
            UI.TextMidFit(s, titre, UI.Font(20, 700), tx, pad + r, fin - tx, Co.Text)
        end

        -- aide du mode (F3, clic droit), en bas
        if fr.sbAide then
            if o.aideGauche then
                UI.TextMid(fr.sbAide(), UI.Font(13, 500), pad, h - S(13), Co.Text3)
            else
                UI.TextMid(fr.sbAide(), UI.Font(13, 500), w / 2, h - S(13), Co.Text3, TEXT_ALIGN_CENTER)
            end
        end
        if o.peindre then o.peindre(s, Co, w, h) end
    end

    fr.OnRemove = function(s)
        if not s.sansSon then UI.Sound("close") end
        WW2_SB.UnregisterClosable(s)
        if o.cle and ouvertes[o.cle] == s then ouvertes[o.cle] = nil end
    end
    if o.cle then ouvertes[o.cle] = fr end

    WW2_SB.RegisterClosable(fr, o.prio or (o.modal and 0 or 2), o.sansClicDroit)
    if not o.muet then UI.Sound("open") end
    return fr, false
end

-- Icône de l'en-tête d'une feuille, d'après le début de sa clé.
local ICONES = {
    detail = "file-text", paged = "book-open-text", formdetail = "graduation-cap", formvalid = "graduation-cap",
    gradevalid = "graduation-cap", eval = "clipboard-text", report = "clipboard-text", staffmedal = "medal-military",
    award = "medal-military", note = "note-pencil", warn = "warning", order = "scroll", convict = "gavel",
    demote = "arrow-fat-line-down", orderreport = "check-circle", orderdetail = "scroll", medform = "first-aid-kit",
    stamp = "stamp",
}

--[[ Feuille de papier dans un cadre de la lib : formulaires d'action et documents à lire.
     w, h : la feuille telle qu'elle a été composée (pixels du document, en-tête de 62 px compris : le titre y était
     imprimé, il est passé dans le cadre). Le contenu se pose dans fen.contenu avec ses coordonnées d'origine ; les
     tampons et signatures déjà apposés sur un document (positions en millièmes de la feuille) restent en face
     de leur texte. Rend fen (K.Fenetre) et true si la feuille était déjà ouverte. ]]
local HAUT = 62
function K.Feuille(UI, w, h, titre, aide, cle, icone)
    local S = UI.S
    local pad, tete, bas = S(16), S(68), S(26)
    local fen, deja = K.Fenetre(UI, {
        cle = cle, W = w + 2 * pad, H = tete + (h - HAUT) + bas,
        icone = icone or ICONES[string.match(tostring(cle or ""), "^(%a+)") or ""] or "file-text",
        titre = titre, aide = aide,
    })
    if deja then return fen, true end

    local papier = vgui.Create("Panel", fen)
    papier:SetPos(pad, tete)
    papier:SetSize(w, h - HAUT)
    papier.Paint = function(_, pw, ph)
        R.PaintPaper(0, 0, pw, ph)
        surface.SetDrawColor(UI.Alpha(P.trait, 110))
        surface.DrawOutlinedRect(0, 0, pw, ph, 1)
    end
    local contenu = vgui.Create("Panel", papier)
    contenu:SetPos(0, -HAUT)
    contenu:SetSize(w, h)
    fen.papier, fen.contenu = papier, contenu
    return fen, false
end

------------------------------------------------------------------------
-- MODES : écrire en marchant
------------------------------------------------------------------------

local function ModeSouris(frame, hk, clavierAuChat)
    frame.sbMouse = true   -- démarre en interaction (clic et écriture) ; F3 = se libérer pour marcher
    function frame:SBSetMouse(on)
        self.sbMouse = on
        if on then
            self:SetMouseInputEnabled(true); self:SetKeyboardInputEnabled(true); self:MakePopup()
        else
            self:SetMouseInputEnabled(false); self:SetKeyboardInputEnabled(false); self:KillFocus()
        end
    end
    frame:MakePopup()
    -- ouvrir le chat = curseur du jeu : la fenêtre devient cliquable le temps du chat
    hook.Add("StartChat", hk, function()
        if not IsValid(frame) then return end
        if clavierAuChat then frame:MakePopup() end
        frame:SetMouseInputEnabled(true); frame:SetKeyboardInputEnabled(false)
    end)
    hook.Add("FinishChat", hk, function()
        if IsValid(frame) and not frame.sbMouse then
            frame:SetMouseInputEnabled(false); frame:SetKeyboardInputEnabled(false); frame:KillFocus()
        end
    end)
    local baseThink = frame.Think
    frame.Think = function(self)
        if baseThink then baseThink(self) end
        local f3 = input.IsKeyDown(KEY_F3)
        if f3 and not self.sbF3Armed then self.sbF3Armed = true; self:SBSetMouse(not self.sbMouse) end
        if not f3 then self.sbF3Armed = false end
        if self.SBThink then self:SBThink() end
    end
end
K.ModeSouris = ModeSouris

--[[ Formulaire d'action : on continue de marcher et de parler (F3 rend la souris). Chaque nouveau formulaire se
     décale pour ne pas recouvrir les précédents ; la session de contrôle est entretenue toutes les 30 s. ]]
function WW2_SB.MakeActionForm(frame, target)
    if not IsValid(frame) then return end
    WW2_SB._openForms = WW2_SB._openForms or {}
    for i = #WW2_SB._openForms, 1, -1 do
        if not IsValid(WW2_SB._openForms[i]) then table.remove(WW2_SB._openForms, i) end
    end
    local casc = #WW2_SB._openForms
    if casc > 0 then
        local x, y = frame:GetPos()
        frame:SetPos(math.max(16, x - casc * 34), math.max(16, y - casc * 28))
    end
    WW2_SB._openForms[#WW2_SB._openForms + 1] = frame

    local hk = "SB_ActionChat_" .. tostring(frame)
    ModeSouris(frame, hk, true)
    frame.sbAide = function()
        return frame.sbMouse and "F3 : marcher · clic droit : fermer" or "mode marche · F3 : écrire · clic droit : fermer"
    end
    frame.sbKATarget = target
    frame.SBThink = function(self)
        if IsValid(self.sbKATarget) and (not self.sbNextKA or CurTime() >= self.sbNextKA) then
            self.sbNextKA = CurTime() + 30
            net.Start("SB_Session_Keepalive"); net.WriteEntity(self.sbKATarget); net.SendToServer()
        end
    end

    local baseRemove = frame.OnRemove
    frame.OnRemove = function(self)
        hook.Remove("StartChat", hk); hook.Remove("FinishChat", hk)
        if baseRemove then baseRemove(self) end
    end
    WW2_SB.RegisterClosable(frame, 2)
end

-- Document à lire (détail d'un rapport, d'un ordre) : même liberté de marcher, sans le stylo. Reste ouvert quand on
-- ferme le livret.
function WW2_SB.MakeFloating(frame, prio)
    if not IsValid(frame) then return end
    local hk = "SB_FloatChat_" .. tostring(frame)
    ModeSouris(frame, hk, false)
    frame.sbAide = function()
        return frame.sbMouse and "F3 : marcher · clic droit : fermer" or "mode marche · F3 : souris · clic droit : fermer"
    end
    local baseRemove = frame.OnRemove
    frame.OnRemove = function(self)
        hook.Remove("StartChat", hk); hook.Remove("FinishChat", hk)
        if baseRemove then baseRemove(self) end
    end
    WW2_SB.RegisterClosable(frame, prio or 2)
end

------------------------------------------------------------------------
-- SUR LE PAPIER
------------------------------------------------------------------------

--[[ Champ écrit sur le papier : un LimuleUIEntry de la lib, dessiné à l'encre (creux crème, ligne à remplir qui
     prend la couleur de l'encre au focus, lignes de cahier sur plusieurs lignes). Le texte d'attente passe par
     e:SetPlaceholderText (traduit ici), la valeur par e:SetText / e:GetValue ; e.OnChange, e.OnEnter et e.OnBlur
     sont ceux de la lib. Clic droit dans un champ : pas de menu du jeu (il ferme la fenêtre, comme partout). ]]
function K.Champ(UI, parent, multi, police, accent)
    local F = WW2_SB.F
    local e = vgui.Create("LimuleUIEntry", parent)
    if multi then e:SetMultiline(true) end
    e.entry:SetFont(police or F.Body)
    e.entry:DockMargin(6, multi and 4 or 0, 6, multi and 4 or 0)
    e.entry.LBDH_LangueBrut = true   -- texte du joueur : jamais traduit

    e.Paint = function(s, w, h)
        surface.SetDrawColor(UI.Alpha(P.creux, 70))
        surface.DrawRect(0, 0, w, h)
        if multi then
            surface.SetDrawColor(UI.Alpha(P.trait, 38))
            for ly = 26, h - 6, 22 do surface.DrawRect(6, ly, w - 12, 1) end
        end
        if s.error then
            surface.SetDrawColor(UI.Colors.Bad)
        elseif s.entry:HasFocus() then
            surface.SetDrawColor(UI.Alpha(accent or P.sepia, 210))
        else
            surface.SetDrawColor(UI.Alpha(P.trait, 140))
        end
        surface.DrawRect(0, h - 1, w, 1)
    end
    e.PaintText = function(s, ent)
        local selection = UI.Alpha(accent or P.sepia, 70)
        if ent:GetValue() == "" and s.placeholder and not ent:HasFocus() then
            ent:SetText(s.placeholder)
            ent:DrawTextEntryText(P.encrePale, selection, P.encrePale)
            ent:SetText("")
            return
        end
        ent:DrawTextEntryText(P.encreBleue, selection, P.encreBleue)
    end

    e.SetText = function(s, t) s:SetValue(t) end
    e.SetPlaceholderText = function(s, t) s:SetPlaceholder(K.Tr(t)) end
    local base = e.entry.OnMousePressed
    e.entry.OnMousePressed = function(s, code)
        if code == MOUSE_RIGHT then return end
        if base then base(s, code) end
    end
    return e
end

--[[ Bouton posé sur le papier : le LimuleUIButton de la lib, teinté à l'encre de son rôle (genre : "send" vert,
     "danger" rouge, "admin" ardoise, "camp" accent du camp, sinon sépia). Les couleurs sont refaites à chaque
     dessin (SetColors garderait celles de l'ouverture). ]]
function K.BoutonPapier(UI, parent, label, genre, side)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetLabel(label or "")
    local peindre = vgui.GetControlTable("LimuleUIButton").Paint
    b.colors = {}
    b.genre = genre
    b.Paint = function(s, w, h)
        local col = K.EncreDe(s.genre, side)
        local c = s.colors
        -- s.pale : bouton discret (onglet qui n'est pas ouvert)
        c[1], c[2] = UI.Mix(P.papier, col, s.pale and 0.03 or 0.12), UI.Mix(P.papier, col, 0.24)
        c[3], c[4] = col, col
        return peindre(s, w, h)
    end
    return b
end

-- Bouton d'une action qui détruit, hors du papier : le LimuleUIButton teinté par le rouge du thème.
function K.BoutonRouge(UI, b)
    local peindre = vgui.GetControlTable("LimuleUIButton").Paint
    b.colors = {}
    b.Paint = function(s, w, h)
        local Co = UI.Colors
        local c = s.colors
        c[1], c[2] = UI.Mix(Co.Surface3, Co.Bad, 0.22), UI.Mix(Co.Surface3, Co.Bad, 0.40)
        c[3] = UI.Mix(Co.Text, Co.Bad, 0.30)
        c[4] = Co.Text
        return peindre(s, w, h)
    end
    return b
end

-- Petit bouton icône sur le papier (retirer, annuler, tourner la page) : LimuleUIIconButton à l'encre, sans fond.
function K.Croix(UI, parent, icone, bulle, repos, survol, taille)
    local b = vgui.Create("LimuleUIIconButton", parent)
    b:SetIcon(icone or "x", taille or 14)
    b:SetSize(24, 24)
    b:SetColors(repos or P.encrePale, survol or P.rouge)
    b.noBg = true
    if bulle then b:SetTip(K.Tr(bulle)) end
    return b
end

-- Texte imprimé sur le papier, coupé à la largeur (remplace les DLabel). Traduit en entier avant d'être coupé.
function K.Texte(UI, parent, texte, police, col, haut, bas)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:DockMargin(0, haut or 0, 0, bas or 0)
    p:SetTall(UI.LineH(police) + 6)
    p.texte = texte
    p.PerformLayout = function(s, w)
        s.lignes = UI.Wrap(K.Tr(s.texte or ""), police, math.max(w - 4, 40))
        local h = #s.lignes * (UI.LineH(police) + 2) + 4
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    p.Paint = function(s)
        local pas = UI.LineH(police) + 2
        for i, ligne in ipairs(s.lignes or {}) do
            draw.SimpleText(ligne, police, 2, 2 + (i - 1) * pas, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end
    return p
end

-- Liste qui défile : le LimuleUIScroll de la lib (défilement doux, barre fine).
function K.Defile(parent)
    return vgui.Create("LimuleUIScroll", parent)
end

-- Fond d'une ligne de liste sur le papier : creux léger, plus marqué au survol, barre de couleur à gauche.
function K.Ligne(UI, w, h, survol, barre, cadre)
    surface.SetDrawColor(0, 0, 0, survol and 28 or 13)
    surface.DrawRect(0, 0, w, h)
    if cadre then
        surface.SetDrawColor(UI.Alpha(cadre, survol and 200 or 90))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    if barre then
        surface.SetDrawColor(barre)
        surface.DrawRect(0, 0, 3, h)
    end
end

------------------------------------------------------------------------
-- HORS DU PAPIER : outils de gestion (cartes du thème)
------------------------------------------------------------------------

-- Carte du thème (bord fin, fond Surface2 ; survol : Surface3).
function K.Carte(UI, w, h, survol)
    local Co, S = UI.Colors, UI.S
    UI.RoundRect(0, 0, w, h, S(8), survol and Co.Line2 or Co.Line)
    UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, survol and Co.Surface3 or Co.Surface2)
end

-- L'échelle de l'interface change : le livret se refait à la bonne taille ; les autres fenêtres gardent la leur
-- jusqu'à leur prochaine ouverture (les refermer ferait perdre une saisie en cours).
hook.Add("Limule.UI.ScaleChanged", "WW2_SB.Fenetres", function()
    timer.Create("WW2_SB.Fenetres.Refaire", 0, 1, function()
        if WW2_SB.RefaireLivret then WW2_SB.RefaireLivret() end
    end)
end)

