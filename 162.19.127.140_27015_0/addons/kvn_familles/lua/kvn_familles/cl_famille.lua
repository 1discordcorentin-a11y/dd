-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/cl_famille.lua







local F = KvnFamilles
local C = F.Config
local G = KvnGangs

F.CL = F.CL or {}
local CL = F.CL

CL.STATUTS = { [0] = "Hors ligne", [1] = "En ville", [2] = "Ailleurs" }



local NBSP = "\194\160"


function F.Jours(s)
	s = math.max(0, tonumber(s) or 0)
	local j = math.floor(s / 86400)
	if j < 1 then return "aujourd'hui" end
	if j < 2 then return "hier" end
	if j < 21 then return j .. NBSP .. "jours" end
	if j < 60 then return math.floor(j / 7) .. NBSP .. "semaines" end
	if j < 730 then return math.floor(j / 30) .. NBSP .. "mois" end
	return math.floor(j / 365) .. NBSP .. "ans"
end


function F.IlYa(s)
	s = math.max(0, tonumber(s) or 0)
	local j = math.floor(s / 86400)
	if j < 1 then return "aujourd'hui" end
	if j < 2 then return "hier" end
	return "il y a " .. F.Jours(s)
end


function F.Dans(s)
	s = math.max(0, tonumber(s) or 0)
	local j = math.floor(s / 86400)
	if j < 1 then return "aujourd'hui" end
	if j < 2 then return "demain" end
	return "dans " .. F.Jours(s)
end


function F.JoursCourt(s)
	s = math.max(0, tonumber(s) or 0)
	local j = math.floor(s / 86400)
	if j < 1 then return "Auj." end
	if j < 21 then return j .. NBSP .. "j" end
	if j < 60 then return math.floor(j / 7) .. NBSP .. "sem." end
	if j < 730 then return math.floor(j / 30) .. NBSP .. "mois" end
	return math.floor(j / 365) .. NBSP .. "ans"
end


local ACCENTS = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ç"] = "c", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
	["î"] = "i", ["ï"] = "i", ["í"] = "i", ["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u",
	["ú"] = "u", ["ÿ"] = "y", ["ñ"] = "n", ["À"] = "a", ["Â"] = "a", ["Ç"] = "c", ["É"] = "e", ["È"] = "e", ["Ê"] = "e",
	["Î"] = "i", ["Ô"] = "o", ["Ù"] = "u", ["Û"] = "u",
}
function F.Cle(s)
	s = string.gsub(tostring(s or ""), "[\195][\128-\191]", function(c) return ACCENTS[c] or c end)
	return string.lower(s)
end


function F.EstSteamID(s)
	s = string.Trim(tostring(s or ""))
	if string.match(s, "^7656119%d%d%d%d%d%d%d%d%d%d$") or string.match(s, "^STEAM_[0-5]:[01]:%d+$") then return s end
	return nil
end



CL.version = CL.version or 0


