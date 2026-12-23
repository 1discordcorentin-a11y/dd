-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_hud.lua















local C = KvnPompiers.Config
local D = KvnPompiers.Dessin

local function H() return KvnPolice and KvnPolice.Hud end

KvnPompiers.Hud = KvnPompiers.Hud or {}
local P = KvnPompiers.Hud



local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
local CRAIE = hex("F4F7F3")
local CRAIE46, CRAIE66 = hex("F4F7F3", 117), hex("F4F7F3", 168)
local ROUGE, VIF, CLAIR, PALE = hex("EF4136"), hex("FF5A3F"), hex("FF9A8B"), hex("FFB7A6")
local EAU, EAU_PALE = hex("3FB4C9"), hex("B9ECF2")
local PISTE = hex("05141B")
local ETIQUETTE = Color(7, 17, 27, 224)
local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local STYLE_PILULE = { r = 26, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local MG = { 16, 4, 16, 30 }

local function base(h, yHaut, lh, style, css) return yHaut + h.LigneDeBase(style, css, lh) end





local function decalage()
	local NV = KAVEN and KAVEN.Niveaux
	if NV and isfunction(NV.EnAttente) then
		local ok, n = pcall(NV.EnAttente, LocalPlayer())
		if ok and (tonumber(n) or 0) > 0 then return 44 end
	end
	return 0
end
P.Decalage = decalage



local dS = { version = 0 }

local function majService(h)
	local m = KvnPompiers.Moi
	if not m then return nil end
	local g = math.Clamp(math.floor(tonumber(m.grade) or 1), 1, #C.Grades)
	local secondes = tonumber(m.secondes) or 0

	if m.service and m.recu then secondes = secondes + math.min(90, RealTime() - m.recu) end
	local prochain = tonumber(m.prochain)
	local seau = math.floor(secondes / 20)
	if dS.g == g and dS.seau == seau and dS.prochain == prochain and dS.m == m then return dS end
	dS.g, dS.seau, dS.prochain, dS.m = g, seau, prochain, m
	local def = C.Grades[g]
	local titre, sous, frac
	if not prochain then
		titre, sous, frac = KvnPompiers.Majuscules(def.nom), "Le plus haut grade de la caserne", 1
		dS.sommet = true
	else
		dS.sommet = false
		local suivant = C.Grades[g + 1]
		local reste = math.max(0, prochain - secondes)
		frac = math.Clamp((secondes - def.seuil) / math.max(1, prochain - def.seuil), 0, 1)
		sous = suivant.nom .. " dans " .. KvnPompiers.Temps(reste)
		if h.Largeur(sous, "fort", 13.5) > 226 then sous = suivant.court .. " dans " .. KvnPompiers.Temps(reste) end
		titre = KvnPompiers.Majuscules(def.nom)
	end
	local taille = 16
	while taille > 12 and h.LargeurEspacee(titre, "titre", taille, 0.06) > 226 do taille = taille - 1 end
	dS.titre, dS.sous, dS.frac, dS.taille = titre, sous, frac, taille
	dS.version = dS.version + 1
	return dS
end

local function dessinerService(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, 307 * u, 76 * u, u, STYLE)
	local m = D.Mat["galon_" .. d.g]
	if m then
		surface.SetMaterial(m)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ox + 11 * u, oy + 12 * u, 48 * u, 48 * u)
	end
	local x = ox + 66 * u
	h.TexteEspace(d.titre, "titre", d.taille, x, oy + base(h, 9, 18, "titre", d.taille) * u, CRAIE, 0.06, u)
	h.Texte(d.sous, "fort", 13.5, x, oy + base(h, 31, 15, "fort", 13.5) * u, CLAIR, 0, u)
	h.Boite(x, oy + 49 * u, 226 * u, 8 * u, 4 * u, PISTE)
	if d.frac > 0 then
		local w = math.max(8, 226 * d.frac)
		if d.sommet then
			h.BoiteDegrade(x, oy + 49 * u, w * u, 8 * u, 4 * u, hex("FFE9B3"), hex("FFD166"))
		else
			h.BoiteDegrade(x, oy + 49 * u, w * u, 8 * u, 4 * u, PALE, ROUGE)
		end

		if w > 10 then h.Boite(x + 3 * u, oy + 50 * u, (w - 6) * u, 2 * u, 1 * u, Color(255, 255, 255, 110)) end
	end
end




local alertes = {}
local DUREE = C.Alerte.duree

local function ajouterAlerte(t)
	for i = #alertes, 1, -1 do
		if alertes[i].id == t.id then table.remove(alertes, i) end
	end
	table.insert(alertes, 1, { id = t.id, genre = t.genre, type = t.type, nom = t.nom, pos = t.pos, ne = RealTime(), version = 0 })
	while #alertes > 2 do table.remove(alertes) end
	if KvnPompiers.Son then KvnPompiers.Son("alerte") end
end
hook.Add("KvnPompiers_Alerte", "KvnPompiers_Hud", function(t) ajouterAlerte(t) end)
hook.Add("KvnPompiers_Fin", "KvnPompiers_Hud", function(t)
	for _, a in ipairs(alertes) do
		if a.id == t.id and not a.sortie then a.sortie = RealTime() end
	end
	if KvnPompiers.Son and (t.issue == "eteint" or t.issue == "perdu") then KvnPompiers.Son(t.issue) end
end)

local function dessinerAlerte(ox, oy, u, a)
	local h = H()
	h.FondCarte(ox, oy, 360 * u, 100 * u, u, STYLE)

	h.Cercle(ox + 36 * u, oy + 38 * u, 31 * u, Color(255, 90, 60, 60))
	local disque = D.Mat.disque_rouge
	if disque then
		h.Cercle(ox + 36 * u, oy + 38 * u, 25 * u, h.C.contour)
		surface.SetMaterial(disque)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ox + 14 * u, oy + 16 * u, 44 * u, 44 * u)
	end
	local ic = D.Mat[a.genre == "voiture" and "ic_voiture" or "ic_flamme"]
	if ic then
		surface.SetMaterial(ic)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ox + 23 * u, oy + 26 * u, 26 * u, 26 * u)
	end
	local x = ox + 70 * u
	local eti = a.genre == "voiture" and "VÉHICULE EN FEU" or "INCENDIE"
	local we = h.LargeurEspacee(eti, "titre", 12.5, 0.06)
	h.TexteEspace(eti, "titre", 12.5, x, oy + base(h, 14, 15, "titre", 12.5) * u, VIF, 0.06, u)
	h.Texte(a.quand or "à l'instant", "moyen", 12, x + (we + 8) * u, oy + base(h, 15, 14, "moyen", 12) * u, CRAIE46, 0, u)
	h.Texte(a.dist or "", "titre", 19, ox + 346 * u, oy + base(h, 11, 22, "titre", 19) * u, CLAIR, 2, u)
	h.Texte(h.Tronquer(a.nom or "", "gras", 17, 270), "gras", 17, x, oy + base(h, 33, 21, "gras", 17) * u, CRAIE, 0, u)
	h.Texte(a.type or "", "moyen", 13, x, oy + base(h, 56, 16, "moyen", 13) * u, CRAIE66, 0, u)

	h.Boite(ox + 14 * u, oy + 86 * u, 332 * u, 3 * u, 1.5 * u, Color(5, 20, 27, 200))
	if a.reste > 0 then h.BoiteDegrade(ox + 14 * u, oy + 86 * u, math.max(3, 332 * a.reste) * u, 3 * u, 1.5 * u, hex("FF7A5A"), ROUGE) end
