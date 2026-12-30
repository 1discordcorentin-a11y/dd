-- oink.industries
-- lua source: addons/ark_kunai/lua/autorun/sh_kunai_system.lua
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

ARK_KUNAI = ARK_KUNAI or {}

ARK_KUNAI.ItemToEntity = {
    ["ark_kunai_normal"] = {
        entity = "ark_kunai",
        speed = 1200,
        damage = 15,
    },
    ["ark_kunai_explosif"] = {
        entity = "ark_kunai_explosive",
        speed = 1000,
        damage = 30,
        radius = 150,
    },
}

ARK_KUNAI.Cooldown = 1

if SERVER then
    AddCSLuaFile()

    util.AddNetworkString("ARK_KunaiLaunch")
    util.AddNetworkString("ARK_KunaiSync")

    local SafeNetReceive = ARK_SafeNetReceive or include("ark_core/net/sv_safe_receive.lua")

    local function FindBagSlot(inv, itemID)
        if not inv or not inv.bag then return nil end
        for slotNum, slot in pairs(inv.bag) do
            if slot.item == itemID and slot.qty and slot.qty > 0 then
                return slotNum, slot
            end
        end
        return nil
    end

    local function ConsumeKunaiFromBag(ply, inv, itemID)
        local slotNum, slot = FindBagSlot(inv, itemID)
        if not slotNum then return false end

        slot.qty = slot.qty - 1
        if slot.qty <= 0 then
            inv.bag[slotNum] = nil
        end

        if ArkInventory.Dirty then
            ArkInventory.Dirty[ply.ark_char_id] = true
        end

        if ArkInventory.SendFullInventory then
            ArkInventory.SendFullInventory(ply, ply.ark_char_id)
        end

        return true
    end

    local function CountItemInBag(inv, itemID)
        if not inv or not inv.bag then return 0 end
        local total = 0
        for _, slot in pairs(inv.bag) do
            if slot.item == itemID then
                total = total + (slot.qty or 0)
            end
        end
        return total
    end

    SafeNetReceive("ARK_KunaiLaunch", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end

        if ply:GetNWBool("IsStunned", false) then return end
        if ply:GetNWBool("Nuibari_Stunned", false) then return end
        if ply.Ark_TaijutsuLocked then return end
        if ply:GetNWBool("Ark_BlockActions", false) then return end
        -- Racine, prise, hitstun : les controles ARK_CC qui interdisent d'attaquer
        -- interdisent aussi de lancer, comme au corps a corps.
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return end
        if not ply:GetNWBool("InCombatMode", false) then return end
        if ply.NarutoRunning then return end

        if ply.ARK_KunaiNextThrow and CurTime() < ply.ARK_KunaiNextThrow then return end

        if not ply.ark_char_id then return end

        local inv = ArkInventory and ArkInventory.Get and ArkInventory.Get(ply.ark_char_id)
        if not inv then return end

        local equippedKunai = inv.equipment and inv.equipment.kunai
        if not equippedKunai or equippedKunai == "" then
            ply:ChatPrint("[Kunai] Aucun kunai équipé. Glissez un kunai dans le slot kunai de votre inventaire.")
            return
        end

        local launchCfg = ARK_KUNAI.ItemToEntity[equippedKunai]
        if not launchCfg then
            ply:ChatPrint("[Kunai] Type de kunai inconnu.")
            return
        end

        local currentQty = inv.equipment.kunai_qty or 0
        if currentQty <= 0 then
            ply:ChatPrint("[Kunai] Vous n'avez plus de kunai équipés.")
            return
        end

        currentQty = currentQty - 1
        if currentQty <= 0 then
            inv.equipment.kunai = nil
            inv.equipment.kunai_qty = nil
        else
            inv.equipment.kunai_qty = currentQty
        end

        if ArkInventory.Dirty then
            ArkInventory.Dirty[ply.ark_char_id] = true
        end

        local kunai = ents.Create(launchCfg.entity)
        if not IsValid(kunai) then return end

        kunai:Spawn()
        kunai.ArkLanceAnim = ARK_PERSOS_ANIM and ARK_PERSOS_ANIM.EstAnimation and ARK_PERSOS_ANIM.EstAnimation(ply) or nil

        if launchCfg.radius then
            kunai:Setup(ply, launchCfg.speed, launchCfg.damage, launchCfg.radius)
        else
            kunai:Setup(ply, launchCfg.speed, launchCfg.damage)
        end

        ply:EmitSound("slayn/arkaia/arkaia_x/kunai_throw.wav", 75, 100)

        -- Un lancer leve l'invisibilite de l'eclaireur, comme un coup.
        if ply.Ark_EclaireurInvisible and ARK_Eclaireur_CancelInvisibility then
            ARK_Eclaireur_CancelInvisibility(ply)
        end

        if ARK_ANIM and ARK_ANIM.Play then
            ARK_ANIM:Play(ply, "ark_kunai_throw")
        end

        ply.ARK_KunaiNextThrow = CurTime() + ARK_KUNAI.Cooldown

        if ArkInventory.SendFullInventory then
            ArkInventory.SendFullInventory(ply, ply.ark_char_id)
        end

        net.Start("ARK_KunaiSync")
        net.WriteString(currentQty > 0 and equippedKunai or "")
        net.WriteUInt(currentQty, 16)
        net.Send(ply)
    end)
end

if CLIENT then

    local kunaiCount = 0
    local kunaiItemID = ""

    net.Receive("ARK_KunaiSync", function()
        kunaiItemID = net.ReadString()
        kunaiCount = net.ReadUInt(16)
    end)

    -- Labels/couleurs caches : le HUD est visible pendant TOUT le combat
    -- (le scenario ou le FPS compte), il reconcat 3 strings + 3 Color par
    -- frame sinon. Rebuild paresseux quand l'item/le compte/le bind change.
    local COL_BG   = Color(0, 0, 0, 150)
    local COL_NAME = Color(255, 170, 0, 255)
    local COL_KEY  = Color(200, 200, 200, 200)
    local cachedID, cachedCount, nameText = nil, nil, ""
    local cachedKeyRaw, bindText = nil, "[G] Lancer"

    hook.Add("HUDPaint", "ARK_KUNAI_HUD", function()
        if kunaiItemID == "" then return end           -- vide tant qu'aucun kunai n'est synchronise : teste d'abord
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if not lp:GetNWBool("InCombatMode", false) then return end

        if cachedID ~= kunaiItemID or cachedCount ~= kunaiCount then
            cachedID, cachedCount = kunaiItemID, kunaiCount
            local itemName = (ArkItemConfig and ArkItemConfig[kunaiItemID] and ArkItemConfig[kunaiItemID].name) or kunaiItemID
            nameText = itemName .. " x" .. kunaiCount
        end

        local keyRaw = Ark_GetKeyForAction and Ark_GetKeyForAction("throw_kunai") or "G"
        if cachedKeyRaw ~= keyRaw then
            cachedKeyRaw = keyRaw
            bindText = "[" .. string.upper(keyRaw) .. "] Lancer"
        end

        local x = ScrW() - 220
        local y = ScrH() - 100

        draw.RoundedBox(6, x - 10, y - 5, 200, 36, COL_BG)
        draw.SimpleText(nameText, "DermaDefaultBold", x, y + 5, COL_NAME, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(bindText, "DermaDefault", x, y + 20, COL_KEY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end)
end

