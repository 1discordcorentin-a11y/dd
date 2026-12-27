-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/marnal_aa_fixe/sh_config.lua
local A = MarnalFixedAA
A.Version = "2.1.0"
-- Argent de la logistique. false : niveau FreeLevel d'office, réparation et recharge gratuites pour tout le camp.
-- true : achats, entretien et réparation payants, réservés au gestionnaire de faction. Rien d'autre à changer.
A.Economy = false
A.FreeLevel = 1
A.Week = 604800
A.BoxHealth = 250
A.RepairFraction = .05
A.RepairTime = 30
A.HostilitySeconds = 120
A.Levels = {
	{
		price = 50000,
		weekly = 2500,
		count = 2,
		gap = 2.4,
		reload = 20,
		family = "gibka"
	},
	{
		price = 100000,
		weekly = 5000,
		count = 4,
		gap = 1.8,
		reload = 18,
		family = "gibka"
	},
	{
		price = 180000,
		weekly = 9000,
		count = 8,
		gap = 1.2,
		reload = 16,
		family = "gibka"
	},
	{
		price = 300000,
		weekly = 15000,
		count = 1,
		gap = 1.0,
		reload = 10,
		family = "heavy"
	},
	{
		price = 450000,
		weekly = 22500,
		count = 2,
		gap = .85,
		reload = 8,
		family = "heavy"
	},
	{
		price = 650000,
		weekly = 32500,
		count = 3,
		gap = .7,
		reload = 6,
		family = "heavy"
	},
	{
		price = 900000,
		weekly = 45000,
		count = 4,
		gap = .55,
		reload = 4,
		family = "heavy"
	},
}

local anchors = {
	fr_base = {
		name = "Base française",
		faction = "france",
		pos = Vector(13748.132812, 11327.815430, 490.03125),
		ang = Angle(0, 180, 0),
		box = Vector(13546.1182, 11649.5312, 342.4872),
		boxAng = Angle(0, 90, 0),
		mins = Vector(6500, 7000, -1024),
		maxs = Vector(15500, 16000, 7000)
	},
	ru_base = {
		name = "Base russe",
		faction = "russie",
		pos = Vector(-13030.528320, -11439.877930, 474.03125),
		ang = Angle(0, 0, 0),
		box = Vector(-12769.5322, -11737.5312, 327.2214),
		boxAng = Angle(0, -90, 0),
		mins = Vector(-15200, -15800, -1024),
		maxs = Vector(-6200, -6800, 7000)
	},
}

-- Clé sans numéro de version : la V3 et la V4 de Highland gardent les mêmes sites et les mêmes données.
A.Sites = {
	rp_highland_marnalrp = anchors
}

function A.Map()
	return (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)()
end

function A.RepairPrice(r)
	return A.Economy and math.ceil(r.price * A.RepairFraction) or 0
end

function A.Family(site, level)
	local t = A.Levels[level]
	if not t then return end
	return t.family == "heavy" and (site.faction == "france" and "hawk" or "s125") or t.family
end

-- Les modèles sont déjà chez les joueurs, page Workshop « Interfaces » (3854071909), sous le chemin du pack.
function A.Asset(name)
	local path = "models/marnal_aa/" .. name .. ".mdl"
	return MarnalPackChemins and MarnalPackChemins.Model(path) or path
end

-- Boîtier refait le 26/12/2026 (sources dans outils/coffret_aa). Tant que sa page n'est pas en ligne, l'ancien reste en place.
local boxes = {
	control_box = "models/marnal/equipements/aa/coffret_aa.mdl",
	control_door = "models/marnal/equipements/aa/coffret_aa_porte.mdl"
}

function A.BoxModel(name)
	return util.IsValidModel(boxes.control_box) and util.IsValidModel(boxes.control_door) and boxes[name] or A.Asset(name)
end

function A.Model(site, level)
	local t = A.Levels[level]
	if not t then return end
	return A.Asset(A.Family(site, level) .. "_" .. t.count)
end

function A.Enemy(a, b)
	if not a or not b or a == b then return false end
	if ParadoxMRP then
		if not ParadoxMRP.GetFaction then return false end
		local left, right = ParadoxMRP.GetFaction(a), ParadoxMRP.GetFaction(b)
		if not left or not right or not left.coalition or not right.coalition then return false end
		if ParadoxMRP.AreFactionsHostile then return ParadoxMRP.AreFactionsHostile(a, b) == true end
		return left.coalition ~= right.coalition
	end
	return (a == "france" and b == "russie") or (a == "russie" and b == "france")
end

