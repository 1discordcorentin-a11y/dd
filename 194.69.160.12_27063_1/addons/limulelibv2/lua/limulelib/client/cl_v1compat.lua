-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_v1compat.lua
--[[ LimuleLib v2 — couche de compatibilité API v1 (CLIENT). Cf. sh_v1compat.lua.
     >>> À RETIRER une fois les addons portés nativement sur l'API v2. <<< ]]

if not CLIENT then return end
LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

-- v1 : LimuleLib.UI.GetBindKey = alias de GetInputName. Résolu à l'appel pour ne pas
-- dépendre de l'ordre de chargement (le toolkit UI définit GetInputName).
function LimuleLib.UI.GetBindKey(...)
    if LimuleLib.UI.GetInputName then return LimuleLib.UI.GetInputName(...) end
end

