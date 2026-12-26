-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_v1compat.lua
--[[ LimuleLib v2 — couche de compatibilité API v1 (PARTAGÉ).

     Expose les membres de l'API v1 encore appelés par d'anciens addons LBDH, mappés
     sur leurs équivalents v2. AUCUNE logique métier ici : uniquement des ponts.

     >>> À RETIRER une fois tous les addons portés nativement sur l'API v2. <<<

     Le contenu de JEU v1 (factions, Config de fortifications/logistique, niveaux)
     ne va PAS ici : il vit dans un addon LBDH dédié (la lib reste générique). ]]

LimuleLib = LimuleLib or {}

-- v1 : flag passé à true quand la lib avait fini de charger. La v2 charge en
-- synchrone (tout est prêt avant le code des addons) -> considéré prêt.
if LimuleLib.IsReady == nil then LimuleLib.IsReady = true end

-- v1 : LimuleLib.IsModuleActive(id). v2 : LimuleLib.Module.IsLoaded(id).
function LimuleLib.IsModuleActive(id)
    return LimuleLib.Module ~= nil and LimuleLib.Module.IsLoaded(id) == true
end

-- v1 : table LimuleLib.ActiveModules[id] == true. On la reflète en lecture seule
-- (résolue à l'accès -> toujours à jour, indépendant de l'ordre de chargement).
LimuleLib.ActiveModules = LimuleLib.ActiveModules or setmetatable({}, {
    __index = function(_, id) return LimuleLib.IsModuleActive(id) end,
    __newindex = function() end, -- lecture seule
})

