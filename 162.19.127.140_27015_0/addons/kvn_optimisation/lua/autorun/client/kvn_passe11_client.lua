-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe11_client.lua































if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS

local CV = CreateClientConVar("kaven_occultation", "1", true, false, "Ne pas dessiner les joueurs caches derriere les murs (0 pour tout dessiner).")

local RealTime, SysTime, IsValid, band = RealTime, SysTime, IsValid, bit.band
local Vector = Vector

local PROCHE2 = 400 * 400
local LOIN2 = 40000 * 40000
local MARGE_LUI = 8
local MARGE_MOI = 24
local DUREE_VERDICT = 1.0
local RETEST_CACHE, RETEST_VU = 0.5, 0.3
local BUDGET_RAYONS, BUDGET_S = 48, 0.0004
local SURF_PASSE = 0x0002 + 0x0004 + 0x0010 + 0x0080

local etat = setmetatable({}, { __mode = "k" })
local oeil = nil
local stats = { rayons = 0, s = 0, caches = 0, images = 0, verif = 0, faux = 0, sautes = 0,
	ab = { on = { n = 0, d = 0 }, off = { n = 0, d = 0 } } }
K.p11Stats = stats






local DEFAUT = -1
local function mode()
	local m = GetGlobalInt("kvn_occ_mode", 0)
	if m == 0 then m = DEFAUT end
	return m
end
local function actif()
	return CV:GetBool() and mode() > 0
end





local tr = {}
local q = { output = tr, filter = {}, whitelist = true, mask = CONTENTS_SOLID, start = Vector(), endpos = Vector() }
local rayons = 0
local sqrt = math.sqrt





local MAT_ALPHATEST, MAT_TRANSLUCENT = 256, 2097152
local transparent = {}




transparent["**studio**"] = true
local function voitAuTravers(nom)
	local v = transparent[nom]
	if v == nil then
		v = false
		local m = nom and nom ~= "" and Material(nom)
		if m and not m:IsError() then
			local fl = m:GetInt("$flags") or 0
			v = band(fl, MAT_ALPHATEST + MAT_TRANSLUCENT) ~= 0 or (m:GetInt("$alphatest") or 0) ~= 0
				or (m:GetInt("$translucent") or 0) ~= 0 or (m:GetFloat("$alpha") or 1) < 1
		end
		transparent[nom] = v
	end
	return v
end
K.p11Transparent = transparent
local derniereTexture = ""


local function libre(ax, ay, az, bx, by, bz)
	local dx, dy, dz = bx - ax, by - ay, bz - az
	local long = sqrt(dx * dx + dy * dy + dz * dz)
	if long < 1 then return true end
	local s0 = 0
	q.endpos:SetUnpacked(bx, by, bz)
	for _ = 1, 4 do
		q.start:SetUnpacked(ax + dx * s0, ay + dy * s0, az + dz * s0)
		util.TraceLine(q)
		rayons = rayons + 1
		if not tr.Hit or tr.Fraction >= 0.999 then return true end
		local f = s0 + tr.Fraction * (1 - s0)
		if tr.HitWorld and band(tr.SurfaceFlags or 0, SURF_PASSE) == 0 and not voitAuTravers(tr.HitTexture) then
			derniereTexture = tr.HitTexture or ""
			return false, f
		end

		s0 = f + 2 / long
		if s0 >= 0.999 then return true end
	end
	return true
end



local COLS = { 0, 0, -1, 1, 0, -1, 1, -1, 1 }
local LIGNES = { 2, 3, 2, 2, 1, 3, 3, 1, 1 }
local function cache(o, ply, m)
	local p = ply:GetPos()
	local px, py, pz = p.x, p.y, p.z
	local ox, oy, oz = o.x, o.y, o.z

	local dx, dy = px - ox, py - oy
	local l = sqrt(dx * dx + dy * dy)
	local rx, ry = 1, 0
	if l > 1 then rx, ry = dy / l, -dx / l end
	local w = 23 + m
	local z = { pz - 8, pz + 36, pz + 72 + m }
	local fmin, tex = 1, nil
	for i = 1, 9 do
		local c = COLS[i] * w
		local ok, f = libre(ox, oy, oz, px + rx * c, py + ry * c, z[LIGNES[i]])
		if ok then return false end
		if f < fmin then fmin = f end
		tex = tex or derniereTexture
	end
	return true, fmin, tex
