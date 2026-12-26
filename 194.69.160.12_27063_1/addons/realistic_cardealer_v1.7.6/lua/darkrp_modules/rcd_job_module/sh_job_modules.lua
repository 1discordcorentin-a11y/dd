-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/darkrp_modules/rcd_job_module/sh_job_modules.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

-- Categorie masquee : le job Cardealer reste defini (les entites RCD Showcase/Printer
-- en dependent via allowed = {TEAM_CARDEALER}) mais n'apparait plus dans le F4.
-- Le F4 mojito n'affiche que les categories listees dans CivilJobCategories / les
-- regiments ; "RCD (masque)" n'y figure pas, donc le job est invisible.
DarkRP.createCategory{
    name = "RCD (masqué)",
    categorises = "jobs",
    startExpanded = false,
    color = Color(158, 38, 228),
    canSee = function(ply) return false end,
    sortOrder = 999,
}

TEAM_CARDEALER = DarkRP.createJob("Cardealer Job", {
    color = Color(158, 38, 228),
    model = {"models/player/odessa.mdl"},
    description = [[ Sell vehicle to other people ! ]],
    weapons = {},
    command = "cardealer",
    max = 1,
    salary = 20,
    admin = 0,
    vote = false,
    category = "RCD (masqué)",
    hasLicense = false
})

-- "Showcase"/"Printer" (rcd_showcase/rcd_printer) SUPPRIMES : le menu F4
-- reellement utilise (mojito_f4) lit DarkRPEntities directement et ne
-- masque une entite que si elle a une config Mojito.F4["Entities"] avec le
-- MEME "cmd" (ici "rcd_showcase"/"rcd_printer", pas "showcase"/"printer").
-- Sans config correspondante, ApplyMojitoEntityRestrictions() saute le
-- patch de canSee -> l'entite reste visible et achetable par TOUT LE MONDE,
-- alors que TEAM_CARDEALER (seul job autorise) est lui-meme un job masque
-- que personne ne peut incarner. Masquer une simple categorie DarkRP
-- (comme au-dessus pour le job) n'a aucun effet ici : mojito ne consulte
-- pas le systeme de categories DarkRP pour son propre menu.
-- La suppression complete est donc la seule facon de les faire disparaitre.

