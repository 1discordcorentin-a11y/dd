-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/72-perm.lua















local P = KAVEN.Perm
local N = KAVEN.Net



local NUIT, ENCRE, ENCRE2, CONTOUR = Color(11, 26, 32), Color(15, 42, 51), Color(21, 58, 70), Color(7, 17, 27)
local LAGON, TURQ, OR = Color(127, 232, 220), Color(34, 201, 190), Color(255, 209, 102)
local CRAIE, GRIS, ETEINT, CORAIL = Color(244, 247, 243), Color(157, 183, 189), Color(94, 124, 132), Color(240, 106, 90)
local VOILE = Color(11, 26, 32, 140)
local SURVOL = Color(255, 255, 255, 40)
local POIGNEE = Color(127, 232, 220, 82)
local ICONE_ON, ICONE_OFF = Color(255, 255, 255), Color(157, 183, 189, 115)



local echelle, polices = 1, nil
local function F(nom) return "KvnPerm." .. nom end
local function u(v) return math.floor(v * echelle + 0.5) end

local function preparerPolices()
	local s = math.Clamp(ScrH() / 1080, 0.6, 1.6)
	if polices == s then return end
	polices, echelle = s, s

	local function titre(nom, css) surface.CreateFont(F(nom), { font = "Kaven Titre", size = math.floor(css * 1.145 * s), weight = 400, antialias = true, extended = true }) end
	local function texte(nom, css, famille) surface.CreateFont(F(nom), { font = famille or "Kaven Texte Fort", size = math.floor(css * 1.251 * s), weight = 400, antialias = true, extended = true }) end
	titre("Titre", 32) titre("Bouton", 16) titre("Nom", 19) titre("Code", 30)
	texte("Etat", 13) texte("Pastille", 11) texte("Sous", 15, "Kaven Texte Moyen") texte("Pied", 14, "Kaven Texte Moyen")
end




local function sticker(x, y, w, h, r, fond, ep, ombre)
	if ombre and ombre > 0 then draw.RoundedBox(r, x, y + ombre, w, h, CONTOUR) end
	draw.RoundedBox(r, x, y, w, h, CONTOUR)
	draw.RoundedBox(math.max(0, r - ep), x + ep, y + ep, w - 2 * ep, h - 2 * ep, fond)
end

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

local function tronquer(texte, police, max)
	if largeur(texte, police) <= max then return texte end
	while #texte > 1 and largeur(texte .. "…", police) > max do
		texte = string.sub(texte, 1, -2)

		while #texte > 1 and string.byte(texte, -1) >= 128 and string.byte(texte, -1) < 192 do texte = string.sub(texte, 1, -2) end
		if #texte > 0 and string.byte(texte, -1) >= 192 then texte = string.sub(texte, 1, -2) end
	end
	return texte .. "…"
end


local function point(x, y, d, col)
	draw.RoundedBox(math.floor(d / 2), x, y, d, d, col)
end




local Q1 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local Q2 = { Q1[4], Q1[3], Q1[2], Q1[1] }
local function trait(x1, y1, x2, y2, ep, col)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l <= 0 then return end
	local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
	Q1[1].x, Q1[1].y = x1 + nx, y1 + ny
	Q1[2].x, Q1[2].y = x2 + nx, y2 + ny
	Q1[3].x, Q1[3].y = x2 - nx, y2 - ny
	Q1[4].x, Q1[4].y = x1 - nx, y1 - ny
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(Q1)
	surface.DrawPoly(Q2)
end


local function interdit(cx, cy, r, ep, col)
	for k = 0, ep - 1 do surface.DrawCircle(cx, cy, r - k + ep / 2, col.r, col.g, col.b, 255) end
	local d = r * 0.7
	trait(cx - d, cy + d, cx + d, cy - d, ep, col)
end






local icones = {}
local shipments = {}

local function shipmentDe(classe)
	local n = shipments[classe]
	if n ~= nil then return n or nil end
	n = false
	for _, s in pairs(CustomShipments or {}) do
		if s.entity == classe then n = s.name break end
	end
	shipments[classe] = n
	return n or nil
end

