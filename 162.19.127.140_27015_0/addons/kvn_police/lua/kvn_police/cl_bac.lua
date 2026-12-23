-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_bac.lua



















if SERVER then return end

KvnPolice = KvnPolice or {}
local K = KvnPolice
local P = K.Pages or {}
K.Pages = P
P.Defs = P.Defs or {}
P.Demos = P.Demos or {}

local function C() return K.Config or {} end
local function DD() return K.Dessin end

local APERCU = KVN_POLICE_APERCU == true




local PAPIER, PAPIER_BAS = Color(248, 245, 237), Color(232, 227, 214)
local ENCRE, GRIS, SARCELLE = Color(30, 43, 54), Color(107, 118, 128), Color(18, 104, 99)
local PHOTO, SILHOUETTE = Color(30, 43, 54), Color(58, 84, 98)


local SANS_ACCENT = { ["À"] = "A", ["Â"] = "A", ["Ä"] = "A", ["Ç"] = "C", ["É"] = "E", ["È"] = "E", ["Ê"] = "E",
	["Ë"] = "E", ["Î"] = "I", ["Ï"] = "I", ["Ô"] = "O", ["Ö"] = "O", ["Ù"] = "U", ["Û"] = "U", ["Ü"] = "U", ["Œ"] = "OE" }
local bandes = {}
local function bande(prenom, nom)
	local cle = prenom .. "\1" .. nom
	local b = bandes[cle]
	if b then return b end
	local s = DD().Majuscules("IDKAV<<" .. nom .. "<<" .. prenom)
	s = string.gsub(s, "[\195\197][\128-\191]", function(c) return SANS_ACCENT[c] or "" end)
	s = string.gsub(string.gsub(s, "[^%w<]", "<"), "[\128-\255]", "")
	b = (s .. string.rep("<", 30)):sub(1, 30)
	if table.Count(bandes) > 200 then bandes = {} end
	bandes[cle] = b
	return b
end

local mCarte, vCarte, aCarte = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0)


function P.CarteIdentite(x, y, u, ident, rot)
	local D = DD()
	if not D or not D.Boite then return end
	local s = u / D.k
	local w, h = 224 * u, 136 * u
	local tourne = rot and rot ~= 0 and (not APERCU or (FAUX and FAUX.matrices))
	if tourne then
		local cx, cy = x + w / 2, y + h / 2
		mCarte:Identity()
		vCarte:SetUnpacked(cx, cy, 0) mCarte:Translate(vCarte)
		aCarte:SetUnpacked(0, rot, 0) mCarte:Rotate(aCarte)
		vCarte:SetUnpacked(-cx, -cy, 0) mCarte:Translate(vCarte)
		cam.PushModelMatrix(mCarte, true)
	end
	local function T(texte, fam, css, tx, ty, c, a, lh)
		return D.TexteHaut(texte, fam, css * s, x + tx * u, y + ty * u, c, 0, a or 255, lh * s)
	end
	D.Ombre(x, y, w, h, 12 * s, 140, 5 * s)
	D.Boite(x, y, w, h, 12 * s, PAPIER_BAS, 255)
	D.Boite(x, y, w, h - 3 * u, 12 * s, PAPIER, 255)
	D.Capitales("République de Kaven · carte d'identité", 7 * s, x + 14 * u, D.Base(y + 11 * u, 7 * s, "titre", 10 * s),
		SARCELLE, 0.08, 0, 255)

	local px, py, pw, ph = 14, 28, 64, 78
	D.Boite(x + px * u, y + py * u, pw * u, ph * u, 6 * s, PHOTO, 255)
	if ident.portrait then
		surface.SetMaterial(ident.portrait)
		surface.SetDrawColor(255, 255, 255, 255 * D.Fondu)
		surface.DrawTexturedRect(x + (px + 2) * u, y + (py + 2) * u, (pw - 4) * u, (ph - 4) * u)
	else
		D.Icone("personne", x + (px + 8) * u, y + (py + 14) * u, 48 * u, SILHOUETTE, 1)
	end
	local prenom = isstring(ident.prenom) and ident.prenom ~= "" and ident.prenom or "Jean"
	local nom = isstring(ident.nom) and ident.nom ~= "" and ident.nom or "Dupont"
	local fx = px + pw + 12
	local place = (224 - fx - 12) * u
	T("NOM", "fort", 8.5, fx, py + 1, GRIS, 255, 11)
	T(D.Tronquer(D.Majuscules(nom), "gras", 13.5 * s, place), "gras", 13.5, fx, py + 12, ENCRE, 255, 17)
	T("PRÉNOM", "fort", 8.5, fx, py + 33, GRIS, 255, 11)
	T(D.Tronquer(prenom, "gras", 13.5 * s, place), "gras", 13.5, fx, py + 44, ENCRE, 255, 17)
	if ident.ville or ident.ans then
		local l = (ident.ville and ("né à " .. ident.ville) or "") .. ((ident.ville and ident.ans) and ", " or "")
			.. (ident.ans and (ident.ans .. " ans") or "")
		T(D.Tronquer(l, "fort", 10 * s, place), "fort", 10, fx, py + 65, GRIS, 255, 13)
	end
	T(bande(prenom, nom), "fort", 8.5, 14, 136 - 22, GRIS, 120, 11)
	if tourne then cam.PopModelMatrix() end
