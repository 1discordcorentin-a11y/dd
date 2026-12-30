-- oink.industries
-- lua source: addons/ark_mask_shop/lua/autorun/ark_mask_shop_init.lua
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
    originalPrint(("[ARK - MASK SHOP] %s"):format(message))
end

log("Initialisation...")

ArkMaskShop = ArkMaskShop or {}

local MaskShopFiles = {
    { path = "ark_masques/sv_mask_shop.lua", realm = "server" },
    { path = "ark_masques/cl_mask_shop.lua", realm = "client" },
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

    log(("Charge : [%s] %s"):format(r, p))
end

for i = 1, #MaskShopFiles do
    loadFile(MaskShopFiles[i])
end

log("Systeme de shop masques initialise.")

