-- oink.industries
-- lua source: addons/lp_scelles/lua/lp_scelles/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_scelles : réglages
---------------------------------------------------------------------------]]
LPScelles.Config = {
    Nom = "Scellés judiciaires",

    -- modèle du coffre (pack de contenu lp_scelles_contenu, Workshop) ; s'il manque : armoire HL2
    Modele = "models/lp_scelles/coffre_scelles.mdl",
    ModeleSecours = "models/props_wasteland/controlroom_storagecloset001a.mdl",
    Workshop = "",              -- identifiant Workshop du pack de contenu (resource.AddWorkshop) ; "" = rien

    Cases = 60,                 -- capacité totale (une saisie par case, jamais regroupée : on garde qui l'a déposée)
    Distance = 120,             -- distance maximale pour utiliser le coffre (unités)

    -- le contenu est commun à toute la ville (toutes cartes, tous les coffres posés)
    Conteneur = "scelles:general",

    -- armes de service (dotation, armes du métier) : jamais déposées aux scellés
    ArmesDeService = false,

    Registre = 30,              -- nombre de mouvements gardés en mémoire et affichés dans la fenêtre
}

