-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/sh_chargeur.lua
-- ============================================================================
--  MENU STAFF ARKAIA — ordre de chargement
--
--  sh_config        réglages (touche, rangs de secours, valeurs des sélecteurs)
--  sh_permissions   « qui peut quoi » : SAM si présent, sinon rangs de secours
--  sh_actions       la liste des actions (libellé, icône, permission, cible, valeurs)
--  sv_branchements  le SEUL fichier qui appelle les systèmes du serveur (SAM, KO, faim,
--                   argent, inventaire, tickets, terrains, coffres) : à relire à l'intégration
--  sv_actions       ce que fait chaque action côté serveur
--  sv_reseau        les net messages, tous contrôlés à la source
--  cl_menu          moteur du menu (dessin, clavier, saisie)
--  cl_sam           les commandes SAM en français, lancées comme le menu SAM
--  cl_ecrans        les écrans (accueil, joueurs, fiche, reports…)
--  cl_contexte      clic droit sur un joueur dans le menu C
--  cl_contexte_entrees  les entrées de ce clic droit
--  cl_ouverture     la touche qui ouvre le menu
-- ============================================================================

ARK_MS = ARK_MS or {}
local DOSSIER = "ark_menu_staff/"

local FICHIERS = {
    { "sh_config.lua", "sh" },
    { "sh_permissions.lua", "sh" },
    { "sh_actions.lua", "sh" },
    { "sv_branchements.lua", "sv" },
    { "sv_actions.lua", "sv" },
    { "sv_reseau.lua", "sv" },
    { "cl_menu.lua", "cl" },
    { "cl_sam.lua", "cl" },
    { "cl_ecrans.lua", "cl" },
    { "cl_contexte.lua", "cl" },
    { "cl_contexte_entrees.lua", "cl" },
    { "cl_ouverture.lua", "cl" },
}

for _, f in ipairs(FICHIERS) do
    local chemin, cote = DOSSIER .. f[1], f[2]
    if SERVER then
        if cote ~= "sv" then AddCSLuaFile(chemin) end
        if cote ~= "cl" then include(chemin) end
    else
        if cote ~= "sv" then include(chemin) end
    end
end

-- Logo et filigrane de la bannière : materials/slayn/arkaia/arkaia_menustaff/*.png, à publier dans l'item
-- Workshop 1. Tant qu'ils manquent chez un joueur, la bannière écrit « ARKAIA » en Chinese Rocks.