end


local portraits = {}
local function portrait(modele, skin)
	if not isstring(modele) then return nil end
	local cle = modele .. "#" .. (skin or 0)
	local p = portraits[cle]
	if p ~= nil then return p or nil end
	portraits[cle] = false
	if KvnMairie and KvnMairie.Portrait then
		local ok, mat = pcall(KvnMairie.Portrait, modele, skin or 0, "", function(mt)
			if mt then portraits[cle] = mt end
		end, 140, 168)
		if ok and mat then portraits[cle] = mat end
	end
	return portraits[cle] or nil
end
P.PortraitCarte = portrait



local function modelesBAC(serveur)
	local brut = istable(serveur) and #serveur > 0 and serveur or (K.ModelesBAC and K.ModelesBAC()) or C().ModelesBAC
		or C().ModelesHexedHommes or {}
	local t = {}
	for _, m in ipairs(brut) do
		if isstring(m) and (APERCU or util.IsValidModel(m)) then t[#t + 1] = string.lower(m) end
	end

	if #t == 0 and istable(serveur) then
		for _, m in ipairs(serveur) do if isstring(m) then t[#t + 1] = string.lower(m) end end
	end
	return t
end



local perso = { lacet = 10 }
local LACET_REPOS = 10
local VITESSE_MAX = 720
local SEQUENCES = { "idle_all_01", "idle_all_02", "pose_standing_01", "idle_subtle", "idle_passive" }
local CRANE = 8.2

local function poseRepos(e)
	for _, nom in ipairs(SEQUENCES) do
		local s = e:LookupSequence(nom)
		if s and s >= 0 then e:ResetSequence(s) return end
	end
	e:ResetSequence(0)
end

local function retirerPerso()
	if IsValid(perso.ent) then perso.ent:Remove() end
	perso.ent, perso.modele, perso.cadre = nil, nil, nil
end

local function poserPerso(modele, skin)
	if IsValid(perso.ent) and perso.modele == modele then
		perso.ent:SetSkin(skin or 0)
		return
	end
	retirerPerso()
	if APERCU or not util.IsValidModel(modele) then return end
	util.PrecacheModel(modele)
	local e = ClientsideModel(modele, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return end
	e:SetNoDraw(true)
	e:SetPos(vector_origin)
	e:SetAngles(Angle(0, perso.lacet or LACET_REPOS, 0))
	e:SetSkin(skin or 0)
	poseRepos(e)
	e:SetCycle(math.Rand(0, 1))
	e:SetPlaybackRate(1)
	perso.ent, perso.modele = e, modele
	perso.skins = math.max(1, e:SkinCount() or 1)
	perso.cligne = e:GetFlexIDByName("blink")
	e:SetupBones()
	local os_ = e:LookupBone("ValveBiped.Bip01_Head1")
	local m = os_ and e:GetBoneMatrix(os_)
	local p = m and m:GetTranslation()
	perso.crane = (p and p.z > 20) and (p.z + CRANE) or 72
	perso.cadre = nil
	perso.change = RealTime()
end


local function avancer(dt)
	local e = perso.ent
	if not IsValid(e) then return end
	local maintenant = RealTime()
	if perso.tenu then
		local instant = (perso.cumul or 0) / math.max(dt, 1 / 1000)
		perso.cumul = 0
		local k = 1 - math.exp(-math.max(dt, 0) / 0.06)
		perso.vitesse = math.Clamp(Lerp(k, perso.vitesse or 0, instant), -VITESSE_MAX, VITESSE_MAX)
	else
		perso.cumul = 0
		perso.vitesse = (perso.vitesse or 0) * math.exp(-6 * dt)
		perso.lacet = (perso.lacet or LACET_REPOS) + perso.vitesse * dt
		if maintenant - (perso.touche or 0) > 4 then
			if not perso.retour then
				local l = perso.lacet % 360
				if l > 180 then l = l - 360 end
				perso.retour = { debut = maintenant, depuis = l }
			end
			local u = math.Clamp((maintenant - perso.retour.debut) / 0.8, 0, 1)
			u = u < 0.5 and 4 * u * u * u or 1 - ((-2 * u + 2) ^ 3) / 2
			perso.lacet = Lerp(u, perso.retour.depuis, LACET_REPOS)
			perso.vitesse = 0
		else
			perso.retour = nil
		end
	end
	e:SetAngles(Angle(0, perso.lacet or LACET_REPOS, 0))
	e:FrameAdvance(dt)
	if perso.cligne then
		local c = (maintenant + 0.7) % 3.3
		e:SetFlexWeight(perso.cligne, c < 0.16 and math.sin(c / 0.16 * math.pi) or 0)
	end
end

local function tourner(dx)
	local d = dx * 0.4
	perso.lacet = (perso.lacet or LACET_REPOS) + d
	perso.cumul = (perso.cumul or 0) + d
	perso.touche = RealTime()
	perso.retour = nil
end


local FOV_V, PLONGEE = 26, math.rad(3)
local function cadrer(yCrane, yPieds, xAxe)
	local R = K.Rendu
	if R and R.MesurerConvention then R.MesurerConvention() end
	local W, H = ScrW(), ScrH()
	local fovParam = R and R.FovPour and R.FovPour(FOV_V, W, H) or math.deg(2 * math.atan(math.tan(math.rad(FOV_V / 2)) / 0.75))
	local f = (H / 2) / math.tan(math.rad(FOV_V / 2))
	local uc = math.atan((yCrane - H / 2) / f) + PLONGEE
	local up = math.atan((yPieds - H / 2) / f) + PLONGEE
	local d = (perso.crane or 72) / math.max(0.05, math.tan(up) - math.tan(uc))
	local h = d * math.tan(up)
	local lateral = (xAxe - W / 2) * d / f
	perso.cadre = { pos = Vector(d, -lateral, h), ang = Angle(3, 180, 0), fov = fovParam, c = yCrane, p = yPieds, x = xAxe }
end


local function dirLumiere(avant, cote, elevation)
	local ce, se = math.cos(math.rad(elevation)), math.sin(math.rad(elevation))
	local p = Vector(avant * ce, cote * ce, se)
	p:Normalize()
	return -p
end
local H45 = math.sqrt(0.5)
local LUMIERES = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(255, 217, 168) / 255 * 1.6, dir = dirLumiere(H45, -H45, 35) },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(110, 170, 255) / 255 * 2.0, dir = dirLumiere(-H45, H45, 40) },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(111, 160, 176) / 255 * 0.35, dir = dirLumiere(H45, H45, 0) },
}

