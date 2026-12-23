-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/40-perm.lua



















KAVEN.Perm = KAVEN.Perm or {}
local P = KAVEN.Perm



P.Noms = {
	beretta = "Beretta", usp = "USP-S", deagle = "Desert Eagle",
	mac10 = "MAC-10", mp9 = "MP9", mp7 = "MP7",
	sawedoff = "Sawed-Off", nova = "Nova", xm1014 = "XM1014",
	famas = "FAMAS", ak47 = "AK-47", m4a1 = "M4A1-S", m4a4 = "M4A4",
	scout = "Scout", awp = "AWP",
	os = "Massue en os", masse = "Masse d'armes", fourche = "Fourche", hachoir = "Hachoir",
	couteau_standard = "Couteau doré", couteau_flip = "Flip Knife Lore", couteau_baionnette = "Baïonnette Fade",
	couteau_papillon = "Butterfly Bright Water", couteau_karambit = "Karambit Fade",
	crochet = "Crochet rapide", digicode = "Keypad Cracker rapide",
	vape_fruitee = "Vapoteuse fruitée", vape_papillon = "Vapoteuse papillon",
	vape_americaine = "Vapoteuse américaine", vape_hallu = "Vapoteuse hallucinogène",
	emotes = "Emotes", pipi = "GMod Pee",
}


P.NomsSocle = { arc9_go_glock = "Glock-18", rust_rock = "Caillou" }




P.Ordre = {
	"ak47", "m4a1", "m4a4", "famas", "awp", "scout", "mp7", "mp9", "mac10",
	"xm1014", "nova", "sawedoff", "deagle", "usp", "beretta",
	"couteau_karambit", "couteau_papillon", "couteau_baionnette", "couteau_flip", "couteau_standard",
	"hachoir", "masse", "os", "fourche",
	"crochet", "digicode",
	"vape_fruitee", "vape_papillon", "vape_americaine", "vape_hallu",
	"emotes", "pipi",
}


function P.NomArme(classe)
	local n = KAVEN.Noms and KAVEN.Noms.Armes and KAVEN.Noms.Armes[classe]
	if n then return n[1] end
	local w = weapons.GetStored(classe)
	return (w and w.PrintName) or classe
end





function P.Articles(ply)
	local res = {}
	local V = KAVEN.VIP
	if not (V and V.Actif and IsValid(ply)) then return res end
	local actif, cadeaux = V.Actif(ply), V.Cadeaux(ply)
	local vus = {}
	if actif or next(cadeaux) ~= nil then
		local mois = actif and V.Liste(ply) or {}

		local socleVie = cadeaux.socle_vie == true
		if actif or socleVie then
			for _, classe in ipairs(V.SocleArmes or {}) do
				res[#res + 1] = { id = classe, classes = { classe }, vie = socleVie, nom = P.NomsSocle[classe] or P.NomArme(classe) }
			end
		end
		local function ajouter(id)
			if vus[id] or not (mois[id] or cadeaux[id]) then return end
			vus[id] = true
			local classes = V.Armes(id)
			if #classes == 0 then return end
			res[#res + 1] = { id = id, classes = classes, vie = cadeaux[id] == true, nom = P.Noms[id] or P.NomArme(classes[1]) }
		end
		for _, id in ipairs(P.Ordre) do ajouter(id) end
		for _, id in ipairs(V.Ordre or {}) do ajouter(id) end
	end



	local NV = KAVEN.Niveaux
	if NV and NV.ArmesPerm then
		for _, a in ipairs(NV.ArmesPerm(ply)) do
			if not vus[a.module] then
				vus[a.module] = true
				res[#res + 1] = { id = a.module, classes = { a.classe }, vie = true, niveau = a.niveau, nom = P.Noms[a.module] or a.nom }
			end
		end
	end
	return res
end


function P.Article(ply, id)
	for _, a in ipairs(P.Articles(ply)) do
		if a.id == id then return a end
	end
end


function P.Possede(ply, classe)
	for _, a in ipairs(P.Articles(ply)) do
		for _, c in ipairs(a.classes) do
			if c == classe then return true end
		end
	end
	return false
end


P.Rappel = "Faites !perm pour équiper ou ranger vos armes permanentes."



local N = KAVEN.Net


N.Declarer("kvn.perm.ouvrir", { cadence = 2 })


N.Declarer("kvn.perm.action", {
	cadence = 6,
	champs = {
		{ nom = "id", type = "chaine", max = 48, motif = "^[%w_]*$" },
		{ nom = "equiper", type = "booleen" },
		{ nom = "tout", type = "booleen" },
	},
})



N.Declarer("kvn.perm.liste", {
	champs = {
		{ nom = "liste", type = "chaine", max = 4000 },
		{ nom = "ouvrir", type = "booleen" },
		{ nom = "refus", type = "chaine", max = 120 },
	},
})


N.Declarer("kvn.perm.rappel", {})

