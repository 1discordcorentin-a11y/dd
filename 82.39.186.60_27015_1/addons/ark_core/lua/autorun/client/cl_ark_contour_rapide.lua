-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_contour_rapide.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- TEXTES A CONTOUR : MEME DESSIN, UNE MESURE PAR TEXTE (09/12/2026, FPS)
--
-- draw.SimpleTextOutlined (garrysmod/lua/includes/modules/draw.lua) appelle
-- draw.SimpleText pour chaque passe du contour : 10 passes a contour 1, 17 a
-- contour 2 et au-dela. Chaque passe refait tostring, SetFont, GetTextSize et
-- SetTextColor sur le meme texte, la meme police et la meme couleur. Le jeu en
-- dessine a chaque image : escouade, marques au-dessus des joueurs, staff,
-- voix du monde, drapeaux (73 appels dans 32 fichiers).
--
-- Ici, police, mesure et couleur une seule fois par appel, puis la MEME suite
-- de SetTextPos / DrawText qu'avant : meme boucle, memes calculs flottants
-- dans le meme ordre, donc memes pixels. Tout cas hors du chemin ordinaire
-- (texte ni chaine ni nombre, position ou contour non numeriques,
-- draw.SimpleText remplace par quelqu'un) repart sur la fonction d'origine.
-- Preuve hors jeu contre le vrai draw.lua : labo fps_menus,
-- outils/test_contour_rapide.py.
--
-- Coupe-circuit serveur : ark_hud_contour_rapide 0 (sh_ark_hud_reglages.lua).

if not CLIENT then return end

-- Recharge a chaud : garder les VRAIES fonctions d'origine, pas la notre.
if not ARK_ContourRapide_Orig then
    ARK_ContourRapide_Orig = { draw.SimpleTextOutlined, draw.SimpleText }
end
local origOutlined, origSimple = ARK_ContourRapide_Orig[1], ARK_ContourRapide_Orig[2]

local type, tostring, math = type, tostring, math
local LEFT, CENTER, RIGHT = draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_RIGHT
local TOP, BOTTOM = draw.TEXT_ALIGN_TOP, draw.TEXT_ALIGN_BOTTOM

local cv
local function Rapide()
    cv = cv or GetConVar("ark_hud_contour_rapide")
    return cv == nil or cv:GetBool()
end

function draw.SimpleTextOutlined(text, font, x, y, colour, xalign, yalign, outlinewidth, outlinecolour)
    local tt = type(text)
    if (tt ~= "string" and tt ~= "number") or type(x) ~= "number" or type(y) ~= "number"
        or type(outlinewidth) ~= "number" or draw.SimpleText ~= origSimple or not Rapide() then
        return origOutlined(text, font, x, y, colour, xalign, yalign, outlinewidth, outlinecolour)
    end

    local steps = ( outlinewidth * 2 ) / 3
    if ( steps < 1 ) then steps = 1 end

    -- Ce que chaque draw.SimpleText refaisait a l'identique.
    local txt = tostring(text)
    local fnt = font or "DermaDefault"
    local xa = xalign or LEFT
    local ya = yalign or TOP
    local surface = surface
    surface.SetFont(fnt)
    local w, h = surface.GetTextSize(txt)

    local couleurPosee = false
    for _x = -outlinewidth, outlinewidth, steps do
        for _y = -outlinewidth, outlinewidth, steps do
            local px, py = x + _x, y + _y
            if ( xa == CENTER ) then
                px = px - w / 2
            elseif ( xa == RIGHT ) then
                px = px - w
            end
            if ( ya == CENTER ) then
                py = py - h / 2
            elseif ( ya == BOTTOM ) then
                py = py - h
            end
            surface.SetTextPos( math.ceil( px ), math.ceil( py ) )
            if not couleurPosee then
                couleurPosee = true
                if ( outlinecolour ~= nil ) then
                    surface.SetTextColor( outlinecolour.r, outlinecolour.g, outlinecolour.b, outlinecolour.a )
                else
                    surface.SetTextColor( 255, 255, 255, 255 )
                end
            end
            surface.DrawText( txt )
        end
    end

    local mx, my = x, y
    if ( xa == CENTER ) then
        mx = mx - w / 2
    elseif ( xa == RIGHT ) then
        mx = mx - w
    end
    if ( ya == CENTER ) then
        my = my - h / 2
    elseif ( ya == BOTTOM ) then
        my = my - h
    end
    surface.SetTextPos( math.ceil( mx ), math.ceil( my ) )
    if ( colour ~= nil ) then
        surface.SetTextColor( colour.r, colour.g, colour.b, colour.a )
    else
        surface.SetTextColor( 255, 255, 255, 255 )
    end
    surface.DrawText( txt )

    return w, h
end

