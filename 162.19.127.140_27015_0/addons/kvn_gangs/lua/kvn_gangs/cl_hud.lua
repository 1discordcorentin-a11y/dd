-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_hud.lua




























if SERVER then return end

local G = KvnGangs
local D = G.Dessin
local C = G.Config

G.Hud = G.Hud or {}
local H = G.Hud



local ZONE_GUERRE, ZONE_CASSE = "kvn_gangs_guerre", "kvn_gangs_casse"
local PORTEE = 6000
local METRES = 0.01905
local ENTREE, SORTIE = 0.32, 0.22
local GLISSE = 8
local RESTE_FIN = 30
local NBSP = G.NBSP


local TIRET = "\226\128\147"
local DROITE_GUERRE = 80
local DROITE_CASSE = 78

local TXT_CONTRE = "En guerre contre "
local TXT_TIR = "Tir à vue autorisé"
local TXT_CASSE = "Casse · "
local TXT_TIENT = " tient le casse"
local TXT_VOUS, TXT_TENEZ = "Vous", " tenez le casse"
local TXT_PERSONNE = "Personne ne tient le casse"
local TXT_REMPORTE = " remporte le casse"
local TXT_TERMINE = "Casse terminé"
local TXT_ANNULE = "Casse annulé"


local SOMBRE = Color(8, 12, 20)
local FILET = Color(226, 234, 246)
local TEXTE = Color(244, 247, 243)
local OR = Color(255, 209, 102)
local AMBRE = Color(255, 186, 88)
local BLANC_DOUX = Color(232, 238, 246)
local ROUGE, ROUGE_CLAIR, VERT = D.ROUGE, D.ROUGE_CLAIR, D.VERT


local TH = { cle = "kvn_gangs_hud", fond = SOMBRE, fondHaut = SOMBRE, accent = OR, accent2 = OR, lueur = OR,
	texte = TEXTE, verre = FILET, filet = FILET, encre = SOMBRE, boutonHaut = OR, boutonBas = OR, boutonTexte = SOMBRE }





local teintes = {}
local function lineaire(x) x = x / 255 return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4 end

local function teinte(c, defaut)
	if not (istable(c) and c.r) then return defaut or ROUGE_CLAIR end
	local r, g, b = math.floor(c.r), math.floor(c.g), math.floor(c.b)
	local cle = r * 65536 + g * 256 + b
	local t = teintes[cle]
	if t then return t end
	local lum = 0.2126 * lineaire(r) + 0.7152 * lineaire(g) + 0.0722 * lineaire(b)
	local m = math.Clamp(0.55 - lum * 0.6, 0.1, 0.55)
	t = Color(math.Round(r + (TEXTE.r - r) * m), math.Round(g + (TEXTE.g - g) * m), math.Round(b + (TEXTE.b - b) * m))
	teintes[cle] = t
	return t
end
H.Teinte = teinte






local MAT_ANNEAU = CreateMaterial("kvn_gangs_anneau", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1,
})
local EP_ANNEAU, H_VOILE = 10, 44
local VS = Vector(0, 0, 0)
local MATRICE = Matrix()
local DEUX_PI = math.pi * 2

local function segments(rayon) return math.Clamp(math.floor(rayon / 12), 48, 140) end

local function sommet(x, y, z, c, a)
	VS:SetUnpacked(x, y, z)
	mesh.Position(VS)
	mesh.Color(c.r, c.g, c.b, a)
	mesh.AdvanceVertex()
end