local function dessinerPerso(yCrane, yPieds, xAxe)
	local e = perso.ent
	local maintenant = RealTime()
	local dt = math.min(maintenant - (perso.dernier or maintenant), 0.1)
	perso.dernier = maintenant
	avancer(dt)
	if not IsValid(e) then return end
	local c = perso.cadre
	if not c or math.abs(c.c - yCrane) > 0.5 or math.abs(c.p - yPieds) > 0.5 or math.abs(c.x - xAxe) > 0.5 then
		cadrer(yCrane, yPieds, xAxe)
		c = perso.cadre
	end

	local t = maintenant - (perso.change or 0)
	local echelle = t < 0.18 and (0.97 + 0.03 * math.sin(math.min(t / 0.18, 1) * math.pi * 0.5)) or 1
	if math.abs((perso.echelle or 1) - echelle) > 0.0005 then
		e:SetModelScale(echelle, 0)
		perso.echelle = echelle
	end
	e:SetEyeTarget(c.pos)
	render.ClearDepth(false)
	cam.Start3D(c.pos, c.ang, c.fov, 0, 0, ScrW(), ScrH(), 8, 2000)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(Vector(0, 0, 40))
		render.ResetModelLighting(14 / 255, 18 / 255, 24 / 255)
		render.SetModelLighting(BOX_TOP, 30 / 255, 40 / 255, 54 / 255)
		render.SetLocalModelLights(LUMIERES)
		render.SetColorModulation(1, 1, 1)
		e:DrawModel()
		render.SetLocalModelLights({})
		render.SuppressEngineLighting(false)
	cam.End3D()
	render.ClearDepth(false)
