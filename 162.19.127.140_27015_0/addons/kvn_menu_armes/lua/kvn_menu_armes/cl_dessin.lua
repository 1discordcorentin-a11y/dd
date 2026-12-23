-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/cl_dessin.lua














KVN_MA = KVN_MA or {}
local M = KVN_MA
M.Dessin = M.Dessin or {}
local D = M.Dessin





M.R = M.R or {}
M.RDefauts = M.RDefauts or {}
function M.Reglages(t)
	for k, v in pairs(t) do
		M.RDefauts[k] = v
		if M.R[k] == nil then M.R[k] = v end
	end
end






local DOSSIER = "kvn_menu_armes/" .. ((KVN_MA_DONNEES and KVN_MA_DONNEES.V) or "0")
local mats = {}
local SANS_MIPS = { ["ui/rampe"] = true, ["ui/vignette"] = true }

local function cheminDe(nom, ext) return DOSSIER .. "/" .. string.gsub(nom, "/", "_") .. "." .. ext end

local function ecrire(nom, ext, b64)
	local chemin = cheminDe(nom, ext)
	if file.Exists(chemin, "DATA") then return chemin end
	local octets = util.Base64Decode(b64 or "")
	if not octets or #octets == 0 then return nil end
	file.CreateDir(DOSSIER)
	file.Write(chemin, octets)
	return file.Exists(chemin, "DATA") and chemin or nil
end


function M.Image(nom)
	local m = mats[nom]
	if m ~= nil then return m or nil end
	local d = KVN_MA_DONNEES and KVN_MA_DONNEES.I and KVN_MA_DONNEES.I[nom]
	local chemin = d and ecrire(nom, "png", d)



	m = chemin and Material("../data/" .. chemin, SANS_MIPS[nom] and "smooth" or "smooth mips") or false
	if m and m:IsError() then m = false end
	mats[nom] = m
	return m or nil
end

local SONS_REPLI = {
	pose = "arc9/newui/ui_part_install.ogg", retire = "arc9/newui/ui_part_uninstall.ogg",
	ouvre = "arc9/newui/ui_open.ogg", ferme = "arc9/newui/ui_close.ogg",
	clic = "arc9/newui/uimouse_click.ogg", tiroir = "arc9/newui/uimouse_click_forward.ogg",
}
local sonsChemin = {}
local dernierSurvol = 0

function M.Son(nom, volume)
	if nom == "survol" then
		if RealTime() - dernierSurvol < 0.06 then return end
		dernierSurvol = RealTime()
	end
	local c = sonsChemin[nom]
	if c == nil then
		local d = KVN_MA_DONNEES and KVN_MA_DONNEES.S and KVN_MA_DONNEES.S[nom]
		c = d and ecrire("son_" .. nom, "ogg", d) or false
		sonsChemin[nom] = c
	end
	if c then
		sound.PlayFile("data/" .. c, "noblock", function(canal)
			if IsValid(canal) then
				canal:SetVolume(volume or 0.55)
				canal:Play()
			end
		end)
	elseif SONS_REPLI[nom] then
		surface.PlaySound(SONS_REPLI[nom])
	end
end


