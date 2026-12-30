-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/ark_kekkei_genkai_init.lua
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

local function log(message)
    print(("[KEKKEI GENKAI] %s"):format(message))
end

log("Initialisation de l'addon Kekkei Genkai...")

local KGFiles = {
    { path = "config/sh_kekkei_genkai_config.lua", realm = "shared" },
    -- La prononciation japonaise des familles, pour l'annonce vocale. Donnee
    -- pure : elle vient apres la config, qui porte les raretes qu'elle lit.
    -- La conversion romaji -> katakana, dont la table des KG se sert en repli.
    -- Elle vient AVANT elle : `ARK_KG_Katakana` l'appelle.
    { path = "config/sh_kg_romaji.lua", realm = "shared" },
    { path = "config/sh_kg_katakana.lua", realm = "shared" },
    { path = "config/sv_kekkei_genkai_config.lua", realm = "server" },
    { path = "server/sv_kekkei_genkai_db.lua", realm = "server" },
    { path = "server/sv_kekkei_genkai.lua", realm = "server" },
    { path = "client/cl_kekkei_genkai.lua", realm = "client" },
    { path = "client/cl_kg_fx.lua", realm = "client" },
    { path = "ui/cl_kekkei_genkai_ui.lua", realm = "client" },
}

local function loadFile(f)
    local p, r = f.path, f.realm

    if r == "shared" then
        if SERVER then AddCSLuaFile(p) end
        include(p)

    elseif r == "client" then
        if SERVER then
            AddCSLuaFile(p)
        else
            include(p)
        end

    elseif r == "server" then
        if SERVER then include(p) end
    end

    log(("Chargé : [%s] %s"):format(r, p))
end

if SERVER then
    util.AddNetworkString("Ark_KG_SyncFull")
    util.AddNetworkString("Ark_KG_UpdateSingleJutsu")
    util.AddNetworkString("Ark_KG_UpgradeJutsu")
    util.AddNetworkString("Ark_KG_RequestSync")
end

for i = 1, #KGFiles do
    loadFile(KGFiles[i])
end

log("Addon Kekkei Genkai initialisé avec succès.")

