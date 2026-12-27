-- oink.industries
-- lua source: @paradox/gamemode/librairies/cardealer/cl_network.lua
local CarDealer, Action = Paradox.CarDealer, Paradox.CarDealer.Action

function CarDealer.Request(action, dealerID, id, appearance)
if not Paradox.Cooldown("Paradox:CarDealerAction", LocalPlayer(), 1, true) then return false end
net.Start("Paradox:CarDealerAction")
net.WriteUInt(action, 3)
net.WriteUInt(dealerID, 16)
local bits = CarDealer.IDBits[action]

if bits then net.WriteUInt(id, bits) end

if action == Action.Customize then
net.WriteBool(appearance ~= nil)
if appearance then CarDealer.WriteAppearance(appearance) end
end

net.SendToServer()

return true
end

net.Receive("Paradox:CarDealerOpen", function()
local id, entity = net.ReadUInt(16), net.ReadEntity()
local catalog = {}
for _ = 1, net.ReadUInt(16) do
local vehicleID = net.ReadUInt(16)
local definition = CarDealer.Vehicles[vehicleID]
local resolved = definition and CarDealer.Resolve(definition)
if resolved then
catalog[vehicleID] = {
name = resolved.name or definition.class, model = resolved.model, vehicleType = resolved.vehicleType,
class = definition.class, skin = definition.skin or 0, price = definition.price or 0,
job = definition.jobs ~= nil, wheels = resolved.wheels
}
end
end

hook.Run("Paradox:CarDealerOpen", id, entity, catalog)
end)

net.Receive("Paradox:CarDealerResult", function()
local action, success, message = net.ReadUInt(3), net.ReadBool(), net.ReadString()
local entity
if net.ReadBool() then entity = net.ReadEntity() end
hook.Run("Paradox:CarDealerResult", action, success, message, entity)
end)

