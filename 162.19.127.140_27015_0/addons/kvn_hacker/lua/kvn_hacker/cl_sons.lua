-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_sons.lua




KvnHacker = KvnHacker or {}
local K = KvnHacker
K.UI = K.UI or {}
local U = K.UI

local n = 1
while file.Exists("kvn_hacker/cl_sons_donnees_" .. n .. ".lua", "LUA") do
	include("kvn_hacker/cl_sons_donnees_" .. n .. ".lua")
	n = n + 1
end


local VOLUMES = {
	clic = 0.45, verrou = 0.7, verrou_fin = 0.75, erreur = 0.6, vpn = 0.5, alarme = 0.35, signal = 0.55,
	attention = 0.55, reussite = 0.65, echec = 0.65, vibration = 0.85,
}

local chemins = {}
local function chemin(nom)
	local c = chemins[nom]
	if c then return c end
	local b64 = K.SonsDonnees and K.SonsDonnees[nom]
	if not b64 then return nil end
	local f = "kvn_hacker/son_" .. nom .. "_" .. util.CRC(b64) .. ".txt"
	if not file.Exists(f, "DATA") then
		local brut = util.Base64Decode(b64)
		if not brut or #brut == 0 then return nil end
		file.CreateDir("kvn_hacker")
		file.Write(f, brut)
	end
	c = "data/" .. f
	chemins[nom] = c
	return c
end



local enCours = {}
local function garder(canal)
	local t = RealTime()
	for c, fin in pairs(enCours) do
		if fin < t then enCours[c] = nil end
	end
	enCours[canal] = t + canal:GetLength() + 0.5
end


function U.Son(nom, volume)
	local p = chemin(nom)
	if not p then return end
	sound.PlayFile(p, "noplay", function(canal)
		if not IsValid(canal) then return end
		canal:SetVolume((volume or 1) * (VOLUMES[nom] or 0.6))
		garder(canal)
		canal:Play()
	end)
end


function U.Son3D(nom, pos, pres, loin, volume)
	local p = chemin(nom)
	if not p then return end
	sound.PlayFile(p, "3d noplay", function(canal)
		if not IsValid(canal) then return end
		canal:SetPos(pos)
		canal:Set3DFadeDistance(pres, loin)
		canal:SetVolume((volume or 1) * (VOLUMES[nom] or 0.6))
		garder(canal)
		canal:Play()
	end)
end

