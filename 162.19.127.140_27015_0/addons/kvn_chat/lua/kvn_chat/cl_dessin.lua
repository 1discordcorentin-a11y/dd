-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_dessin.lua






local K = KvnChat
K.D = K.D or {}
local D = K.D



K.C = {
	Nuit = Color(11, 26, 32),
	Encre = Color(15, 42, 51),
	EncreProfond = Color(10, 31, 38),
	Lagon = Color(34, 201, 190),
	LagonClair = Color(127, 232, 220),
	Craie = Color(244, 247, 243),
	CraieDouce = Color(207, 224, 220),
	CraieFaible = Color(147, 175, 171),
	Or = Color(255, 209, 102),
	Corail = Color(240, 106, 90),
	Noir = Color(0, 0, 0),

	Gold = Color(245, 195, 74),

	Platine = Color(176, 198, 214),
	Iris = { Color(255, 122, 198), Color(255, 211, 110), Color(122, 242, 214), Color(138, 180, 255) },
}
local C = K.C



K.Reglages = K.Reglages or {}
local RG = K.Reglages
RG.echelle = CreateClientConVar("kvn_chat_echelle", "1", true, false, "Chat : taille du texte (0.8 a 1.4)", 0.8, 1.4)
RG.duree = CreateClientConVar("kvn_chat_duree", "12", true, false, "Chat : secondes a l'ecran d'un message, chat ferme", 4, 60)

RG.heure = CreateClientConVar("kvn_chat_heure", "1", true, false, "Chat : l'heure devant chaque message")
RG.gifs = CreateClientConVar("kvn_chat_gifs", "2", true, false, "Chat : GIF 2 = animes, 1 = au survol, 0 = caches", 0, 2)
RG.effets = CreateClientConVar("kvn_chat_effets", "1", true, false, "Chat : textes irises animes")
RG.photos = CreateClientConVar("kvn_chat_photos", "1", true, false, "Chat : photo de profil devant le pseudo")



RG.x = CreateClientConVar("kvn_chat_x", "0.0094", true, false, "Chat : bord gauche (part de la largeur)")
RG.bas = CreateClientConVar("kvn_chat_bas", "0.813", true, false, "Chat : bord bas (part de la hauteur)")
RG.l = CreateClientConVar("kvn_chat_l", "0.2708", true, false, "Chat : largeur (part de la largeur)")
RG.h = CreateClientConVar("kvn_chat_h", "0.27", true, false, "Chat : hauteur (part de la hauteur)")









local POLICES = {
	texte = { "Kaven Texte Moyen", 17, 1.251 },
	nom = { "Kaven Texte Fort", 17, 1.251 },
	role = { "Kaven Texte Moyen", 15, 1.251 },

	action = { "Kaven Texte Moyen", 17, 1.251, true },
	petit = { "Kaven Texte Moyen", 13, 1.251 },
	tag = { "Kaven Texte Gras", 11.5, 1.251 },
	canal = { "Kaven Texte Gras", 12, 1.251 },
	titre = { "Kaven Titre", 14, 1.145 },
	bouton = { "Kaven Texte Gras", 13, 1.251 },
}

D.Gen = D.Gen or 0
D.M = D.M or {}
local creees = {}

function D.Police(cle)
	return D.Noms and D.Noms[cle] or "DermaDefault"
end

local largeurs, nLargeurs = {}, 0










local REPLIS = {
	["Kaven Texte Moyen"] = "Segoe UI",
	["Kaven Texte Fort"] = "Segoe UI Semibold",
	["Kaven Texte Gras"] = "Segoe UI Bold",
	["Kaven Titre"] = "Trebuchet MS",
}
local function famille(f)
	local P = KAVEN and KAVEN.Polices
	for _, absente in ipairs(P and P.Absentes or {}) do
		if absente == f then return REPLIS[f] or f end
	end
	return f
end


local function cellule(nom, px, essai)
	surface.SetFont(nom)
	local _, h = surface.GetTextSize(essai or "Ég")
	if not h or h < px * 0.6 then return px, false end
	return h, true
end



function D.Recalculer(refaire)
	local k = math.min(ScrW() / 1920, ScrH() / 1080) * math.Clamp(RG.echelle:GetFloat(), 0.8, 1.4)
	D.k = k
	D.Noms = {}
	local px = {}
	for cle, p in pairs(POLICES) do
		px[cle] = math.max(8, math.Round(p[2] * p[3] * k))
		local nom = "KvnChat." .. cle .. "." .. px[cle]
		local f = famille(p[1])
		if refaire or creees[nom] ~= f then
			surface.CreateFont(nom, { font = f, size = px[cle], weight = 400, antialias = true, extended = true, italic = p[4] == true })
			creees[nom] = f
		end
		D.Noms[cle] = nom
	end
	local cell, s1 = cellule(D.Noms.texte, px.texte)
	D.M.cellule = cell
	D.M.ligne = math.Round(cell * 1.08) + 1
	D.M.emoji = math.Round(cell * 0.98)

	D.M.photo = math.Round(cell * 0.92)
	D.M.insigne = math.Round(cell * 0.94)
	local cr, s2 = cellule(D.Noms.role, px.role)
	D.M.roleCellule = cr
	local cc, s3 = cellule(D.Noms.canal, px.canal, "ÉG")
	D.M.canalCellule = cc
	D.M.gifH = math.Round(K.Config.GifHauteur * k)
	D.M.gifLMax = math.Round(K.Config.GifLargeurMax * k)
	local ct, s4 = cellule(D.Noms.tag, px.tag)
	D.M.tagCellule = ct
	D.M.tagH = math.min(D.M.ligne - 2, math.Round(ct + 2 * k))
	local cp, s5 = cellule(D.Noms.petit, px.petit)
	D.M.petitCellule = cp
	largeurs, nLargeurs = {}, 0
	D.Gen = D.Gen + 1

	D.MesureSure = s1 and s2 and s3 and s4 and s5
	if D.MesureSure then
		timer.Remove("kvn_chat_mesure")
	elseif not timer.Exists("kvn_chat_mesure") then
		timer.Create("kvn_chat_mesure", 2, 60, function() D.Recalculer(true) end)
	end
