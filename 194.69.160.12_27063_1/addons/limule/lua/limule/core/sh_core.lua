-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_core.lua
-- Cœur du namespace : rien de métier ici.

Limule = Limule or {}
Limule.Realm = SERVER and "server" or "client"

-- Identifiant d'addon ou de module : minuscules, chiffres, underscore, 32 max.
function Limule.IsValidId(id)
    return isstring(id) and #id <= 32 and string.match(id, "^[a-z][a-z0-9_]*$") ~= nil
end