end





local function tester(ply, t)
	local e = etat[ply]
	if not e then e = { eye = Vector(), pos = Vector() } etat[ply] = e end
	local v = ply:GetVelocity():Length()
	local margeLui = MARGE_LUI + v * 0.25
	local c, fmin, tex = cache(oeil, ply, margeLui + MARGE_MOI)
	e.tex = tex
	if c and not e.cache then e.depuis = FrameNumber() end
	e.cache = c
	e.t = t
	if c then


		local f = math.Clamp(fmin, 0.02, 0.95)
		local tolMoi = MARGE_MOI * f / (1 - f)
		e.fmin = fmin
		e.eye:Set(oeil)
		e.pos:Set(ply:GetPos())
		e.tolMoi2 = tolMoi * tolMoi
		e.tolLui2 = margeLui * margeLui
		e.prochain = t + RETEST_CACHE
	else
		e.prochain = t + RETEST_VU
	end
end


local function sauter(ply)
	local e = etat[ply]
	if not e or not e.cache then return false end
	if RealTime() - e.t > DUREE_VERDICT then return false end
	if EyePos():DistToSqr(e.eye) > e.tolMoi2 then return false end
	if ply:GetPos():DistToSqr(e.pos) > e.tolLui2 then return false end
	return true
end

local enMarche = false
local enEssai = false
local controleActif = false




local candidats, relu, tranche = {}, -1, 1
local cachesListe = {}
local TRANCHE = 10
local avant, cosChamp = Vector(1, 0, 0), 0
local function candidat(ply, moi)
	if ply == moi or not IsValid(ply) or ply:IsDormant() or not ply:Alive() or ply:GetNoDraw() or ply:InVehicle() then return false end
	local p = ply:GetPos()
	local dx, dy, dz = p.x - oeil.x, p.y - oeil.y, p.z - oeil.z
	local d2 = dx * dx + dy * dy + dz * dz
	if d2 <= PROCHE2 or d2 >= LOIN2 then return false end

	return (dx * avant.x + dy * avant.y + dz * avant.z) / sqrt(d2) > cosChamp
end
local function image()
	if not oeil then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local t0 = SysTime()
	local t = RealTime()
	rayons = 0
	if t - relu > 0.25 then
		relu = t
		local n = 0
		for _, ply in player.Iterator() do
			if ply ~= moi and not ply:IsDormant() then n = n + 1 candidats[n] = ply end
		end
		for i = #candidats, n + 1, -1 do candidats[i] = nil end
	end

	local nc = 0
	for ply in pairs(cachesListe) do
		local e = etat[ply]
		if not e or not e.cache or not candidat(ply, moi) then
			cachesListe[ply] = nil
			if e then e.cache = false e.prochain = 0 end
		elseif t >= e.prochain or oeil:DistToSqr(e.eye) > e.tolMoi2 * 0.5 or ply:GetPos():DistToSqr(e.pos) > e.tolLui2 * 0.5 then
			if rayons < BUDGET_RAYONS and SysTime() - t0 < BUDGET_S then
				tester(ply, t)
				if not e.cache then cachesListe[ply] = nil end
			end
		end
		if cachesListe[ply] then nc = nc + 1 end
	end

	local n = #candidats
	for _ = 1, math.min(TRANCHE, n) do
		if tranche > n then tranche = 1 end
		local ply = candidats[tranche]
		tranche = tranche + 1
		if not cachesListe[ply] then
			local e = etat[ply]
			if not candidat(ply, moi) then
				if e then e.cache = false e.prochain = 0 end
			elseif (not e or t >= e.prochain) and rayons < BUDGET_RAYONS and SysTime() - t0 < BUDGET_S then
				tester(ply, t)
				if etat[ply].cache then cachesListe[ply] = true nc = nc + 1 end
			end
		end
	end
	stats.rayons = stats.rayons + rayons
	stats.s = stats.s + (SysTime() - t0)
	stats.caches = stats.caches + nc
	stats.images = stats.images + 1
