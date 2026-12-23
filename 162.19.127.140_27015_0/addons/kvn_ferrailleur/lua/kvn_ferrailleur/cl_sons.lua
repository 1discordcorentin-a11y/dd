-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_sons.lua













KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
F.Sons = F.Sons or {}
local S = F.Sons

local TAU = math.pi * 2
local TAUX = 22050

local function bruit(i) return ((math.sin(i * 12.9898) * 43758.5453) % 1 - 0.5) * 2 end

local SYNTHESES = {
	ping = { 1.1, function(i)
		local s = i / TAUX
		local v = math.exp(-s / 0.16) * math.sin(TAU * 1320 * s) * math.min(1, s / 0.004)
		local e = s - 0.32
		if e > 0 then v = v + 0.35 * math.exp(-e / 0.2) * math.sin(TAU * 1320 * e) end
		return v * 0.45
	end },
	cible = { 0.32, function(i)
		local s = i / TAUX
		local f = s < 0.11 and 880 or 1320
		local d = s < 0.11 and s or s - 0.11
		return math.exp(-d / 0.07) * math.sin(TAU * f * s) * math.min(1, d / 0.003) * 0.4
	end },
	clic = { 0.12, function(i)
		local s = i / TAUX
		return (bruit(i) * math.exp(-s / 0.006) * 0.7 + math.sin(TAU * 3100 * s) * math.exp(-s / 0.02) * 0.5) * 0.6
	end },
	rate = { 0.3, function(i)
		local s = i / TAUX
		local env = math.min(1, s / 0.01) * math.exp(-s / 0.12)
		return (bruit(i) * 0.6 + math.sin(TAU * (180 + 40 * math.sin(TAU * 30 * s)) * s) * 0.5) * env * 0.5
	end },
	ouvert = { 0.5, function(i)
		local s = i / TAUX
		local v = bruit(i) * math.exp(-s / 0.01) * 0.5
		local t = s - 0.05
		if t > 0 then v = v + math.exp(-t / 0.18) * (math.sin(TAU * 784 * t) * 0.4 + math.sin(TAU * 1175 * t) * 0.3) end
		return v * 0.5
	end },
	bip = { 0.36, function(i)
		local s = i / TAUX
		local on = (s < 0.08) or (s > 0.16 and s < 0.24)
		return on and math.sin(TAU * 1760 * s) * 0.32 or 0
	end },
	bip_police = { 0.14, function(i)
		local s = i / TAUX
		return s < 0.09 and math.sin(TAU * 1480 * s) * 0.18 * math.min(1, (0.09 - s) / 0.01) or 0
	end },
	caisse = { 0.9, function(i)
		local s = i / TAUX
		local v = 0
		if s < 0.025 then v = v + bruit(i) * (1 - s / 0.025) * 0.9 end
		local t = s - 0.05
		if t > 0 then
			local e = math.exp(-t / 0.24) * math.min(1, t / 0.004)
			v = v + e * (0.6 * math.sin(TAU * 2637 * t) + 0.35 * math.sin(TAU * 3951 * t) + 0.18 * math.sin(TAU * 5274 * t))
		end
		return v * 0.3
	end },
	echec = { 0.6, function(i)
		local s = i / TAUX
		local f = s < 0.22 and 330 or 247
		local d = s < 0.22 and s or s - 0.22
		return math.exp(-d / 0.18) * math.sin(TAU * f * s) * math.min(1, d / 0.01) * 0.35
	end },
}

local REPLIS = {
	ping = "buttons/blip1.wav", cible = "buttons/button17.wav", clic = "buttons/lightswitch2.wav",
	rate = "physics/metal/metal_box_impact_soft1.wav", ouvert = "doors/door_latch3.wav", bip = "buttons/blip2.wav",
	bip_police = "buttons/blip2.wav", caisse = "ambient/levels/labs/coinslot1.wav", echec = "buttons/button10.wav",
}

local generes = {}
local function generer(nom)
	if generes[nom] ~= nil then return generes[nom] end
	generes[nom] = false
	local d = SYNTHESES[nom]
	if not d or not sound or not sound.Generate then return false end
	local id = "kvn_ferrailleur_" .. nom
	if pcall(sound.Generate, id, TAUX, d[1], d[2]) then generes[nom] = id end
	return generes[nom]
end

local derniers = {}
function S.Jouer(nom)
	local t = RealTime()
	if (derniers[nom] or -10) > t - 0.08 then return end
	derniers[nom] = t
	local id = generer(nom)
	surface.PlaySound(id or REPLIS[nom] or "buttons/blip1.wav")
end


hook.Add("InitPostEntity", "KvnFerrailleur_Sons", function()
	timer.Simple(12, function()
		for nom in pairs(SYNTHESES) do generer(nom) end
	end)
end)