hook.Add("InitPostEntity", "kvn_menu_armes_donnees", function()
	timer.Simple(6, function()
		local noms = {}
		for nom in pairs(KVN_MA_DONNEES and KVN_MA_DONNEES.I or {}) do noms[#noms + 1] = nom end
		local i = 0
		timer.Create("kvn_menu_armes_donnees", 0.05, #noms + 1, function()
			i = i + 1
			if noms[i] then M.Image(noms[i]) end
		end)
	end)
end)





local K = {
	encre = Color(7, 17, 27), nuit = Color(6, 25, 32),
	fond1 = Color(22, 62, 74), fond2 = Color(14, 40, 49),
	tuile1 = Color(34, 88, 103), tuile2 = Color(22, 60, 72),
	tuileS1 = Color(44, 108, 124), tuileS2 = Color(27, 72, 86),
	puits1 = Color(52, 118, 134), puits2 = Color(28, 74, 88),

	scene1 = Color(98, 160, 170), scene2 = Color(44, 104, 118),


	sombre1 = Color(20, 46, 58), sombre2 = Color(10, 24, 33),
	sombreS1 = Color(30, 66, 80), sombreS2 = Color(15, 36, 47),
	verre = Color(8, 20, 28), filet = Color(34, 78, 92), piste = Color(5, 14, 20),

	verre1 = Color(24, 50, 62), verre2 = Color(8, 20, 28),
	accent = Color(34, 201, 190), clair = Color(127, 232, 220), accentFonce = Color(13, 122, 116),
	["or"] = Color(255, 209, 102), orClair = Color(255, 233, 168), orFonce = Color(214, 150, 40), orNuit = Color(74, 49, 6),
	craie = Color(244, 247, 243), gris = Color(160, 186, 190),
	alerte = Color(240, 106, 90), alerteFonce = Color(150, 50, 44),
	bien = Color(126, 232, 150), mal = Color(246, 124, 108),
}
M.Couleurs = K
D.K = K


function D.melange(a, b, t, dans)
	dans = dans or Color(0, 0, 0)
	dans.r = a.r + (b.r - a.r) * t
	dans.g = a.g + (b.g - a.g) * t
	dans.b = a.b + (b.b - a.b) * t
	dans.a = 255
	return dans
end



local polH


function D.polices()
	local h = ScrH()
	if polH == h then return end
	polH = h
	local s = h / 1080
	local function titre(nom, px)
		surface.CreateFont(nom, { font = "Kaven Titre", size = math.Clamp(math.floor(px * 1.145 * s + 0.5), 10, 255), weight = 400, antialias = true, extended = true })
	end
	local function texte(nom, police, px)
		surface.CreateFont(nom, { font = police, size = math.Clamp(math.floor(px * 1.251 * s + 0.5), 10, 255), weight = 500, antialias = true, extended = true })
	end
	titre("KvnMA.Arme", 44)
	titre("KvnMA.ArmePetit", 33)
	titre("KvnMA.Section", 30)
	titre("KvnMA.Case", 18)
	titre("KvnMA.CasePetit", 15)
	titre("KvnMA.Valeur", 23)
	titre("KvnMA.Prix", 19)
	titre("KvnMA.PrixGrand", 38)
	titre("KvnMA.CarteNom", 40)
	titre("KvnMA.Bouton", 27)
	titre("KvnMA.Pastille", 16)

	titre("KvnMA.Chiffre", 19)
	texte("KvnMA.Nom", "Kaven Texte Gras", 17)
	texte("KvnMA.NomPetit", "Kaven Texte Gras", 15)
	texte("KvnMA.Etiquette", "Kaven Texte Fort", 19)
	texte("KvnMA.Delta", "Kaven Texte Gras", 18)
	texte("KvnMA.Puce", "Kaven Texte Gras", 17)
	texte("KvnMA.Skin", "Kaven Texte Gras", 20)
	texte("KvnMA.Phrase", "Kaven Texte Moyen", 21)
	texte("KvnMA.Mini", "Kaven Texte Fort", 15)
	texte("KvnMA.Etiq", "Kaven Texte Fort", 12.5)
	texte("KvnMA.Unite", "Kaven Texte Fort", 12.5)
	texte("KvnMA.Ecart", "Kaven Texte Gras", 14.5)
end



function D.ease(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end

function D.rebond(t)
	t = math.Clamp(t, 0, 1)
	local c1, c3 = 1.4, 2.4
	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

function D.vers(actuel, cible, vitesse)
	return actuel + (cible - actuel) * math.min(1, FrameTime() * vitesse)
end



local floor = math.floor
local function entier(v) return floor(v + 0.5) end


local U0, U1 = 4 / 256, 252 / 256


function D.boite(x, y, w, h, r, c, a)
	a = a or c.a or 255
	if a <= 0 then return end
	x, y, w, h = entier(x), entier(y), entier(w), entier(h)
	if w <= 0 or h <= 0 then return end
	r = entier(math.min(r or 0, w / 2, h / 2))
	surface.SetDrawColor(c.r, c.g, c.b, a)
	local m = r > 0 and M.Image("ui/disque")
	if not m then
		surface.DrawRect(x, y, w, h)
		return
	end
	surface.SetMaterial(m)
	surface.DrawTexturedRectUV(x, y, r, r, U0, U0, 0.5, 0.5)
	surface.DrawTexturedRectUV(x + w - r, y, r, r, 0.5, U0, U1, 0.5)
	surface.DrawTexturedRectUV(x, y + h - r, r, r, U0, 0.5, 0.5, U1)
	surface.DrawTexturedRectUV(x + w - r, y + h - r, r, r, 0.5, 0.5, U1, U1)
	if w > 2 * r then surface.DrawRect(x + r, y, w - 2 * r, h) end
	if h > 2 * r then
		surface.DrawRect(x, y + r, r, h - 2 * r)
		surface.DrawRect(x + w - r, y + r, r, h - 2 * r)
	end
end





function D.degrade(x, y, w, h, r, haut, bas, a)
	a = a or 255
	if a <= 0 then return end
	D.boite(x, y, w, h, r, haut, a)
	local rampe = M.Image("ui/rampe")
	if not rampe then return end
	x, y, w, h = entier(x), entier(y), entier(w), entier(h)
	r = entier(math.min(r or 0, w / 2, h / 2))
	if w <= 0 or h <= 2 * r then return end
	surface.SetDrawColor(bas.r, bas.g, bas.b, a)
	surface.SetMaterial(rampe)

	surface.DrawTexturedRectUV(x, y + r, w, h - 2 * r, 0.25, 0.03, 0.75, 0.97)
	if r > 0 then
		surface.DrawRect(x + r, y + h - r, w - 2 * r, r)
		local m = M.Image("ui/disque")
		if m then
			surface.SetMaterial(m)
			surface.DrawTexturedRectUV(x, y + h - r, r, r, U0, 0.5, 0.5, U1)
			surface.DrawTexturedRectUV(x + w - r, y + h - r, r, r, 0.5, 0.5, U1, U1)
		end
	end
end


function D.ombre(x, y, w, h, r, dy, flou, o)
	local m = M.Image("ui/ombre")
	if not m or o <= 0 then return end
	x, y, w, h = entier(x - flou), entier(y - flou + dy), entier(w + flou * 2), entier(h + flou * 2)


	local c = entier(math.min(flou * 1.75, w / 2, h / 2))
	if c <= 0 then return end
	local k = 56 / 128
	surface.SetMaterial(m)
	surface.SetDrawColor(0, 0, 0, math.Clamp(floor(o * 255), 0, 255))
	surface.DrawTexturedRectUV(x, y, c, c, 0, 0, k, k)
	surface.DrawTexturedRectUV(x + w - c, y, c, c, 1 - k, 0, 1, k)
	surface.DrawTexturedRectUV(x, y + h - c, c, c, 0, 1 - k, k, 1)
	surface.DrawTexturedRectUV(x + w - c, y + h - c, c, c, 1 - k, 1 - k, 1, 1)
	if w > 2 * c then
		surface.DrawTexturedRectUV(x + c, y, w - 2 * c, c, k, 0, 1 - k, k)
		surface.DrawTexturedRectUV(x + c, y + h - c, w - 2 * c, c, k, 1 - k, 1 - k, 1)
	end
	if h > 2 * c then
		surface.DrawTexturedRectUV(x, y + c, c, h - 2 * c, 0, k, k, 1 - k)
		surface.DrawTexturedRectUV(x + w - c, y + c, c, h - 2 * c, 1 - k, k, 1, 1 - k)
		if w > 2 * c then surface.DrawTexturedRectUV(x + c, y + c, w - 2 * c, h - 2 * c, k, k, 1 - k, 1 - k) end
	end
end




function D.carte(x, y, w, h, r, o)
	local a = o.alpha or 255
	if a <= 0 then return end
	local s = D.s or 1
	local ep = o.ep or math.max(2, entier(3 * s))
	if o.douce and o.douce > 0 then D.ombre(x, y, w, h, r, (o.ombre or 0) + 10 * s, 22 * s, o.douce * a / 255) end
	if o.ombre and o.ombre > 0 then D.boite(x, y + o.ombre, w, h, r, o.ombreCouleur or K.encre, a) end
	D.boite(x, y, w, h, r, o.contour or K.encre, a)
	if o.bas and o.bas ~= o.haut then
		D.degrade(x + ep, y + ep, w - ep * 2, h - ep * 2, r - ep, o.haut, o.bas, a)
	else
		D.boite(x + ep, y + ep, w - ep * 2, h - ep * 2, r - ep, o.haut, a)
	end
end


function D.disque(cx, cy, r, c, a)
	a = a or c.a or 255
	if a <= 0 or r <= 0 then return end
	local m = M.Image("ui/disque")
	surface.SetDrawColor(c.r, c.g, c.b, a)
	if m then
		surface.SetMaterial(m)
		surface.DrawTexturedRectUV(cx - r, cy - r, r * 2, r * 2, U0, U0, U1, U1)
	else
		surface.DrawRect(cx - r, cy - r, r * 2, r * 2)
	end
end


function D.image(m, x, y, w, h, c, a)
	if isstring(m) then m = M.Image(m) end
	if not m then return end
	a = a or 255
	if a <= 0 then return end
	surface.SetMaterial(m)
	if c then surface.SetDrawColor(c.r, c.g, c.b, a) else surface.SetDrawColor(255, 255, 255, a) end
	surface.DrawTexturedRect(x, y, w, h)
end


function D.picto(nom, cx, cy, taille, c, a)
	D.image(nom, cx - taille / 2, cy - taille / 2, taille, taille, c, a)
end


function D.imageDans(m, cx, cy, mw, mh, a, c)
	if isstring(m) then m = M.Image(m) end
	if not m then return end
	local iw, ih = m:Width(), m:Height()
	if iw <= 0 or ih <= 0 then return end
	local k = math.min(mw / iw, mh / ih)
	local w, h = iw * k, ih * k
	D.image(m, entier(cx - w / 2), entier(cy - h / 2), entier(w), entier(h), c, a)
end


function D.lueur(cx, cy, w, h, c, a)
	local m = M.Image("ui/lueur")
	if not m or a <= 0 then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp(floor(a), 0, 255))
	surface.DrawTexturedRect(cx - w / 2, cy - h / 2, w, h)
end


function D.rampe(x, y, w, h, c, a, haut)
	local m = M.Image("ui/rampe")
	if not m or a <= 0 then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp(floor(a), 0, 255))
	if haut then
		surface.DrawTexturedRectUV(x, y, w, h, 0.25, 0.97, 0.75, 0.03)
	else
		surface.DrawTexturedRectUV(x, y, w, h, 0.25, 0.03, 0.75, 0.97)
	end
