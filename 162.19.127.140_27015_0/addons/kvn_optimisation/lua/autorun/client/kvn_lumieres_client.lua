-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_lumieres_client.lua







if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local DISTANCE = 1500
local NOMBRE = 4
local RECLASSER = 0.25

local ACTIF = CreateClientConVar("kaven_lumieres_proches", "1", true, false,
	"Neons des voitures et lumieres du labo : seulement les plus proches (0 : toutes, comme avant)", 0, 1)

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end


K.lumieresOrigine = K.lumieresOrigine or {}
local ORIGINE = K.lumieresOrigine





local function limiteur()
	local L = { demandes = {}, permis = {}, n = 0, prochain = 0, liste = {}, dist = {} }
	local function plusProche(a, b) return L.dist[a] < L.dist[b] end
	function L.Classer(t)
		L.prochain = t + RECLASSER
		local oeil = EyePos()
		local liste, dist = L.liste, L.dist
		for i = #liste, 1, -1 do liste[i] = nil end
		for e, vu in pairs(L.demandes) do
			if not IsValid(e) or t - vu > 1 then
				L.demandes[e], dist[e] = nil, nil
			elseif not e:IsDormant() then
				local d = e:GetPos():DistToSqr(oeil)
				if d < DISTANCE * DISTANCE then liste[#liste + 1] = e dist[e] = d end
			end
		end
		table.sort(liste, plusProche)
		for e in pairs(L.permis) do L.permis[e] = nil end
		for i, e in ipairs(liste) do L.permis[e] = i <= NOMBRE end
		L.n = math.min(#liste, NOMBRE)
	end
	function L.Permis(ent)
		if not ACTIF:GetBool() then return true end
		if not IsValid(ent) then return false end
		local t = RealTime()
		L.demandes[ent] = t
		if t >= L.prochain then L.Classer(t) end
		local p = L.permis[ent]
		if p == nil then

			if L.n >= NOMBRE or ent:IsDormant() or ent:GetPos():DistToSqr(EyePos()) >= DISTANCE * DISTANCE then return false end
			L.permis[ent] = true
			L.n = L.n + 1
			return true
		end
		return p
	end
	return L
end

K.lumieresNeons = limiteur()
K.lumieresLabo = limiteur()





local DLvrai
local function lampeNeon(index, elight)
	local e = Entity(index)
	if not K.lumieresNeons.Permis(e) then return nil end
	return DLvrai(index, elight)
end

local function neons()
	local t = hook.GetTable().Think
	local actuel = t and t["RCD:Client:Think"]
	local vrai = ORIGINE[actuel] or actuel
	if not empreinte(vrai, "realistic_cardealer/client/cl_dealer.lua", 925, 973) then
		note("lumieres_neons", false, "Realistic Car Dealer absent ou change : neons d'origine")
		return
	end
	local function env(...)
		DLvrai = DynamicLight
		DynamicLight = lampeNeon
		local ok, err = pcall(vrai, ...)
		DynamicLight = DLvrai
		if not ok then error(err, 0) end
	end
	ORIGINE[env] = vrai
	hook.Add("Think", "RCD:Client:Think", env)
	note("lumieres_neons", true, string.format("neons des voitures : %d au plus, a moins de %d u", NOMBRE, DISTANCE))
end




local LABO = {
	{ "Tent", "DrawDynamicLight", "zmlab2/tent/cl_tent.lua", 192, 212 },
	{ "Furnace", "DrawLight", "zmlab2/furnace/cl_furnace.lua", 32, 46 },
	{ "Frezzer", "DrawLight", "zmlab2/frezzer/cl_frezzer.lua", 53, 67 },
}

local function labo()
	if not istable(zmlab2) then
		note("lumieres_labo", false, "Zero's Methlab 2 absent")
		return
	end
	local faits, rates = 0, {}
	for _, l in ipairs(LABO) do
		local tbl = zmlab2[l[1]]
		local actuel = istable(tbl) and tbl[l[2]]
		local vrai = ORIGINE[actuel] or actuel
		if empreinte(vrai, l[3], l[4], l[5]) then
			local env = function(ent, ...)
				if K.lumieresLabo.Permis(ent) then return vrai(ent, ...) end
			end
			ORIGINE[env] = vrai
			tbl[l[2]] = env
			faits = faits + 1
		else
			rates[#rates + 1] = l[1]
		end
	end
	note("lumieres_labo", faits > 0, string.format("lumieres du labo : %d au plus, a moins de %d u (%d/3%s)", NOMBRE,
		DISTANCE, faits, #rates > 0 and ", d'origine : " .. table.concat(rates, ", ") or ""))
end



local function appliquer()
	for _, c in ipairs({ { "lumieres_neons", neons }, { "lumieres_labo", labo } }) do
		local ok, err = pcall(c[2])
		if not ok then note(c[1], false, "erreur : " .. tostring(err)) end
	end
end
K.Lumieres = appliquer


hook.Add("InitPostEntity", "kvn_lumieres_client", function()
	timer.Simple(1, appliquer)
	timer.Simple(15, appliquer)
end)
if IsValid(LocalPlayer()) then appliquer() end