end



local poignees = setmetatable({}, { __mode = "k" })
local HAUTEURS = { 12, 30, 46, 62 }
K.p11Faux = K.p11Faux or {}
local function controler(profondeur, ciel)
	if profondeur or ciel or not oeil then return end
	if EyePos():DistToSqr(oeil) > 1 then return end
	for ply in pairs(cachesListe) do
		if IsValid(ply) and sauter(ply) then
			local h = poignees[ply]
			if not h then h = {} for i = 1, 4 do h[i] = util.GetPixelVisibleHandle() end poignees[ply] = h end
			local p = ply:GetPos()
			local dx, dy = oeil.x - p.x, oeil.y - p.y
			local l = sqrt(dx * dx + dy * dy)
			if l > 1 then dx, dy = dx / l, dy / l end

			local vmax = 0
			for i = 1, 4 do
				local v = util.PixelVisible(Vector(p.x + dx * 12, p.y + dy * 12, p.z + HAUTEURS[i]), 10, h[i]) or 0
				if v > vmax then vmax = v end
			end

			local e = etat[ply]
			if FrameNumber() - (e.depuis or 0) >= 3 then
				stats.verif = stats.verif + 1
				if vmax > 0.02 then
					stats.faux = stats.faux + 1
					local F = K.p11Faux
					if #F < 200 then
						F[#F + 1] = string.format("%s v=%.2f d=%.0f fmin=%.2f oeil=%.0f,%.0f,%.0f lui=%.0f,%.0f,%.0f tex=%s nom=%s", os.date("%H:%M:%S"), vmax,
							math.sqrt(oeil:DistToSqr(p)), e.fmin or -1, oeil.x, oeil.y, oeil.z, p.x, p.y, p.z, tostring(e.tex), ply:Nick())
					end
				end
			end
		end
	end
end















local GROW_MARGE = 700
local GROW = {
	{ "Think", "a.zclib.Think.zgo2_plant_logic.cl", "zgo2/plant/cl_plant.lua", 163, "Plant", "List", 2236 },
	{ "PreDrawHUD", "a.zclib.PreDrawHUD.zgo2_plant_draw.cl", "zgo2/plant/cl_plant.lua", 100, "Plant", "UpdateMaterials", 2236 },
	{ "PreDrawHUD", "a.zclib.PreDrawHUD.zgo2_pot_draw.cl", "zgo2/pot/cl_pot.lua", 185, "Pot", "List", 2236 },
	{ "PreDrawOpaqueRenderables", "a.zclib.PreDrawOpaqueRenderables.zgo2_Crate_draw.cl", "zgo2/crate/cl_crate.lua", 80, "Crate", "List", 500 },
	{ "PostDrawOpaqueRenderables", "a.zclib.PostDrawOpaqueRenderables.zgo2_Dryline_draw.cl", "zgo2/dryline/cl_dryline.lua", 138, "Dryline", "List", -1 },
	{ "PreDrawOpaqueRenderables", "a.zclib.PreDrawOpaqueRenderables.zgo2_Clipper_draw.cl", "zgo2/clipper/cl_clipper.lua", 175, "Clipper", "List", 300 },
}
K.p11Origine = K.p11Origine or {}
local ORIG = K.p11Origine
local function empreinte(fn, fichier, debut)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut
end
local growPris = {}
local function seuil(d)
	if d[7] >= 0 then return d[7] end
	local c = istable(zgo2) and istable(zgo2.config) and istable(zgo2.config.Dryline) and tonumber(zgo2.config.Dryline.Distance)
	return (c or 1000) * 2
