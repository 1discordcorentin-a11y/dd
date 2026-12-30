-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_equipment.lua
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

-- ───────────────────────────────────────────────────────────────

-- Commandes SAM Arkaia :
--   !unequip_equipment <player|all>  - retire tous les equipements
--   !lock_equip <0|1>               - empeche les joueurs d'equiper
-- Cible UNIQUEMENT l'equipement de combat (PAS clothing/cosmetics).
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

-- Slots cosmetiques a EXCLURE de l'action mass-unequip / lock
local COSMETIC_SLOTS = {
    vetement = true,
    masque   = true,
    bague    = true,
    collier  = true,
    chapeau  = true,
}

-- Slots EQUIPEMENT a TARGET (deduits par exclusion du EQUIP_SLOTS officiel)
local EQUIPMENT_SLOTS = {
    gants     = true,
    bas       = true,
    bottes    = true,
    haut      = true,
    sac_a_dos = true,
    kunai     = true,
    accessoire= true,
    pet       = true,
    animal    = true,
}

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

if SERVER then
    -- ───────────────────────────────────────────────────────────
    -- Helper : pour un cid donne, vide tous les slots equipement
    -- et push les items dans le sac (1ere case libre). Gere kunai_qty.
    -- ───────────────────────────────────────────────────────────
    local function PushToBag(inv, itemID, qty)
        local i = 1
        while inv.bag[i] do i = i + 1 end
        inv.bag[i] = { item = itemID, qty = qty or 1 }
    end

    local function UnequipAllEquipment(cid)
        if not cid or not ArkInventory or not ArkInventory.Data then return 0 end
        local inv = ArkInventory.Data[cid]
        if not inv or not inv.equipment then return 0 end

        inv.bag = inv.bag or {}
        local count = 0
        for slot, itemID in pairs(inv.equipment) do
            if EQUIPMENT_SLOTS[slot] and itemID and itemID ~= "" then
                if slot == "kunai" then
                    PushToBag(inv, itemID, inv.equipment.kunai_qty or 1)
                    inv.equipment.kunai = nil
                    inv.equipment.kunai_qty = nil
                else
                    PushToBag(inv, itemID, 1)
                    inv.equipment[slot] = nil
                end
                count = count + 1
            end
        end

        ArkInventory.Dirty[cid] = true
        return count
    end

    _G.ARK_UnequipAllEquipment = UnequipAllEquipment

    -- ───────────────────────────────────────────────────────────
    -- Lock equip global : flag persistant en fichier (survit reboot)
    -- ───────────────────────────────────────────────────────────
    local LOCK_FILE = "ark_equip_locked.txt"
    _G.ARK_EquipLocked = file.Exists(LOCK_FILE, "DATA")

    local function SetEquipLock(state)
        _G.ARK_EquipLocked = state and true or false
        if _G.ARK_EquipLocked then
            file.Write(LOCK_FILE, "1")
        else
            file.Delete(LOCK_FILE)
        end
    end

    -- Hook : a chaque mise a jour de l'equipement, si le lock est on,
    -- auto-unequip tout ce qui est equipement (pas cosmetique). Le
    -- joueur peut equiper -> instant retour au sac + sync client.
    hook.Add("ArkInventory_OnEquipUpdated", "ARK_EquipLock_AutoUnequip", function(ply, equipment)
        if not _G.ARK_EquipLocked then return end
        if not IsValid(ply) or not ply.ark_char_id then return end
        local inv = ArkInventory.Data[ply.ark_char_id]
        if not inv or not inv.equipment then return end

        local removed = UnequipAllEquipment(ply.ark_char_id)
        if removed > 0 then
            if ArkInventory.SendFullInventory then
                ArkInventory.SendFullInventory(ply, ply.ark_char_id)
            elseif ArkInventory.SendEquipUpdate then
                ArkInventory.SendEquipUpdate(ply, ply.ark_char_id)
            end
            ply:ChatPrint("[Arkaia] L'equipement est temporairement bloque. Vos items sont retournes au sac.")
        end
    end)

    -- Au join : si lock actif, force la purge initiale aussi.
    hook.Add("ARK_OnCharacterSelected", "ARK_EquipLock_OnSelect", function(ply)
        if not _G.ARK_EquipLocked then return end
        timer.Simple(1.5, function()
            if not IsValid(ply) or not ply.ark_char_id then return end
            local removed = UnequipAllEquipment(ply.ark_char_id)
            if removed > 0 and ArkInventory.SendFullInventory then
                ArkInventory.SendFullInventory(ply, ply.ark_char_id)
            end
        end)
    end)
end

command.set_category("Arkaia")

-- ───────────────────────────────────────────────────────────────
-- COMMANDE 1 : !unequip_equipment <player|all>
-- ───────────────────────────────────────────────────────────────
command.new("unequip_equipment")
    :Aliases("unequipall", "ark_unequip_eq")
    :SetPermission("ark_unequip_equipment", "admin")
    :Help("Retire tous les equipements (sauf cosmetiques) et les place dans le sac.")
    :AddArg("player", { single_target = false })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        local total = 0
        for _, target in ipairs(targets) do
            if IsValid(target) and target.ark_char_id then
                local n = _G.ARK_UnequipAllEquipment(target.ark_char_id) or 0
                if n > 0 then
                    if ArkInventory.SendFullInventory then
                        ArkInventory.SendFullInventory(target, target.ark_char_id)
                    end
                    target:ChatPrint("[Arkaia] Vos equipements ont ete retires et places dans votre sac.")
                end
                total = total + n
            end
        end
        sam.player.send_message(nil,
            "{A} a retire l'equipement de {T} ({Vcount} items)",
            { A = ply, T = targets, Vcount = total }
        )
    end)
:End()

-- ───────────────────────────────────────────────────────────────
-- COMMANDE 2 : !lock_equip <0|1>
-- ───────────────────────────────────────────────────────────────
command.new("lock_equip")
    :Aliases("equiplock", "ark_lock_equip")
    :SetPermission("ark_lock_equip", "admin")
    :Help("Active/desactive le lock global d'equipement (auto-retour au sac).")
    :AddArg("number", { hint = "0=off 1=on", min = 0, max = 1 })
    :OnExecute(function(ply, val)
        if not SERVER then return end
        local on = (tonumber(val) or 0) == 1
        if _G.ARK_EquipLocked == nil then _G.ARK_EquipLocked = false end

        -- Note : SetEquipLock est defini cote serveur uniquement
        if SERVER then
            local SetEquipLock = function(state)
                _G.ARK_EquipLocked = state and true or false
                if _G.ARK_EquipLocked then
                    file.Write("ark_equip_locked.txt", "1")
                else
                    file.Delete("ark_equip_locked.txt")
                end
            end
            SetEquipLock(on)
        end

        sam.player.send_message(nil,
            "{A} a {Vstate} le lock equipement",
            { A = ply, Vstate = on and "ACTIVE" or "DESACTIVE" }
        )
    end)
:End()

