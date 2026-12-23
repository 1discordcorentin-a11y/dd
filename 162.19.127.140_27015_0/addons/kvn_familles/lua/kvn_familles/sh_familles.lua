-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/sh_familles.lua












KvnFamilles = KvnFamilles or {}
local F = KvnFamilles
local C = F.Config
local G = KvnGangs

F.NWBrasDroit = "kvn_fam_bd"

local COULEUR_DEFAUT = Color(240, 106, 90)


function F.Famille(cmd)
	local o = isstring(cmd) and G.Orga(cmd) or nil
	if o and o.genre == "famille" then return o end
	return nil
end


function F.FamilleDe(ply)
	local o = G.OrgaDe(ply)
	if o and o.genre == "famille" then return o end
	return nil
end




F.NomsGrades = F.NomsGrades or {}


function F.NomChoisi(g, cmd)
	local l = isstring(cmd) and F.NomsGrades[cmd] or nil
	local n = l and g and l[g] or nil
	if isstring(n) and n ~= "" then return n end
	return nil
end



function F.NomGrade(g, cmd)
	if not (g and C.Grades[g]) then g = "membre" end
	return F.NomChoisi(g, cmd) or C.Grades[g].nom
end

function F.RangGrade(g)
	local d = g and C.Grades[g]
	return d and d.rang or 0
end

local function dans(liste, cmd)
	return isstring(cmd) and liste ~= "" and string.find(liste, "," .. cmd .. ",", 1, true) ~= nil
end



function F.EstBrasDroit(ply, cmd)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if SERVER and F.BrasDroitSid then return F.BrasDroitSid(cmd) == ply:SteamID64() end
	return dans(ply:GetNWString(F.NWBrasDroit, ""), cmd)
end


function F.EstChef(ply, cmd)
	local LB = KAVEN and KAVEN.ListeBlanche
	return LB ~= nil and LB.Chef ~= nil and LB.Chef(ply, cmd) == true
end




function F.DecideurFamille(o)
	if not o or not o.team then return nil end
	local joueurs = team.GetPlayers(o.team)
	for _, p in ipairs(joueurs) do
		if F.EstChef(p, o.id) then return p end
	end
	for _, p in ipairs(joueurs) do
		if F.EstBrasDroit(p, o.id) then return p end
	end
	return nil
end



local auto = { liste = nil, couleurs = {} }

local function ecart(a, b)
	local rm = (a.r + b.r) / 2
	local dr, dg, db = a.r - b.r, a.g - b.g, a.b - b.b
	return math.sqrt((2 + rm / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rm) / 256) * db * db)
end

local function attribuer(liste)
	auto.liste, auto.couleurs = liste, {}
	local prises = { C.Reserve }
	for _, o in ipairs(liste) do
		local c = o.genre == "famille" and C.Couleurs[o.id] or (o.genre ~= "famille" and o.couleur) or nil
		if c then prises[#prises + 1] = c end
	end
	for _, o in ipairs(liste) do
		if o.genre == "famille" and not C.Couleurs[o.id] then

			local choix, loin = nil, -1
			for _, c in ipairs(C.Palette) do
				local m = math.huge
				for _, p in ipairs(prises) do m = math.min(m, ecart(c, p)) end
				if m >= C.EcartMin then choix = c break end
				if m > loin then choix, loin = c, m end
			end
			choix = choix or o.couleur or COULEUR_DEFAUT
			auto.couleurs[o.id] = choix
			prises[#prises + 1] = choix
		end
	end
end



function F.CouleurOrga(o)
	if not o then return COULEUR_DEFAUT end
	if o.genre ~= "famille" then return o.couleur or COULEUR_DEFAUT end
	if C.Couleurs[o.id] then return C.Couleurs[o.id] end
	local liste = G.Orgas()
	if auto.liste ~= liste then attribuer(liste) end
	return auto.couleurs[o.id] or o.couleur or COULEUR_DEFAUT
end

function F.SigleOrga(o)
	return o and C.Sigles[o.id] or nil
end



function F.Brancher()
	if G.DecideurFamille ~= F.DecideurFamille then G.DecideurFamille = F.DecideurFamille end
	if G.CouleurOrga ~= F.CouleurOrga then G.CouleurOrga = F.CouleurOrga end
	if G.SigleOrga ~= F.SigleOrga then G.SigleOrga = F.SigleOrga end
	if F.BrancherServeur then F.BrancherServeur() end
	if F.BrancherClient then F.BrancherClient() end
end

hook.Add("InitPostEntity", "KvnFamilles_Brancher", function() F.Brancher() end)

