-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_mallette.lua



















if SERVER then return end

local G = KvnGangs
local D = G.Dessin
local C = G.Config
local CM = C.Mallette

G.Mallette = G.Mallette or {}
local M = G.Mallette

G.EtatMallette = G.EtatMallette or { actif = false }
G.PorteurMallette = G.PorteurMallette or nil



local ZONE = "kvn_gangs_mallette"
local PORTEE_ZONE = 9000
local METRES = 0.01905
local ENTREE, SORTIE = 0.32, 0.22
local GLISSE = 8
local DROITE = 78
local NBSP = G.NBSP
local FINS = { livree = true, saisie = true, perdue = true }
local TXT_TOUCHE, TXT_POSER = "CLIC", "Poser la mallette"

local SOMBRE = Color(8, 12, 20)
local FILET = Color(226, 234, 246)
local TEXTE = Color(244, 247, 243)
local OR = Color(255, 209, 102)
local BLANC_DOUX = Color(232, 238, 246)
local VERT = D.VERT

local TH = { cle = "kvn_gangs_mallette", fond = SOMBRE, fondHaut = SOMBRE, accent = OR, accent2 = OR, lueur = OR,
	texte = TEXTE, verre = FILET, filet = FILET, encre = SOMBRE, boutonHaut = OR, boutonBas = OR, boutonTexte = SOMBRE }

local function teinte(c, defaut)
	local H = G.Hud
	if H and H.Teinte then return H.Teinte(c, defaut) end
	return defaut or OR
end



local function vecteur(t)
	if istable(t) and tonumber(t[1]) then return Vector(t[1], t[2] or 0, t[3] or 0) end
	return nil
end

local function couleur(t)
	if istable(t) and t[1] then return Color(t[1], t[2], t[3]) end
	return nil
end

G.Recevoir[G.OP.MALLETTE] = function(t)
	t.zoneV = t.zone and vecteur(t.zone) or nil
	t.rayon = t.zone and tonumber(t.zone[4]) or nil
	t.receleurV = vecteur(t.receleur)
	if istable(t.porteur) then t.porteur.couleurC = couleur(t.porteur.couleur) end
	if istable(t.gagnant) then t.gagnant.couleurC = couleur(t.gagnant.couleur) end
	t.recuA = RealTime()
	G.EtatMallette = t
	hook.Run("KvnGangsMallette", t)
end

G.Recevoir[G.OP.MALLETTE_PORTEUR] = function(t)
	local e = tonumber(t.e) or 0
	if e <= 0 then
		G.PorteurMallette = nil
	else
		local p = G.PorteurMallette
		if not p or p.e ~= e then
			p = { e = e, pos = Vector(0, 0, 0) }
			G.PorteurMallette = p
		end
		p.pos:SetUnpacked(tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0)
		p.couleur = teinte(couleur(t.c), OR)
		p.t = RealTime()
	end
	hook.Run("KvnGangsMallettePorteur", G.PorteurMallette)
end


local POS_PORTEUR = Vector(0, 0, 0)
function M.Porteur()
	local p = G.PorteurMallette
	if not p then return nil end
	local ent = Entity(p.e)
	if IsValid(ent) and ent:IsPlayer() and not ent:IsDormant() then
		local v = ent:GetPos()
		POS_PORTEUR:SetUnpacked(v.x, v.y, v.z)
		return ent, POS_PORTEUR
	end
	return IsValid(ent) and ent or nil, p.pos
end



local B = { etat = nil, entreeA = 0, sortieA = nil, vSortie = 1, k = 0 }

local function fondu(a, maintenant)
	if a.sortieA then
		local f = math.Clamp((maintenant - a.sortieA) / SORTIE, 0, 1)
		return a.vSortie * (1 - f), 1, f >= 1
	end
	local e = D.Sortie((maintenant - a.entreeA) / ENTREE)
	return e, e, false
end

local function entrer(a, maintenant)
	if a.etat and not a.sortieA then return end
	if a.etat and a.sortieA then
		local v = fondu(a, maintenant)
		local p = 1 - (1 - math.Clamp(v, 0, 1)) ^ 0.25
		a.entreeA = maintenant - p * ENTREE
	else
		a.entreeA = maintenant
	end
	a.sortieA = nil
end

local function sortir(a, maintenant)
	if not a.etat or a.sortieA then return end
	a.vSortie = fondu(a, maintenant)
	a.sortieA = maintenant