local function remplir(n, rayon, c, aSol, aVoile, ox, oy, oz)
	local r1, r2, z0, z1 = rayon - EP_ANNEAU, rayon, oz + 2, oz + 2 + H_VOILE
	for i = 0, n - 1 do
		local a1, a2 = i / n * DEUX_PI, (i + 1) / n * DEUX_PI
		local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
		sommet(ox + c1 * r1, oy + s1 * r1, z0, c, aSol)
		sommet(ox + c1 * r2, oy + s1 * r2, z0, c, aSol)
		sommet(ox + c2 * r2, oy + s2 * r2, z0, c, aSol)
		sommet(ox + c2 * r1, oy + s2 * r1, z0, c, aSol)
		sommet(ox + c1 * r2, oy + s1 * r2, z0, c, aVoile)
		sommet(ox + c1 * r2, oy + s1 * r2, z1, c, 0)
		sommet(ox + c2 * r2, oy + s2 * r2, z1, c, 0)
		sommet(ox + c2 * r2, oy + s2 * r2, z0, c, aVoile)
	end
end

local Anneau = {}
Anneau.__index = Anneau


function H.NouvelAnneau() return setmetatable({ rayon = -1 }, Anneau) end

function Anneau:Vider()
	if self.obj then self.obj:Destroy() end
	self.obj, self.rayon, self.c = nil, -1, nil
end

function Anneau:Maj(rayon, c, aSol, aVoile)
	rayon = math.max(EP_ANNEAU + 1, math.floor(tonumber(rayon) or 600))
	if self.rayon == rayon and self.c == c and self.aSol == aSol and self.aVoile == aVoile then return end
	self:Vider()
	self.rayon, self.c, self.aSol, self.aVoile = rayon, c, aSol, aVoile
	self.n = segments(rayon)
	if H.MaillageImpossible then return end
	local obj = Mesh()

	if not pcall(mesh.Begin, obj, MATERIAL_QUADS, self.n * 2) then
		obj:Destroy()
		H.MaillageImpossible = true
		return
	end
	local ok, err = pcall(remplir, self.n, rayon, c, aSol, aVoile, 0, 0, 0)
	mesh.End()
	if not ok then
		obj:Destroy()
		ErrorNoHalt("[Kaven Gangs] anneau : " .. tostring(err) .. "\n")
		return
	end
	self.obj = obj
end

function Anneau:Dessiner(pos)
	if not self.c then return end
	render.SetMaterial(MAT_ANNEAU)
	if self.obj then
		MATRICE:SetTranslation(pos)
		cam.PushModelMatrix(MATRICE)
		self.obj:Draw()
		cam.PopModelMatrix()
	elseif H.MaillageImpossible then
		mesh.Begin(MATERIAL_QUADS, self.n * 2)
		local ok = pcall(remplir, self.n, self.rayon, self.c, self.aSol, self.aVoile, pos.x, pos.y, pos.z)
		mesh.End()
		if not ok then self.c = nil end
	end
end

local anneau = H.NouvelAnneau()





local BG = { etat = nil, entreeA = 0, sortieA = nil, vSortie = 1, k = 0 }
local BC = { etat = nil, entreeA = 0, sortieA = nil, vSortie = 1, k = 0, recuA = 0 }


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



local function nombre(v) return tostring(math.max(0, math.floor(tonumber(v) or 0))) end

local function preparerGuerre()
	local e = BG.etat
	if not e then return end
	local k = D.k
	BG.k = k
	BG.teinte = teinte(e.couleurC)
	BG.nous, BG.eux = nombre(e.nous), nombre(e.eux)
	BG.debut, BG.fin = tonumber(e.debut) or CurTime(), tonumber(e.fin) or CurTime()


	local dispo = math.max(8, (C.Hud.Guerre.l - 42 - 16 - DROITE_GUERRE) * k - D.Largeur(TXT_CONTRE, "fort", 14))
	local nom = G.Propre(e.contre, 48)
	BG.nomCss = D.Ajuster(nom, "gras", 15, dispo, 13)
	BG.nom = D.Tronquer(nom, "gras", BG.nomCss, dispo)
	BG.seconde = nil
end

