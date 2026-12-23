-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_page.lua














local E = KvnEtoile
local C = E.Config
local T = E.T
local L = E.Lieux

local P = {}
E.Page = P




function P.Masque(n)
	local m = C.Masques[tonumber(n) or 0]
	return m and m.id or nil
end

local function dansCasino(pos)
	return E.Dans(pos, L.casino.salle) or E.Dans(pos, L.casino.piece_caisse)
end

local function surToit(pos) return L.toit and E.Dans(pos, L.toit.zone) end




function P.ToitPolice(ply)
	local pos = IsValid(ply) and ply:GetPos()
	if pos and surToit(pos) then return T.pol_sur_toit end
	local S = L.escalier
	local escalier = S and ((S.reel and S.haut) or S.bas)
	if pos and escalier and math.abs(pos.z - escalier.pos.z) < 400 then return T.pol_toit, escalier.pos + Vector(0, 0, 50) end
	local A = L.ascenseur
	return T.pol_toit_loin, A and A.casino and A.casino.porte.pos + Vector(0, 0, 50)
end



function P.Role(ply, et)
	et = et or E.Etat
	if not IsValid(ply) then return nil end
	if E.Equipier(ply, et) then return "braqueur" end


	if E.EstPolicier(ply) then return E.PresDuCasse(ply:GetPos()) and "police" or nil end

	if et.phase == "casse" and (dansCasino(ply:GetPos()) or ply:GetNW2Bool("kvn_etoile_otage_bas", false)) then
		if et.bouclageA and CurTime() < et.bouclageA + C.Bouclage then return "client" end
		return "otage"
	end
	return nil
end

local CAMP = { braqueur = "braqueur", police = "police", client = "ville", otage = "ville" }


local function metres(ply, pos)
	if not pos then return nil end
	local m = ply:GetPos():Distance(pos) * 0.01905
	if m < 30 then return math.floor(m + 0.5) end
	return math.floor(m / 5 + 0.5) * 5
end









function E.PresDuCasse(pos)
	local c = L.casino and L.casino.centre
	if not c or not pos then return true end
	if pos.z < -10450 and pos.x > -12400 and pos.x < -10600 and pos.y > 2100 and pos.y < 3100 then return true end
	local s = L.casino.salle
	if s and s.min and s.max then
		local m = C.PresenceEcran or 500
		return pos.x > s.min.x - m and pos.x < s.max.x + m and pos.y > s.min.y - m and pos.y < s.max.y + m
	end
	local dx, dy = pos.x - c.x, pos.y - c.y
	return dx * dx + dy * dy < (C.Presence or 2500) ^ 2
end

