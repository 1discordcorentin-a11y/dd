-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_moments.lua











local C = KvnPompiers.Config
local D = KvnPompiers.Dessin

local CRAIE, CLAIR, PALE = D.CRAIE, D.CLAIR, D.PALE
local A66 = 168
local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local BRAISE = Color(255, 80, 50)
local ECLAT = Color(255, 210, 190)
local FLASH = Color(255, 120, 80)

local MET = { titre = { 1.145, 0.970, 0.175 }, moyen = { 1.251, 0.974, 0.236 }, fort = { 1.251, 0.974, 0.236 },
	gras = { 1.251, 0.974, 0.236 } }
local function base(haut, css, fam, lh)
	local m = MET[fam]
	lh = lh or m[1] * css
	return haut + (lh - (m[2] + m[3]) * css) / 2 + m[2] * css
end


local X0, Y0, K = 0, 0, 1
local function ex(u) return X0 + u * K end
local function ey(u) return Y0 + u * K end
local function T(texte, fam, css, x, haut, c, align, a, lh)
	return D.Texte(texte, fam, css, ex(x), ey(base(haut, css, fam, lh)), c, align, a) / K
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / K end
local function Neuf(nom, x, y, w, h, a) D.Neuf(nom, ex(x), ey(y), w * K, h * K, a) end
local function Img(nom, x, y, w, h, c, a) D.Image(nom, ex(x), ey(y), w * K, h * K, c, a) end



local file = {}
local courant

