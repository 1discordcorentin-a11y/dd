-- oink.industries
-- lua source: addons/ark_boutique/lua/autorun/sv_ark_boutique_init.lua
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
    originalPrint(("[ARK BOUTIQUE] %s"):format(message))
end

log("Initialisation de l'addon ArkBoutique...")

local ArkBoutiqueFiles = {
    { path = "ark_boutique/sv_boutique_sql.lua", realm = "server" },
    { path = "ark_boutique/sv_boutique_logic.lua", realm = "server" },
    -- Apres la logique : il complete son registre de livraison (reserve liee
    -- par personnage, mode de liaison, rattrapage).
    { path = "ark_boutique/sv_boutique_liaison.lua", realm = "server" },
    { path = "ark_boutique/sv_boutique_tokens.lua", realm = "server" },
    { path = "ark_boutique/sv_boutique_clothing.lua", realm = "server", requiresInventory = true },
    -- Remise automatique des achats a chaque personnage (14/11/2026).
    { path = "ark_boutique/sv_boutique_auto.lua", realm = "server", requiresInventory = true },
}

local function loadFile(f)
    local p, r = f.path, f.realm

    if r == "shared" then
        include(p)
        if SERVER then AddCSLuaFile(p) end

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

for i = 1, #ArkBoutiqueFiles do
    local f = ArkBoutiqueFiles[i]
    if not f.requiresInventory then
        loadFile(f)
    end
end

timer.Simple(0.5, function()
    local attempts = 0
    local maxAttempts = 10

    local function tryLoadInventoryDependentFiles()
        attempts = attempts + 1

        if ArkInventory and ArkInventory.CountItem then
            log("ArkInventory détecté, chargement des modules dépendants...")
            for i = 1, #ArkBoutiqueFiles do
                local f = ArkBoutiqueFiles[i]
                if f.requiresInventory then
                    loadFile(f)
                end
            end
            log("Addon ArkBoutique initialisé avec succès.")
        elseif attempts < maxAttempts then
            log(string.format("En attente d'ArkInventory... (tentative %d/%d)", attempts, maxAttempts))
            timer.Simple(0.5, tryLoadInventoryDependentFiles)
        else
            log("⚠️ ERREUR: ArkInventory non détecté après " .. maxAttempts .. " tentatives!")
            log("Le système de vêtements boutique ne sera pas disponible.")
        end
    end

    tryLoadInventoryDependentFiles()
end)

