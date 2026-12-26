-- oink.industries
-- lua source: addons/lbdh_echap/lua/autorun/lbdh_echap.lua
--[[ LBDH Échap : le menu de pause du serveur à la place de celui de Garry's Mod.

     v3 (07/11, ébauche B « L'affiche + fiche ») : un plan cinématique du camp
     du joueur en plein écran, la colonne d'actions à gauche (reprendre, guide,
     caisses, boutique, Discord, collection, ticket, langue, menu du jeu), la barre
     d'état en haut à droite (carte, joueurs par camp, ping, volume, heure) et
     la fiche du joueur en bas à droite.

     Refait le 10/11 avec les composants de LimuleLib v3 (Limule.UI : LimuleUIScroll,
     LimuleUISlider, LimuleUISurface, LimuleUIGrid), données de lbdh_accueil : sans
     l'une des deux, Échap garde le menu de Garry's Mod. Images : materials/lbdh_echap/.
     Un joueur qui préfère l'ancien menu : lbdh_echap_menu 0 (console). ]]

LBDH_Echap = LBDH_Echap or {}

AddCSLuaFile()
AddCSLuaFile("lbdh_echap/cl_menu.lua")

if CLIENT then
    include("lbdh_echap/cl_menu.lua")
end

