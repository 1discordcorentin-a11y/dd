-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_ciel_nuit.lua
local ZMIN = nil
if game.GetMap() == AerisArenes.MAP then
	ZMIN = 10100
else
	return
end

local FACES = {
	{"rt", Vector(100, 100, 100), Vector(100, -100, 100), Vector(100, -100, -100), Vector(100, 100, -100)},
	{"lf", Vector(-100, -100, 100), Vector(-100, 100, 100), Vector(-100, 100, -100), Vector(-100, -100, -100)},
	{"bk", Vector(-100, 100, 100), Vector(100, 100, 100), Vector(100, 100, -100), Vector(-100, 100, -100)},
	{"ft", Vector(100, -100, 100), Vector(-100, -100, 100), Vector(-100, -100, -100), Vector(100, -100, -100)},
	{"up", Vector(-100, 100, 100), Vector(-100, -100, 100), Vector(100, -100, 100), Vector(100, 100, 100)},
	{"dn", Vector(100, 100, -100), Vector(100, -100, -100), Vector(-100, -100, -100), Vector(-100, 100, -100)},
}
local mats, day = {}, {}
for i, f in ipairs(FACES) do
	mats[i] = CreateMaterial("pk_ciel_nuit_" .. f[1], "UnlitGeneric", {["$basetexture"] = "skybox/pk_nuit1" .. f[1], ["$nofog"] = 1,
		["$ignorez"] = 1, ["$nocull"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1})
	day[i] = CreateMaterial("pk_ciel_jour_" .. f[1], "UnlitGeneric", {["$basetexture"] = "skybox/pk_jour1" .. f[1], ["$nofog"] = 1,
		["$ignorez"] = 1, ["$nocull"] = 1})
end

local LINE, STRIP, STRIP_END, GATE_Y, GATE_X1 = 0.5774, 900, -2300, 2420, 4243
local RAMP_GORGE, RAMP = 1500, 700

local function target(p)
	local x, y = p.x, p.y
	local b = LINE * math.abs(x)
	local ramp = RAMP
	if x < STRIP_END then
		b = b + STRIP
	elseif x <= GATE_X1 then
		b = math.max(b, GATE_Y)
		ramp = RAMP_GORGE
	end
	return math.Clamp((y - b) / ramp, 0, 1)
end

local function faces(m, col)
	render.OverrideDepthEnable(true, false)
	cam.Start3D(Vector(0, 0, 0), EyeAngles())
	for i, f in ipairs(FACES) do
		render.SetMaterial(m[i])
		render.DrawQuad(f[2], f[3], f[4], f[5], col)
	end
	cam.End3D()
	render.OverrideDepthEnable(false, false)
end

local spectre, took = nil, false
local shown = nil
hook.Add("PostDraw2DSkyBox", "pk_ciel_nuit", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local e = ply:EyePos()
	if ZMIN and not took then
		took = true
		local h = hook.GetTable()["PostDraw2DSkyBox"]
		spectre = h and h["pk_ciel_spectre"]
		if spectre then hook.Remove("PostDraw2DSkyBox", "pk_ciel_spectre") end
	end
	if ZMIN and e.z < ZMIN then return end
	local t = target(e)
	if shown == nil then shown = t end
	shown = shown + (t - shown) * math.min(1, FrameTime() * 1.6)
	if shown < 0.004 and not ZMIN then return end
	local a = shown * shown * (3 - 2 * shown)
	if ZMIN and a < 0.996 then
		faces(day, color_white)
		if spectre then spectre() end
	end
	if a >= 0.004 then
		faces(mats, Color(255, 255, 255, a * 255))
	end
end)

