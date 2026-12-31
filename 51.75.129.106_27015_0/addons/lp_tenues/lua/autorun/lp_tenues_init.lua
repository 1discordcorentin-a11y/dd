-- oink.industries
-- lua source: addons/lp_tenues/lua/autorun/lp_tenues_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_tenues (bodygroups et skins des personnages)

    - En jeu : menu C « Changer de vêtements » (gratuit, partout, petit délai).
    - À la création du personnage : étape « Tenue » (lp_personnages).
    - Armoires / vestiaires posés par le staff : civil, pompier, RAID, police (sh_armoires.lua).
    - Les bodygroups proposés sont lus directement sur le modèle : aucun
      relevé à maintenir. Les noms affichés et les groupes à cacher se règlent
      dans sh_config.lua.
    - Sauvegarde : colonnes skin / bodygroups de lp_personnages (format « id=val;… »).
    - Le serveur n'applique que des groupes existants, visibles et dans les
      bornes du modèle porté (aucune confiance dans le client).
    Dépendances : lp_core, lp_personnages ; lp_hud pour la fenêtre en jeu.
    Le nom du dossier assure le chargement après lp_hud et lp_personnages.
---------------------------------------------------------------------------]]
LPTenues = LPTenues or {}
LPTenues.Version = "1.6.5"   -- 26/12 : tenue modulable de la police : grade et écusson choisis par le joueur, plus rien d'automatique ni de réservé (1.6.4, écusson au choix avec réservés, remplacée) ; 1.6.3 : vestiaire des pompiers réduit à « Nouvelle tenue » et « Cérémonie » ; 1.6.2 : vestiaire de police réduit à la « Tenue modulable » et aux tenues BAC (autres groupes retirés, tenue par défaut), nom trop long coupé dans l'éditeur ; 1.6.0, 25/12 : nouvelles tenues pompiers (BSPP) et police (tenue modulable du pack pn_tenues, grade et écusson automatiques) ; 1.5.2, 16/12 : groupe « Police judiciaire » au vestiaire de police (spécialité pj) ; 1.5.1, 08/12 : zoom sur le personnage dans l'aperçu des vestiaires

local base = "lp_tenues/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_tenues.lua")
AddCSLuaFile(base .. "sh_armoires.lua")
AddCSLuaFile(base .. "sh_pn.lua")
AddCSLuaFile(base .. "cl_armoire.lua")
AddCSLuaFile(base .. "cl_editeur.lua")
AddCSLuaFile(base .. "cl_tenues.lua")
include(base .. "sh_config.lua")
include(base .. "sh_tenues.lua")
include(base .. "sh_armoires.lua")
include(base .. "sh_pn.lua")                   -- 1.6.0 : tenue modulable de la Police nationale (pack pn_tenues)

if SERVER then
    include(base .. "sv_tenues.lua")
    include(base .. "sv_armoires.lua")
    include(base .. "sv_favoris.lua")          -- 1.5.0 : tenues enregistrées
    include(base .. "sv_pn.lua")               -- 1.6.0
else
    include(base .. "cl_editeur.lua")
    include(base .. "cl_tenues.lua")
    include(base .. "cl_armoire.lua")
end

