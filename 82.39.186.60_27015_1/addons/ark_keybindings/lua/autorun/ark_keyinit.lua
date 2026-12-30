-- oink.industries
-- lua source: addons/ark_keybindings/lua/autorun/ark_keyinit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local originalPrint = _G.print
local function log(message)
    originalPrint(("[ARK - KEYBINDS] %s"):format(message))
end

log("Initialisation...")

local KeyBindsFiles = {
    { path = "ark_keybinds/sh_keybinds.lua", realm = "shared" },
    { path = "ark_keybinds/cl_keybinds.lua", realm = "client" },
    { path = "ark_keybinds/sv_keybinds.lua", realm = "server" },
}

local function loadFile(f)
    local p, r = f.path, f.realm
    if r == "shared" then
        include(p)
        if SERVER then AddCSLuaFile(p) end
    elseif r == "client" then
        if SERVER then AddCSLuaFile(p) else include(p) end
    elseif r == "server" then
        if SERVER then include(p) end
    end
    log(("Chargé : [%s] %s"):format(r, p))
end

for i = 1, #KeyBindsFiles do
    loadFile(KeyBindsFiles[i])
end

log("Système de key binds initialisé.")

