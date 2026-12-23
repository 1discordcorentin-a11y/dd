-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00d-carte-v2.lua
















KAVEN.V2 = KAVEN.V2 or {}
local V2 = KAVEN.V2
local CA = KAVEN.Cartes




V2.Emprises = {
	commissariat = { Vector(-11264, 2356, -1024), Vector(-9472, 3904, 1536) },
	casino = { Vector(-10464, 696, -1024), Vector(-8736, 1320, 1536) },
}


function V2.Actif()
	return CA.EstV2() and istable(V2.Donnees) and next(V2.Donnees) ~= nil
end


function V2.D(chemin)
	if not V2.Actif() then return nil end
	local t = V2.Donnees
	for k in string.gmatch(chemin, "[^%.]+") do
		if not istable(t) then return nil end
		t = t[tonumber(k) or k]
	end
	return t
end


function V2.Vec(t)
	if istable(t) and tonumber(t[1]) and tonumber(t[2]) and tonumber(t[3]) then
		return Vector(tonumber(t[1]), tonumber(t[2]), tonumber(t[3]))
	end
end


function V2.Ang(lacet) return Angle(0, tonumber(lacet) or 0, 0) end


function V2.Boite(b)
	local a, c = istable(b) and V2.Vec(b.min), istable(b) and V2.Vec(b.max)
	if not (a and c) then return nil end
	return { Vector(math.min(a.x, c.x), math.min(a.y, c.y), math.min(a.z, c.z)),
		Vector(math.max(a.x, c.x), math.max(a.y, c.y), math.max(a.z, c.z)) }
end


function V2.Zone(nom) return V2.Boite(V2.D(nom .. ".zone")) or V2.Emprises[nom] end


function V2.DansZoneRefaite(pos)
	if not isvector(pos) then return false end
	for nom, e in pairs(V2.Emprises) do
		local z = V2.Zone(nom)
		if pos:WithinAABox(e[1], e[2]) or (z and pos:WithinAABox(z[1], z[2])) then return true, nom end
	end
	return false
end







V2.Regles = {
	custom_police_armory = { "commissariat.objets.armurerie" },
	slownls_atm = { "commissariat.objets.distributeur", hauteur = 50 },
	kvn_police_geolier = { "commissariat.objets.geolier" },
	kvn_police_infirmier = { "commissariat.objets.infirmier" },
	kvn_police_ordinateur = { "commissariat.objets.bureau_commissaire", hauteur = 30 },
}
V2.ACote = { commissariat = "commissariat.lieux.parking", casino = "casino.centre" }
local SOL_V1 = 8
local grille = {}
local pris = {}


function V2.Reposer(classe, pos, ang, batiment)
	local r = V2.Regles[classe or ""]
	local cible = r and not pris[classe] and V2.D(r[1])
	local p = istable(cible) and V2.Vec(cible.pos)
	if p then
		pris[classe] = true
		return p + Vector(0, 0, r.hauteur or 0), V2.Ang(cible.lacet), "plan (" .. r[1] .. ")"
	end
	local base = V2.Vec(V2.D(V2.ACote[batiment] or ""))
	if not base then return pos, ang, "laisse en place (pas de plan)" end
	local n = grille[batiment] or 0
	grille[batiment] = n + 1
	local haut = isvector(pos) and math.max(0, pos.z - SOL_V1) or 0
	return base + Vector((n % 8) * 72, math.floor(n / 8) * 72, haut), ang or Angle(0, 0, 0),
		"a cote (" .. V2.ACote[batiment] .. ")"
end





V2.PermaProps = {



	[96] = { "bodyman_closet", Vector(-9602.5, 2628.8, 52.1), pos = Vector(-10010, 2891.3, 52), lacet = 270 },
	[110] = { "slownls_atm", Vector(-9975, 2458, 70), plan = "commissariat.objets.distributeur", hauteur = 62 },
	[119] = { "custom_police_armory", Vector(-10800, 3888, 52), plan = "commissariat.objets.armurerie", hauteur = 44 },


	[145] = { "slownls_atm", Vector(-8921, 763, 68), plan = "casino.distributeur", hauteur = 60,
		repli = { pos = Vector(-9856, 1462, 68), lacet = 90 } },

	[190] = { "prop_dynamic", Vector(-8766, 1576, 10), masque = true },
	[612] = { "prop_dynamic", Vector(-10278, 2340, 9), masque = true },
	[693] = { "prop_dynamic", Vector(-9953, 2483, 8), masque = true },
	[695] = { "pp_prop_effect", Vector(-9318, 1322, 16), masque = true },
	[696] = { "prop_dynamic", Vector(-9332, 1304, 10), masque = true },
	[697] = { "pp_prop_effect", Vector(-9366, 1324, 59), masque = true },
	[698] = { "prop_dynamic", Vector(-9380, 1319, 9), masque = true },
	[699] = { "pp_prop_effect", Vector(-8773, 1578, 14), masque = true },
}