end
local function releveGrow()
	local o = EyePos()
	local ox, oy, oz = o.x, o.y, o.z
	for d, g in pairs(growPris) do
		local tab = zgo2[d[5]]
		local vraie = istable(tab) and tab[d[6]]
		if istable(vraie) then
			local r = seuil(d) + GROW_MARGE
			local r2 = r * r
			local avant, proche = g.proche, {}
			for ent, v in pairs(vraie) do
				if IsValid(ent) then
					local p = ent:GetPos()
					local dx, dy, dz = p.x - ox, p.y - oy, p.z - oz
					if dx * dx + dy * dy + dz * dz < r2 then proche[ent] = v end
				end
			end
			for ent, v in pairs(avant or {}) do
				if proche[ent] == nil and vraie[ent] ~= nil then g.sortants[ent] = v end
			end
			g.vraie, g.proche = vraie, proche
		end
	end
end
local function envelopperGrow(d, orig)
	local g = { sortants = {} }
	growPris[d] = g
	local env = function(...)
		local tab = zgo2[d[5]]
		local vraie = istable(tab) and tab[d[6]]

		if not g.proche or vraie ~= g.vraie then return orig(...) end
		local ok, err = true, nil
		if next(g.sortants) ~= nil then
			tab[d[6]] = g.sortants
			ok, err = pcall(orig, ...)
			tab[d[6]] = vraie
			g.sortants = {}
		end
		if ok then
			tab[d[6]] = g.proche
			ok, err = pcall(orig, ...)
			tab[d[6]] = vraie
		end
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
	end
	ORIG[env] = orig
	return env
end
local function growop()
	if not istable(zgo2) then return 0 end
	local n = 0
	local crochets = hook.GetTable()
	for _, d in ipairs(GROW) do
		local t = crochets[d[1]]
		local actuel = t and t[d[2]]

		local vrai = ORIG[actuel] or actuel
		if empreinte(vrai, d[3], d[4]) then
			hook.Add(d[1], d[2], envelopperGrow(d, vrai))
			n = n + 1
		end
	end
	if n > 0 then timer.Create("kvn_p11_growop", 0.25, 0, function() pcall(releveGrow) end) end
	return n
end












local function sanchez()
	local crochets = hook.GetTable().Think
	local actuel = crochets and crochets.RealisticFixBonesanchez
	if not isfunction(actuel) then return false end
	if actuel == K.p11Sanchez then return true end
	if K.p11Sanchez == false then return false end

	local X = KAVEN and KAVEN.CorrectifsAddons
	local orig = actuel
	if X and X.Enveloppes and X.Origines and actuel == X.Enveloppes["sanchez.Think"] then orig = X.Origines["sanchez.Think"] end
	if not empreinte(orig, "autorun/sanchez.lua", 247) then return false end
	local motos, prochain = {}, 0
	local LOIN2 = 4000 * 4000
	local calcul = function()
		local t = RealTime()
		if t >= prochain then
			prochain = t + 0.5
			for v in pairs(motos) do motos[v] = nil end
			for _, v in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
				if v.GetVehicleClass and v:GetVehicleClass() == "realistic_bike_sanchez" then motos[v] = true end
			end
		end
		if next(motos) == nil then return end
		local o, ft = EyePos(), FrameTime()
		for veh in pairs(motos) do
			if IsValid(veh) and not veh:IsDormant() and veh:GetPos():DistToSqr(o) < LOIN2 then
				local osRoue = veh:LookupBone("bone002")
				if osRoue then
					local rot = veh:GetWheelingRot()
					if veh:GetBikePress() and veh:GetVelocity():Length() >= 50 then
						if rot < 80 then veh:ManipulateBoneAngles(osRoue, Angle(0, rot + 30 * ft, 0)) veh.kvnSanchezZero = nil end
					elseif rot > 5 then
						veh:ManipulateBoneAngles(osRoue, Angle(0, rot - 60 * ft, 0))
						veh.kvnSanchezZero = nil
					elseif not veh.kvnSanchezZero then

						veh:ManipulateBoneAngles(osRoue, Angle(0, 0, 0))
						veh.kvnSanchezZero = true
					end
				end
			end
		end
	end

	local env
	env = function()
		local ok, err = pcall(calcul)
		if not ok then
			if K.p11Sanchez == env then hook.Add("Think", "RealisticFixBonesanchez", actuel) K.p11Sanchez = false end
			ErrorNoHalt("[KAVEN passe 11] Sanchez : " .. tostring(err) .. "\n")
		end
	end
	K.p11Sanchez = env
	hook.Add("Think", "RealisticFixBonesanchez", env)
	return true
