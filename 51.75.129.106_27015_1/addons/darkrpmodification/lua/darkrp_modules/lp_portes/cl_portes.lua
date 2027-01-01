-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/lp_portes/cl_portes.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : informations des portes masquées (14/11/2026)
    DarkRP affiche sur chaque porte « Appartient à : … » (propriétaire, métiers autorisés, « à vendre »).
    Demande : ne plus rien afficher. Le hook officiel de DarkRP « HUDDrawDoorData » (cl_doors.lua :
    drawOwnableInfo) permet de remplacer cet affichage : en renvoyant true, DarkRP ne dessine rien.
    La propriété des portes, les clés et les achats ne changent pas : seul le texte à l'écran disparaît.
    Fichier client (préfixe cl_ : chargé automatiquement par DarkRP chez les joueurs).
---------------------------------------------------------------------------]]
hook.Add("HUDDrawDoorData", "LP_Portes.Masquer", function(porte)
    return true
end)

