-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/02-roles.lua
























KAVEN.Roles = KAVEN.Roles or {}

local R = KAVEN.Roles














local function grade(ordre, id, nom, couleur, badge, genre)
	return { ordre = ordre, id = id, nom = nom, couleur = couleur,
		badge = "kaven/grades/" .. badge .. ".png", genre = genre }
end

R.Grades = {
	fondateur   = grade(0,  "fondateur",   "Fondateur",        Color(255, 209, 102), "01-fondateur",        "staff"),
	responsable = grade(1,  "responsable", "Responsable Staff", Color(247, 162, 75), "02-responsable-staff", "staff"),
	sadmin      = grade(2,  "sadmin",      "Super-Admin",      Color(214, 59, 110),  "03-super-admin",      "staff"),
	admin       = grade(3,  "admin",       "Admin",            Color(240, 106, 90),  "04-admin",            "staff"),
	moderateur  = grade(4,  "moderateur",  "Modérateur",       Color(78, 168, 240),  "05-moderateur",       "staff"),
	modotest    = grade(5,  "modotest",    "Modérateur test",  Color(121, 184, 245), "06-moderateur-test",  "staff"),
	helper      = grade(6,  "helper",      "Helper",           Color(127, 232, 220), "07-helper",           "staff"),
	dev         = grade(7,  "dev",         "Développeur",      Color(34, 201, 190),  "08-developpeur",      "staff"),
	animateur   = grade(8,  "animateur",   "Animateur RP",     Color(244, 247, 243), "09-animateur-rp",     "staff"),
	vip         = grade(9,  "vip",         "VIP",              Color(183, 140, 242), "10-vip",              "vip"),
	booster     = grade(10, "booster",     "Booster",          Color(238, 141, 196), "11-booster",          "vip"),
	user        = grade(11, "user",        "Membre",           Color(181, 195, 200), "12-membre",           "joueur"),
	bot         = grade(12, "bot",         "Bot",              Color(143, 163, 170), "13-bot",              "joueur"),
}






R.Grades.superadmin = R.Grades.fondateur
R.Grades.membre = R.Grades.user





R.Grades["Chef-Animateur"] = grade(8, "Chef-Animateur", "Chef-Animateur", Color(244, 247, 243), "09-animateur-rp", "staff")







R.Grades.modoplus = grade(3.5, "modoplus", "Modérateur+", Color(58, 134, 245), "05-moderateur", "staff")





R.Grades.devassist = grade(5.5, "devassist", "Développeur Assistant", Color(95, 217, 168), "20-dev-assistant", "staff")
R.Grades.devassist.badgeChat = "data:g_dev_assistant"





R.Grades.gerant = grade(0.5, "gerant", "Gérant Serveur", Color(255, 46, 77), "21-gerant-serveur", "staff")
R.Grades.gerant.badgeChat = "data:g_gerant_serveur"







R.Grades.vip.palier = "vip"
R.Paliers = {
	["VIP"]         = R.Grades.vip,
	["VIP+"]        = grade(8.9, "vip_plus",    "VIP+",        Color(245, 195, 74),  "14-vip-plus", "vip"),
	["VIP Élite"]   = grade(8.8, "vip_elite",   "VIP Élite",   Color(227, 238, 244), "15-elite",    "vip"),
	["VIP Légende"] = grade(8.7, "vip_legende", "VIP Légende", Color(255, 211, 110), "16-legende",  "vip"),
}
R.Paliers["VIP+"].palier = "plus"
R.Paliers["VIP Élite"].palier = "elite"
R.Paliers["VIP Légende"].palier = "legende"





R.Paliers["Carte Gold"]    = grade(8.9, "carte_gold",    "Carte Gold",    Color(245, 195, 74),  "17-carte-gold",    "vip")
R.Paliers["Carte Platine"] = grade(8.8, "carte_platine", "Carte Platine", Color(227, 238, 244), "18-carte-platine", "vip")
R.Paliers["Carte Black"]   = grade(8.6, "carte_black",   "Carte Black",   Color(255, 211, 110), "19-carte-black",   "vip")
R.Paliers["Carte Gold"].palier = "gold"
R.Paliers["Carte Platine"].palier = "platine"
R.Paliers["Carte Black"].palier = "black"














local signales = {}
local cache = {}

local function inconnu(rang)
	if not signales[rang] then
		signales[rang] = true
		MsgC(Color(255, 209, 102), string.format(
			"[KAVEN] rang « %s » absent de KAVEN.Roles.Grades : affiche tel quel.\n" ..
			"        Ajoute-le dans commun/02-roles.lua pour lui donner un nom,\n" ..
			"        une couleur et un badge.\n", rang))
	end

	return {
		ordre = 8.5, id = rang, nom = rang, genre = "joueur",
		couleur = Color(181, 195, 200),
		badge = "kaven/grades/12-membre.png",
	}
end



function R.Grade(ply)
	if not IsValid(ply) then return R.Grades.user end

	local rang = ply.GetUserGroup and ply:GetUserGroup() or "user"
	if rang == "" then rang = "user" end

	local g = R.Grades[rang]





	if (g == R.Grades.user or g == R.Grades.booster or g == R.Grades.vip) and KAVEN.VIP and KAVEN.VIP.Actif(ply) then
		return R.Paliers[KAVEN.VIP.Palier and KAVEN.VIP.Palier(ply) or "VIP"] or R.Grades.vip
	end
	if g then return g end

	cache[rang] = cache[rang] or inconnu(rang)
	return cache[rang]
end



function R.EstStaff(ply)
	return R.Grade(ply).genre == "staff"
end











R.Categories = {
	["légal"]             = "legal",
	["police"]            = "police",
	["service public"]    = "service",
	["illégal"]           = "illegal",
	["vip"]               = "vip",

	["citizens"]          = "legal",
	["civil protection"]  = "police",
	["gangsters"]         = "illegal",
}


function R.Famille(ply)
	if not IsValid(ply) or not ply.getJobTable then return "legal" end

	local metier = ply:getJobTable()
	local categorie = metier and metier.category
	if not categorie then return "legal" end

	return R.Categories[string.lower(categorie)] or "legal"
end






function R.Metier(ply)
	if not IsValid(ply) then return "" end

	local nom = ply.getDarkRPVar and ply:getDarkRPVar("job")
	if nom and nom ~= "" then return nom end

	local metier = ply.getJobTable and ply:getJobTable()
	if metier and metier.name then return metier.name end

	return team.GetName(ply:Team()) or ""
end











local POLICE = { "polic", "civil protection", "gendarm", "swat", "crs", "brigade" }

function R.EnService(ply)



	if R.Famille(ply) ~= "police" then return false end

	local nom = string.lower(R.Metier(ply))
	for _, motif in ipairs(POLICE) do
		if string.find(nom, motif, 1, true) then return true end
	end

	return false
end

