-- oink.industries
-- lua source: addons/ark_jutsu_editor/lua/autorun/sh_jutsu_overrides_loader.lua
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
    util.AddNetworkString("JutsuEditor_RequestData")
    util.AddNetworkString("JutsuEditor_SendData")
    util.AddNetworkString("JutsuEditor_SaveOverride")
end

local OVERRIDE_PATH = "jutsu_overrides/jutsu_overrides.json"

local function ReadOverrides()
    if not file.Exists("jutsu_overrides", "DATA") then
        file.CreateDir("jutsu_overrides")
    end

    if not file.Exists(OVERRIDE_PATH, "DATA") then
        file.Write(OVERRIDE_PATH, "{}")
        return {}
    end

    local raw = file.Read(OVERRIDE_PATH, "DATA")
    if not raw or raw == "" then return {} end

    local tab = util.JSONToTable(raw) or {}
    if type(tab) ~= "table" then return {} end
    return tab
end

JUTSU_OVERRIDES = ReadOverrides()

local function ApplyOverrideToLevel(levelTable, overrideLevel)
    if type(levelTable) ~= "table" or type(overrideLevel) ~= "table" then return end

    for k, v in pairs(overrideLevel) do

        local t = type(v)
        if t == "number" or t == "boolean" or t == "string" then
            levelTable[k] = v
        end
    end
end

local function ApplyAllOverrides()
    local overrides = JUTSU_OVERRIDES

    if JUTSU_SKILL_TREES then
        for nature, jutsus in pairs(JUTSU_SKILL_TREES) do
            for jutsuId, data in pairs(jutsus) do
                local key = "jutsu:" .. jutsuId
                local o = overrides[key]
                if o and data.levels then
                    for lvlStr, oLvl in pairs(o) do
                        local lvl = tonumber(lvlStr)
                        if lvl and data.levels[lvl] then
                            ApplyOverrideToLevel(data.levels[lvl], oLvl)
                        end
                    end
                end
            end
        end
    end

    if SUB_JUTSU_TREE then
        for jutsuId, data in pairs(SUB_JUTSU_TREE) do
            local key = "sub:" .. jutsuId
            local o = overrides[key]
            if o and data.levels then
                for lvlStr, oLvl in pairs(o) do
                    local lvl = tonumber(lvlStr)
                    if lvl and data.levels[lvl] then
                        ApplyOverrideToLevel(data.levels[lvl], oLvl)
                    end
                end
            end
        end
    end

    if ARK_CLANS then
        for clanName, clanData in pairs(ARK_CLANS) do
            if type(clanData) == "table" and type(clanData.jutsu_tree) == "table" then
                for jutsuId, data in pairs(clanData.jutsu_tree) do
                    local key = "clan:" .. clanName .. ":" .. jutsuId
                    local o = overrides[key]
                    if o and data.levels then
                        for lvlStr, oLvl in pairs(o) do
                            local lvl = tonumber(lvlStr)
                            if lvl and data.levels[lvl] then
                                ApplyOverrideToLevel(data.levels[lvl], oLvl)
                            end
                        end
                    end
                end
            end
        end
    end
end

hook.Add("Initialize", "JutsuOverrides_ApplyOnInit", function()
    JUTSU_OVERRIDES = ReadOverrides()
    ApplyAllOverrides()
end)

function JUTSU_ReapplyOverrides()
    JUTSU_OVERRIDES = ReadOverrides()
    ApplyAllOverrides()
end