end



local function arreter()
	enMarche = false
	hook.Remove("Think", "kvn_p11_occultation")
	hook.Remove("RenderScene", "kvn_p11_occultation")
	hook.Remove("PostDrawTranslucentRenderables", "kvn_p11_controle")
	controleActif = false
	for p in pairs(etat) do etat[p] = nil end
	for p in pairs(cachesListe) do cachesListe[p] = nil end
	oeil = nil
end

local function demarrer()
	if enMarche then return end
	enMarche = true

	hook.Add("RenderScene", "kvn_p11_occultation", function(origine, angles, fov)
		if oeil then oeil:Set(origine) else oeil = Vector(origine) end
		avant = angles:Forward()

		cosChamp = math.cos(math.rad(math.min(85, (fov or 90) * 0.5 * 1.4 + 10)))
	end)
	local derniere = nil
	hook.Add("Think", "kvn_p11_occultation", function()

		local t = SysTime()
		if derniere and system.HasFocus() then
			local c = enEssai and stats.ab.off or stats.ab.on
			c.n, c.d = c.n + 1, c.d + (t - derniere)
		end
		derniere = t
		local ok, err = pcall(image)
		if not ok then

			arreter()
			K.client = K.client or {}
			K.client.p11_occultation = { ok = false, detail = "erreur : " .. tostring(err) }
		end
	end)
end


K.p11Sauter = function(ply)
	if not enMarche or enEssai then return false end
	if sauter(ply) then stats.sautes = stats.sautes + 1 return true end
	return false
end
K.p11Arreter = function()
	timer.Remove("kvn_p11_occultation")
	arreter()
end


local graine = nil
timer.Create("kvn_p11_occultation", 1, 0, function()
	if actif() then demarrer() elseif enMarche then arreter() end
	local m = mode()
	local e = enMarche and m == 1
	if enMarche and m == 3 then

		local moi = LocalPlayer()
		if not graine and IsValid(moi) then graine = (tonumber(util.CRC(moi:SteamID64() or "0")) or 0) % 2 end
		e = (math.floor(os.time() / 60) + (graine or 0)) % 2 == 0
	end
	enEssai = e

	local controle = enMarche and m == 1
	if controle ~= controleActif then
		controleActif = controle
		if controle then hook.Add("PostDrawTranslucentRenderables", "kvn_p11_controle", controler)
		else hook.Remove("PostDrawTranslucentRenderables", "kvn_p11_controle") end
	end
end)

K.client = K.client or {}
K.client.p11_occultation = { ok = true, detail = "joueurs caches derriere les murs : pas dessines" }



local function appliquer()
	local ok, n = pcall(growop)
	K.client.p11_growop = { ok = ok and n > 0, detail = ok and (n .. " crochets de GrowOP 2 sur ce qui est pres") or ("erreur : " .. tostring(n)) }
	local ok2, fait = pcall(sanchez)
	K.client.p11_sanchez = { ok = ok2 and fait == true, detail = ok2 and (fait and "Sanchez : seulement les motos proches" or "Sanchez absente ou differente : laissee telle quelle") or ("erreur : " .. tostring(fait)) }
end
hook.Add("InitPostEntity", "kvn_passe11_client", function()
	timer.Simple(2, appliquer)
	timer.Simple(20, appliquer)
end)
if IsValid(LocalPlayer()) then appliquer() end

