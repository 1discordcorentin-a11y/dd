-- oink.industries
-- lua source: addons/ark_accessories/lua/autorun/client/cl_ark_offset_editor.lua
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

-- Commande unifiée /ark_offset_editor : détecte automatiquement
-- ce que tient/équipe le joueur (katana en main, sword en main,
-- accessoire équipé) et ouvre l'éditeur correspondant.
--
-- Mode global (staff only) ou perso :
--   ark_offset_editor             → perso (sur ce que tu portes)
--   ark_offset_editor global      → global (staff)
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local function HasEquippedAccessory()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end

    if ArkAccessories and ArkAccessories.GetEquipped then
        local id = ArkAccessories.GetEquipped(ply, "accessoire")
        if id and ArkItemConfig and ArkItemConfig[id] then
            return ArkItemConfig[id].model
        end
    end

    local mdl = ply:GetNWString("Ark_AccessoryModel", "")
    if mdl ~= "" then return mdl end
    return nil
end

local function HoldingKatana()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return false end
    return wep:GetClass() == "ark_swep_katana"
end

local function HoldingSword()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false, nil end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return false, nil end
    local cls = wep:GetClass()
    if cls == "ark_swep_katana" then return false, nil end
    if cls:sub(1, 9) ~= "ark_swep_" then return false, nil end
    return true, cls
end

concommand.Add("ark_offset_editor", function(ply, _, args)
    local scope = args[1] == "global" and "global" or "perso"

    -- Les 2 modes ouvrent le même panel unifié avec sélection d'item
    -- depuis une liste cherchable, sliders pos/ang/scale, live preview
    -- sur le perso, et boutons adaptatifs (perso ou global).
    if ARK_OffsetGlobalPanel_Open then
        ARK_OffsetGlobalPanel_Open(scope)
    elseif scope == "global" then
        RunConsoleCommand("ark_offset_editor_global")
    else
        RunConsoleCommand("ark_offset_editor_perso")
    end
end)

