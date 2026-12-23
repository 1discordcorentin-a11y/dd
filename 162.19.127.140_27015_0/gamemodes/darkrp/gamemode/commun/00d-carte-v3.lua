-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00d-carte-v3.lua


















local V3 = KAVEN.V3
local CA = KAVEN.Cartes
if not V3 then return end

local function hlm()
	local h = V3.D("hlm")
	return istable(h) and V3.Vec(h.vecteur) or nil
end

local P = {}




function P.police()
	local C = KvnPolice and KvnPolice.Config
	local pos = C and C.Positions and C.Positions[CA.Nouvelle]
	if not istable(pos) then return nil end
	pos.ordinateur_gign = { pos = Vector(-10580, 3760, 48), ang = Angle(0, 90, 0) }
	return "PC du bureau du GIGN"
end


local NOUVEAUX = {
	{ id = "gare", nom = "Gare routière", categorie = "transports", chemin = "lieux.gare_routiere.reperes.entree", pres = "près de la" },
	{ id = "usine", nom = "Usine désaffectée", categorie = "travail", chemin = "lieux.usine.reperes.entree", pres = "près de l'" },
	{ id = "front_de_mer", nom = "Front de mer", categorie = "loisirs", chemin = "front_de_mer.reperes.promenade", pres = "près du" },
	{ id = "plage", nom = "Plage du Cabanon", categorie = "loisirs", chemin = "front_de_mer.reperes.plage", pres = "près de la" },
	{ id = "hotel", nom = "Hôtel Castelmar", categorie = "commerces", chemin = "lieux.palace.reperes.entree", pres = "près de l'" },
	{ id = "jetee", nom = "Jetée", categorie = "loisirs", chemin = "lieux.jetee.reperes.entree_jetee", pres = "près de la" },
}



local function presDuHlm(x, y)
	local h = V3.D("hlm.boite")
	return istable(h) and x >= h[1] - 400 and x <= h[3] + 400 and y >= h[2] - 400 and y <= h[4] + 400
end

function P.telephone()
	if not KvnTel then return nil end
	local v = hlm()
	local n = 0
	local function corriger(liste)
		if not istable(liste) then return end
		for i = #liste, 1, -1 do
			local l = liste[i]
			local x, y = tonumber(l.x), tonumber(l.y)
			if x and y and (l.id == "centrale" or l.id == "ferme" or l.id == "fontaine") and V3.ZoneDe(Vector(x, y, tonumber(l.z) or 0)) then
				table.remove(liste, i)
				n = n + 1
			elseif l.id == "residence" and v and x and y and presDuHlm(x, y) then
				l.x, l.y = math.Round(x + v.x), math.Round(y + v.y)
				n = n + 1
			elseif l.id == "pizzahut" and l.nom == "Pizza Hut" and V3.Vec(V3.D("lieux.mcdo.reperes.entree")) then

				local p = V3.Vec(V3.D("lieux.mcdo.reperes.entree"))
				l.nom, l.x, l.y, l.z = "McDonald's", math.Round(p.x), math.Round(p.y), math.Round(p.z)
				n = n + 1
			end
		end
		local ids = {}
		for _, l in ipairs(liste) do ids[l.id] = true end
		for _, x in ipairs(NOUVEAUX) do
			local p = V3.Vec(V3.D(x.chemin))
			if p and not ids[x.id] then
				liste[#liste + 1] = { id = x.id, nom = x.nom, categorie = x.categorie, x = math.Round(p.x), y = math.Round(p.y),
					z = math.Round(p.z) }
				n = n + 1
			end
		end
	end
	local carte = KvnTel.Cartes and KvnTel.Cartes[CA.Nouvelle]
	if carte then
		KvnTel.Cartes[CA.Nouvelle] = table.Copy(carte)
		corriger(KvnTel.Cartes[CA.Nouvelle].lieux)
	end

	corriger(KvnTel.TousLieux)
	corriger(KvnTel.Lieux)
	return n > 0 and (n .. " changement(s) de lieux") or nil
end


