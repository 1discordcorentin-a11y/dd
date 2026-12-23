-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00c-carte-v3.lua
























KAVEN.V3 = KAVEN.V3 or {}
local V3 = KAVEN.V3
local CA = KAVEN.Cartes


function V3.Actif()
	return CA.EstV3() and istable(V3.Donnees) and next(V3.Donnees) ~= nil
end


function V3.D(chemin)
	if not V3.Actif() then return nil end
	local t = V3.Donnees
	for k in string.gmatch(chemin, "[^%.]+") do
		if not istable(t) then return nil end
		t = t[tonumber(k) or k]
	end
	return t
end


function V3.Vec(t)
	if istable(t) and tonumber(t[1]) and tonumber(t[2]) and tonumber(t[3]) then
		return Vector(tonumber(t[1]), tonumber(t[2]), tonumber(t[3]))
	end
end



if CA.EstV3() then
	KAVEN.V2 = KAVEN.V2 or {}
	if V3.Actif() then







		local objets = istable(V3.Donnees.commissariat) and V3.Donnees.commissariat.objets
		if istable(objets) then objets.geolier = { pos = { -9944, 3704, -200 }, lacet = 135 } end
		KAVEN.V2.Donnees = { commissariat = V3.Donnees.commissariat, casino = V3.Donnees.casino }
	else
		KAVEN.V2.Donnees = {}
		MsgC(KAVEN.Charte and KAVEN.Charte.Alerte or Color(240, 106, 90),
			"[KAVEN] carte v3 : commun/00c-carte-v3-donnees.lua est vide ; relancer exporter_v3.py --ecrire.\n")
	end
end






local function boiteHlm()
	local h = V3.D("hlm")
	local b, v = istable(h) and h.boite, istable(h) and V3.Vec(h.vecteur)
	if not (istable(b) and v) then return nil end
	return b, v
end

local function dans(pos, b)
	local a, c = V3.Vec(b.min), V3.Vec(b.max)
	return a and c and pos:WithinAABox(a, c)
end



function V3.ZoneDe(pos)
	if not (isvector(pos) and V3.Actif()) then return nil end
	local b = boiteHlm()
	if b and pos.x >= b[1] and pos.x <= b[3] and pos.y >= b[2] and pos.y <= b[4] and pos.z >= -600 then return "hlm" end
	for _, nom in ipairs({ "boutiques", "centrale", "ferme" }) do
		local r = V3.D("rasees." .. nom)
		if istable(r) and dans(pos, r) then return nom end
	end
	return nil
end





function V3.HlmRemplace() return V3.D("hlm.remplace") == true end




function V3.Recaler(pos)
	local z = V3.ZoneDe(pos)
	if z == "hlm" then
		if V3.HlmRemplace() then return nil, z end
		local _, v = boiteHlm()
		return pos + v, z
	elseif z then
		return nil, z
	end
	return pos, nil
end



local DECOR = { prop_physics = true, prop_physics_multiplayer = true, prop_dynamic = true, prop_dynamic_override = true,
	prop_effect = true, pp_prop_effect = true, prop_ragdoll = true, gmod_light = true, gmod_lamp = true, gmod_cameraprop = true,
	gmod_balloon = true, gmod_button = true, gmod_emitter = true }
function V3.EstDecor(classe) return DECOR[classe or ""] == true end





local SOL_AVANT = { boutiques = 8, centrale = 8, ferme = 0 }
local files = {}

function V3.OublierGrille() files = {} end
function V3.ACote(zone, pos, ang, classe)

	if classe and V3.Destination then
		local p, a, regle = V3.Destination(classe, zone)
		if p then return p, a, regle end
	end
	local base = V3.Vec(V3.D("points.repli_" .. tostring(zone)))
	local pas = V3.Vec(V3.D("repli." .. tostring(zone) .. ".pas")) or Vector(64, 0, 0)
	if not base then return nil end
	local n = files[zone] or 0
	files[zone] = n + 1
	local haut = isvector(pos) and math.Clamp(pos.z - (SOL_AVANT[zone] or 0), 0, 64) or 0

	if zone == "hlm" and isvector(pos) then haut = math.Clamp((pos.z - 51) % 144, 0, 64) end
	return base + pas * n + Vector(0, 0, haut), ang or Angle(0, 0, 0), "a cote (" .. zone .. ")"
end


function V3.Ids(noms)
	local t = {}
	for _, n in ipairs(istable(noms) and noms or {}) do
		for _, id in ipairs(CA.Noms(n)) do t[#t + 1] = id end
	end
	return t
end

