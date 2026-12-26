-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_ui.lua
--[[ LBDH Capture - client : accès à LimuleLib v3 et briques communes des affichages (10/11).

     Toutes les interfaces de l'addon (affichage de capture, carte M, outil des points et ses fiches) sont refaites
     avec la lib v3 : polices UI.Font aux tailles sûres (13, 14, 20, 24), couleurs lues dans UI.Colors au dessin,
     tailles en UI.S, formes en UI.RoundRect, icônes en UI.DrawIcon, composants LimuleUI*. Plus de police Oswald,
     plus de capitales espacées, plus d'appel à l'ancienne lib (v2).

       C.UIv3()                      la lib prête, composants compris, sinon nil (chaque écran a son repli)
       C.Tr(texte)                   version anglaise (lbdh_langue) d'un texte qu'on coupe ou qu'on assemble
       C.NomCamp(camp)               « Alliés », « Axe » ou « Neutre » (casse normale)
       C.Texte(UI, ...)              texte posé sur le jeu ou sur la photo de la carte : ombre ou contour sombre
       C.Notifier(texte, genre...)   notification de la lib, sinon le chat

     C.HUDFont et C.UI restent exposés pour les addons qui dessinent sur la carte M (ww2_squads) : mêmes noms,
     mais ce sont maintenant les polices de la lib, sans espacement des lettres. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUINumber", "LimuleUIScroll",
                     "LimuleUISelect", "LimuleUISlider", "LimuleUIToggle" }

-- Limule.UI complète (l'or de lbdh_limule3 arrive après le chargement : les couleurs sont lues au dessin).
local trouvee
function C.UIv3()
    if trouvee then return trouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.RoundRectEx and UI.Font
        and UI.DrawIcon and UI.S and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap and UI.Ellipsis
        and UI.LineH and UI.Mix and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    trouvee = UI
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Ceux qu'on coupe en lignes
     ou qu'on confie à une fenêtre de la lib (UI.Confirm, notification, texte d'attente d'un champ) lui échappent :
     ils passent par ici. ]]
function C.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

function C.NomCamp(camp)
    if camp == "Alliés" or camp == "Axe" then return camp end
    return "Neutre"
end

local cvHUD = GetConVar("cl_drawhud")
-- HUD coupé par le joueur (cl_drawhud 0) : aucun affichage en jeu de l'addon ne dessine.
function C.HUDCoupe()
    cvHUD = cvHUD or GetConVar("cl_drawhud")
    return cvHUD ~= nil and not cvHUD:GetBool()
end

--[[ Texte posé sans fond (sur le jeu, sur la photo de la carte), centré à l'œil sur cy.
       ax       TEXT_ALIGN_LEFT (défaut), CENTER ou RIGHT
       alpha    0 à 255 (défaut : celui de la couleur)
       contour  true : liseré sombre sur quatre côtés (carte : le fond est une photo) ; sinon ombre portée
     Renvoie la largeur du texte. ]]
local NOIR = Color(0, 0, 0)
function C.Texte(UI, txt, police, x, cy, col, ax, alpha, contour)
    alpha = alpha or col.a or 255
    if alpha <= 0 then return 0 end
    local d = math.max(1, UI.S(1))
    if contour then
        local o = UI.Alpha(NOIR, alpha * 0.55)
        UI.TextMid(txt, police, x - d, cy, o, ax)
        UI.TextMid(txt, police, x + d, cy, o, ax)
        UI.TextMid(txt, police, x, cy - d, o, ax)
        UI.TextMid(txt, police, x, cy + d, o, ax)
    else
        UI.TextMid(txt, police, x + d, cy + d, UI.Alpha(NOIR, alpha * 0.75), ax)
    end
    return UI.TextMid(txt, police, x, cy, alpha < 255 and UI.Alpha(col, alpha) or col, ax)
end

--[[ Lettre au centre d'un rond (11/11 : « les lettres ne sont pas centrées »). UI.TextMid centre la ligne de la
     police, pas le dessin de la lettre : les capitales sortaient basses et d'un pixel de côté. Ici, l'encre de chaque
     lettre est mesurée une fois (dessinée en blanc sur noir dans une texture, puis lue pixel par pixel) et son
     milieu exact est posé sur (cx, cy). Tant que la mesure n'est pas faite (première image), repli sur UI.TextMid.
       C.LettreCentree(UI, txt, police, cx, cy, col) ]]