local function preparerCasse()
	local e = BC.etat
	if not e then return end
	local k = D.k
	BC.k = k
	local W = C.Hud.Casse.l
	local tenant = istable(e.tenant) and e.tenant or nil
	local gagnant = istable(e.gagnant) and e.gagnant or nil
	BC.couleur = tenant and teinte(tenant.couleurC, OR) or OR
	BC.titreA, BC.titreB, BC.ligne, BC.titreCss = nil, nil, nil, 15
	BC.seconde, BC.perteSec = nil, nil
	local consigne = G.Propre(e.consigne, 120)
	local largeur = (W - 62 - 16) * k
	if e.phase == "tenue" then
		local dispo = (W - 30 - 16 - DROITE_CASSE) * k
		if not tenant then
			BC.titreA = D.Tronquer(TXT_PERSONNE, "gras", 15, dispo)
		elseif e.nous then
			BC.titreA, BC.titreB = TXT_VOUS, TXT_TENEZ
		else
			local nom = G.Propre(tenant.nom, 48)
			local place = math.max(8, dispo - D.Largeur(TXT_TIENT, "fort", 13.5))
			BC.titreCss = D.Ajuster(nom, "gras", 15, place, 13)
			BC.titreA = D.Tronquer(nom, "gras", BC.titreCss, place)
			BC.titreB = TXT_TIENT
		end
		BC.ligne = D.Tronquer(consigne, "fort", 12.5, (W - 32 - 18 - 40) * k)
	elseif e.phase == "fini" then
		BC.couleur = gagnant and teinte(gagnant.couleurC, OR) or OR
		if gagnant then
			BC.titreA = D.Tronquer(G.Propre(gagnant.nom, 48), "gras", 15.5, math.max(8, largeur - D.Largeur(TXT_REMPORTE, "fort", 13.5)))
			BC.titreB = TXT_REMPORTE
		else
			BC.titreA = TXT_TERMINE
		end



		local part, payes = tonumber(e.part) or 0, tonumber(e.payes) or 0
		local ligne = consigne
		if part > 0 and payes > 1 then ligne = G.Argent(tonumber(e.montant) or C.Casse.Butin) .. " à " .. payes .. " présents : " .. G.Argent(part) .. " chacun"
		elseif part > 0 then ligne = G.Argent(part) .. " pour le seul présent"
		elseif e.butin == "armes" and e.part ~= nil then ligne = C.ButinArmes() .. " sur place" end
		BC.ligne = D.Tronquer(ligne, "fort", 13, largeur)
		BC.gagne = e.nous == true
	elseif e.phase == "annule" then
		BC.titreA = TXT_ANNULE
		BC.ligne = D.Tronquer(consigne ~= TXT_ANNULE and consigne or "Pas de butin cette fois.", "fort", 13, largeur)
	else

		BC.titreA = D.Tronquer(TXT_CASSE .. G.Propre(e.lieu, 48), "gras", 15.5, largeur - DROITE_CASSE * k)
		local sc = C.Scenarios[e.scenario or ""] or {}
		BC.ligne = D.Tronquer(consigne ~= "" and consigne or (sc.action or ""), "fort", 13, largeur)
	end
end


local function secondesGuerre()
	local reste = math.max(0, math.ceil(BG.fin - CurTime()))
	if reste ~= BG.seconde then
		BG.seconde = reste
		BG.minuteur = G.Minuteur(reste)
	end
end

local function secondesCasse(e)
	local reste
	if e.phase == "tenue" then
		reste = math.max(0, math.ceil((tonumber(e.tenir) or 300) - G.ProgressionCasse()))
	else
		reste = math.max(0, math.ceil((tonumber(e.fin) or CurTime()) - CurTime()))
	end
	if reste ~= BC.seconde then
		BC.seconde = reste
		BC.minuteur = G.Minuteur(reste)
	end
	local pf = tonumber(e.perteFin)
	if pf then
		local p = math.max(0, math.ceil(pf - CurTime()))
		if p ~= BC.perteSec then
			BC.perteSec = p
			BC.perteTxt = p .. NBSP .. "s"
		end
	end