end



local function dessinerRadio(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, d.w * u, 52 * u, u, STYLE_PILULE)
	local ic = D.Mat.ic_radio
	if ic then
		surface.SetMaterial(ic)
		surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255)
		surface.DrawTexturedRect(ox + 15 * u, oy + 12 * u, 28 * u, 28 * u)
	end
	h.TexteEspace("RADIO", "titre", 12.5, ox + 51 * u, oy + base(h, 17, 16, "titre", 12.5) * u, VIF, 0.06, u)
	h.Texte(d.nom, "gras", 15.5, ox + 104 * u, oy + base(h, 15, 20, "gras", 15.5) * u, CRAIE, 0, u)
end



local function dessinerCiterne(ox, oy, u, d)
	local h = H()
	h.FondCarte(ox, oy, 300 * u, 54 * u, u, STYLE_PILULE)
	local ic = D.Mat[d.icone]
	if ic then
		surface.SetMaterial(ic)
		surface.SetDrawColor(d.couleur.r, d.couleur.g, d.couleur.b, 255)
		surface.DrawTexturedRect(ox + 14 * u, oy + 12 * u, 28 * u, 28 * u)
	end
	h.TexteEspace(d.eti, "titre", 11.5, ox + 50 * u, oy + base(h, 9, 14, "titre", 11.5) * u, d.couleur, 0.06, u)
	h.Texte(d.val, "titre", 17, ox + 282 * u, oy + base(h, 7, 20, "titre", 17) * u, CRAIE, 2, u)
	h.Boite(ox + 50 * u, oy + 30 * u, 232 * u, 9 * u, 4.5 * u, PISTE)
	if d.frac > 0 then
		h.BoiteDegrade(ox + 50 * u, oy + 30 * u, math.max(9, 232 * d.frac) * u, 9 * u, 4.5 * u, d.pale, d.couleur)
	end