function P.Objectif(ply, et, role)
	et = et or E.Etat
	role = role or P.Role(ply, et)
	local maintenant = CurTime()
	if role == "braqueur" then
		local m = E.Equipier(ply, et)
		if m.rendu then return T.obj_rendu end
		if m.abord then return T.obj_abord end
		if et.phase == "equipe" then return T.obj_equipe end
		if et.phase == "approche" then return T.obj_approche, L.casino.centre end
		if et.phase ~= "casse" then return nil end
		local pos = ply:GetPos()
		local A = L.ascenseur or {}


		if A.cabine and A.cabine.zone and E.Dans(pos, A.cabine.zone) then return nil end
		if not et.caisse then
			if et.bouclageA and maintenant < et.bouclageA + C.Bouclage then return T.obj_bouclage, L.casino.porte_caisse end
			return T.obj_caisse, L.casino.porte_caisse
		end
		local l = et.lance or {}
		local h = et.helico or {}
		if l.etat ~= 3 or not et.ouvertureA or maintenant < et.ouvertureA + C.Ouverture then
			if dansCasino(pos) then return T.obj_ascenseur, A.casino and A.casino.porte.pos + Vector(0, 0, 50) end
			if l.etat == 0 then return T.obj_lance, L.coffre.lance.pos end
			local pc = " · " .. math.floor(E.ProgresLance(et) * 100) .. " %"
			if l.etat == 1 then return T.obj_lance_brule .. pc, L.coffre.lance.pos end
			if l.etat == 2 then return T.obj_surchauffe .. pc, L.coffre.lance.pos end
			return T.obj_ouverture
		end
		local escalier = L.escalier and ((L.escalier.reel and L.escalier.haut) or L.escalier.bas)


		local plein = m.etoile or (m.pieces or 0) >= C.PiecesMax

		local appel = h.etat == "absent" and h.appel
		if plein and appel then return T.obj_appel end
		if h.etat == "pose" or h.etat == "approche" or plein then
			if surToit(pos) then return T.obj_helico, L.toit.aire.pos + Vector(0, 0, 60) end
			return plein and h.etat ~= "pose" and h.etat ~= "approche" and T.obj_sac_plein or T.obj_toit, escalier and escalier.pos + Vector(0, 0, 50)
		end

		if h.etat == "depart" and IsValid(ply) and ply:GetNW2Int("KvnEtoileSac", 0) > 0 then return T.obj_route end


		if et.assautA and not et.assautDonne and maintenant < et.assautA then
			return appel and T.obj_butin_police_appel or T.obj_butin_police, nil, et.assautA - maintenant
		end
		return appel and T.obj_butin_appel or T.obj_butin
	end
	if role == "police" then


		if et.phase ~= "casse" then return nil end
		local h = et.helico or {}
		local asc = L.ascenseur and L.ascenseur.casino and L.ascenseur.casino.porte.pos + Vector(0, 0, 50)
		local entree = et.assautDonne or (et.assautA and maintenant >= et.assautA)
		if entree and (h.etat == "approche" or h.etat == "pose") then return P.ToitPolice(ply) end
		if et.assautDonne then return T.pol_entre, asc end
		local porte
		for _, r in ipairs(L.rideaux or {}) do if r.nom == "porte" then porte = (r.min + r.max) / 2 end end
		porte = porte or L.casino.centre
		if et.charge and maintenant < et.charge then return T.pol_meche, porte end
		if et.otageSortiA and maintenant < et.otageSortiA + 8 then return T.pol_otage, L.liberation and L.liberation.pos end
		return T.pol_assaut, asc
	end
	if role == "client" then return T.client_sors, L.liberation and L.liberation.pos end
	if role == "otage" then return T.otage_ligne end
	return nil
end




local function chiffre(ply, et, role, ctx)
	local camp = CAMP[role]
	if not camp or et.phase == "repos" or et.phase == "fin" then return false end
	if role == "police" and et.phase ~= "casse" then return false end
	local d = { camp = camp }
	local libelle, reste = E.GrandChiffre(et)
	if role == "client" then
		libelle, reste = T.gc_rideaux, math.max(0, (et.bouclageA or 0) + C.Bouclage - CurTime())
	end

	if role == "police" then libelle, reste = nil, nil end
	local compteAssaut = libelle == T.gc_assaut
	if et.phase == "casse" and libelle then

		local police = role == "police"
		if libelle == T.gc_assaut_go then
			d.libelle, d.mot = police and T.gc_assaut_pol or T.gc_assaut, police and T.gc_assaut_pol_go or T.gc_assaut_go
		else
			d.libelle, d.reste = (compteAssaut and police) and T.gc_assaut_pol or libelle, math.max(0, reste or 0)
		end
	end
	local obj, pos, objReste = P.Objectif(ply, et, role)
	d.objectif = obj
	if objReste then d.objectifReste = math.max(0, objReste) else d.distance = metres(ply, pos) end
	if not d.libelle and not d.objectif then return false end

	if (et.relaches or 0) > (ctx.relaches or 0) then
		ctx.bonusId = (ctx.bonusId or 0) + 1
	end
	ctx.relaches = et.relaches or 0
	if (ctx.bonusId or 0) > 0 and compteAssaut and d.reste then d.bonus, d.bonusId = C.BonusOtage, ctx.bonusId end
	return d
