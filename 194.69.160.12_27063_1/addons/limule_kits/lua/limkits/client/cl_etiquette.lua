-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_etiquette.lua
--[[ limule_kits : l'étiquette « Armurerie » qui flotte au-dessus du râtelier (entités limkits_armory et
     limkits_armory_us). CLIENT.

     Refaite le 10/11 avec les primitives de LimuleLib v3 : boîte et barre d'accent en UI.RoundRect, textes en
     UI.TextMid, polices UI.Font, couleurs lues dans UI.Colors au dessin, sans capitales forcées. Avant :
     draw.RoundedBox, deux polices créées à la main (84 et 52 px) et les couleurs de l'ancienne lib en repli.
     Même contenu, mêmes proportions et même taille dans le monde : le titre, la ligne d'action avec la touche
     réellement liée à « utiliser », la barre d'accent en bas.

     Polices doublées : le joueur lit l'étiquette de près (il doit s'approcher à 150 unités pour valider). Le
     dessin 3D2D agrandit une police comme une image ; à 24 et 14 px le texte devenait flou à cette distance.
     L'étiquette est donc dessinée deux fois plus grande (polices de 48 et 28) à une échelle de pose deux fois
     plus petite : même taille dans le monde, texte net de près.

     Chargé par lua/autorun/limkits_loader.lua (tout limkits/client/*.lua) ; appelé par ENT:Draw
     (lua/entities/limkits_armory/cl_init.lua), qui se replie sur la police du jeu si la lib n'est pas prête. ]]

LimKits = LimKits or {}

-- Facteur des tailles dans le monde (voir plus haut) : à diviser dans l'échelle de pose.
LimKits.ETIQUETTE_DOUBLE = 2

-- La touche réellement liée à « utiliser », telle qu'elle est gravée sur le clavier (une touche, pas un libellé).
function LimKits.ToucheUtiliser()
    return string.upper(input.LookupBinding("+use") or "E")
end

--[[ Dessine l'étiquette centrée sur cx, cy, à l'opacité alpha (0 à 255), tailles multipliées par k (1 par défaut).
     Renvoie sa largeur et sa hauteur, ou nil si la lib n'est pas prête. Une seule couche pleine (le fond) : en
     fondu, rien ne se superpose en transparence. ]]
function LimKits.DessinerEtiquette(cx, cy, alpha, k)
    local UI = LimKits.UIv3 and LimKits.UIv3()
    if not UI then return nil end
    local S, C = UI.S, UI.Colors
    k = k or 1
    alpha = alpha or 255
    local pTitre, pAction = UI.Font(24 * k, 700), UI.Font(14 * k, 600)
    local action = "[" .. LimKits.ToucheUtiliser() .. "] Accéder"

    local w = math.max(UI.TextW("Armurerie", pTitre), UI.TextW(action, pAction)) + S(20 * k) * 2
    local h = S(54 * k)
    local x, y = math.Round(cx - w / 2), math.Round(cy - h / 2)
    local accent = UI.Alpha(C.Accent, alpha)

    UI.RoundRect(x, y, w, h, S(7 * k), UI.Alpha(C.Surface1, alpha))
    UI.RoundRect(x + S(12 * k), y + h - S(6 * k), w - S(24 * k), S(2 * k), S(k), accent)
    UI.TextMid("Armurerie", pTitre, cx, cy - S(9 * k), UI.Alpha(C.Text, alpha), TEXT_ALIGN_CENTER)
    UI.TextMid(action, pAction, cx, cy + S(11 * k), accent, TEXT_ALIGN_CENTER)
    return w, h
end