end


local dC = { version = 0 }
local function majCiterne()
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	local w = p:GetActiveWeapon()
	local eti, val, frac, icone, couleur, pale
	if IsValid(w) and w.KvnPompExtincteur then
		local c = w:GetCharge()
		eti, val, frac, icone, couleur, pale = "EXTINCTEUR", math.floor(c * 100 + 0.5) .. " %", c, "ic_extincteur", ROUGE, PALE
	else
		local camion
		if IsValid(w) and w.KvnPompLance then camion = p:GetNW2Entity("kvnp_camion") end
		if not IsValid(camion) and p:InVehicle() then
			local v = p:GetVehicle()
			if IsValid(v) and v.SV_GetDriverSeat then v = v:SV_GetDriverSeat() end
			if IsValid(v) and KvnPompiers.Engin(v) and KvnPompiers.Engin(v).citerne then camion = v end
		end
		if not IsValid(camion) then return nil end
		local eau, max = camion:GetNW2Int("kvnp_eau", 0), math.max(1, camion:GetNW2Int("kvnp_citerne", 3000))
		local borne = camion:GetNW2Vector("kvnp_borne", vector_origin) ~= vector_origin
		eti = borne and "REMPLISSAGE" or "CITERNE"
		val, frac, icone, couleur, pale = KvnPompiers.Litres(eau), eau / max, "ic_goutte", EAU, EAU_PALE
	end
	local cle = eti .. val
	if dC.cle ~= cle then
		dC.cle, dC.eti, dC.val, dC.frac, dC.icone, dC.couleur, dC.pale = cle, eti, val, frac, icone, couleur, pale
		dC.version = dC.version + 1
	end
	return dC
end



local voile = { brule = 0, fumee = 0 }
local function majVoiles(dt)
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then voile.brule, voile.fumee = 0, 0 return end

	local brule, fumee = 0, 0
	local pos = p:GetPos()
	for ent in pairs(KvnPompiers.Feux or {}) do
		local e = KvnPompiers.EtatsFeux and KvnPompiers.EtatsFeux[ent]
		if e and e.foyers and not e.fini then
			for _, f in ipairs(e.foyers) do
				if f.i > 0 then
					local tl = C.Feux.tailles[f.taille] or C.Feux.tailles.moyen
					local d2 = pos:DistToSqr(f.pos)
					local r = tl.rayon * math.max(0.35, f.i)
					if d2 <= r * r * 1.4 then brule = math.max(brule, f.i) end
					if f.i > 0.5 and d2 <= tl.fumee * tl.fumee then fumee = math.max(fumee, f.i) end
				end
			end
		end
	end
	if KvnPompiers.EnService() and KvnPompiers.Moi and KvnPompiers.ADebloque(KvnPompiers.Moi.grade, "ari") then fumee = 0 end
	voile.brule = D.Vers(voile.brule, brule, brule > voile.brule and 6 or 2.5, dt)
	voile.fumee = D.Vers(voile.fumee, fumee, 1.5, dt)
end

local function dessinerVoiles(maintenant)
	local v = D.Mat.vignette
	if not v then return end
	local W, Hh = ScrW(), ScrH()
	surface.SetMaterial(v)
	if voile.fumee > 0.01 then
		surface.SetDrawColor(70, 70, 72, math.Clamp(voile.fumee * 150, 0, 255))
		surface.DrawTexturedRect(0, 0, W, Hh)
	end
	if voile.brule > 0.01 then
		local bat = 0.75 + 0.25 * math.sin(maintenant * 9)
		surface.SetDrawColor(255, 96, 30, math.Clamp(voile.brule * 170 * bat, 0, 255))
		surface.DrawTexturedRect(0, 0, W, Hh)
	end
