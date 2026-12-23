-- oink.industries
-- lua source: addons/kvn_pnj/lua/kvn_pnj/cl_menus.lua






local C = KvnPnj.Config
local OP = KvnPnj.OP







local ENCRE = Color(15, 42, 51)
local PROFOND = Color(10, 31, 38)
local COLONNE = Color(12, 34, 41)
local CRAIE = Color(244, 247, 243)
local TURQUOISE = Color(34, 201, 190)
local TURQUOISE_SURVOL = Color(78, 214, 205)
local LAGON = Color(127, 232, 220)
local ETINCELLE = Color(255, 209, 102)
local ALERTE = Color(240, 106, 90)
local function sur(fond, c, a)
	return Color(math.Round(fond.r + (c.r - fond.r) * a), math.Round(fond.g + (c.g - fond.g) * a),
		math.Round(fond.b + (c.b - fond.b) * a))
end
local LISERE = sur(ENCRE, LAGON, 0.18)
local LIGNE, LIGNE_SURVOL = sur(ENCRE, CRAIE, 0.05), sur(ENCRE, CRAIE, 0.09)
local LIGNE_CHOISIE = sur(ENCRE, TURQUOISE, 0.14)
local ETEINT = sur(ENCRE, CRAIE, 0.12)
local ROND, ROND_SURVOL = sur(ENCRE, CRAIE, 0.10), sur(ENCRE, CRAIE, 0.20)
local JAUGE = sur(sur(PROFOND, CRAIE, 0.10), LAGON, 0.28)

local T70, T60, T55, T50 = sur(ENCRE, CRAIE, 0.70), sur(ENCRE, CRAIE, 0.60), sur(ENCRE, CRAIE, 0.55), sur(ENCRE, CRAIE, 0.50)
local P75 = sur(PROFOND, CRAIE, 0.75)
local N70 = sur(COLONNE, CRAIE, 0.70)
local E50 = sur(ETEINT, CRAIE, 0.50)

local VOILE = Color(0, 0, 0, 160)
local OMBRES = { Color(0, 0, 0, 46), Color(0, 0, 0, 32), Color(0, 0, 0, 21), Color(0, 0, 0, 13), Color(0, 0, 0, 7) }




local MAT = {}
file.CreateDir("kvn_pnj")
for nom, b64 in pairs(KvnPnj.Images or {}) do
	local chemin = "kvn_pnj/" .. nom .. ".png"
	local octets = util.Base64Decode(b64)
	if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	MAT[nom] = Material("data/" .. chemin, "smooth mips")
end
local FLOU = Material("pp/blurscreen")






local FAMILLES = {
	T = { "Kaven Titre", 1.145, 0.8472 },
	M = { "Kaven Texte Moyen", 1.251, 0.7986 },
	F = { "Kaven Texte Fort", 1.251, 0.7986 },
	G = { "Kaven Texte Gras", 1.251, 0.7986 },
}
local TAILLES = { "T36", "T34", "T28", "T22", "T21", "M17", "M16", "M15.5", "M15", "M14.5", "F19", "F17", "F16",
	"F13", "G21", "G15.5", "G12.5" }
local ASC = {}
local espaces = {}
local s = 1
local function S(v) return v * s end

local function polices()
	s = ScrH() / 1080
	for _, cle in ipairs(TAILLES) do
		local f = FAMILLES[string.sub(cle, 1, 1)]
		local taille = math.max(8, math.Round(tonumber(string.sub(cle, 2)) * f[2] * s))
		local nom = "KvnPnj." .. cle
		surface.CreateFont(nom, { font = f[1], size = taille, weight = 400, antialias = true, extended = true })
		ASC[nom] = taille * f[3]
	end
	espaces = {}
end
polices()



local function R(v) return math.Round(v) end


local function texte(t, police, x, base, col, ax)
	surface.SetFont(police)
	local w = surface.GetTextSize(t)
	surface.SetTextColor(col.r, col.g, col.b, col.a)
	surface.SetTextPos(R(x - w * (ax or 0)), R(base - ASC[police]))
	surface.DrawText(t)
	return w
end


