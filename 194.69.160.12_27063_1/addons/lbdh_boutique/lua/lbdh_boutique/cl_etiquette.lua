-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_etiquette.lua
--[[ LBDH Boutique — l'étiquette au-dessus du PNJ (client), sur LimuleLib v3 seulement (10/11).

     Même disposition qu'avant : une boîte sombre, le titre au-dessus, l'action dessous dans la couleur du PNJ.
     Dessinée comme les étiquettes des PNJ d'accueil (lbdh_workshop_npc) : UI.RoundRect, UI.DrawIcon, UI.TextMid,
     UI.Font(24) pour le titre, UI.Font(14) pour l'action, icône de 18, sans capitales ; le liseré d'avant est la
     barre de couleur du bas. Avant : LimuleLib.UI.Draw3D2D (v2), polices de la v2, titre et action en capitales.

     Le bleu-vert d'avant (l'or est pris par le PNJ de l'atelier) est lu dans le thème : à mi-chemin entre
     UI.Colors.Info et UI.Colors.Ok.

     Le dessin 3D2D agrandit une police comme une image : c'est l'échelle de pose qui donne à l'étiquette sa taille
     dans le monde (12,6 unités de haut, 13 avant), pas une police plus grosse. Polices non doublées.

     Elle ne se dessine pas quand le joueur a coupé son affichage (cl_drawhud 0). Sans la lib v3 : le titre en
     police du jeu. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

local B = LBDH_BOUTIQUE
local V = B.Vue
local CFG = B.Config

local ACTION = "[E] Ouvrir"
--[[ UI.Font et UI.S suivent l'échelle de l'interface ; l'échelle de pose est divisée par elle : l'étiquette garde
     la même taille dans le monde sur tous les écrans. ]]
local ECHELLE = 0.16
local HAUTEUR = Vector(0, 0, 92)
local DIST_PLEINE, DIST_MAX = 300, 1000   -- pleine jusqu'à 300 unités, fondue jusqu'à 1000 (comme avant)
-- Passes de profondeur (lampe torche, SSAO) : le PNJ oui, l'étiquette non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

local cvHud = GetConVar("cl_drawhud")
local BLANC = Color(255, 255, 255)   -- repli sans la lib : le titre seul

local function Titre()
    return (isstring(CFG.Title) and CFG.Title ~= "") and CFG.Title or "Boutique"
end

--[[ Dessine l'étiquette centrée sur cx, cy (0, 0 dans le monde), à l'opacité alpha. Renvoie sa largeur et sa
     hauteur. Une seule couche pleine (le fond) : en fondu, rien ne se superpose en transparence. ]]
function B.DessinerEtiquette(cx, cy, alpha)
    local UI = V.UIv3()
    if not UI then return 0, 0 end
    local S, C = UI.S, UI.Colors
    alpha = alpha or 255
    local teinte = UI.Alpha(UI.Mix(C.Info, C.Ok, 0.5), alpha)
    local pTitre, pAction = UI.Font(24, 700), UI.Font(14, 600)
    local titre = Titre()

    local icone, ecart = S(18), S(8)
    local ligne = icone + ecart + UI.TextW(titre, pTitre)
    local w = math.max(ligne, UI.TextW(ACTION, pAction)) + S(24) * 2
    local h = S(79)
    local x, y = math.Round(cx - w / 2), math.Round(cy - h / 2)

    -- boîte du thème, barre de la couleur du PNJ en bas
    UI.RoundRect(x, y, w, h, S(11), UI.Alpha(C.Surface1, alpha))
    UI.RoundRect(x + S(20), y + h - S(10), w - S(40), S(3), S(2), teinte)

    -- icône et titre, centrés ensemble ; action dessous, de la couleur du PNJ
    local gx, ty = math.Round(cx - ligne / 2), y + S(26)
    UI.DrawIcon("storefront", gx + icone / 2, ty, 18, teinte)
    UI.TextMid(titre, pTitre, gx + icone + ecart, ty, UI.Alpha(C.Text, alpha))
    UI.TextMid(ACTION, pAction, cx, y + S(52), teinte, TEXT_ALIGN_CENTER)
    return w, h
end

-- Appelée par ENT:Draw (lua/entities/lbdh_boutique_npc/cl_init.lua).
function B.Etiquette(ent, flags)
    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end
    cvHud = cvHud or GetConVar("cl_drawhud")
    if cvHud and not cvHud:GetBool() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local pos = ent:GetPos() + HAUTEUR
    local d2 = ply:GetPos():DistToSqr(pos)
    if d2 > DIST_MAX * DIST_MAX then return end
    local alpha = 255
    if d2 > DIST_PLEINE * DIST_PLEINE then
        alpha = 255 * math.Clamp(math.Remap(math.sqrt(d2), DIST_PLEINE, DIST_MAX, 1, 0), 0, 1)
    end
    if alpha < 1 then return end

    -- face au devant du PNJ, comme avant
    local ang = ent:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    local UI = V.UIv3()
    if UI then
        cam.Start3D2D(pos, ang, ECHELLE / (UI.Scale or 1))
            B.DessinerEtiquette(0, 0, alpha)
        cam.End3D2D()
    else
        BLANC.a = alpha
        cam.Start3D2D(pos, ang, 0.1)
            draw.SimpleText(Titre(), "DermaLarge", 0, 0, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

