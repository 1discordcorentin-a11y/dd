-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/autorun/lbdh_spawnmenu_loader.lua
--[[ LBDH — Menu Q (spawnmenu) refait, style LimuleLib v3 (choix du 07/11 : disposition B « Le comptoir »).
     Remplace l'affichage du menu Sandbox par un panneau LBDH : onglets (Props, Addons, Entités, Véhicules,
     Armes, PNJ selon SAM, Réglages), arbre des catégories du catalogue pack-chantier-lbdh, grille de vignettes
     refaites en 128 px, favoris et récents, compteur de props, « Poser devant moi », catégories réservées à
     certains postes, et la colonne des outils du toolgun avec leurs panneaux d'options.
     Le menu GMod reste en place, caché : convar client lbdh_spawnmenu_classique 1 pour le retrouver.
     ÉTEINT par défaut depuis le 08/11 (« laisse l'original ») : convar serveur lbdh_spawnmenu_actif 1 pour
     l'allumer (server.cfg), sinon tout le monde a le menu Q de GMod.
     Les données (catalogue lbdh_pack/data_0X.lua), les droits (SAM, DarkRP) et les limites (limule_propslimit)
     ne changent pas : seule l'interface est refaite.
     Vit dans pack-chantier-lbdh (l'addon qui portait déjà l'onglet Q du catalogue) : un dossier d'addon
     nouveau n'est monté qu'au redémarrage complet du serveur, un fichier nouveau dans un addon monté l'est
     au changement de carte.
     10/11 : interface refaite avec les composants et les primitives de LimuleLib v3 (LimuleUIButton,
     LimuleUIIconButton, LimuleUIEntry, LimuleUIScroll, LimuleUIGrid, UI.RoundRect, UI.DrawIcon, UI.TextMid…).
     Sans la lib v3, le menu LBDH ne s'ouvre pas : c'est le menu Q de GMod qui s'ouvre. Mêmes fichiers, mêmes
     convars, même message réseau (lbdh_sm_limite), même commande (lbdh_sm_poser). ]]--

LBDH_SpawnMenu = LBDH_SpawnMenu or {}
local SM = LBDH_SpawnMenu

SM.Dossier = "lbdh_spawnmenu/"
SM.FichiersClient = {
    "cl_theme.lua",
    "cl_icones.lua",
    "cl_donnees.lua",
    "cl_tuiles.lua",
    "cl_arbre.lua",
    "cl_staff.lua",
    "cl_outils.lua",
    "cl_menu.lua",
}

include(SM.Dossier .. "sh_config.lua")

if SERVER then
    AddCSLuaFile(SM.Dossier .. "sh_config.lua")
    for _, f in ipairs(SM.FichiersClient) do
        AddCSLuaFile(SM.Dossier .. f)
    end
    include(SM.Dossier .. "sv_spawnmenu.lua")
else
    for _, f in ipairs(SM.FichiersClient) do
        include(SM.Dossier .. f)
    end
end

