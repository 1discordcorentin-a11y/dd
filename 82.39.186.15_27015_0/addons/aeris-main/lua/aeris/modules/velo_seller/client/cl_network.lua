-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/client/cl_network.lua
Aeris.VeloSeller.Owned = Aeris.VeloSeller.Owned or {}
Aeris.VeloSeller.Equipped = Aeris.VeloSeller.Equipped or {}

net.Receive("Aeris:VeloSeller:SyncOwned", function()
	local tOwned = {}

	for _ = 1, net.ReadUInt(8) do
		tOwned[net.ReadString()] = true
	end

	Aeris.VeloSeller.Owned = tOwned
	local tEquipped = {}
	for _, sVehicle in ipairs(Aeris.VeloSeller.Config.VehicleOrder) do
		tEquipped[sVehicle] = net.ReadString()
	end

	Aeris.VeloSeller.Equipped = tEquipped

	if Aeris.VeloSeller.RefreshInterface then
		Aeris.VeloSeller.RefreshInterface()
	end
end)

hook.Add("Aeris:Loaded", "aeris/velo-seller/inventory-refresh", function()
	Aeris.Inventory:OnClientInventoryUpdated(function()
		if Aeris.VeloSeller.RefreshInterface then
			Aeris.VeloSeller.RefreshInterface()
		end
	end)
end)

function Aeris.VeloSeller:RequestOwned()
	net.Start("Aeris:VeloSeller:RequestOwned")
	net.SendToServer()
end

function Aeris.VeloSeller:BuyItem(eNPC, sClass)
	net.Start("Aeris:VeloSeller:BuyItem")
	net.WriteEntity(eNPC)
	net.WriteString(sClass)
	net.SendToServer()
end

function Aeris.VeloSeller:BuySkin(eNPC, sId)
	net.Start("Aeris:VeloSeller:BuySkin")
	net.WriteEntity(eNPC)
	net.WriteString(sId)
	net.SendToServer()
end

function Aeris.VeloSeller:Equip(eNPC, sVehicle, sId)
	net.Start("Aeris:VeloSeller:Equip")
	net.WriteEntity(eNPC)
	net.WriteString(sVehicle)
	net.WriteString(sId)
	net.SendToServer()
end

