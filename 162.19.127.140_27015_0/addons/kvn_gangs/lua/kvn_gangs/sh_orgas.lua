-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_orgas.lua















KvnGangs = KvnGangs or {}
local G = KvnGangs
local C = G.Config

local cache = { n = -1, orgas = {}, parTeam = {}, liste = {} }

local function construire()
	local teams = RPExtraTeams
	if not istable(teams) or #teams == 0 then return false end
	if cache.n == #teams then return true end
	local orgas, parTeam, liste = {}, {}, {}
	local parCommande = {}
	for i, m in ipairs(teams) do
		if isstring(m.command) then parCommande[m.command] = { m = m, t = m.team or i } end
	end
	for ordre, g in ipairs(C.Gangs) do
		local chef = parCommande[g.chef]
		if chef then
			local o = { id = g.id, nom = g.nom, genre = "gang", ordre = ordre, teams = {}, chefTeam = chef.t,
				couleur = chef.m.color or Color(240, 106, 90), metiers = { chef.m.name } }
			o.teams[chef.t] = true
			parTeam[chef.t] = o
			for _, cmd in ipairs(g.membres) do
				local mb = parCommande[cmd]
				if mb then
					o.teams[mb.t] = true
					parTeam[mb.t] = o
					o.metiers[#o.metiers + 1] = mb.m.name
				end
			end
			orgas[o.id] = o
			liste[#liste + 1] = o
		end
	end
	local n = #liste
	for i, m in ipairs(teams) do
		if m.category == C.CategorieFamilles and isstring(m.command) and not orgas[m.command] then
			local t = m.team or i
			n = n + 1
			local o = { id = m.command, nom = m.name, genre = "famille", ordre = n, teams = { [t] = true }, team = t,
				couleur = m.color or Color(244, 154, 193), places = m.max, metiers = { m.name } }
			orgas[o.id] = o
			parTeam[t] = o
			liste[#liste + 1] = o
		end
	end
	cache = { n = #teams, orgas = orgas, parTeam = parTeam, liste = liste }
	return true
end


function G.Orgas()
	construire()
	return cache.liste
end


function G.Orga(id)
	construire()
	return id and cache.orgas[id] or nil
end


function G.OrgaDe(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end
	construire()
	return cache.parTeam[ply:Team()]
end


function G.IdDe(ply)
	local o = G.OrgaDe(ply)
	return o and o.id or nil
end


function G.Presents(id)
	local o = G.Orga(id)
	local liste = {}
	if not o then return liste end
	for t in pairs(o.teams) do
		for _, p in ipairs(team.GetPlayers(t)) do liste[#liste + 1] = p end
	end
	return liste
end


function G.NbPresents(id)
	local o = G.Orga(id)
	if not o then return 0 end
	local n = 0
	for t in pairs(o.teams) do n = n + team.NumPlayers(t) end
	return n
end


function G.EstChef(ply)
	local o = G.OrgaDe(ply)
	if not o then return false end
	if o.genre == "gang" then return ply:Team() == o.chefTeam end
	local LB = KAVEN and KAVEN.ListeBlanche
	return LB ~= nil and LB.Chef(ply, o.id) == true
end


function G.DecideurFamille(o)
	for _, p in ipairs(team.GetPlayers(o.team)) do
		if G.EstChef(p) then return p end
	end
	return nil
end


function G.Decideur(id)
	local o = G.Orga(id)
	if not o then return nil end
	if o.genre == "gang" then
		local p = team.GetPlayers(o.chefTeam)[1]
		return IsValid(p) and p or nil
	end
	local p = G.DecideurFamille(o)
	return IsValid(p) and p or nil
end


function G.EstDecideur(ply)
	local id = G.IdDe(ply)
	return id ~= nil and G.Decideur(id) == ply
end


function G.APage(ply)
	local o = G.OrgaDe(ply)
	if not o then return false end
	if o.genre == "famille" then return true end
	return ply:Team() == o.chefTeam
end


function G.NomDe(id)
	local o = G.Orga(id)
	return o and o.nom or tostring(id or "?")
end


local MOTS_VIDES = { les = true, la = true, le = true, de = true, du = true, des = true, famille = true, ["for"] = true,
	the = true, of = true, ["l'"] = true, gang = true, clan = true }
local sigles = {}



function G.Sigle(id)
	local o = G.Orga(id)
	if not o then return "" end
	if sigles[id] then return sigles[id] end
	local s = (G.SigleOrga and G.SigleOrga(o)) or (C.Sigles and C.Sigles[id])
	if not s then
		local l = {}
		for mot in string.gmatch(o.nom, "[^%s]+") do
			if not MOTS_VIDES[string.lower(mot)] then
				l[#l + 1] = string.upper(string.sub(mot, 1, 1))
				if #l == 2 then break end
			end
		end
		s = table.concat(l)
		if s == "" then s = string.upper(string.sub(o.nom, 1, 1)) end
	end
	sigles[id] = s
	return s
end


function G.CouleurOrga(o)
	return o and o.couleur or Color(240, 106, 90)
end

