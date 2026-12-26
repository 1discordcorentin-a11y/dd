-- oink.industries
-- lua source: addons/lbdh_workshop_npc/lua/lbdh_workshop_npc/client/10_etiquette.lua
--[[ PNJ d'accueil : l'étiquette au-dessus de chaque PNJ (icône, titre, action), et l'ouverture des liens.

     Dessinée avec LimuleLib v3 seulement : UI.RoundRect, UI.DrawIcon, UI.TextMid, UI.Font, couleurs de UI.Colors
     lues au dessin. La disposition d'avant est gardée : boîte sombre, titre au-dessus, action dessous dans la
     couleur du PNJ ; le liseré est la barre de couleur des autres panneaux v3 (râtelier, armoire).

     Tailles : celles qui sont sûres dans les menus, UI.Font(24) pour le titre, UI.Font(14) pour l'action, icône
     de 18. Le dessin 3D2D agrandit une police comme une image : c'est l'échelle de pose qui donne à l'étiquette sa
     taille dans le monde (12,6 unités de haut, comme avant), pas une police plus grosse. ]]

local A = Limule.GetAddon("lbdh_workshop_npc")
local P = LBDH_PNJ
local UI = Limule.UI    -- UI.Font, UI.DrawIcon… sont lus à l'appel : lbdh_limule3 les enveloppe après ce fichier
local Cfg = P.Cfg

--[[ UI.Font et UI.S suivent l'échelle de l'interface ; l'échelle de pose est divisée par elle : l'étiquette garde
     la même taille dans le monde sur tous les écrans. ]]
local ECHELLE = 0.16
local HAUTEUR = Vector(0, 0, 92)
-- Passes de profondeur (lampe torche, SSAO) : le PNJ oui, l'étiquette non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

-- Dessine l'étiquette du genre donné, centrée sur cx, cy (0, 0 dans le monde). Renvoie sa largeur et sa hauteur.
-- Une seule couche pleine (le fond) : en fondu, rien ne se superpose en transparence, la boîte garde sa couleur.
function P.DessinerEtiquette(genre, cx, cy, alpha)
    local def = P.Genres[genre]
    if not def then return 0, 0 end
    local S, C = UI.S, UI.Colors
    alpha = alpha or 255
    local teinte = UI.Alpha(C[def.couleur] or C.Accent, alpha)
    local pTitre, pAction = UI.Font(24, 700), UI.Font(14, 600)
    local titre, action = P.T("pnj." .. genre .. ".titre"), P.T("pnj." .. genre .. ".action")

    local icone, ecart = S(18), S(8)
    local ligne = icone + ecart + UI.TextW(titre, pTitre)
    local w = math.max(ligne, UI.TextW(action, pAction)) + S(24) * 2
    local h = S(79)
    local x, y = math.Round(cx - w / 2), math.Round(cy - h / 2)

    -- boîte du thème, barre de la couleur du PNJ en bas
    UI.RoundRect(x, y, w, h, S(11), UI.Alpha(C.Surface1, alpha))
    UI.RoundRect(x + S(20), y + h - S(10), w - S(40), S(3), S(2), teinte)

    -- icône et titre, centrés ensemble ; action dessous, de la couleur du PNJ
    local gx, ty = math.Round(cx - ligne / 2), y + S(26)
    UI.DrawIcon(def.icone, gx + icone / 2, ty, 18, teinte)
    UI.TextMid(titre, pTitre, gx + icone + ecart, ty, UI.Alpha(C.Text, alpha))
    UI.TextMid(action, pAction, cx, y + S(52), teinte, TEXT_ALIGN_CENTER)
    return w, h
end

-- Appelée par ENT:Draw (lua/entities/lbdh_pnj_base/cl_init.lua). Le genre vient de l'entité (ENT.Genre).
function P.Etiquette(ent, flags)
    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end
    local genre = ent.Genre
    local ply = LocalPlayer()
    if not P.Genres[genre] or not IsValid(ply) then return end

    -- pleine jusqu'à DistPleine, fondue jusqu'à DistMax (300 et 1000 unités par défaut, comme avant)
    local pleine = tonumber(Cfg.DistPleine) or 300
    local max = math.max(tonumber(Cfg.DistMax) or 1000, pleine + 1)
    local pos = ent:GetPos() + HAUTEUR
    local d2 = ply:GetPos():DistToSqr(pos)
    if d2 > max * max then return end
    local alpha = 255
    if d2 > pleine * pleine then
        alpha = 255 * math.Clamp(math.Remap(math.sqrt(d2), pleine, max, 1, 0), 0, 1)
    end
    if alpha < 1 then return end

    -- face au devant du PNJ, comme avant
    local ang = ent:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)

    cam.Start3D2D(pos, ang, ECHELLE / UI.Scale)
        P.DessinerEtiquette(genre, 0, 0, alpha)
    cam.End3D2D()
end

--[[---------------------------------------------------------------------------
    Liens : le serveur dit « ouvre », l'adresse est dans la configuration reçue du serveur
-----------------------------------------------------------------------------]]

function P.OuvrirLien(genre)
    local url = P.Lien(genre)
    if url then gui.OpenURL(url) end
end

A.Net.Receive("lien", function(data) P.OuvrirLien(data.genre) end)
-- Spécialités : rien à recevoir. Le serveur répond par lbdh_spec_full avec l'ouverture du menu, que l'addon
-- lbdh_specialites traite déjà (cl_hud.lua).

-- Avertissement du serveur (avis.<cle>), dans la langue choisie pour LBDH. Une clé inconnue est ignorée.
A.Net.Receive("avis", function(data)
    local cle = "avis." .. tostring(data.cle)
    if not Limule.I18n.Known[A.Name(cle)] then return end
    Limule.Notify.Show(P.T(cle), Limule.NOTIFY.WARN, 6, "lbdh_pnj")
end)

