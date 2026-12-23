-- oink.industries
-- lua source: addons/gms_ashop/lua/ashop/code/players/equip/cl_init.lua
function ashop.EquipChange(e, plyItemID, slot, is_remove)
    e:AShop_ItemEquip(plyItemID, slot, is_remove)
end

function ashop.UnequipAll(e)
    if !e or !e.ashop_data or !e.ashop_data.equipped then return end

    // UnequipAll is called every SetModel
    // UnequippAll will call PlayerModel Unequip
    // That will call SetModel
    // = infinite loop
    local good, objectTypeID, objectType = pcall(ashop.GetObjectTypeIDByUID, 'PlayerModel')
    for object_typeID, v in pairs(e.ashop_data.equipped) do
        if object_typeID == objectTypeID then continue end
        for sub_type, j in pairs(v) do
            for slot, plyItemID in pairs(j) do
                ashop.EquipChange(e, plyItemID, slot, true)
            end
        end
    end
end

hook.Add('ashop_unequip', 'ashop_callobjecttype', function(e, slot, item, plyItem)
    local object_type = ashop.object_types[item.object_types]
    assert(object_type, "Object_type does not exist")

    if e == LocalPlayer() and object_type.OnLocalRemove then
        if object_type.OnLocalRemove then
            object_type.OnLocalRemove(e, plyItem, item)
        end
    else
        if object_type.OnRemove then
            object_type.OnRemove(e, plyItem, item)
        end
    end
end)

// TODO: Cache player value, if he didn't changed items
local function loopHook(ply, isModelPanel, funcName, ...)
    -- `equipped` testé ici: évite l'alloc d'une table vide (`or {}`) à chaque frame
    -- par joueur dessiné (PostPlayerDraw) -> ~6000 tables/sec inutiles à 100 joueurs.
    if !ply.ashop_data or !ply.ashop_data.items or !ply.ashop_data.equipped then return false end

    local fired = false
    for objectTypeID, subCatTable in pairs(ply.ashop_data.equipped) do
        local o = ashop.object_types[objectTypeID]
        if !o[funcName] then continue end
    
        for subCatID, slots in pairs(subCatTable) do
            for slotID, plyItemID in pairs(slots) do
                local plyItem = ply.ashop_data.items[plyItemID]
                o[funcName](ply, plyItem, ashop.items[plyItem.item_id], isModelPanel, slotID, ...)
                fired = true
            end
        end
    end

    return fired
end

function ashop.OnViewModelChanged(vm, wep)
    local fired = loopHook(LocalPlayer(), false, 'OnViewModelChanged', vm, wep)

    if !fired then
        // Fallback for skins, reset it.
        local b = ashop.GetObjectTypeIDByUID('WeaponSkins', true)
        if !b then return end

        ashop.object_types[b].OnViewModelChanged(LocalPlayer(), nil, nil, nil, nil, vm, wep)
        ashop.WeaponSkinApply(LocalPlayer(), wep)
    end
end

net.Receive('ashop_fireSetActiveWeapon', function()
    timer.Simple(0.8, function()
        local ply = LocalPlayer()
        if !IsValid(ply) then return end
        local wep = ply:GetActiveWeapon()
    
        if !IsValid(wep) then return end
        ashop.OnViewModelChanged(ply:GetViewModel(wep:ViewModelIndex()), ply:GetActiveWeapon())
    end)
end)

function ashop.PostPlayerDraw(ply, flags, isModelPanel)
    loopHook(ply, isModelPanel, 'OnPostPlayerDraw', flags)
end

// SUNSET PERF 21/12/2026 : capture du 21/12 (114 joueurs) : ashop_draw 0,25 ms par image. Tout l'equipement de chaque
// joueur dessine (trois tables imbriquees, jusqu'a 10 taunts par joueur) etait parcouru a chaque image pour trouver
// les objets a dessiner. La liste de ces objets est gardee par joueur : refaite a chaque changement d'equipement
// (ashop.OublierDessin, appele par AShop_ItemEquip) et au plus tard toutes les 0,5 s.
// Une entree = fonction de dessin, objet du joueur, article. L'apercu des menus garde loopHook.
local tDessins = setmetatable({}, {__mode = 'k'})

function ashop.OublierDessin(data)
    if data then tDessins[data] = nil end
end

local function listeDessin(data)
    local equipped, items = data.equipped, data.items
    local L, t = tDessins[data], RealTime()
    if L and t < L.fin and L.equipped == equipped and L.items == items then return L end

    L = {fin = t + 0.5, equipped = equipped, items = items, n = 0}
    local n = 0
    for objectTypeID, subCatTable in pairs(equipped) do
        local o = ashop.object_types[objectTypeID]
        local f = o and o.OnPostPlayerDraw
        if !f then continue end

        for _, slots in pairs(subCatTable) do
            for _, plyItemID in pairs(slots) do
                local plyItem = items[plyItemID]
                if !plyItem then continue end
                L[n + 1], L[n + 2], L[n + 3] = f, plyItem, ashop.items[plyItem.item_id]
                n = n + 3
                if o.DessinUnique then break end
            end
            if o.DessinUnique then break end
        end
    end
    L.n = n
    tDessins[data] = L
    return L
end

hook.Add("PostPlayerDraw", "ashop_draw", function(ply)
    local data = ply:GetTable().ashop_data
    if !data or !data.items or !data.equipped then return end

    local L = listeDessin(data)
    for i = 1, L.n, 3 do
        L[i](ply, L[i + 1], L[i + 2])
    end
end)
hook.Add("OnViewModelChanged", "ashop_draw", function(vm)
    timer.Simple(0.25, function()
        local wep = LocalPlayer():GetActiveWeapon()
        ashop.OnViewModelChanged(vm, wep)
    end)
end)

// SUNSET PERF 21/12/2026 : le hook PostDrawTranslucentRenderables "ashop_draw" (0,05 ms par image) parcourait tout
// l'equipement deux fois par image pour appeler OnLocalFPDraw, une fonction vide dans tous les types d'objets. Retire.
hook.Remove("PostDrawTranslucentRenderables", "ashop_draw")
