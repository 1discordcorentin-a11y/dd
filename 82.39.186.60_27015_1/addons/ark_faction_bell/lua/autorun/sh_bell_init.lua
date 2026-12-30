-- oink.industries
-- lua source: addons/ark_faction_bell/lua/autorun/sh_bell_init.lua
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
    print(string.format("[Arkaïa Bell] %s", message))
end

log("Initializing...")

-- ── Config PARTAGÉE (client + serveur) ─────────────────────────────────────
-- Liste ordonnée des grades + labels : l'UI client l'utilise pour les chips de
-- ciblage, le serveur pour VALIDER les grades cibles reçus (anti-triche).
ARK_BELL_GRADES = {
    { key = "genin",            label = "Genin" },
    { key = "genin_confirme",   label = "Genin Confirmé" },
    { key = "chunin",           label = "Chunin" },
    { key = "kakunin",          label = "Kakunin" },
    { key = "tokubetsu_jonin",  label = "Tokubetsu Jonin" },
    { key = "jonin",            label = "Jonin" },
    { key = "commandant_jonin", label = "Commandant Jonin" },
    { key = "kage",             label = "Kage" },
    { key = "sannin",           label = "Sannin" },
}
ARK_BELL_GRADE_LABEL = {}
ARK_BELL_GRADE_VALID = {}
for _, g in ipairs(ARK_BELL_GRADES) do
    ARK_BELL_GRADE_LABEL[g.key] = g.label
    ARK_BELL_GRADE_VALID[g.key]  = true
end

-- Grades "chefs de village" autorisés à gérer les catégories (le staff l'est
-- aussi via un check séparé). Modifiable.
ARK_BELL_MANAGER_GRADES = {
    kage = true,
    commandant_jonin = true,
}

-- Limites (sécurité)
ARK_BELL_MAX_CATEGORIES   = 25     -- par faction
ARK_BELL_MAX_CAT_MEMBERS  = 64     -- par catégorie
ARK_BELL_MAX_CAT_NAME_LEN = 28

local BellFiles = {

    { path = "autorun/server/sv_bell_init.lua", realm = "server" },
    { path = "ark_bell/sv_bell_interserver.lua", realm = "server" },
    { path = "ark_bell/sv_bell_categories.lua", realm = "server" },
    { path = "ark_bell/sv_bell_logic.lua", realm = "server" },

    { path = "autorun/client/cl_bell_ui.lua", realm = "client" },
    { path = "ark_bell/cl_bell_categories.lua", realm = "client" },
    { path = "ark_bell/cl_bell_display.lua", realm = "client" },
}

local function loadFile(file)
    if file.realm == "shared" then
        include(file.path)
        if SERVER then AddCSLuaFile(file.path) end
    elseif file.realm == "client" then
        if SERVER then
            AddCSLuaFile(file.path)
        else
            include(file.path)
        end
    elseif file.realm == "server" and SERVER then
        include(file.path)
    end

    log(string.format("Loaded: [%s] %s", file.realm, file.path))
end

for _, file in ipairs(BellFiles) do
    loadFile(file)
end

log("Addon initialized successfully.")

