-- oink.industries
-- lua source: addons/ark_trame/lua/autorun/sh_ark_trame_eveil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not ARK_MATATABI or not ARK_MATATABI.Definir then
    ErrorNoHalt("[ArkMatatabi] mode eveil : noyau absent (sh_ark_matatabi.lua non charge)\n")
    return
end

local function Inclure(f, client)
    local chemin = "ark_trame/eveil/" .. f
    if not file.Exists(chemin, "LUA") then return end
    if SERVER and client then AddCSLuaFile(chemin) end
    if SERVER and f == "cl_eveil.lua" then return end
    if CLIENT and f == "sv_eveil.lua" then return end
    include(chemin)
end

if SERVER then AddCSLuaFile() end
Inclure("sh_eveil.lua", true)
Inclure("sv_eveil.lua", false)
Inclure("cl_eveil.lua", true)

