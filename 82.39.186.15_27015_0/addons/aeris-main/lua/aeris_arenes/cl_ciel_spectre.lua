-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_ciel_spectre.lua
local RP = game.GetMap() == AerisArenes.MAP
if not RP then return end

local FACES = {
	{"rt", Vector(100, 100, 100), Vector(100, -100, 100), Vector(100, -100, -100), Vector(100, 100, -100)},
	{"lf", Vector(-100, -100, 100), Vector(-100, 100, 100), Vector(-100, 100, -100), Vector(-100, -100, -100)},
	{"bk", Vector(-100, 100, 100), Vector(100, 100, 100), Vector(100, 100, -100), Vector(-100, 100, -100)},
	{"ft", Vector(100, -100, 100), Vector(-100, -100, 100), Vector(-100, -100, -100), Vector(100, -100, -100)},
	{"up", Vector(-100, 100, 100), Vector(-100, -100, 100), Vector(100, -100, 100), Vector(100, 100, 100)},
	{"dn", Vector(100, 100, -100), Vector(100, -100, -100), Vector(-100, -100, -100), Vector(-100, 100, -100)},
}
local mats = {}
for i, f in ipairs(FACES) do
	mats[i] = CreateMaterial("pk_ciel_spectre_" .. f[1], "UnlitGeneric", {["$basetexture"] = "pokemon/spectre/ciel/sp_crepuscule" .. f[1], ["$nofog"] = 1,
		["$ignorez"] = 1, ["$nocull"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1})
end

local LINE, WEST, EDGE = 0.57735, 1154.0, 96
local FONDU = 600
local ENTREES = {{1154, -666}, {1154, -9330}}
local ZMIN = RP and 10100 or -1e9

local XE0, XE1 = 4243, 5043
local function target(p)
	if p.z < ZMIN then return 0 end
	local x, y = p.x, p.y
	local dw = x - WEST
	if dw <= 0 then return 0 end
	local ef = math.Clamp((LINE * x - y) * 0.866 / EDGE, 0, 1)
	ef = ef + (1 - ef) * math.Clamp((x - XE0) / (XE1 - XE0), 0, 1)
	local edge = math.min(math.Clamp(dw / EDGE, 0, 1), ef)
	if edge <= 0 then return 0 end
	local d = 1e9
	for _, e in ipairs(ENTREES) do
		d = math.min(d, math.sqrt((x - e[1]) ^ 2 + (y - e[2]) ^ 2))
	end
	return math.Clamp(d / FONDU, 0, 1) * edge
end

local shown = nil
local view = Vector(0, 0, 0)
hook.Add("RenderScene", "pk_ciel_spectre_vue", function(origin)
	view = origin
end)
if RP then
	hook.Remove("SetupSkyboxFog", "pk_ciel_spectre_brume")
else
	local FOG_IN, FOG_OUT = {58, 48, 82}, {192, 226, 204}
	hook.Add("SetupSkyboxFog", "pk_ciel_spectre_brume", function(scale)
		if not shown or shown < 0.004 then return end
		local a = shown * shown * (3 - 2 * shown)
		render.FogMode(MATERIAL_FOG_LINEAR)
		render.FogStart(2500 * scale)
		render.FogEnd(34000 * scale)
		render.FogMaxDensity(0.55 + 0.27 * a)
		render.FogColor(FOG_OUT[1] + (FOG_IN[1] - FOG_OUT[1]) * a, FOG_OUT[2] + (FOG_IN[2] - FOG_OUT[2]) * a, FOG_OUT[3] + (FOG_IN[3] - FOG_OUT[3]) * a)
		return true
	end)
end
local lx, ly, lz
hook.Add("PostDraw2DSkyBox", "pk_ciel_spectre", function()
	local p = view
	local jump = lx ~= nil and (p.x - lx) ^ 2 + (p.y - ly) ^ 2 + (p.z - lz) ^ 2 > 2250000
	lx, ly, lz = p.x, p.y, p.z
	local t = target(p)
	if shown == nil or jump then shown = t end
	shown = shown + (t - shown) * math.min(1, FrameTime() * 1.6)
	if shown < 0.004 then return end
	local a = shown * shown * (3 - 2 * shown)
	local col = Color(255, 255, 255, a * 255)
	render.OverrideDepthEnable(true, false)
	cam.Start3D(Vector(0, 0, 0), EyeAngles())
	for i, f in ipairs(FACES) do
		render.SetMaterial(mats[i])
		render.DrawQuad(f[2], f[3], f[4], f[5], col)
	end
	cam.End3D()
	render.OverrideDepthEnable(false, false)
end)

