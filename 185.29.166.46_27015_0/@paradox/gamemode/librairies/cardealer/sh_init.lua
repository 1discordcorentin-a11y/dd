-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/sh_init.lua
Paradox.CarDealer = Paradox.CarDealer or {}
local CarDealer = Paradox.CarDealer

CarDealer.Action = {Inspect = 0, Buy = 1, Sell = 2, Spawn = 3, Job = 4, Customize = 5, Store = 6}
local Action = CarDealer.Action
CarDealer.IDBits = {
[Action.Buy] = 16, [Action.Job] = 16,
[Action.Sell] = 32, [Action.Spawn] = 32, [Action.Customize] = 32
}
CarDealer.Vehicles = CarDealer.Vehicles or {}

function CarDealer.IsUInt(value, maximum)

return isnumber(value) and value >= 0 and value <= maximum and value % 1 == 0
end

function CarDealer.RegisterVehicle(id, definition)
assert(CarDealer.IsUInt(id, 65535) and id > 0, "Car dealer vehicle ID must fit in 16 bits")
assert(istable(definition) and isstring(definition.class), "Missing car dealer vehicle class")
assert(definition.max == nil or CarDealer.IsUInt(definition.max, 128), "Invalid car dealer vehicle limit")
assert(definition.vehicleType == nil or CarDealer.Types[definition.vehicleType], "Unknown car dealer type")

if definition.wheels then
assert(istable(definition.wheels), "Invalid car dealer preview wheels")
for _, wheel in ipairs(definition.wheels) do
assert(isstring(wheel.model) and #wheel.model <= 260 and isvector(wheel.pos)
and (wheel.ang == nil or isangle(wheel.ang)), "Invalid car dealer preview wheel")
assert(wheel.scale == nil or isnumber(wheel.scale) and wheel.scale > 0 and wheel.scale < 1000,
"Invalid car dealer preview wheel scale")
end
end

CarDealer.Vehicles[id] = definition
end

function CarDealer.WriteAppearance(car)
net.WriteColor(Color(car.color.r, car.color.g, car.color.b), false)
net.WriteUInt(car.skin, 16)
net.WriteUInt(table.Count(car.bodygroups), 8)
for id, value in pairs(car.bodygroups) do
net.WriteUInt(tonumber(id), 8)
net.WriteUInt(value, 16)
end
end

function CarDealer.ReadAppearance()
local appearance = {color = net.ReadColor(false), skin = net.ReadUInt(16), bodygroups = {}}
for _ = 1, net.ReadUInt(8) do
local id = net.ReadUInt(8)
appearance.bodygroups[id] = net.ReadUInt(16)
end

return appearance
end

Paradox.Types.CAR_DEALER_GARAGE = {
luaType = TYPE_TABLE,
write = function(garage)
net.WriteUInt(#garage.vehicles, 8)
for _, car in ipairs(garage.vehicles) do
net.WriteUInt(car.id, 32)
net.WriteUInt(car.vehicleID, 16)
net.WriteUInt(car.paid, 31)
CarDealer.WriteAppearance(car)
end
end,

read = function()
local garage = {vehicles = {}}
for index = 1, net.ReadUInt(8) do
local id, vehicleID, paid = net.ReadUInt(32), net.ReadUInt(16), net.ReadUInt(31)
local car = CarDealer.ReadAppearance()
car.id, car.vehicleID, car.paid = id, vehicleID, paid
garage.vehicles[index] = car
end

return garage
end
}

Paradox.RegisterPlayerVar("carDealerGarage", Paradox.Types.CAR_DEALER_GARAGE, {
nullable = false,
defaultValue = {vehicles = {}},
globalShare = false,
saveSQL = false
})

Paradox:RegisterNetworkedVar("CarDealerVehicle", function(value)
net.WriteUInt(value.vehicleID, 16)
net.WriteBool(value.id ~= nil)

if value.id then net.WriteUInt(value.id, 32) end
net.WriteString(value.plate)
end, function()
local value = {vehicleID = net.ReadUInt(16)}

if net.ReadBool() then value.id = net.ReadUInt(32) end
value.plate = net.ReadString()

return value
end, true)

