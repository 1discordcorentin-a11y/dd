-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_commun.lua
--[[ LBDH Boutique — outils communs aux écrans (client), sur LimuleLib v3 seulement (10/11).

     Tout ce que la page, les deux fenêtres et l'étiquette du PNJ partagent :
       - V.UIv3() : Limule.UI si la lib et ses composants sont là, sinon nil (l'appelant se replie) ;
       - V.T(), V.Notifier() : traduction (lbdh_langue) et notification de la lib (Limule.Notify.Show), ou le chat ;
       - V.Prix(), V.Pastille(), V.Image(), V.Cadrage(), V.FonduV(), V.FonduH() : dessin ;
       - V.Popup(), V.Fenetre() : panneau plein écran qui se ferme par sa croix ou par Échap, et fenêtre centrée
         sur un voile (cadre en UI.RoundRect, icône dans un rond, titre, aide).
     Couleurs lues dans UI.Colors au dessin, tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24).
     Aucun appel à LimuleLib v2. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}
LBDH_BOUTIQUE.Vue = LBDH_BOUTIQUE.Vue or {}

local V = LBDH_BOUTIQUE.Vue

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUIText", "LimuleUIGrid" }
function V.UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap and UI.LineH and UI.Mix and UI.Alpha
        and UI.Anim and UI.LerpColor and UI.PC and UI.Sound and UI.MaskBegin and UI.MaskEnd and UI.Bubble
        and UI.VisibleHeight and UI.PageBody) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Ceux qui sont coupés en
     lignes ou assemblés avant le dessin (descriptions, notifications, libellés à compteur) sont traduits ici. ]]
function V.T(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--- Retour d'action au joueur : notification de LimuleLib v3, sinon le chat.
--- `genre` : "INFO", "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY).
function V.Notifier(texte, genre, duree)
    local L = Limule
    if L and L.Booted and not L.BootError and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
        L.Notify.Show(texte, L.NOTIFY[genre] or L.NOTIFY.INFO, duree)
        return
    end
    chat.AddText(Color(210, 160, 50), "[Boutique] ", color_white, texte)
end

local SYMBOLES = { EUR = "€", USD = "$", GBP = "£" }
function V.Prix(prix, monnaie)
    local valeur = string.format("%.2f", prix or 0)
    local symbole = SYMBOLES[monnaie]
    if not symbole then return valeur .. " " .. (monnaie or "") end
    if monnaie == "EUR" then return valeur .. " " .. symbole end
    return symbole .. valeur
end

--[[ Pastille : un texte sur un fond arrondi. x est son bord gauche, ou son bord droit si `droite`. `grand` : celle
     du prix de la vitrine et de la fenêtre des avantages. Renvoie sa largeur et sa hauteur. ]]
function V.Pastille(UI, texte, x, y, fond, encre, droite, grand)
    local S = UI.S
    local police = UI.Font(grand and 14 or 13, 700)
    local w, h = UI.TextW(texte, police) + S(grand and 24 or 16), S(grand and 34 or 24)
    local x0 = droite and (x - w) or x
    UI.RoundRect(x0, y, w, h, math.floor(h / 2), fond)
    UI.TextMid(texte, police, x0 + w / 2, y + h / 2, encre, TEXT_ALIGN_CENTER)
    return w, h
end

-- Visuel d'un pack, affiché en entier et centré dans la zone (les emblèmes sont carrés).
function V.Image(mat, x, y, w, h, alpha)
    if not mat then return end
    local mw, mh = mat:Width(), mat:Height()
    local iw, ih = w, h
    if mw > 0 and mh > 0 then
        local echelle = math.min(w / mw, h / mh)
        iw, ih = math.floor(mw * echelle), math.floor(mh * echelle)
    end
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x + math.floor((w - iw) / 2), y + math.floor((h - ih) / 2), iw, ih)
    draw.NoTexture()
end

-- Cadrage « couvrant » d'une photo : proportions gardées, débord rogné ; focusY (0 haut, 0.5 centre, 1 bas).
function V.Cadrage(mat, w, h, focusY)
    local mw, mh = mat:Width(), mat:Height()
    if mw <= 0 or mh <= 0 or w <= 0 or h <= 0 then return 0, 0, 1, 1 end
    local src, dst = mw / mh, w / h
    if src > dst then
        local marge = (1 - dst / src) / 2
        return marge, 0, 1 - marge, 1
    elseif src < dst then
        local garde = src / dst
        local haut = math.Clamp((focusY or 0.5) - garde / 2, 0, 1 - garde)
        return 0, haut, 1, haut + garde
    end
    return 0, 0, 1, 1
end

--[[ Voiles en fondu, pour qu'un texte reste lisible sur une photo. Des tranches entières qui ne se recouvrent
     pas : deux tranches superposées donneraient une rayure plus sombre. ]]
