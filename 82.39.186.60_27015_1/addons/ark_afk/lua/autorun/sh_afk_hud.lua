-- oink.industries
-- lua source: addons/ark_afk/lua/autorun/sh_afk_hud.lua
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
local function log(message) originalPrint(("[ARK - AFK] %s"):format(message)) end

log("Initialisation...")

local AfkFiles = {
    { path = "ark_afk/cl_ark_afk.lua", realm = "client" },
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

for i = 1, #AfkFiles do loadFile(AfkFiles[i]) end

log("Système AFK initialisé.")

