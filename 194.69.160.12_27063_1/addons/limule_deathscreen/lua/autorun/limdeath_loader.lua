-- oink.industries
-- lua source: addons/limule_deathscreen/lua/autorun/limdeath_loader.lua
--[[ limule_deathscreen — chargement shared -> server -> client.

     L'addon ne dépend plus de l'ancienne lib (v2) pour se charger : il démarre tout de suite, sans attendre
     LimuleLib.Ready. L'écran est dessiné avec LimuleLib v3 (Limule.UI), cherchée au moment de dessiner, avec un
     repli en police du jeu (client/cl_deathscreen.lua). Seule la page de réglages en jeu passe encore par
     l'ancienne lib, quand elle est là (shared/sh_serverconfig.lua). ]]--

LimDeath = LimDeath or {}
LimDeath.Config = LimDeath.Config or {}

local ROOT = "limdeath/"

local function filesIn(dir)
    return file.Find(ROOT .. dir .. "/*.lua", "LUA")
end

if SERVER then
    for _, dir in ipairs({ "shared", "client" }) do
        for _, f in ipairs(filesIn(dir)) do
            AddCSLuaFile(ROOT .. dir .. "/" .. f)
        end
    end
end

local function includeDir(dir)
    for _, f in ipairs(filesIn(dir)) do
        include(ROOT .. dir .. "/" .. f)
    end
end

-- Rechargement à chaud : les anciennes tentatives de démarrage attendaient l'ancienne lib.
hook.Remove("LimuleLib.Ready", "LimDeath_Load")
hook.Remove("Initialize", "LimDeath_Load")

includeDir("shared")
includeDir(SERVER and "server" or "client")

MsgC(Color(158, 42, 34),
    "[LimDeath] ecran de mort charge (" .. (SERVER and "serveur" or "client") .. ").\n")

