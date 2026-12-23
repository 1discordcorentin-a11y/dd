-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_sons.lua




KvnUrssaf = KvnUrssaf or {}
local S = {}
KvnUrssaf.Sons = S

local DOSSIER = "kvn_urssaf/sons"
local VOLUME = {
	tampon = 1, surligne = 0.5, imprime = 0.35, papier = 0.55, caisse = 0.8, rate = 0.6, avis = 0.8, refus = 0.7,
	enveloppe = 0.7, chauffe = 0.45, identifie = 0.7, scelle = 0.8, promotion = 0.85,
}

local VARIANTES = {
	efface = { "surligne", 0.3, 1.35 },
	["surligne-loin"] = { "surligne", 0.18, 1 },
	brulant = { "chauffe", 0.5, 1.12, 3, 0.1 },
}

local prets = {}
local enCours = {}

local function chemin(nom)
	if prets[nom] ~= nil then return prets[nom] end
	local b64 = KvnUrssaf.SonsDonnees and KvnUrssaf.SonsDonnees[nom]
	if not b64 then prets[nom] = false return false end
	file.CreateDir(DOSSIER)
	local rel = DOSSIER .. "/" .. nom .. ".ogg"
	local octets = util.Base64Decode(b64)
	if not octets then prets[nom] = false return false end
	if file.Size(rel, "DATA") ~= #octets then file.Write(rel, octets) end
	prets[nom] = "data/" .. rel
	return prets[nom]
end

local function jouerBase(nom, volume, vitesse)
	local c = chemin(nom)
	if not c then return end
	sound.PlayFile(c, "noplay", function(canal)
		if not IsValid(canal) then return end
		canal:SetVolume(math.Clamp((volume or 1) * (VOLUME[nom] or 0.7), 0, 1))
		if vitesse and vitesse ~= 1 then canal:SetPlaybackRate(vitesse) end
		canal:Play()
		enCours[canal] = RealTime() + canal:GetLength() / (vitesse or 1) + 0.5
	end)
end

function S.Jouer(nom, volume)
	if nom == "clic" then surface.PlaySound("garrysmod/ui_click.wav") return end
	local v = VARIANTES[nom]
	if v then
		local fois, ecart = v[4] or 1, v[5] or 0
		for i = 0, fois - 1 do
			if i == 0 then jouerBase(v[1], v[2] * (volume or 1), v[3])
			else timer.Simple(i * ecart, function() jouerBase(v[1], v[2] * (volume or 1), v[3] + 0.08 * i) end) end
		end
		return
	end
	jouerBase(nom, volume or 1, 1)
end


local ancienJouer = jouerBase
jouerBase = function(...)
	local t = RealTime()
	for canal, fin in pairs(enCours) do
		if t > fin or not IsValid(canal) then enCours[canal] = nil end
	end
	return ancienJouer(...)
end

