-- oink.industries
-- lua source: addons/ark_items/lua/autorun/sh_ark_item_names.lua
-- Noms d'affichage uniquement : les clés, skins, prix et possessions ne changent pas.
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile('ark_items/sh_display_names.lua')
end
local rows = include('ark_items/sh_display_names.lua')
local names = {}
for id, row in pairs(rows) do names[id] = row.name end

local function validName(name)
    return isstring(name) and #name > 0 and #name <= 360 and not string.find(name, '[%c]')
end
local function matches(cfg, row)
    return istable(cfg) and cfg.model == row.model and (cfg.skin or 0) == row.skin
end
local function applyNames()
    local changed = false
    for id, row in pairs(rows) do
        local cfg = ArkItemConfig and ArkItemConfig[id]
        if matches(cfg, row) then
            local name = names[id]
            if cfg.name ~= name then cfg.name = name changed = true end
            local private = ARK_ITEMS_SV and ARK_ITEMS_SV.Config and ARK_ITEMS_SV.Config[id]
            if matches(private, row) then private.name = name end
            -- Les vendeurs peuvent posséder un libellé prioritaire au SHItem.
            for _, key in ipairs({'ARK_SHOP_DATA', 'ARK_MASK_DATA', 'ARK_ACCESSORY_DATA'}) do
                local data = _G[key]
                local props = data and data.Properties and data.Properties[id]
                if props and props.name ~= name then props.name = name changed = true end
            end
        end
    end
    if changed then
        if SERVER and ArkShop and ArkShop.InvalidateCatalogCache then ArkShop.InvalidateCatalogCache() end
        if CLIENT and ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then ArkInventory.RefreshUI() end
    end
    return changed
end

-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
local function applyNamesHook() applyNames() end
hook.Add('ARK_ItemConfigLoaded', 'ARK_DisplayNames', applyNamesHook)
hook.Add('ARK_ItemsCatalogueMerged', 'ARK_DisplayNames', applyNamesHook)
hook.Add('OnReloaded', 'ARK_DisplayNames', applyNamesHook)
hook.Add('InitPostEntity', 'ARK_DisplayNames', function()
    -- Les variantes et les catalogues des vendeurs finissent leur enregistrement.
    timer.Simple(0, applyNames)
    timer.Simple(11, applyNames)
end)

if SERVER then
    util.AddNetworkString('ARK_DisplayNames_Ask')
    local packed
    local function send(ply)
        if not ARK_BIGNET then return end
        if not packed then packed = util.Compress(util.TableToJSON(names)) end
        if packed then ARK_BIGNET.SendRaw('ARK_DisplayNames', ply, packed) end
    end
    local function snapshot()
        local preview = ARK_WEBSHOP and ARK_WEBSHOP.Preview
        if not preview or not istable(preview.items) then return end
        local changed = false
        for _, item in ipairs(preview.items) do
            local row = rows[item.id]
            if row and matches(item, row) and validName(item.name) and names[item.id] ~= item.name then
                names[item.id] = item.name
                changed = true
            end
        end
        applyNames()
        if changed then packed = nil send(nil) end
    end
    hook.Add('ARK_WebshopSnapshot', 'ARK_DisplayNames', snapshot)
    net.Receive('ARK_DisplayNames_Ask', function(_, ply)
        if not IsValid(ply) or (ply.ArkDisplayNamesNext or 0) > CurTime() then return end
        ply.ArkDisplayNamesNext = CurTime() + 15
        applyNames()
        send(ply)
    end)
    -- Un rechargement à chaud réutilise le catalogue authentifié déjà reçu.
    snapshot()
else
    ARK_BIGNET.Receive('ARK_DisplayNames', function(data)
        if not istable(data) then return end
        for id, name in pairs(data) do
            if rows[id] and validName(name) then names[id] = name end
        end
        applyNames()
    end)
    hook.Add('InitPostEntity', 'ARK_DisplayNames_Ask', function()
        timer.Simple(3, function()
            net.Start('ARK_DisplayNames_Ask') net.SendToServer()
        end)
    end)
end