end



local MAX = 16

local function longueur(s)
	local R = KvnPerso and KvnPerso.Regles
	if R and R.Longueur then return R.Longueur(s or "") end
	return utf8.len(s or "") or #(s or "")
end

local function regles() return KvnPerso and KvnPerso.Regles end


local function hasardLocal()
	local R = regles()
	if R and R.Hasard then
		local ok, p, n = pcall(R.Hasard, "M")
		if ok and isstring(p) and isstring(n) then return p, n end
	end
	local pr, no = C().PrenomsBAC or { "Karim" }, C().NomsBAC or { "Benali" }
	return pr[math.random(#pr)], no[math.random(#no)]
end



local LF, HF = 1200, 740
local ST = { x = 28, y = 106, w = 400, h = 606 }
local X0, X1 = 456, 1172
local CH = 50
local T2, T3 = 168, 117
local E = "\194\160"

local function delai(sec)
	sec = math.max(0, math.floor(sec))
	local m, r = math.floor(sec / 60), sec % 60
	if m == 0 then return r .. E .. "s" end
	return m .. E .. "min" .. E .. string.format("%02d", r)
end



local function son(nom) local D = DD() if D and D.Son then D.Son(nom) end end

local function remplir(s, prenom, nom, ville, age)
	s.v.prenom, s.v.nom = prenom or s.v.prenom, nom or s.v.nom
	if ville then s.ville = ville end
	if age then s.ans = tonumber(age) end
	for cle, te in pairs(s.champs or {}) do
		if IsValid(te) then te:SetText(s.v[cle] or "") end
	end
	s.verifT = RealTime()
	s.erreur, s.champErreur = nil, nil
end

local function verifier(s)
	local R = regles()
	s.message, s.rouges = nil, nil
	if not (R and R.Analyser) then return end
	local p = R.Nettoyer and R.Nettoyer(s.v.prenom or "") or (s.v.prenom or "")
	local n = R.Nettoyer and R.Nettoyer(s.v.nom or "") or (s.v.nom or "")
	local ok, message, rouges = pcall(R.Analyser, p, n)
	if ok then s.message, s.rouges = message, rouges end
end

local function changerModele(s, d)
	local n = #(s.modeles or {})
	if n == 0 or s.attente then return end
	s.index = ((s.index - 1 + d) % n) + 1
	s.skin = 0
	poserPerso(s.modeles[s.index], s.skin)
	son("clic")
end

local function changerVariante(s, d)
	local nb = perso.skins or 1
	if nb <= 1 or s.attente then return end
	s.skin = ((s.skin or 0) + d) % nb
	if IsValid(perso.ent) then perso.ent:SetSkin(s.skin) end
	son("clic")
end

local function auHasard(s)
	if s.de or s.attente then return end
	son("clic")
	if s.demo then
		remplir(s, hasardLocal())
		return
	end
	s.de = RealTime()
	P.Envoyer("BAC_DE", {})

	timer.Simple(2, function()
		if P.NatifSession() == s and s.de then
			s.de = nil
			remplir(s, hasardLocal())
		end
	end)
end

local function valider(s)
	if s.attente or s.fermeture then return end
	local p, n = P.Texte(s.v.prenom, MAX), P.Texte(s.v.nom, MAX)
	if not p then s.erreur, s.champErreur = "Il faut un prénom.", "prenom" son("erreur") return end
	if not n then s.erreur, s.champErreur = "Il faut un nom.", "nom" son("erreur") return end
	verifier(s)
	if s.message then son("erreur") return end
	local m = s.modeles and s.modeles[s.index]
	if not m then return end
	P.Envoyer("BAC_CHOISIR", { prenom = p, nom = n, modele = m, skin = s.skin or 0 }, s.demo)
	s.attente = RealTime()
	son("ok")
end



local function champ(s, cle, panel)
	local te = vgui.Create("DTextEntry", panel)
	te:SetText(s.v[cle] or "")
	te:SetUpdateOnType(true)
	te:SetDrawLanguageID(false)
	te:SetPaintBackground(false)
	te:SetHistoryEnabled(false)
	te:SetMultiline(false)
	te:SetCursor("beam")
	te.Paint = function(self)
		local th = s.th or DD().T
		self:DrawTextEntryText(th.texte, th.accent, th.texte)
	end

	te.AllowInput = function(self, c)
		local R = regles()
		if R and R.Autorise and not R.Autorise(c, cle == "nom") then return true end
		if longueur(self:GetValue()) >= MAX then return true end
	end
	te.OnValueChange = function(self, v)
		s.v[cle] = v
		s.verifT = RealTime() + 0.25
		if s.champErreur == cle then s.erreur, s.champErreur = nil, nil end
	end


	te.OnKeyCodeTyped = function(self, code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then
			valider(s)
			return true
		elseif code == KEY_TAB then
			local autre = s.champs and s.champs[cle == "prenom" and "nom" or "prenom"]
			if IsValid(autre) then autre:RequestFocus() end
			return true
		end
	end
	return te
end

local function placer(te, x, y, w, h)
	local N, D = P.N, DD()
	local X, Y, W, Hh = math.floor(N.X(x)), math.floor(N.Y(y)), math.floor(N.P(w)), math.floor(N.P(h))
	if te.kx ~= X or te.ky ~= Y or te.kw ~= W or te.kh ~= Hh then
		te:SetPos(X, Y)
		te:SetSize(W, Hh)
		te.kx, te.ky, te.kw, te.kh = X, Y, W, Hh
	end
	local f = D.Police("gras", 17)
	if te.kf ~= f then
		te:SetFont(f)
		te.kf = f
	end
end




local function fleche(s, id, x, y, sens, actif, action)
	local N, th = P.N, s.th
	local sv = N.Bouton(id, x, y, 44, 44, nil, "verre", actif, action)
	N.Icone("chevron", x + 22 - 8, y + 22 - 8, 16, th.texte, actif and (168 + 87 * (sv or 0)) or 60, sens < 0 and 180 or nil)
end

local function selecteur(s, x, y, libelle, valeur, id, actif, moins, plus)
	local N, th = P.N, s.th
	N.T(libelle, "fort", 13, x, y, th.texte, 0, T3, 18)
	local by = y + 24
	fleche(s, id .. "m", x, by, -1, actif, moins)
	N.Verre(x + 52, by, 248 - 104, 44, 14, 8, 22)
	N.T(valeur, "gras", 16, x + 124, by, th.texte, 1, actif and 255 or T3, 44)
	fleche(s, id .. "p", x + 248 - 44, by, 1, actif, plus)
end

local function studio(s, maintenant, ouverture)
	local N, D, th = P.N, DD(), s.th
	N.Boite(ST.x, ST.y, ST.w, ST.h, 20, Color(8, 9, 11), 150)
	N.Masque(ST.x, ST.y, ST.w, ST.h, 20)

	N.Lueur(ST.x + ST.w / 2, ST.y + 40, ST.w * 1.3, ST.h * 0.9, th.lueur, 34)
	N.Lueur(ST.x + ST.w / 2, ST.y + ST.h - 40, ST.w * 0.9, 120, th.accent2, 16)
	local ox, oy, k = N.Origine()
	local yCrane, yPieds, xAxe = N.Y(ST.y + 40), N.Y(ST.y + ST.h - 46), N.X(ST.x + ST.w / 2)

	local R = K.Rendu
	if R and R.MatOmbre and not APERCU then
		surface.SetMaterial(R.MatOmbre())
		surface.SetDrawColor(0, 0, 0, 120 * D.Fondu)
		surface.DrawTexturedRect(xAxe - 120 * k, yPieds - 14 * k, 240 * k, 32 * k)
	end
	if APERCU then
		D.Icone("personne", xAxe - 150 * k, yCrane + 60 * k, 300 * k, th.texte, 0.08)
	elseif ouverture > 0.12 then
		dessinerPerso(yCrane, yPieds, xAxe)
	end
	N.FinMasque()
	N.Filet(ST.x, ST.y, ST.w, ST.h, 20, th.filet, 26)

	N.Zone("studio", ST.x, ST.y, ST.w, ST.h, function()
		perso.tenu = true
		perso.sourisX = gui.MouseX()
		perso.vitesse, perso.cumul, perso.retour = 0, 0, nil
		perso.touche = RealTime()
	end)
	local tenue = s.modeles and #s.modeles > 0
	if tenue then
		N.T("Glisse pour le faire tourner", "fort", 12.5, ST.x + ST.w / 2, ST.y + 18, th.texte, 1, T3 - 20, 18)
	end
end


local function cadreChamp(s, cle, x, y, w, attente)
	local N, D, th = P.N, DD(), s.th
	local fautif = (s.champErreur == cle) or (s.rouges and s.rouges[cle])
	local te = s.champs and s.champs[cle]
	local actif = IsValid(te) and te:HasFocus()
	N.Verre(x, y, w, CH, 14, actif and 18 or 10, fautif and 0 or (actif and 70 or 34))
	if fautif then N.Filet(x, y, w, CH, 14, D.ROUGE, 150) end
	local v = s.v[cle] or ""
	if v == "" and not actif then
		N.T(attente, "gras", 17, x + 16, y, th.texte, 0, T3 - 30, CH)
	elseif APERCU or not IsValid(te) then
		N.T(N.Tronquer(v, "gras", 17, w - 32), "gras", 17, x + 16, y, th.texte, 0, 255, CH)
	end
	if IsValid(te) then placer(te, x + 12, y + 2, w - 24, CH - 4) end
end

local function contenu(s, maintenant, ouverture)
	local N, D, th = P.N, DD(), s.th
	if s.verifT and maintenant >= s.verifT then
		s.verifT = nil
		verifier(s)
	end

	N.Cap("Identité", 12, X0, 108, th.accent2, 0.14)
	N.T("Prénom", "fort", 13, X0, 130, th.texte, 0, T3, 18)
	N.T("Nom", "fort", 13, X0 + 260, 130, th.texte, 0, T3, 18)
	cadreChamp(s, "prenom", X0, 152, 248, "Prénom")
	cadreChamp(s, "nom", X0 + 260, 152, 248, "Nom")
	local dx = X0 + 520
	N.Bouton("de", dx, 152, X1 - dx, CH, s.de and "Un instant" or "Au hasard", "verre", not s.attente,
		function() auHasard(s) end)

	local msg = s.erreur or s.message
	if msg then
		N.Icone("alerte", X0, 214, 15, D.ROUGE, 230)

		local css = N.Ajuster(msg, "fort", 13.5, X1 - X0 - 24, 11.5)
		N.T(msg, "fort", css, X0 + 23, 211, D.ROUGE, 0, 235, 20)
	else
		N.T("Un prénom et un nom crédibles, " .. MAX .. " lettres au plus.", "fort", 13.5, X0, 211, th.texte, 0, T3, 20)
	end
	N.Rect(X0, 252, X1 - X0, 1, th.filet, 14)

	N.Cap("Tenue", 12, X0, 272, th.accent2, 0.14)
	local n = #(s.modeles or {})
	local libre = not s.attente
	selecteur(s, X0, 294, "Modèle", n > 0 and (s.index .. " sur " .. n) or "aucun", "modele", libre and n > 1,
		function() changerModele(s, -1) end, function() changerModele(s, 1) end)
	local nb = perso.skins or 1
	if APERCU then nb = s.skinsDemo or 1 end
	selecteur(s, X0 + 260, 294, "Variante", nb > 1 and (((s.skin or 0) + 1) .. " sur " .. nb) or "une seule", "variante",
		libre and nb > 1, function() changerVariante(s, -1) end, function() changerVariante(s, 1) end)
	N.Rect(X0, 386, X1 - X0, 1, th.filet, 14)

	N.Cap("Ta carte d'identité", 12, X0, 406, th.accent2, 0.14)
	local u = 1.4
	local cx, cy = X0, 432
	local modele = s.modeles and s.modeles[s.index]
	local ident = s.ident or {}
	s.ident = ident
	ident.prenom = P.Texte(s.v.prenom, MAX) or ""
	ident.nom = P.Texte(s.v.nom, MAX) or ""
	ident.ville, ident.ans = s.ville, s.ans
	ident.portrait = (not APERCU) and portrait(modele, s.skin) or nil
	local _, _, k = N.Origine()
	P.CarteIdentite(N.X(cx), N.Y(cy), u * k, ident, 0)
	local tx = cx + 224 * u + 30
	local lignes = N.Couper("Pour la ville, tu es un citoyen : ton nom, ta tenue, le TAB, le F4 et le chat.", "moyen", 15, X1 - tx)
	local y = cy + 6
	for i = 1, math.min(3, #lignes) do
		N.T(lignes[i], "moyen", 15, tx, y, th.texte, 0, T2 + 20, 22)
		y = y + 22
	end
	y = y + 10
	lignes = N.Couper("Ton badge reste dans ta poche. Sors-le quand tu interpelles.", "moyen", 15, X1 - tx)
	for i = 1, math.min(3, #lignes) do
		N.T(lignes[i], "moyen", 15, tx, y, th.texte, 0, T2 + 20, 22)
		y = y + 22
	end

	local by = HF - 26 - 52
	local bw = 260
	local texteBouton = s.prise and "Prendre le service" or "Changer de couverture"
	N.Bouton("valider", X1 - bw, by, bw, 52, s.attente and "Un instant" or texteBouton, "plein",
		not s.attente and n > 0, function() valider(s) end, nil, 17)
	local reste = math.max(0, (s.libreJusqua or 0) - RealTime())
	if s.demo and s.resteDemo then reste = s.resteDemo end
	local note
	if not s.prise then
		note = reste > 0 and ("Tu peux changer encore " .. delai(reste) .. ".") or "Au commissariat, tu peux changer de couverture."
	elseif reste > 0 then
		note = "Encore " .. delai(reste) .. " pour la changer n'importe où. Ensuite, au commissariat."
	end
	if note then
		local lignesNote = N.Couper(note, "fort", 14, X1 - bw - 24 - X0)
		local ny = by + 26 - #lignesNote * 10
		for i = 1, math.min(2, #lignesNote) do N.T(lignesNote[i], "fort", 14, X0, ny + (i - 1) * 20, th.texte, 0, T2, 20) end
	end
end



local DEF = {
	theme = "bac", LF = LF, HF = HF, titre = "Ta couverture",
	sousTitre = function(s)
		return s.prise and "BAC · ce soir, tu travailles en civil" or "BAC · ta couverture actuelle"
	end,

	ouverte = function(s)
		local d = s.donnees or {}
		local a = istable(d.actuel) and d.actuel or {}
		s.modeles = s.modelesDemo or modelesBAC(d.modeles)
		local cible = isstring(a.modele) and string.lower(a.modele) or nil
		s.index = 1
		for i, m in ipairs(s.modeles) do if m == cible then s.index = i break end end
		s.skin = math.floor(tonumber(a.skin) or 0)

		s.v = { prenom = a.prenom or "", nom = a.nom or "" }
		s.ville, s.ans = a.ville or a.villeNaissance, tonumber(a.age)
		s.libreJusqua = RealTime() + math.max(0, tonumber(d.libreJusqua) or 0)
		s.erreur, s.champErreur = d.erreur, d.champ
		if #s.modeles > 0 then poserPerso(s.modeles[s.index], s.skin) end
		perso.lacet, perso.vitesse, perso.touche, perso.retour, perso.tenu = LACET_REPOS, 0, RealTime(), nil, false
		s.verifT = RealTime()
	end,

	panneaux = function(s, panel)
		if APERCU then return end
		s.champs = { prenom = champ(s, "prenom", panel), nom = champ(s, "nom", panel) }
	end,


	maj = function(s, t)
		t = istable(t) and t or {}
		local a = istable(t.actuel) and t.actuel or {}
		s.attente = nil
		if tonumber(t.libreJusqua) then s.libreJusqua = RealTime() + math.max(0, tonumber(t.libreJusqua)) end
		if t.erreur then
			s.erreur, s.champErreur = t.erreur, t.champ
			son("erreur")
			return
		end
		if s.de then
			s.de = nil
			if a.prenom and a.nom then remplir(s, a.prenom, a.nom, a.ville or a.villeNaissance, a.age) end
			return
		end
		if istable(t.modeles) and #t.modeles > 0 then
			local courant = s.modeles and s.modeles[s.index]
			s.modeles = modelesBAC(t.modeles)
			s.index = 1
			for i, m in ipairs(s.modeles) do if m == courant then s.index = i break end end
		end
	end,

	contenu = contenu,
	fonds = function(s, maintenant, ouverture) studio(s, maintenant, ouverture) end,

	penser = function(s)
		if perso.tenu then
			if not input.IsMouseDown(MOUSE_LEFT) then
				perso.tenu = false
				perso.touche = RealTime()
			else
				local x = gui.MouseX()
				if perso.sourisX then tourner(x - perso.sourisX) end
				perso.sourisX = x
			end
		end
	end,


	touche = function(s, code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then valider(s) return true end
		return false
	end,

	surveiller = function(s)

		if s.attente and RealTime() - s.attente > 1.2 then return "choisi" end
		if s.demo or RealTime() - s.t0 < 4 then return nil end
		local m = K.Moi
		if m and not (m.service and m.service.metier == "bac") and not m.bac then return "hors service" end
		return nil
	end,

	fermee = function(s)
		retirerPerso()
		perso.tenu = false
	end,
}
P.Defs.bacNatif = DEF


function P.OuvrirBAC(donnees, opts)
	return P.NatifOuvrir("bac", DEF, donnees or {}, opts or {})
end


function P.OuvrirBACLocal(demo)
	local m = K.Moi and K.Moi.bac or {}
	local p = LocalPlayer()
	return P.OuvrirBAC({ actuel = { prenom = m.prenom, nom = m.nom, modele = m.modele or (IsValid(p) and p:GetModel()),
		skin = m.skin or (IsValid(p) and p:GetSkin()), ville = m.ville, age = m.age } }, { prise = false, demo = demo == true })
end

P.Installer = P.Installer or {}
P.Installer.bac = function()
	P.Recepteur("BAC_OUVRIR", function(t)
		P.OuvrirBAC(t, { prise = t.prise ~= false })
	end)
end
if P.Recepteur then P.Installer.bac() end


P.Demos.bac = function(args)
	local l = modelesBAC(nil)

	if #l == 0 then for i = 1, 9 do l[i] = string.format("models/player/group01/male_%02d.mdl", i) end end
	P.OuvrirBAC({ actuel = { prenom = "Karim", nom = "Benali", modele = l[2] or l[1], ville = "Lyon", age = 34 }, libreJusqua = 252 },
		{ demo = true, prise = args[1] ~= "changer", skinsDemo = 6, modelesDemo = l })
end

