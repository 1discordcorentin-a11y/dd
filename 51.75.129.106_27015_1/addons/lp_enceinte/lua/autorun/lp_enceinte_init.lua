-- oink.industries
-- lua source: addons/lp_enceinte/lua/autorun/lp_enceinte_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_enceinte 2.0.2 (05/12/2026) — enceinte portable des joueurs

    Extension de « 3D Stream Radio » (Grocel, Workshop 246756300), REQUIS sur le serveur et dans la collection.
    L'addon n'est pas modifié : lp_enceinte passe par son API (SpawnRadio, SetToolURL, liste blanche).

    - Achat au F4 (200 €, une par joueur, 20 max sur le serveur).
    - Posée : E sur l'écran = commandes de 3D Stream Radio · Alt + E = menu Liberty Paris (lien, webradios, volume,
      prendre en main). En main : la musique suit le joueur ; clic gauche pour poser, clic droit pour le menu.
    - Son 3D de l'addon : baisse avec la distance (portée ~28 m), plus bas derrière les murs.
    - Liens : liste blanche de l'addon + sites de la config (Dropbox, Catbox, Discord, Radio France). Pas de YouTube.
    - Police : couper / saisir une enceinte posée. Staff (droit ULX « lp_enceinte ») : idem à distance, outil radio.

    Dépendances : 3D Stream Radio, DarkRP. Facultatives : ULX, lp_core (journal).
    Staff : lp_enceinte_etat.
---------------------------------------------------------------------------]]
LPEnceinte = LPEnceinte or {}
LPEnceinte.Version = "2.0.2"

local base = "lp_enceinte/"
for _, f in ipairs({ "sh_config.lua", "sh_enceinte.lua", "cl_menu.lua" }) do AddCSLuaFile(base .. f) end
include(base .. "sh_config.lua")
include(base .. "sh_enceinte.lua")
if SERVER then
    include(base .. "sv_enceinte.lua")
else
    include(base .. "cl_menu.lua")
end

