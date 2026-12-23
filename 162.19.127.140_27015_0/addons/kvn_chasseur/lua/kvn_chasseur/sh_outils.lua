-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/sh_outils.lua












KvnChasseur = KvnChasseur or {}
local C = KvnChasseur.Config



local NBSP = "\194\160"
KvnChasseur.NBSP = NBSP

local function groupes(s)
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. NBSP .. "%2") until k == 0
	return s
end


function KvnChasseur.Argent(n)
	local v = math.floor((tonumber(n) or 0) + 0.5)
	local signe = v < 0 and "-" or ""
	return signe .. groupes(tostring(math.abs(v))) .. NBSP .. "$"
end


function KvnChasseur.Temps(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. NBSP .. "s" end
	if s < 3600 then return math.floor(s / 60) .. NBSP .. "min" end
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if m == 0 then return groupes(tostring(h)) .. NBSP .. "h" end
	return groupes(tostring(h)) .. NBSP .. "h" .. NBSP .. string.format("%02d", m)
end


function KvnChasseur.Distance(u)
	local m = math.max(0, (tonumber(u) or 0) * 0.0254)
	if m < 1000 then return math.floor(m + 0.5) .. NBSP .. "m" end
	local km = math.floor(m / 100 + 0.5) / 10
	local s = string.format("%.1f", km)
	s = string.gsub(s, "%.0$", "")
	return (string.gsub(s, "%.", ",")) .. NBSP .. "km"
end


function KvnChasseur.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end


function KvnChasseur.Texte(v, max)
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.match(KvnChasseur.Tronquer(v, max), "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end


function KvnChasseur.Entier(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return math.Clamp(math.floor(v), min, max)
end




function KvnChasseur.Grade(primes)
	primes = tonumber(primes) or 0
	local g = 1
	for _, gr in ipairs(C.Grades) do
		if primes >= gr.seuil then g = gr.id end
	end
	return g
end

function KvnChasseur.InfoGrade(id)
	return C.Grades[math.Clamp(math.floor(tonumber(id) or 1), 1, #C.Grades)]
end


function KvnChasseur.GradeSuivant(primes)
	return C.Grades[KvnChasseur.Grade(primes) + 1]
end


function KvnChasseur.Prochain(primes)
	local g = KvnChasseur.GradeSuivant(primes)
	return g and g.seuil or nil
end




function KvnChasseur.MontantMinutes(minutes)
	minutes = math.max(0, tonumber(minutes) or C.MinutesDefaut)
	local v = math.Clamp(C.PrimeBase + C.PrimeParMinute * minutes, C.PrimeMin, C.PrimeMax)
	return math.floor(v / C.PrimeArrondi + 0.5) * C.PrimeArrondi
end


function KvnChasseur.Moitie(montant)
	return math.floor((tonumber(montant) or 0) * C.PartAbattu / 100 + 0.5) * 100
end




local equipeCache, equipeEssaiT = nil, -1
function KvnChasseur.Equipe()
	if TEAM_CHASSEUR then return TEAM_CHASSEUR end
	local jobs = RPExtraTeams
	if equipeCache and jobs and jobs[equipeCache] and jobs[equipeCache].command == C.Metier then return equipeCache end
	equipeCache = nil
	if not jobs or CurTime() < equipeEssaiT then return nil end
	equipeEssaiT = CurTime() + 10
	for i, job in pairs(jobs) do
		if job.command == C.Metier then
			equipeCache = i
			return i
		end
	end
	return nil
end


function KvnChasseur.EstChasseur(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local e = TEAM_CHASSEUR or KvnChasseur.Equipe()
	return e ~= nil and ply:Team() == e
end



function KvnChasseur.Bodygroups(p)
	if not IsValid(p) or not p.GetBodyGroups then return "" end
	local t = {}
	for _, bg in ipairs(p:GetBodyGroups() or {}) do
		local v = p:GetBodygroup(bg.id) or 0
		t[bg.id + 1] = v < 10 and tostring(v) or string.char(87 + v)
	end
	for i = 1, #t do t[i] = t[i] or "0" end
	return table.concat(t)
end













local carteMin
local function carte()
	if not carteMin or carteMin == "" then carteMin = string.lower(game.GetMap() or "") end
	return carteMin
end

local sourceZones, zones, parRang = false, {}, {}

local function preparer(src)
	local liste, index = {}, {}
	if type(src) ~= "table" then return liste, index end
	for n, z in ipairs(src) do
		local rang = type(z) == "table" and tonumber(z.rang) or nil
		local boites = {}
		local mn, mx = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
		local sx, sy, sz, sp = 0, 0, 0, 0
		for _, b in ipairs(rang and type(z.boites) == "table" and z.boites or {}) do
			local v = type(b) == "table" and { tonumber(b[1]), tonumber(b[2]), tonumber(b[3]), tonumber(b[4]), tonumber(b[5]), tonumber(b[6]) } or {}
			if v[1] and v[2] and v[3] and v[4] and v[5] and v[6] then
				local x1, x2 = math.min(v[1], v[4]), math.max(v[1], v[4])
				local y1, y2 = math.min(v[2], v[5]), math.max(v[2], v[5])
				local z1, z2 = math.min(v[3], v[6]), math.max(v[3], v[6])
				boites[#boites + 1] = { x1, y1, z1, x2, y2, z2 }
				mn[1], mn[2], mn[3] = math.min(mn[1], x1), math.min(mn[2], y1), math.min(mn[3], z1)
				mx[1], mx[2], mx[3] = math.max(mx[1], x2), math.max(mx[2], y2), math.max(mx[3], z2)
				local s = math.max((x2 - x1) * (y2 - y1), 1)
				sx, sy, sz, sp = sx + (x1 + x2) / 2 * s, sy + (y1 + y2) / 2 * s, sz + (z1 + z2) / 2 * s, sp + s
			end
		end
		if rang and #boites > 0 then
			local zone = {
				n = n, rang = rang, commun = z.commun == true or rang == 0,
				batiment = (type(z.batiment) == "string" and z.batiment ~= "") and z.batiment or nil,
				boites = boites, min = mn, max = mx, cx = sx / sp, cy = sy / sp, cz = sz / sp,
			}
			liste[#liste + 1] = zone
			if not zone.commun then
				index[rang] = index[rang] or {}
				table.insert(index[rang], zone)
			end
		end
	end
	return liste, index
end

local function lireZones()
	local src = KvnChasseur.Zones and KvnChasseur.Zones[carte()]
	if src ~= sourceZones then
		sourceZones = src
		zones, parRang = preparer(src)
	end
	return zones, parRang
end

local function dansZone(z, x, y, h)
	local a, b = z.min, z.max
	if x < a[1] or x > b[1] or y < a[2] or y > b[2] or h < a[3] or h > b[3] then return false end
	for _, bt in ipairs(z.boites) do
		if x >= bt[1] and x <= bt[4] and y >= bt[2] and y <= bt[5] and h >= bt[3] and h <= bt[6] then return true end
	end
	return false
end


function KvnChasseur.ZoneA(pos)
	if not pos then return nil end
	local x, y, h = pos.x, pos.y, pos.z + 16
	local commune
	for _, z in ipairs((lireZones())) do
		if dansZone(z, x, y, h) then
			if not z.commun then return z end
			commune = commune or z
		end
	end
	return commune
end


function KvnChasseur.RangA(pos)
	local z = KvnChasseur.ZoneA(pos)
	if z then return z.rang, z end
	return nil
end


function KvnChasseur.DansPropriete(pos, rang)
	if not pos or not rang then return false end
	local _, index = lireZones()
	local x, y, h = pos.x, pos.y, pos.z + 16
	for _, z in ipairs(index[rang] or {}) do
		if dansZone(z, x, y, h) then return true end
	end
	return false
end



function KvnChasseur.ZoneProche(pos, rayon, etage)
	if not pos or not rayon then return nil end
	local x, y, h = pos.x, pos.y, pos.z + 16
	local meilleure, dmin = nil, rayon * rayon
	for _, z in ipairs((lireZones())) do
		if not z.commun and (not etage or math.abs(h - z.cz) <= etage) then
			local dx, dy = z.cx - x, z.cy - y
			local d = dx * dx + dy * dy
			if d <= dmin then meilleure, dmin = z, d end
		end
	end
	return meilleure
end


function KvnChasseur.PreparerZones()
	return #(lireZones())
end




function KvnChasseur.Essayer(nom, f, ...)
	local ok, err = pcall(f, ...)
	if not ok then ErrorNoHalt("[Kaven Chasseur] " .. nom .. " : " .. tostring(err) .. "\n") end
	return ok
end


function KvnChasseur.Protege(nom, f)
	return function(...)
		local ok, err = pcall(f, ...)
		if not ok then ErrorNoHalt("[Kaven Chasseur] " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end


function KvnChasseur.ProtegeDecision(nom, f)
	return function(...)
		local ok, a, b = pcall(f, ...)
		if not ok then
			ErrorNoHalt("[Kaven Chasseur] " .. nom .. " : " .. tostring(a) .. "\n")
			return
		end
		if a == nil then return end
		return a, b
	end
end

