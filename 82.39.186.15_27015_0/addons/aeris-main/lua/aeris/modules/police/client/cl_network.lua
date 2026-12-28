-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_network.lua
Aeris.Police.Handlers = Aeris.Police.Handlers or {}

function Aeris.Police.On(sKind, fnHandler)
	Aeris.Police.Handlers[sKind] = fnHandler
end

function Aeris.Police.Request(sAction, tData)
	net.Start("Aeris.Police:Action")
	net.WriteString(sAction)
	net.WriteString(util.TableToJSON(tData or {}))
	net.SendToServer()
end

net.Receive("Aeris.Police:Data", function()
	local sKind = net.ReadString()
	local tData = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))) or "", false, true)
	if not tData then return end

	local fnHandler = Aeris.Police.Handlers[sKind] or Aeris.Police.UI.Handlers[sKind]
	if fnHandler then fnHandler(tData) end
end)