end


local function equipe(ply, et, role)
	if role ~= "braqueur" or (et.phase ~= "approche" and et.phase ~= "casse") then return false end
	local liste = {}
	for _, m in ipairs(et.equipe or {}) do
		local etat = "vivant"
		if m.abord or m.hors == "fuite" then etat = "abord"
		elseif m.hors == "menotte" then etat = "arrete"
		elseif m.rendu then etat = "rendu"
		elseif not m.vivant then etat = "tombe" end
		liste[#liste + 1] = { masque = P.Masque(m.masque) or "pique", nom = m.nom or "?", etat = etat,
			toi = m.e == ply:EntIndex(), chef = m.chef == true, etoile = m.etoile == true }
	end
	return { equipe = liste }
end


local function sac(ply, et, role, ctx)
	if role ~= "braqueur" or et.phase ~= "casse" then return false end

	local m = E.Equipier(ply, et)
	if m and m.abord then return false end
	local montant = ply:GetNW2Int("KvnEtoileSac", 0)
	local pieces = ply:GetNW2Int("KvnEtoilePieces", 0)
	local etoile = ply:GetNW2Bool("KvnEtoileEtoile", false)
	if not et.ouvertureA and montant <= 0 and not etoile then return false end
	local d = { pieces = pieces, max = C.PiecesMax, montant = montant, etoile = etoile }
	if montant > (ctx.sac or 0) then
		ctx.gainId = (ctx.gainId or 0) + 1
		ctx.gain = montant - (ctx.sac or 0)
	end
	ctx.sac = montant
	if ctx.gainId then d.gain, d.gainId = ctx.gain, ctx.gainId end
	return d
end



local function invite(ply, et, role)
	local texte = ply:GetNW2String("KvnEtoileInvite", "")
	local refus = ply:GetNW2String("KvnEtoileRefus", "")
	if refus ~= "" then return { texte = refus, teinte = "rouge", touche = "E" } end
	if texte == "" then return false end
	local tenir = ply:GetNW2Float("KvnEtoileTenir", 0)
	local f = ply:GetNW2Float("KvnEtoileProgres", 0)
	local teinte = "lagon"
	if role == "police" then teinte = "bleu"
	elseif texte == T.inv_reddition then teinte = "blanc"
	elseif role == "braqueur" then teinte = "or" end
	local d = { texte = texte, teinte = teinte, touche = "E" }
	if tenir > 0 then
		d.tenir = tenir
		d.tenu = f > 0
		d.depuis = f * tenir
		d.fait = f >= 1
	end
	return d
end

local BANNIERE = { [T.gc_assaut] = "La police peut entrer dans", [T.gc_helico] = "Hélico dans", [T.gc_repart] = "L'hélico repart dans" }


local function banniere(ply, et, role)


	do return false end
	if role or et.phase ~= "casse" then return false end
	local libelle, reste = E.GrandChiffre(et)
	local d = { ton = "rouge", picto = "sirene", titre = T.ville_alerte }
	if libelle == T.gc_assaut_go then
		d.texte = "La police peut entrer"
	elseif libelle then
		d.texte = BANNIERE[libelle] or libelle
		d.reste = math.max(0, reste or 0)
	elseif et.assautDonne then
		d.texte, d.ton = "La police est entrée", "bleu"
	else
		d.texte = T.ville_alerte_sous
	end
	return d
end