end



local cvHud = GetConVar("cl_drawhud")



local menuVu, menuA = false, 0
local function menuOuvert(maintenant)
	if maintenant < menuA then return menuVu end
	menuA = maintenant + 0.25
	menuVu = false
	local M = KAVEN and KAVEN.Menus
	if M and istable(M.Liste) then
		for _, m in ipairs(M.Liste) do
			if m.nom ~= "menuc" and isfunction(m.ouvert) then
				local ok, v = pcall(m.ouvert)
				if ok and v == true then menuVu = true break end
			end
		end
	end
	if not menuVu and G.Tablette and isfunction(G.Tablette.Ouverte) then
		local ok, v = pcall(G.Tablette.Ouverte)
		menuVu = ok and v == true
	end
	if not menuVu and KavenCapital and isfunction(KavenCapital.TabletteOuverte) then
		local ok, v = pcall(KavenCapital.TabletteOuverte)
		menuVu = ok and v == true
	end
	return menuVu
end

local function visible(maintenant)
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if cvHud and not cvHud:GetBool() then return false end
	if gui.IsGameUIVisible() then return false end
	local arme = p:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return false end
	if menuOuvert(maintenant) then return false end
	if hook.Run("HUDShouldDraw", "KvnGangs") == false then return false end
	return true
end
H.Visible = visible




local OX, OY, K = 0, 0, 1
local function ex(u) return OX + u * K end
local function ey(u) return OY + u * K end
local function px(u) return u * K end

local function placer(nom, x, y, w, h)
	local Z = KAVEN and KAVEN.Zones
	if Z and isfunction(Z.Sous) then y = Z.Sous(nom, x, y, w, h, C.Hud.RangZone, math.floor(8 * D.k + 0.5)) end
	y = math.min(y, ScrH() - h)
	if Z and isfunction(Z.Poser) then Z.Poser(nom, x, y, w, h, C.Hud.RangZone) end
	return y
end


local function tuile(x, y, d, c, icone, ci)
	D.Boite(ex(x), ey(y), px(d), px(d), 10, c, 40)
	D.Filet(ex(x), ey(y), px(d), px(d), 10, c, 90)
	D.Icone(icone, ex(x + d * 0.24), ey(y + d * 0.24), px(d * 0.52), ci or c, 255)
end


local function verre(W, Hh, lueur, aLueur)
	D.Ombre(ex(0), ey(0), px(W), px(Hh), 14, 110, 5)
	D.Boite(ex(0), ey(0), px(W), px(Hh), 14, SOMBRE, 206)
	if lueur then
		D.Masque(ex(0), ey(0), px(W), px(Hh), 14)
		D.Lueur(ex(20), ey(Hh / 2), px(280), px(160), lueur, aLueur or 34)
		D.FinMasque()
	end
	D.Filet(ex(0), ey(0), px(W), px(Hh), 14, FILET, 40)
end



