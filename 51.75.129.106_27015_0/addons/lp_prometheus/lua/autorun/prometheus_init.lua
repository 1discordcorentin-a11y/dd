-- oink.industries
-- lua source: addons/lp_prometheus/lua/autorun/prometheus_init.lua
if CLIENT then
    if file.Exists("prometheus/cl_init.lua", "LUA") then
        include("prometheus/cl_init.lua")
    end
    return
end

local entree = "prometheus/init.lua"
local function charger()
    include(entree)
end

local function verifier()
    if (file.Size(entree, "LUA") or -1) <= 0 then return entree end
end

-- Réessayer avant Initialize, sans exécuter deux fois les modules déjà chargés.
local id = "lp_prometheus.VerifierFichiers"
local function demarrer(dernierEssai)
    hook.Remove("PostGamemodeLoaded", id)
    local manquants = verifier()
    if manquants then
        if not dernierEssai then
            hook.Add("PostGamemodeLoaded", id, function() demarrer(true) end)
            return
        end
        ErrorNoHalt("[lp_prometheus] Chargement annulé. Fichiers absents ou vides dans addons/lp_prometheus/lua/ : "
            .. manquants .. ". Restaurer les fichiers et redémarrer.\n")
        return
    end
    charger()
end

demarrer(GAMEMODE ~= nil)

