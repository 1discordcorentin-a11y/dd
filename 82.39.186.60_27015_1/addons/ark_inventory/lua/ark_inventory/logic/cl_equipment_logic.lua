-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/logic/cl_equipment_logic.lua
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

if not CLIENT then return end

function ArkInventory.ApplyClothing(itemID)
    if not itemID or itemID == "" then return end
    local cfg = ArkItemConfig and ArkItemConfig[itemID]

    -- Variante de skin (_sN) absente côté client : on envoie quand même,
    -- le serveur retry la regen et applique. Sinon l'item parait "mort".
    if not cfg or not cfg.model then
        local baseId = itemID and string.match(itemID, "^(.-)_s%d+$")
        if not (baseId and ArkItemConfig and ArkItemConfig[baseId]) then return end
    end

    net.Start("Ark_ChangeBodyModel")
        net.WriteString(itemID)
    net.SendToServer()
end

function ArkInventory.ApplyDefaultBody()
    net.Start("Ark_ChangeBodyModel")
        net.WriteString("")
    net.SendToServer()
end