local function dessinerGuerre(maintenant)
	local v, glisse = fondu(BG, maintenant)
	if v <= 0.004 then return end
	if BG.k ~= D.k then preparerGuerre() end
	secondesGuerre()
	local cfg = C.Hud.Guerre
	local k = D.k
	local W, Hh = cfg.l, cfg.h
	local w, h = math.floor(W * k + 0.5), math.floor(Hh * k + 0.5)
	local x = math.floor(cfg.x * k + 0.5)
	local y = placer(ZONE_GUERRE, x, math.floor(cfg.y * k + 0.5), w, h)
	OX, OY, K = x - (1 - glisse) * GLISSE * k, y, k
	D.Fondu = v

	verre(W, Hh, BG.teinte, 34)

	local bat = 0.5 + 0.5 * math.sin(maintenant * 2.4)
	local cx, cy = ex(23), ey(Hh / 2 - 1)
	local halo = px(22 + 12 * bat)
	D.Lueur(cx, cy, halo, halo, ROUGE, 60 + 70 * bat)
	D.Image("disque", cx - px(4.5), cy - px(4.5), px(9), px(9), ROUGE, 255)


	local b1, b2 = Hh / 2 - 3, Hh / 2 + 16
	local wPre = D.Texte(TXT_CONTRE, "fort", 14, ex(42), ey(b1), TEXTE, 0, D.T2)
	D.Texte(BG.nom, "gras", BG.nomCss or 15, ex(42) + wPre, ey(b1), BG.teinte, 0, 255)
	D.Texte(TXT_TIR, "fort", 12.5, ex(42), ey(b2), ROUGE_CLAIR, 0, 240)


	local xd = ex(W - 16)
	local we = D.Texte(BG.eux, "titre", 17, xd, ey(b1 + 1), TEXTE, 2, D.T2)
	local wt = D.Texte(TIRET, "titre", 13, xd - we - px(5), ey(b1), TEXTE, 2, D.T3)
	D.Texte(BG.nous, "titre", 17, xd - we - wt - px(10), ey(b1 + 1), TEXTE, 2, 255)
	local wm = D.Texte(BG.minuteur, "fort", 12.5, xd, ey(b2), TEXTE, 2, D.T2)

	D.Icone("horloge", xd - wm - px(19), ey(b2 - 11.5), px(14), TEXTE, D.T3)


	local frac = math.Clamp((CurTime() - BG.debut) / math.max(1, BG.fin - BG.debut), 0, 1)
	D.Rect(ex(16), ey(Hh - 5), px(W - 32), px(2), TEXTE, 16)
	if frac > 0.002 then D.Rect(ex(16), ey(Hh - 5), px((W - 32) * frac), px(2), BG.teinte, 175) end
	D.Fondu = 1
end




local function barreDeuxLignes(W, Hh, e)
	local icone, cTuile, cIcone = "casse", OR, OR
	if e.phase == "fini" then
		icone, cTuile, cIcone = "coche", BC.gagne and VERT or TEXTE, BC.gagne and VERT or TEXTE
	elseif e.phase == "annule" then
		icone, cTuile, cIcone = "croix", TEXTE, TEXTE
	end
	tuile(12, (Hh - 38) / 2, 38, cTuile, icone, cIcone)
	local b1, b2 = Hh / 2 - 4, Hh / 2 + 16
	if e.phase == "fini" and BC.titreB then
		local wa = D.Texte(BC.titreA, "gras", 15.5, ex(62), ey(b1), BC.couleur, 0, 255)
		D.Texte(BC.titreB, "fort", 13.5, ex(62) + wa, ey(b1), TEXTE, 0, D.T2)
	else
		D.Texte(BC.titreA, "gras", 15.5, ex(62), ey(b1), TEXTE, 0, 255)
	end
	local cLigne, aLigne = TEXTE, D.T2

	if e.phase == "fini" and BC.gagne and ((tonumber(e.part) or 0) > 0 or (e.butin == "armes" and e.part ~= nil)) then cLigne, aLigne = VERT, 255 end
	D.Texte(BC.ligne, "fort", 13, ex(62), ey(b2), cLigne, 0, aLigne)
	if e.phase == "route" then
		local xd = ex(W - 16)
		local wm = D.Texte(BC.minuteur, "titre", 15, xd, ey(b1), TEXTE, 2, 255)
		D.Icone("horloge", xd - wm - px(20), ey(b1 - 12.5), px(14), TEXTE, D.T3)
	end
end


