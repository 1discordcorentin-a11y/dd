-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/portes/sh_portes.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : portes animées (bus…) — partagé
    Les modèles listés ici ont des portes dont les vantaux sont des os du modèle.
    Le conducteur ouvre / ferme toutes les portes avec une touche (D.TOUCHE).
    Serveur : lit la touche (PlayerButtonDown, aucun message réseau personnalisé),
    état partagé par la variable réseau NW2 « lpp_ouv ». Client : animation des
    vantaux (rotation de chaque os autour de sa charnière, verticale).
---------------------------------------------------------------------------]]
LPPortes = LPPortes or {}
local P = LPPortes

P.TOUCHE = KEY_J
P.VITESSE = 1.1      -- fraction / s (≈ 0,9 s pour ouvrir)
P.DELAI = 0.6        -- anti-répétition de la touche (s)

-- Par modèle : vantaux = liste de
--   { os, angle }            porte battante : rotation (degrés) autour de la verticale, sur sa charnière
--   { os, glisse, sortie }   porte coulissante de bus : le vantail sort de « sortie » unités
--                            vers l'extérieur puis glisse de « glisse » unités le long de la caisse
--                            (repère Glide : + = vers l'avant). « cote » : -1 = portes à droite.
P.MODELES = {
    -- Irisbus Citelis (Rytrak) : 3 portes doubles à droite, vantaux coulissants (louvoyants)
    ["models/rytrak/ib_citelis.mdl"] = {
        cote = -1,
        vantaux = {
            { os = "door1r", glisse = 30, sortie = 4 },  { os = "door1l", glisse = -30, sortie = 4 },
            { os = "door2r", glisse = 30, sortie = 4 },  { os = "door2l", glisse = -30, sortie = 4 },
            { os = "door3r", glisse = 30, sortie = 4 },  { os = "door3l", glisse = -30, sortie = 4 },
        },
        son_ouvre = "ambient/gas/steam2.wav",
        son_ferme = "doors/doormove2.wav",
    },
}

function P.Geo(ent)
    return P.MODELES[ent:GetModel()]
end

