-- oink.industries
-- lua source: addons/ark_shop/lua/ark_vetements/cl_shop_restrictions.lua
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

if SERVER then return end

ARK_ShopRestrictions = ARK_ShopRestrictions or {}
ARK_ShopRestrictions.Data = ARK_ShopRestrictions.Data or {}
ARK_ShopRestrictions.OriginalEquipable = ARK_ShopRestrictions.OriginalEquipable or {}

local VALID_CATEGORIES = {
    animal = true, arme = true, bague = true, bas = true, bottes = true,
    collier = true, gants = true, haut = true, kunai = true, pet = true,
    vetement = true, masque = true, accessoire = true,
}

local function ApplyOne(itemID)
    if not ArkItemConfig or not ArkItemConfig[itemID] then return end
    local cfg = ArkItemConfig[itemID]
    local r = ARK_ShopRestrictions.Data[itemID]

    if ARK_ShopRestrictions.OriginalEquipable[itemID] == nil then
        ARK_ShopRestrictions.OriginalEquipable[itemID] = cfg.equipable or false
    end

    if r and r.categoryOverride and VALID_CATEGORIES[r.categoryOverride] then
        cfg.equipable = r.categoryOverride
    else
        local orig = ARK_ShopRestrictions.OriginalEquipable[itemID]
        cfg.equipable = (orig ~= false) and orig or nil
    end

    cfg.vipRequired = (r and tonumber(r.vipRequired)) or 0
end

function ARK_ShopRestrictions.ApplyAll()
    if not ArkItemConfig then return end

    for itemID, orig in pairs(ARK_ShopRestrictions.OriginalEquipable) do
        if not ARK_ShopRestrictions.Data[itemID] and ArkItemConfig[itemID] then
            ArkItemConfig[itemID].equipable = (orig ~= false) and orig or nil
            ArkItemConfig[itemID].vipRequired = 0
        end
    end
    for itemID, _ in pairs(ARK_ShopRestrictions.Data) do
        ApplyOne(itemID)
    end
end

function ARK_ShopRestrictions.GetVIPRequired(itemID)
    local d = ARK_ShopRestrictions.Data[itemID]
    return (d and tonumber(d.vipRequired)) or 0
end

function ARK_ShopRestrictions.GetCategoryOverride(itemID)
    local d = ARK_ShopRestrictions.Data[itemID]
    return d and d.categoryOverride
end

net.Receive("ARK_ShopRestrictions_Sync", function()
    local size = net.ReadUInt(32)
    local comp = net.ReadData(size)
    local json = util.Decompress(comp)
    if not json then return end
    local data = util.JSONToTable(json)
    if not data then return end
    ARK_ShopRestrictions.Data = data
    ARK_ShopRestrictions.ApplyAll()
end)

