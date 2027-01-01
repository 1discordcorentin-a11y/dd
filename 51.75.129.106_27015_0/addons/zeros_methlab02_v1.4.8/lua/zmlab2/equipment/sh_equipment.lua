-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/zmlab2/equipment/sh_equipment.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Equipment = zmlab2.Equipment or {}

zmlab2.Equipment_Classes = {}
timer.Simple(2,function()
    for k,v in pairs(zmlab2.config.Equipment.List) do
        zmlab2.Equipment_Classes[v.class] = k
    end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 33f56521df377004301dcf7ac8ae3e37aa9274160667e64d185445c32a432b7e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

// Check if some player is in the way
function zmlab2.Equipment.AreaOccupied(pos,ignore)
    local IsOccupied = false
    for k,v in pairs(ents.FindInSphere(pos,15)) do
        if not IsValid(v) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

        if ignore and v == ignore then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f1371a994ddd0f6018f1ee6fcf4f2802a7343f66d36f0f5b2ec8a365e80b30be

        // We dont place a machine on top of another one
        if zmlab2.Equipment_Classes[v:GetClass()] then
            IsOccupied = true
            break
        end

        // Dont place a machine on a player
        if v:IsPlayer() then
            IsOccupied = true
            break
        end
    end
    return IsOccupied
end