local encre, aMesurer, rtEncre = {}, {}, nil
local RT_COTE, MARGE = 256, 16

local function Mesurer(police, txt)
    surface.SetFont(police)
    local w, h = surface.GetTextSize(txt)
    if w <= 0 or h <= 0 or w + MARGE * 2 > RT_COTE or h + MARGE * 2 > RT_COTE then return false end
    rtEncre = rtEncre or GetRenderTarget("lbdh_capture_encre", RT_COTE, RT_COTE)
    render.PushRenderTarget(rtEncre)
    render.Clear(0, 0, 0, 255, true, true)
    cam.Start2D()
        surface.SetFont(police)
        surface.SetTextColor(255, 255, 255, 255)
        surface.SetTextPos(MARGE, MARGE)
        surface.DrawText(txt)
    cam.End2D()
    render.CapturePixels()
    local x0, x1, y0, y1, poids, somme = nil, nil, nil, nil, 0, 0
    for y = MARGE - 4, MARGE + h + 4 do
        for x = MARGE - 4, MARGE + w + 4 do
            local r = render.ReadPixel(x, y)
            if r >= 128 then   -- pixel couvert à plus de moitié
                if not x0 or x < x0 then x0 = x end
                if not x1 or x > x1 then x1 = x end
                if not y0 then y0 = y end
                y1 = y
            end
            poids, somme = poids + r, somme + r * (y + 0.5)
        end
    end
    render.PopRenderTarget()
    if not x0 or poids <= 0 then return false end
    -- Depuis le point où l'on pose le texte : en largeur le milieu de l'encre ; en hauteur le milieu du cadre, ou
    -- le centre de gravité s'il est plus bas (11/11 : le A, pointu en haut, paraissait bas et remonte de 0,4 px ;
    -- mesuré en jeu : B, C, D, E ne bougent pas, F, lourd en haut, aurait descendu d'un pixel et reste au cadre).
    local cadre, gravite = (y0 + y1 + 1) / 2, somme / poids
    return { (x0 + x1 + 1) / 2 - MARGE, math.max(cadre, gravite) - MARGE }
end

hook.Add("PostRender", "lbdh_capture_encre", function()
    if not next(aMesurer) then return end
    for cle, v in pairs(aMesurer) do
        local ok, res = pcall(Mesurer, v[1], v[2])
        encre[cle] = ok and res or false
        aMesurer[cle] = nil
    end
end)

local function OublierEncre() encre, aMesurer = {}, {} end
hook.Add("OnScreenSizeChanged", "lbdh_capture_encre", OublierEncre)
hook.Add("Limule.UI.ScaleChanged", "lbdh_capture_encre", OublierEncre)