end



function D.vignette(x, y, w, h, c, a)
	local m = M.Image("ui/vignette")
	if not m or a <= 0 then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp(floor(a), 0, 255))

	surface.DrawTexturedRectUV(x, y, w, h, 0.002, 0.002, 0.998, 0.998)
end









local matFlou = Material("pp/blurscreen")
local unSeul = {}

local function passesDeFlou(liste, force, passes)
	local W, H = ScrW(), ScrH()
	for i = 1, passes do
		matFlou:SetFloat("$blur", i / passes * force)
		matFlou:Recompute()
		render.UpdateScreenEffectTexture()
		for _, r in ipairs(liste) do

			local x, y, w, h = floor(r.x), floor(r.y), floor(r.w), floor(r.h)
			local rr = floor(math.min(r.r or 0, w / 2, h / 2))
			render.SetScissorRect(x, y + rr, x + w, y + h - rr, true)
			surface.DrawTexturedRect(0, 0, W, H)
			if rr > 0 then
				render.SetScissorRect(x + rr, y, x + w - rr, y + h, true)
				surface.DrawTexturedRect(0, 0, W, H)
			end
		end
	end
	render.SetScissorRect(0, 0, 0, 0, false)
end





function D.flou(rects, force, passes)
	if passes < 1 or force <= 0 or not matFlou or matFlou:IsError() then return end
	surface.SetMaterial(matFlou)
	surface.SetDrawColor(255, 255, 255, 255)
	local pleins = D.flouPleins or {}
	D.flouPleins = pleins
	local n = 0
	for _, r in ipairs(rects) do
		local k = r.k or 1
		if k >= 0.99 then
			n = n + 1
			pleins[n] = r
		elseif k > 0.03 then
			unSeul[1] = r
			passesDeFlou(unSeul, force * k, passes)
		end
	end
	for i = n + 1, #pleins do pleins[i] = nil end
	if n > 0 then passesDeFlou(pleins, force, passes) end
