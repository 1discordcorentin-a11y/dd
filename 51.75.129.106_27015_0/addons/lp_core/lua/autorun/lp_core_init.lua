-- oink.industries
-- lua source: addons/lp_core/lua/autorun/lp_core_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_core (fondation commune)
    - sh_util.lua        journal, petits utilitaires
    - sv_db.lua          connexion MySQLOO, requêtes préparées, file d'attente
    - sv_migrations.lua  tables versionnées (créées une seule fois)
    Les autres addons LP s'appuient sur LPCore.DB au lieu d'ouvrir leur propre
    connexion.
---------------------------------------------------------------------------]]
LPCore = LPCore or {}
LPCore.Version = "1.0.1"

AddCSLuaFile("lp_core/sh_util.lua")
include("lp_core/sh_util.lua")

if SERVER then
    include("lp_core/sv_db.lua")
    include("lp_core/sv_migrations.lua")
    include("lp_core/sv_pnj.lua")
end

