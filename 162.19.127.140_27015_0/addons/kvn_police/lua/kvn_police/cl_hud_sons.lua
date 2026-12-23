-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_hud_sons.lua











if SERVER then return end

local K = KvnPolice
local H = K.Hud

local cvSons = CreateClientConVar("kvn_police_sons", "1", true, false, "Sons des alertes de la police (1 = oui, 0 = non)", 0, 1)

local TAUX = 22050
local PI2 = math.pi * 2

local REPLIS = {
	appel = { "buttons/blip1.wav", 0.55, 110 },
	braquage = { "ambient/alarms/klaxon1.wav", 0.35, 100 },
	convocation = { "buttons/button17.wav", 0.6, 90 },
	promotion = { "buttons/bell1.wav", 0.35, 120 },
	info = { "buttons/button16.wav", 0.4, 100 },
	avertissement = { "buttons/button10.wav", 0.45, 100 },
	prise = { "buttons/button14.wav", 0.45, 110 },
}


local function env(s, debut, fin, a, r)
	if s < debut or s > fin then return 0 end
	local x = math.min((s - debut) / a, 1)
	local y = math.min((fin - s) / r, 1)
	return math.max(0, math.min(x, y))
end

local SYNTHESES = {
	appel = { 0.26, function(i)
		local s = i / TAUX
		local v = 0
		local e1 = env(s, 0, 0.085, 0.004, 0.02)
		if e1 > 0 then v = v + e1 * (math.sin(PI2 * 1318.5 * s) + 0.22 * math.sin(PI2 * 2637 * s)) end
		local e2 = env(s, 0.12, 0.215, 0.004, 0.03)
		if e2 > 0 then v = v + e2 * (math.sin(PI2 * 1760 * s) + 0.22 * math.sin(PI2 * 3520 * s)) end
		return v * 0.30
	end },
	braquage = { 1.02, function(i)
		local s = i / TAUX

		local n = math.min(3, math.floor(s / 0.25))
		local phase = 0
		for j = 0, n - 1 do phase = phase + (j % 2 == 0 and 435 or 580) * 0.25 end
		phase = phase + (n % 2 == 0 and 435 or 580) * (s - n * 0.25)
		local x = PI2 * phase
		local v = math.sin(x) + 0.30 * math.sin(3 * x) + 0.12 * math.sin(5 * x)
		return v * 0.24 * env(s, 0, 1.0, 0.012, 0.08)
	end },
	convocation = { 0.52, function(i)
		local s = i / TAUX
		local e = env(s, 0, 0.16, 0.01, 0.03) + env(s, 0.22, 0.5, 0.01, 0.06)
		if e <= 0 then return 0 end

		local phase = 2750 * s - 170 / (PI2 * 31) * math.cos(PI2 * 31 * s)

		local b = (math.sin(i * 12.9898) * 43758.5453) % 1 - 0.5
		return e * (0.8 * math.sin(PI2 * phase) + 0.18 * b) * 0.22
	end },
	promotion = { 0.7, function(i)
		local s = i / TAUX
		local clic = s < 0.012 and ((math.sin(i * 78.233) * 43758.5453) % 1 - 0.5) * (1 - s / 0.012) * 0.8 or 0
		local t = math.max(0, s - 0.01)
		local tinte = (math.sin(PI2 * 1760 * t) + 0.5 * math.sin(PI2 * 2640 * t) + 0.25 * math.sin(PI2 * 4400 * t)) * math.exp(-t / 0.16)
		return (clic + tinte * 0.55) * 0.26 * env(s, 0, 0.7, 0.002, 0.05)
	end },
	info = { 0.09, function(i)
		local s = i / TAUX
		return math.sin(PI2 * 1046.5 * s) * 0.18 * env(s, 0, 0.08, 0.004, 0.03)
	end },
	avertissement = { 0.24, function(i)
		local s = i / TAUX
		local v = 0
		local e1 = env(s, 0, 0.09, 0.004, 0.02)
		if e1 > 0 then local x = PI2 * 523.25 * s v = v + e1 * (math.sin(x) + 0.25 * math.sin(3 * x)) end
		local e2 = env(s, 0.12, 0.23, 0.004, 0.04)
		if e2 > 0 then local x = PI2 * 392 * s v = v + e2 * (math.sin(x) + 0.25 * math.sin(3 * x)) end
		return v * 0.26
	end },
	prise = { 0.07, function(i)
		local s = i / TAUX
		local f = 1300 + 900 * s / 0.06
		return math.sin(PI2 * f * s) * 0.16 * env(s, 0, 0.06, 0.003, 0.025)
	end },
}

local generes = {}
local function generer(nom)
	if generes[nom] ~= nil then return generes[nom] end
	generes[nom] = false
	local def = SYNTHESES[nom]
	if not def or not sound or not sound.Generate then return false end
	local id = "kvn_police_son_" .. nom
	local ok = pcall(sound.Generate, id, TAUX, def[1], def[2])
	generes[nom] = ok and id or false
	return generes[nom]
end

local derniers = {}

function H.Son(nom)
	if not cvSons:GetBool() then return end
	local maintenant = RealTime()
	if (derniers[nom] or -10) > maintenant - 0.4 then return end
	derniers[nom] = maintenant
	local id = generer(nom)
	if id then
		surface.PlaySound(id)
		return
	end
	local r = REPLIS[nom] or REPLIS.info
	local p = LocalPlayer()
	if IsValid(p) then p:EmitSound(r[1], 0, r[3], r[2], CHAN_AUTO) else surface.PlaySound(r[1]) end
end


function H.SonRadio(ouvre)
	local p = LocalPlayer()
	if not IsValid(p) then return end
	p:EmitSound(ouvre and "npc/metropolice/vo/on1.wav" or "npc/metropolice/vo/off1.wav", 0, 100, 0.5, CHAN_AUTO)
end
function H.SonRadioAutre(ouvre)
	if not cvSons:GetBool() then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	p:EmitSound(ouvre and "npc/metropolice/vo/on2.wav" or "npc/metropolice/vo/off2.wav", 0, 105, 0.3, CHAN_AUTO)
end


hook.Add("InitPostEntity", "KvnPolice_Sons", function()
	timer.Simple(4, function()
		for nom in pairs(SYNTHESES) do generer(nom) end
	end)
end)

