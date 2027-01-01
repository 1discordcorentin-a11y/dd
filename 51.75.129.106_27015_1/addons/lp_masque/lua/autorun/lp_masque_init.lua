-- oink.industries
-- lua source: addons/lp_masque/lua/autorun/lp_masque_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_masque (masque à gaz de la police et du RAID)

    - Touche H (réglable : lp_masque_touche, ou bind <touche> lp_masque) : mettre / enlever le masque.
      Geste de 1,4 s (bras au visage, pas de tir), masque visible sur la tête des autres joueurs.
    - Porté : vue sous le masque (contour, buée, respiration), protection contre le gaz
      (grenades lacrymogènes, Gazeuse : Config.Gaz).
    - Accès : tous les agents en service, police, commissaires et RAID (Config.Corps / Config.Specialites).
    - Outils superadmin : lp_masque_reglage (placement par modèle), lp_masque_diag (dégâts reçus).
    - Diagnostic client : lp_masque_info (modèle, placement), lp_masque_effets (effets du gaz coupés).

    Dépendances : DarkRP, lp_police (agents, spécialités). Facultatives : lp_reddition (entrave), lp_core.
    Contenu : pack Workshop « Liberty Paris - Masque à gaz » (modèle, vue, sons). Sans lui, pas de
    masque visible ni de vue dessinée, mais la protection fonctionne.
---------------------------------------------------------------------------]]
LPMasque = LPMasque or {}
LPMasque.Version = "1.0.4"

local base = "lp_masque/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_masque.lua")
AddCSLuaFile(base .. "sh_gaz.lua")
AddCSLuaFile(base .. "cl_modele.lua")
AddCSLuaFile(base .. "cl_vue.lua")
AddCSLuaFile(base .. "cl_reglage.lua")

include(base .. "sh_config.lua")
include(base .. "sh_masque.lua")
include(base .. "sh_gaz.lua")

if SERVER then
    include(base .. "sv_masque.lua")
else
    include(base .. "cl_modele.lua")
    include(base .. "cl_vue.lua")
    include(base .. "cl_reglage.lua")
end