local function barreTenue(W, Hh, e, maintenant)
	local perte = tonumber(e.perteFin) ~= nil
	local attente = e.conteste == true or e.bloque == true
	local cBarre = perte and ROUGE or (attente and AMBRE or BC.couleur)

	local b1 = 22
	if e.tenant then D.Image("disque", ex(16), ey(b1 - 9), px(8), px(8), BC.couleur, 255) end
	local xt = e.tenant and 30 or 16
	local wa = D.Texte(BC.titreA, "gras", BC.titreCss or 15, ex(xt), ey(b1), e.tenant and BC.couleur or TEXTE, 0, e.tenant and 255 or D.T2)
	if BC.titreB then D.Texte(BC.titreB, "fort", 13.5, ex(xt) + wa, ey(b1), TEXTE, 0, D.T2) end
	D.Texte(BC.minuteur, "titre", 16, ex(W - 16), ey(b1 + 1), TEXTE, 2, (e.vitesse or 0) > 0 and 255 or D.T2)

	local frac = math.Clamp(G.ProgressionCasse() / math.max(1, tonumber(e.tenir) or 300), 0, 1)
	local bx, by, bw = ex(16), ey(30), px(W - 32)
	D.Jauge(bx, by, bw, px(8), frac, cBarre, 255, 26)
	if (e.vitesse or 0) > 0 and frac > 0 then
		local bout = bx + math.max(px(8), bw * frac)
		D.Lueur(bout - px(4), by + px(4), px(30), px(22), cBarre, 70 + 50 * math.sin(maintenant * 5))
	end

	local cL, aL = TEXTE, D.T2
	if perte then
		cL, aL = ROUGE_CLAIR, 255
	elseif attente then
		cL, aL = AMBRE, 255
	end
	local b3 = Hh - 8
	local xl = 16
	if perte or attente then
		D.Icone("alerte", ex(16), ey(b3 - 11.5), px(14), cL, 255)
		xl = 35
	end
	D.Texte(BC.ligne, "fort", 12.5, ex(xl), ey(b3), cL, 0, aL)
	if perte and BC.perteTxt then

		D.Texte(BC.perteTxt, "titre", 13, ex(W - 16), ey(b3), ROUGE_CLAIR, 2, 190 + 65 * math.abs(math.sin(maintenant * 4)))
	end
end

local function dessinerCasse(maintenant)
	local e = BC.etat
	local v, glisse = fondu(BC, maintenant)
	if v <= 0.004 then return end
	if BC.k ~= D.k then preparerCasse() end
	secondesCasse(e)
	local cfg = C.Hud.Casse
	local k = D.k
	local W, Hh = cfg.l, cfg.h
	local w, h = math.floor(W * k + 0.5), math.floor(Hh * k + 0.5)
	local x = math.floor((ScrW() - w) / 2)
	local y = placer(ZONE_CASSE, x, math.floor(ScrH() - (cfg.bas + Hh) * k + 0.5), w, h)
	OX, OY, K = x, y + (1 - glisse) * GLISSE * k, k
	D.Fondu = v
	local lueur = (e.phase == "tenue" and e.tenant) and BC.couleur or ((e.phase == "fini" and BC.gagne) and VERT or OR)
	verre(W, Hh, lueur, e.phase == "annule" and 0 or 30)
	if e.phase == "tenue" then
		barreTenue(W, Hh, e, maintenant)
	else
		barreDeuxLignes(W, Hh, e)
	end
	D.Fondu = 1
end



local erreurs = {}
local function erreur(nom, err)
	local t = RealTime()
	if (erreurs[nom] or -100) > t - 10 then return end
	erreurs[nom] = t

	render.SetStencilEnable(false)
	ErrorNoHalt("[Kaven Gangs] HUD (" .. nom .. ") : " .. tostring(err) .. "\n")
end

local majCrochets
local retraitPrevu = false
local function retirerPlusTard()
	if retraitPrevu then return end
	retraitPrevu = true

	timer.Simple(0, function()
		retraitPrevu = false
		majCrochets()
	end)
end



local function finirSorties(maintenant)
	if BG.sortieA and maintenant - BG.sortieA >= SORTIE then BG.etat, BG.sortieA = nil, nil end
	if BC.etat and not BC.sortieA and (BC.etat.phase == "fini" or BC.etat.phase == "annule") and maintenant - BC.recuA > RESTE_FIN then
		sortir(BC, maintenant)
	end
	if BC.sortieA and maintenant - BC.sortieA >= SORTIE then BC.etat, BC.sortieA = nil, nil end