end

local function metres(u) return math.floor(u * METRES + 0.5) .. NBSP .. "m" end


local function preparer()
	local e = B.etat
	if not e then return end
	local k = D.k
	B.k = k
	local W = C.Hud.Mallette.l
	local largeur = (W - 62 - 16) * k
	local dispoTitre = largeur - DROITE * k
	B.titreA, B.titreB, B.couleurA, B.ligne, B.cLigne, B.aLigne = nil, nil, TEXTE, nil, TEXTE, D.T2
	B.titreCss = 15.5
	B.icone, B.cTuile, B.minuteur, B.seconde, B.distM = "mallette", OR, nil, nil, nil
	B.lueur = OR
	B.chrono = (e.phase == "tombee" or e.phase == "portee") and tonumber(e.fin) ~= nil
	local porteur = istable(e.porteur) and e.porteur or nil
	local ligne
	if e.phase == "tombee" then


		local lieu = G.Propre(e.lieu, 60)
		lieu = string.upper(string.sub(lieu, 1, 1)) .. string.sub(lieu, 2)
		B.titreCss = D.Ajuster(lieu, "gras", 15.5, dispoTitre, 13.5)
		B.titreA = lieu
		ligne = "Mallette à ramener au receleur du port"
	elseif e.phase == "portee" and porteur then
		local cf = teinte(porteur.couleurC, OR)
		if e.moi then
			B.titreA = "Tu as la mallette"
			B.couleurA = OR
			ligne = nil
			B.distM = true
		elseif e.nous then
			local place = math.max(8, dispoTitre - D.Largeur(" a la mallette", "fort", 13.5))
			B.titreA, B.titreB, B.couleurA = D.Tronquer(G.Propre(porteur.nom, 40), "gras", 15.5, place), " a la mallette", cf
			ligne = "Escorte-le jusqu'au receleur du port"
		elseif e.police then
			B.titreA = "Mallette de billets en ville"
			ligne = "Arrête le porteur et saisis-la"
		else
			local place = math.max(8, dispoTitre - D.Largeur(" a la mallette", "fort", 13.5))
			B.titreA, B.titreB, B.couleurA = D.Tronquer(G.Propre(porteur.famille, 40), "gras", 15.5, place), " a la mallette", cf
			ligne = "Intercepte-le avant le receleur du port"
		end
		B.lueur = cf
	elseif e.phase == "livree" then
		local g = istable(e.gagnant) and e.gagnant or {}
		local cg = teinte(g.couleurC, OR)
		local part, payes = tonumber(e.part) or 0, tonumber(e.payes) or 0
		if e.nous and e.recu and part > 0 then
			B.titreA, B.couleurA = "Mallette livrée", VERT
			ligne = payes > 1 and (G.Argent(e.somme or CM.Somme) .. " à " .. payes .. " : " .. G.Argent(part) .. " chacun")
				or (G.Argent(part) .. " pour toi seul")
			B.cLigne, B.aLigne, B.icone, B.cTuile, B.lueur = VERT, 255, "coche", VERT, VERT
		elseif e.nous then
			B.titreA = "Ta famille a livré la mallette"
			ligne = e.essai and "Essai : rien n'est versé" or "Pas de part : il fallait être au receleur"
			B.icone, B.cTuile = "coche", TEXTE
		else
			local place = math.max(8, largeur - D.Largeur(" a livré la mallette", "fort", 13.5))
			B.titreA, B.titreB, B.couleurA = D.Tronquer(G.Propre(g.nom, 40), "gras", 15.5, place), " a livré la mallette", cg
			ligne = "Pas pour cette fois"
			B.icone, B.cTuile, B.lueur = "croix", TEXTE, cg
		end
	elseif e.phase == "saisie" then
		B.titreA = "La gendarmerie a saisi la mallette"
		if tonumber(e.prime) then
			ligne = "Ta prime : " .. G.Argent(e.prime)
			B.cLigne, B.aLigne, B.icone, B.cTuile, B.lueur = VERT, 255, "coche", VERT, VERT
		else
			ligne = "Plus de mallette cette fois"
			B.icone, B.cTuile = "croix", TEXTE
		end
	elseif e.phase == "perdue" then
		B.titreA = "Mallette perdue"
		ligne = "Personne ne l'a livrée à temps"
		B.icone, B.cTuile = "croix", TEXTE
	end
	B.titreA = B.titreA and D.Tronquer(B.titreA, "gras", B.titreCss, B.chrono and dispoTitre or largeur) or ""
	B.ligne = ligne and D.Tronquer(ligne, "fort", 13, largeur) or nil
