-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_vehicules.lua


















KvnPompiers = KvnPompiers or {}

local NOM = "kvn_pompiers_rouge"



local REGLAGES = {




	["$color2"] = Vector(0.686, 0.169, 0.118),


	["$phongexponent"] = 32,
	["$phongboost"] = 1.5,
	["$phongfresnelranges"] = Vector(0.25, 0.6, 1),

	["$envmaptint"] = Vector(0.12, 0.12, 0.12),
	["$envmapfresnel"] = 1,
}


local FIXES = {


	["$basetexture"] = "color/white",


	["$bumpmap"] = "models/flat_normal",
	["$phong"] = 1,

	["$envmap"] = "env_cubemap",
	["$model"] = 1,


	["$color"] = "[1 1 1]",

	["$nodecal"] = 1,
}


local function enTexte(v)
	if isvector(v) then return string.format("[%.3f %.3f %.3f]", v.x, v.y, v.z) end
	return tostring(v)
end

local cles = {}
for k, v in pairs(FIXES) do cles[k] = enTexte(v) end
for k, v in pairs(REGLAGES) do cles[k] = enTexte(v) end

local mat = CreateMaterial(NOM, "VertexLitGeneric", cles)
for k, v in pairs(REGLAGES) do
	if isvector(v) then mat:SetVector(k, v) else mat:SetFloat(k, v) end
end


KvnPompiers.Peinture = mat

