-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/shared/00_lang.lua
-- Textes de l'interface.

Limule.Lang("icones", "fr", {
    addon_name = "Icônes du menu Q",
    addon_desc = "Donne une icône à chaque entité et chaque arme du menu Q qui n'en a pas, dessinée à partir de son modèle.",

    cfg = {
        title = "Icônes",
        modeles = "Modèles imposés",
        modeles_desc = "Classe -> modèles : le premier présent sert pour l'icône. Pour une entité dont le modèle n'est pas trouvé tout seul, ou mal choisi.",
        ignorer = "Classes laissées sans icône",
        ignorer_desc = "Une classe par ligne (ex. arc9_doi_k98) : l'addon n'y touche pas.",
        apprendre = "Apprendre les modèles sur la carte",
        apprendre_desc = "Le serveur relève le modèle des entités posées (PNJ, caisses, tables...) et l'envoie aux joueurs pour leurs icônes.",
    },

    set = {
        actif = "Icônes dessinées",
        actif_desc = "Dessine une icône pour les entités et les armes du menu Q qui n'en ont pas.",
    },

    refaire = "Icônes : {n} à redessiner. Rouvre le menu Q.",
})

Limule.Lang("icones", "en", {
    addon_name = "Spawn menu icons",
    addon_desc = "Gives every entity and weapon of the spawn menu that has no icon one, drawn from its model.",

    cfg = {
        title = "Icons",
        modeles = "Forced models",
        modeles_desc = "Class -> models: the first one installed is used for the icon. For an entity whose model is not found on its own, or badly picked.",
        ignorer = "Classes left without icon",
        ignorer_desc = "One class per line (e.g. arc9_doi_k98): the addon leaves it alone.",
        apprendre = "Learn models on the map",
        apprendre_desc = "The server reads the model of placed entities (NPCs, crates, tables...) and sends it to players for their icons.",
    },

    set = {
        actif = "Drawn icons",
        actif_desc = "Draws an icon for spawn menu entities and weapons that have none.",
    },

    refaire = "Icons: {n} to redraw. Reopen the spawn menu.",
})