function P.presde()
	local n = 0
	for _, C in ipairs({ KvnChasseur and KvnChasseur.Config, KvnFerrailleur and KvnFerrailleur.Config, KvnGangs and KvnGangs.Config }) do
		if istable(C) and istable(C.PresDe) then
			for _, x in ipairs(NOUVEAUX) do
				if C.PresDe[x.id] == nil then C.PresDe[x.id] = x.pres n = n + 1 end
			end
		end
	end

	local C = KvnChasseur and KvnChasseur.Config
	if istable(C) and istable(C.PresDeMot) then
		for mot, pres in pairs({ ["Hôtel"] = "près de l'", ["Palais"] = "près du", ["Gare"] = "près de la", ["Usine"] = "près de l'",
			["Ponchettes"] = "près des", ["Restaurant"] = "près du", ["Pavillon"] = "près du", ["Galerie"] = "près de la",
			["Cabinet"] = "près du", ["Tabac-presse"] = "près du", ["Glacier"] = "près du", ["Brasserie"] = "près de la",
			["Ancienne"] = "près de l'", ["Loge"] = "près de la", ["Bureau"] = "près du", ["Le"] = "près du" }) do
			if C.PresDeMot[mot] == nil then C.PresDeMot[mot] = pres n = n + 1 end
		end
	end

	local M = KvnGangs and KvnGangs.Config and KvnGangs.Config.Mallette
	if istable(M) and istable(M.LieuxHorsCentre) and istable(M.LieuxCentre) then
		for _, id in ipairs({ "usine", "front_de_mer", "plage", "hotel", "jetee" }) do
			if not table.HasValue(M.LieuxHorsCentre, id) then M.LieuxHorsCentre[#M.LieuxHorsCentre + 1] = id end
		end
		if not table.HasValue(M.LieuxCentre, "gare") then M.LieuxCentre[#M.LieuxCentre + 1] = "gare" end
	end
	return n > 0 and (n .. " texte(s)") or nil
end


function P.chasseur()
	local Z = KvnChasseur and KvnChasseur.Zones
	local src = Z and Z[CA.Nouvelle]
	if not istable(src) then return nil end
	local v = hlm()
	local t = table.Copy(src)
	local function boites(zs)
		local out = {}
		for _, b in ipairs(zs or {}) do
			local a, c = V3.Vec(b.min), V3.Vec(b.max)
			if a and c then out[#out + 1] = { a.x, a.y, a.z, c.x, c.y, c.z } end
		end
		return out
	end


	local remplace = V3.HlmRemplace()
	local hlmRangs = {}
	for _, p in ipairs(remplace and V3.D("hlm.proprietes") or {}) do hlmRangs[tonumber(p.rang) or 0] = p end
	local deplacees, videes, remplacees = 0, 0, 0
	for _, z in ipairs(t) do
		if z.rang == 16 or z.rang == 17 or z.rang == 43 or (z.rang == 45 and V3.D("lieux.mcdo")) then


			z.boites = {}
			videes = videes + 1
		elseif remplace and z.rang >= 3 and z.rang <= 14 then
			local p = hlmRangs[z.rang]
			z.boites = p and boites(p.zones) or {}
			remplacees = remplacees + 1
		elseif v then
			for _, b in ipairs(z.boites or {}) do
				local c = Vector((b[1] + b[4]) / 2, (b[2] + b[5]) / 2, (b[3] + b[6]) / 2)
				if V3.ZoneDe(c) == "hlm" then
					b[1], b[4] = b[1] + v.x, b[4] + v.x
					b[2], b[5] = b[2] + v.y, b[5] + v.y
					b[3], b[6] = b[3] + v.z, b[6] + v.z
					deplacees = deplacees + 1
				end
			end
		end
	end

	local u = V3.D("lieux.usine.zones")
	if istable(u) then
		t[#t + 1] = { rang = 53, batiment = "Usine désaffectée", boites = boites({ u.halle, u.bureaux }) }
	end

	local BATIMENT = { palace = true, immeuble_1 = true, immeuble_2 = true, gare_routiere = true, ponchettes = true }
	local neuves = 0
	for _, p in ipairs(V3.D("proprietes") or {}) do
		local titre = BATIMENT[p.lieu] and V3.D("lieux." .. p.lieu .. ".nom") or nil
		t[#t + 1] = { rang = p.rang, batiment = titre, boites = boites(p.zones) }
		neuves = neuves + 1
	end
	Z[CA.Nouvelle] = t
	return string.format("%d piece(s) du HLM deplacee(s), %d rang(s) du HLM remplace(s), %d propriete(s) sans piece, usine "
		.. "et %d propriete(s) neuve(s)", deplacees, remplacees, videes, neuves)
end



local function feuDuHall(l, base)
	base = base or "hlm.feu"
	local nf = V3.D(base .. ".foyers")
	if not istable(nf) then return false end
	local foyers, centre = {}, Vector(0, 0, 0)
	for _, f in ipairs(nf) do
		local p = istable(f) and V3.Vec(f.pos)
		if p then
			foyers[#foyers + 1] = { pos = p, taille = f.taille or "moyen" }
			centre:Add(p)
		end
	end
	if #foyers == 0 then return false end
	centre:Div(#foyers)
	local rayon = 0
	for i, f in ipairs(foyers) do
		rayon = math.max(rayon, centre:Distance(f.pos))
		local vs = {}
		for j, g in ipairs(foyers) do
			if j ~= i then vs[#vs + 1] = { j = j, d = f.pos:Distance(g.pos) } end
		end
		table.sort(vs, function(a, b) return a.d < b.d end)
		f.voisins = vs
	end
	l.foyers, l.centre, l.rayon = foyers, centre, rayon
	l.repere = V3.Vec(V3.D(base .. ".repere")) or centre
	return true
end



function P.pompiers()
	local KP = KvnPompiers
	if not (KP and KP.LieuxCarte) or KP.KvnV3 then return nil end
	local origine = KP.LieuxCarte
	local v = hlm()
	local fait = false
	KP.KvnV3 = true
	function KP.LieuxCarte()
		local r = origine()
		if not fait and string.lower(game.GetMap()) == CA.Nouvelle then
			fait = true
			for i = #r.liste, 1, -1 do
				local l = r.liste[i]
				if l.id == "boutique1" or l.id == "boutique2" then
					table.remove(r.liste, i)
					r.parId[l.id] = nil
				elseif l.id == "residence" and V3.HlmRemplace() and feuDuHall(l) then

				elseif l.id == "residence" and v then
					l.repere = l.repere + v
					l.centre = l.centre + v
					for _, f in ipairs(l.foyers) do f.pos = f.pos + v end
				elseif l.id == "pizzahut" and V3.D("lieux.mcdo") and feuDuHall(l, "lieux.mcdo.feu") then


					l.nom = "McDonald's"
				elseif l.id == "entrepot2" then
					l.nom = "Entrepôt près de l'usine"
				end
			end
		end
		return r
	end
	return "feux des Boutiques 1 et 2 retires, feu de la residence " .. (V3.HlmRemplace() and "dans le hall de l'immeuble en H"
		or "deplace")
end




function P.capital()
	local KC = SERVER and KavenCapital
	if not KC then return nil end
	local fait = {}
	local lieux = KC.Services and KC.Services.Lieux and KC.Services.Lieux[CA.Nouvelle]
	local REMPLACE = {
		["sur la route de la ferme"] = { "sur le boulevard du front de mer", "points.panne_front_de_mer" },
		["devant la centrale"] = { "devant l'usine", "points.panne_usine" },
		["sur la place de la fontaine"] = { "devant la Résidence Rockford", "points.panne_residence" },
	}
	for _, l in ipairs(lieux and lieux.depannage or {}) do
		local r = REMPLACE[l.nom]
		local p = r and V3.Vec(V3.D(r[2]))
		if p then
			fait[#fait + 1] = l.nom
			l.nom, l.pos = r[1], p
		end
	end
	for _, l in ipairs(lieux and lieux.navette or {}) do
		local p = V3.Vec(V3.D("lieux.gare_routiere.reperes.entree"))
		if l.nom == "sur la place de la fontaine" and p then
			fait[#fait + 1] = "navette de la fontaine"
			l.nom, l.pos = "à la gare routière", p
		end
	end
	return #fait > 0 and table.concat(fait, ", ") or nil
end


function P.profil()
	local C = KAVEN.ProfilConfig
	local vues = C and C.Vues and C.Vues[CA.Nouvelle]
	local v = hlm()
	local im = istable(vues) and vues.immobilier
	if not (istable(im) and istable(im.pos) and v) then return nil end
	C.Vues[CA.Nouvelle] = table.Copy(vues)
	local p = C.Vues[CA.Nouvelle].immobilier.pos
	p[1], p[2], p[3] = p[1] + v.x, p[2] + v.y, p[3] + v.z
	return "vue immobilier"
end


function V3.Appliquer()
	if V3.Applique or not V3.Actif() then return nil end
	V3.Applique = true


	local KV2 = KAVEN.V2
	local vest = V3.D("commissariat.objets.vestiaire")
	if KV2 and KV2.PermaProps and KV2.PermaProps[96] and istable(vest) and V3.Vec(vest.pos) then
		KV2.PermaProps[96].pos, KV2.PermaProps[96].lacet = V3.Vec(vest.pos) + Vector(0, 0, 44), tonumber(vest.lacet) or 0
	end
	local faits, erreurs = {}, {}
	for _, nom in ipairs({ "police", "telephone", "presde", "chasseur", "pompiers", "capital", "profil" }) do
		local ok, r = pcall(P[nom])
		if not ok then erreurs[#erreurs + 1] = nom .. " : " .. tostring(r)
		elseif r then faits[#faits + 1] = nom .. " (" .. r .. ")" end
	end
	local resume = string.format("[KAVEN] carte v3, lieux (revision %d) : %s%s.\n", CA.Revision(),
		#faits > 0 and table.concat(faits, ", ") or "rien a poser",
		#erreurs > 0 and (" ; ERREURS : " .. table.concat(erreurs, " | ")) or "")
	MsgC(#erreurs > 0 and KAVEN.Charte and KAVEN.Charte.Alerte or Color(34, 201, 190), resume)
	return resume
end

V3.Appliquer()
hook.Add("InitPostEntity", "kaven_carte_v3", function() V3.Appliquer() end)



if SERVER then








	function V3.ReposerPermaProps()
		if not V3.Actif() then return nil end
		local KV2 = KAVEN.V2
		local limite = V3.LimitePermaProps and V3.LimitePermaProps() or 0
		local lignes, n = {}, { deplaces = 0, masques = 0, plan = 0, cote = 0 }
		V3.OublierGrille()
		for _, e in ipairs(ents.GetAll()) do
			local id = IsValid(e) and e.PermaProps == true and tonumber(e.PermaProps_ID)
			if id and id <= limite and not e.KvnRepose then
				local pos, classe = e:GetPos(), e:GetClass()
				local p2, zone = V3.Recaler(pos)
				local comico = KV2 and KV2.DansZoneRefaite and select(2, KV2.DansZoneRefaite(pos)) == "commissariat"
				local avant = string.format("%d %s : %d %d %d", id, classe, pos.x, pos.y, pos.z)
				local cible, ang, regle
				if zone == "hlm" and p2 then
					cible, ang, regle = p2, e:GetAngles(), "suit le HLM"
					n.deplaces = n.deplaces + 1
				elseif comico or zone then
					if V3.EstDecor(classe) then
						e.KvnRetire = true
						e:Remove()
						lignes[#lignes + 1] = avant .. " -> masque (" .. (zone or "comico") .. ")"
						n.masques = n.masques + 1
					elseif comico then
						cible, ang, regle = KV2.Reposer(classe, pos, e:GetAngles(), "commissariat")
						if string.sub(regle or "", 1, 4) == "plan" then n.plan = n.plan + 1 else n.cote = n.cote + 1 end
					else
						cible, ang, regle = V3.ACote(zone, pos, e:GetAngles(), classe)
						n.cote = n.cote + 1
					end
				end
				if cible then
					e:SetPos(cible)
					if ang then e:SetAngles(ang) end
					e.KvnRepose = true
					local phys = e:GetPhysicsObject()
					if IsValid(phys) then phys:EnableMotion(false) end
					lignes[#lignes + 1] = string.format("%s -> %d %d %d (%s)", avant, cible.x, cible.y, cible.z, regle or "?")
				end
			end
		end
		local resume = string.format("[KAVEN] carte v3, PermaProps d'avant la v3 (numero <= %d) : %d suivent le HLM, %d a leur "
			.. "place du plan, %d a cote, %d decor(s) masque(s)", limite, n.deplaces, n.plan, n.cote, n.masques)
		MsgN(resume)
		file.CreateDir("kaven_carte")
		file.Write("kaven_carte/v3_permaprops.txt", os.date("%d/%m/%Y %H:%M:%S") .. "\n" .. resume .. "\n"
			.. table.concat(lignes, "\n") .. "\n")
		return resume
	end




	hook.Add("InitPostEntity", "kaven_carte_v3_serveur", function() timer.Simple(8, V3.ReposerPermaProps) end)
	hook.Add("PostCleanupMap", "kaven_carte_v3_serveur", function() timer.Simple(4, V3.ReposerPermaProps) end)
end