local function Tranches(debut, longueur, maxi, deA, versA, col, dessiner)
    local d0 = math.floor(debut)
    local total = math.floor(debut + longueur) - d0
    if total <= 1 then return end
    local pas = math.Clamp(total, 8, maxi)
    for i = 0, pas - 1 do
        local a = d0 + math.floor(total * i / pas)
        local b = d0 + math.floor(total * (i + 1) / pas)
        if b > a then
            surface.SetDrawColor(col.r, col.g, col.b, Lerp(i / (pas - 1), deA, versA))
            dessiner(a, b - a)
        end
    end
end

-- Du haut (opacité deA) vers le bas (versA).
function V.FonduV(x, y, w, h, col, deA, versA)
    Tranches(y, h, 320, deA, versA, col, function(a, e) surface.DrawRect(x, a, w, e) end)
end

-- De la gauche (opacité deA) vers la droite (versA).
function V.FonduH(x, y, w, h, col, deA, versA)
    Tranches(x, w, 128, deA, versA, col, function(a, e) surface.DrawRect(a, y, e, h) end)
end

--[[---------------------------------------------------------------------------
    Panneaux ouverts et touche Échap

    Échap ferme le panneau du dessus (une fenêtre avant la page) au lieu d'ouvrir le menu du jeu : le hook
    OnPauseMenuShow est posé à la première ouverture et retiré quand le dernier panneau disparaît. Pendant le
    fondu de fermeture, Échap reste retenu.
-----------------------------------------------------------------------------]]

V.Pile = V.Pile or {}
local CROCHET = "LBDH_Boutique_Echap"

local function Sommet()
    for i = #V.Pile, 1, -1 do
        if IsValid(V.Pile[i]) then return V.Pile[i] end
        table.remove(V.Pile, i)
    end
end

local function Echap()
    local fr = Sommet()
    if not fr then
        hook.Remove("OnPauseMenuShow", CROCHET)
        return
    end
    -- une fenêtre de la lib par-dessus : son propre hook la ferme et retient le menu du jeu
    local UI = Limule and Limule.UI
    if UI and IsValid(UI.Dialog) then return end
    if not fr.ferme then fr:Fermer() end
    return false
end

local function Oublier(fr)
    for i = #V.Pile, 1, -1 do
        if V.Pile[i] == fr or not IsValid(V.Pile[i]) then table.remove(V.Pile, i) end
    end
    if #V.Pile == 0 then hook.Remove("OnPauseMenuShow", CROCHET) end
end

--[[ Panneau plein écran qui prend la souris. fr:Fermer() le referme en fondu avec le son de la lib,
     fr:Fermer(true) le retire sur-le-champ, sans son (remplacé par un autre). fr.ApresFermeture, s'il existe,
     est appelé quand il disparaît. `discret` : ni fondu ni son d'ouverture (la page refaite sur place). ]]
function V.Popup(UI, discret)
    local fr = vgui.Create("EditablePanel")
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    if not discret then
        fr:SetAlpha(0)
        fr:AlphaTo(255, 0.15, 0)
        UI.Sound("open")
    end

    function fr:Fermer(direct)
        if self.ferme then return end
        self.ferme = true
        if direct then
            self:Remove()
            return
        end
        UI.Sound("close")
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:AlphaTo(0, 0.12, 0, function() if IsValid(self) then self:Remove() end end)
    end

    function fr:OnRemove()
        Oublier(self)
        if self.ApresFermeture then self:ApresFermeture() end
    end

    V.Pile[#V.Pile + 1] = fr
    hook.Add("OnPauseMenuShow", CROCHET, Echap)
    return fr
end

--[[ Fenêtre centrée sur le voile : cadre, icône dans un rond, titre, aide, croix. W et H en pixels d'écran.
     Renvoie le panneau, puis le coin haut-gauche de la boîte et sa marge. fr.Dessiner(fr, C), s'il existe, est
     appelé après le cadre. Un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap. ]]
function V.Fenetre(UI, W, H, icone, titre, aide)
    local S = UI.S
    local pad = S(20)
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local fr = V.Popup(UI)

    fr.Paint = function(s, w, h)
        local C = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)

        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon(icone, bx + pad + r, by + pad + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(12)
        local dispo = bx + W - pad - S(28) - S(12) - tx
        UI.TextMidFit(s, titre, UI.Font(20, 700), tx, by + pad + S(8), dispo, C.Text)
        UI.TextMidFit(s, aide, UI.Font(13, 500), tx, by + pad + S(29), dispo, C.Text2)

        if s.Dessiner then s:Dessiner(C) end
    end

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetTip(V.T("Fermer"))
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = function() fr:Fermer() end

    return fr, bx, by, pad
end

