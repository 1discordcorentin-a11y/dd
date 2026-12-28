-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/marchand/client/main.lua
Aeris.Marchand.Client = Aeris.Marchand.Client or {
	stock = {},
	eNPC = NULL,
	iRelocateRemaining = 0,
	flRelocateSyncedAt = 0,
}

local function applySync()
	local eNPC = net.ReadEntity()
	local iCount = net.ReadUInt(4)
	local tStock = {}

	for iSlot = 1, iCount do
		tStock[iSlot] = {
			classname = net.ReadString(),
			count = net.ReadUInt(16),
			price = net.ReadUInt(32),
		}
	end

	local iRelocateRemaining = net.ReadUInt(32)
	Aeris.Marchand.Client.iRelocateRemaining = iRelocateRemaining
	Aeris.Marchand.Client.flRelocateSyncedAt = SysTime()

	local vMenu = Aeris.Marchand.vInterface
	if IsValid(vMenu) and IsValid(vMenu.eNPC) and IsValid(eNPC) and vMenu.eNPC ~= eNPC then
		return
	end

	Aeris.Marchand.Client.eNPC = eNPC
	Aeris.Marchand.Client.stock = tStock

	if IsValid(vMenu) and vMenu.RefreshStock then
		vMenu:RefreshStock()
	end
end

net.Receive("Aeris:Marchand:Sync", applySync)

net.Receive("Aeris:Marchand:Relocate", function()
	if Aeris.Marchand:IsMenuOpen() then
		Aeris.Marchand:CloseMenu()
		if DarkRP and DarkRP.notify then
			DarkRP.notify(LocalPlayer(), 1, 5, "Le marchand itinérant a changé d'emplacement.")
		end
	end
end)

function Aeris.Marchand:GetRelocateRemaining()
	local flElapsed = SysTime() - (self.Client.flRelocateSyncedAt or 0)
	return math.max(0, math.floor((self.Client.iRelocateRemaining or 0) - flElapsed))
end

function Aeris.Marchand:RequestSync(eNPC)
	if not IsValid(eNPC) then return end

	net.Start("Aeris:Marchand:RequestSync")
	net.WriteEntity(eNPC)
	net.SendToServer()
end