local function icone(classe)
	local m = icones[classe]
	if m then return m end
	if m == false then

		local nom = KAVEN.F4Icone and shipmentDe(classe)
		local f4 = nom and KAVEN.F4Icone("shipment:" .. nom)
		if f4 then icones[classe] = f4 return f4 end
		return nil
	end
	local nom = KAVEN.F4Icone and shipmentDe(classe)
	local f4 = nom and KAVEN.F4Icone("shipment:" .. nom)
	if f4 then icones[classe] = f4 return f4 end
	local w = weapons.GetStored(classe)
	for _, chemin in ipairs({ w and w.IconOverride, "entities/" .. classe .. ".png" }) do
		if isstring(chemin) and chemin ~= "" then
			local mat = Material(chemin, "smooth mips")
			if mat and not mat:IsError() then icones[classe] = mat return mat end
		end
	end
	icones[classe] = false
	return nil
end

local function code(classe)
	local n = KAVEN.Noms and KAVEN.Noms.Armes and KAVEN.Noms.Armes[classe]
	return n and n[2] or string.upper(string.sub(string.gsub(classe, "^.*_", ""), 1, 3))
end



local M = { cartes = {}, refus = nil, refusFin = 0 }

local function lire(liste)
	local cartes = {}
	for morceau in string.gmatch(liste or "", "[^;]+") do
		local id, vie, equipee, surToi = string.match(morceau, "^([%w_]+):(%d):(%d):(%d)$")
		if id then
			local moi = LocalPlayer()
			local a = IsValid(moi) and P.Article(moi, id)
			local classes = a and a.classes or { id }
			cartes[#cartes + 1] = {
				id = id, vie = vie == "1", equipee = equipee == "1", surToi = surToi == "1",
				nom = a and a.nom or P.Noms[id] or P.NomsSocle[id] or P.NomArme(id),
				classe = classes[1],
				niveau = a and a.niveau,
			}
		end
	end
	return cartes
end

local prochaine = 0
local function envoyer(id, equiper, tout)

	if RealTime() < prochaine then return end
	prochaine = RealTime() + 0.3
	N.Envoyer("kvn.perm.action", { id = id or "", equiper = equiper and true or false, tout = tout and true or false })
end