end


local function secondes(e)
	local s = math.floor(CurTime())
	if s == B.seconde then return end
	B.seconde = s
	if B.chrono then B.minuteur = G.Minuteur(math.max(0, math.ceil((tonumber(e.fin) or CurTime()) - CurTime()))) end
	if B.distM then
		local moi, rec = LocalPlayer(), e.receleurV
		if IsValid(moi) and rec then
			B.ligne = D.Tronquer("Receleur du port à " .. metres(moi:GetPos():Distance(rec)), "fort", 13,
				(C.Hud.Mallette.l - 62 - 16) * D.k)
		else
			B.ligne = "Amène-la au receleur du port"
		end
	end
end

local OX, OY, K = 0, 0, 1
local function ex(u) return OX + u * K end
local function ey(u) return OY + u * K end
local function px(u) return u * K end

local function placer(x, y, w, h)
	local Z = KAVEN and KAVEN.Zones
	local rang = C.Hud.RangMallette or 13.5
	if Z and isfunction(Z.Sous) then y = Z.Sous(ZONE, x, y, w, h, rang, math.floor(8 * D.k + 0.5)) end
	y = math.min(y, ScrH() - h)
	if Z and isfunction(Z.Poser) then Z.Poser(ZONE, x, y, w, h, rang) end
	return y
end

local function dessinerBarre(maintenant)
	local e = B.etat
	local v, glisse = fondu(B, maintenant)
	if v <= 0.004 then return end
	if B.k ~= D.k then preparer() end
	secondes(e)
	local cfg = C.Hud.Mallette
	local k = D.k
	local W, Hh = cfg.l, cfg.h
	local w, h = math.floor(W * k + 0.5), math.floor(Hh * k + 0.5)
	local x = math.floor((ScrW() - w) / 2)
	local y = placer(x, math.floor(ScrH() - (cfg.bas + Hh) * k + 0.5), w, h)
	OX, OY, K = x, y + (1 - glisse) * GLISSE * k, k
	D.Fondu = v


	D.Ombre(ex(0), ey(0), px(W), px(Hh), 14, 110, 5)
	D.Boite(ex(0), ey(0), px(W), px(Hh), 14, SOMBRE, 206)
	if e.phase ~= "perdue" then
		D.Masque(ex(0), ey(0), px(W), px(Hh), 14)
		D.Lueur(ex(20), ey(Hh / 2), px(280), px(160), B.lueur, 30)
		D.FinMasque()
	end
	D.Filet(ex(0), ey(0), px(W), px(Hh), 14, FILET, 40)


	local d = 38
	local ty = (Hh - d) / 2
	D.Boite(ex(12), ey(ty), px(d), px(d), 10, B.cTuile, 40)
	D.Filet(ex(12), ey(ty), px(d), px(d), 10, B.cTuile, 90)
	local aIc = 255
	if e.phase == "portee" and e.moi then aIc = 190 + 65 * math.abs(math.sin(maintenant * 3)) end
	D.Icone(B.icone, ex(12 + d * 0.24), ey(ty + d * 0.24), px(d * 0.52), B.cTuile, aIc)

	local b1, b2 = Hh / 2 - 4, Hh / 2 + 16
	local wa = D.Texte(B.titreA, "gras", B.titreCss, ex(62), ey(b1), B.couleurA, 0, 255)
	if B.titreB then D.Texte(B.titreB, "fort", 13.5, ex(62) + wa, ey(b1), TEXTE, 0, D.T2) end
	if B.ligne then D.Texte(B.ligne, "fort", 13, ex(62), ey(b2), B.cLigne, 0, B.aLigne) end
	if B.chrono and B.minuteur then
		local xd = ex(W - 16)
		local wm = D.Texte(B.minuteur, "titre", 15, xd, ey(b1), TEXTE, 2, 255)
		D.Icone("horloge", xd - wm - px(20), ey(b1 - 12.5), px(14), TEXTE, D.T3)
	end

	local moi = LocalPlayer()
	if e.phase == "portee" and e.moi and IsValid(moi) and not moi:InVehicle() then
		local wt = D.LargeurTouche(TXT_TOUCHE, 13, 22)
		local wa2 = D.Largeur(TXT_POSER, "fort", 13)
		local tot = wt + px(8) + wa2
		local xt, yt = ex(W / 2) - tot / 2, ey(-32)
		D.Ombre(xt - px(10), yt - px(5), tot + px(20), px(32), 10, 70, 3)
		D.Boite(xt - px(10), yt - px(5), tot + px(20), px(32), 10, SOMBRE, 190)
		D.Touche(TXT_TOUCHE, xt, yt, 13, 22, 255)
		D.Texte(TXT_POSER, "fort", 13, xt + wt + px(8), yt + px(15.5), TEXTE, 0, 230)
	end
	D.Fondu = 1
