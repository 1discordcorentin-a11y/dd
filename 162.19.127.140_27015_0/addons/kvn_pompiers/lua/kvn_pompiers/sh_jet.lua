-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_jet.lua




KvnPompiers = KvnPompiers or {}
local L = KvnPompiers.Config.Lance

local filtre = {}
local trace, resultat = { mask = MASK_SHOT_HULL, filter = filtre }, {}
trace.output = resultat
local fin = Vector()

local function point(points, k, x, y, z)
	local v = points[k]
	if not v then v = Vector() points[k] = v end
	v:SetUnpacked(x, y, z)
	return v
end



function KvnPompiers.TrajetJet(ply, vitesse, points, segments, pas)
	local pos = ply:GetShootPos()
	local dir = ply:GetAimVector()
	local vx, vy, vz = dir.x * vitesse, dir.y * vitesse, dir.z * vitesse

	local x, y, z = pos.x + dir.x * 22, pos.y + dir.y * 22, pos.z + dir.z * 22 - 10
	point(points, 1, x, y, z)
	filtre[1], filtre[2] = ply, ply:GetNW2Entity("kvnp_camion")
	local n = 1
	local h = pas or L.pasSegment
	local frein = math.exp(-L.frein * h)
	for _ = 1, segments or L.segments do
		local nx, ny, nz = x + vx * h, y + vy * h, z + vz * h - 0.5 * L.gravite * h * h
		vx, vy, vz = vx * frein, vy * frein, vz * frein - L.gravite * h
		fin:SetUnpacked(nx, ny, nz)
		trace.start, trace.endpos = points[n], fin
		util.TraceLine(trace)
		n = n + 1
		local hp = resultat.HitPos
		point(points, n, hp.x, hp.y, hp.z)
		if resultat.Hit then
			KvnPompiers.ImpactNormale = resultat.HitNormal
			return n, true
		end
		x, y, z = nx, ny, nz
	end
	return n, false
end


function KvnPompiers.VitesseJet(grade, diffuse)
	local v = diffuse and L.diffuse.vitesse or L.vitesse
	if KvnPompiers.ADebloque(grade, "grosseLance") then v = v * L.grosse.vitesse end
	return v
end

