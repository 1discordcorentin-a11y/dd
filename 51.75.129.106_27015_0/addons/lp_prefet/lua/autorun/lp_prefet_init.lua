-- oink.industries
-- lua source: addons/lp_prefet/lua/autorun/lp_prefet_init.lua
--[[-------------------------------------------------------------------------
    lp_prefet 1.2.0 — Liberty Paris : tenue du préfet de police (1.1.0 : !prefet / menu C ; 1.2.0 : tablette de la préfecture).
    La tenue est posée par le serveur sur le modèle de costume existant (textures remplacées sur le joueur seulement) ;
    la casquette et les épaulettes sont deux modèles suivis os par os, affichés côté client.
    Aucun fichier d'un autre addon n'est modifié.
---------------------------------------------------------------------------]]
LPPrefet = LPPrefet or {}
LPPrefet.Version = "1.3.1"   -- 06/12 : médecin pompier = spécialité, grade gardé (lp_pompiers ≥ 1.2.0) ; 1.3.0 : playermodel sur mesure

if SERVER then
    AddCSLuaFile("lp_prefet/sh_config.lua")
    AddCSLuaFile("lp_prefet/cl_prefet.lua")
    AddCSLuaFile("lp_prefet/cl_prefecture.lua")
    include("lp_prefet/sh_config.lua")
    include("lp_prefet/sv_prefet.lua")
    include("lp_prefet/sv_prefecture.lua")
else
    include("lp_prefet/sh_config.lua")
    include("lp_prefet/cl_prefet.lua")
    include("lp_prefet/cl_prefecture.lua")
end

