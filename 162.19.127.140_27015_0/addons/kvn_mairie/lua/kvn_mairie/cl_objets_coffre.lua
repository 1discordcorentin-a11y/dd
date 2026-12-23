-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_coffre.lua










local O = KvnMairie.Objets
local C = O.C
local V = KvnMairie.Modeles.Visuels

local CO = {}
O.Coffre = CO


local X_AV = 14
local PIVOT = Vector(14.15, -13.35, 0)
local PORTE = { ep = 4.5, y0 = 0, y1 = 26.7, z0 = 7.15, z1 = 51.35 }
local VOLANT = Vector(0, 13.35, 22.5)
local ECRAN = { y0 = 4.35, y1 = 22.35, z1 = 45.525, x = 0.37 }
ECRAN.l = ECRAN.y1 - ECRAN.y0
ECRAN.h = ECRAN.l * 9 / 16
ECRAN.z0 = ECRAN.z1 - ECRAN.h
local LED = Vector(8.7, 0, 51.3)
local NIVEAUX = { 21.9, 7, 36.9 }
local RANGS = { 6.9, 2.3, -2.3, -6.9 }
local COLONNES = { -6.3, 6.3 }
local ECHELLE_LIASSE = 0.52
local MAX_LIASSES = #NIVEAUX * 2 * #RANGS * #COLONNES