local function nego(ply, et, role)
	if et.phase ~= "casse" or (role ~= "police" and role ~= "braqueur") then return false end
	local n = et.nego
	local moi = ply:EntIndex()
	if role == "police" then
		if not n then
			if et.assautDonne then return false end
			return { camp = "police", mode = "libre" }
		end
		if n.flic ~= moi then return false end
	elseif not n then
		return false
	else

		local m = E.Equipier(ply, et)
		if not m or m.abord or m.rendu or m.hors or not m.vivant then return false end
	end
	local d = { camp = role, restants = math.max(0, C.OtagesMax - (et.relaches or 0)) }
	local face
	if role == "police" then
		local b = n.braqueur and Entity(n.braqueur)


		if IsValid(b) and b:IsPlayer() then face = { nom = b:Nick(), role = "braqueurs" } else face = { nom = "" } end
	else
		local f = Entity(n.flic or 0)
		face = { nom = IsValid(f) and f:IsPlayer() and f:Nick() or "Le négociateur", role = "gendarmerie" }
	end
	d.lui = face
	if n.etat == "sonne" then
		d.mode = "sonne"
	else
		d.duree = math.max(0, CurTime() - (n.a or CurTime()))
		local monCote = role == "police" and "police" or "braqueurs"
		if n.prop then
			d.accord = n.prop.quoi
			d.mode = n.prop.par == monCote and "attente" or "propose"
		elseif n.dernier and CurTime() < (n.dernier.a or 0) + 2 then
			d.accord = n.dernier.quoi
			d.mode = n.dernier.oui and "accord" or "refus"
		else
			d.mode = "ligne"
		end
	end
	return d
end



function P.Persistants(ply, et, ctx)
	et = et or E.Etat
	ctx = ctx or {}
	local role = P.Role(ply, et)
	return {
		chiffre = chiffre(ply, et, role, ctx),
		equipe = equipe(ply, et, role),
		sac = sac(ply, et, role, ctx),
		invite = invite(ply, et, role),
		banniere = banniere(ply, et, role),
		nego = nego(ply, et, role),
	}, role
end




function P.Cerveau(ply, et, replique, duree, portrait)
	et = et or E.Etat
	local places = {}
	local moi = E.Equipier(ply, et)
	for n, mq in ipairs(C.Masques) do
		local p = { masque = mq.id }
		for _, m in ipairs(et.equipe or {}) do
			if m.masque == n then
				p.nom, p.gang, p.toi, p.chef = m.nom, m.gang, m.e == ply:EntIndex(), m.chef == true
			end
		end
		places[n] = p
	end
	return {
		places = places, min = C.EquipeMin, coffre = et.coffre or 0,
		reste = et.phase == "equipe" and math.max(0, (et.finPhase or 0) - CurTime()) or nil,
		replique = replique, duree = duree, chef = moi and moi.chef == true or false,
		refus = (not et.pret and et.raison) or nil, portrait = portrait,
	}
end



local function geste(liste, apres, g, ecran, d) liste[#liste + 1] = { apres = apres, geste = g, ecran = ecran, d = d } end

local function carton(liste, apres, ton, picto, titre, ligne, duree)
	geste(liste, apres, "montrer", "carton", { ton = ton, picto = picto, titre = titre, ligne = ligne })
	geste(liste, apres + (duree or 2.5), "cacher", "carton")
end

local function implique(ply, t)
	if not IsValid(ply) then return false end
	for _, n in ipairs(t.noms or {}) do if n.sid == ply:SteamID64() then return true end end
	for _, n in ipairs(t.police or {}) do if n == ply:Nick() then return true end end
	return false
end

local function moisFr(t)
	local mois = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre",
		"novembre", "décembre" }
	local d = os.date("*t", t or os.time())
	return d.day .. " " .. mois[d.month] .. " " .. d.year
end



