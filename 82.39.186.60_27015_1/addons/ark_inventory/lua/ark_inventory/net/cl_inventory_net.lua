-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/net/cl_inventory_net.lua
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

ArkInventory = ArkInventory or {}

ArkInventory.LockedUntil = 0

function ArkInventory.IsLocked()
    if ArkInventory.ViewMode then return true end
    return CurTime() < (ArkInventory.LockedUntil or 0)
end

net.Receive("Ark_AntiSpam_InventoryLock", function()
    local duration = net.ReadFloat()
    ArkInventory.LockedUntil = CurTime() + duration

    chat.AddText(
        Color(255, 80, 80), "[Arkaïa] ",
        Color(255, 255, 255), "Tu vas trop vite ! Inventaire bloqué pendant ",
        Color(255, 200, 0), tostring(math.ceil(duration)) .. " secondes",
        Color(255, 255, 255), "."
    )

    surface.PlaySound("buttons/button10.wav")
end)