end


function D.cadre(x, y, w, h, r, c, a)
	local m = M.Image("ui/cadre")
	a = a or 255
	if not m or a <= 0 then return end
	x, y, w, h = entier(x), entier(y), entier(w), entier(h)
	if w <= 0 or h <= 0 then return end
	r = math.min(r or 0, w / 2, h / 2)

	local cn = math.min(entier(r * 44 / 40), floor(w / 2), floor(h / 2))
	if cn <= 0 then return end
	local k = 44 / 128
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, math.Clamp(floor(a), 0, 255))
	surface.DrawTexturedRectUV(x, y, cn, cn, 0, 0, k, k)
	surface.DrawTexturedRectUV(x + w - cn, y, cn, cn, 1 - k, 0, 1, k)
	surface.DrawTexturedRectUV(x, y + h - cn, cn, cn, 0, 1 - k, k, 1)
	surface.DrawTexturedRectUV(x + w - cn, y + h - cn, cn, cn, 1 - k, 1 - k, 1, 1)
	if w > 2 * cn then
		surface.DrawTexturedRectUV(x + cn, y, w - 2 * cn, cn, k, 0, 1 - k, k)
		surface.DrawTexturedRectUV(x + cn, y + h - cn, w - 2 * cn, cn, k, 1 - k, 1 - k, 1)
	end
	if h > 2 * cn then
		surface.DrawTexturedRectUV(x, y + cn, cn, h - 2 * cn, 0, k, k, 1 - k)
		surface.DrawTexturedRectUV(x + w - cn, y + cn, cn, h - 2 * cn, 1 - k, k, 1, 1 - k)
	end
