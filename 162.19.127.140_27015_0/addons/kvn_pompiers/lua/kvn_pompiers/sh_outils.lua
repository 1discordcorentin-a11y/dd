-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_outils.lua







KvnPompiers = KvnPompiers or {}
local C = KvnPompiers.Config



local NBSP = "\194\160"
KvnPompiers.NBSP = NBSP

local function groupes(s)
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. NBSP .. "%2") until k == 0
	return s
end

function KvnPompiers.Nombre(n)
	local v = math.floor((tonumber(n) or 0) + 0.5)
	return (v < 0 and "-" or "") .. groupes(tostring(math.abs(v)))
end


function KvnPompiers.Argent(n)
	return KvnPompiers.Nombre(n) .. NBSP .. "$"
end


function KvnPompiers.Litres(l)
	return KvnPompiers.Nombre(l) .. NBSP .. "L"
end


function KvnPompiers.Temps(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. NBSP .. "s" end
	if s < 3600 then return math.floor(s / 60) .. NBSP .. "min" end
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if m == 0 or h >= 10 then return groupes(tostring(h)) .. NBSP .. "h" end
	return h .. NBSP .. "h" .. NBSP .. string.format("%02d", m)
end


function KvnPompiers.Distance(u)
	local m = math.max(0, (tonumber(u) or 0) * 0.0254)
	if m < 995 then
		return math.max(10, math.floor(m / 10 + 0.5) * 10) .. NBSP .. "m"
	end
	local s = string.format("%.1f", math.floor(m / 100 + 0.5) / 10)
	s = string.gsub(s, "%.0$", "")
	return (string.gsub(s, "%.", ",")) .. NBSP .. "km"
end


local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
}
local majuscules = {}
function KvnPompiers.Majuscules(s)
	s = tostring(s or "")
	local r = majuscules[s]
	if r then return r end
	r = string.gsub(string.upper(s), "[\195\197][\128-\191]", function(c) return ACCENTS[c] or c end)
	majuscules[s] = r
	return r
end



function KvnPompiers.Grade(sec)
	sec = tonumber(sec) or 0
	local g = 1
	for _, gr in ipairs(C.Grades) do
		if sec >= gr.seuil then g = gr.id end
	end
	return g
end

function KvnPompiers.InfoGrade(id)
	return C.Grades[math.Clamp(math.floor(tonumber(id) or 1), 1, #C.Grades)]
end


function KvnPompiers.Prochain(sec)
	local suivant = C.Grades[KvnPompiers.Grade(sec) + 1]
	return suivant and suivant.seuil or nil
end

function KvnPompiers.SalaireHeure(grade)
	local g = KvnPompiers.InfoGrade(grade).id
	return C.SalaireBase + C.SalaireParGrade * (g - 1)
end


function KvnPompiers.Paie(heure)
	local cfg = GAMEMODE and GAMEMODE.Config
	local delai = tonumber(cfg and cfg.paydelay) or C.PaieDefaut
	if delai <= 0 then delai = C.PaieDefaut end
	return math.floor((tonumber(heure) or 0) * delai / 3600 + 0.5)
end

local gradeDe = {}
for _, d in ipairs(C.Deblocages) do gradeDe[d.cle] = d.grade end


function KvnPompiers.ADebloque(grade, cle)
	local g = gradeDe[cle]
	return g ~= nil and (tonumber(grade) or 1) >= g
end



function KvnPompiers.EstPompier(ply)
	return IsValid(ply) and TEAM_POMPIER ~= nil and ply:Team() == TEAM_POMPIER
end

function KvnPompiers.Caserne()
	return C.Caserne[string.lower(game.GetMap())]
end

function KvnPompiers.DansCaserne(pos)
	local c = KvnPompiers.Caserne()
	return c ~= nil and pos ~= nil and pos:WithinAABox(c.mins, c.maxs)
end

function KvnPompiers.Bornes()
	return C.Bornes[string.lower(game.GetMap())] or {}
end


function KvnPompiers.BorneProche(pos, max)
	local meilleure, d2min = nil, (max or 1e9) ^ 2
	for _, b in ipairs(KvnPompiers.Bornes()) do
		local d2 = pos:DistToSqr(b)
		if d2 < d2min then meilleure, d2min = b, d2 end
	end
	return meilleure, meilleure and math.sqrt(d2min) or nil
end



function KvnPompiers.Engin(ent)
	if not IsValid(ent) then return nil end
	local classe = ent.GetVehicleClass and ent:GetVehicleClass() or ""
	if classe ~= "" then
		for _, v in ipairs(C.Vehicules) do
			if v.classe == classe then return v end
		end
	end
	local modele = string.lower(ent:GetModel() or "")
	for _, v in ipairs(C.Vehicules) do
		if v.modele and string.lower(v.modele) == modele then return v end
	end
	return nil
end





function KvnPompiers.JouerVue(w, nom)
	local o = IsValid(w) and w:GetOwner()
	if not (IsValid(o) and o:IsPlayer() and nom) then return 0 end
	local vm = o:GetViewModel()
	if not IsValid(vm) then return 0 end
	local s = vm:LookupSequence(nom)
	if not s or s < 0 then return 0 end
	vm:SendViewModelMatchingSequence(s)
	return vm:SequenceDuration(s) or 0
end



function KvnPompiers.AnimerJet(w, jet, seq, vide)
	local etat = jet and "jet" or (vide and "vide" or "repos")
	local t = CurTime()
	if w.KvnPompEtatAnim ~= etat then
		w.KvnPompEtatAnim = etat
		if jet then
			w.KvnPompAnimSuite = t + math.max(0.05, KvnPompiers.JouerVue(w, seq.ouvre) - 0.05)
			w.KvnPompAnimProchaine = seq.jet
		else
			w.KvnPompAnimSuite = t + math.max(0.05, KvnPompiers.JouerVue(w, seq.ferme) - 0.05)
			w.KvnPompAnimProchaine = (vide and seq.vide) or seq.repos
		end
	elseif w.KvnPompAnimSuite and t >= w.KvnPompAnimSuite then
		w.KvnPompAnimSuite = nil
		KvnPompiers.JouerVue(w, w.KvnPompAnimProchaine)
	end
end