end

local function dessinerHud()
	local maintenant = RealTime()
	finirSorties(maintenant)
	if not BG.etat and not BC.etat then retirerPlusTard() return end
	if not visible(maintenant) then return end
	local avantT, avantF = D.T, D.Fondu
	D.PoserTheme(TH)
	if BG.etat then
		local ok, err = pcall(dessinerGuerre, maintenant)
		if not ok then erreur("bandeau", err) end
	end
	if BC.etat then
		local ok, err = pcall(dessinerCasse, maintenant)
		if not ok then erreur("barre", err) end
	end
	D.Fondu = avantF
	D.PoserTheme(avantT)
end



local POS_ETIQ, ANG_ETIQ = Vector(0, 0, 0), Angle(0, 0, 0)
local etiquette = { prochain = 0, m = -1, txt = "Casse" }

local function dessinerEtiquette(pos, oeil, d, c)
	local maintenant = RealTime()
	if maintenant >= etiquette.prochain then
		etiquette.prochain = maintenant + 0.5
		local m = math.floor(d * METRES + 0.5)
		if m ~= etiquette.m then
			etiquette.m = m
			etiquette.txt = TXT_CASSE .. m .. NBSP .. "m"
		end
	end
	POS_ETIQ:SetUnpacked(pos.x, pos.y, pos.z + 190)
	local yaw = math.deg(math.atan2(oeil.y - POS_ETIQ.y, oeil.x - POS_ETIQ.x))
	ANG_ETIQ:SetUnpacked(0, yaw + 90, 90)

	local s = math.Clamp(d * 0.00055, 0.12, 3.4)
	local avantK, avantF, avantT = D.k, D.Fondu, D.T
	D.k, D.Fondu = 1, 1
	D.PoserTheme(TH)
	cam.IgnoreZ(true)
	cam.Start3D2D(POS_ETIQ, ANG_ETIQ, s)
		local wt = D.Largeur(etiquette.txt, "gras", 30)
		local w, h = 22 + 26 + 12 + wt + 26, 54
		D.Boite(-w / 2, -h / 2, w, h, 20, SOMBRE, 214)
		D.Filet(-w / 2, -h / 2, w, h, 20, FILET, 60)
		D.Icone("casse", -w / 2 + 22, -13, 26, c, 255)
		D.Texte(etiquette.txt, "gras", 30, -w / 2 + 22 + 26 + 12, 11, TEXTE, 0, 255)
	cam.End3D2D()
	cam.IgnoreZ(false)
	D.k, D.Fondu = avantK, avantF
	D.PoserTheme(avantT)
end

local function dessinerMonde(profondeur, ciel)
	if profondeur or ciel then return end
	local e = G.EtatCasse
	if not (istable(e) and e.actif and e.posV) then return end
	local oeil = EyePos()
	local pos = e.posV
	local d2 = oeil:DistToSqr(pos)
	if d2 > PORTEE * PORTEE then return end
	local c = istable(e.tenant) and teinte(e.tenant.couleurC, BLANC_DOUX) or BLANC_DOUX
	anneau:Maj(tonumber(e.rayon) or C.Casse.RayonDefaut, c, 150, 64)
	anneau:Dessiner(pos)
	dessinerEtiquette(pos, oeil, math.sqrt(d2), istable(e.tenant) and c or OR)
end







local GPS = { cle = nil, nom = nil, arrive = false }

local function gpsMettre(e)
	local T = KvnTel
	if not (T and isfunction(T.Destination)) then return end
	GPS.nom = TXT_CASSE .. G.Propre(e.lieu, 48)
	local ok, err = pcall(T.Destination, GPS.nom, e.posV)
	if not ok then ErrorNoHalt("[Kaven Gangs] GPS du téléphone : " .. tostring(err) .. "\n") end
