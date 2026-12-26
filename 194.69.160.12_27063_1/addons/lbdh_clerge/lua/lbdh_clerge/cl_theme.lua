-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_theme.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · outils communs des interfaces (LimuleLib v3)
    ---------------------------------------------------------------------------
    Refait le 10/11 : toutes les fenêtres du clergé (bible, cloche, missel,
    registre, tombe) sont faites avec les composants de LimuleLib v3
    (LimuleUIButton, LimuleUIIconButton, LimuleUIEntry, LimuleUIScroll,
    LimuleUIToggle), dessinées par UI.RoundRect, UI.DrawIcon, UI.Text /
    UI.TextMid / UI.Wrap, couleurs lues dans UI.Colors au dessin, tailles en
    UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24).
    Avant : DFrame, DButton peints à la main, DTextEntry, DLabel, DIconLayout,
    Derma_Query, palette et sons repris de l'ancienne lib (v2), polices Segoe
    et Bahnschrift, titres en capitales.

    Ce fichier porte ce que les fenêtres partagent :
      - K.v3()          : la lib et ses composants sont là (sinon nil : la
                          fenêtre ne s'ouvre pas, le joueur le lit dans le chat) ;
      - K.Fenetre()     : voile, boîte centrée (ou panneau de côté), en-tête
                          (icône dans un rond, titre, aide), croix, sons
                          d'ouverture et de fermeture, Échap par OnPauseMenuShow
                          (posé à l'ouverture, retiré à la dernière fermeture) ;
      - K.LigneChoix()  : ligne cliquable à deux textes (sonnerie, messe, lecture) ;
      - K.Texte()       : paragraphe coupé à la largeur ;
      - K.Dire()        : notification de la lib, sinon le chat.

    Ce qui reste d'époque. La page de la bible (parchemin, texte à empattements,
    rubriques rouges) et la pierre d'une tombe (aperçu et gravure 3D2D) sont le
    contenu, pas l'habillage : leurs couleurs sont dans K.Papier et K.Pierre,
    leur écriture est en Georgia (K.Polices, seules polices créées par l'addon).
    Les boutons et les listes posés sur la page sont ceux de la lib, teintés
    papier et encre.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
L.UI = L.UI or {}
local K = L.UI

--[[---------------------------------------------------------------------------
    LA LIB
-----------------------------------------------------------------------------]]

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUIToggle" }

-- Limule.UI complète, composants compris. Appelée à chaque image par les
-- affichages en jeu : une fois la lib trouvée, la réponse est gardée (la lib ne
-- se décharge pas). L'or de lbdh_limule3 arrive après le chargement : les
-- couleurs sont lues dans UI.Colors au moment de dessiner, jamais copiées ici.
local uiTrouvee
function K.v3()
    if uiTrouvee then return uiTrouvee end
    local Lm = Limule
    if not Lm or not Lm.Booted or Lm.BootError then return nil end
    local UI = Lm.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.Scale and UI.S and UI.Font
        and UI.RoundRect and UI.DrawIcon and UI.Text and UI.TextMid and UI.TextMidFit and UI.DrawFit and UI.TextW and UI.Wrap
        and UI.LineH and UI.Mix and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    uiTrouvee = UI
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont
     dessinés. Ceux qui sont coupés en lignes avant d'être dessinés
     (paragraphes, fenêtre d'UI.Confirm, notifications) et les textes d'attente
     des champs (dessinés par le moteur) lui échappent : ils sont traduits ici. ]]
function K.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

-- Nom de la paroisse en tête de ligne (« L'église de Cavigny »), traduit avant de prendre sa majuscule.
function K.Paroisse(nom)
    return L.Majuscule(K.Tr(nom or L.Paroisse()))
end

local COL_TAG, COL_TEXTE = Color(210, 160, 50), Color(230, 230, 230)

-- Message au joueur : la notification de la lib, sinon une ligne dans le chat.
-- genre : "INFO" (défaut), "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY).
function K.Dire(texte, genre, duree)
    local Lm = Limule
    if Lm and Lm.Booted and not Lm.BootError and Lm.Notify and Lm.Notify.Show and Lm.NOTIFY then
        Lm.Notify.Show(K.Tr(texte), Lm.NOTIFY[genre] or Lm.NOTIFY.INFO, duree)
        return true
    end
    chat.AddText(COL_TAG, "[Clergé] ", COL_TEXTE, texte)
    return false
end

-- Sans la lib v3 : la fenêtre ne s'ouvre pas, le joueur sait pourquoi.
function K.SansLib()
    chat.AddText(COL_TAG, "[Clergé] ", COL_TEXTE, "Cette fenêtre demande LimuleLib v3.")
end

--[[---------------------------------------------------------------------------
    CE QUI RESTE D'ÉPOQUE : parchemin, pierre, écriture à empattements
-----------------------------------------------------------------------------]]

-- Page de la bible.
K.Papier = {
    fond       = Color(238, 228, 204),
    clair      = Color(252, 246, 232),      -- grille des chapitres, posée sur la page
    bord       = Color(196, 174, 128),
    bouton     = Color(230, 218, 190),
    encre      = Color(52, 38, 24),
    encreDouce = Color(98, 78, 56),
    rubrique   = Color(150, 36, 28),        -- rouge liturgique (numéros, rubriques)
    selection  = Color(214, 170, 70, 90),
    survol     = Color(120, 90, 40, 22),
}

-- Pierre d'une tombe (aperçu de la gravure, pastilles des teintes de lettres).
K.Pierre = {
    fond     = Color(120, 118, 112),
    bord     = Color(90, 88, 84),
    pastille = Color(112, 110, 104),
}

K.Polices = K.Polices or {}

local SERIF = "Georgia"

-- { taille à 1080p, graisse, italique }
local EPOQUE = {
    BibleTitre = { 32, 700, false },
    BibleSous  = { 18, 400, true },
    Verset     = { 22, 400, false },
    NumVerset  = { 14, 700, false },
    LatinTexte = { 21, 400, true },
}

--[[ GMod ne sait pas recréer une police sous le même nom : comme celles de la
     lib, le nom porte la taille réelle (« LBDH_Clerge_Verset@22 »), un
     changement d'échelle donne donc de nouveaux noms. K.Polices.X rend le nom
     du moment ; il se lit au moment de dessiner. ]]
local creees = {}
function K.PolicesEpoque()
    local Lm = Limule
    local echelle = (Lm and Lm.UI and Lm.UI.Scale) or math.max(ScrH() / 1080, 0.8)
    for cle, p in pairs(EPOQUE) do
        local taille = math.max(8, math.Round(p[1] * echelle))
        local nom = "LBDH_Clerge_" .. cle .. "@" .. taille
        if not creees[nom] then
            creees[nom] = true
            surface.CreateFont(nom, {
                font = SERIF, size = taille, weight = p[2], italic = p[3], antialias = true, extended = true,
            })
        end
        K.Polices[cle] = nom
    end
end

-- Gravure des tombes (3D2D) : taille fixe, l'échelle se règle dans cam.Start3D2D.
local function policesGravure()
    local function police(cle, taille, italique)
        local nom = "LBDH_Clerge_" .. cle
        surface.CreateFont(nom, {
            font = SERIF, size = taille, weight = 700, italic = italique, antialias = true, extended = true,
        })
        K.Polices[cle] = nom
    end
    police("GraveNom", 76, false)
    police("GraveTexte", 56, false)
    police("GraveEpitaphe", 50, true)
end

policesGravure()
K.PolicesEpoque()
hook.Add("OnScreenSizeChanged", "LBDH_Clerge_Polices", K.PolicesEpoque)
hook.Add("Limule.UI.ScaleChanged", "LBDH_Clerge_Polices", K.PolicesEpoque)

--[[---------------------------------------------------------------------------
    RETOUR À LA LIGNE DU TEXTE D'ÉPOQUE (versets, gravure)
    ---------------------------------------------------------------------------
    Coupe aux espaces ASCII : l'espace insécable (avant « ; : ! ? ») n'en est
    pas une pour les motifs Lua, le signe reste donc collé à son mot, comme en
    typographie française. Un mot plus long que la ligne est coupé net (un nom
    sans espace sur une tombe étroite). Marche sans la lib : la gravure des
    tombes s'en sert. Les textes des fenêtres, eux, passent par UI.Wrap.
-----------------------------------------------------------------------------]]

local function couperMot(mot, largeur)
    local morceaux, courant = {}, ""
    for car in string.gmatch(mot, "[%z\1-\127\194-\244][\128-\191]*") do
        if courant ~= "" and surface.GetTextSize(courant .. car) > largeur then
            morceaux[#morceaux + 1] = courant
            courant = car
        else
            courant = courant .. car
        end
    end
    if courant ~= "" then morceaux[#morceaux + 1] = courant end
    return morceaux
end

function K.Couper(texte, police, largeur)
    texte = K.Tr(texte) -- version anglaise
    surface.SetFont(police)
    local lignes = {}

    for paragraphe in string.gmatch((texte or "") .. "\n", "(.-)\n") do
        local ligne = ""
        for mot in string.gmatch(paragraphe, "%S+") do
            local essai = ligne == "" and mot or (ligne .. " " .. mot)
            if surface.GetTextSize(essai) <= largeur then
                ligne = essai
            else
                if ligne ~= "" then lignes[#lignes + 1] = ligne end
                if surface.GetTextSize(mot) > largeur then
                    local morceaux = couperMot(mot, largeur)
                    for i = 1, #morceaux - 1 do lignes[#lignes + 1] = morceaux[i] end
                    ligne = morceaux[#morceaux] or ""
                else
                    ligne = mot
                end
            end
        end
        lignes[#lignes + 1] = ligne
    end

    return lignes
end

--[[---------------------------------------------------------------------------
    FENÊTRE
-----------------------------------------------------------------------------]]

K.Ouvertes = K.Ouvertes or {}

-- Fenêtres du clergé ouvertes, la dernière au-dessus.
local pile = {}

local function sortir(fr)
    for i = #pile, 1, -1 do
        if pile[i] == fr or not IsValid(pile[i]) then table.remove(pile, i) end
    end
    if #pile == 0 then hook.Remove("OnPauseMenuShow", "LBDH_Clerge_Fenetres") end
end

--[[ Échap : le menu du jeu ne s'ouvre pas, la fenêtre du dessus se ferme. Une
     fenêtre de la lib ouverte par-dessus (UI.Confirm) se ferme d'abord par son
     propre hook. Pendant le fondu de fermeture, Échap reste retenu. ]]
local function echap()
    sortir(nil)
    local fr = pile[#pile]
    if not fr then return end
    local UI = Limule and Limule.UI
    if UI and IsValid(UI.Dialog) then return end
    fr.Fermer()
    return false
end

-- Valeur fixe ou calculée à chaque image (aide qui compte un délai).
local function valeur(v)
    if isfunction(v) then return v() end
    return v
end

--[[ Ouvre une fenêtre du clergé : EditablePanel plein écran (voile + boîte
     centrée).
     o = {
         cle     = "Registre",        -- une seule fenêtre par clé (K.Ouvertes[cle])
         w, h    = 820, 720,          -- taille de la boîte, pensée pour 1920x1080
         icone, titre,                -- en-tête : icône Phosphor dans un rond, titre
         aide, droite,                -- ligne d'aide, texte à droite (texte ou fonction ; facultatifs)
         peindre   = function(fr, Co) -- dessin propre à la fenêtre, après le cadre et l'en-tête
         penser    = function(fr)     -- à chaque image (fermeture si l'objet s'éloigne…)
         surFermer = function()       -- à la fermeture par le joueur (pas au remplacement)
         refaire   = function()       -- rouvre la fenêtre dans son état (changement d'échelle)
         cote      = true,            -- panneau de côté : pas de voile, le jeu reste visible et le
                                      -- clavier reste au jeu ; il se déplace par son en-tête
     }
     La fenêtre rendue porte bx, by, W, H (la boîte), pad (marge), hautY (sous
     l'en-tête) et Fermer(sansSon). ]]
function K.Fenetre(UI, o)
    local S = UI.S
    K.PolicesEpoque()

    local ancienne = K.Ouvertes[o.cle]
    -- rouverte pendant qu'elle est ouverte (le serveur renvoie son état) : ni fondu ni son
    local remplace = IsValid(ancienne) and not ancienne.ferme
    local place
    if IsValid(ancienne) then
        -- un panneau de côté que le joueur a déplacé garde sa place
        if o.cote and remplace and ancienne.deplace then place = { ancienne:GetPos() } end
        ancienne:Remove()
        sortir(ancienne) -- sortie de la pile tout de suite (son OnRemove ne vient qu'à l'image suivante)
    end

    local pad = S(20)
    local W = math.min(S(o.w), ScrW() - S(40))
    local H = math.min(S(o.h), ScrH() - S(40))
    local r = S(18)

    local fr = vgui.Create("EditablePanel")
    K.Ouvertes[o.cle] = fr
    local bx, by
    if o.cote then
        fr:SetSize(W, H)
        if place then
            fr:SetPos(math.Clamp(place[1], 0, ScrW() - W), math.Clamp(place[2], 0, ScrH() - H))
            fr.deplace = true
        else
            fr:SetPos(ScrW() - W - S(30), math.floor((ScrH() - H) / 2))
        end
        bx, by = 0, 0
    else
        fr:SetPos(0, 0)
        fr:SetSize(ScrW(), ScrH())
        bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    end
    fr:MakePopup()
    if o.cote then fr:SetKeyboardInputEnabled(false) end
    if not remplace then
        fr:SetAlpha(0)
        fr:AlphaTo(255, 0.16, 0)
    end
    fr.bx, fr.by, fr.W, fr.H, fr.pad = bx, by, W, H, pad
    fr.hautY = by + S(80)
    fr.Refaire = o.refaire

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    local croixX = bx + W - pad - croix:GetWide()
    croix:SetPos(croixX, by + pad + S(4))

    function fr.Fermer(sansSon)
        if not IsValid(fr) or fr.ferme then return end
        fr.ferme = true
        if sansSon ~= true then UI.Sound("close") end
        fr:SetMouseInputEnabled(false)
        fr:SetKeyboardInputEnabled(false)
        fr:AlphaTo(0, 0.12, 0, function() if IsValid(fr) then fr:Remove() end end)
        if o.surFermer then o.surFermer() end
    end
    croix.DoClick = function() fr.Fermer() end

    local tx = bx + pad + r * 2 + S(12)
    fr.Paint = function(s, w, h)
        local Co = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH
        if not o.cote then
            surface.SetDrawColor(UI.Alpha(Co.Veil, 110))
            surface.DrawRect(0, 0, w, h)
        end

        UI.RoundRect(bx, by, W, H, S(12), Co.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, Co.Surface1)

        -- en-tête : icône dans un rond, titre, aide ; texte de droite avant la croix
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(Co.Surface1, Co.Accent, 0.16))
        UI.DrawIcon(o.icone, bx + pad + r, by + pad + r, 18, Co.Accent)
        local fin = croixX - S(12)
        local droite = valeur(o.droite)
        if droite and droite ~= "" then
            local dw = UI.TextMid(droite, UI.Font(13, 500), fin, by + pad + r, Co.Text3, TEXT_ALIGN_RIGHT)
            fin = fin - dw - S(16)
        end
        local aide = valeur(o.aide)
        if aide and aide ~= "" then
            UI.TextMidFit(s, o.titre, UI.Font(20, 700), tx, by + pad + S(8), fin - tx, Co.Text)
            UI.TextMidFit(s, aide, UI.Font(13, 500), tx, by + pad + S(29), fin - tx, Co.Text2)
        else
            UI.TextMidFit(s, o.titre, UI.Font(20, 700), tx, by + pad + r, fin - tx, Co.Text)
        end

        if o.peindre then o.peindre(s, Co) end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix, ses boutons ou Échap

    -- Panneau de côté : il se déplace en le tirant par son en-tête (comme l'ancien cadre).
    local prise
    if o.cote then
        fr.OnMousePressed = function(s, code)
            if code ~= MOUSE_LEFT then return end
            local _, my = s:CursorPos()
            if my > S(76) then return end
            local px, py = s:GetPos()
            prise = { gui.MouseX() - px, gui.MouseY() - py }
            s:MouseCapture(true)
        end
        fr.OnMouseReleased = function(s)
            if not prise then return end
            prise = nil
            s:MouseCapture(false)
        end
    end

    fr.Think = function(s)
        if prise then
            if not input.IsMouseDown(MOUSE_LEFT) then
                s:OnMouseReleased()
            else
                s:SetPos(math.Clamp(gui.MouseX() - prise[1], 0, ScrW() - W), math.Clamp(gui.MouseY() - prise[2], 0, ScrH() - H))
                s.deplace = true
            end
        end
        if o.penser and not s.ferme then o.penser(s) end
    end

    fr.OnRemove = function()
        if K.Ouvertes[o.cle] == fr then K.Ouvertes[o.cle] = nil end
        sortir(fr)
    end

    pile[#pile + 1] = fr
    hook.Add("OnPauseMenuShow", "LBDH_Clerge_Fenetres", echap)

    if not remplace then UI.Sound("open") end
    return fr
end

-- L'échelle de l'interface change : chaque fenêtre ouverte se refait à la bonne taille.
hook.Add("Limule.UI.ScaleChanged", "LBDH_Clerge_Fenetres", function()
    if #pile == 0 then return end
    timer.Create("LBDH_Clerge_Fenetres_Refaire", 0, 1, function()
        local ouvertes = {}
        for i, fr in ipairs(pile) do ouvertes[i] = fr end
        for _, fr in ipairs(ouvertes) do
            if IsValid(fr) and not fr.ferme then
                if fr.Refaire then fr.Refaire() else fr.Fermer(true) end
            end
        end
    end)
end)

--[[---------------------------------------------------------------------------
    BRIQUES
-----------------------------------------------------------------------------]]

-- Carte du thème (bord fin, fond Surface2).
function K.Carte(UI, x, y, w, h)
    local Co, S = UI.Colors, UI.S
    UI.RoundRect(x, y, w, h, S(10), Co.Line)
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, Co.Surface2)
end

--[[ Bouton de la lib, avec sa largeur imposée (SetLabel et SetIcon le remettent
     à la largeur de son libellé). ]]
function K.Bouton(UI, parent, libelle, variante, icone, largeur, hauteur)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetVariant(variante or "secondary")
    if icone then b:SetIcon(icone) end
    b:SetLabel(libelle)
    if hauteur then b:SetTall(hauteur) end
    if largeur then b:SetWide(largeur) end
    return b
end

-- Change le libellé d'un bouton sans changer sa largeur.
function K.Libelle(b, libelle)
    if b:GetLabel() == libelle then return end
    local w = b:GetWide()
    b:SetLabel(libelle)
    b:SetWide(w)
end

--[[ Champ de la lib pour un texte du joueur : texte d'attente traduit ici (le
     moteur le dessine lui-même), saisie jamais traduite, longueur bornée en
     octets (comme le serveur) sans couper un caractère accentué en deux. ]]
function K.Champ(UI, parent, attente, maxOctets)
    local e = vgui.Create("LimuleUIEntry", parent)
    e:SetTall(UI.S(38))
    if attente then e:SetPlaceholder(K.Tr(attente)) end
    e.entry.LBDH_LangueBrut = true
    if maxOctets then
        e.entry.AllowInput = function(ent) return #ent:GetValue() >= maxOctets end
    end
    return e
end

--[[ Range des boutons en lignes dans la largeur donnée (pastilles : types
     d'acte, épitaphes proposées). Renvoie la hauteur occupée. ]]
function K.Flot(UI, boutons, x0, y0, largeur, hauteur)
    local S = UI.S
    local x, y = x0, y0
    for _, b in ipairs(boutons) do
        if x > x0 and x + b:GetWide() > x0 + largeur then
            x, y = x0, y + hauteur + S(6)
        end
        b:SetPos(x, y)
        x = x + b:GetWide() + S(6)
    end
    return y + hauteur - y0
end

--[[ Bouton d'une action qui détruit ou interrompt : le LimuleUIButton de la
     lib, teinté par le rouge du thème. Les couleurs sont relues à chaque dessin
     (SetColors, lui, garderait celles de l'ouverture). ]]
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

-- Bouton de la lib posé sur la page de la bible : papier et encre (couleurs du contenu, fixes).
function K.BoutonPapier(b, actif)
    local P = K.Papier
    if actif then
        b:SetColors(P.rubrique, P.rubrique, color_white)
    else
        b:SetColors(P.bouton, P.bord, P.encre)
    end
    return b
end

--[[ Paragraphe coupé à la largeur (traduit avant d'être coupé), rangé en haut
     de son parent. couleur : nom dans UI.Colors ("Text2"…) ou fonction(Co) qui
     rend la couleur ; lue à chaque dessin. ]]
function K.Texte(UI, parent, texte, taille, graisse, couleur, largeur)
    local S = UI.S
    local police = UI.Font(taille, graisse)
    local lignes = UI.Wrap(K.Tr(texte), police, largeur)
    local pas = UI.LineH(police) + S(2)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(#lignes * pas)
    p:SetMouseInputEnabled(false)
    p.Paint = function()
        local Co = UI.Colors
        local col = isfunction(couleur) and couleur(Co) or Co[couleur or "Text2"]
        for i, ligne in ipairs(lignes) do
            UI.Text(ligne, police, 0, (i - 1) * pas, col)
        end
    end
    return p
end

-- Titre de section (« Commencer la messe », « La pierre ») : texte fixe ou fonction.
function K.Section(UI, parent, texte)
    local S = UI.S
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(26))
    p:SetMouseInputEnabled(false)
    p.Paint = function(_, _, h)
        UI.TextMid(valeur(texte), UI.Font(13, 700), 0, h / 2, UI.Colors.Text3)
    end
    return p
end

--[[ Ligne cliquable à deux textes (une sonnerie, un formulaire de messe, une
     lecture), rangée en haut de son parent.
     o = { titre, detail, icone, rouge (alerte), haut (hauteur à 1080p), clic = function() } ]]
function K.LigneChoix(UI, parent, o)
    local S = UI.S
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(8))
    b:SetTall(S(o.haut or 60))
    b.Paint = function(s, w, h)
        local Co = UI.Colors
        local actif = s:IsEnabled()
        local hov = UI.Anim(s, "h", (actif and s:IsHovered()) and 1 or 0, 20)
        local teinte = o.rouge and Co.Bad or Co.Accent
        UI.RoundRect(0, 0, w, h, S(10), hov > 0 and UI.Mix(Co.Line, teinte, 0.6 * hov) or Co.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, hov > 0 and UI.Mix(Co.Surface2, Co.Surface3, hov) or Co.Surface2)

        local x = S(14)
        if o.icone then
            UI.DrawIcon(o.icone, x + S(9), h / 2, 18, o.rouge and Co.Bad or (hov > 0.5 and Co.Accent or Co.Text3))
            x = x + S(30)
        end
        local reste = w - x - S(34)
        local col = not actif and Co.Text3 or (o.rouge and UI.Mix(Co.Text, Co.Bad, 0.5) or Co.Text)
        if o.detail and o.detail ~= "" then
            UI.TextMidFit(s, o.titre, UI.Font(14, 700), x, math.floor(h / 2) - S(10), reste, col)
            UI.TextMidFit(s, o.detail, UI.Font(13, 500), x, math.floor(h / 2) + S(11), reste, Co.Text3)
        else
            UI.TextMidFit(s, o.titre, UI.Font(14, 700), x, h / 2, reste, col)
        end
        if actif then UI.DrawIcon("caret-right", w - S(18), h / 2, 14, hov > 0.5 and teinte or Co.Text3) end
        return true
    end
    b.DoClick = function()
        UI.Sound("click")
        o.clic()
    end
    return b
end

--[[---------------------------------------------------------------------------
    INDICES À L'ÉCRAN (armes et objets du clergé)
    ---------------------------------------------------------------------------
    Dessinés par les primitives de la lib dans le hook d'origine (HUDPaint,
    SWEP:DrawHUD : ils suivent cl_drawhud). Sans la lib v3 : une ligne de texte
    du jeu, pour que l'action reste lisible.
-----------------------------------------------------------------------------]]

-- Sous le réticule : touche + action.
function K.Indice(texte, touche)
    touche = touche or "E"
    local cx = ScrW() / 2
    local UI = K.v3()
    if not UI then
        draw.SimpleTextOutlined("[" .. touche .. "] " .. texte, "Trebuchet24", cx, ScrH() / 2 + 70, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        return
    end

    local S, Co = UI.S, UI.Colors
    local police, policeTouche = UI.Font(14, 600), UI.Font(13, 700)
    local tw = UI.TextW(texte, police)
    local kw = math.max(UI.TextW(touche, policeTouche) + S(14), S(24))
    local h = S(36)
    local w = S(7) + kw + S(10) + tw + S(14)
    local x, y = math.floor(cx - w / 2), math.floor(ScrH() / 2 + S(64))

    UI.RoundRect(x, y, w, h, S(10), UI.Alpha(Co.Surface1, 225))
    UI.RoundRect(x + S(7), y + S(7), kw, h - S(14), S(6), Co.Accent)
    UI.TextMid(touche, policeTouche, x + S(7) + kw / 2, y + h / 2, Co.OnAccent or Co.Surface1, TEXT_ALIGN_CENTER)
    UI.TextMid(texte, police, x + S(7) + kw + S(10), y + h / 2, Co.Text)
end

-- Bas de l'écran, bible fermée : référence et rappel des touches.
function K.EtiquetteBible(reference)
    local aide = "Clic gauche / droit : tourner la page   ·   R : ouvrir le livre"
    local cx = ScrW() / 2
    local UI = K.v3()
    if not UI then
        draw.SimpleTextOutlined(reference, "Trebuchet24", cx, ScrH() - 150, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        draw.SimpleTextOutlined(aide, "Trebuchet18", cx, ScrH() - 122, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        return
    end

    local S, Co = UI.S, UI.Colors
    local policeRef, policeAide = UI.Font(14, 700), UI.Font(13, 500)
    local wRef = S(24) + UI.TextW(reference, policeRef)
    local w = math.max(wRef, UI.TextW(aide, policeAide)) + S(40)
    local h = S(62)
    local x, y = math.floor(cx - w / 2), ScrH() - S(150)

    UI.RoundRect(x, y, w, h, S(10), UI.Alpha(Co.Surface1, 225))
    local rx = math.floor(cx - wRef / 2)
    UI.DrawIcon("book-open-text", rx + S(8), y + S(21), 16, Co.Accent)
    UI.TextMid(reference, policeRef, rx + S(24), y + S(21), Co.Text)
    UI.TextMid(aide, policeAide, cx, y + S(43), Co.Text2, TEXT_ALIGN_CENTER)
end

