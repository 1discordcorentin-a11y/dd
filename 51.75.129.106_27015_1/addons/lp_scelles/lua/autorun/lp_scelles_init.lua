-- oink.industries
-- lua source: addons/lp_scelles/lua/autorun/lp_scelles_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : coffre des scellés (police) — 1.0.0 (18/12)
    Un coffre partagé par toute la police : chaque agent en service peut y DÉPOSER une saisie
    (case du sac à dos ou arme tenue en main), personne ne peut la reprendre sauf la Police judiciaire.
    Le coffre (entité lp_scelles_coffre) est posé par le staff (lp_scelles_poser) ; plusieurs coffres sur la
    carte ouvrent le même contenu. Registre des mouvements (dépôts, retraits, destructions) en base.
    Dépend de : lp_core (base, journal), lp_inventaire (sac, objets, (dé)codage), lp_police (agents, PJ), lp_hud (UI).
    Nom choisi après lp_hud / lp_inventaire / lp_police dans l'ordre alphabétique : leurs tables existent déjà ici.
---------------------------------------------------------------------------]]
LPScelles = LPScelles or {}
LPScelles.Version = "1.0.0"

local dossier = "lp_scelles/"
if SERVER then
    AddCSLuaFile(dossier .. "sh_config.lua")
    AddCSLuaFile(dossier .. "sh_scelles.lua")
    AddCSLuaFile(dossier .. "cl_scelles.lua")
    include(dossier .. "sh_config.lua")
    include(dossier .. "sh_scelles.lua")
    if not (LPCore and LPInv and LPInv.Encoder and LPPolice) then
        ErrorNoHalt("[LP:scelles] lp_core, lp_inventaire et lp_police sont nécessaires : coffre des scellés désactivé.\n")
        return
    end
    include(dossier .. "sv_scelles.lua")
else
    include(dossier .. "sh_config.lua")
    include(dossier .. "sh_scelles.lua")
    include(dossier .. "cl_scelles.lua")
end

