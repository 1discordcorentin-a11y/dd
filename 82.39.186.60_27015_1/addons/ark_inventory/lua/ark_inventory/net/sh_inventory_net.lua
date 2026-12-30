-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/net/sh_inventory_net.lua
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
    util.AddNetworkString("ArkInventory_SendFull")
    util.AddNetworkString("ArkInventory_UpdateBag")
    util.AddNetworkString("ArkInventory_UpdateMain")
    util.AddNetworkString("ArkInventory_UpdateEquip")
    util.AddNetworkString("ArkInventory_MoveItem")
    util.AddNetworkString("ArkInventory_Open")
    util.AddNetworkString("ArkInventory_Close")
    util.AddNetworkString("ArkInventory_SendWeight")
    util.AddNetworkString("ArkInventory_DestroyItem")
    util.AddNetworkString("ArkInventory_DropItem")
    util.AddNetworkString("ArkInventory_ConsumeItem")
    util.AddNetworkString("ArkInventory_SplitItem")

    util.AddNetworkString("Ark_UpdateCharacterModels")
    util.AddNetworkString("Ark_UpdateInventoryModels")
    util.AddNetworkString("Ark_UpdateHUDModels")
    util.AddNetworkString("ArkInventory_ApplyDefaultBody")
end

