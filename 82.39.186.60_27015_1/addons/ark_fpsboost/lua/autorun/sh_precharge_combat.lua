-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/sh_precharge_combat.lua
-- Prechargement des modeles du combat pendant l'ecran de selection (client/cl_precharge_combat.lua).
-- ACTIVE par defaut (23/11/2026). Coupe-circuit : console serveur `ark_precharge_combat 0`.
-- Replique, jamais archive : revient a 1 au redemarrage.
CreateConVar("ark_precharge_combat", "1", FCVAR_REPLICATED,
    "1 = a la connexion, charge les modeles des techniques pendant l'ecran de selection (moins de gels au premier lancer)", 0, 1)

