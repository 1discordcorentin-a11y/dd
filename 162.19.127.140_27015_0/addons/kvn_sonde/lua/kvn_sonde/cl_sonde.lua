-- oink.industries
-- lua source: addons/kvn_sonde/lua/kvn_sonde/cl_sonde.lua
-- KAVEN. La sonde, cote joueur (kvn_sonde, 29/11/2026).
--
-- Deux choses, rien d'autre :
--   * les images par seconde : une minuterie lit la duree de l'image tous les dixiemes de seconde (aucun crochet,
--     rien par image) ; toutes les 30 s, 14 octets partent au serveur : moyenne exacte (images comptees), 1 % les
--     plus lentes, pire image, part du temps sous 30 images/s, memoire Lua, temps au premier plan, jeu 64 bits ;
--   * a la demande du serveur, et pour le jeu d'un fondateur seulement, un profil de quelques secondes : chaque
--     crochet, fonction du gamemode, recepteur reseau et methode de dessin des entites, avec son temps propre.
--     Tout est remis d'origine a la fin du profil.

if SERVER then return end

KvnSondeCl = KvnSondeCl or {}
local C = KvnSondeCl
timer.Remove("kvn_sonde_fps")
timer.Remove("kvn_sonde_envoi")

local horloge, floor, min, max = SysTime, math.floor, math.min, math.max
local RealFrameTime, FrameNumber, RealTime = RealFrameTime, FrameNumber, RealTime

------------------------------------------------------------------ les images par seconde

local echant, nEch = {}, 0
local premierPlan = 0
local f0, t0 = FrameNumber(), RealTime()

timer.Create("kvn_sonde_fps", 0.1, 0, function()
	if nEch < 400 then
		nEch = nEch + 1
		echant[nEch] = RealFrameTime()
	end
	if system.HasFocus() then premierPlan = premierPlan + 1 end
end)

timer.Create("kvn_sonde_envoi", 30, 0, function()
	local f, t = FrameNumber(), RealTime()
	local duree = t - t0
	if duree <= 0 or nEch == 0 then return end
	local fps = (f - f0) / duree
	local l = {}
	local sous30 = 0
	for i = 1, nEch do
		l[i] = echant[i]
		if echant[i] > 1 / 30 then sous30 = sous30 + 1 end
	end
	table.sort(l)
	local p99 = l[max(1, math.ceil(nEch * 0.99))] or 0
	local pire = l[nEch] or 0
	net.Start("kvn_sonde_c")
	net.WriteUInt(1, 4)
	net.WriteUInt(min(65535, floor(fps * 10)), 16)
	net.WriteUInt(min(65535, floor(p99 * 10000)), 16)
	net.WriteUInt(min(65535, floor(pire * 1000)), 16)
	net.WriteUInt(min(100, floor(sous30 / nEch * 100)), 7)
	net.WriteUInt(min(65535, floor(collectgarbage("count") / 1024)), 16)
	net.WriteUInt(min(100, floor(premierPlan / nEch * 100)), 7)
	net.WriteBool(jit and jit.arch == "x64" or false)
	net.SendToServer()
	f0, t0, nEch, premierPlan = f, t, 0, 0
end)

------------------------------------------------------------------ le profil (fondateurs)

local ouvert = false
local prof = 0
local enfants = { [0] = 0 }
local recs = {}
local poses = {}

local function fermer(r, d, ta, ...)
	local dt = horloge() - ta
	prof = d - 1
	r.n = r.n + 1
	r.t = r.t + dt
	r.s = r.s + (dt - enfants[d])
	if dt > r.mx then r.mx = dt end
	enfants[d - 1] = (enfants[d - 1] or 0) + dt
	return ...
end

local function source(f)
	local i = debug.getinfo(f, "S")
	if not i then return "?" end
	local s = i.short_src or "?"
	return string.sub(s, 1, 140) .. ":" .. tostring(i.linedefined or 0)
end

local function rec(g, nom, id, f)
	local cle = g .. "\1" .. nom .. "\1" .. id
	local r = recs[cle]
	if not r then r = { g = g, nom = nom, id = id, src = source(f), n = 0, t = 0, s = 0, mx = 0 } recs[cle] = r end
	return r
end

