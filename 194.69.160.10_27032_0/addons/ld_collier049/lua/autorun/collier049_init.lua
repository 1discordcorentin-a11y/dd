-- oink.industries
-- lua source: addons/ld_collier049/lua/autorun/collier049_init.lua
-- Collier de confinement SCP-049 : point d'entrée
COL049 = COL049 or {}

-- Journal d'erreurs : garrysmod/data/collier049_erreurs.txt (pratique pour le support)
local LOG = "collier049_erreurs.txt"
function COL049.LogError(where, err)
    local line = os.date("%H:%M:%S") .. (SERVER and " [SV] " or " [CL] ") .. where .. " : " .. tostring(err) .. "\n"
    file.Append(LOG, line)
    local message = (where .. " : " .. tostring(err)):gsub("[^ -~]", "?")
    ErrorNoHalt("[Collier049] " .. message .. "\n")
end

-- Enveloppe une fonction : une erreur est consignée au lieu de casser le jeu
function COL049.Wrap(where, fn)
    return function(...)
        local r = { pcall(fn, ...) }
        if not r[1] then COL049.LogError(where, r[2]) return end
        return unpack(r, 2)
    end
end

local function Load(path)
    local ok, err = pcall(include, path)
    if not ok then COL049.LogError("chargement " .. path, err) end
end

if SERVER then
    AddCSLuaFile()
    -- Les clients téléchargent les modèles, textures et sons via le Workshop.
    resource.AddWorkshop("3819535385")
    AddCSLuaFile("collier049/sh_config.lua")
    AddCSLuaFile("collier049/sh_shared.lua")
    AddCSLuaFile("collier049/cl_model.lua")
    AddCSLuaFile("collier049/cl_model_vertices_1.lua")
    AddCSLuaFile("collier049/cl_model_vertices_2.lua")
    AddCSLuaFile("collier049/cl_collier.lua")
    Load("collier049/sh_config.lua")
    Load("collier049/sh_shared.lua")
    Load("collier049/sv_collier.lua")
else
    Load("collier049/sh_config.lua")
    Load("collier049/sh_shared.lua")
    Load("collier049/cl_model.lua")
    Load("collier049/cl_collier.lua")
end