local function bouton(parent, texte, fond, encre, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.kvnTexte, b.kvnFond, b.kvnEncre = texte, fond, encre
	b.Paint = function(self, w, h)
		local ombre = u(4)
		local enfonce = self:IsDown()
		local dy = enfonce and ombre or 0
		local hb = h - ombre
		local r = math.floor(hb / 2)
		if not enfonce then draw.RoundedBox(r, 0, ombre, w, hb, CONTOUR) end
		draw.RoundedBox(r, 0, dy, w, hb, CONTOUR)
		draw.RoundedBox(math.max(0, r - u(3)), u(3), u(3) + dy, w - u(6), hb - u(6), self.kvnFond)
		if self:IsHovered() then draw.RoundedBox(r, 0, dy, w, hb, SURVOL) end
		if self.kvnCroix then
			local cx, cy, d = w / 2, hb / 2 + dy, u(6)
			trait(cx - d, cy - d, cx + d, cy + d, u(3), self.kvnEncre)
			trait(cx + d, cy - d, cx - d, cy + d, u(3), self.kvnEncre)
		else
			draw.SimpleText(self.kvnTexte, F("Bouton"), w / 2, hb / 2 + dy, self.kvnEncre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") if rappel then rappel() end end
	return b
end



local CARTE_H = 196

local function peindreCarte(self, w, h)
	local c = self.kvnCarte
	if not c then return end
	local survol = self:IsHovered() or (IsValid(self.kvnBouton) and self.kvnBouton:IsHovered())
	local dy = survol and -u(2) or 0
	local hc = u(CARTE_H)
	local r = u(22)
	local anneau = c.vie and OR or TURQ

	draw.RoundedBox(r, 0, u(4) + dy + u(2), w, hc, CONTOUR)
	draw.RoundedBox(r, 0, dy + u(2), w, hc, CONTOUR)
	if c.equipee then
		draw.RoundedBox(r - u(3), u(3), u(3) + dy + u(2), w - u(6), hc - u(6), anneau)
		draw.RoundedBox(r - u(6), u(6), u(6) + dy + u(2), w - u(12), hc - u(12), ENCRE2)
	else
		draw.RoundedBox(r - u(3), u(3), u(3) + dy + u(2), w - u(6), hc - u(6), ENCRE)
	end
	local y0 = dy + u(2)

	local ix, iy, iw, ih = u(9), y0 + u(9), w - u(18), u(92)
	draw.RoundedBox(u(15), ix, iy, iw, ih, NUIT)
	local mat = icone(c.classe)
	if mat then
		local mw, mh = mat:Width(), mat:Height()
		if mw <= 0 or mh <= 0 then mw, mh = 2, 1 end
		local hmax, wmax = u(72), iw - u(20)
		local k = math.min(hmax / mh, wmax / mw)
		local dw, dh = math.floor(mw * k), math.floor(mh * k)
		surface.SetMaterial(mat)
		surface.SetDrawColor(c.equipee and ICONE_ON or ICONE_OFF)
		surface.DrawTexturedRect(ix + (iw - dw) / 2, iy + (ih - dh) / 2, dw, dh)
	else
		draw.SimpleText(code(c.classe), F("Code"), ix + iw / 2, iy + ih / 2, c.equipee and CRAIE or ETEINT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if c.vie then

		local mot = c.niveau and ("NIVEAU " .. c.niveau) or "PERM"
		local tw = largeur(mot, F("Pastille"))
		draw.RoundedBox(u(10), u(15), y0 + u(15), tw + u(16), u(20), OR)
		draw.SimpleText(mot, F("Pastille"), u(15) + u(8), y0 + u(25), NUIT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local tx = u(14)
	draw.SimpleText(c.nomCourt or c.nom, F("Nom"), tx, y0 + u(110), c.equipee and CRAIE or GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	local etat = c.equipee and (c.vie and OR or LAGON) or ETEINT
	point(tx, y0 + u(138), u(8), etat)
	draw.SimpleText(c.equipee and "Équipée" or "Rangée", F("Etat"), tx + u(14), y0 + u(142), etat, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function remplirCarte(pnl, c)
	pnl.kvnCarte = c
	c.nomCourt = tronquer(c.nom, F("Nom"), pnl:GetWide() - u(27))
	local b = pnl.kvnBouton
	if c.equipee then
		b.kvnTexte, b.kvnFond, b.kvnEncre = "Ranger", ENCRE, CRAIE
	else
		b.kvnTexte, b.kvnFond, b.kvnEncre = "Équiper", c.vie and OR or LAGON, NUIT
	end
end



local fen

local function compter()
	local n, k = #M.cartes, 0
	for _, c in ipairs(M.cartes) do if c.surToi then k = k + 1 end end
	return n, k
end

local function construireGrille()
	if not (IsValid(fen) and IsValid(fen.kvnGrille)) then return end
	local g = fen.kvnGrille
	local canvas = g:GetCanvas()
	local colonnes, ecart = 4, u(16)
	local largeurUtile = g:GetWide() - u(16)
	local cw = math.floor((largeurUtile - ecart * (colonnes - 1)) / colonnes)
	local pas = u(CARTE_H) + u(6) + ecart
	fen.kvnCartes = fen.kvnCartes or {}

	for i, c in ipairs(M.cartes) do
		local pnl = fen.kvnCartes[i]
		if not IsValid(pnl) then
			pnl = vgui.Create("DPanel", canvas)
			pnl.Paint = peindreCarte
			local b = bouton(pnl, "", ENCRE, CRAIE, function()
				local carte = pnl.kvnCarte
				if carte then envoyer(carte.id, not carte.equipee, false) end
			end)
			pnl.kvnBouton = b
			fen.kvnCartes[i] = pnl
		end
		pnl:SetSize(cw, u(CARTE_H) + u(6))
		pnl:SetPos(((i - 1) % colonnes) * (cw + ecart), math.floor((i - 1) / colonnes) * pas)
		pnl.kvnBouton:SetPos(u(9), u(2) + u(CARTE_H) - u(9) - u(38))
		pnl.kvnBouton:SetSize(cw - u(18), u(42))
		remplirCarte(pnl, c)
	end
	for i = #M.cartes + 1, #fen.kvnCartes do
		if IsValid(fen.kvnCartes[i]) then fen.kvnCartes[i]:Remove() end
		fen.kvnCartes[i] = nil
	end
	canvas:SetTall(math.ceil(#M.cartes / colonnes) * pas)
	g:InvalidateLayout(true)
end

local function fermer()
	if IsValid(fen) then fen:Remove() end
	fen = nil
end

local function ouvrir()
	preparerPolices()
	if IsValid(fen) then construireGrille() fen:MakePopup() return end
	if IsValid(P.Fenetre) then P.Fenetre:Remove() end

	local W, H = u(920), u(600)

	fen = vgui.Create("EditablePanel")
	P.Fenetre = fen
	fen:SetSize(ScrW(), ScrH())
	fen:SetPos(0, 0)
	fen:MakePopup()
	fen:SetKeyboardInputEnabled(false)
	fen.Paint = function(self, w, h) surface.SetDrawColor(VOILE) surface.DrawRect(0, 0, w, h) end
	fen.OnMousePressed = function() fermer() end

	local f = vgui.Create("EditablePanel", fen)
	f:SetSize(W, H + u(8))
	f:SetPos(math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2))
	f.OnMousePressed = function() end
	f.Paint = function(self, w, h)
		sticker(0, 0, W, H, u(30), ENCRE, u(4), u(8))

		draw.SimpleTextOutlined("MES ARMES PERM", F("Titre"), u(32), u(22) + u(4), CONTOUR, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, u(2), CONTOUR)
		draw.SimpleTextOutlined("MES ARMES PERM", F("Titre"), u(32), u(22), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, u(2), CONTOUR)
		local n, k = compter()
		local debut = n .. (n > 1 and " armes · " or " arme · ")
		draw.SimpleText(debut, F("Sous"), u(32), u(66), GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(k .. " sur toi", F("Sous"), u(32) + largeur(debut, F("Sous")), u(66), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local py = H - u(60)
		surface.SetDrawColor(CONTOUR)
		surface.DrawRect(u(4), py, W - u(8), u(3))
		local ly = py + u(30)
		local x = u(32)
		for _, l in ipairs(self.kvnAide) do
			point(x, ly - u(4), u(8), l[1])
			x = x + u(16)
			draw.SimpleText(l[2], F("Pied"), x, ly, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + largeur(l[2], F("Pied"))
			draw.SimpleText(l[3], F("Pied"), x, ly, GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + largeur(l[3], F("Pied")) + u(22)
		end
	end
	f.kvnAide = {
		{ LAGON, "Équipée", " : tu l'as sur toi et à chaque apparition." },
		{ ETEINT, "Rangée", " : on ne te la donne plus." },
	}

	f.PaintOver = function(self, w, h)
		if not M.refus or RealTime() > M.refusFin then return end
		local tw = largeur(M.refus, F("Bouton"))
		local pw, ph = u(14) + u(20) + u(10) + tw + u(20), u(42)
		local px, py = math.floor((W - pw) / 2), H - u(60) - u(16) - ph
		sticker(px, py, pw, ph - u(4), u(19), CORAIL, u(3), u(4))
		interdit(px + u(14) + u(10), py + (ph - u(4)) / 2, u(8), u(3), NUIT)
		draw.SimpleText(M.refus, F("Bouton"), px + u(14) + u(20) + u(10), py + (ph - u(4)) / 2, NUIT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end


	local x = W - u(28) - u(44)
	local croix = bouton(f, "", ENCRE2, CRAIE, fermer)
	croix.kvnCroix = true
	croix:SetPos(x, u(22)) croix:SetSize(u(44), u(48))
	local function pilule(texte, fond, encre, rappel)
		local w = largeur(texte, F("Bouton")) + u(36) + u(6)
		x = x - u(12) - w
		local b = bouton(f, texte, fond, encre, rappel)
		b:SetPos(x, u(22)) b:SetSize(w, u(48))
		return b
	end
	x = x - u(4)
	pilule("Tout équiper", LAGON, NUIT, function() envoyer("", true, true) end)
	pilule("Tout ranger", ENCRE2, CRAIE, function() envoyer("", false, true) end)


	local g = vgui.Create("DScrollPanel", f)
	g:SetPos(u(32), u(104) + u(4))
	g:SetSize(W - u(32) - u(16), u(428) - u(4) - u(10))
	local barre = g:GetVBar()
	barre:SetWide(u(8))
	barre:SetHideButtons(true)
	barre.Paint = function() end
	barre.btnGrip.Paint = function(self, w, h) draw.RoundedBox(u(4), 0, 0, w, h, POIGNEE) end
	fen.kvnGrille = g
	fen.kvnCadre = f
	construireGrille()
end



hook.Add("OnPauseMenuShow", "kaven_perm", function()
	if IsValid(fen) then
		fermer()
		return false
	end
end)



N.Recevoir("kvn.perm.liste", function(d)
	M.cartes = lire(d.liste)
	if d.refus and d.refus ~= "" then
		M.refus, M.refusFin = d.refus, RealTime() + 2.5
		surface.PlaySound("buttons/button10.wav")
	end
	if d.ouvrir then ouvrir()
	elseif IsValid(fen) then construireGrille() end
end)


N.Recevoir("kvn.perm.rappel", function()
	chat.AddText(TURQ, "[KAVEN] ", CRAIE, "Fais ", OR, "!perm", CRAIE, " pour équiper ou ranger tes armes permanentes.")
end)

concommand.Add("kaven_perm", function() N.Envoyer("kvn.perm.ouvrir", {}) end)