end



local Y0 = 128
local function couche(maintenant, dt)
	local h = H()
	local k = h.k
	majVoiles(dt)
	if voile.brule > 0.01 or voile.fumee > 0.01 then dessinerVoiles(maintenant) end
	local enService = KvnPompiers.EnService()
	if not enService then P.BasCiterne = nil return end
	local y = (Y0 + decalage()) * k

	local d = majService(h)
	if d then
		local sp = h.Sprite("pomp_service", d.version, d.g, 307, 76, MG, dessinerService, d)
		h.Poser(sp, 40 * k, y, 1)
		y = y + (76 + 18) * k
	end

	local moi = LocalPlayer():GetPos()
	for i = #alertes, 1, -1 do
		local a = alertes[i]
		local age = maintenant - a.ne
		if not a.sortie and age > DUREE then a.sortie = maintenant end
		if a.sortie and maintenant - a.sortie > 0.2 then table.remove(alertes, i) end
	end
	for i, a in ipairs(alertes) do
		local age = maintenant - a.ne

		if (a.maj or 0) < maintenant then
			a.maj = maintenant + 0.25
			local dist = a.pos and KvnPompiers.Distance(moi:Distance(a.pos)) or ""
			local quand = age < 10 and "à l'instant" or ("il y a " .. KvnPompiers.Temps(age))
			local reste = math.Clamp(1 - age / DUREE, 0, 1)
			local cle = dist .. quand .. math.floor(reste * 40)
			if cle ~= a.cle then a.cle, a.dist, a.quand, a.reste, a.version = cle, dist, quand, reste, a.version + 1 end
		end
		local entree = D.Sortie(age / 0.28)
		local alpha = entree
		if a.sortie then alpha = alpha * (1 - math.Clamp((maintenant - a.sortie) / 0.2, 0, 1)) end
		local sp = h.Sprite("pomp_alerte_" .. i, a, a.version, 360, 100, MG, dessinerAlerte, a)
		h.Poser(sp, (40 - 24 * (1 - entree)) * k, y, alpha)
		y = y + (100 + 14) * k * math.max(alpha, 0.001)
	end

	local parle, depuis = nil, -1
	for _, r in pairs(KvnPompiers.Radio or {}) do
		if r.depuis > depuis then parle, depuis = r, r.depuis end
	end
	if parle then
		local nom = h.Tronquer(parle.nom or "", "gras", 15.5, 230)
		local w = math.max(220, 104 + h.Largeur(nom, "gras", 15.5) + 24)
		local dR = P.dR or {}
		P.dR = dR
		if dR.nom ~= nom then dR.nom, dR.w, dR.version = nom, w, (dR.version or 0) + 1 end
		local sp = h.Sprite("pomp_radio", dR.version, 0, w, 52, MG, dessinerRadio, dR)
		h.Poser(sp, 40 * k, y, 1)
	end


	local c = majCiterne()
	P.BasCiterne = nil
	if c then
		local sp = h.Sprite("pomp_citerne", c.version, 0, 300, 54, MG, dessinerCiterne, c)
		h.Poser(sp, h.W / 2 - 150 * k, 944 * k, 1)
		P.BasCiterne = 944
	end

	local texte = KvnPompiers.ActionE and KvnPompiers.ActionE()
	if texte and h.IndiceContexte then h.IndiceContexte("[E] " .. texte) end
end

local function poser()
	local h = H()
	if not (h and h.Couche and h.Sprite) then return false end
	h.Couche("pompiers", 12, couche)
	return true
end
if not poser() then
	hook.Add("InitPostEntity", "KvnPompiers_Hud", function()
		if not poser() then MsgC(Color(232, 72, 60), "[Kaven Pompiers] ", color_white, "HUD : la boîte à outils de kvn_police est absente\n") end
	end)
end


hook.Add("KvnPompiers_Indice", "KvnPompiers_Hud", function(texte)
	local h = H()
	if h and h.Indice then h.Indice(texte, 2.6) end
end)