end

local erreurs = {}
local function erreur(nom, err)
	local t = RealTime()
	if (erreurs[nom] or -100) > t - 10 then return end
	erreurs[nom] = t
	render.SetStencilEnable(false)
	ErrorNoHalt("[Kaven Gangs] mallette (" .. nom .. ") : " .. tostring(err) .. "\n")
end

local majCrochets

local function dessinerHud()
	local maintenant = RealTime()
	if B.sortieA and maintenant - B.sortieA >= SORTIE then
		B.etat, B.sortieA = nil, nil
		timer.Simple(0, function() majCrochets() end)
		return
	end
	if not B.etat then return end
	local H = G.Hud
	if H and H.Visible and not H.Visible(maintenant) then return end
	local avantT, avantF = D.T, D.Fondu
	D.PoserTheme(TH)
	local ok, err = pcall(dessinerBarre, maintenant)
	if not ok then erreur("barre", err) end
	D.Fondu = avantF
	D.PoserTheme(avantT)
end



local anneau = G.Hud and G.Hud.NouvelAnneau and G.Hud.NouvelAnneau() or nil
local POS_E, ANG_E = Vector(0, 0, 0), Angle(0, 0, 0)


local function etiquette(pos, oeil, d, icone, c, txt)
	local yaw = math.deg(math.atan2(oeil.y - pos.y, oeil.x - pos.x))
	ANG_E:SetUnpacked(0, yaw + 90, 90)
	local s = math.Clamp(d * 0.00055, 0.12, 3.4)
	local avantK, avantF, avantT = D.k, D.Fondu, D.T
	D.k, D.Fondu = 1, 1
	D.PoserTheme(TH)
	cam.IgnoreZ(true)
	cam.Start3D2D(pos, ANG_E, s)
		local wt = D.Largeur(txt, "gras", 30)
		local w, h = 22 + 26 + 12 + wt + 26, 54
		D.Boite(-w / 2, -h / 2, w, h, 20, SOMBRE, 214)
		D.Filet(-w / 2, -h / 2, w, h, 20, c, 110)
		D.Icone(icone, -w / 2 + 22, -13, 26, c, 255)
		D.Texte(txt, "gras", 30, -w / 2 + 22 + 26 + 12, 11, TEXTE, 0, 255)
	cam.End3D2D()
	cam.IgnoreZ(false)
	D.k, D.Fondu = avantK, avantF
	D.PoserTheme(avantT)
end


local T_ZONE = { prochain = 0, m = -1, txt = "Mallette" }
local T_PORTEUR = { prochain = 0, m = -1, txt = "Mallette" }
local T_REC = { prochain = 0, m = -1, txt = "Receleur" }
local function texteDistance(t, base, d, sans)
	local maintenant = RealTime()
	if maintenant < t.prochain then return t.txt end
	t.prochain = maintenant + 0.5
	local m = math.floor(d * METRES + 0.5)
	if sans and m < sans then m = 0 end
	if m ~= t.m then
		t.m = m
		t.txt = m > 0 and (base .. " · " .. m .. NBSP .. "m") or base
	end
	return t.txt
end

