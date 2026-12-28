-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/unstuck/client/cl_main.lua
function Aeris.Unstuck:Request()
	net.Start("Aeris.Unstuck:Request")
	net.SendToServer()
end