function V2.Lieu(a)
	local c = istable(a) and V2.Vec(a.centre)
	if not c then return nil end
	return { centre = c, sol = c.z, dx = tonumber(a.dx) or 48, dy = tonumber(a.dy) or 48, lacet = tonumber(a.lacet) or 0 }
end


function V2.Ids(noms)
	local t = {}
	for _, n in ipairs(istable(noms) and noms or {}) do
		for _, id in ipairs(CA.Noms(n)) do t[#t + 1] = id end
	end
	return t
end





function V2.Batiments(liste)
	local pc, pk = V2.D("commissariat.portes"), V2.D("casino.portes")
	local function temoin(nom, ids)
		if isstring(nom) and CA.Noms(nom)[1] then return { CA.Noms(nom)[1], nom } end
		return { ids[1] or -1, "" }
	end
	local t = {}
	for _, b in ipairs(liste) do
		if b.titre == "Commissariat" and istable(pc) then
			local cles = V2.Ids(pc.gendarmerie)
			t[#t + 1] = { titre = "Gendarmerie", groupe = "Commissariat et mairie", temoin = temoin(pc.temoin, cles),
				entrees = V2.Ids(pc.publiques), cles = cles, verrouiller = true }
			local gign = V2.Ids(pc.gign)
			if #gign > 0 then
				t[#t + 1] = { titre = "GIGN", groupe = "GIGN", temoin = temoin(istable(pc.gign) and pc.gign[1], gign),
					entrees = {}, cles = gign, verrouiller = true }
			end




			local cellules = V2.Ids(V2.D("commissariat.cellules"))
			if #cellules > 0 then
				local premiere = istable(V2.D("commissariat.cellules")) and V2.D("commissariat.cellules")[1]
				t[#t + 1] = { titre = "Cellules", groupe = "Commissariat et mairie", temoin = temoin(premiere, cellules),
					entrees = {}, cles = cellules }
			end
		elseif b.titre == "Casino" and istable(pk) then
			local publiques, ouvertes = V2.Ids(pk.publiques), {}
			for _, id in ipairs(publiques) do ouvertes[id] = true end
			local cles = table.Add(table.Copy(publiques), V2.Ids(pk.privees))
			t[#t + 1] = { titre = "Casino", groupe = "Casino", temoin = temoin(pk.temoin, cles), entrees = {}, cles = cles,
				ouvertes = ouvertes, verrouiller = true }
		else
			t[#t + 1] = b
		end
	end
	return t
end



local P = {}




function P.police()
	local C = KvnPolice and KvnPolice.Config
	local d = V2.D("commissariat")
	if not (C and d) then return nil end
	local carte = CA.Nouvelle
	local centre, zone = V2.Vec(d.centre), V2.Boite(d.zone)
	if centre and C.Commissariat then C.Commissariat[carte] = centre end
	if zone and C.ZoneCommissariat then C.ZoneCommissariat[carte] = zone end
	local cellules = V2.Ids(d.cellules)
	if #cellules > 0 and C.PortesCellules then C.PortesCellules[carte] = cellules end

	local L, lieux, ordre = istable(d.lieux) and d.lieux or {}, {}, {}
	local function lieu(id, nom, sous, p)
		local v = V2.Vec(p)
		if v then lieux[id], ordre[#ordre + 1] = { nom = nom, sous = sous, pos = v }, id end
	end
	lieu("briefing", "Salle de briefing", "gendarmerie", L.briefing)
	lieu("hall", "Hall d'accueil", "gendarmerie", L.hall)
	lieu("parking", "Parking", "gendarmerie", L.parking)
	lieu("crise", "Salle de crise", "GIGN", L.crise)
	lieu("entrainement", "Centre d'entraînement", "GIGN, sous-sol", L.gign_entrainement)
	if lieux.hall then C.Lieux, C.OrdreLieux = lieux, ordre end


	local o, pos = istable(d.objets) and d.objets or {}, {}
	local function pnj(quoi, t)
		local v = istable(t) and V2.Vec(t.pos)
		if v then pos[quoi] = { pos = v, ang = V2.Ang(t.lacet) } end
	end
	pnj("geolier", o.geolier)
	pnj("infirmier", o.infirmier)
	local b = istable(o.bureau_commissaire) and o.bureau_commissaire
	local bv = b and V2.Vec(b.pos)
	if bv then
		local lacet = tonumber(b.lacet) or 90
		local avant = Angle(0, lacet, 0):Forward()
		if not b.meuble then
			pos.bureau = { pos = bv, ang = Angle(0, lacet, 0), modele = "models/props_combine/breendesk.mdl" }
			pos.chaise = { pos = bv - avant * 55, ang = Angle(0, lacet, 0), modele = "models/props_combine/breenchair.mdl" }
		end
		pos.ordinateur = { pos = bv + avant * 12 + Vector(0, 0, 30), ang = Angle(0, lacet + 180, 0) }
	end
	if next(pos) and C.Positions then C.Positions[carte] = pos end
	return string.format("commissariat%s, %d grille(s) de cellule, %d lieu(x), %d objet(s)", zone and " et sa zone" or "",
		#cellules, #ordre, table.Count(pos))
end


function P.pnj()
	local C = KvnPnj and KvnPnj.Config
	local t = C and C.Portes and C.Portes[CA.Nouvelle]
	if not (t and istable(t.armurier)) then return nil end
	C.Portes[CA.Nouvelle] = table.Copy(t)
	C.Portes[CA.Nouvelle].armurier = CA.ListeK(t.armurier)
	return #C.Portes[CA.Nouvelle].armurier .. " porte(s) de l'armurerie"
end




function P.telephone()
	if not KvnTel then return nil end
	local nouveaux = {
		commissariat = V2.Vec(V2.D("commissariat.lieux.hall")) or V2.Vec(V2.D("commissariat.centre")),
		casino = V2.Vec(V2.D("casino.centre")),
	}
	local n = 0
	local function corriger(liste)
		for _, l in ipairs(istable(liste) and liste or {}) do
			local v = nouveaux[l.id]
			if v then l.x, l.y, l.z, n = math.Round(v.x), math.Round(v.y), math.Round(v.z), n + 1 end
		end
	end
	local carte = KvnTel.Cartes and KvnTel.Cartes[CA.Nouvelle]
	if carte then
		KvnTel.Cartes[CA.Nouvelle] = table.Copy(carte)
		corriger(KvnTel.Cartes[CA.Nouvelle].lieux)
	end
	corriger(KvnTel.TousLieux)
	corriger(KvnTel.Lieux)
	return n > 0 and (n .. " lieu(x) corrige(s)") or nil
end




function P.capital()
	local KC = SERVER and KavenCapital
	local v = V2.Vec(V2.D("casino.centre"))
	if not (KC and v) then return nil end
	local fait = {}
	local lieux = KC.Services and KC.Services.Lieux and KC.Services.Lieux[CA.Nouvelle]
	for _, l in ipairs(lieux and lieux.depannage or {}) do
		if l.nom == "devant le casino" then l.pos = v fait[#fait + 1] = "devant le casino" end
	end
	if KC.ChargerPoints and not KC.KvnV2 then
		KC.KvnV2 = true
		local charger = KC.ChargerPoints
		function KC.ChargerPoints(...)
			local r = charger(...)
			local s = KC.Points and KC.Points.sites
			if s and s.casino and V2.DansZoneRefaite(s.casino) or (s and s.casino and s.casino:DistToSqr(Vector(-8858, 1737, 8)) < 400 * 400) then
				s.casino = v
			end
			return r
		end
		KC.ChargerPoints()
		fait[#fait + 1] = "site casino des missions"
	end
	return #fait > 0 and table.concat(fait, ", ") or nil
end



function P.pompiers()
	local KP = KvnPompiers
	if not (KP and KP.LieuxCarte) or KP.KvnV2 then return nil end
	local origine = KP.LieuxCarte
	local plan = V2.D("casino.pompiers")
	local function lieuCasino()
		local repere = istable(plan) and V2.Vec(plan.repere)
		local foyers, centre = {}, Vector(0, 0, 0)
		for _, f in ipairs(istable(plan) and plan.foyers or {}) do
			local v = istable(f) and V2.Vec(f[1])
			if v then
				foyers[#foyers + 1] = { pos = v, taille = isstring(f[2]) and f[2] or "moyen" }
				centre:Add(v)
			end
		end
		if not repere or #foyers == 0 then return nil end
		centre:Div(#foyers)
		local rayon = 0
		for i, f in ipairs(foyers) do
			rayon = math.max(rayon, centre:Distance(f.pos))
			local v = {}
			for j, g in ipairs(foyers) do
				if j ~= i then v[#v + 1] = { j = j, d = f.pos:Distance(g.pos) } end
			end
			table.sort(v, function(a, b) return a.d < b.d end)
			f.voisins = v
		end
		return { id = "boutique5", nom = "Casino", type = "Feu de commerce", repere = repere, foyers = foyers,
			depart = { 1, 2 }, centre = centre, rayon = rayon }
	end
	local fait = false
	KP.KvnV2 = true
	function KP.LieuxCarte()
		local r = origine()
		if not fait and string.lower(game.GetMap()) == CA.Nouvelle then
			fait = true
			local casino = lieuCasino()
			for i = #r.liste, 1, -1 do
				if r.liste[i].id == "boutique5" then
					if casino then r.liste[i] = casino else table.remove(r.liste, i) end
				end
			end
			r.parId.boutique5 = casino
		end
		return r
	end
	return plan and "feu du casino" or "feu de la Boutique 5 retire"
end



function P.chasseur()
	local Z = KvnChasseur and KvnChasseur.Zones
	local src = Z and Z[CA.Nouvelle]
	if not istable(src) then return nil end
	local zone = V2.Boite(V2.D("casino.zone"))
	local t = table.Copy(src)
	for _, z in ipairs(t) do
		if z.rang == 20 then z.boites = {} end
		if z.rang == 21 and zone then
			z.batiment = "Casino"
			z.boites = { { zone[1].x, zone[1].y, zone[1].z, zone[2].x, zone[2].y, zone[2].z } }
		end
	end
	Z[CA.Nouvelle] = t
	return zone and "Boutique 5 retiree, casino a sa zone" or "Boutique 5 retiree"
end


function P.accueil()
	local C = KvnAccueil and KvnAccueil.C
	local cam = V2.D("casino.camera_accueil")
	local a, b = istable(cam) and V2.Vec(cam.A or cam.a or cam[1]), istable(cam) and V2.Vec(cam.B or cam.b or cam[2])
	local t = C and C.Cameras and C.Cameras[CA.Nouvelle]
	if not (t and a and b) then return nil end
	C.Cameras[CA.Nouvelle] = table.Copy(t)
	C.Cameras[CA.Nouvelle].a, C.Cameras[CA.Nouvelle].b = a, b
	return "camera"
end


local SANS_PLANS = { pnj = true }


function V2.Appliquer()
	if V2.Applique or not CA.EstV2() then return nil end
	V2.Applique = true
	local faits, erreurs = {}, {}
	for _, nom in ipairs({ "police", "pnj", "telephone", "capital", "pompiers", "chasseur", "accueil" }) do
		if SANS_PLANS[nom] or V2.Actif() then
			local ok, r = pcall(P[nom])
			if not ok then erreurs[#erreurs + 1] = nom .. " : " .. tostring(r)
			elseif r then faits[#faits + 1] = nom .. " (" .. r .. ")" end
		end
	end
	local resume = string.format("[KAVEN] carte v%d (revision %d)%s : %s%s.\n", CA.Generation() or 2, CA.Revision(),
		V2.Actif() and "" or ", SANS PLANS (00c-carte-v2-donnees vide : positions de la v1)",
		#faits > 0 and table.concat(faits, ", ") or "rien a poser",
		#erreurs > 0 and (" ; ERREURS : " .. table.concat(erreurs, " | ")) or "")
	MsgC(#erreurs > 0 and KAVEN.Charte and KAVEN.Charte.Alerte or Color(34, 201, 190), resume)
	return resume
end

V2.Appliquer()

hook.Add("InitPostEntity", "kaven_carte_v2", function() V2.Appliquer() end)



if SERVER then



	function V2.Controler()
		if not CA.EstV2() then return nil end
		local faux = {}

		local function conforme(e, t)
			return t and e:GetClass() == t[1] and e:GetPos():DistToSqr(Vector(t[2], t[3], t[4])) <= 4
				and (t[5] == nil or e:GetName() == t[5])
		end
		local controle = CA.Controle and CA.Controle() or CA.ControleV2 or {}
		for id, t in pairs(controle) do
			local e = ents.GetMapCreatedEntity(id)
			if not IsValid(e) or not (conforme(e, t) or conforme(e, t.alt)) then
				faux[#faux + 1] = id
			end
		end
		if #faux > 0 then
			MsgC(KAVEN.Charte and KAVEN.Charte.Alerte or Color(240, 106, 90), string.format(
				"[KAVEN] carte v%d : TABLES DE PORTES PERIMEES (%d temoin(s) faux sur %d : %s). Relancer %s "
				.. "sur le .bsp publie, puis redemarrer.\n", CA.Generation() or 2, #faux, table.Count(controle), table.concat(faux, ", "),
				CA.EstV3() and "C:/kaven-carte/v3/outils/exporter_v3.py" or "correspondance.py"))
		end
		return #faux
	end



	function V2.PoserArmurerie()
		local a = V2.D("commissariat.objets.armurerie")
		local p = istable(a) and V2.Vec(a.pos)
		if not p or not scripted_ents.GetStored("custom_police_armory") then return false end
		if #ents.FindByClass("custom_police_armory") > 0 then return false end
		local e = ents.Create("custom_police_armory")
		if not IsValid(e) then return false end
		e:SetPos(p + Vector(0, 0, 2))
		e:SetAngles(V2.Ang(a.lacet))
		e:Spawn()
		e:Activate()
		local phys = e:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
		return true
	end



	function V2.ReposerPermaProps()
		if not V2.Actif() then return nil end
		local lignes = {}
		for id, r in SortedPairs(V2.PermaProps) do
			local ent
			for _, e in ipairs(ents.FindByClass(r[1])) do
				if IsValid(e) and e:GetPos():DistToSqr(r[2]) < 64 then ent = e break end
			end
			if not ent then
				lignes[#lignes + 1] = id .. " " .. r[1] .. " : introuvable a sa place de la v1 (deja deplace, ou retire en jeu)"
			elseif r.masque then
				ent:Remove()
				lignes[#lignes + 1] = id .. " " .. r[1] .. " : masque (dans les murs neufs)"
			else
				local cible = r.plan and V2.D(r.plan)
				local p, lacet = istable(cible) and V2.Vec(cible.pos), istable(cible) and cible.lacet
				if p then
					p = p + Vector(0, 0, r.hauteur or 0)
				elseif r.repli then
					p, lacet = r.repli.pos, r.repli.lacet
				elseif r.pos then
					p, lacet = r.pos, r.lacet
				else
					local a
					p, a = V2.Reposer(nil, ent:GetPos(), ent:GetAngles(), select(2, V2.DansZoneRefaite(r[2])))
					lacet = a and a.y or 0
				end
				ent:SetPos(p)
				ent:SetAngles(V2.Ang(lacet))
				ent.KvnRepose = true
				local phys = ent:GetPhysicsObject()
				if IsValid(phys) then phys:EnableMotion(false) end
				lignes[#lignes + 1] = string.format("%d %s : %d %d %d -> %d %d %d (%s)", id, r[1], r[2].x, r[2].y, r[2].z, p.x, p.y,
					p.z, (cible and r.plan) or (r.repli and "repli, pas de place au plan") or "place choisie")
			end
		end
		local resume = "[KAVEN] carte v2, PermaProps de la prod : " .. table.concat(lignes, " ; ")
		MsgN(resume)
		file.CreateDir("kaven_carte")
		file.Write("kaven_carte/v2_permaprops.txt", os.date("%d/%m/%Y %H:%M:%S") .. "\n" .. table.concat(lignes, "\n") .. "\n")
		return resume
	end


	hook.Add("InitPostEntity", "kaven_carte_v2_serveur", function()
		timer.Simple(6, V2.ReposerPermaProps)
		timer.Simple(10, function()
			V2.Controler()
			if V2.PoserArmurerie() then MsgC(Color(34, 201, 190), "[KAVEN] carte v2 : armurerie de la police posee.\n") end
		end)
	end)
	hook.Add("PostCleanupMap", "kaven_carte_v2_serveur", function()
		timer.Simple(2, V2.ReposerPermaProps)
		timer.Simple(3, V2.PoserArmurerie)
	end)
end

