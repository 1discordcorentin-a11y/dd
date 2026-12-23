-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/45c-portes-commissariat.lua










local MODELE = "models/props_downtown/door_interior_112_01.mdl"
local LARGEUR, EPAISSEUR = 55.5, 8.6
local VISIBLE_DEBUT, VISIBLE_FIN = 0.8, 55.3



local PORTES = {
	{ Vector(-9700.00, 2908.25, 8.50), 0, 4 },
	{ Vector(-9844.00, 2675.75, 8.50), 180, 4 },
	{ Vector(-9844.00, 3420.25, 8.50), 0, 4 },
	{ Vector(-9948.00, 2795.75, 8.50), 180, 4 },
	{ Vector(-9948.00, 3040.25, 8.50), 0, 4 },
	{ Vector(-9948.00, 3200.25, 8.50), 0, 4 },
	{ Vector(-9948.00, 3420.25, 8.50), 0, 4 },
	{ Vector(-10239.75, 3552.00, 8.50), 270, 4 },
	{ Vector(-9923.75, 3648.00, 8.50), 270, 4 },
	{ Vector(-10296.00, 2836.25, 8.50), 0, 8 },
	{ Vector(-10296.00, 3627.75, 8.50), 180, 8 },
	{ Vector(-11207.75, 3208.00, 8.50), 270, 8 },
	{ Vector(-10999.75, 3552.00, 8.50), 270, 4 },
	{ Vector(-10424.25, 3552.00, 8.50), 90, 4 },
	{ Vector(-10935.75, 3648.00, 8.50), 270, 4 },
	{ Vector(-10424.25, 3648.00, 8.50), 90, 4 },
	{ Vector(-9907.75, 2908.00, -215.50), 270, 8 },
	{ Vector(-10943.75, 3644.00, -215.50), 270, 8 },
}

local function ajuster(e, demi)
	local m = Matrix()


	local sx = math.max(1, (2 * demi - 0.3) / EPAISSEUR)
	local sy = (LARGEUR + 0.5 + 1.6) / (VISIBLE_FIN - VISIBLE_DEBUT)
	m:Translate(Vector(0, -0.25 - 0.8 - VISIBLE_DEBUT * sy, 0))
	m:Scale(Vector(sx, sy, 1))
	e:EnableMatrix("RenderMultiply", m)
	e:SetRenderBounds(Vector(-10, -4, -2), Vector(10, 60, 116))
end

local function passer()
	local CA = KAVEN.Cartes

	if not (CA and CA.Generation and CA.Generation() == 2) then return end
	for _, e in ipairs(ents.FindByClass("prop_door_rotating")) do
		if not e.kvnCadre and e:GetModel() == MODELE then
			local p = e:GetPos()
			for _, d in ipairs(PORTES) do
				if p:DistToSqr(d[1]) < 4 then ajuster(e, d[3]) e.kvnCadre = true break end
			end
		end
	end
end



timer.Create("kaven_portes_commissariat", 3, 0, passer)
hook.Add("InitPostEntity", "kaven_portes_commissariat", function() timer.Simple(2, passer) end)

