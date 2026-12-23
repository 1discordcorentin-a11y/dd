-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/0_kvn_polices.lua


















if SERVER then
	AddCSLuaFile()
	return
end

local creer = surface.CreateFont
local ESSAI = "Jean-Michel Bagarre 12 450 $"
local TAILLE = 40




local ESSAIS = { 3, 8, 15, 30, 60, 120 }
local PAR_IMAGE = 20

local etat = {}
local attente = {}
local aRefaire = {}
local depart
local prochain = 0

local function largeur(nom)
	surface.SetFont(nom)
	return (surface.GetTextSize(ESSAI))
end

local temoin
local function chargee(famille)
	local f = string.lower(famille)
	if f == "tahoma" then return true end
	if not temoin then
		creer("kvn_polices_temoin", { font = "Tahoma", size = TAILLE })
		temoin = largeur("kvn_polices_temoin")
	end
	creer("kvn_polices_essai", { font = famille, size = TAILLE })
	return largeur("kvn_polices_essai") ~= temoin
end

local function vider()
	for _ = 1, PAR_IMAGE do
		local e = table.remove(aRefaire, 1)
		if not e then
			hook.Remove("Think", "kvn_polices_refaire")
			return
		end
		creer(e[1], e[2])
	end
end

local function verifier()
	local reste = false
	for f, polices in pairs(attente) do
		if chargee(f) then
			etat[f] = true
			for nom, donnees in pairs(polices) do aRefaire[#aRefaire + 1] = { nom, donnees } end
			attente[f] = nil
		else
			reste = true
		end
	end
	if #aRefaire > 0 then hook.Add("Think", "kvn_polices_refaire", vider) end
	if reste then
		prochain = prochain + 1
		if ESSAIS[prochain] then timer.Create("kvn_polices_attente", ESSAIS[prochain] - ESSAIS[prochain - 1], 1, verifier) end
	end
end

function surface.CreateFont(nom, donnees, ...)
	if isstring(nom) and istable(donnees) and isstring(donnees.font) and donnees.font ~= "" then
		local f = string.lower(donnees.font)

		for _, polices in pairs(attente) do polices[nom] = nil end
		if etat[f] == nil then etat[f] = chargee(donnees.font) end
		if etat[f] == false then
			attente[f] = attente[f] or {}
			attente[f][nom] = table.Copy(donnees)
			if not depart then
				depart = SysTime()
				prochain = 1
				timer.Create("kvn_polices_attente", ESSAIS[1], 1, verifier)
			end
		end
	end
	return creer(nom, donnees, ...)
end


concommand.Add("kaven_polices_attente", function()
	local n = 0
	for f, polices in pairs(attente) do
		local c = 0
		for _ in pairs(polices) do c = c + 1 end
		n = n + 1
		MsgN(string.format("[KAVEN] police en attente : %s (%d)", f, c))
	end
	if n == 0 then MsgN("[KAVEN] aucune police en attente") end
end)

