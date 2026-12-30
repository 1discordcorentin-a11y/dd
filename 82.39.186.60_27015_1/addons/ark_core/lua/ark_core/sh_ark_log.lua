-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/sh_ark_log.lua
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

if SERVER then
    CreateConVar("ark_log_level", "1", FCVAR_ARCHIVE, "Niveau de log Arkaia (0=off, 1=errors, 2=warnings, 3=debug)")
end

local LEVEL_NAMES = {
    [1] = "ERROR",
    [2] = "WARN",
    [3] = "DEBUG",
}

function ARK_Log(level, tag, msg, ...)
    local maxLevel
    if SERVER then
        local cvar = GetConVar("ark_log_level")
        maxLevel = cvar and cvar:GetInt() or 1
    else
        maxLevel = 1
    end

    if level > maxLevel then return end

    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, msg, ...)
        if ok then msg = formatted end
    end

    local prefix = LEVEL_NAMES[level] or "LOG"
    print(string.format("[ARK][%s][%s] %s", prefix, tag, msg))
end

function ARK_LogError(tag, msg, ...) ARK_Log(1, tag, msg, ...) end
function ARK_LogWarn(tag, msg, ...) ARK_Log(2, tag, msg, ...) end
function ARK_LogDebug(tag, msg, ...) ARK_Log(3, tag, msg, ...) end

