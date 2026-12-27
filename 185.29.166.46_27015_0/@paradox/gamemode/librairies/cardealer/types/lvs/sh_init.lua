-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/types/lvs/sh_init.lua
local CarDealer = Paradox.CarDealer
local offset = Vector(0, 0, 40)

CarDealer.RegisterType(CarDealer.Type.LVS, {
Resolve = function(definition)
local stored = scripted_ents.GetStored(definition.class)
if not stored then return end
local vehicle = stored.t
if definition.vehicleType ~= CarDealer.Type.LVS and not vehicle.VehicleCategory
and not string.find(stored.Base or "", "lvs", 1, true) then return end
local model = definition.model or vehicle.MDL
if not model or not util.IsValidModel(model) then return end

return {class = definition.class, model = model, name = definition.name or vehicle.PrintName,
wheels = definition.wheels or {}}
end,
SpawnTransform = function(point)
return point.pos + offset, point.ang
end
})

