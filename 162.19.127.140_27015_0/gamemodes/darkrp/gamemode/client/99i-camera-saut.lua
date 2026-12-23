-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99i-camera-saut.lua














































local SAUT = 1500 * 1500
local PRES = 32 * 32
local RELIRE = 30
local BMIN, BMAX = Vector(-8, -8, -8), Vector(8, 8, 8)

local ORIGINES = { origine = true }
local nos = setmetatable({}, { __mode = "k" })
local editor = nil
local tropPres = false


local function chercher(f, prof)
	for i = 1, 60 do
		local n, v = debug.getupvalue(f, i)
		if not n then break end
		if n == "Editor" and istable(v) then return v end
	end
	if prof >= 4 then return nil end
	for i = 1, 60 do
		local n, v = debug.getupvalue(f, i)
		if not n then break end
		if ORIGINES[n] and isfunction(v) then
			local e = chercher(v, prof + 1)
			if e then return e end
		end
	end
	return nil
end


local function meneANous(f, prof)
	if nos[f] then return true end
	if prof >= 4 then return false end
	for i = 1, 60 do
		local n, v = debug.getupvalue(f, i)
		if not n then break end
		if ORIGINES[n] and isfunction(v) and meneANous(v, prof + 1) then return true end
	end
	return false
end

local function horsDesMurs(ply, origine)
	if ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP then return origine end
	local yeux = ply:EyePos()
	local tr = util.TraceHull({ start = yeux, endpos = origine, mins = BMIN, maxs = BMAX, filter = ply, mask = MASK_SOLID_BRUSHONLY })
	if tr.StartSolid then return yeux end
	local o = tr.Hit and tr.HitPos or origine
	local autre = hook.Run("KavenCamera3P", ply, yeux, o)
	return isvector(autre) and autre or o
end


local function envelopperVue(origine)
	local e = function(ply, pos, angles, fov, ...)
		local vue = origine(ply, pos, angles, fov, ...)
		if istable(vue) and isvector(vue.origin) and IsValid(ply) then
			vue.origin = horsDesMurs(ply, vue.origin)
			tropPres = not ply:InVehicle() and vue.origin:DistToSqr(ply:EyePos()) < PRES
			if tropPres then vue.origin = ply:EyePos() end
		end
		return vue
	end
	nos[e] = true
	return e
end

local function envelopperDessin(origine)
	local e = function(ply, ...)
		if tropPres then return false end
		return origine(ply, ...)
	end
	nos[e] = true
	return e
end

local function poser(t, evenement, nom, fabrique)
	local f = t[evenement] and t[evenement][nom]
	if isfunction(f) and not meneANous(f, 0) then hook.Add(evenement, nom, fabrique(f)) end
end


local function relire()
	local t = hook.GetTable()
	poser(t, "CalcView", "SimpleTP.Camera.View", envelopperVue)
	poser(t, "ShouldDrawLocalPlayer", "SimpleTP.ShouldDraw", envelopperDessin)
	local f = (t.CalcView or {})["SimpleTP.Camera.View"]
	editor = isfunction(f) and chercher(f, 0) or nil
end

relire()
hook.Add("InitPostEntity", "kaven_camera_saut", function()
	relire()
	timer.Simple(3, relire)
	timer.Simple(12, relire)
end)
timer.Create("kaven_camera_saut", RELIRE, 0, relire)


hook.Add("Think", "kaven_camera_saut", function()
	tropPres = false
	local e = editor
	if not (e and e.DelayPos) then return end
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if e.DelayPos:DistToSqr(lp:EyePos()) > SAUT then e.DelayPos = nil end
end)

