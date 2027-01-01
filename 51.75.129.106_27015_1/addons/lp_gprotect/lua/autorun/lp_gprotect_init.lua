-- oink.industries
-- lua source: addons/lp_gprotect/lua/autorun/lp_gprotect_init.lua
--[[-------------------------------------------------------------------------
    lp_gprotect 1.5.0 : intégration de gProtect (Stellio, GModStore) à Liberty Paris
    gProtect n'est PAS modifié : cet addon règle ses options une fois (préréglage), corrige l'ordre des hooks
    (une réponse « true » de gProtect ne court-circuite plus nos protections ni DarkRP) et allège l'affichage côté joueur.
    Dépendances : gProtect + sLib (Workshop 2206993805).
---------------------------------------------------------------------------]]
LPGProtect = LPGProtect or {}
LPGProtect.Version = "1.5.0"

if SERVER then AddCSLuaFile("lp_gprotect/sh_construction.lua") end
include("lp_gprotect/sh_construction.lua")
if SERVER then
    AddCSLuaFile("lp_gprotect/cl_gprotect.lua")
    include("lp_gprotect/sv_gprotect.lua")
else
    include("lp_gprotect/cl_gprotect.lua")
end

