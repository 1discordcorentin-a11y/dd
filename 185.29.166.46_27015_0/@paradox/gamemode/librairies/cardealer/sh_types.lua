-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/sh_types.lua
local CarDealer = Paradox.CarDealer
CarDealer.Type = {Source = 1, LVS = 3}
CarDealer.Types = CarDealer.Types or {}

function CarDealer.RegisterType(id, definition)
assert(CarDealer.IsUInt(id, 255) and id > 0, "Invalid car dealer type ID")
assert(istable(definition) and isfunction(definition.Resolve) and isfunction(definition.SpawnTransform),
"A car dealer type needs Resolve and SpawnTransform")
CarDealer.Types[id] = definition
end

function CarDealer.Resolve(definition)
if definition.vehicleType then
local adapter = CarDealer.Types[definition.vehicleType]
if not adapter then return end
local resolved = adapter.Resolve(definition)
if not resolved then return end
resolved.vehicleType = definition.vehicleType

return resolved
end

for id, adapter in SortedPairs(CarDealer.Types) do
local resolved = adapter.Resolve(definition)
if resolved then
resolved.vehicleType = id

return resolved
end
end
end

