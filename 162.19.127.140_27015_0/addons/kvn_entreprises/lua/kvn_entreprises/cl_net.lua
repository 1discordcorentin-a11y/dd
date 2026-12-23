-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_net.lua







local E = KvnEntreprises
local N = E.Nets

E.Moi = E.Moi or nil

net.Receive(N.ETAT, function()
	local n = net.ReadUInt(16)
	if n <= 0 then return end
	local data = net.ReadData(n)
	local json = data and util.Decompress(data, 262144)
	local t = json and util.JSONToTable(json)
	if not istable(t) then return end
	E.Moi = t
	hook.Run("KvnEnt_Etat", t)
end)

net.Receive(N.REPONSE, function()
	local clic = net.ReadUInt(32)
	local code = net.ReadString()
	local montant = net.ReadDouble()
	local texte = net.ReadString()
	hook.Run("KvnEnt_Reponse", clic, code, montant, texte)
end)

local clic = math.random(1, 1000000) * 1000


function E.Ordre(op, a, b, s, garder)
	if not garder then clic = (clic + 1) % 4294967295 end
	net.Start(N.ORDRE)
	net.WriteUInt(op, 4)
	net.WriteUInt(clic, 32)
	net.WriteUInt(math.Clamp(math.floor(tonumber(a) or 0), 0, 65535), 16)
	net.WriteUInt(math.Clamp(math.floor(tonumber(b) or 0), 0, 65535), 16)
	net.WriteString(E.Couper(tostring(s or ""), 64))
	net.SendToServer()
	return clic
end





function E.ChiffresPris()
	for nom in pairs(hook.GetTable().PlayerBindPress or {}) do
		if isstring(nom) and string.sub(nom, 1, 7) == "KvnEnt_" then return true end
	end
	return false
end
KAVEN = KAVEN or {}
KAVEN.TouchesChiffres = KAVEN.TouchesChiffres or {}
KAVEN.TouchesChiffres.entreprises = function() return E.ChiffresPris() end