function P.Moment(quoi, t, ply, et, ctx)
	et = et or E.Etat
	ctx = ctx or {}
	t = t or {}
	local role = P.Role(ply, et)
	local g = {}

	if quoi == "intro" then
		local membres = t.equipe or {}
		if role == "braqueur" then
			local n = math.max(1, #membres)
			local part = (t.duree or C.Alerte) / n
			geste(g, 0, "montrer", "scene", { camp = "braqueur", bandes = true, bord = "rouge", lieu = "Casino L'Étoile",
				masqueId = 1 })
			for i, m in ipairs(membres) do
				geste(g, (i - 1) * part, "montrer", "fige", { masque = P.Masque(m.masque) or "pique", nom = m.nom or "?",
					gang = m.gang or "", n = i, sur = n })
			end
			local cartes = {}
			for _, m in ipairs(membres) do cartes[#cartes + 1] = { masque = P.Masque(m.masque) or "pique" } end
			geste(g, t.duree or C.Alerte, "montrer", "fige", { titre = true, equipe = cartes })
			geste(g, (t.duree or C.Alerte) + 1.4, "cacher", "fige")


			geste(g, (t.duree or C.Alerte) + 1.4, "maj", "scene", { bandes = false, bord = false })
		elseif role == "client" or role == "otage" then
			geste(g, 0, "montrer", "scene", { camp = "ville", bord = "rouge" })
			carton(g, 0, "rouge", "sirene", "Braquage !", T.client_sors, 3)



			geste(g, (t.duree or C.Alerte) + 1.4, "cacher", "scene")
		end
	elseif quoi == "bouclage" then
		if role == "otage" then carton(g, (t.duree or C.Bouclage) + 0.2, "rouge", "cadenas", "Tu es otage", T.otage_ligne, 4) end
	elseif quoi == "ouverture" then
		if role == "braqueur" then
			local duree = t.duree or C.Ouverture
			geste(g, 0, "maj", "scene", { bandes = true, bord = "or" })
			geste(g, 0, "montrer", "coffre", { verrous = 10, sautes = 0, ouvert = false, montant = et.coffre or 0 })
			for i = 1, 10 do geste(g, i * duree * 0.55 / 10, "maj", "coffre", { sautes = i }) end
			geste(g, duree * 0.6, "maj", "coffre", { ouvert = true })


			geste(g, duree * 0.6 + 1.6, "cacher", "coffre")
			geste(g, duree * 0.6 + 1.6, "maj", "scene", { bandes = false, bord = false })
		end
	elseif quoi == "etoile" then
		if role == "braqueur" then carton(g, 0, "or", "diamant", "L'Étoile est décrochée", (t.qui or "?") .. " la porte à deux mains") end
		if role == "police" then carton(g, 0, "bleu", "diamant", "L'Étoile est décrochée", "Ne la laisse pas monter sur le toit") end
	elseif quoi == "saisie" then
		if role == "police" and t.qui == ply:Nick() then
			geste(g, 0, "montrer", "police", { mode = "saisie", prime = t.prime or 0, sac = t.valeur or 0 })
			geste(g, 4, "cacher", "police")
		end
	elseif quoi == "charge_possible" then
		if role == "police" then carton(g, 0, "bleu", "sirene", "Assaut !", T.pol_charge_ok, 4) end
	elseif quoi == "charge" then
		if role == "police" or role == "braqueur" or role == "otage" then
			local meche = t.meche or C.Meche
			geste(g, 0, "montrer", "meche", { reste = meche, total = meche, mot = role == "police" and "RECULEZ" or "ÇA VA SAUTER" })
			geste(g, meche, "cacher", "meche")
		end
	elseif quoi == "assaut" then
		if role then
			geste(g, 0, "montrer", "scene", { camp = CAMP[role] or "ville", eclair = "blanc", eclairId = math.floor(CurTime() * 10) })
			carton(g, 0.2, role == "police" and "bleu" or "rouge", "sirene", "Assaut !",
				role == "police" and "Le rideau a sauté : entre !" or "La police entre dans le casino", 2.5)
		end
	elseif quoi == "rendu" then
		if t.qui == ply:Nick() then carton(g, 0, "blanc", "mains", "Tu t'es rendu", T.obj_rendu, 3) end
	elseif quoi == "vol" then
		local abord, butin = {}, 0
		for _, m in ipairs(et.equipe or {}) do
			if m.abord then
				abord[#abord + 1] = { masque = P.Masque(m.masque) or "pique", nom = m.nom, toi = m.e == ply:EntIndex() }
				butin = butin + (m.sac or 0) + (m.etoileVal or 0)
			end
		end
		geste(g, 0, "montrer", "scene", { camp = "braqueur", bandes = true, bord = "or" })
		geste(g, 0, "montrer", "vol", { butin = butin, part = #abord > 0 and math.floor(butin / #abord) or 0,
			partage = false, abord = abord })
	elseif quoi == "arrivee" then
		ctx.part = t.part or 0
		geste(g, 0, "maj", "vol", { butin = t.total or 0, part = t.part or 0, partage = true })
		geste(g, 5, "cacher", "vol")
		geste(g, 5, "maj", "scene", { bandes = false, bord = false })
		ctx.volFin = RealTime() + 5
	elseif quoi == "une" then
		local suis = implique(ply, t)



		local apres = math.max(0, (ctx.volFin or 0) - RealTime())
		ctx.volFin = nil

		geste(g, apres, "cacher", "scene")
		if suis then
			local d = { camp = role == "police" and "police" or "braqueur", reussi = t.reussi == true }
			if role == "police" then
				local arretes = 0
				for _, m in ipairs(et.equipe or {}) do if m.hors == "menotte" or m.rendu then arretes = arretes + 1 end end
				if t.reussi then
					local enFuite = 0
					for _, n in ipairs(t.noms or {}) do if n.abord then enFuite = enFuite + 1 end end
					d.reussi = false
					d.enFuite, d.butin, d.recherche = enFuite, t.montant or 0, C.Recherche
				else
					d.reussi = true
					d.prime, d.arretes, d.otages, d.gendarmes = C.PrimeDejoue, arretes, et.relaches or 0, t.police or {}
					d.sauve = et.coffre or 0
				end
			else
				local liste = {}
				for _, n in ipairs(t.noms or {}) do liste[#liste + 1] = { masque = P.Masque(n.masque) or "pique", nom = n.nom } end
				d.equipe = liste
				if t.reussi and ctx.part then
					local abord = 0
					for _, n in ipairs(t.noms or {}) do if n.abord then abord = abord + 1 end end
					local record = et.records and et.records[1] and et.records[1].montant == t.montant
					d.part, d.butin, d.abord, d.sur, d.duree = ctx.part, t.montant or 0, abord, #(t.noms or {}), t.duree or 0
					d.record, d.recherche = record == true, C.Recherche
				else
					d.reussi = false
					local m = E.Equipier(ply, et)
					local raison = "helico"
					if m then
						if m.hors == "menotte" then raison = "arrete"
						elseif m.rendu then raison = "rendu"
						elseif not m.vivant then raison = "tombe" end
					end
					d.raison, d.delai = raison, C.Delai
				end
			end
			geste(g, apres, "montrer", "fin", d)
			geste(g, apres + 9, "cacher", "fin")
			apres = apres + 9.4
		end
		local equipe_, gendarmes = {}, {}
		for _, n in ipairs(t.noms or {}) do
			equipe_[#equipe_ + 1] = { masque = P.Masque(n.masque) or "pique", nom = n.nom, etat = n.abord and "abord" or "arrete" }
		end
		for _, n in ipairs(t.police or {}) do gendarmes[#gendarmes + 1] = n end
		if suis or role then
			geste(g, apres, "montrer", "journal", { reussi = t.reussi == true, date = moisFr(), montant = t.montant or 0,
				duree = t.duree or 0, coffre = et.coffre or 0, equipe = equipe_, gendarmes = gendarmes })
			geste(g, apres + 12, "cacher", "journal")
		end
	end
	return g
end

