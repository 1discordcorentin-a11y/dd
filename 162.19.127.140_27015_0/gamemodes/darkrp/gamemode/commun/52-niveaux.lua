-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/52-niveaux.lua







































KAVEN.Niveaux = KAVEN.Niveaux or {}
local NV = KAVEN.Niveaux

KAVEN.XP = KAVEN.XP or {}
local X = KAVEN.XP

NV.NW_PRIS = "kvn_niv_pris"
NV.NW_CADRE = "kvn_niv_cadre"









NV.Raretes = {


	couteau = { nom = "Extraordinaire", couleur = Color(228, 174, 57) },
	vape = { nom = "Exclusive", couleur = Color(63, 214, 198) },
	cadre = { nom = "Cadre", couleur = Color(244, 247, 243) },
}



NV.Cadres = {
	{ id = "bronze", nom = "Cadre bronze", couleur = Color(205, 127, 72) },
	{ id = "argent", nom = "Cadre argent", couleur = Color(200, 214, 222) },
	{ id = "or", nom = "Cadre or", couleur = Color(255, 209, 102) },
	{ id = "diamant", nom = "Cadre diamant", couleur = Color(143, 232, 255) },
}













NV.Paliers = {
	{ niveau = 5, objets = {
		{ genre = "skin", arme = "arc9_go_usp", att = "moka_csgo_skin_usp_cyrex", nom = "Cyrex", nomEn = "Cyrex" },
	} },
	{ niveau = 10, objets = {
		{ genre = "skin", arme = "arc9_go_glock", att = "moka_csgo_skin_glock_liquescent", nom = "Élémentaire d'eau", nomEn = "Water Elemental" },
		{ genre = "cadre", cadre = 1 },
	} },
	{ niveau = 15, objets = {
		{ genre = "skin", arme = "arc9_go_ak47", att = "moka_csgo_skin_ak47_point_disarray", nom = "Complexe géométrique", nomEn = "Point Disarray" },
	} },
	{ niveau = 20, objets = {
		{ genre = "vape", classe = "weapon_vape_juicy", module = "vape_fruitee" },
	} },
	{ niveau = 25, objets = {
		{ genre = "vape", classe = "weapon_vape_american", module = "vape_americaine" },
		{ genre = "cadre", cadre = 2 },
	} },
	{ niveau = 30, objets = {
		{ genre = "couteau", classe = "csgo_default_t_golden", module = "couteau_standard" },
		{ genre = "vape", classe = "weapon_vape_butterfly", module = "vape_papillon" },
	} },
	{ niveau = 35, objets = {
		{ genre = "couteau", classe = "csgo_flip_lore", module = "couteau_flip" },
		{ genre = "vape", classe = "weapon_vape_hallucinogenic", module = "vape_hallu" },
	} },
	{ niveau = 40, objets = {
		{ genre = "couteau", classe = "csgo_bayonet_fade", module = "couteau_baionnette" },
		{ genre = "cadre", cadre = 3 },
	} },
	{ niveau = 45, objets = {
		{ genre = "couteau", classe = "csgo_butterfly_bright_water", module = "couteau_papillon" },
	} },
	{ niveau = 50, objets = {
		{ genre = "couteau", classe = "csgo_karambit_fade", module = "couteau_karambit" },
		{ genre = "cadre", cadre = 4 },
	} },
	{ niveau = 55, objets = {
		{ genre = "skin", arme = "arc9_go_glock", att = "moka_csgo_skin_glock_warmaiden", nom = "Franc-tireuse", nomEn = "Bullet Queen" },
	} },
	{ niveau = 60, objets = {
		{ genre = "skin", arme = "arc9_go_usp", att = "moka_csgo_skin_usp_kill_confirmed", nom = "Victime confirmée", nomEn = "Kill Confirmed" },
	} },
	{ niveau = 65, objets = {
		{ genre = "skin", arme = "arc9_go_deagle", att = "moka_csgo_skin_deagle_printstream", nom = "Iconographie", nomEn = "Printstream" },
	} },
	{ niveau = 70, objets = {
		{ genre = "skin", arme = "arc9_go_m4a1", att = "moka_csgo_skin_m4a1_hyper_beast", nom = "Hyper Beast", nomEn = "Hyper Beast" },
	} },
	{ niveau = 75, objets = {
		{ genre = "skin", arme = "arc9_go_awp", att = "moka_csgo_skin_awp_zone9", nom = "Asiimov", nomEn = "Asiimov" },
	} },
	{ niveau = 80, objets = {
		{ genre = "skin", arme = "arc9_go_ak47", att = "moka_csgo_skin_ak47_gold_arabesque", nom = "Arabesque dorée", nomEn = "Gold Arabesque" },
	} },
	{ niveau = 85, objets = {
		{ genre = "skin", arme = "arc9_go_ak47", att = "moka_csgo_skin_ak47_fireserpent", nom = "Serpent de feu", nomEn = "Fire Serpent" },
	} },
	{ niveau = 90, objets = {
		{ genre = "skin", arme = "arc9_go_awp", att = "moka_csgo_skin_awp_medusa", nom = "Méduse", nomEn = "Medusa" },
	} },
	{ niveau = 95, objets = {
		{ genre = "skin", arme = "arc9_go_awp", att = "moka_csgo_skin_awp_dragon", nom = "Traditions des dragons", nomEn = "Dragon Lore" },
	} },
}


