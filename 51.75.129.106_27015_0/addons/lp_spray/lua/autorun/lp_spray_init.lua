-- oink.industries
-- lua source: addons/lp_spray/lua/autorun/lp_spray_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_spray 1.1.0 (27/11/2026) — encadrement de l'addon Workshop « [SANDBOX] Spray Paint Can »
    (3840542346, di3g12). Le code de l'addon n'est PAS modifié : à Initialize, lp_spray remplace son stockage de la
    peinture (serveur et client) par le sien, qui ajoute :
      - effacement automatique des tags au bout de Config.Duree (5 min) ;
      - plafond global et par joueur (au lieu de 40 000 points sans limite par joueur) ;
      - aveuglement et dégâts au visage désactivés ;
      - le chiffon de la bombe (clic droit) efface les tags (1.1.0) ;
      - log F6 (lp_core / lp_moderation) quand un joueur commence un tag ;
      - bombes et chiffon impossibles à faire apparaître (menu Q) hors superadmin : la bombe se vend à la supérette.
    Dépendances : l'addon Workshop 3840542346 (sinon lp_spray ne fait rien) ; facultatives : lp_core (logs), DarkRP (notifications).
---------------------------------------------------------------------------]]
LPSpray = LPSpray or {}
LPSpray.Version = "1.1.1"

AddCSLuaFile("lp_spray/sh_config.lua")
AddCSLuaFile("lp_spray/cl_spray.lua")
include("lp_spray/sh_config.lua")
if SERVER then include("lp_spray/sv_spray.lua") else include("lp_spray/cl_spray.lua") end