function F.Donnees(etat)
	local fam = etat and etat.famille
	if not istable(fam) or not istable(fam.membres) then return nil end
	if fam.kvnPrete then return fam end
	CL.version = CL.version + 1
	fam.version = CL.version
	local maintenant = tonumber(fam.maintenant) or os.time()
	local max = tonumber(fam.avMax) or C.Avert.Max
	fam.moi = istable(fam.moi) and fam.moi or {}


	local noms = {}
	if istable(fam.noms) then
		for cle in pairs(C.Grades) do
			local n = fam.noms[cle]
			if isstring(n) and n ~= "" then noms[cle] = n end
		end
	end
	fam.noms = noms
	fam.nomsLe = istable(fam.nomsLe) and fam.nomsLe or {}
	fam.recuA = RealTime()
	if isstring(fam.id) then F.NomsGrades[fam.id] = noms end

	local choisiBD, choisiChef = F.NomChoisi("bras_droit", fam.id), F.NomChoisi("chef", fam.id)
	fam.txtBD = F.NomGrade("bras_droit", fam.id)
	fam.txtNommerBD = "Nommer " .. (choisiBD or "bras droit")
	fam.txtLieutenant = F.NomGrade("lieutenant", fam.id)
	fam.txtRecrue = "Il arrive " .. F.NomGrade("recrue", fam.id) .. "."
	CL.txtDecChef = choisiChef or "Le chef"
	CL.txtDecBD = (choisiBD or "Le bras droit") .. ", " .. (choisiChef or "chef") .. " absent"
	CL.txtDecPersonne = "Ni " .. (choisiChef or "chef") .. " ni " .. (choisiBD or "bras droit") .. " en ville"
	fam.parSid = {}
	fam.enVille = 0
	for _, m in ipairs(fam.membres) do
		m.zid = "fm_" .. tostring(m.s)
		m.n = tostring(m.n or "Inconnu")
		local d = C.Grades[m.g or ""] or C.Grades.membre
		m.gNom, m.icone, m.rang = F.NomGrade(m.g, fam.id), d.icone, d.rang
		m.chef, m.bd = m.g == "chef", m.g == "bras_droit"
		m.moi = m.s == fam.moi.s
		m.a = tonumber(m.a) or 0
		m.avTxt = m.a .. " sur " .. max
		m.depuis = F.JoursCourt(maintenant - (m.le or 0))
		m.depuisLong = (m.le and m.le > 0) and ("Dans la famille depuis le " .. os.date("%d/%m", m.le) .. " · " .. F.Jours(maintenant - m.le)) or ""
		m.jv = tonumber(m.j) or 0
		m.statut = CL.STATUTS[m.jv]
		if m.jv == 1 then fam.enVille = fam.enVille + 1 end
		if istable(m.av) then
			for _, a in ipairs(m.av) do
				a.zid = "fa_" .. tostring(a.id)
				a.r = tostring(a.r or "")
				a.meta = "Par " .. tostring(a.p or "?") .. ", " .. F.IlYa(maintenant - (a.le or 0)) .. " · s'efface "
					.. F.Dans((a.fin or 0) - maintenant)
			end
		end
		fam.parSid[m.s] = m
	end
	fam.places = tonumber(fam.places) or 0
	fam.n = #fam.membres

	fam.libres = nil
	if istable(fam.candidats) then
		for _, c in ipairs(fam.candidats) do
			c.zid = "fc_" .. tostring(c.s)
			c.n = tostring(c.n or "?")
			c.j = tostring(c.j or "")
			c.cle = F.Cle(c.n)
		end
	end
	fam.kvnPrete = true
	CL.vivantA = 0
	CL.decideurP = false
	return fam
end



local parSid = {}


function F.Vivant(fam)
	if not fam then return end
	local t = RealTime()
	if (CL.vivantA or 0) > t then return end
	CL.vivantA = t + 0.5
	for k in pairs(parSid) do parSid[k] = nil end
	for _, p in ipairs(player.GetAll()) do
		local s = p:SteamID64()
		if s then parSid[s] = p end
	end
	local o = G.MonOrga()
	local equipe = o and o.team
	local n = 0
	for _, m in ipairs(fam.membres) do
		local p = parSid[m.s]
		m.p = IsValid(p) and p or nil
		m.jv = m.p and ((equipe and m.p:Team() == equipe) and 1 or 2) or 0
		m.statut = CL.STATUTS[m.jv]
		if m.p then m.n = m.p:Nick() end
		if m.jv == 1 then n = n + 1 end
	end
	fam.enVille = n

	local d = o and G.Decideur(o.id)
	if d ~= CL.decideurP then
		CL.decideurP = d
		local m = IsValid(d) and fam.parSid[d:SteamID64()]
		CL.decideur = IsValid(d) and { nom = d:Nick(), bd = m and m.bd or false } or nil
	end
end

function F.Joueur(sid) return parSid[sid] end





CL.ecouteurs = CL.ecouteurs or {}

G.Recevoir[C.OP.RETOUR] = function(t)
	local TB = G.Tablette
	if TB and TB.Message and isstring(t.t) then TB.Message(t.t, t.ok == true) end
	for _, f in pairs(CL.ecouteurs) do
		local ok, err = pcall(f, t)
		if not ok then ErrorNoHalt("[Kaven Familles] retour : " .. tostring(err) .. "\n") end
	end
end


function F.Action(op, tbl)
	local TB = G.Tablette
	if TB and TB.Action then TB.Action(op, tbl) else G.Envoyer(op, tbl or {}) end
end


CL.choix = CL.choix or nil


function F.PourFamille(etat)
	return etat ~= nil and etat.orga ~= nil and etat.orga.genre == "famille" and istable(etat.famille)
end

