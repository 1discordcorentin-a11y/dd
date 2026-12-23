-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_mix.lua
















local I = KvnImpact
local C = I.Config
local NOM = "kvn_impact_mix"

I.BaisseJusqua = I.BaisseJusqua or 0


function I.BaisserArmes()
	I.BaisseJusqua = RealTime() + C.Mix.duree
end




local CANAUX_ARC9 = { [136] = true, [137] = true, [139] = true, [144] = true }
local CANAL_M9K = CHAN_USER_BASE + 10

local CHAMPS = { "ShootSound", "ShootSoundSilenced", "LayerSound", "LayerSoundSilenced", "DistantShootSound",
	"DistantShootSoundSilenced", "ShootSoundIndoor", "ShootSoundSilencedIndoor", "LayerSoundIndoor",
	"LayerSoundSilencedIndoor", "DistantShootSoundIndoor", "DistantShootSoundSilencedIndoor", "FirstShootSound",
	"FirstShootSoundSilenced" }
local CHAMPS_PRIMARY = { "Sound", "SilencedSound", "Sound_Indoor", "LoopSound", "LoopSoundSilenced", "LoopSoundTail" }

local function nettoyer(s)
	s = string.lower(string.gsub(s, "\\", "/"))
	return (string.gsub(s, "^[%^%)%(#%*@<>!%?%$%%&~]+", ""))
end

local function ajouter(t, s, n)
	n = (n or 0) + 1
	if n > 4 then return end
	if isstring(s) and s ~= "" then
		t[nettoyer(s)] = true
		local p = sound.GetProperties(s)
		if p and p.sound then ajouter(t, p.sound, n) end
	elseif istable(s) then
		for _, x in pairs(s) do ajouter(t, x, n) end
	end
end

local tirsDe = {}
local function sonsDeTir(arme)
	local c = arme:GetClass()
	local t = tirsDe[c]
	if t then return t end
	t = {}
	for _, k in ipairs(CHAMPS) do ajouter(t, arme[k]) end
	local P = arme.Primary
	if istable(P) then
		for _, k in ipairs(CHAMPS_PRIMARY) do ajouter(t, P[k]) end
	end
	tirsDe[c] = t
	return t
end



local function tirsEquipes(arme)
	if not arme.GetProcessedValue then return nil end
	local m = RealTime()
	local t = arme.kvnImpTirs
	if t and m - (arme.kvnImpTirsT or 0) < 3 then return t end
	t = {}
	for _, k in ipairs(CHAMPS) do
		local ok, v = pcall(arme.GetProcessedValue, arme, k, true)
		if ok then ajouter(t, v) end
	end
	arme.kvnImpTirs, arme.kvnImpTirsT = t, m
	return t
end

local function dans(t, d)
	return t and ((d.SoundName and t[nettoyer(d.SoundName)]) or (d.OriginalSoundName and t[nettoyer(d.OriginalSoundName)])) or false
end

local function estTir(arme, d, fam, depuisArme)
	local ch = d.Channel
	if fam == "hl2" then return ch == CHAN_WEAPON end
	if dans(sonsDeTir(arme), d) then return true end
	if fam == "arc9" and (CANAUX_ARC9[ch] or dans(tirsEquipes(arme), d)) then return true end
	if fam == "m9k" and ch == CANAL_M9K then return true end

	return depuisArme and ch == CHAN_WEAPON or false
end



local autres, autresT = nil, -1
local function crochetsDeSon()
	local m = RealTime()
	if not autres or m - autresT > 5 or m < autresT then
		autresT = m
		local t = hook.GetTable().EntityEmitSound
		autres = {}
		if t then
			for nom, f in pairs(t) do
				if nom ~= NOM and isfunction(f) then autres[#autres + 1] = { nom, f } end
			end
		end
	end
	return autres
end

local function unAutreCoupe(d)
	local t = crochetsDeSon()
	for i = 1, #t do
		local nom, f = t[i][1], t[i][2]
		local ok, r
		if isstring(nom) then ok, r = pcall(f, d)
		elseif IsValid(nom) then ok, r = pcall(f, nom, d) end
		if ok and r == false then return true end
	end
	return false
end


local function monTir(d)
	local ent = d.Entity
	if not IsValid(ent) then return false end
	local moi = LocalPlayer()
	local arme
	if ent:IsWeapon() then
		if ent:GetOwner() ~= moi then return false end
		arme = ent
	elseif ent == moi then
		arme = ent:GetActiveWeapon()
		if not IsValid(arme) then return false end
	else
		return false
	end
	return estTir(arme, d, I.FamilleArme(arme), arme == ent)
end

hook.Add("EntityEmitSound", NOM, function(d)
	if RealTime() >= I.BaisseJusqua or game.SinglePlayer() then return end
	local ok, tir = pcall(monTir, d)
	if not ok or not tir then return end
	if unAutreCoupe(d) then return false end

	d.Volume = math.min(d.Volume or 1, 1) * C.Mix.baisse
	return true
end)