local function poser(tbl, cle, r, f, brut)
	local env = function(...)
		if not ouvert then return f(...) end
		local d = prof + 1
		prof = d
		enfants[d] = 0
		return fermer(r, d, horloge(), f(...))
	end
	tbl[cle] = env
	poses[#poses + 1] = { tbl, cle, f, env, brut }
end

local function nomId(id)
	if isstring(id) then return string.sub(id, 1, 80) end
	if IsValid(id) and id.GetClass then return "<" .. id:GetClass() .. ">" end
	return "<" .. type(id) .. ">"
end

local METHODES = { "Draw", "DrawTranslucent", "Think", "RenderOverride", "DrawHUD", "DrawWorldModel",
	"DrawWorldModelTranslucent", "ViewModelDrawn", "PreDrawViewModel", "PostDrawViewModel", "CalcView", "FireAnimationEvent" }

local function toutRetirer()
	ouvert = false
	for i = #poses, 1, -1 do
		local p = poses[i]
		local tbl, cle, f, env, brut = p[1], p[2], p[3], p[4], p[5]
		if brut == nil then
			if tbl[cle] == env then tbl[cle] = f end
		elseif rawget(tbl, cle) == env then
			rawset(tbl, cle, brut ~= "classe" and brut or nil)
		end
		poses[i] = nil
	end
end

local function profil(duree)
	if ouvert or #poses > 0 then return end
	recs = {}
	for ev, t in pairs(hook.GetTable()) do
		for id, f in pairs(t) do
			if isfunction(f) then poser(t, id, rec("hook", tostring(ev), nomId(id), f), f) end
		end
	end
	local gm = gmod.GetGamemode()
	if istable(gm) then
		for nom, f in pairs(gm) do
			if isfunction(f) and isstring(nom) and string.match(nom, "^%u") then poser(gm, nom, rec("gm", nom, "", f), f) end
		end
	end
	for nom, f in pairs(net.Receivers) do
		if isfunction(f) then poser(net.Receivers, nom, rec("net", nom, "", f), f) end
	end
	local nEnts = 0
	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) then
			local tab = ent:GetTable()
			if istable(tab) then
				local cl
				for _, m in ipairs(METHODES) do
					local f = tab[m]
					if isfunction(f) then
						cl = cl or ent:GetClass()
						local brut = rawget(tab, m)
						poser(tab, m, rec("ent", cl, m, f), f, brut == nil and "classe" or brut)
					end
				end
				if cl then nEnts = nEnts + 1 end
			end
		end
	end
	local fa, ta = FrameNumber(), RealTime()
	local pire = 0
	timer.Create("kvn_sonde_profil_pire", 0, 0, function()
		local d = RealFrameTime()
		if d > pire then pire = d end
	end)
	prof = 0
	ouvert = true
	timer.Simple(duree, function()
		toutRetirer()
		timer.Remove("kvn_sonde_profil_pire")
		local images = max(1, FrameNumber() - fa)
		local reel = max(0.001, RealTime() - ta)
		local l, total = {}, 0
		for _, r in pairs(recs) do
			if r.n > 0 then l[#l + 1] = r total = total + r.s end
		end
		table.sort(l, function(a, b) return a.s > b.s end)
		local items = {}
		for i = 1, min(#l, 300) do
			local r = l[i]
			items[i] = { r.g, r.nom, r.id, r.src, r.n, floor(r.t * 1e6) / 1000, floor(r.s * 1e6) / 1000, floor(r.mx * 1e6) / 1000 }
		end
		local res = util.TableToJSON({ duree = reel, images = images, fps = images / reel, pire_ms = pire * 1000,
			lua_ms_image = total / images * 1000, poses = #l, ents = nEnts, items = items })
		local z = res and util.Compress(res)
		if not z or #z > 60000 then return end
		net.Start("kvn_sonde_c")
		net.WriteUInt(2, 4)
		net.WriteUInt(#z, 17)
		net.WriteData(z, #z)
		net.SendToServer()
		MsgN("[kvn_sonde] profil envoye : " .. #items .. " elements, " .. floor(images / reel) .. " images/s")
	end)
end

net.Receive("kvn_sonde_c", function()
	local op = net.ReadUInt(4)
	if op == 2 then
		local d = math.Clamp(net.ReadUInt(6), 3, 30)
		local ok, e = pcall(profil, d)
		if not ok then toutRetirer() MsgN("[kvn_sonde] profil impossible : " .. tostring(e)) end
	end
end)