--[[ Le texte ne se pose qu'au pixel : une lettre d'encre impaire (A : 9 px) tombe à un demi-pixel du centre.
     C.PoseLettre donne le point entier où poser le texte et le centre réel de la lettre posée là : le rond, en
     maillage anticrénelé, se dessine sur ce centre-là (au plus un demi-pixel de déplacement, invisible).
       C.PoseLettre(police, txt, cx, cy) -> tx, ty, centreX, centreY   (nil tant que la lettre n'est pas mesurée)
       C.LettreCentree(UI, txt, police, cx, cy, col [, tx, ty])        dessine la lettre ]]
function C.PoseLettre(police, txt, cx, cy)
    local cle = police .. "\0" .. txt
    local m = encre[cle]
    if not m then
        if m == nil then aMesurer[cle] = { police, txt } end
        return nil
    end
    local tx, ty = math.Round(cx - m[1]), math.Round(cy - m[2])
    return tx, ty, tx + m[1], ty + m[2]
end

function C.LettreCentree(UI, txt, police, cx, cy, col, tx, ty)
    if not tx then tx, ty = C.PoseLettre(police, txt, cx, cy) end
    if not tx then
        UI.TextMid(txt, police, cx, cy, col, TEXT_ALIGN_CENTER)
        return
    end
    surface.SetFont(police)
    surface.SetTextColor(col.r, col.g, col.b, col.a or 255)
    surface.SetTextPos(tx, ty)
    surface.DrawText(txt)
end

--[[ Notification au joueur : celle de la lib (texte traduit ici, la lib le coupe en lignes avant de le dessiner),
     sinon le chat. `genre` : "INFO", "SUCCESS", "WARN" ou "ERROR" ; `id` remplace la notification du même nom. ]]
local COL_TAG, COL_TEXTE = Color(214, 170, 92), Color(235, 235, 235)
function C.Notifier(texte, genre, duree, id)
    local L = Limule
    if C.UIv3() and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
        L.Notify.Show(C.Tr(texte), L.NOTIFY[genre or "INFO"] or L.NOTIFY.INFO, duree, id)
        return
    end
    -- chat.AddText est remplacé après le chargement par echat : le relire ici
    local ajouter = chat and chat.AddText
    if isfunction(ajouter) then ajouter(COL_TAG, "[Capture] ", COL_TEXTE, texte) end
end

--[[----------------------------------------------------------------------------
    Polices par nom (compatibilité : cl_postes.lua, ww2_squads sur la carte M)
------------------------------------------------------------------------------]]

-- nom d'avant -> { taille, graisse } de la lib ; tout nom inconnu prend le texte courant (14, 600).
local POLICES = {
    Titre = { 24, 700 }, Ban = { 24, 700 }, BanCap = { 24, 700 }, Gain = { 24, 700 },
    TitreP = { 20, 700 }, CarteTitre = { 20, 700 }, CarteLieu = { 20, 500 }, CarteScore = { 20, 700 }, BanSub = { 20, 600 },
    Etat = { 14, 600 }, EtatP = { 14, 600 }, BanCapSub = { 14, 500 }, Marq = { 14, 600 }, Fil = { 14, 500 },
    CarteSect = { 14, 700 }, CarteListe = { 14, 700 }, Score = { 14, 700 }, PctP = { 14, 700 }, Pct = { 14, 700 },
}
local REPLI = { [24] = "Trebuchet24", [20] = "Trebuchet24", [14] = "Trebuchet18", [13] = "DermaDefaultBold" }

function C.HUDFont(nom)
    local p = POLICES[nom]
    local taille, graisse = p and p[1] or 13, p and p[2] or 600
    local UI = C.UIv3()
    if UI then return UI.Font(taille, graisse) end
    return REPLI[taille] or "DermaDefaultBold"
end

local function LargeurTexte(txt, police)
    surface.SetFont(police)
    return surface.GetTextSize(txt)
end

-- Anciennes briques du HUD, gardées pour qui les appelle encore : texte ombré, sans espacement des lettres.
local function TexteCompat(txt, police, x, y, col, ax, ay, alpha)
    alpha = alpha or (col and col.a) or 255
    ax, ay = ax or TEXT_ALIGN_CENTER, ay or TEXT_ALIGN_CENTER
    draw.SimpleText(txt, police, x + 1, y + 1, Color(0, 0, 0, math.min(alpha * 0.75, 255)), ax, ay)
    draw.SimpleText(txt, police, x, y, Color(col.r, col.g, col.b, math.min(alpha, 255)), ax, ay)
    return LargeurTexte(txt, police)
end

local function Disque(x, y, taille, col, alpha)
    C.AA.Disque(x, y, taille / 2, col, alpha or col.a or 255)
end

local BLANC = Color(255, 255, 255)
local function Cadenas(x, y, s, alpha)
    alpha = alpha or 255
    C.AA.Cadenas(x + 0.5, y + 1.5, s, NOIR, alpha * 0.45)
    C.AA.Cadenas(x, y, s, BLANC, alpha)
end

C.UI = {
    S = function(v) return v * ScrH() / 1080 end,
    Texte = TexteCompat, TexteEspace = TexteCompat, Largeur = LargeurTexte, LargeurEspace = LargeurTexte,
    Disque = Disque, Cadenas = Cadenas,
    -- dans AA.Cadenas, y est le haut du corps : le milieu du dessin tombe à y + 0,06 s
    CadenasCentre = function(x, cy, s, alpha) Cadenas(x, cy - s * 0.06, s, alpha) end,
}

