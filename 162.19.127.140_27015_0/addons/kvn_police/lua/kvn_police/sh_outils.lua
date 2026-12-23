-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_outils.lua




















KvnPolice = KvnPolice or {}
local C = KvnPolice.Config



local NBSP = "\194\160"
KvnPolice.NBSP = NBSP

local function groupes(s)
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. NBSP .. "%2") until k == 0
	return s
end


function KvnPolice.Argent(n)
	local v = math.floor((tonumber(n) or 0) + 0.5)
	local signe = v < 0 and "-" or ""
	return signe .. groupes(tostring(math.abs(v))) .. NBSP .. "$"
end


function KvnPolice.Temps(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. NBSP .. "s" end
	if s < 3600 then return math.floor(s / 60) .. NBSP .. "min" end
	local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
	if m == 0 then return groupes(tostring(h)) .. NBSP .. "h" end
	return groupes(tostring(h)) .. NBSP .. "h" .. NBSP .. string.format("%02d", m)
end


function KvnPolice.TempsPeine(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. NBSP .. "s" end
	local m, r = math.floor(s / 60), s % 60
	if r == 0 then return m .. NBSP .. "min" end
	return m .. NBSP .. "min" .. NBSP .. string.format("%02d", r)
end


function KvnPolice.TempsLong(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 86400 then return KvnPolice.Temps(s) end
	local j, h = math.floor(s / 86400), math.floor((s % 86400) / 3600)
	return j .. NBSP .. "j" .. (h > 0 and (NBSP .. h .. NBSP .. "h") or "")
end


function KvnPolice.Distance(u)
	local m = math.max(0, (tonumber(u) or 0) * 0.0254)
	if m < 1000 then return math.floor(m + 0.5) .. NBSP .. "m" end
	local km = math.floor(m / 100 + 0.5) / 10
	local s = string.format("%.1f", km)
	s = string.gsub(s, "%.0$", "")
	return string.gsub(s, "%.", ",") .. NBSP .. "km"
end


function KvnPolice.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end

function KvnPolice.Longueur(s)
	local n = 0
	for _ in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
	return n
end


function KvnPolice.Texte(v, max)
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.match(KvnPolice.Tronquer(v, max), "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end


function KvnPolice.Entier(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return math.Clamp(math.floor(v), min, max)
end


KvnPolice.DecalageHorloge = KvnPolice.DecalageHorloge or 0
function KvnPolice.Maintenant()
	return os.time() + (CLIENT and KvnPolice.DecalageHorloge or 0)
end


function KvnPolice.Lieu(pos, max)
	if not pos then return nil end
	if KvnTel and KvnTel.LieuPlusProche then
		local ok, l = pcall(KvnTel.LieuPlusProche, pos, max or 2500)
		if ok and type(l) == "table" and l.nom then return l.nom end
	end
	for _, id in ipairs(C.OrdreLieux) do
		local l = C.Lieux[id]
		if l and l.pos and pos:DistToSqr(l.pos) < 600 * 600 then return l.nom end
	end
	return nil
end


function KvnPolice.PosCommissariat()
	return C.Commissariat[string.lower(game.GetMap())] or (C.Lieux.hall and C.Lieux.hall.pos)
end

function KvnPolice.PresDuCommissariat(pos)
	if not pos then return false end

	local z = C.ZoneCommissariat and C.ZoneCommissariat[string.lower(game.GetMap())]
	if z then return pos:WithinAABox(z[1], z[2]) end
	local c = KvnPolice.PosCommissariat()
	if not c then return false end
	return pos:DistToSqr(c) <= C.RayonCommissariat * C.RayonCommissariat
end



function KvnPolice.EstVehiculeGIGN(ent)
	if not IsValid(ent) then return false end
	local parent = ent.GetParent and ent:GetParent()
	if IsValid(parent) and parent:IsVehicle() then ent = parent end
	local VP = KAVEN and KAVEN.VoituresPolice
	local v = VP and isfunction(VP.DeVehicule) and VP.DeVehicule(ent)
	return istable(v) and v.categorie == C.CategorieVehiculesGIGN
end



function KvnPolice.PresVehiculeGIGN(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	if ply:InVehicle() then return KvnPolice.EstVehiculeGIGN(ply:GetVehicle()) end
	for _, e in ipairs(ents.FindInSphere(ply:GetPos(), C.RayonVehiculeGIGN)) do
		if e:IsVehicle() and KvnPolice.EstVehiculeGIGN(e) then return true end
	end
	return false
end


function KvnPolice.PeutChangerPoste(ply)
	if not IsValid(ply) then return false end
	return KvnPolice.PresDuCommissariat(ply:GetPos()) or KvnPolice.PresVehiculeGIGN(ply)
end


function KvnPolice.HabillerPNJ(e, genre)
	local t = C.TenuesPNJ and C.TenuesPNJ[genre]
	if not (t and IsValid(e)) then return end
	if not string.find(string.lower(e:GetModel() or ""), t.motif, 1, true) then return end
	if t.skin then e:SetSkin(t.skin) end
	for nom, valeur in pairs(t.groupes or {}) do
		local g = e:FindBodygroupByName(nom)
		if g and g >= 0 then e:SetBodygroup(g, valeur) end
	end
end





function KvnPolice.Grade(sec)
	sec = tonumber(sec) or 0
	local g = 1
	for _, gr in ipairs(C.Grades) do
		if not gr.nomination and sec >= gr.seuil then g = gr.id end
	end
	return g
end


function KvnPolice.SurNomination(id)
	local gr = C.Grades[math.floor(tonumber(id) or 0)]
	return gr ~= nil and gr.nomination == true
end

function KvnPolice.InfoGrade(id)
	return C.Grades[math.Clamp(math.floor(tonumber(id) or 1), 1, #C.Grades)]
end


function KvnPolice.Prochain(sec)
	local g = KvnPolice.Grade(sec)
	local suivant = C.Grades[g + 1]
	return suivant and not suivant.nomination and suivant.seuil or nil
end




function KvnPolice.GradeFiche(f)
	if type(f) ~= "table" then return 1 end
	local g = KvnPolice.Grade(f.secondes)
	local force = tonumber(f.grade_force)
	if force and force > g then g = math.min(math.floor(force), #C.Grades) end
	return g
end


function KvnPolice.SalaireHeure(metier, grade, branche)
	if metier == "commissaire" then return C.SalaireCommissaire end
	if metier == "colonel" or (metier == "gipn" and branche == "commandement") then
		return C.Colonel and C.Colonel.salaire or C.SalaireCommissaire
	end
	local h = KvnPolice.InfoGrade(grade).heure
	if metier == "gipn" or metier == "bac" then h = h + C.BonusUnite end

	if KvnPolice.EstBranchePSIG(metier, branche) then h = h + (C.PSIG.bonus or 0) end
	return h
end


function KvnPolice.EstBranchePSIG(metier, branche)
	return C.PSIG ~= nil and (metier == "psig" or (metier == "policier" and branche == "psig"))
end


function KvnPolice.Paie(heure)
	local cfg = GAMEMODE and GAMEMODE.Config
	local delai = tonumber(cfg and cfg.paydelay) or C.PaieDefaut
	if delai <= 0 then delai = C.PaieDefaut end
	return math.floor((tonumber(heure) or 0) * delai / 3600 + 0.5)
end






local function remplacees()
	local A = SERVER and KAVEN and KAVEN.Armes
	if A and type(A.Remplacees) == "table" then return A.Remplacees end
	return C.Remplacees or {}
end

local function existe(classe)
	return weapons.GetStored(classe) ~= nil
end

function KvnPolice.ClasseArme(classe, repli)
	if type(classe) ~= "string" then return nil end
	local R = remplacees()
	classe = R[classe] or classe
	if not existe(classe) and C.Replis and C.Replis[classe] then
		local r = C.Replis[classe]
		classe = R[r] or r
	end
	if existe(classe) or not repli then return classe end
	repli = R[repli] or repli
	if existe(repli) then return repli end
	return classe
end

function KvnPolice.NomArme(classe)
	return C.NomsArmes[classe] or classe
end

function KvnPolice.EmplacementDe(classe)
	return C.EmplacementDe[classe]
end


function KvnPolice.KitBranche(id, grade)
	local b = C.Branches[id] or C.Branches[C.OrdreBranches[1]]
	local l = {}
	for _, classe in ipairs(b.armes(grade)) do l[#l + 1] = KvnPolice.ClasseArme(classe) end
	return l
end




function KvnPolice.Catalogue(metier, branche)
	local l = {}
	if metier == "gipn" then
		local b = C.Branches[branche] or C.Branches[C.OrdreBranches[1]]
		for _, e in ipairs(b.kit) do
			if not e.outil then
				local classe = KvnPolice.ClasseArme(e.classe)
				l[#l + 1] = { classe = classe, origine = e.classe, emplacement = C.EmplacementDe[e.classe] or "fusil",
					grade = e.min or 1, max = e.max, nom = KvnPolice.NomArme(classe) }
			end
		end
		return l
	end


	if KvnPolice.EstBranchePSIG(metier, branche) then
		for _, e in ipairs(C.PSIG.armes or {}) do
			local classe = KvnPolice.ClasseArme(e.classe)
			l[#l + 1] = { classe = classe, origine = e.classe, emplacement = e.emplacement, grade = e.grade or 1,
				nom = KvnPolice.NomArme(classe), unite = true }
		end
	end
	for _, e in ipairs(C.ArmesGN) do
		if metier ~= "bac" or e.emplacement == C.ArmesBAC.emplacement then
			local classe = KvnPolice.ClasseArme(e.classe, e.repli)
			l[#l + 1] = { classe = classe, origine = e.classe, emplacement = e.emplacement, grade = e.grade,
				nom = KvnPolice.NomArme(classe) }
		end
	end
	return l
end




function KvnPolice.ArmesPour(metier, grade, branche)
	grade = math.floor(tonumber(grade) or 1)
	local t = { poing = {}, pm = {}, fusil = {} }
	for _, e in ipairs(KvnPolice.Catalogue(metier, branche)) do
		local ok
		if metier == "commissaire" then
			ok = true
		elseif metier == "gipn" then
			ok = grade >= e.grade and grade <= (e.max or #C.Grades)
		else
			ok = grade >= e.grade
		end
		local liste = t[e.emplacement]
		if ok and liste and not table.HasValue(liste, e.classe) then liste[#liste + 1] = e.classe end
	end
	return t
end








local PRIORITE = { "fusil", "pm" }
function KvnPolice.SelectionPour(metier, grade, branche, sel, sansLimite)
	sel = type(sel) == "table" and sel or {}
	local debloquees = KvnPolice.ArmesPour(metier, grade, branche)
	local r = {}
	for _, em in ipairs(C.Emplacements) do
		local liste = debloquees[em]
		local voulu = sel[em]
		if voulu == "" or voulu == false then
			r[em] = false
		elseif type(voulu) == "string" and table.HasValue(liste, KvnPolice.ClasseArme(voulu)) then
			r[em] = KvnPolice.ClasseArme(voulu)
		elseif #liste == 0 then
			r[em] = false
		elseif metier == "bac" then
			local defaut = KvnPolice.ClasseArme(C.ArmesBAC.defaut)
			r[em] = table.HasValue(liste, defaut) and defaut or liste[1]
		else
			r[em] = liste[#liste]
		end
	end
	if sansLimite then return r end
	local garde
	for _, em in ipairs(PRIORITE) do
		if r[em] and type(sel[em]) == "string" and sel[em] ~= "" then garde = em break end
	end
	if not garde then
		for _, em in ipairs(PRIORITE) do
			if r[em] then garde = em break end
		end
	end
	for _, em in ipairs(PRIORITE) do
		if em ~= garde then r[em] = false end
	end
	return r
end



function KvnPolice.Kit(metier, grade, branche, sel, sansLimite)
	local choix = KvnPolice.SelectionPour(metier, grade, branche, sel, sansLimite)
	local l = {}
	for _, em in ipairs(C.Emplacements) do
		if choix[em] then l[#l + 1] = choix[em] end
	end
	if metier == "gipn" then
		local b = C.Branches[branche] or C.Branches[C.OrdreBranches[1]]
		for _, e in ipairs(b.kit) do
			if e.outil then l[#l + 1] = e.classe end
		end
		local stock = b.grenades or {}
		for _, g in ipairs(C.ArmesGrenades) do
			if (stock[g] or 0) > 0 then l[#l + 1] = g end
		end
	end

	if KvnPolice.EstBranchePSIG(metier, branche) then
		for _, o in ipairs(C.PSIG.outils or {}) do l[#l + 1] = o end
	end
	return l
end


function KvnPolice.StockGrenades(metier, branche)
	local t = {}
	if metier ~= "gipn" then return t end
	local b = C.Branches[branche] or C.Branches[C.OrdreBranches[1]]
	for classe, n in pairs(b.grenades or {}) do
		n = math.floor(tonumber(n) or 0)
		if n > 0 then t[classe] = n end
	end
	return t
end


function KvnPolice.GrenadesPour(metier, branche)
	local n = 0
	for _, k in pairs(KvnPolice.StockGrenades(metier, branche)) do n = n + k end
	return n
end




function KvnPolice.MunitionsKit(liste, _)
	local t = {}
	for _, classe in ipairs(liste or {}) do
		local m = C.Munitions[classe]
		if m then
			local cle = string.lower(m[1])
			t[cle] = (t[cle] or 0) + m[2]
		end
	end
	return t
end



function KvnPolice.JoueursHumains()
	return #player.GetHumans()
end



function KvnPolice.Flics()
	local n = 0

	for _, cle in ipairs({ "policier", "gipn", "commissaire", "colonel", "psig" }) do
		local t = KvnPolice.TeamDe(cle)
		for _, p in ipairs(t and team.GetPlayers(t) or {}) do
			if not p.kavenLeurre then n = n + 1 end
		end
	end
	return n
end


function KvnPolice.KevlarPalier(n)
	n = tonumber(n) or 0
	for _, p in ipairs(C.KevlarPaliers) do
		if n <= p[1] then return p[2] end
	end
	return C.KevlarMin
end



function KvnPolice.KevlarMetier(metier, n, branche)

	if KvnPolice.EstBranchePSIG(metier, branche) and C.PSIG.kevlar then return C.PSIG.kevlar end
	local k = KvnPolice.KevlarPalier(n or KvnPolice.Flics())

	if metier == "gipn" and C.KevlarGIGN then return C.KevlarGIGN end
	if metier == "gipn" then k = math.min(k + C.KevlarBonusRAID, C.KevlarMaxRAID or C.KevlarMax) end
	return math.Clamp(k, C.KevlarMin, C.KevlarMax)
end



function KvnPolice.Kevlar(a, _, branche)
	if type(a) == "string" or a == nil then return KvnPolice.KevlarMetier(a, nil, branche) end
	local s = IsValid(a) and a.KvnPolService
	if SERVER then return KvnPolice.KevlarMetier(s and s.metier, nil, s and s.branche) end
	local m = a == LocalPlayer() and KvnPolice.Moi
	local ms = m and m.service
	return KvnPolice.KevlarMetier(ms and ms.metier, nil, ms and ms.branche)
end




function KvnPolice.ModelesBAC()
	return C.ModelesBAC or C.ModelesHexedHommes
end

function KvnPolice.EstModeleBAC(m)
	m = string.lower(tostring(m or ""))
	for _, v in ipairs(KvnPolice.ModelesBAC()) do
		if string.lower(v) == m then return true end
	end
	return false
end






function KvnPolice.Peine(ids)
	if type(ids) ~= "table" then return nil end
	local vus, propres, secondes = {}, {}, 0
	for _, id in ipairs(ids) do
		local inf = type(id) == "string" and C.InfractionParId[id]
		if inf and not vus[id] then
			vus[id] = true
			propres[#propres + 1] = inf
			secondes = secondes + inf.secondes
		end
		if #propres >= #C.Infractions then break end
	end
	if #propres == 0 then return nil end
	table.sort(propres, function(a, b) return a.ordre < b.ordre end)
	local liste = {}
	for i, inf in ipairs(propres) do liste[i] = inf.id end
	return math.min(secondes, C.PeineMax), liste, secondes
end





function KvnPolice.CalculPeine(base, recidive, cooperation)
	base = math.max(0, tonumber(base) or 0)
	local s = base
	if recidive == true then s = s * (1 + (tonumber(C.RecidiveBonus) or 0)) end
	if cooperation == true then s = s * (1 - (tonumber(C.CooperationRemise) or 0)) end
	local max = tonumber(C.PeineMax) or 300
	local secondes = math.floor(math.min(s, max) + 0.5)
	return secondes, { base = base, recidive = recidive == true, cooperation = cooperation == true, avantPlafond = s,
		plafonne = s > max }
end



local equipes = {}

local function commandeDe(cle, cmd)
	for _, c in ipairs(C.CommandesMetiers[cle] or { C.Metiers[cle] }) do
		if c == cmd then return true end
	end
	return false
end


function KvnPolice.TeamDe(cle)
	if not C.Metiers[cle] or not RPExtraTeams then return nil end
	local t = equipes[cle]
	if t and RPExtraTeams[t] and commandeDe(cle, RPExtraTeams[t].command) then return t end
	equipes[cle] = nil

	for _, cmd in ipairs(C.CommandesMetiers[cle] or { C.Metiers[cle] }) do
		for i, job in pairs(RPExtraTeams) do
			if job.command == cmd then
				equipes[cle] = i
				return i
			end
		end
	end
end


function KvnPolice.CleDeTeam(t)
	local job = RPExtraTeams and RPExtraTeams[t]
	if not job then return nil end
	for _, cle in ipairs(C.OrdreMetiers) do
		if commandeDe(cle, job.command) then return cle end
	end
end


function KvnPolice.EstEquipePolice(ply)
	if not IsValid(ply) then return false end
	local cle = KvnPolice.CleDeTeam(ply:Team())
	return cle ~= nil and cle ~= "bac"
end





KvnPolice.RaisonTest = "Test d'entrée : clique pour le passer."




local function acces(ply)
	if SERVER then return KvnPolice.Acces and KvnPolice.Acces(ply) end
	if ply == LocalPlayer() then return KvnPolice.Moi end
end

local function encore(seuil, sec)
	return KvnPolice.Temps(math.max(0, (tonumber(seuil) or 0) - (tonumber(sec) or 0)))
end


function KvnPolice.Raison(ply, cle)
	if not IsValid(ply) or not C.Metiers[cle] then return nil end
	local a = acces(ply)
	if not a then
		if CLIENT and ply ~= LocalPlayer() then return nil end
		return "Ton dossier de gendarmerie se charge. Réessaie dans un instant."
	end
	local maintenant = KvnPolice.Maintenant()
	if a.radie then
		local fin = tonumber(a.radieJusqua) or 0
		return "Tu es blacklisté de la gendarmerie" .. (fin > maintenant and (" : encore " .. KvnPolice.TempsLong(fin - maintenant)) or "") .. "."
	end
	if (tonumber(a.suspenduJusqua) or 0) > maintenant then
		return "Tu es suspendu de la gendarmerie. Encore " .. KvnPolice.Temps(a.suspenduJusqua - maintenant) .. "."
	end
	if (tonumber(a.renvoiJusqua) or 0) > maintenant then
		return "Tu as été renvoyé du service. Reviens dans " .. KvnPolice.Temps(a.renvoiJusqua - maintenant) .. "."
	end
	local service = a.service
	if cle == "bac" and service and service.metier == "bac" then
		return "Tu es déjà à la BAC. Ta couverture se change au commissariat."
	end
	if cle == "commissaire" then

		if not a.listeBlanche then return "Le poste de commissaire se donne sur la liste du staff. Demande ton inscription." end
	elseif cle == "colonel" then

		if not a.colonelListe then
			return "Le poste de " .. C.NomsMetiers.colonel .. " se donne sur la liste du staff. Demande ton inscription."
		end
	else

		if not a.testOk then
			local attente = (tonumber(a.testProchain) or 0) - maintenant
			if attente > 0 then return "Test d'entrée : nouvel essai dans " .. KvnPolice.Temps(attente) .. "." end
			if cle == "policier" then return KvnPolice.RaisonTest end
			return "Il te faut d'abord réussir le test d'entrée, en cliquant sur Gendarme."
		end
		local grade = tonumber(a.grade) or KvnPolice.Grade(a.secondes)
		local sec = tonumber(a.secondes) or 0
		if cle == "gipn" then

			local requis = (a.raidListe and a.raidAncienne) and (C.GradeRAIDAvant or C.GradeRAID) or C.GradeRAID
			local g = KvnPolice.InfoGrade(requis)
			if grade < requis and not a.raidListe then
				return "Il te faut le grade de " .. g.nom .. " et la liste du GIGN : candidature sur le Discord (discord.gg/kavenrp, salon wl-gign)."
			end
			if grade < requis then
				return "Il te faut le grade de " .. g.nom .. "." .. (g.nomination and "" or (" Encore " .. encore(g.seuil, sec) .. "."))
			end

			if not a.raidListe then return "Il te faut la liste du GIGN : fais ta candidature sur le Discord (discord.gg/kavenrp, salon wl-gign)." end
		elseif cle == "bac" and grade < C.GradeBAC then
			local g = KvnPolice.InfoGrade(C.GradeBAC)
			return "Il te faut le grade d'" .. g.nom .. ". Encore " .. encore(g.seuil, sec) .. "."
		elseif cle == "psig" then



			local requis = (a.psigListe and a.psigAncienne) and (C.PSIG.gradeAvant or C.PSIG.grade) or C.PSIG.grade
			local g = KvnPolice.InfoGrade(requis)
			if grade < requis then

				return "Il te faut le grade de " .. g.nom .. "." .. (g.nomination and "" or (" Encore " .. encore(g.seuil, sec) .. "."))
			end
			if not a.psigListe then
				return "Il te faut la liste du PSIG : demande-la au Commandant de la Gendarmerie ou au Commandant du GIGN."
			end
		end
	end
	local places = a.places and a.places[cle]
	if places and (places.max or 0) > 0 and (places.prises or 0) >= places.max
		and not (service and service.metier == cle) then
		if cle == "bac" then return "Les " .. places.max .. " places de la BAC sont prises. Réessaie plus tard." end
		if cle == "gipn" then return "Le GIGN est au complet (" .. places.max .. " places). Réessaie plus tard." end
		if cle == "commissaire" then return "Les " .. places.max .. " postes de commissaire sont pris pour l'instant." end
		if cle == "colonel" then return "Le GIGN a déjà son colonel en service." end
		if cle == "psig" then return "Le PSIG est au complet (" .. places.max .. " places). Réessaie plus tard." end
		return "Plus de place pour l'instant."
	end
	return nil
end


function KvnPolice.EstColonelGIGN(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local t = KvnPolice.TeamDe("colonel")
	return t ~= nil and ply:Team() == t
end


function KvnPolice.EstPSIG(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local t = KvnPolice.TeamDe("psig")
	return t ~= nil and ply:Team() == t
end


function KvnPolice.EstGIGN(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local t = ply:Team()
	return t == KvnPolice.TeamDe("gipn") or KvnPolice.EstColonelGIGN(ply)
end




function KvnPolice.IntituleGrade(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end
	local s
	if SERVER then s = ply.KvnPolService elseif ply == LocalPlayer() then s = KvnPolice.Moi and KvnPolice.Moi.service end
	if s and s.metier == "commissaire" then return C.NomsMetiers.commissaire end
	if (s and s.metier == "gipn" and s.branche == "commandement") or KvnPolice.EstColonelGIGN(ply) then return C.NomsMetiers.colonel end
	local g
	if SERVER and KvnPolice.GradeDe then g = KvnPolice.GradeDe(ply)
	elseif ply == LocalPlayer() and KvnPolice.Moi then g = KvnPolice.Moi.grade end
	local info = g and KvnPolice.InfoGrade(g)
	return info and info.nom or nil
end
KvnPolice.Intitule = KvnPolice.IntituleGrade


function KvnPolice.PeutPrendre(ply, cle)
	return KvnPolice.Raison(ply, cle) == nil
end






function KvnPolice.PoserEnService()
	local R = KAVEN and KAVEN.Roles
	if not R or type(R.EnService) ~= "function" then return false end
	if R.EnService == KvnPolice.EnServiceKaven then return true end
	KvnPolice.EnServiceOrigine = R.EnService
	KvnPolice.EnServiceKaven = function(ply)
		if KvnPolice.EstEquipePolice(ply) then return true end
		return KvnPolice.EnServiceOrigine(ply)
	end
	R.EnService = KvnPolice.EnServiceKaven
	return true
end








local dansNombre = false
KvnPolice.EstMedecinRAID = KvnPolice.EstMedecinRAID or function(ply, ...)
	if not dansNombre and IsValid(ply) and ply:GetNW2Bool("kvn_pol_medecin", false) then return true end
	return KvnPolice.EstMedecinOrigine(ply, ...)
end
KvnPolice.NombreMedecinsRAID = KvnPolice.NombreMedecinsRAID or function(...)
	dansNombre = true
	local ok, n = pcall(KvnPolice.NombreMedecinsOrigine, ...)
	dansNombre = false
	if not ok then
		ErrorNoHalt("[Kaven Gendarmerie] NombreMedecins : " .. tostring(n) .. "\n")
		return 0
	end
	return n
end
function KvnPolice.PoserMedecin()
	local M = KvnMort
	if not (istable(M) and isfunction(M.EstMedecin) and isfunction(M.NombreMedecins)) then return false end
	if M.EstMedecin ~= KvnPolice.EstMedecinRAID then
		KvnPolice.EstMedecinOrigine = M.EstMedecin
		M.EstMedecin = KvnPolice.EstMedecinRAID
	end
	if M.NombreMedecins ~= KvnPolice.NombreMedecinsRAID then
		KvnPolice.NombreMedecinsOrigine = M.NombreMedecins
		M.NombreMedecins = KvnPolice.NombreMedecinsRAID
	end
	return true
end


hook.Add("PostGamemodeLoaded", "KvnPolice_Outils", function() KvnPolice.PoserEnService() end)
hook.Add("InitPostEntity", "KvnPolice_Outils", function()
	KvnPolice.PoserEnService()
	KvnPolice.PoserMedecin()
	timer.Simple(2, function()
		KvnPolice.PoserEnService()
		KvnPolice.PoserMedecin()
	end)
end)
hook.Add("OnReloaded", "KvnPolice_Outils", function()
	timer.Simple(1, function()
		KvnPolice.PoserEnService()
		KvnPolice.PoserMedecin()
	end)
end)



if CLIENT then
	hook.Add("KvnPolice_Etat", "KvnPolice_Horloge", function(t)
		if istable(t) and isnumber(t.maintenant) then KvnPolice.DecalageHorloge = t.maintenant - os.time() end
	end)
end