local mg
local function construire()
	local g = {}
	local t
	local function debut() t = {} end
	local function fin() return O.Maillage(t) end


	debut()
	O.Boite(t, Vector(-14, -17, 2.5), Vector(X_AV, 17, 56), 1.0, 24, { ["x+"] = true })
	local function qx(y0, y1, z0, z1, x)
		O.Quad(t, Vector(x, y0, z0), Vector(x, y1, z0), Vector(x, y1, z1), Vector(x, y0, z1), Vector(1, 0, 0))
	end
	qx(-16, -13.5, 3.5, 55, X_AV) qx(13.5, 16, 3.5, 55, X_AV)
	qx(-13.5, 13.5, 3.5, 7, X_AV) qx(-13.5, 13.5, 51.5, 55, X_AV)

	local xE = 9.6
	O.Quad(t, Vector(xE, -13.5, 7), Vector(X_AV, -13.5, 7), Vector(X_AV, -13.5, 51.5), Vector(xE, -13.5, 51.5), Vector(0, 1, 0))
	O.Quad(t, Vector(xE, 13.5, 7), Vector(X_AV, 13.5, 7), Vector(X_AV, 13.5, 51.5), Vector(xE, 13.5, 51.5), Vector(0, -1, 0))
	O.Quad(t, Vector(xE, -13.5, 7), Vector(X_AV, -13.5, 7), Vector(X_AV, 13.5, 7), Vector(xE, 13.5, 7), Vector(0, 0, 1))
	O.Quad(t, Vector(xE, -13.5, 51.5), Vector(X_AV, -13.5, 51.5), Vector(X_AV, 13.5, 51.5), Vector(xE, 13.5, 51.5), Vector(0, 0, -1))
	g.caisson = fin()


	debut()
	local e, x0, x1 = 0.45, X_AV - 0.05, X_AV + 0.22
	O.Boite(t, Vector(x0, -13.5 - e, 7 - e), Vector(x1, -13.5, 51.5 + e), 0.08, 4)
	O.Boite(t, Vector(x0, 13.5, 7 - e), Vector(x1, 13.5 + e, 51.5 + e), 0.08, 4)
	O.Boite(t, Vector(x0, -13.5, 7 - e), Vector(x1, 13.5, 7), 0.08, 4)
	O.Boite(t, Vector(x0, -13.5, 51.5), Vector(x1, 13.5, 51.5 + e), 0.08, 4)
	g.filetChrome = fin()


	debut()
	O.Boite(t, Vector(-12.5, -15.5, 0), Vector(12.5, 15.5, 2.6), 0.3, 24)
	g.socle = fin()


	debut()
	for _, z in ipairs({ { 11, 19 }, { 39.5, 47.5 } }) do
		O.Cylindre(t, Vector(PIVOT.x + 0.55, PIVOT.y - 0.45, z[1]), Vector(0, 0, z[2] - z[1]), 0.95, 20, true, true)
	end
	g.charnieres = fin()


	debut()
	local xF = -10.5
	O.Quad(t, Vector(xF, -13.5, 7), Vector(xE, -13.5, 7), Vector(xE, -13.5, 51.5), Vector(xF, -13.5, 51.5), Vector(0, 1, 0))
	O.Quad(t, Vector(xF, 13.5, 7), Vector(xE, 13.5, 7), Vector(xE, 13.5, 51.5), Vector(xF, 13.5, 51.5), Vector(0, -1, 0))
	O.Quad(t, Vector(xF, -13.5, 7), Vector(xE, -13.5, 7), Vector(xE, 13.5, 7), Vector(xF, 13.5, 7), Vector(0, 0, 1))
	O.Quad(t, Vector(xF, -13.5, 51.5), Vector(xE, -13.5, 51.5), Vector(xE, 13.5, 51.5), Vector(xF, 13.5, 51.5), Vector(0, 0, -1))
	O.Quad(t, Vector(xF, -13.5, 7), Vector(xF, 13.5, 7), Vector(xF, 13.5, 51.5), Vector(xF, -13.5, 51.5), Vector(1, 0, 0))
	g.feutre = fin()


	debut()
	O.Boite(t, Vector(-10.5, -13.5, 21.2), Vector(9.2, 13.5, 21.9), 0.15, 12)
	O.Boite(t, Vector(-10.5, -13.5, 36.2), Vector(9.2, 13.5, 36.9), 0.15, 12)
	g.etageres = fin()


	debut()
	O.Quad(t, Vector(8.1, -12.8, 51.45), Vector(9.3, -12.8, 51.45), Vector(9.3, 12.8, 51.45), Vector(8.1, 12.8, 51.45), Vector(0, 0, -1))
	g.led = fin()
	debut()
	for _, z in ipairs({ 21.3, 36.3 }) do
		O.Quad(t, Vector(9.22, -13, z), Vector(9.22, 13, z), Vector(9.22, 13, z + 0.28), Vector(9.22, -13, z + 0.28), Vector(1, 0, 0))
	end
	g.filets = fin()


	debut()
	O.Boite(t, Vector(-PORTE.ep, PORTE.y0, PORTE.z0), Vector(0, PORTE.y1, PORTE.z1), 0.5, 10, { ["x+"] = true })
	g.porteChant = fin()
	debut()
	local c = 0.5
	local y0, y1, z0, z1 = PORTE.y0 + c, PORTE.y1 - c, PORTE.z0 + c, PORTE.z1 - c
	O.Quad(t, Vector(0, y0, z0), Vector(0, y1, z0), Vector(0, y1, z1), Vector(0, y0, z1), Vector(1, 0, 0),
		{ { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }, Vector(0, 1, 0))
	g.porteFace = fin()

	debut()
	O.Boite(t, Vector(-0.05, ECRAN.y0 - 0.3, ECRAN.z0 - 0.3), Vector(0.26, ECRAN.y1 + 0.3, ECRAN.z1 + 0.3), 0.1, 4)
	g.ecranCadre = fin()
	debut()
	O.Quad(t, Vector(0.3, ECRAN.y0, ECRAN.z0), Vector(0.3, ECRAN.y1, ECRAN.z0), Vector(0.3, ECRAN.y1, ECRAN.z1), Vector(0.3, ECRAN.y0, ECRAN.z1), Vector(1, 0, 0),
		{ { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }, Vector(0, 1, 0))
	g.ecranVerre = fin()

	debut()
	O.Cylindre(t, VOLANT, Vector(0.45, 0, 0), 4.3, 40, false, true)
	g.rosace = fin()
	debut()
	O.Tore(t, VOLANT + Vector(0.45, 0, 0), Vector(1, 0, 0), 4.1, 0.32, 48, 10)
	g.anneau = fin()

	debut()
	for _, z in ipairs({ 14, 29.25, 44.5 }) do
		O.Cylindre(t, Vector(-2.25, PORTE.y1 - 1.8, z), Vector(0, 2.3, 0), 0.85, 18, false, true)
	end
	g.penes = fin()


	debut()
	O.Cylindre(t, Vector(0.45, 0, 0), Vector(2.2, 0, 0), 1.55, 28, false, false)
	for k = 0, 2 do
		local a = math.rad(90 + k * 120)
		local d = Vector(0, math.cos(a), math.sin(a))
		O.Cylindre(t, Vector(1.9, 0, 0) + d * 1.2, d * 5.2, 0.42, 14, false, false)
		O.Sphere(t, Vector(1.9, 0, 0) + d * 6.7, 0.95, 14)
	end
	g.volantChrome = fin()
	debut()
	O.Cylindre(t, Vector(2.6, 0, 0), Vector(0.22, 0, 0), 1.15, 28, false, true)
	g.volantOr = fin()
	return g
end



local mat
local function materiaux()
	if mat then return end
	mat = {}
	local env = "env_cubemap"
	mat.corps = O.Materiau("coffre_corps", "graphite", { ["$envmap"] = env, ["$envmaptint"] = "[.11 .12 .13]" })
	mat.socle = O.Materiau("coffre_socle", "graphite", { ["$color2"] = "[.45 .45 .45]" })
	mat.porte = O.Materiau("coffre_porte", "porte", { ["$envmap"] = env, ["$envmaptint"] = "[.06 .065 .07]" })
	mat.chant = O.Materiau("coffre_chant", "chant", { ["$envmap"] = env, ["$envmaptint"] = "[.12 .12 .12]" })
	mat.chrome = O.Materiau("coffre_chrome", "chrome", { ["$envmap"] = env, ["$envmaptint"] = "[.55 .56 .58]" })
	mat.or_ = O.Materiau("coffre_or", "or", { ["$envmap"] = env, ["$envmaptint"] = "[.45 .36 .18]" })
	mat.feutre = O.Materiau("coffre_feutre", "feutre", {})
	mat.etagere = O.Materiau("coffre_etagere", "graphite", { ["$color2"] = "[.8 .85 .9]", ["$envmap"] = env, ["$envmaptint"] = "[.12 .12 .12]" })
	mat.verre = O.Materiau("coffre_verre", "graphite", { ["$color2"] = "[.12 .13 .14]", ["$envmap"] = env, ["$envmaptint"] = "[.35 .36 .38]" })
	mat.led = O.Materiau("coffre_led", nil, { ["$color"] = "[1 .92 .78]" }, "UnlitGeneric")
	mat.filet = O.Materiau("coffre_filet", nil, { ["$color"] = "[.13 .79 .75]" }, "UnlitGeneric")
	mat.reflet = O.Materiau("coffre_reflet", "reflet", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
	mat.lueur = O.Materiau("coffre_lueur", "lueur", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
end

local function dessiner(m, materiau)
	if not m then return end
	render.SetMaterial(materiau)
	m:Draw()
end



local function lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

local function animer(ent)
	local etat = ent:GetEtat()
	local cible = (etat == 1 or etat == 3) and 1 or 0
	if ent.kvnP == nil then ent.kvnP = cible ent.kvnCible = cible end
	if cible ~= ent.kvnCible then
		ent.kvnCible = cible
		ent.kvnSons = {}
		if cible == 1 then ent:EmitSound("doors/latchunlocked1.wav", 70, 90) else ent:EmitSound("doors/door_metal_large_close2.wav", 68, 95, 0.7) end
	end
	local p = ent.kvnP
	local dt = FrameTime()
	if cible > p then p = math.min(1, p + dt / 2.6) elseif cible < p then p = math.max(0, p - dt / 2.1) end
	ent.kvnP = p
	local s = ent.kvnSons or {}
	ent.kvnSons = s
	if cible == 1 and p > 0.3 and not s.ouvre then s.ouvre = true ent:EmitSound("doors/heavy_metal_move1.wav", 70, 105, 0.8) end
	if cible == 0 and p < 0.32 and not s.ferme then s.ferme = true ent:EmitSound("doors/heavy_metal_stop1.wav", 72, 100, 0.9) end
	if cible == 0 and p <= 0 and not s.pene then s.pene = true ent:EmitSound("doors/door_latch1.wav", 68, 85) end
	local v = lisse(p / 0.3)
	local po = (p - 0.3) / 0.7
	po = math.Clamp(po, 0, 1)
	po = po < 0.5 and 4 * po ^ 3 or 1 - (-2 * po + 2) ^ 3 / 2
	return v * 300, (1 - v) * 1.8, -108 * po, p
end



local function nombreLiasses(montant)
	if montant <= 0 then return 0 end
	local max = (KvnMairie.Config and KvnMairie.Config.CoffreMax) or 2000000
	return math.Clamp(math.ceil(MAX_LIASSES * math.min(1, montant / max) ^ 0.55), 1, MAX_LIASSES)
end
CO.NombreLiasses = nombreLiasses

local emplacements
local function places()
	if emplacements then return emplacements end
	emplacements = {}
	local k = 0
	for _, z in ipairs(NIVEAUX) do
		for couche = 0, 1 do
			for _, x in ipairs(RANGS) do
				for _, y in ipairs(COLONNES) do
					k = k + 1
					local r = util.SharedRandom("kvn_liasse", -1, 1, k)
					local r2 = util.SharedRandom("kvn_liasse2", -1, 1, k)
					emplacements[#emplacements + 1] = { pos = Vector(x + r * 0.25, y + r2 * 0.35, z + 2.6 + couche * 5.1), yaw = r * 3.5 }
				end
			end
		end
	end
	return emplacements
end

local matLiasse
local function dessinerLiasses(ent, n)
	if n <= 0 then return end
	local e = O.ModeleClient(V.Liasse)
	if not IsValid(e) then return end
	if not matLiasse then
		matLiasse = Matrix()
		matLiasse:Scale(Vector(ECHELLE_LIASSE, ECHELLE_LIASSE, ECHELLE_LIASSE))
	end
	e:EnableMatrix("RenderMultiply", matLiasse)
	if not e.kvnCentre then
		local mn, mx = e:GetModelBounds()
		e.kvnCentre = (mn + mx) / 2 * ECHELLE_LIASSE
	end
	for i = 1, n do
		local pl = places()[i]
		local ang = ent:LocalToWorldAngles(Angle(0, pl.yaw, 0))
		local centre = ent:LocalToWorld(pl.pos)
		e:SetPos(centre - ang:Forward() * e.kvnCentre.x - ang:Right() * -e.kvnCentre.y - ang:Up() * e.kvnCentre.z)
		e:SetAngles(ang)
		e:SetupBones()
		e:DrawModel()
	end
end



local function afficheur(ent, maintenant)
	local W, H = 640, 360
	local montant = ent:GetMontant()
	ent.kvnAff = ent.kvnAff or montant
	local d = montant - ent.kvnAff
	if math.abs(d) < 1 then ent.kvnAff = montant else ent.kvnAff = ent.kvnAff + d * math.min(1, FrameTime() * 2.5) end
	local etat = ent:GetEtat()
	local ouvrableA = ent:GetOuvrableA()
	local pret = etat == 0 and montant > 0 and ouvrableA > 0 and ouvrableA <= maintenant and (KvnMairie.Etat and KvnMairie.Etat.regime or 0) > 0
	local couleur = (etat == 2 or etat == 3) and C.rouge or ((pret or etat == 1) and C.or_ or C.sarcelle)




	local maintien
	if etat == 0 then
		local t = RealTime()
		if not ent.kvnMaintienT or t >= ent.kvnMaintienT then
			ent.kvnMaintienT = t + 0.1
			local qui = false
			for _, p in ipairs(player.GetAll()) do
				if p:GetNW2Float("kvn_maintien", 0) > CurTime() and p:GetPos():DistToSqr(ent:GetPos()) < 250 * 250 then qui = p end
			end
			ent.kvnMaintienQui = qui
		end
		local p = ent.kvnMaintienQui
		local f = IsValid(p) and p:GetNW2Float("kvn_maintien", 0) or 0
		if f > CurTime() then
			local duree = (KvnMairie.Config and KvnMairie.Config.MaintienBraquage) or 3
			maintien = 1 - (f - CurTime()) / duree
		end
	end

	surface.SetDrawColor(C.fond)
	surface.DrawRect(0, 0, W, H)

	for i = 0, 11 do
		surface.SetDrawColor(18, 52, 63, 30 - i * 2.5)
		surface.DrawRect(0, i * 15, W, 15)
	end
	local px, py = 36, 30
	draw.RoundedBox(5, px, py + 5, 10, 10, couleur)
	O.TexteEspace("TRÉSOR DE LA VILLE", O.Police("gras", 16), px + 20, py - 1, C.menthe, 3)
	local regime = KvnMairie.Etat and KvnMairie.Etat.regime or 0
	local nomRegime = regime == 1 and "Démocratie" or regime == 2 and "Dictature" or "Mairie vacante"
	O.Texte(nomRegime, O.Police("fort", 16), W - px, py - 1, Color(244, 247, 243, 140), TEXT_ALIGN_RIGHT)
	O.Texte(O.Euros(ent.kvnAff), O.Police("titre", 78), px - 2, py + 22, C.or_)

	local by = 212
	if maintien then
		O.TexteEspace("OUVERTURE FORCÉE", O.Police("gras", 16), px, by + 28, C.rouge, 2.2)
		O.Barre(px, by + 60, W - px * 2, 8, maintien, C.rouge)
		O.Texte("Garde la touche E enfoncée.", O.Police("moyen", 18), px, by + 80, Color(244, 247, 243, 153))
	elseif etat == 2 then
		local total = (KvnMairie.Config and KvnMairie.Config.DureePercage) or 90
		local reste = math.max(0, ent:GetFinPercage() - CurTime())
		O.TexteEspace("PERÇAGE EN COURS", O.Police("gras", 16), px, by + 30, C.rouge, 2.2)
		O.Texte(string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60)), O.Police("titre", 24), W - px, by + 22, C.craie, TEXT_ALIGN_RIGHT)
		O.Barre(px, by + 60, W - px * 2, 8, 1 - reste / total, C.rouge)
		O.Texte("La police et le maire sont prévenus.", O.Police("moyen", 18), px, by + 80, Color(244, 247, 243, 153))
	elseif etat == 3 then
		draw.RoundedBox(18, px, by + 24, W - px * 2, 78, Color(240, 106, 90, 36))
		O.TexteEspace("COFFRE FORCÉ", O.Police("gras", 20), px + 22, by + 38, C.rouge, 2.5)
		O.Texte("Il se referme dans quelques minutes.", O.Police("moyen", 18), px + 22, by + 66, Color(244, 247, 243, 170))
	elseif pret or etat == 1 then
		draw.RoundedBox(18, px, by + 24, W - px * 2, 78, Color(255, 209, 102, 36))
		draw.RoundedBox(12, px + 20, by + 41, 44, 44, C.or_)
		draw.RoundedBox(9, px + 23, by + 44, 38, 38, C.fond)
		O.Texte("E", O.Police("titre", 22), px + 42, by + 63, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		O.Texte(etat == 1 and "Coffre ouvert par le maire." or "Le coffre est prêt. Le maire peut l'ouvrir.", O.Police("fort", 22), px + 78, by + 63, C.craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		local prochain = ent:GetProchainVersement()
		local decal = KvnMairie.DecalageHorloge or 0
		local f20 = O.Police("moyen", 20)
		local f20f = O.Police("fort", 20)
		O.Texte("Prochain versement", f20, px, by + 14, Color(244, 247, 243, 153))
		O.Texte(prochain > 0 and os.date("%H:%M", prochain - decal) or "sans maire", f20f, W - px, by + 14, C.craie, TEXT_ALIGN_RIGHT)
		O.Texte("Ouvrable dans", f20, px, by + 46, Color(244, 247, 243, 153))
		local reste = ouvrableA - maintenant
		local txt = ouvrableA <= 0 and "-" or (reste > 0 and O.Duree(reste) or (montant > 0 and "maintenant" or "coffre vide"))
		O.Texte(txt, f20f, W - px, by + 46, C.craie, TEXT_ALIGN_RIGHT)
		local delai = (KvnMairie.Config and KvnMairie.Config.DelaiOuverture) or 3600
		O.Barre(px, by + 86, W - px * 2, 8, ouvrableA > 0 and 1 - reste / delai or 0, C.or_)
	end
end



local DIRS_AJOUT = {}
local function ajoutLed(force)
	local w = Vector(1, 0.9, 0.72) * force
	DIRS_AJOUT[1] = w * 0.35 DIRS_AJOUT[2] = w * 0.1 DIRS_AJOUT[3] = w * 0.25 DIRS_AJOUT[4] = w * 0.25
	DIRS_AJOUT[5] = w * 0.8 DIRS_AJOUT[6] = w * 0.05
	return DIRS_AJOUT
end

function CO.Dessiner(ent)
	materiaux()
	mg = mg or construire()
	local volant, pene, angle, p = animer(ent)
	local pos = ent:GetPos()
	local dist = EyePos():DistToSqr(pos)

	local mEnt = ent:GetWorldTransformMatrix()
	local centre = ent:LocalToWorld(Vector(0, 0, 30))


	O.Eclairer(centre, 1.0, 0.035)
	cam.PushModelMatrix(mEnt)
		dessiner(mg.caisson, mat.corps)
		dessiner(mg.socle, mat.socle)
		dessiner(mg.charnieres, mat.chrome)
		dessiner(mg.filetChrome, mat.chrome)
	cam.PopModelMatrix()

	local mPorte = Matrix(mEnt)
	mPorte:Translate(PIVOT)
	mPorte:Rotate(Angle(0, angle, 0))
	ent.kvnMatPorte = mPorte
	cam.PushModelMatrix(mPorte)
		dessiner(mg.porteChant, mat.chant)
		dessiner(mg.porteFace, mat.porte)
		dessiner(mg.rosace, mat.socle)
		dessiner(mg.anneau, mat.or_)
		dessiner(mg.ecranCadre, mat.chrome)
		dessiner(mg.ecranVerre, mat.verre)
	cam.PopModelMatrix()
	local mPenes = Matrix(mPorte)
	mPenes:Translate(Vector(0, pene, 0))
	cam.PushModelMatrix(mPenes) dessiner(mg.penes, mat.chrome) cam.PopModelMatrix()
	local mVolant = Matrix(mPorte)
	mVolant:Translate(VOLANT)
	mVolant:Rotate(Angle(0, 0, volant))
	cam.PushModelMatrix(mVolant)
		dessiner(mg.volantChrome, mat.chrome)
		dessiner(mg.volantOr, mat.or_)
	cam.PopModelMatrix()


	local ouvert = p > 0.3
	ent.kvnOuvert = ouvert
	if ouvert then
		local f = lisse((p - 0.3) / 0.4)
		local ledMonde = ent:LocalToWorld(LED)
		local lampes = { { type = MATERIAL_LIGHT_POINT, color = Vector(1.6, 1.42, 1.1) * f, pos = ledMonde + ent:GetForward() * -1 - ent:GetUp() * 3,
			range = 90, quadraticFalloff = 0, linearFalloff = 1, constantFalloff = 0 } }
		O.Eclairer(ent:LocalToWorld(Vector(0, 0, 29)), 0.2, 0.01, nil, ajoutLed(0.5 * f))
		cam.PushModelMatrix(mEnt)
			dessiner(mg.feutre, mat.feutre)
			dessiner(mg.etageres, mat.etagere)
		cam.PopModelMatrix()
		O.Eclairer(ent:LocalToWorld(Vector(0, 0, 29)), 0.45, 0.03, lampes, ajoutLed(0.9 * f))
		dessinerLiasses(ent, nombreLiasses(ent:GetMontant()))
		cam.PushModelMatrix(mEnt)
			mat.led:SetVector("$color", Vector(1, 0.92, 0.78) * (0.25 + 0.75 * f))
			dessiner(mg.led, mat.led)
			dessiner(mg.filets, mat.filet)
		cam.PopModelMatrix()
	end
	O.FinEclairage()


	if dist < 450 * 450 then
		local n = mPorte:GetForward()
		local coin = mPorte * Vector(ECRAN.x, ECRAN.y0, ECRAN.z1)
		local toCam = EyePos() - coin
		if toCam:Dot(n) > 0 then
			cam.Start3D2D(coin, O.Angle3D2D(n), ECRAN.l / 640)
				afficheur(ent, O.Maintenant())
			cam.End3D2D()
		end
	end


	if ent:GetEtat() == 2 and (ent.kvnEtincelle or 0) < CurTime() and dist < 1500 * 1500 then
		ent.kvnEtincelle = CurTime() + math.Rand(0.08, 0.22)
		local ed = EffectData()
		ed:SetOrigin(mPorte * (VOLANT + Vector(0.8, math.Rand(-1.5, 1.5), math.Rand(-1.5, 1.5))))
		ed:SetNormal(mPorte:GetForward())
		ed:SetMagnitude(1) ed:SetScale(1) ed:SetRadius(2)
		util.Effect("Sparks", ed, true, true)
	end
end


function CO.DessinerTranslucide(ent)
	if not mg or not ent.kvnMatPorte then return end
	materiaux()
	local d = (EyePos() - ent:GetPos()):GetNormalized()
	local decal = d:Dot(ent:GetRight()) * 0.5
	local m2 = Matrix()
	m2:SetTranslation(Vector(decal, 0, 0))
	mat.reflet:SetMatrix("$basetexturetransform", m2)
	mat.reflet:SetFloat("$alpha", 0.55)
	local mV = Matrix(ent.kvnMatPorte)
	mV:Translate(Vector(0.08, 0, 0))
	cam.PushModelMatrix(mV) dessiner(mg.ecranVerre, mat.reflet) cam.PopModelMatrix()
	if ent.kvnOuvert then
		local f = lisse(((ent.kvnP or 0) - 0.3) / 0.4)
		render.SetMaterial(mat.lueur)
		local l = ent:LocalToWorld(LED - Vector(0, 0, 0.4))
		render.DrawSprite(l, 34, 7, Color(255, 225, 170, 120 * f))
		render.DrawSprite(l, 12, 4, Color(255, 240, 210, 200 * f))
	end
end

CO.RenderMin, CO.RenderMax = Vector(-16, -44, -1), Vector(44, 19, 58)

