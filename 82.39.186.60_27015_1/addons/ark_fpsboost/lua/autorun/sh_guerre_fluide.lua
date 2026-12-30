-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/sh_guerre_fluide.lua
-- Guerre fluide : coupe-circuit serveur (replique, jamais archive : un secours de session, OPTIMISATION.md §8 bis).
-- Le regulateur lui-meme est client : autorun/client/cl_guerre_fluide.lua.
CreateConVar("ark_guerre_fluide_serveur", "1", FCVAR_REPLICATED,
    "Guerre fluide : 0 = aucun allegement automatique chez les joueurs (secours de session)", 0, 1)

