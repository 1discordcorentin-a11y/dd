-- oink.industries
-- lua source: addons/ark_accessories/lua/autorun/sh_ark_precharge_accessoires.lua
-- Prechargement des accessoires pendant l'ecran de selection (cl_accessories.lua, ArkAcc_Prechargement).
-- ACTIVE par defaut (demande de Slayn, 22/11/2026). Coupe-circuit : console serveur `ark_precharge_accessoires 0`.
-- Replique, jamais archive : revient a 1 au redemarrage.
CreateConVar("ark_precharge_accessoires", "1", FCVAR_REPLICATED,
    "1 = a la connexion, charge les accessoires portes pendant l'ecran de selection (moins d'a-coups en jeu)", 0, 1)

