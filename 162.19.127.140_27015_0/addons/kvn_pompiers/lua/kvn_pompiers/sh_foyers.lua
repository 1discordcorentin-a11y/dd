-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_foyers.lua













KvnPompiers = KvnPompiers or {}

local CRANS = 90
KvnPompiers.Crans = CRANS


function KvnPompiers.CoderIntensites(foyers, tampon)
	tampon = tampon or {}
	for i, f in ipairs(foyers) do
		tampon[i] = string.char(33 + math.Clamp(math.ceil(f.i * CRANS - 1e-6), 0, CRANS))
	end
	for i = #foyers + 1, #tampon do tampon[i] = nil end
	return table.concat(tampon)
end


function KvnPompiers.IntensiteDe(chaine, n)
	local b = string.byte(chaine, n)
	if not b then return 0 end
	return math.Clamp((b - 33) / CRANS, 0, 1)
end




local foyersVoiture = {}
function KvnPompiers.FoyersVoiture(ent)
	if not IsValid(ent) then return nil end
	local mdl = ent:GetModel() or ""
	local f = foyersVoiture[mdl]
	if f then return f end
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local centre = (mins + maxs) * 0.5
	local lx, ly = maxs.x - mins.x, maxs.y - mins.y
	local z = mins.z + (maxs.z - mins.z) * 0.5
	local axe = ly >= lx and Vector(0, 1, 0) or Vector(1, 0, 0)
	local L = math.max(lx, ly)
	f = {
		{ loc = Vector(centre.x, centre.y, z) + axe * (L * 0.32), taille = "petit" },
		{ loc = Vector(centre.x, centre.y, z + 6), taille = "petit" },
		{ loc = Vector(centre.x, centre.y, z) - axe * (L * 0.32), taille = "petit" },
	}
	foyersVoiture[mdl] = f
	return f
end


function KvnPompiers.Lieu(id)
	local l = KvnPompiers.LieuxCarte and KvnPompiers.LieuxCarte()
	return l and l.parId and l.parId[id] or nil
end