end



function D.verre(x, y, w, h, r, a, teinte)
	a = a or 255
	if a <= 0 then return end
	local s = D.s or 1
	D.ombre(x, y, w, h, r, 8 * s, 18 * s, 0.34 * a / 255)
	D.degrade(x, y, w, h, r, K.verre1, K.verre2, floor(a * (teinte or M.R["verre.teinte"] or 0.72)))
	D.cadre(x, y, w, h, r, K.craie, floor(a * 0.17))
end

function D.rect(x, y, w, h, c, a)
	a = a or c.a or 255
	if a <= 0 then return end
	surface.SetDrawColor(c.r, c.g, c.b, a)
	surface.DrawRect(x, y, w, h)
end



local tmp = Color(0, 0, 0, 255)
local function couleur(c, a)
	tmp.r, tmp.g, tmp.b, tmp.a = c.r, c.g, c.b, floor((c.a or 255) * (a or 255) / 255)
	return tmp
end


function D.texte(t, police, x, y, c, ax, ay, a)
	if (a or 255) <= 0 then return 0, 0 end
	return draw.SimpleText(t, police, x, y, couleur(c, a), ax, ay)
end


function D.texteOmbre(t, police, x, y, c, ax, ay, dy, a, ombre)
	if (a or 255) <= 0 then return 0, 0 end
	draw.SimpleText(t, police, x, y + dy, couleur(ombre or K.encre, a), ax, ay)
	return draw.SimpleText(t, police, x, y, couleur(c, a), ax, ay)
end

function D.largeur(t, police)
	surface.SetFont(police)
	return (surface.GetTextSize(t))
end


function D.couper(t, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(t) <= largeur then return t end
	local n = utf8.len(t) or #t
	while n > 1 do
		n = n - 1
		local c = utf8.offset(t, n + 1)
		local essai = string.sub(t, 1, (c or (#t + 1)) - 1) .. "…"
		if surface.GetTextSize(essai) <= largeur then return essai end
	end
	return t
end


function D.deuxLignes(t, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(t) <= largeur then return t, nil end
	local meilleur
	local pos = 1
	while true do
		local i = string.find(t, " ", pos, true)
		if not i then break end
		if surface.GetTextSize(string.sub(t, 1, i - 1)) <= largeur then meilleur = i end
		pos = i + 1
	end
	if not meilleur then return D.couper(t, police, largeur), nil end
	return string.sub(t, 1, meilleur - 1), D.couper(string.sub(t, meilleur + 1), police, largeur)
end


function D.milliers(n)
	n = floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local r = string.reverse(s):gsub("(%d%d%d)", "%1 ")
	return (n < 0 and "-" or "") .. string.Trim(string.reverse(r))
end




function D.decouper(x, y, w, h)
	render.SetScissorRect(floor(x), floor(y), floor(x + w), floor(y + h), true)
end
function D.finDecouper()
	render.SetScissorRect(0, 0, 0, 0, false)
end




function D.bouton(x, y, w, h, t, genre, survol, a)
	local s = D.s or 1
	local haut, bas, bord, ombre, encre
	if genre == "turquoise" then
		haut, bas, bord, ombre, encre = Color(170, 244, 234), K.accent, K.encre, K.accentFonce, Color(4, 38, 44)
	elseif genre == "sombre" then
		haut, bas, bord, ombre, encre = K.tuile1, K.tuile2, K.encre, K.encre, K.craie
	else
		haut, bas, bord, ombre, encre = K.orClair, Color(246, 186, 66), K.encre, Color(150, 98, 18), Color(58, 38, 0)
	end
	local dy = survol and -2 * s or 0
	D.boite(x, y + 6 * s, w, h, 20 * s, ombre, a)
	D.boite(x, y + dy, w, h, 20 * s, bord, a)
	local ep = math.max(2, entier(3 * s))
	D.degrade(x + ep, y + dy + ep, w - ep * 2, h - ep * 2, 20 * s - ep, haut, bas, a)
	D.texte(t, "KvnMA.Bouton", x + w / 2, y + dy + h / 2 - 1 * s, encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a)
end


function D.pastille(cx, cy, r, fond, picto, encre, a)
	local s = D.s or 1
	D.disque(cx, cy + 2 * s, r + 2 * s, K.encre, a)
	D.disque(cx, cy, r + 2 * s, K.encre, a)
	D.disque(cx, cy, r, fond, a)
	if picto then D.picto(picto, cx, cy, r * 1.25, encre or K.encre, a) end
end

