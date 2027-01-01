-- oink.industries
-- lua source: addons/lp_boucliers/lua/lp_boucliers/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_boucliers : configuration (partagé)
    S'appuie sur l'addon payant « Ballistic Shields » (D3G), sans modifier ses fichiers.
---------------------------------------------------------------------------]]
LPBoucliers.Config = {
    -- langue de l'interface de l'addon (English, German, French, …)
    Langue = "French",

    -- coup de bouclier anti-émeute (clic gauche) : dégâts fixes
    DegatsAntiEmeute = 10,

    -- boucliers qui arrêtent les balles (remplace le fichier TFA de l'addon, incompatible avec notre TFA Base) :
    -- une balle dont la trajectoire (du tireur au point d'impact) traverse un de ces boucliers ne fait aucun dégât
    -- au joueur. Anti-émeute (bs_rshield) : non, comme un vrai bouclier en polycarbonate.
    ArretBalles = { bs_hshield = true, bs_dshield = true, bs_shield = true },

    -- noms affichés (sélecteur d'armes, inventaire, fouille)
    Noms = {
        riot_shield = "Bouclier anti-émeute",
        heavy_shield = "Bouclier balistique",
        deployable_shield = "Bouclier déployable",
    },

    -- apparence, par entité de bouclier :
    --   decal    = numéro du matériau « inscription » du modèle (celui que l'addon remplace par sa texture perso) ;
    --   materiau = matériau mis à la place de l'inscription (sinon : inscription effacée) ;
    --   noir     = assombrit tout le bouclier (0 = noir complet, 1 = couleur d'origine).
    Apparence = {
        bs_rshield = { decal = 1, materiau = "lp_boucliers/crs_bande" },   -- anti-émeute transparent (CRS)
        bs_hshield = { decal = 3, noir = 0.12 },                           -- balistique tenu (RAID)
        bs_dshield = { decal = 5, noir = 0.12 },                           -- déployable tenu (RAID)
        bs_shield  = { decal = 6, noir = 0.12 },                           -- déployable posé au sol (RAID)
    },
}

