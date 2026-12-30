-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/sh_hdv_config.lua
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

ArkHDV = ArkHDV or {}

ArkHDV.Config = {

    TAX_RATE       = 0.10,
    MIN_PRICE      = 100,
    MAX_PRICE      = 10000000,
    -- 0 = AUCUNE limite d'annonces actives (14/08/2026).
    -- Le plafond de 4 genait surtout les joueurs qui vident un stock : ils
    -- devaient attendre une vente pour reposter. Mettre un tres grand nombre
    -- aurait marche, mais 0 dit ce qu'on veut vraiment — « pas de limite » —
    -- au lieu de laisser croire a un seuil qu'on n'atteindra jamais.
    MAX_LISTINGS   = 0,
    -- 25 (au lieu de 50) : garantit <2.5KB par page envoyee (l'encodage binaire
    -- compact reste) — 50 listings pouvaient atteindre ~5KB = fragmentation UDP.
    ITEMS_PER_PAGE = 25,

    EXPIRATION_ENABLED        = true,
    EXPIRATION_DURATION       = 7 * 24 * 3600,
    EXPIRATION_CHECK_INTERVAL = 300,

    HISTORY_ENABLED    = true,
    HISTORY_PER_PAGE   = 20,

    FAVORITES_ENABLED  = true,
    MAX_FAVORITES      = 50,

    ALERTS_ENABLED     = true,

    MARKET_STATS_ENABLED = true,
    STATS_PERIOD         = 7 * 24 * 3600,

    COLLECT_ALL_ENABLED = true,

    LOG_ENABLED        = true,

    TOOLTIP_ENABLED    = true,

    PREVIEW_ENABLED    = true,
    PREVIEW_DURATION   = 20,
}

ArkHDV.HDV_TABLE = "ark_hdv"

ArkHDV.Categories = {
    { id = "all",          label = "Tout" },
    { id = "armes",        label = "Armes" },
    { id = "armures",      label = "Armures" },
    { id = "accessoires",  label = "Accessoires" },
    { id = "consommables", label = "Consommables" },
    { id = "divers",       label = "Divers" },
}

function ArkHDV.GetItemCategory(itemID)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg then return "divers" end

    if cfg.isSword or cfg.equipable == "arme" then
        return "armes"
    end

    if cfg.equipable and (cfg.equipable == "haut" or cfg.equipable == "bas"
        or cfg.equipable == "gants" or cfg.equipable == "bottes"
        or cfg.equipable == "vetement") then
        return "armures"
    end

    if cfg.equipable and (cfg.equipable == "masque" or cfg.equipable == "collier"
        or cfg.equipable == "bague" or cfg.equipable == "chapeau"
        or cfg.equipable == "sac_a_dos" or cfg.equipable == "pet"
        or cfg.equipable == "animal") then
        return "accessoires"
    end

    if cfg.consommable then
        return "consommables"
    end

    return "divers"
end

ArkHDV.SortModes = {
    { id = "price_asc",  label = "Prix croissant",   sql = "price ASC" },
    { id = "price_desc", label = "Prix decroissant",  sql = "price DESC" },
    { id = "date_desc",  label = "Plus recent",       sql = "created_at DESC" },
    { id = "date_asc",   label = "Plus ancien",       sql = "created_at ASC" },
}

function ArkHDV.GetSortSQL(sortID)
    for _, mode in ipairs(ArkHDV.SortModes) do
        if mode.id == sortID then return mode.sql end
    end
    return "created_at DESC"
end

ArkHDV.RarityColors = {
    commun     = Color(180, 180, 180),
    rare       = Color(70, 130, 255),
    epique     = Color(180, 70, 255),
    legendaire = Color(255, 200, 0),
}

function ArkHDV.FormatPrice(amount)
    local formatted = tostring(amount)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1 %2")
        if k == 0 then break end
    end
    return formatted
end

function ArkHDV.FormatDate(timestamp)
    return os.date("%d/%m/%Y %H:%M", timestamp)
end

function ArkHDV.FormatTimeAgo(timestamp)
    local diff = os.time() - timestamp
    if diff < 60 then return "A l'instant"
    elseif diff < 3600 then return math.floor(diff / 60) .. " min"
    elseif diff < 86400 then return math.floor(diff / 3600) .. "h"
    else return math.floor(diff / 86400) .. "j" end
end

function ArkHDV.FormatTimeRemaining(seconds)
    if seconds <= 0 then return "Expire" end
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    if days > 0 then return days .. "j " .. hours .. "h"
    elseif hours > 0 then return hours .. "h " .. mins .. "min"
    else return mins .. "min" end
end