local function texteEspace(t, police, x, base, col, ecart, ax)
	local parPolice = espaces[police]
	if not parPolice then
		parPolice = {}
		espaces[police] = parPolice
	end
	local e = parPolice[t]
	surface.SetFont(police)
	if not e then
		e = { lettres = {}, x = {} }
		local cx = 0
		for _, code in utf8.codes(t) do
			local ch = utf8.char(code)
			e.lettres[#e.lettres + 1] = ch
			e.x[#e.x + 1] = cx
			cx = cx + surface.GetTextSize(ch) + ecart
		end
		e.total = cx - ecart
		parPolice[t] = e
	end
	local x0, y0 = x - e.total * (ax or 0), R(base - ASC[police])
	surface.SetTextColor(col.r, col.g, col.b, col.a)
	for i, ch in ipairs(e.lettres) do
		surface.SetTextPos(R(x0 + e.x[i]), y0)
		surface.DrawText(ch)
	end
end

local function rect(x, y, w, h, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.DrawRect(R(x), R(y), R(x + w) - R(x), R(y + h) - R(y))
end

local function image(nom, x, y, w, h, col)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	if col then surface.SetDrawColor(col.r, col.g, col.b, col.a) else surface.SetDrawColor(255, 255, 255, 255) end
	surface.DrawTexturedRect(R(x), R(y), R(w), R(h))
end


local function logo(x, y, taille, icone, tailleIcone)
	draw.RoundedBox(taille / 2, R(x), R(y), R(taille), R(taille), PROFOND)
	local b = S(4)
	draw.RoundedBox(taille / 2 - b, R(x + b), R(y + b), R(taille - 2 * b), R(taille - 2 * b), TURQUOISE)
	image(icone, x + (taille - tailleIcone) / 2, y + (taille - tailleIcone) / 2, tailleIcone, tailleIcone)
end


local function fondCarte(w, h)
	draw.RoundedBox(S(26), 0, 0, w, h, PROFOND)
	local b = R(S(4))
	draw.RoundedBox(S(22), b, b, w - 2 * b, h - 2 * b, LISERE)
	draw.RoundedBox(S(22), b + 1, b + 1, w - 2 * b - 2, h - 2 * b - 2, ENCRE)
end

local function ombre(x, y, w, h)
	local r, dy = S(26), S(18)
	for i, col in ipairs(OMBRES) do
		local e = S(6 + 9 * (i - 1))
		draw.RoundedBox(r + e, R(x - e), R(y + dy - e), R(w + 2 * e), R(h + 2 * e), col)
	end
end

local function flou(panneau, force)
	local x, y = panneau:LocalToScreen(0, 0)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(FLOU)
	for i = 1, 3 do
		FLOU:SetFloat("$blur", force * i / 3)
		FLOU:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
	end
end



local function couper(t, police, largeur)
	t = string.gsub(t, " ([:;!?])", "\194\160%1")
	surface.SetFont(police)
	local lignes, cur = {}, ""
	for mot in string.gmatch(t, "%S+") do
		local essai = cur == "" and mot or (cur .. " " .. mot)
		if cur ~= "" and surface.GetTextSize(essai) > largeur then
			lignes[#lignes + 1] = cur
			cur = mot
		else
			cur = essai
		end
	end
	if cur ~= "" then lignes[#lignes + 1] = cur end
	return lignes
end



local U = {}
KvnPnj.Menu = U



function U.Fermer()
	if IsValid(U.racine) then U.racine:Remove() end
	U.racine, U.carte, U.apercu, U.principal, U.ent, U.cle, U.attente = nil, nil, nil, nil, nil, nil, nil
end

local function envoyer(op, classe)
	if not IsValid(U.ent) then return end
	if U.attente and RealTime() - U.attente < 1.5 then return end
	U.attente = RealTime()
	net.Start("kvn_pnj")
	net.WriteUInt(op, 2)
	net.WriteEntity(U.ent)
	if classe then net.WriteString(classe) end
	net.SendToServer()
end

local function bouton(parent, x, y, w, h, peindre, clic)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(R(x), R(y))
	b:SetSize(R(w), R(h))
	b.Paint = peindre
	b.DoClick = function(self)
		surface.PlaySound("garrysmod/ui_click.wav")
		clic(self)
	end
	return b
end



local function grosBouton(self, w, h, allume)
	local r, b, o = S(16), R(S(4)), R(S(5))
	local hb = h - o
	if not allume then
		draw.RoundedBox(r, 0, 0, w, hb, PROFOND)
		draw.RoundedBox(r - b, b, b, w - 2 * b, hb - 2 * b, ETEINT)
		return 0
	end
	local dy = self:IsDown() and R(S(3)) or 0
	draw.RoundedBox(r, 0, o, w, hb, PROFOND)
	draw.RoundedBox(r, 0, dy, w, hb, PROFOND)
	draw.RoundedBox(r - b, b, dy + b, w - 2 * b, hb - 2 * b, self:IsHovered() and TURQUOISE_SURVOL or TURQUOISE)
	return dy
end





local function preparerBloc(icone, tailleIcone, titre, fsTitre, corps, fsCorps, lh, segments)
	local lhT = 1.145 * fsTitre
	local b = { icone = icone, tailleIcone = tailleIcone, titre = titre, policeTitre = "KvnPnj.T" .. fsTitre,
		policeCorps = "KvnPnj.M" .. fsCorps, lh = lh, segments = segments }
	b.lignes = segments and { "" } or couper(corps, b.policeCorps, S(564 - 36))
	b.hauteur = 16 + lhT + 6 + #b.lignes * lh + 16
	b.iconeY = 16 + (lhT - tailleIcone) / 2
	b.titreBase = 16 + 0.97 * fsTitre
	b.corpsBase = 16 + lhT + 6 + (lh - 1.21 * fsCorps) / 2 + 0.97 * fsCorps
	return b
end

local function peindreBloc(b, y)
	local x = S(38)
	draw.RoundedBox(S(16), R(x), R(S(y)), R(S(564)), R(S(b.hauteur)), PROFOND)
	image(b.icone, x + S(18), S(y + b.iconeY), S(b.tailleIcone), S(b.tailleIcone))
	texte(b.titre, b.policeTitre, x + S(18 + b.tailleIcone + 10), S(y + b.titreBase), CRAIE)
	local base = S(y + b.corpsBase)
	if b.segments then
		local cx = x + S(18)
		for _, seg in ipairs(b.segments) do cx = cx + texte(seg[1], seg[2], cx, base, seg[3]) end
		return
	end
	for i, l in ipairs(b.lignes) do texte(l, b.policeCorps, x + S(18), base + S((i - 1) * b.lh), P75) end
end



local function nouvelleCarte(l, h, peindre)
	if IsValid(U.carte) then U.carte:Remove() end
	U.apercu, U.principal = nil, nil
	local c = vgui.Create("DPanel", U.racine)
	local w, hh = R(S(l)), R(S(h))
	c:SetSize(w, hh)
	U.cx, U.cy = R((ScrW() - w) / 2), R((ScrH() - hh) / 2)
	local t = math.Clamp((RealTime() - U.ouvertA) / 0.2, 0, 1)
	c:SetPos(U.cx, U.cy + R((1 - (1 - (1 - t) ^ 3)) * S(16)))
	c.Paint = peindre
	U.carte = c
	return c
end



local H = {}

local function peindreHopital(self, w, h)
	fondCarte(w, h)
	logo(S(38), S(34), S(64), "croix", S(32))
	texte("Accueil de l'hôpital", "KvnPnj.T34", S(120), S(66.5), CRAIE)
	texte(H.sousTitre, "KvnPnj.M17", S(120), S(93.5), T70)
	if H.vie then

		draw.RoundedBox(S(16), R(S(38)), R(S(124)), R(S(564)), R(S(85)), PROFOND)
		image("coeur", S(56), S(143.5), S(20), S(20))
		texte("Ta vie", "KvnPnj.F16", S(86), S(159.5), P75)

		local wMax = texte(U.txtMax, "KvnPnj.T22", S(584), S(161), LAGON, 1)
		surface.SetFont("KvnPnj.T22")
		local espace = surface.GetTextSize(" ")
		local xFleche = S(584) - wMax - espace - S(22)
		image("fleche", xFleche, S(153.5 - 11), S(22), S(22), LAGON)
		texte(U.txtVie, "KvnPnj.T22", xFleche - espace, S(161), CRAIE, 1)
		local bx, by, bw, bh = S(56), S(177), S(528), S(16)
		draw.RoundedBox(S(8), R(bx), R(by), R(bw), R(bh), JAUGE)
		local f = math.Clamp(U.vie / U.max, 0, 1)
		if f > 0 then draw.RoundedBox(math.min(S(8), bw * f / 2), R(bx), R(by), math.max(R(bw * f), 2), R(bh), TURQUOISE) end

		texte("Soins complets", "KvnPnj.F19", S(38), S(264), CRAIE)
		texte("Ta vie remonte à fond, tout de suite.", "KvnPnj.M15", S(38), S(284), T60)
		texte(H.txtPrix, "KvnPnj.T34", S(602), S(264), ETINCELLE, 1)
	end
	if H.bloc then peindreBloc(H.bloc, H.yBloc) end
	texte("E ou Échap pour partir", "KvnPnj.M14.5", S(320), S(H.yBas), T50, 0.5)
end

local function peindreSoigner(self, w, h)
	local dy = grosBouton(self, w, h, H.actif)
	texte(H.bouton, "KvnPnj.G21", w / 2, dy + S(39), H.actif and PROFOND or E50, 0.5)
end

local function construireHopital()
	local cle = U.cle
	H.sousTitre = "Aucun médecin en service : on te soigne ici."
	H.bouton, H.actif, H.vie, H.bloc = "Me soigner", false, true, nil
	H.txtPrix = KvnPnj.Prix(C.PrixSoin)
	if U.medecins > 0 then
		H.sousTitre = "On soigne ici quand aucun médecin ne tourne."
		H.bouton, H.vie, H.yBloc = "Soins fermés", false, 124
		H.bloc = preparerBloc("medecin", 22, U.medecins == 1 and "1 médecin en ville" or (U.medecins .. " médecins en ville"),
			21, "Quand un médecin tourne en ville, c'est lui qui soigne. Va le voir.", 15.5, 21)
	elseif cle == "pleine" then
		H.yBloc = 310
		H.bloc = preparerBloc("coeur", 22, "Déjà en pleine forme", 21,
			U.txtMax .. " sur " .. U.txtMax .. ". Reviens quand t'auras pris des coups.", 15.5, 21)
	elseif string.StartWith(cle, "pauvre") then
		H.yBloc = 310
		H.bloc = preparerBloc("alerte", 22, "Pas assez d'argent", 21, nil, 15.5, 21, {
			{ "Il te manque ", "KvnPnj.M15.5", P75 },
			{ KvnPnj.Prix(C.PrixSoin - U.argent), "KvnPnj.G15.5", ETINCELLE },
			{ ".", "KvnPnj.M15.5", P75 },
		})
	else
		H.actif = true
	end
	local yBouton = H.bloc and (H.yBloc + H.bloc.hauteur + 22) or 310
	H.yBas = yBouton + 92

	local c = nouvelleCarte(640, yBouton + 62 + 16 + 18 + 14.5 + 28 + 4, peindreHopital)
	U.principal = bouton(c, S(38), S(yBouton), S(564), S(62 + 5), peindreSoigner, function()
		if H.actif then envoyer(OP.SOIGNER) end
	end)
end



local AR = {}




local function modeleArme(classe)
	local AS = KAVEN and KAVEN.ArmesSol
	if AS and isfunction(AS.Infos) then
		local i = AS.Infos(classe)
		if i and i.mdl then return i.mdl end
	end
	local sw = weapons.GetStored(classe)
	local mdl = sw and (sw.MirrorVMWM and (sw.WorldModelMirror or sw.ViewModel) or sw.WorldModel)
	if isstring(mdl) and mdl ~= "" and file.Exists(mdl, "GAME") then return mdl end
	local _, index = KvnPnj.Catalogue()
	local a = index and index[classe]
	if a and a.modele and file.Exists(a.modele, "GAME") then return a.modele end
end



local function osArme(nom)
	return not (string.find(nom, "Bip01", 1, true) or string.find(nom, "cam", 1, true) or string.find(nom, "INVALID", 1, true)
		or string.find(nom, "strap", 1, true) or string.find(nom, "_L_", 1, true) or string.find(nom, "_left", 1, true))
end


local function cadrer(p, ent)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:InvalidateBoneCache()
	ent:SetupBones()
	local mn = Vector(math.huge, math.huge, math.huge)
	local mx = Vector(-math.huge, -math.huge, -math.huge)
	local n = 0
	for i = 0, ent:GetBoneCount() - 1 do
		local mat = osArme(ent:GetBoneName(i) or "") and ent:GetBoneMatrix(i)
		if mat then
			local q = mat:GetTranslation()
			mn.x, mn.y, mn.z = math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z)
			mx.x, mx.y, mx.z = math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z)
			n = n + 1
		end
	end
	if n < 2 or mx:Distance(mn) < 4 then mn, mx = ent:GetRenderBounds() end
	p.kvnCentre = (mn + mx) / 2
	local dx, dy, dz = mx.x - mn.x, mx.y - mn.y, mx.z - mn.z
	local rayon = math.sqrt(dx * dx + dy * dy) / 2 + 4
	local t = math.tan(math.rad(p:GetFOV() / 2))
	local aspect = p:GetWide() / math.max(p:GetTall(), 1)
	local d = math.max(rayon / t, (dz / 2 + 3) * aspect / t) * 1.12 + rayon * 0.5
	p:SetCamPos(Vector(0, -d, d * 0.16))
	p:SetLookAt(vector_origin)
end

local ANG, POS = Angle(0, 0, 0), Vector(0, 0, 0)

local function creerApercu(parent, x, y, w, h)
	local p = vgui.Create("DModelPanel", parent)
	p:SetPos(R(x), R(y))
	p:SetSize(R(w), R(h))
	p:SetFOV(30)
	p:SetCursor("arrow")
	p.DoClick = function() end

	p.LayoutEntity = function(self, ent)
		if not self.kvnCentre then cadrer(self, ent) end
		ANG.y = (RealTime() * C.RotationApercu) % 360
		POS:Set(self.kvnCentre)
		POS:Rotate(ANG)
		POS:Mul(-1)
		ent:SetAngles(ANG)
		ent:SetPos(POS)
	end

	p.PreDrawModel = function()
		render.ResetModelLighting(0.3, 0.33, 0.35)
		render.SetModelLighting(BOX_TOP, 1.35, 1.35, 1.35)
		render.SetModelLighting(BOX_FRONT, 0.75, 0.77, 0.8)
		render.SetModelLighting(BOX_BACK, 0.75, 0.77, 0.8)
		render.SetModelLighting(BOX_LEFT, 1.05, 1.05, 1.05)
		render.SetModelLighting(BOX_RIGHT, 0.5, 0.92, 0.86)
		render.SetModelLighting(BOX_BOTTOM, 0.16, 0.18, 0.19)
	end
	function p:Montrer(classe)
		local mdl = modeleArme(classe)
		self.kvnCentre = nil
		if not mdl then
			if IsValid(self.Entity) then self.Entity:Remove() end
			self.Entity = nil
			return
		end
		if not (IsValid(self.Entity) and self.Entity:GetModel() == mdl) then self:SetModel(mdl) end
		local ent = self.Entity
		if not IsValid(ent) then return end
		local seq = ent:LookupSequence("idle")
		if seq and seq >= 0 then
			ent:ResetSequence(seq)
			ent:SetCycle(0)
		end
	end
	return p
end

local function choisir(classe)
	local _, index = KvnPnj.Catalogue()
	local a = index[classe]
	if not a then return end
	U.choix, U.arme, AR.txtManque, AR.txtPrix = classe, a, nil, KvnPnj.Prix(a.prix)
	U.dernierChoix = classe


	AR.policeNom = "KvnPnj.T22"
	for _, p in ipairs({ "KvnPnj.T36", "KvnPnj.T28" }) do
		surface.SetFont(p)
		if surface.GetTextSize(a.nom) <= S(372) then AR.policeNom = p break end
	end
	AR.noteChoix = a.note and couper(a.note, "KvnPnj.M15.5", S(372)) or AR.note
	if IsValid(U.apercu) then U.apercu:Montrer(classe) end
end
U.Choisir = choisir

local function peindreArmurerie(self, w, h)
	fondCarte(w, h)

	logo(S(34), S(29), S(60), "arme", S(32))
	texte("Armurerie", "KvnPnj.T34", S(112), S(60), CRAIE)
	texte("Aucun vendeur d'armes en ville : je dépanne, 25 % plus cher.", "KvnPnj.M17", S(112), S(86), T70)
	texteEspace("TON ARGENT", "KvnPnj.F13", S(1124), S(48), T50, S(1.04), 1)
	texte(U.txtArgent, "KvnPnj.T28", S(1124), S(78), ETINCELLE, 1)
	rect(S(4), S(110), w - S(8), S(2), PROFOND)

	local bas = AR.bas or 632
	rect(S(4), S(112), S(428), S(bas - 112), COLONNE)
	rect(S(432), S(112), S(2), S(bas - 112), PROFOND)

	image("scene", S(32), S(136), S(372), S(230))
	local a = U.arme
	if a then
		texte(a.nom, AR.policeNom or "KvnPnj.T36", S(32), S(420), CRAIE)
		texte(a.famille, "KvnPnj.F17", S(32), S(445), LAGON)
		for i, l in ipairs(AR.noteChoix or AR.note) do texte(l, "KvnPnj.M15.5", S(32), S(477 + (i - 1) * 21), N70) end
	end

	for _, t in ipairs(AR.titres) do texteEspace(t[1], "KvnPnj.G12.5", t[2], t[3], T50, S(1.25)) end

	rect(S(4), S(bas), w - S(8), S(2), PROFOND)
	texte("Une arme se perd à la mort. E ou Échap pour partir.", "KvnPnj.M14.5", S(34), S(bas + 28), T55)
end

local function peindreFermer(self, w, h)
	draw.RoundedBox(w / 2, 0, 0, w, h, PROFOND)
	local b = R(S(3))
	draw.RoundedBox(w / 2 - b, b, b, w - 2 * b, h - 2 * b, self:IsHovered() and ROND_SURVOL or ROND)
	image("fermer", (w - S(16)) / 2, (h - S(16)) / 2, S(16), S(16))
end

local function peindreArme(self, w, h)
	local a = self.kvnArme
	if U.choix == a.classe then
		draw.RoundedBox(S(12), 0, 0, w, h, TURQUOISE)
		local b = R(S(2))
		draw.RoundedBox(S(10), b, b, w - 2 * b, h - 2 * b, LIGNE_CHOISIE)
	else
		draw.RoundedBox(S(12), 0, 0, w, h, self:IsHovered() and LIGNE_SURVOL or LIGNE)
	end
	texte(self.kvnNom or a.nom, self.kvnPolice or "KvnPnj.F17", S(16), S(28), CRAIE)
	texte(self.kvnPrix, "KvnPnj.F16", w - S(16), S(28), U.argent >= a.prix and ETINCELLE or ALERTE, 1)
end




local function ajusterLigne(b, a)
	surface.SetFont("KvnPnj.F16")
	local place = S(350) - S(16 + 16 + 12) - surface.GetTextSize(b.kvnPrix)
	local court = string.gsub(a.nom, " pare%-balles", "")
	for _, essai in ipairs({ { a.nom, "KvnPnj.F17" }, { a.nom, "KvnPnj.F16" }, { court, "KvnPnj.F17" }, { court, "KvnPnj.F16" } }) do
		surface.SetFont(essai[2])
		if surface.GetTextSize(essai[1]) <= place then
			b.kvnNom, b.kvnPolice = essai[1], essai[2]
			return
		end
	end
	b.kvnNom, b.kvnPolice = court, "KvnPnj.F13"
end

local function peindreAcheter(self, w, h)
	local a = U.arme
	if not a then return end
	local manque = a.prix - U.argent
	if manque > 0 then
		grosBouton(self, w, h, false)
		AR.txtManque = AR.txtManque or ("Il te manque " .. KvnPnj.Prix(manque))
		texte(AR.txtManque, "KvnPnj.G21", w / 2, S(39), E50, 0.5)
		return
	end
	local dy = grosBouton(self, w, h, true)
	surface.SetFont("KvnPnj.G21")
	local w1 = surface.GetTextSize("Acheter ·")
	surface.SetFont("KvnPnj.T22")
	local w2 = surface.GetTextSize(AR.txtPrix)
	local x = (w - w1 - S(10) - w2) / 2
	texte("Acheter ·", "KvnPnj.G21", x, dy + S(39), PROFOND)
	texte(AR.txtPrix, "KvnPnj.T22", x + w1 + S(10), dy + S(39.5), PROFOND)
end

local function acheterChoix()
	local a = U.arme
	if a and U.argent >= a.prix then envoyer(OP.ACHETER, a.classe) end
end


local V = {}

local function peindreVendeur(self, w, h)
	fondCarte(w, h)
	logo(S(38), S(34), S(64), "arme", S(32))
	texte("Armurerie", "KvnPnj.T34", S(120), S(66.5), CRAIE)
	texte("Je dépanne quand aucun vendeur n'est en ville.", "KvnPnj.M17", S(120), S(93.5), T70)
	peindreBloc(V.bloc, 124)
	texte("E ou Échap pour partir", "KvnPnj.M14.5", S(320), S(V.yBas), T50, 0.5)
end

local function construireVendeur()
	local nom = IsValid(U.vendeur) and U.vendeur:Nick() or "Un vendeur"
	local n = utf8.len(nom)



	if n and n > 24 then nom = string.sub(nom, 1, utf8.offset(nom, 24) - 1) end
	local titre = U.vendeurs == 1 and (nom .. " tient boutique") or (U.vendeurs .. " vendeurs d'armes en ville")
	V.bloc = preparerBloc("vendeur", 24, titre, 22,
		"Un vendeur d'armes est en ville : c'est lui qui vend. Moi, je rouvre quand il n'y a plus personne.", 16, 22)
	V.yBas = 124 + V.bloc.hauteur + 16 + 14
	nouvelleCarte(640, 124 + V.bloc.hauteur + 16 + 18 + 14.5 + 28 + 4, peindreVendeur)
end

local function construireArmurerie()
	if U.vendeurs > 0 then return construireVendeur() end
	local liste = KvnPnj.Catalogue()



	AR.titres = {}
	local colX = { 462, 838 }
	local y, famille, places = { 132, 132 }, {}, {}
	for i, a in ipairs(liste) do
		local k = a.colonne
		if famille[k] ~= a.rang then
			local haut = y[k] + (famille[k] and 8 or 0)
			AR.titres[#AR.titres + 1] = { a.titre, S(colX[k]), S(haut + 12) }
			y[k] = haut + 15.1 + 2 + 6
			famille[k] = a.rang
		end
		places[i] = { colX[k], y[k] }
		y[k] = y[k] + 44 + 6
	end

	AR.bas = math.max(632, math.ceil(math.max(y[1], y[2]) - 6 + 21))
	local c = nouvelleCarte(1220, AR.bas + 48, peindreArmurerie)
	bouton(c, S(1142), S(37), S(44), S(44), peindreFermer, function() U.Fermer() end)
	U.apercu = creerApercu(c, S(32), S(136), S(372), S(230))
	local M = KvnMallette
	local enMallette = M and M.CvActif and M.CvActif:GetBool()
	AR.note = couper(enMallette and "Chargeur plein. Tu la reçois en main, dans une mallette."
		or "Chargeur plein. Elle arrive direct dans tes mains.", "KvnPnj.M15.5", S(372))
	for i, a in ipairs(liste) do
		local b = bouton(c, S(places[i][1]), S(places[i][2]), S(350), S(44), peindreArme, function() choisir(a.classe) end)
		b.kvnArme, b.kvnPrix = a, KvnPnj.Prix(a.prix)
		ajusterLigne(b, a)
	end
	U.principal = bouton(c, S(32), S(AR.bas - 85.5), S(372), S(62 + 5), peindreAcheter, acheterChoix)
	local _, index = KvnPnj.Catalogue()
	choisir((U.dernierChoix and index[U.dernierChoix]) and U.dernierChoix or (liste[1] and liste[1].classe))
end




local function majEtat(forcer)
	local moi = LocalPlayer()
	local argent = KvnPnj.Argent(moi)
	if argent ~= U.argent then
		U.argent, U.txtArgent, AR.txtManque = argent, KvnPnj.Prix(argent), nil
	end
	local cle
	if U.genre == "hopital" then
		local vie, max = math.max(moi:Health(), 0), math.max(moi:GetMaxHealth(), 1)
		if vie ~= U.vie or max ~= U.max then U.vie, U.max, U.txtVie, U.txtMax = vie, max, tostring(vie), tostring(max) end
		U.medecins = KvnPnj.NombreMedecins(moi)
		if U.medecins > 0 then cle = "medecin" .. U.medecins
		elseif vie >= max then cle = "pleine"
		elseif argent < C.PrixSoin then cle = "pauvre" .. argent
		else cle = "ouvert" end
	else
		U.vendeurs, U.vendeur = KvnPnj.Vendeurs()
		cle = U.vendeurs > 0 and ("vendeur" .. U.vendeurs .. (IsValid(U.vendeur) and U.vendeur:Nick() or "")) or "ouvert"
	end
	if forcer or cle ~= U.cle then
		U.cle = cle
		if U.genre == "hopital" then construireHopital() else construireArmurerie() end
	end
end

local function peindreRacine(self, w, h)
	flou(self, 3)
	surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, VOILE.a)
	surface.DrawRect(0, 0, w, h)
	local c = U.carte
	if IsValid(c) then
		local x, y = c:GetPos()
		ombre(x, y, c:GetWide(), c:GetTall())
	end
end

local function penser(self)

	local t = math.Clamp((RealTime() - U.ouvertA) / 0.2, 0, 1)
	if t < 1 or self:GetAlpha() < 255 then
		local a = 1 - (1 - t) ^ 3
		self:SetAlpha(255 * a)
		if IsValid(U.carte) then U.carte:SetPos(U.cx, U.cy + R((1 - a) * S(16))) end
		if IsValid(U.apercu) then U.apercu:SetAlpha(255 * a) end
	end

	if gui.IsGameUIVisible() then
		gui.HideGameUI()
		U.Fermer()
		return
	end
	if RealTime() < (U.prochain or 0) then return end
	U.prochain = RealTime() + 0.2
	local moi = LocalPlayer()
	if not (IsValid(U.ent) and IsValid(moi) and moi:Alive())
		or moi:EyePos():DistToSqr(U.ent:WorldSpaceCenter()) > C.DistanceMenu * C.DistanceMenu then
		U.Fermer()
		return
	end
	if U.attente and RealTime() - U.attente > 1.5 then U.attente = nil end
	majEtat(false)
end

function U.Ouvrir(ent)
	U.Fermer()
	local r = vgui.Create("EditablePanel")
	r:SetSize(ScrW(), ScrH())
	r:MakePopup()
	r:SetKeyboardInputEnabled(true)
	r:SetAlpha(0)
	r.Paint = peindreRacine
	r.Think = penser
	r.OnKeyCodePressed = function(_, k)
		if k == KEY_E or k == KEY_ESCAPE then U.Fermer() end
	end

	r.OnMousePressed = function() U.Fermer() end
	U.racine, U.ent, U.genre, U.ouvertA = r, ent, ent.KvnPnjGenre, RealTime()
	U.argent, U.vie, U.max = nil, nil, nil
	majEtat(true)

	local Menus = KAVEN and KAVEN.Menus
	if Menus and isfunction(Menus.Enregistrer) then
		Menus.Enregistrer("pnj", function() return IsValid(U.racine) end, function() U.Fermer() end)
	end
	if Menus and isfunction(Menus.FermerAutres) then Menus.FermerAutres("pnj") end
end



net.Receive("kvn_pnj", function()
	local op = net.ReadUInt(2)
	if op == OP.OUVRIR then
		local ent = net.ReadEntity()
		if IsValid(ent) and ent.KvnPnjGenre then U.Ouvrir(ent) end
	elseif op == OP.RESULTAT then
		U.attente = nil
		if net.ReadBool() and IsValid(U.racine) then U.Fermer() end
	end
end)


hook.Add("OnPauseMenuShow", "kvn_pnj", function()
	if IsValid(U.racine) then
		U.Fermer()
		return false
	end
end)


hook.Add("OnScreenSizeChanged", "kvn_pnj", function()
	polices()
	U.Fermer()
end)

