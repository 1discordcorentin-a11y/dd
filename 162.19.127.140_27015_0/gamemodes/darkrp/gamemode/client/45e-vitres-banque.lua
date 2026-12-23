-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/45e-vitres-banque.lua














local VB = KAVEN.VitresBanque
local CA = KAVEN.Cartes
local PORTEE = 4000 * 4000
local VOILE = Color(255, 255, 255, 51)



local function reflet()
	local nom = "maps/" .. game.GetMap() .. "/c-6756_5696_224"
	local chemin = "materials/" .. nom .. ".vtf"
	if file.Exists(chemin, "BSP") or file.Exists(chemin, "GAME") then return nom end
	return "env_cubemap"
end

local plein, voile
local function matieres()
	if not plein then
		plein = CreateMaterial("kvn_banque_verre_reflet", "UnlitGeneric", {
			["$basetexture"] = "ocrp/glass1",
			["$envmap"] = reflet(),
		})
		voile = CreateMaterial("kvn_banque_verre_voile", "UnlitGeneric", {
			["$basetexture"] = "ocrp/glass1",
			["$envmap"] = reflet(),
			["$translucent"] = 1,
			["$vertexalpha"] = 1,
			["$vertexcolor"] = 1,
		})
	end
	return plein, voile
end



local portail
local function portailRue()
	if portail ~= nil then return portail end
	portail = false
	local f = file.Open("maps/" .. game.GetMap() .. ".bsp", "rb", "GAME")
	if not f then return portail end
	f:Seek(8 + 21 * 16)
	local ofs, long = f:ReadLong(), f:ReadLong()
	if ofs and long and ofs > 0 and long > 0 and long < 65536 then
		f:Seek(ofs)
		for _ = 1, math.floor(long / 12) do
			if f:ReadUShort() == VB.portail then portail = true break end
			f:Skip(10)
		end
	end
	f:Close()
	return portail
end


local VERS_NORD, VERS_SUD = Vector(0, 1, 0), Vector(0, -1, 0)

local function rectangle(r, normale, couleur)
	render.DrawQuadEasy(Vector((r.x1 + r.x2) / 2, r.y, (r.z1 + r.z2) / 2), normale, r.x2 - r.x1, r.z2 - r.z1, couleur, 180)
end

local function proche()
	if not VB or not (CA and CA.EstV2 and CA.EstV2()) then return false end
	return EyePos():DistToSqr(VB.centre) <= PORTEE
end



hook.Add("PostDrawOpaqueRenderables", "kaven_vitres_banque", function(profondeur, ciel, ciel3d)
	if profondeur or ciel3d or not proche() or portailRue() then return end
	render.SetMaterial((matieres()))
	for _, r in ipairs(VB.rue) do
		rectangle(r, VERS_NORD, color_white)
		rectangle(r, VERS_SUD, color_white)
	end
end)


hook.Add("PostDrawTranslucentRenderables", "kaven_vitres_banque_guichets", function(profondeur, ciel)
	if profondeur or ciel or not proche() then return end
	local _, m = matieres()
	render.SetMaterial(m)
	for _, r in ipairs(VB.guichets) do
		rectangle(r, VERS_NORD, VOILE)
		rectangle(r, VERS_SUD, VOILE)
	end
end)