end


function D.Largeur(texte, police)
	local t = largeurs[police]
	if not t then t = {} largeurs[police] = t end
	local w = t[texte]
	if w then return w end
	if nLargeurs > 6000 then largeurs, nLargeurs = {}, 0 t = {} largeurs[police] = t end
	surface.SetFont(police)
	w = surface.GetTextSize(texte)
	t[texte] = w
	nLargeurs = nLargeurs + 1
	return w
end

cvars.AddChangeCallback("kvn_chat_echelle", function() D.Recalculer() end, "kvn_chat")
hook.Add("OnScreenSizeChanged", "kvn_chat", function() D.Recalculer() end)

hook.Add("Kaven_PolicesRefaites", "kvn_chat", function() D.Recalculer(true) end)
hook.Add("InitPostEntity", "kvn_chat_polices", function() D.Recalculer(true) end)




file.CreateDir("kvn_chat")
if KVN_CHAT_IMAGES then
	for nom, b64 in pairs(KVN_CHAT_IMAGES) do
		local chemin = "kvn_chat/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	end
end

local images = {}

function D.Image(nom)
	local m = images[nom]
	if m == nil then
		m = Material("data/kvn_chat/" .. nom .. ".png", "smooth mips")
		if m:IsError() then m = false end
		images[nom] = m
	end
	return m or nil
end

local chemins = {}


function D.Materiau(chemin)
	if not chemin then return nil end
	local m = chemins[chemin]
	if m == nil then
		if string.sub(chemin, 1, 5) == "data:" then
			m = D.Image(string.sub(chemin, 6)) or false
		else
			m = Material(chemin, "smooth mips")
			if m:IsError() then m = false end
		end
		chemins[chemin] = m
	end
	return m or nil
end






local DrawUV = surface.DrawTexturedRectUV
local function neuf(m, x, y, w, h, c, u)
	local x1, x2, y1, y2 = x + c, x + w - c, y + c, y + h - c
	local v = 1 - u
	surface.SetMaterial(m)
	DrawUV(x, y, c, c, 0, 0, u, u)
	DrawUV(x1, y, x2 - x1, c, u, 0, v, u)
	DrawUV(x2, y, c, c, v, 0, 1, u)
	DrawUV(x, y1, c, y2 - y1, 0, u, u, v)
	DrawUV(x1, y1, x2 - x1, y2 - y1, u, u, v, v)
	DrawUV(x2, y1, c, y2 - y1, v, u, 1, v)
	DrawUV(x, y2, c, c, 0, v, u, 1)
	DrawUV(x1, y2, x2 - x1, c, u, v, v, 1)
	DrawUV(x2, y2, c, c, v, v, 1, 1)
end


function D.Boite(x, y, w, h, r, c, a)
	if a <= 0 or w <= 0 or h <= 0 then return end
	local m = D.Image("m_boite")
	x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
	surface.SetDrawColor(c.r, c.g, c.b, a * 255)
	if not m then surface.DrawRect(x, y, w, h) return end
	r = math.floor(math.min(r, w / 2, h / 2))
	if r < 1 then surface.DrawRect(x, y, w, h) return end
	neuf(m, x, y, w, h, r, 0.25)
end


function D.Ombre(x, y, w, h, e, a)
	local m = D.Image("m_ombre")
	if not m or a <= 0 then return end

	local f = e / 48
	local c = math.Round(96 * f)
	surface.SetDrawColor(0, 0, 0, a * 255)
	neuf(m, math.Round(x - e), math.Round(y - e), math.Round(w + 2 * e), math.Round(h + 2 * e), c, 0.375)
end



local SetFont, SetTextColor, SetTextPos, DrawText = surface.SetFont, surface.SetTextColor, surface.SetTextPos, surface.DrawText





function D.Texte(texte, police, x, y, c, a, ombre)
	SetFont(police)
	if ombre then
		SetTextColor(0, 0, 0, 215 * a)
		SetTextPos(x + 1, y + 1)
		DrawText(texte)
		SetTextColor(0, 0, 0, 75 * a)
		SetTextPos(x + 1, y + 2)
		DrawText(texte)
	end
	SetTextColor(c.r, c.g, c.b, (c.a or 255) * a)
	SetTextPos(x, y)
	DrawText(texte)
end



function D.Irise(i, t)
	local I = C.Iris
	local p = (i * 0.32 + t * 0.9) % 4
	local n = math.floor(p)
	local f = p - n
	f = f * f * (3 - 2 * f)
	local a, b = I[n + 1], I[(n + 1) % 4 + 1]
	return a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f
end



local lisibles = {}
function D.Lisible(c)
	if not c then return C.Craie end
	local al = c.a or 255
	local cle = ((al * 256 + c.r) * 256 + c.g) * 256 + c.b
	local l = lisibles[cle]
	if l then return l end
	local lum = (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) / 255
	if lum >= 0.32 then
		l = Color(c.r, c.g, c.b, al)
	else
		local f = (0.32 - lum) / 0.32 * 0.55 + 0.2
		l = Color(c.r + (255 - c.r) * f, c.g + (255 - c.g) * f, c.b + (255 - c.b) * f, al)
	end
	lisibles[cle] = l
	return l
end

D.Recalculer()

