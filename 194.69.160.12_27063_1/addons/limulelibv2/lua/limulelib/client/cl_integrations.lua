-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_integrations.lua
--[[ LimuleLib v2 — intégrations tierces détectées (affichage lecture seule dans
     l'onglet LimuleLib du menu). Chaque entrée = un addon tiers avec lequel la lib
     (ou ses addons) interagit ; `detect()` dit s'il est présent. CLIENT.

     Un addon peut ajouter la sienne : LimuleLib.RegisterIntegration("Nom", function() return ... end) ]]

if not CLIENT then return end
LimuleLib = LimuleLib or {}
LimuleLib.Integrations = LimuleLib.Integrations or {}

function LimuleLib.RegisterIntegration(name, detect)
    if not isstring(name) or not isfunction(detect) then return end
    for _, it in ipairs(LimuleLib.Integrations) do
        if it.name == name then it.detect = detect return end
    end
    LimuleLib.Integrations[#LimuleLib.Integrations + 1] = { name = name, detect = detect }
end

-- Intégrations connues (globals testés dans le code v2 lib + addons).
local builtin = {
    { "DarkRP",          function() return DarkRP ~= nil end },
    { "TFA Base",        function() return istable(TFA) end },
    { "Gredwitch Base",  function() return istable(gred) end },
    { "Simfphys",        function() return istable(simfphys) end },
    { "ARC9",            function() return istable(ARC9) end },
    { "Mojito",          function() return istable(Mojito) end },
    { "PAC3",            function() return pac ~= nil end },
    { "SAM",             function() return sam ~= nil end },
    { "MySQL (mysqloo)", function() return mysqloo ~= nil end },
}
for _, b in ipairs(builtin) do LimuleLib.RegisterIntegration(b[1], b[2]) end