NV.NomsArmes = {
	arc9_go_usp = "USP-S", arc9_go_glock = "Glock-18", arc9_go_ak47 = "AK-47",
	arc9_go_deagle = "Desert Eagle", arc9_go_m4a1 = "M4A1-S", arc9_go_awp = "AWP",
}


NV.Rang = {}
NV.SkinRang = {}
NV.ArmeRang = {}
for i, p in ipairs(NV.Paliers) do


	assert(p.niveau == i * 5, "NV.Paliers : un palier tous les 5 niveaux, dans l'ordre (le bit d'un palier est son rang)")
	NV.Rang[p.niveau] = i
	for _, o in ipairs(p.objets) do
		if o.genre == "skin" then NV.SkinRang[o.att] = i end
		if o.classe then NV.ArmeRang[o.classe] = i end
	end
end




function NV.Nom(o)
	if o.genre == "skin" then return (NV.NomsArmes[o.arme] or o.arme) .. " | " .. o.nom end
	if o.genre == "cadre" then return NV.Cadres[o.cadre] and NV.Cadres[o.cadre].nom or "Cadre" end
	local P = KAVEN.Perm
	return (P and P.Noms and P.Noms[o.module]) or o.classe
end



function NV.Rarete(o)
	if o.genre == "skin" then
		local C = KAVEN.Caisses
		local id = C and C.IdDe and C.IdDe(o.att)
		local s = id and C.Skins and C.Skins[id]
		local p = s and C.Palier and C.Palier[s.palier or ""]
		if p then return { nom = p.nom, couleur = p.couleur, palier = p.id } end

		return { nom = "Skin", couleur = Color(143, 169, 176) }
	end
	return NV.Raretes[o.genre] or NV.Raretes.cadre
end




function NV.Pris(ply)
	if not IsValid(ply) then return 0 end
	return ply:GetNW2Int(NV.NW_PRIS, 0)
end


function NV.EstPris(ply, rang)
	if not rang then return false end
	return bit.band(NV.Pris(ply), bit.lshift(1, rang - 1)) ~= 0
end


function NV.Niveau(ply)
	if not (IsValid(ply) and ply.getDarkRPVar) then return 0 end
	return tonumber(ply:getDarkRPVar("level")) or 0
end


function NV.Atteint(ply, rang)
	local p = NV.Paliers[rang]
	return p ~= nil and NV.Niveau(ply) >= p.niveau
