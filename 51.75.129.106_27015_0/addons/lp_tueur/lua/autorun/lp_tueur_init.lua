-- oink.industries
-- lua source: addons/lp_tueur/lua/autorun/lp_tueur_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : tueur à gages (lp_tueur) — 29/10/2026
    Métier « Tueur à gages » (jobs.lua) + appli « Contrats » du téléphone :
      - n'importe qui commande un contrat : nom de la cible (tapé), raison, prix ;
      - le prix est retiré en liquide à la commande (bloqué), versé au tueur quand il tue la cible, remboursé sinon ;
      - le client reste anonyme pour le tueur ; à l'acceptation, le tueur reçoit la position de la cible à cet instant.
    Conception : claude/conception_tueur.md. Dépend de : lp_core (base), lp_personnages (personnages), lp_telephone (appli).
---------------------------------------------------------------------------]]
LPTueur = LPTueur or {}
LPTueur.Version = "1.0.0"

local d = "lp_tueur/"
AddCSLuaFile(d .. "sh_config.lua")
AddCSLuaFile(d .. "cl_appli.lua")
include(d .. "sh_config.lua")

if SERVER then
    if not LPCore then
        ErrorNoHalt("[LP:tueur] lp_core est introuvable : installe l'addon lp_core.\n")
        return
    end
    include(d .. "sv_contrats.lua")
    include(d .. "sv_reseau.lua")
else
    include(d .. "cl_appli.lua")
end

