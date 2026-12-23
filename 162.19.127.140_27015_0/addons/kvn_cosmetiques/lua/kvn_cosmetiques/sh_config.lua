-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/sh_config.lua







KvnCosm.Liste = KvnCosm.Liste or {}



function KvnCosm.Declarer(id, def)
	def.id = id
	def.article = "cosm_" .. id
	KvnCosm.Liste[id] = def
end

KvnCosm.NW = "kvn_cosm"




local cache = setmetatable({}, { __mode = "k" })
function KvnCosm.Portes(ply)
	local s = ply.KvnPortes or ply:GetNWString(KvnCosm.NW, "")
	local c = cache[ply]
	if c and c.s == s then return c.t end
	local t = {}
	for id in string.gmatch(s, "[%w_]+") do
		if KvnCosm.Liste[id] then t[id] = true end
	end
	cache[ply] = { s = s, t = t }
	return t
end

function KvnCosm.Porte(ply, id)
	return IsValid(ply) and KvnCosm.Portes(ply)[id] == true
end





function KvnCosm.EstPorteur(ent)
	return ent:IsPlayer() or ent.KvnMannequin == true
end




function KvnCosm.ExemplaireVu(ply, id)
	if not IsValid(ply) then return nil end
	local n, serie = string.match("," .. ply:GetNWString("kvn_cosm_ex", "") .. ",", "," .. id .. ":(%d+)/(%d+),")
	if not n then return nil end
	return tonumber(n), tonumber(serie)
end

