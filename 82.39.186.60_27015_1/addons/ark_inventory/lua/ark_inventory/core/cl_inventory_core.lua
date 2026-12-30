-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/core/cl_inventory_core.lua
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

ArkInventory = ArkInventory or {}
ArkInventory.ClientData = ArkInventory.ClientData or { bag = {}, main = nil, equipment = {} }

ArkInventory._loadedModels = ArkInventory._loadedModels or {}

function ArkInventory.ForceLoadModel(modelPath)
    if not modelPath or modelPath == "" then return end
    if ArkInventory._loadedModels[modelPath] then return end

    util.PrecacheModel(modelPath)

    local primer = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
    -- Le drapeau etait pose AVANT de savoir si le modele avait charge : un
    -- pack Workshop pas encore monte (mise a jour en cours) laissait la case
    -- vide pour toute la session, sans jamais reessayer.
    if not IsValid(primer) then return end
    ArkInventory._loadedModels[modelPath] = true
    primer:SetNoDraw(true)
    primer:SetPos(Vector(0, 0, -16384))
    primer:SetupBones()

    timer.Simple(0.2, function()
        if IsValid(primer) then primer:Remove() end
    end)
end

local function ReadBagNet()
    local bag = {}
    local count = net.ReadUInt(16)   -- doit matcher WriteBagNet (sv_inventory_net.lua)
    for i = 1, count do
        local slot = net.ReadUInt(16)
        bag[slot] = { item = net.ReadString(), qty = net.ReadUInt(16) }
    end
    return bag
end

local function ReadEquipNet()
    local equipment = {}
    local count = net.ReadUInt(5) -- doit matcher WriteEquipNet (slots accessoire multiples)
    for i = 1, count do
        equipment[net.ReadString()] = net.ReadString()
    end
    if net.ReadBool() then
        equipment.kunai_qty = net.ReadUInt(16)
    end
    return equipment
end

net.Receive("ArkInventory_SendFull", function()

    ArkInventory.ClientData.bag = ReadBagNet()
    ArkInventory.ClientData.main = net.ReadBool() and net.ReadString() or nil
    ArkInventory.ClientData.equipment = ReadEquipNet()

    if ArkInventory.RefreshUI and ArkInventory.frame and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
    if ArkChests and ArkChests.RefreshUI and IsValid(ArkChests.Frame) then
        ArkChests.RefreshUI()
    end

    LocalPlayer():SetNWString("ArkMainItem", ArkInventory.ClientData.main or "")

    local maskID = ArkInventory.ClientData.equipment and ArkInventory.ClientData.equipment.masque
    local cfg = maskID and ArkItemConfig[maskID]
    if cfg and cfg.model and ArkInventory.ApplyMask then
        ArkInventory.ApplyMask(cfg.model)
    elseif ArkInventory.RemoveMask then

        ArkInventory.RemoveMask()
    end

end)

net.Receive("ArkInventory_UpdateBag", function()
    ArkInventory.ClientData.bag = ReadBagNet()

    if ArkInventory.RefreshUI and ArkInventory.frame and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
    if ArkChests and ArkChests.RefreshUI and IsValid(ArkChests.Frame) then
        ArkChests.RefreshUI()
    end
end)

-- CHARGE MAX — le message existait, personne ne l'ecoutait.
--
-- Le serveur envoyait ArkInventory_SendWeight depuis toujours, mais aucun
-- net.Receive ne lui repondait : `inv.maxWeight` restait nil et l'interface
-- retombait sur son `or 50` en dur. Tant que la charge valait 50 pour tout le
-- monde le chiffre etait juste par coincidence ; depuis qu'elle suit le grade,
-- un kage lisait encore 50 alors que le serveur lui en accordait 100.
net.Receive("ArkInventory_SendWeight", function()
    -- La charge courante doit etre lue pour ne pas desaligner la trame, mais
    -- elle n'est pas conservee : l'interface la recalcule depuis le sac qu'elle
    -- a deja sous la main.
    net.ReadFloat()
    ArkInventory.ClientData.maxWeight = net.ReadFloat()

    if ArkInventory.RefreshUI and ArkInventory.frame and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
end)

net.Receive("ArkInventory_UpdateMain", function()
    local mainItem = net.ReadString()
    ArkInventory.ClientData.main = (mainItem ~= "" and mainItem) or nil

    if ArkInventory.RefreshUI and ArkInventory.frame and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
    if ArkChests and ArkChests.RefreshUI and IsValid(ArkChests.Frame) then
        ArkChests.RefreshUI()
    end

    LocalPlayer():SetNWString("ArkMainItem", ArkInventory.ClientData.main or "")

end)

local function MemeTenue(a, b)
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k, v in pairs(b) do if a[k] ~= v then return false end end
    return true
end

-- Une boutique n'envoie que la tenue. Ailleurs, l'inventaire complet part juste avant : la tenue est alors deja
-- a jour, et l'ecran ne se redessine pas deux fois.
net.Receive("ArkInventory_UpdateEquip", function()
    local avant = ArkInventory.ClientData.equipment or {}
    ArkInventory.ClientData.equipment = ReadEquipNet()
    if MemeTenue(avant, ArkInventory.ClientData.equipment) then return end

    if ArkInventory.RefreshUI and ArkInventory.frame and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
    if ArkChests and ArkChests.RefreshUI and IsValid(ArkChests.Frame) then
        ArkChests.RefreshUI()
    end
end)

function ArkInventory.GetClientInventory()
    if ArkInventory.ViewMode and ArkInventory.ViewData then
        return ArkInventory.ViewData
    end
    return ArkInventory.ClientData
end

function ArkInventory.GetBag()
    return ArkInventory.ClientData.bag or {}
end

function ArkInventory.GetMain()
    return ArkInventory.ClientData.main
end

function ArkInventory.GetEquipment()
    return ArkInventory.ClientData.equipment or {}
end

