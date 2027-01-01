-- oink.industries
-- lua source: addons/lp_pipi/lua/autorun/lp_pipi_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_pipi 1.0.0 (05/11/2026) — le SDF peut faire pipi (et sur les gens)
    Arme du métier « lp_pipi » (Envie pressante) : clic gauche maintenu → braguette qui s'ouvre, jet (texture, gouttes,
    flaques au sol, son de jet au sol / sur les vêtements), relâché → gouttes, braguette qui se ferme. Vessie limitée.
    Victime : notification, gouttes à l'écran, son ; journal (modération).
    Contenu (sons, textures) : pack Workshop « Liberty Paris - Pipi du SDF » (dossier lp_pipi_contenu), généré par
    lp_pipi_sources/generer.py (synthèse) ; braguette (1.0.1) : « Fermeture éclair 2 », La Sonothèque (lasonotheque.fr),
    préparée par lp_pipi_sources/preparer_braguette.py — à créditer dans la description du pack Workshop.
---------------------------------------------------------------------------]]
LPPipi = LPPipi or { Version = "1.0.2" }

AddCSLuaFile("lp_pipi/sh_pipi.lua")
AddCSLuaFile("lp_pipi/cl_pipi.lua")
include("lp_pipi/sh_pipi.lua")
if SERVER then include("lp_pipi/sv_pipi.lua") else include("lp_pipi/cl_pipi.lua") end