end


function NV.ARecuperer(ply)
	local liste = {}
	for i in ipairs(NV.Paliers) do
		if NV.Atteint(ply, i) and not NV.EstPris(ply, i) then liste[#liste + 1] = i end
	end
	return liste
end


function NV.SkinPossede(ply, att)
	local rang = NV.SkinRang[att]
	return rang ~= nil and NV.EstPris(ply, rang)
end


function NV.ArmePossedee(ply, classe)
	local rang = NV.ArmeRang[classe]
	return rang ~= nil and NV.EstPris(ply, rang)
end



function NV.ArmesPerm(ply)
	local res = {}
	for i, p in ipairs(NV.Paliers) do
		if NV.EstPris(ply, i) then
			for _, o in ipairs(p.objets) do
				if o.classe then res[#res + 1] = { classe = o.classe, module = o.module, niveau = p.niveau, nom = NV.Nom(o) } end
			end
		end
	end
	return res
end


function NV.MeilleurCadre(ply)
	local meilleur = 0
	for i, p in ipairs(NV.Paliers) do
		if NV.EstPris(ply, i) then
			for _, o in ipairs(p.objets) do
				if o.genre == "cadre" and o.cadre > meilleur then meilleur = o.cadre end
			end
		end
	end
	return meilleur
end


function NV.Cadre(ply)
	local choix = IsValid(ply) and ply:GetNW2Int(NV.NW_CADRE, -1) or -1
	local meilleur = NV.MeilleurCadre(ply)
	if choix >= 0 and choix <= meilleur then return choix end
	return meilleur
end












X.Plus30Jusque = 10
X.Plus30 = 1.3

local function brut(n)
	local cfg = LevelSystemConfiguration
	local mult = (istable(cfg) and tonumber(cfg.XPMult)) or 1
	return (10 + n * (n + 1) * 90) * mult
end


function X.Seuil(niveau)
	local n = math.max(1, math.floor(tonumber(niveau) or 1))
	if n < X.Plus30Jusque then return math.Round(brut(n) * X.Plus30) end
	return math.Round(math.max(brut(n), brut(X.Plus30Jusque - 1) * X.Plus30))
end






function X.PoserSeuil()
	local meta = FindMetaTable("Player")
	if not meta then return end
	meta.getMaxXP = function(self) return X.Seuil(self.getDarkRPVar and self:getDarkRPVar("level") or 1) end
end
X.PoserSeuil()
hook.Add("InitPostEntity", "kaven_niveaux_seuil", function() X.PoserSeuil() end)
hook.Add("OnReloaded", "kaven_niveaux_seuil", function() X.PoserSeuil() end)



local N = KAVEN.Net


N.Declarer("kvn.niv.prendre", {
	cadence = 4,
	champs = {
		{ nom = "niveau", type = "entier", min = 5, max = 95 },
	},
})


N.Declarer("kvn.niv.tout", { cadence = 1 })


N.Declarer("kvn.niv.cadre", {
	cadence = 2,
	champs = {
		{ nom = "cadre", type = "entier", min = 0, max = 4 },
	},
})



N.Declarer("kvn.niv.recu", {
	champs = {
		{ nom = "niveaux", type = "chaine", max = 80 },
		{ nom = "refus", type = "chaine", max = 120 },
	},
})




N.Declarer("kvn.niv.atteint", {
	champs = {
		{ nom = "niveau", type = "entier", min = 0, max = 99 },
		{ nom = "attente", type = "entier", min = 0, max = 19 },
		{ nom = "arrivee", type = "booleen" },
		{ nom = "nouveau", type = "booleen" },
	},
})




N.Declarer("kvn.niv.annonce", {
	champs = {
		{ nom = "nom", type = "chaine", max = 40 },
		{ nom = "niveau", type = "entier", min = 5, max = 95 },
	},
})


NV.AnnonceDes = 30