end

local function gpsLacher()
	if not GPS.nom then return end
	local T = KvnTel
	local dest = T and istable(T.Etat) and T.Etat.dest or nil
	if istable(dest) and dest.nom == GPS.nom and isfunction(T.ArreterDestination) then
		local ok, err = pcall(T.ArreterDestination)
		if not ok then ErrorNoHalt("[Kaven Gangs] GPS du téléphone : " .. tostring(err) .. "\n") end
	end
	GPS.nom = nil
end

local function gpsPoser(e)
	if not e.posV then return end
	local cle = tostring(e.lieu) .. "|" .. math.floor(e.posV.x) .. "|" .. math.floor(e.posV.y)
	if GPS.cle == cle then return end
	GPS.cle, GPS.arrive = cle, false
	gpsMettre(e)
end

local function gpsRendre()
	gpsLacher()
	GPS.cle, GPS.arrive = nil, false
end


local function gpsZone()
	local e, moi = G.EtatCasse, LocalPlayer()
	if not (GPS.cle and istable(e) and e.posV and IsValid(moi)) then return end
	local p = moi:GetPos()
	local dx, dy = p.x - e.posV.x, p.y - e.posV.y
	local d2, r = dx * dx + dy * dy, tonumber(e.rayon) or C.Casse.RayonDefaut
	if GPS.nom and d2 < r * r then
		gpsLacher()
		GPS.arrive = true
	elseif GPS.arrive and d2 > 9 * r * r then
		GPS.arrive = false
		gpsMettre(e)
	end
end



local crochetHud, crochetMonde = false, false

majCrochets = function()
	local hud = BG.etat ~= nil or BC.etat ~= nil
	if hud ~= crochetHud then
		crochetHud = hud
		if hud then
			hook.Add("HUDPaint", "KvnGangs_Hud", function() dessinerHud() end)
		else
			hook.Remove("HUDPaint", "KvnGangs_Hud")
		end
	end
	local e = G.EtatCasse
	local monde = istable(e) and e.actif == true and e.posV ~= nil and (e.phase == "route" or e.phase == "tenue")
	if monde ~= crochetMonde then
		crochetMonde = monde
		if monde then
			hook.Add("PostDrawTranslucentRenderables", "KvnGangs_Monde", function(p, c) dessinerMonde(p, c) end)
			timer.Create("KvnGangs_GpsZone", 0.5, 0, gpsZone)
		else
			hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Monde")
			timer.Remove("KvnGangs_GpsZone")
			anneau:Vider()
		end
	end
end

local function majGuerre(e)
	local maintenant = RealTime()
	if istable(e) and e.actif then
		entrer(BG, maintenant)
		BG.etat = e
		preparerGuerre()
	else
		sortir(BG, maintenant)
	end
	majCrochets()
end

local function majCasse(e)
	local maintenant = RealTime()
	if istable(e) and e.actif then
		entrer(BC, maintenant)
		local avant = BC.etat
		BC.etat = e
		if not avant or avant.phase ~= e.phase then BC.recuA = maintenant end
		preparerCasse()
		if (e.phase == "route" or e.phase == "tenue") and e.posV then gpsPoser(e) else gpsRendre() end
	else
		sortir(BC, maintenant)
		gpsRendre()
	end
	majCrochets()
end


hook.Add("KvnGangsGuerre", "KvnGangs_Hud", function(e) majGuerre(e) end)
hook.Add("KvnGangsCasse", "KvnGangs_Hud", function(e) majCasse(e) end)


hook.Remove("HUDPaint", "KvnGangs_Hud")
hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Monde")
if istable(G.EtatGuerre) and G.EtatGuerre.actif then majGuerre(G.EtatGuerre) end
if istable(G.EtatCasse) and G.EtatCasse.actif then majCasse(G.EtatCasse) end

