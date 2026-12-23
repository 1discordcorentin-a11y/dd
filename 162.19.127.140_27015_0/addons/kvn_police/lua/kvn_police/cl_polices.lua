-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_polices.lua











if SERVER then return end

KvnPolice = KvnPolice or {}
KvnPolice.Hud = KvnPolice.Hud or {}
local H = KvnPolice.Hud



local FAMILLES = {
	titre = { nom = "Kaven Titre",       cellule = 1.1450, asc = 0.8472, normale = 1.1450, replis = { "Trebuchet MS", "Verdana", "Tahoma" } },
	texte = { nom = "Kaven Texte",       cellule = 1.2510, asc = 0.7986, normale = 1.2100, replis = { "Segoe UI", "Tahoma", "Arial" } },
	moyen = { nom = "Kaven Texte Moyen", cellule = 1.2510, asc = 0.7986, normale = 1.2100, replis = { "Segoe UI", "Tahoma", "Arial" } },
	fort  = { nom = "Kaven Texte Fort",  cellule = 1.2510, asc = 0.7986, normale = 1.2100, replis = { "Segoe UI Semibold", "Segoe UI", "Tahoma" } },
	gras  = { nom = "Kaven Texte Gras",  cellule = 1.2510, asc = 0.7986, normale = 1.2100, replis = { "Segoe UI Bold", "Segoe UI", "Tahoma" } },
}
H.Familles = FAMILLES


local function familleReelle(f)
	local P = KAVEN and KAVEN.Polices
	if P and istable(P.Absentes) then
		for _, a in ipairs(P.Absentes) do
			if a == f.nom then return f.replis[1] end
		end
	end
	return f.nom
end


local function facteur(f)
	local P = KAVEN and KAVEN.Polices
	local v = P and P.Facteurs and P.Facteurs[f.nom]
	if isnumber(v) and v > 0.5 and v < 3 then return v end
	if not f.facteur then
		local temoin = "KvnPolice.Etalon." .. f.nom
		surface.CreateFont(temoin, { font = familleReelle(f), size = 100, weight = 400, antialias = true, extended = true })
		local h = draw.GetFontHeight(temoin)
		f.facteur = (isnumber(h) and h > 0) and (100 * f.cellule / h) or f.cellule
	end
	return f.facteur
end

local cache = {}
local mesures = {}


function H.Police(style, taille)
	local f = FAMILLES[style] or FAMILLES.moyen
	local size = math.max(6, math.floor(taille * facteur(f) + 0.5))
	local parStyle = cache[style]
	if not parStyle then parStyle = {} cache[style] = parStyle end
	local nom = parStyle[size]
	if nom then return nom end
	nom = "KvnPolice." .. style .. "." .. size
	surface.CreateFont(nom, { font = familleReelle(f), size = size, weight = 400, antialias = true, extended = true })
	local cellule = draw.GetFontHeight(nom)
	if not isnumber(cellule) or cellule <= 0 then cellule = size end
	mesures[nom] = { cellule = cellule, asc = f.asc * cellule, style = style }
	parStyle[size] = nom
	return nom
end


function H.Metrique(nom)
	return mesures[nom]
end



function H.LigneDeBase(style, taille, ligne)
	local f = FAMILLES[style] or FAMILLES.moyen
	local normale = f.normale * taille
	return ((ligne or normale) - normale) / 2 + f.asc * f.cellule * taille
end


function H.Normale(style, taille)
	local f = FAMILLES[style] or FAMILLES.moyen
	return f.normale * taille
end


function H.ViderPolices()
	cache = {}
	mesures = {}
end


local PRECHAUFFE = {
	{ "titre", 14 }, { "titre", 15 }, { "titre", 16 }, { "titre", 30 }, { "titre", 31 }, { "titre", 64 },
	{ "gras", 14 }, { "gras", 15 }, { "gras", 16 }, { "gras", 20 }, { "moyen", 13 }, { "moyen", 15 }, { "moyen", 15.5 },
	{ "fort", 13.5 }, { "fort", 14 }, { "fort", 15.5 },
}
function H.PrechaufferPolices()
	local k = math.min(ScrW() / 1920, ScrH() / 1080)
	for _, p in ipairs(PRECHAUFFE) do
		H.Police(p[1], p[2] * 4)
		H.Police(p[1], p[2] * k * 4)
	end
end

hook.Add("OnScreenSizeChanged", "KvnPolice_Polices", function()
	H.ViderPolices()
	if H.ViderSprites then H.ViderSprites() end
end)
hook.Add("InitPostEntity", "KvnPolice_Polices", function()
	timer.Simple(2, function() H.PrechaufferPolices() end)
end)

