-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/cl_etiquettes.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : pas d'étiquettes Glide au-dessus des joueurs (client, 28/10/2026)
    Glide dessine, en visant un joueur ou un véhicule (option « santé personnalisée » du joueur), un cadre
    avec le PSEUDO et une barre de vie (hook HUDDrawTargetID « Glide.HUDDrawTargetID »). Sur un serveur RP
    le nom ne doit pas s'afficher (on ne connaît pas un inconnu : lp_reconnaissance) → le hook est retiré.
    Glide n'est pas modifié ; retiré à chaque chargement (Glide peut se recharger après nous).
---------------------------------------------------------------------------]]
local function retirer() hook.Remove("HUDDrawTargetID", "Glide.HUDDrawTargetID") end
retirer()
hook.Add("Initialize", "LPGlide.Etiquettes", retirer)
hook.Add("InitPostEntity", "LPGlide.Etiquettes", function() retirer() timer.Simple(5, retirer) end)

