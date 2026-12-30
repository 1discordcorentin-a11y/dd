-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_inv_view.lua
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

if SAM_LOADED then return end

ARK_SAM_INV_VIEW = ARK_SAM_INV_VIEW or {}

if not SERVER then return end

function ARK_SAM_INV_VIEW.Open(admin, charId, callback)
    if not IsValid(admin) then return end

    if not ArkInventory or not ArkInventory.OpenStaffViewByChar then
        if callback then
            callback(false, "Visualiseur indisponible (ark_inventory non chargé).")
        end
        return
    end

    ArkInventory.OpenStaffViewByChar(admin, charId, callback)
end

