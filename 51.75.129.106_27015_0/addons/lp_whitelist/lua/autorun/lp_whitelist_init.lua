-- oink.industries
-- lua source: addons/lp_whitelist/lua/autorun/lp_whitelist_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : whitelist des métiers (v1.0.0)
    - WL donnée au PERSONNAGE (lp_personnages), stockée en base (table lp_whitelist).
    - Répond au hook LP_MetierAutorise(ply, id) utilisé par les métiers « WL » de jobs.lua.
    - Chef du RAID : WL « raid » ; Chef pompier : WL « pompier » (pas les métiers de chef).
      Superadmin : toutes les listes, et accès à tous les métiers WL (et au Citoyen VIP).
    - Gestion : menu C « Whitelist » (fenêtre), commandes console pour le superadmin.
    Dépend de lp_core et lp_personnages. Interface : lp_hud.
---------------------------------------------------------------------------]]
LPWL = LPWL or {}
LPWL.Version = "1.0.4"   -- 30/12 : « Ajouter un joueur » affiche le vrai nom du personnage (base : dossier du serveur du 30/12, noté 1.0.2)

local d = "lp_whitelist/"
if SERVER then
    if not LPCore then ErrorNoHalt("[LP:whitelist] lp_core est introuvable.\n") return end
    AddCSLuaFile(d .. "sh_config.lua")
    AddCSLuaFile(d .. "cl_whitelist.lua")
    include(d .. "sh_config.lua")
    include(d .. "sv_whitelist.lua")
else
    include(d .. "sh_config.lua")
    include(d .. "cl_whitelist.lua")
end

