-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_0hud.lua




KvnUrssaf = KvnUrssaf or {}
local H = {}
KvnUrssaf.Hud = H



H.Encre = Color(15, 42, 51)
H.Contour = Color(6, 24, 30)
H.Craie = Color(244, 247, 243)
H.Lagon = Color(127, 232, 220)
H.Or = Color(255, 209, 102)
H.Alerte = Color(240, 106, 90)
H.Violet = Color(183, 140, 242)
H.Vert = Color(155, 225, 93)
H.Rouge = Color(200, 65, 47)


local reserve, tour = {}, 0
for i = 1, 32 do reserve[i] = Color(0, 0, 0) end
function H.A(c, a)
	tour = tour % #reserve + 1
	local t = reserve[tour]
	t.r, t.g, t.b, t.a = c.r, c.g, c.b, a
	return t
end



local s = 1
function H.S(v) return v * s end


local POLICES = {
	{ "KvnUrssaf.Titre21", "Kaven Titre", 21, 1.145 },
	{ "KvnUrssaf.Titre24", "Kaven Titre", 24, 1.145 },
	{ "KvnUrssaf.Titre34", "Kaven Titre", 34, 1.145 },
	{ "KvnUrssaf.Label", "Kaven Texte Gras", 12, 1.251 },
	{ "KvnUrssaf.Label11", "Kaven Texte Gras", 11, 1.251 },
	{ "KvnUrssaf.Moyen14", "Kaven Texte Moyen", 14, 1.251 },
	{ "KvnUrssaf.Moyen15", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnUrssaf.Mono12", "Kaven Texte Moyen", 12, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
end
polices()
hook.Add("OnScreenSizeChanged", "KvnUrssaf_Polices", function() polices() end)



function H.Largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

function H.Texte(texte, police, x, y, couleur, align)
	surface.SetFont(police)
	local l = surface.GetTextSize(texte)
	if align == 1 then x = x - l / 2 elseif align == 2 then x = x - l end
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(texte)
	return l
end


local cacheLettres = {}
local function lettres(t)
	local l = cacheLettres[t]
	if not l then
		l = {}
		for c in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = c end
		cacheLettres[t] = l
	end
	return l
end
function H.LargeurEspacee(texte, police, espace)
	surface.SetFont(police)
	local total, l = 0, lettres(texte)
	for i, c in ipairs(l) do total = total + surface.GetTextSize(c) + (i < #l and espace or 0) end
	return total
end
function H.TexteEspace(texte, police, x, y, couleur, espace, align)
	if align == 1 then x = x - H.LargeurEspacee(texte, police, espace) / 2
	elseif align == 2 then x = x - H.LargeurEspacee(texte, police, espace) end
	surface.SetFont(police)
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	for _, c in ipairs(lettres(texte)) do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + espace
	end
end


function H.Lignes(texte, police, largeur)
	surface.SetFont(police)
	local lignes, courante = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = courante == "" and mot or (courante .. " " .. mot)
		if surface.GetTextSize(essai) > largeur and courante ~= "" then
			lignes[#lignes + 1] = courante
			courante = mot
		else
			courante = essai
		end
	end
	if courante ~= "" then lignes[#lignes + 1] = courante end
	return lignes
end



function H.Boite(x, y, l, h, r, fond, lisere, epaisseur)
	if lisere then
		draw.RoundedBox(r, x, y, l, h, lisere)
		epaisseur = epaisseur or 2
		draw.RoundedBox(math.max(0, r - epaisseur), x + epaisseur, y + epaisseur, l - 2 * epaisseur, h - 2 * epaisseur, fond)
	else
		draw.RoundedBox(r, x, y, l, h, fond)
	end
end

function H.Ombre(x, y, l, h, r, force, decalage)
	force = force or 1
	decalage = decalage or H.S(10)
	for i = 1, 4 do
		local e = H.S(4) * i
		draw.RoundedBox(r + e, x - e, y - e + decalage, l + 2 * e, h + 2 * e, H.A(H.Contour, 26 * force / i))
	end
end

local disques = {}
function H.Disque(cx, cy, rayon, couleur)
	local cle = math.Round(cx) .. ":" .. math.Round(cy) .. ":" .. math.Round(rayon * 2)
	local poly = disques[cle]
	if not poly then
		poly = {}
		local n = math.Clamp(math.Round(rayon), 16, 64)
		for i = 0, n - 1 do
			local a = math.rad(i / n * 360)
			poly[#poly + 1] = { x = cx + math.cos(a) * rayon, y = cy + math.sin(a) * rayon }
		end
		disques[cle] = poly
		if table.Count(disques) > 300 then disques = {} end
	end
	draw.NoTexture()
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	surface.DrawPoly(poly)
end



local MAT, charge = {}, false
local function chargerIcones()
	charge = true
	local donnees = KvnUrssaf.IconesDonnees
	if not donnees then return end
	file.CreateDir("kvn_urssaf")
	for nom, b64 in pairs(donnees) do
		local chemin = "kvn_urssaf/icone_" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
end

function H.Icone(nom, x, y, l, h, couleur)
	if not charge then chargerIcones() end
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	if couleur then surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	else surface.SetDrawColor(255, 255, 255, 255) end
	surface.DrawTexturedRect(x, y, l, h)
end



function H.Sortie(t) t = math.Clamp(t, 0, 1) t = 1 - t return 1 - t * t * t end
function H.Rebond(t) t = math.Clamp(t, 0, 1) - 1 return 1 + 2.7 * t * t * t + 1.7 * t * t end
function H.Lisse(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

function H.Euros(n)
	if KvnUrssaf.Euros then return KvnUrssaf.Euros(n) end
	return tostring(math.floor(tonumber(n) or 0)) .. "\194\160$"
end

