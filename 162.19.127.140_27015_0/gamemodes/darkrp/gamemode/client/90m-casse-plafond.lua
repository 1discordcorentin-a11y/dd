-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/90m-casse-plafond.lua










if game.GetMap() ~= "rp_rockford_kaven" then return end

local ZONE_MIN, ZONE_MAX = Vector(-12300, 2250, -11100), Vector(-10780, 2980, -10550)
local EP = 16
local BANDES = {}

local function caisson(cx0, cy0, cx1, cy1, z)
	local zc, mx, my = z + EP / 2, (cx0 + cx1) / 2, (cy0 + cy1) / 2
	BANDES[#BANDES + 1] = { Vector(cx0, my, zc), Vector(1, 0, 0), cy1 - cy0 }
	BANDES[#BANDES + 1] = { Vector(cx1, my, zc), Vector(-1, 0, 0), cy1 - cy0 }
	BANDES[#BANDES + 1] = { Vector(mx, cy0, zc), Vector(0, 1, 0), cx1 - cx0 }
	BANDES[#BANDES + 1] = { Vector(mx, cy1, zc), Vector(0, -1, 0), cx1 - cx0 }
end
caisson(-11904, 2572, -11504, 2828, -10680)
caisson(-11184, 2572, -10928, 2828, -10744)

local COULEUR = Color(62, 42, 20)

hook.Add("PostDrawOpaqueRenderables", "kvn_etoile_plafond", function(profondeur, _, ciel3d)
	if profondeur or ciel3d then return end
	if not EyePos():WithinAABox(ZONE_MIN, ZONE_MAX) then return end
	render.SetColorMaterial()
	for _, b in ipairs(BANDES) do render.DrawQuadEasy(b[1], b[2], b[3], EP, COULEUR) end
end)

