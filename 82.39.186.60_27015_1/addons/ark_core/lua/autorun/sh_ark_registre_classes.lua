-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_registre_classes.lua
-- Registre des classes (cl_000_ark_registre_classes.lua) : coupe-circuit serveur, replique, jamais archive
-- (secours de session, OPTIMISATION.md §8 bis). 0 = ents.FindByClass du moteur chez tous les joueurs.
CreateConVar("ark_registre_classes_serveur", "1", FCVAR_REPLICATED,
    "Registre des classes cote client pour ents.FindByClass (0 = parcours du moteur, secours)", 0, 1)

