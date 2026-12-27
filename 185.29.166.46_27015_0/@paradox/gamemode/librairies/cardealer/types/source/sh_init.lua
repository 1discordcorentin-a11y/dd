-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/types/source/sh_init.lua
local offset, rotation = Vector(0, 0, 40), Angle(0, 90, 0)

Paradox.CarDealer.RegisterType(Paradox.CarDealer.Type.Source, {
Resolve = function(definition)
local source = list.GetEntry("Vehicles", definition.class)
if not source or not source.Class or not util.IsValidModel(source.Model) then return end

return {model = source.Model, class = definition.type or source.Class,
name = definition.name or source.Name, source = source}
end,
SpawnTransform = function(point)
return point.pos + offset, point.ang - rotation
end
})

