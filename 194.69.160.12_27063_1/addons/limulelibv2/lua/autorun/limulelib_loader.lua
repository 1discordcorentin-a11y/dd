-- oink.industries
-- lua source: addons/limulelibv2/lua/autorun/limulelib_loader.lua
--[[---------------------------------------------------------------------------
    LimuleLib v2 — Chargeur
    Auto-scan de lua/limulelib/ ; le réalm est déduit du préfixe de fichier :
        sv_  -> serveur uniquement
        cl_  -> envoyé au client + exécuté côté client
        sh_  -> partagé (les deux)
    Les fichiers sensibles à l'ordre sont listés dans `priority` (chargés d'abord).
    Les modules (limulelib/modules/<id>/) sont chargés après le coeur.
-----------------------------------------------------------------------------]]

LimuleLib = LimuleLib or {}
LimuleLib.Version = "2.1.0"
LimuleLib.Loaded = false

local ROOT = "limulelib"

-- Inclut un fichier selon le réalm déduit de son préfixe.
-- Exposé pour le chargeur de modules (sh_modules).
function LimuleLib.IncludeRealm(path)
    local prefix = string.sub(string.GetFileFromFilename(path), 1, 3)
    if prefix == "sv_" then
        if SERVER then include(path) end
    elseif prefix == "cl_" then
        if SERVER then AddCSLuaFile(path) else include(path) end
    else -- sh_ (ou autre) = partagé
        if SERVER then AddCSLuaFile(path) end
        include(path)
    end
end

local loaded = {}

local function loadFile(path)
    if loaded[path] then return end
    loaded[path] = true
    -- Isolé dès que SafeCall est dispo (chargé en 2e via priority) : un fichier
    -- cœur qui plante est remonté proprement sans tuer tout le chargement.
    if LimuleLib.SafeCall then
        LimuleLib.SafeCall("load:" .. path, LimuleLib.IncludeRealm, path)
    else
        LimuleLib.IncludeRealm(path) -- avant que sh_debug soit chargé
    end
end

local function loadDir(dir)
    local files, dirs = file.Find(dir .. "/*", "LUA")
    for _, f in ipairs(files) do
        if string.GetExtensionFromFilename(f) == "lua" then
            loadFile(dir .. "/" .. f)
        end
    end
    for _, d in ipairs(dirs) do
        loadDir(dir .. "/" .. d)
    end
end

-- 1) Bootstrap ordonné (namespace, debug, base UI : scale/theme/fonts/draw)
local priority = {
    "shared/sh_core.lua",
    "shared/sh_debug.lua",
    "server/sv_license.lua", -- verification de licence (serveur, charge tot, non desactivable)
    "shared/sh_streamnet.lua", -- vendored (ChrononLabs-StreamNet) ; avant ServerConfig
    "client/ui/cl_scale.lua",
    "client/ui/cl_theme.lua",
    "client/ui/cl_fonts.lua",
    "client/ui/cl_draw.lua",
    "client/ui/cl_input.lua",
}
for _, rel in ipairs(priority) do
    local path = ROOT .. "/" .. rel
    if file.Exists(path, "LUA") then loadFile(path) end
end

-- 2) Auto-scan du coeur, réalm par réalm (shared avant client).
--    modules/ est volontairement exclu : il est géré à l'étape 3.
for _, sub in ipairs({ "shared", "server", "client" }) do
    loadDir(ROOT .. "/" .. sub)
end

-- 3) Modules (limulelib/modules/<id>/), chargés après le coeur.
if LimuleLib.Module and LimuleLib.Module.LoadAll then
    LimuleLib.Module.LoadAll()
end

LimuleLib.Loaded = true
MsgC(Color(210, 160, 50), "[LimuleLib] v" .. LimuleLib.Version .. " chargee.\n")

-- Signale aux addons dépendants que la lib est prête (isolé : le handler d'un
-- addon qui plante ne remonte pas jusqu'ici).
LimuleLib.SafeCall("ready-hook", hook.Run, "LimuleLib.Ready")

