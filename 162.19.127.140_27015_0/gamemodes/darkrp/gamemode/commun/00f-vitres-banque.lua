-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00f-vitres-banque.lua





























KAVEN.VitresBanque = {
	guichets = {
		{ x1 = -6066, x2 = -5870, z1 = 88, z2 = 256, y = 5504 },
		{ x1 = -5826, x2 = -5630, z1 = 88, z2 = 256, y = 5504 },
		{ x1 = -5586, x2 = -5398, z1 = 88, z2 = 256, y = 5504 },
	},
	rue = {
		{ x1 = -6146, x2 = -5950, z1 = 62, z2 = 258, y = 6068 },
		{ x1 = -5890, x2 = -5694, z1 = 62, z2 = 258, y = 6068 },
		{ x1 = -5634, x2 = -5438, z1 = 62, z2 = 258, y = 6068 },
	},
	portail = 38,
	centre = Vector(-5770, 5780, 160),
}



KAVEN.VitresV2 = KAVEN.VitresV2 or {}


if KAVEN.Cartes and KAVEN.Cartes.EstV3 and KAVEN.Cartes.EstV3() then
	for i = #KAVEN.VitresV2, 1, -1 do
		if not string.find(tostring(KAVEN.VitresV2[i][1]), "^banque_") then table.remove(KAVEN.VitresV2, i) end
	end
end
for i, r in ipairs(KAVEN.VitresBanque.guichets) do
	local cx, cz = (r.x1 + r.x2) / 2, (r.z1 + r.z2) / 2
	KAVEN.VitresV2[#KAVEN.VitresV2 + 1] = { "banque_" .. i, Vector(cx, r.y, cz), Angle(0, 0, 0),
		Vector(r.x1 - cx, -4, r.z1 + 2 - cz), Vector(r.x2 - cx, 4, r.z2 - 2 - cz) }
end

