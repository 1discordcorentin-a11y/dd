-- oink.industries
-- lua source: addons/kvn_advmat/lua/kvn_advmat/cl_sync.lua








KvnAdvmat = KvnAdvmat or {}
local A = KvnAdvmat

local LOT = 50
local file = {}

local function envoyer()
	if #file == 0 then return end
	net.Start("AdvMatSync")
	for _, ent in ipairs(file) do
		net.WriteBit(true)
		net.WriteEntity(ent)
	end
	net.WriteBit(false)
	net.SendToServer()
	file = {}
end


function A.SurChangement(ent, nom, avant, apres)
	if nom ~= "AdvMaterialCRC" or avant == apres then return end
	file[#file + 1] = ent
	if #file >= LOT then
		envoyer()
		return
	end
	timer.Create("KvnAdvMatSync", 0.05, 1, envoyer)
end



local function poser()
	hook.Add("EntityNetworkedVarChanged", "AdvMatSync", A.SurChangement)
end
poser()
timer.Simple(0, poser)
hook.Add("InitPostEntity", "kvn_advmat_sync", function()
	poser()
	timer.Simple(5, poser)
end)

