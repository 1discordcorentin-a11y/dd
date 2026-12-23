-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/45-portes.lua













local C = KAVEN.Charte
local I = KAVEN.Interface
local PR = KAVEN.Proprietes

local BLEU = C.Famille("gouvernement")


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û" }
local majusculesMemo = {}
local function majuscules(t)
	local m = majusculesMemo[t]
	if m then return m end
	m = string.upper(t)
	for a, b in pairs(ACCENTS) do m = string.gsub(m, a, b) end
	majusculesMemo[t] = m
	return m
end


local function noms(t)
	local r = {}
	for id in pairs(t or {}) do
		local p = Player(id)
		if IsValid(p) then r[#r + 1] = p:Nick() end
	end
	return r
end


local function carte(d)
	local pad = I.E(16)
	local lignes = d.lignes or {}

	surface.SetFont("Kaven.SousTitre")
	local lt, ht = surface.GetTextSize(d.titre)
	local l = lt
	surface.SetFont("Kaven.Petit")
	local _, hl = surface.GetTextSize("Ag")
	for _, t in ipairs(lignes) do l = math.max(l, (surface.GetTextSize(t))) end

	local bas = d.prix or d.action
	local lp, la = 0, 0

	local touche, kw = d.touche or "F2", I.E(30)
	if d.prix then surface.SetFont("Kaven.Chiffres") lp = surface.GetTextSize(d.prix) end
	if d.action then
		surface.SetFont("Kaven.Minuscule")
		kw = math.max(kw, surface.GetTextSize(touche) + I.E(12))
		surface.SetFont("Kaven.Fort")
		la = surface.GetTextSize(d.action) + kw + I.E(10)
	end
	l = math.max(l, lp + la + I.E(24), I.E(260))

	local he = I.E(16)
	local h = pad + he + I.E(2) + ht + #lignes * (hl + I.E(2)) + (bas and I.E(40) or 0) + pad
	local w = l + pad * 2 + I.E(6)
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() / 2 + I.E(34))





	local A = KAVEN.Annonces
	if A and A.VerreFond then
		A.VerreFond(x, y, w, h, false)
	else
		draw.RoundedBox(I.E(14), x, y, w, h, C.Alpha(C.Encre, 232))
	end

	local cx = x + I.E(6) + pad
	local cy = y + pad
	I.TexteEspace(majuscules(d.etiquette), "Kaven.Minuscule", cx, cy, d.accent, I.E(2))
	cy = cy + he + I.E(2)
	draw.SimpleText(d.titre, "Kaven.SousTitre", cx, cy, C.Craie)
	cy = cy + ht
	for _, t in ipairs(lignes) do
		draw.SimpleText(t, "Kaven.Petit", cx, cy + I.E(2), C.CraieFaible)
		cy = cy + hl + I.E(2)
	end

	if bas then
		local by = y + h - pad - I.E(32)
		if d.prix then
			draw.SimpleText(d.prix, "Kaven.Chiffres", cx, by + I.E(16), C.Etincelle, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if d.action then
			local ax = x + w - pad
			draw.SimpleText(d.action, "Kaven.Fort", ax, by + I.E(16), C.Craie, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			surface.SetFont("Kaven.Fort")
			local lw = surface.GetTextSize(d.action)
			local k = I.E(30)
			local kx = ax - lw - I.E(8) - kw
			draw.RoundedBox(I.E(8), kx, by + I.E(1), kw, k, C.Craie)
			draw.SimpleText(touche, "Kaven.Minuscule", kx + kw / 2, by + I.E(1) + k / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function decrire(p)
	local n = #p.portes
	return string.format("%d m² · %d porte%s", p.m2 or 0, n, n > 1 and "s" or "")
end













local PORTEE_ACHAT, PORTEE_GESTION = 200, 110


local function portee(ent, ply)
	if ent:IsVehicle() then return end
	if ent:isKeysOwned() then
		if ent:isKeysOwnedBy(ply) then return PORTEE_GESTION, "gérer" end
		if ent:isKeysAllowedToOwn(ply) then return PORTEE_ACHAT, "prendre les clés" end
		return
	end
	if ent:getKeysNonOwnable() or ent:getKeysDoorGroup() then return end
	local equipes = ent:getKeysDoorTeams()
	if equipes and next(equipes) then return end
	return PORTEE_ACHAT, "acheter"
end


local function tropLoin(ent, ply)
	local u, verbe = portee(ent, ply)
	if not u or ply:GetPos():DistToSqr(ent:GetPos()) < u * u then return end


	local p = PR and PR.DeLaPorte(ent)
	if p and #p.portes > 1 and ent:GetPos():DistToSqr(ent:WorldSpaceCenter()) >= PORTEE_ACHAT * PORTEE_ACHAT then
		return "Passe par une autre porte de la propriété pour " .. verbe .. "."
	end
	return "Approche-toi de la porte pour " .. verbe .. "."
end






local function toucheMenu()
	local t = input.LookupBinding("gm_showteam", true)
	return (isstring(t) and t ~= "") and string.upper(t) or nil
end


local function etat(ent, ply)
	local p = PR and PR.DeLaPorte(ent)



	if ent:GetClass() == "prop_vehicle_prisoner_pod" then return end


	if hook.Run("KavenCacherPorte", ent) == true then return end

	if ent:IsVehicle() then


		local VO = KAVEN.Statue and KAVEN.Statue.VoitureOr
		if VO and VO.De and VO.De(ent) then
			local roi = ent:GetNW2String("kvn_voiture_or_nom", "")
			local d = { accent = C.Etincelle, etiquette = "Statue d'or",
				titre = (VO.Voiture and VO.Voiture() and VO.Voiture().nom) or "Voiture d'or", lignes = {} }
			if roi ~= "" then d.lignes[1] = "Au roi de la semaine : " .. roi end
			local volant = ent:GetDriver()
			if IsValid(volant) and volant:IsPlayer() then d.lignes[#d.lignes + 1] = "Au volant : " .. volant:Nick() end
			return d
		end
		local proprio = ent:getDoorOwner()



		if not IsValid(proprio) then
			for uid in pairs(ent:getKeysCoOwners() or {}) do
				local p = Player(uid)
				if IsValid(p) then proprio = p break end
			end
		end
		local d = { accent = C.Turquoise, etiquette = "Véhicule",
			titre = IsValid(proprio) and proprio:Nick() or "Sans propriétaire", lignes = {} }
		local conducteur = ent:GetDriver()
		if IsValid(conducteur) and conducteur:IsPlayer() then d.lignes[1] = "Au volant : " .. conducteur:Nick() end
		return d
	end

	if ent:isKeysOwned() then
		local proprio = ent:getDoorOwner()
		local titre = p and p.nom or (ent:getKeysTitle() or "Porte")
		local avec = noms(ent:getKeysCoOwners())
		if ent:isKeysOwnedBy(ply) then
			local d = { accent = C.Etincelle, etiquette = "Chez toi", titre = titre, lignes = {},
				action = "Gérer" }
			if p then d.lignes[1] = decrire(p) end
			if #avec > 0 then d.lignes[#d.lignes + 1] = "Avec " .. table.concat(avec, ", ") end
			return d
		end
		if ent:isKeysAllowedToOwn(ply) then
			return { accent = C.Turquoise, etiquette = "Invitation", titre = titre,
				lignes = { (IsValid(proprio) and proprio:Nick() or "Le propriétaire") .. " te donne les clés" },
				action = "Prendre les clés" }
		end
		local d = { accent = C.CraieFaible, etiquette = "Occupé", titre = titre,
			lignes = { "Chez " .. (IsValid(proprio) and proprio:Nick() or "quelqu'un") } }
		if #avec > 0 then d.lignes[2] = "Avec " .. table.concat(avec, ", ") end
		return d
	end

	local groupe = ent:getKeysDoorGroup()
	local equipes = ent:getKeysDoorTeams()
	if groupe or (equipes and next(equipes)) then

		local t = {}
		if groupe then
			for _, e in ipairs(RPExtraTeamDoors and RPExtraTeamDoors[groupe] or {}) do t[#t + 1] = team.GetName(e) end
		else
			for k, v in pairs(equipes) do
				if v and RPExtraTeams[k] then t[#t + 1] = RPExtraTeams[k].name end
			end
		end
		local qui = #t > 3 and (table.concat(t, ", ", 1, 3) .. "…") or table.concat(t, ", ")
		return { accent = BLEU, etiquette = "Réservé", titre = ent:getKeysTitle() or groupe or qui,
			lignes = { qui ~= "" and ("Clés : " .. qui) or nil } }
	end


	if ent:GetNW2Bool("kvn_ent_cles", false) then
		return { accent = BLEU, etiquette = "Entreprise", titre = ent:getKeysTitle() or "Local d'entreprise", lignes = { "Clés du patron" } }
	end

	if ent:getKeysNonOwnable() then
		local titre = ent:getKeysTitle()
		if not titre then return end
		if titre == "Accès libre" then
			return { accent = C.TurquoiseClair, etiquette = "Parties communes", titre = "Accès libre" }
		end
		return { accent = C.TurquoiseClair, etiquette = "Bâtiment public", titre = titre, lignes = { "Entrée libre" } }
	end

	if p then
		local prix = PR.Prix(p, ply)
		local d = { accent = C.Turquoise, etiquette = "À vendre", titre = p.nom, lignes = { decrire(p) },
			prix = I.Montant(prix) .. " $", action = "Acheter" }
		if prix < p.prix then d.lignes[2] = "Prix agent immobilier : -50 %" end
		return d
	end
	return { accent = C.Turquoise, etiquette = "À vendre", titre = ent:getKeysTitle() or "Porte", action = "Acheter" }
end






local memo = { ent = nil, jusqua = 0, d = nil }

hook.Add("HUDDrawDoorData", "kaven_portes", function(ent)
	local ply = LocalPlayer()
	if not IsValid(ply) or not IsValid(ent) then return end
	local now = RealTime()
	if memo.ent ~= ent or now > memo.jusqua then
		local d = etat(ent, ply)

		local loin = d and d.action and tropLoin(ent, ply)
		if loin then
			d.action = nil
			d.lignes = d.lignes or {}
			d.lignes[#d.lignes + 1] = loin
		end

		if d and d.action then
			d.touche = toucheMenu()
			if not d.touche then
				local _, verbe = portee(ent, ply)
				d.action = nil
				d.lignes = d.lignes or {}
				d.lignes[#d.lignes + 1] = verbe == "gérer" and "Pour gérer : tape bind f2 gm_showteam dans la console"
					or "Tape !acheter en visant la porte"
			end
		end
		memo.ent, memo.jusqua, memo.d = ent, now + 0.25, d
	end
	if memo.d then carte(memo.d) end
	return true
end)




hook.Add("PlayerBindPress", "kaven_portes_portee", function(ply, bind, presse)
	if not presse or not isstring(bind) or not string.find(string.lower(bind), "gm_showteam", 1, true) then return end
	if not IsValid(ply) or ply:InVehicle() then return end
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if not (IsValid(ent) and ent.isKeysOwnable and ent:isKeysOwnable()) then return end

	if tr.HitPos:DistToSqr(tr.StartPos) >= 40000 then return end
	local loin = tropLoin(ent, ply)
	if not loin then return end
	I.Notifier(loin, "info")
	return true
end)








hook.Add("onKeysMenuOpened", "kaven_portes_habillage", function(_, cadre)
	if not IsValid(cadre) or cadre.KavenHabille then return end
	cadre.KavenHabille = true
	local poser = cadre.SetSkin
	cadre.SetSkin = function(panneau) return poser(panneau, "Default") end
	poser(cadre, "Default")
end)