local function ajouter(m)

	if m.genre == "promotion" then
		for i, a in ipairs(file) do
			if a.genre == "prise" then table.insert(file, i, m) return end
		end
	end
	file[#file + 1] = m

	while #file > 3 do table.remove(file, 1) end
end


local function gains(t)
	local l, salaire = {}, nil
	for _, s in ipairs(istable(t.debloque) and t.debloque or {}) do
		if isstring(s) then
			if string.find(s, "de l'heure", 1, true) then salaire = s else l[#l + 1] = s end
		end
	end
	local a, n = tonumber(t.ancien) or 1, tonumber(t.nouveau) or 1
	if a < 8 and n >= 8 then
		l[#l + 1] = "Casque blanc d'officier"
	elseif a < 4 and n >= 4 then
		l[#l + 1] = "Casque à bande orange"
	end
	if salaire then l[#l + 1] = salaire end
	return l
end

hook.Add("KvnPompiers_Prise", "KvnPompiers_Moments", function(t)
	if not istable(t) then return end
	ajouter({ genre = "prise", t = t, duree = t.premiereFois and 8 or 4 })
end)

hook.Add("KvnPompiers_Promotion", "KvnPompiers_Moments", function(t)
	if not istable(t) then return end
	ajouter({ genre = "promotion", t = t, duree = 6, gains = gains(t) })
end)




local function apparition(m)
	local entree = D.Sortie(m.age / 0.28)
	local sortie = math.Clamp((m.duree - m.age) / 0.2, 0, 1)
	return math.min(entree, sortie), (1 - entree) * 24
end

local function touche(texte, x, y)
	return D.Touche(texte, ex(x), ey(y), 12, 24) / K
end

local function prise(m, k)
	local t = m.t
	local a, glisse = apparition(m)
	K = k
	X0 = ScrW() / 2 - 300 * k
	Y0 = ScrH() - (1080 - 852) * k + glisse * k
	D.Fondu = a
	Neuf("moment", 0, 0, 600, 86)
	local g = math.Clamp(math.floor(tonumber(t.grade) or 1), 1, #C.Grades)
	Img("lumiere", 20 - 30, 14 - 26, 118, 110, BRAISE, 0.22)
	Img("galon_" .. g, 20, 14, 58, 58)
	D.Capitales("Prise de service", 12, ex(96), ey(base(18, 12, "titre")), CLAIR, 0.10)
	local qui = tostring(t.gradeNom or C.Grades[g].nom) .. " " .. tostring(t.nom or "")
	T(qui, "gras", 20, 96, 38, CRAIE)
	T("Caserne de Kaven", "fort", 14, 600 - 22, 33, CRAIE, 2, A66)

	if t.premiereFois then
		local nomF2 = KvnPolice and KvnPolice.ToucheMenuNom and KvnPolice.ToucheMenuNom() or "F2"
		local nomRadio = string.upper(input.GetKeyName(KvnPompiers.ToucheRadio and KvnPompiers.ToucheRadio() or KEY_B) or "B")
		local items = { { nomF2, "ta carrière" }, { nomRadio, "la radio" }, { "E", "la lance, à l'arrière du fourgon" } }
		local total, ws = 0, m.ws or {}
		m.ws = ws
		for i, it in ipairs(items) do
			ws[i] = 10 + D.LargeurTouche(it[1], 12, 24) / K + 8 + L(it[2], "fort", 13.5) + 14
			total = total + ws[i] + (i > 1 and 8 or 0)
		end
		local x = 300 - total / 2
		for i, it in ipairs(items) do
			Neuf("puce", x, -46, ws[i], 36, 0.96)
			local wk = touche(it[1], x + 10, -46 + 5)
			T(it[2], "fort", 13.5, x + 10 + wk + 8, -46, CRAIE, 0, 230, 36)
			x = x + ws[i] + 8
		end
	end
end

local function promotion(m, k)
	local t = m.t
	local a, glisse = apparition(m)
	K = k
	X0 = ScrW() / 2 - 450 * k
	Y0 = ScrH() - (1080 - 770) * k + glisse * k
	D.Fondu = a
	Neuf("moment", 0, 0, 900, 168)

	D.Masque(ex(0), ey(0), 900 * k, 168 * k, 24 * k)
	Img("lumiere", 108 - 350, 84 - 154, 700, 308, BRAISE, 0.30)
	local e = (m.age - 0.35) / 1.1
	if e > 0 and e < 1 then
		Img("lumiere", -120 + 1140 * e - 70, -60, 140, 288, ECLAT, 0.16 * math.sin(e * math.pi))
	end
	D.FinMasque()

	local g = math.Clamp(math.floor(tonumber(t.nouveau) or 1), 1, #C.Grades)
	local s = 1 + 0.16 * (1 - D.Sortie(m.age / 0.5))
	local flash = math.Clamp(1 - m.age / 0.9, 0, 1)
	if flash > 0 then Img("lumiere", 112 - 150, 84 - 150, 300, 300, FLASH, 0.55 * flash) end
	Img("lumiere", 46 - 20, 18 + 12 - 20, 172, 172, NOIR, 0.40)
	local cote = 132 * s
	Img("galon_" .. g, 112 - cote / 2, 84 - cote / 2, cote, cote)
	D.Capitales("Promotion", 12, ex(214), ey(base(30, 12, "titre")), CLAIR, 0.10)
	local nom = KvnPompiers.Majuscules(t.nouveauNom or C.Grades[g].nom)
	local css = 50
	while css > 32 and L(nom, "titre", css) > 650 do css = css - 2 end
	T(nom, "titre", css, 212, 48, CRAIE, 0, 255, 56)

	local x = 214
	for i, texte in ipairs(m.gains or {}) do
		local w = L(texte, "gras", 13.5) + 24
		if x + w > 900 - 24 then break end
		if i == 1 and #m.gains > 1 then
			Neuf("etiq_rouge", x, 114, w, 28)
			T(texte, "gras", 13.5, x + 12, 114, PALE, 0, 255, 28)
		else
			Neuf("puce", x, 114, w, 28)
			T(texte, "gras", 13.5, x + 12, 114, CRAIE, 0, 255, 28)
		end
		x = x + w + 8
	end
end





local horsService = nil
local function vider(maintenant)
	if KvnPompiers.EnService() then horsService = nil return false end
	horsService = horsService or maintenant
	if maintenant - horsService < 2 then return false end
	for i = #file, 1, -1 do file[i] = nil end
	courant = nil
	return true
end


local function moment(maintenant, dt)
	if (courant or file[1]) and vider(maintenant) then return nil end
	if not courant then
		courant = table.remove(file, 1)
		if not courant then return nil end
		courant.age = 0
		if KvnPompiers.Son then KvnPompiers.Son(courant.genre == "promotion" and "promotion" or "prise") end
	end
	courant.age = courant.age + (dt or FrameTime())
	if courant.age >= courant.duree then courant = nil return nil end
	local ok, err = pcall(courant.genre == "promotion" and promotion or prise, courant, D.k)
	D.Fondu = 1
	if not ok then
		ErrorNoHalt("[Kaven Pompiers] moment : " .. tostring(err) .. "\n")
		courant = nil
		return nil
	end
	if courant.genre == "promotion" then return 770 end
	return courant.t.premiereFois and (852 - 46) or 852
end




local pose = false
local function couche(maintenant, dt)
	local h = KvnPolice.Hud
	local haut = moment(maintenant, dt)
	local citerne = KvnPompiers.Hud and KvnPompiers.Hud.BasCiterne
	if citerne then haut = haut and math.min(haut, citerne) or citerne end
	if haut then
		if not h.BasVisible or pose then h.BasVisible, h.BasHaut, pose = true, haut, true end
	elseif pose then
		h.BasVisible, pose = false, false
	end
end

local function brancher()
	local h = KvnPolice and KvnPolice.Hud
	if not (h and h.Couche) then return false end
	h.Couche("pompiers_moments", 41, couche)
	return true
end
if not brancher() then hook.Add("InitPostEntity", "KvnPompiers_Moments", function() brancher() end) end


