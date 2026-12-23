-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_tuyau.lua










KvnPompiers = KvnPompiers or {}
local C = KvnPompiers.Config


function KvnPompiers.Sortie(camion)
	local d = KvnPompiers.Engin(camion)
	if not d or not d.arriere then return nil end
	return camion:LocalToWorld(d.arriere)
end


local cacheCoins = setmetatable({}, { __mode = "k" })
function KvnPompiers.Coins(ply)
	local s = ply:GetNW2String("kvnp_coins", "")
	local c = cacheCoins[ply]
	if c and c.s == s then return c.l end
	local l = {}
	for x, y, z in string.gmatch(s, "(%-?%d+),(%-?%d+),(%-?%d+)") do
		l[#l + 1] = Vector(tonumber(x), tonumber(y), tonumber(z))
	end
	cacheCoins[ply] = { s = s, l = l }
	return l
end

function KvnPompiers.CoderCoins(l)
	local t = {}
	for i, v in ipairs(l) do t[i] = math.floor(v.x + 0.5) .. "," .. math.floor(v.y + 0.5) .. "," .. math.floor(v.z + 0.5) end
	return table.concat(t, ";")
end


function KvnPompiers.LongueurTuyau(ply, pos)
	local camion = ply:GetNW2Entity("kvnp_camion")
	local sortie = IsValid(camion) and KvnPompiers.Sortie(camion)
	if not sortie then return 0, nil end
	local l, prec = 0, sortie
	for _, c in ipairs(KvnPompiers.Coins(ply)) do
		l = l + prec:Distance(c)
		prec = c
	end
	return l + prec:Distance(pos or ply:GetPos()), prec
end


hook.Add("SetupMove", "KvnPompiers_Tuyau", function(ply, mv)
	if not IsValid(ply:GetNW2Entity("kvnp_camion")) then return end
	local pos = mv:GetOrigin()
	local l, fixe = KvnPompiers.LongueurTuyau(ply, pos)
	if not fixe or l < C.Lance.longueur - 8 then return end
	local dir = pos - fixe
	dir.z = 0
	local n = dir:Length()
	if n < 1 then return end
	dir:Div(n)
	local v = mv:GetVelocity()
	local sortant = v.x * dir.x + v.y * dir.y
	if sortant > 0 then
		v.x, v.y = v.x - dir.x * sortant, v.y - dir.y * sortant
		mv:SetVelocity(v)
	end

	local fwd, side = mv:GetForwardSpeed(), mv:GetSideSpeed()
	if fwd ~= 0 or side ~= 0 then

		local lacet = math.rad(mv:GetMoveAngles().y)
		local fx, fy = math.cos(lacet), math.sin(lacet)
		local rx, ry = fy, -fx
		local wx, wy = fx * fwd + rx * side, fy * fwd + ry * side
		local s = wx * dir.x + wy * dir.y
		if s > 0 then
			wx, wy = wx - dir.x * s, wy - dir.y * s
			mv:SetForwardSpeed(wx * fx + wy * fy)
			mv:SetSideSpeed(wx * rx + wy * ry)
		end
	end
end)

