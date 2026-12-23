-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_images.lua





local W = KvnWildfire
local MAT = W.Mats or {}
W.Mats = MAT

local function ecrire(nom, t)
	local parts = {}
	for i = 1, t.n do
		if not t[i] then return nil end
		parts[i] = t[i]
	end
	local octets = util.Base64Decode(table.concat(parts))
	if not octets then return nil end
	local chemin = "kvn_wildfire/" .. nom .. ".png"
	local neuf = file.Size(chemin, "DATA") ~= #octets
	if neuf then file.Write(chemin, octets) end
	local m = Material("data/" .. chemin, "smooth mips")

	if neuf and m and m:GetTexture("$basetexture") then m:GetTexture("$basetexture"):Download() end
	return m
end

function W.ChargerImages()
	if not KVN_WF_IMAGES then return end
	file.CreateDir("kvn_wildfire")
	for nom, t in pairs(KVN_WF_IMAGES) do
		if not MAT[nom] then MAT[nom] = ecrire(nom, t) end
	end
end

function W.Mat(nom)
	local m = MAT[nom]
	if m == nil and KVN_WF_IMAGES and KVN_WF_IMAGES[nom] then
		file.CreateDir("kvn_wildfire")
		m = ecrire(nom, KVN_WF_IMAGES[nom]) or false
		MAT[nom] = m
	end
	return m or nil
end


hook.Add("InitPostEntity", "kvn_wildfire_images", function()
	timer.Simple(10, function() if W.Actif() then W.ChargerImages() end end)
end)