local function dessinerMonde(profondeur, ciel)
	if profondeur or ciel then return end
	local e = G.EtatMallette
	local oeil = EyePos()
	local moi = LocalPlayer()

	if istable(e) and e.actif and e.phase == "tombee" and e.zoneV and anneau then
		local z = e.zoneV
		local d2 = oeil:DistToSqr(z)
		if d2 < PORTEE_ZONE * PORTEE_ZONE then
			anneau:Maj(e.rayon or CM.RayonZone, BLANC_DOUX, 140, 56)
			anneau:Dessiner(z)
			local d = math.sqrt(d2)
			if d > (e.rayon or CM.RayonZone) then
				POS_E:SetUnpacked(z.x, z.y, z.z + 210)
				etiquette(POS_E, oeil, d, "mallette", OR, texteDistance(T_ZONE, "Mallette", d))
			end
		end
	end

	local ent, pos = M.Porteur()
	if pos and ent ~= moi then
		local c = G.PorteurMallette and G.PorteurMallette.couleur or OR
		POS_E:SetUnpacked(pos.x, pos.y, pos.z + 92)
		local d = oeil:Distance(POS_E)
		etiquette(POS_E, oeil, d, "mallette", c, texteDistance(T_PORTEUR, "Mallette", d, 15))
	end

	if istable(e) and e.actif and e.phase == "portee" and (e.moi or e.nous) and e.receleurV then
		local r = e.receleurV
		POS_E:SetUnpacked(r.x, r.y, r.z + 100)
		local d = oeil:Distance(POS_E)
		if d > 260 then etiquette(POS_E, oeil, d, "repere", OR, texteDistance(T_REC, "Receleur", d)) end
	end
end



local GPS = { cle = nil, nom = nil }

local function gpsLacher()
	if not GPS.nom then return end
	local T = KvnTel
	local dest = T and istable(T.Etat) and T.Etat.dest or nil
	if istable(dest) and dest.nom == GPS.nom and isfunction(T.ArreterDestination) then
		local ok, err = pcall(T.ArreterDestination)
		if not ok then ErrorNoHalt("[Kaven Gangs] GPS du téléphone : " .. tostring(err) .. "\n") end
	end
	GPS.nom, GPS.cle = nil, nil
end



local function gpsPoser(cle, nom, pos)
	if GPS.cle == cle then return end
	gpsLacher()
	local T = KvnTel
	if not (T and isfunction(T.Destination) and pos) then return end
	GPS.cle, GPS.nom = cle, nom
	local ok, err = pcall(T.Destination, nom, pos)
	if not ok then ErrorNoHalt("[Kaven Gangs] GPS du téléphone : " .. tostring(err) .. "\n") end
end

local function gpsSuivre(e)
	if not (istable(e) and e.actif) then return gpsLacher() end
	if e.phase == "tombee" and e.zoneV then
		gpsPoser("z" .. e.id .. "|" .. math.floor(e.zoneV.x) .. "|" .. math.floor(e.zoneV.y), "Mallette", e.zoneV)
	elseif e.phase == "portee" and e.moi and e.receleurV then
		gpsPoser("r" .. e.id, "Receleur du port", e.receleurV)
	else
		gpsLacher()
	end
end



local crochetHud, crochetMonde = false, false

majCrochets = function()
	local hud = B.etat ~= nil
	if hud ~= crochetHud then
		crochetHud = hud
		if hud then
			hook.Add("HUDPaint", "KvnGangs_Mallette", function() dessinerHud() end)
		else
			hook.Remove("HUDPaint", "KvnGangs_Mallette")
		end
	end
	local e = G.EtatMallette
	local monde = G.PorteurMallette ~= nil or (istable(e) and e.actif == true and not FINS[e.phase or ""])
	if monde ~= crochetMonde then
		crochetMonde = monde
		if monde then
			hook.Add("PostDrawTranslucentRenderables", "KvnGangs_Mallette", function(p, c)
				local ok, err = pcall(dessinerMonde, p, c)
				if not ok then erreur("monde", err) end
			end)
		else
			hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Mallette")
			if anneau then anneau:Vider() end
		end
	end
end

local function majEtat(e)
	local maintenant = RealTime()
	if istable(e) and e.actif then
		entrer(B, maintenant)
		B.etat = e
		preparer()
	else
		sortir(B, maintenant)
	end
	gpsSuivre(e)
	majCrochets()
end


hook.Add("KvnGangsMallette", "KvnGangs_Mallette", function(e) majEtat(e) end)
hook.Add("KvnGangsMallettePorteur", "KvnGangs_Mallette", function() majCrochets() end)


hook.Remove("HUDPaint", "KvnGangs_Mallette")
hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Mallette")
if istable(G.EtatMallette) and G.EtatMallette.actif then majEtat(G.EtatMallette) end

