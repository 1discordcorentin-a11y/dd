-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_armurerie.lua




















KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
KvnPolice.Armurerie = KvnPolice.Armurerie or {}
local AR = KvnPolice.Armurerie
local OP = KvnPolice.OP

OP.ARM_CHOISIR = 80
OP.ARM_MUNITIONS = 81
OP.ARM_GRENADES = 82
OP.ARM_FERMER = 83
OP.ARM_DEMANDER = 84
OP.ARM_OUVRIR = 230
OP.ARM_RETOUR = 231
OP.ARM_FERME = 232



AR.Classe = "custom_police_armory"
AR.Distance = 150
AR.Delais = { armes = 1.5, munitions = 4, grenades = 30, demander = 1, ouvrir = 1 }



AR.Vide = ""
AR.Emplacements = { "poing", "pm", "fusil" }
AR.NomsEmplacements = { poing = "Arme de poing", pm = "Pistolet-mitrailleur ou pompe", fusil = "Fusil" }
AR.CourtsEmplacements = { poing = "Poing", pm = "PM", fusil = "Fusil" }


AR.Themes = { policier = "gendarmerie", gipn = "raid", bac = "bac", commissaire = "commissaire" }
function AR.Theme(metier) return AR.Themes[metier] or "gendarmerie" end







AR.Catalogue = {
	arc9_go_usp = { nom = "USP-S", place = "poing", genre = "Pistolet" },
	arc9_go_fiveseven = { nom = "Five-seveN", place = "poing", genre = "Pistolet" },
	arc9_go_deagle = { nom = "Desert Eagle", place = "poing", genre = "Pistolet" },
	arc9_go_ump = { nom = "UMP-45", place = "pm", genre = "Pistolet-mitrailleur" },
	arc9_go_mp5sd = { nom = "MP5-SD", place = "pm", genre = "Pistolet-mitrailleur" },
	arc9_go_nova = { nom = "Nova", place = "pm", genre = "Fusil à pompe" },
	arc9_go_m3 = { nom = "M3", place = "pm", genre = "Fusil à pompe" },
	arc9_go_xm1014 = { nom = "XM1014", place = "pm", genre = "Fusil à pompe" },
	arc9_go_famas = { nom = "FAMAS", place = "fusil", genre = "Fusil d'assaut" },
	arc9_go_m4a4 = { nom = "M4A4", place = "fusil", genre = "Fusil d'assaut" },
	arc9_go_m4a1 = { nom = "M4A1-S", place = "fusil", genre = "Fusil d'assaut" },
	arc9_go_aug = { nom = "AUG", place = "fusil", genre = "Fusil d'assaut" },
	arc9_go_sg556 = { nom = "SG 553", place = "fusil", genre = "Fusil d'assaut" },
	arc9_go_awp = { nom = "AWP", place = "fusil", genre = "Fusil de précision" },
}




AR.Progression = {

	policier = { { "arc9_go_usp", 1 }, { "arc9_go_ump", 2 }, { "arc9_go_mp5sd", 3 }, { "arc9_go_nova", 4 },
		{ "arc9_go_famas", 5 }, { "arc9_go_m4a4", 6 }, { "arc9_go_fiveseven", 8 }, { "arc9_go_aug", 9 },
		{ "arc9_go_deagle", 9 }, { "arc9_go_m4a1", 10 } },
	assaut = { { "arc9_go_m4a1", 1 }, { "arc9_go_usp", 1 }, { "arc9_go_m4a4", 6 }, { "arc9_go_fiveseven", 8 } },
	tireur = { { "arc9_go_awp", 1 }, { "arc9_go_fiveseven", 1 } },
	brecheur = { { "arc9_go_m3", 1 }, { "arc9_go_usp", 1 }, { "arc9_go_xm1014", 6 } },
	medecin = { { "arc9_go_mp5sd", 1 }, { "arc9_go_usp", 1 } },
	commandement = { { "arc9_go_m4a1", 1 }, { "arc9_go_fiveseven", 1 } },
	bac = { { "arc9_go_usp", 1 }, { "arc9_go_fiveseven", 8 }, { "arc9_go_deagle", 9 } },
}


function AR.ProgressionDe(metier, branche)
	if metier == "gipn" and branche and AR.Progression[branche] then return AR.Progression[branche] end
	if metier == "bac" then return AR.Progression.bac end
	return AR.Progression.policier
end



function AR.ClasseReelle(classe)
	if not isstring(classe) or classe == "" then return classe end
	if KvnPolice.ClasseArme then
		local r = KvnPolice.ClasseArme(classe)
		if isstring(r) then return r end
	end
	local A = KAVEN and KAVEN.Armes
	local r = A and A.Remplacees and A.Remplacees[classe]
	return isstring(r) and r or classe
end

local function cfg() return KvnPolice.Config or {} end


function AR.NomArme(classe)
	local reelle = AR.ClasseReelle(classe)
	local noms = cfg().NomsArmes or {}
	local c = AR.Catalogue[reelle] or AR.Catalogue[classe]
	return noms[reelle] or (c and c.nom) or noms[classe] or classe
end

function AR.GenreArme(classe)
	local c = AR.Catalogue[AR.ClasseReelle(classe)] or AR.Catalogue[classe]
	return c and c.genre or ""
end


function AR.PlaceArme(classe)
	if not isstring(classe) then return nil end
	local e = cfg().EmplacementDe or {}
	local c = AR.Catalogue[classe] or AR.Catalogue[AR.ClasseReelle(classe)]
	return e[classe] or e[AR.ClasseReelle(classe)] or (c and c.place) or nil
end



function AR.CatalogueDe(metier, branche)
	local l = {}
	if KvnPolice.Catalogue then
		local ok, r = pcall(KvnPolice.Catalogue, metier, branche)
		if ok and istable(r) then
			for _, e in ipairs(r) do
				if isstring(e.classe) then
					l[#l + 1] = { classe = e.classe, place = e.emplacement or AR.PlaceArme(e.classe), grade = e.grade or 1, max = e.max }
				end
			end
			return l
		end
	end
	for _, e in ipairs(AR.ProgressionDe(metier, branche)) do
		local reelle = AR.ClasseReelle(e[1])
		l[#l + 1] = { classe = reelle, place = AR.PlaceArme(reelle), grade = metier == "commissaire" and 1 or e[2] }
	end
	return l
end









AR.Familles = {
	{ id = "lampe", grade = 1, nom = "Lampes tactiques", texte = "Rails et montages compris.",
		exemples = { "go_tac_laser_genras_flashight", "go_tac_laser_m3x" } },
	{ id = "point", grade = 2, nom = "Viseurs point rouge", texte = "Un point rouge, rien qui cache la vue.",
		exemples = { "csgo_optic_t1", "csgo_optic_trijicon", "csgo_optic_barska" } },
	{ id = "poignee", grade = 3, nom = "Poignées et crosses", texte = "L'arme bouge moins entre deux tirs.",
		exemples = { "go_grip_vertical_stubby", "go_grip_angled", "go_stock_moe" } },
	{ id = "holo", grade = 4, nom = "Viseurs holographiques", texte = "EOTech, Aimpoint, Kobra, C-More.",
		exemples = { "csgo_optic_eotech", "csgo_optic_compm4", "csgo_optic_kobra" } },
	{ id = "laser", grade = 5, nom = "Lasers", texte = "Le point du laser montre où part la balle.",
		exemples = { "go_tac_laser_peq", "go_tac_laser_genras_laser", "go_tac_laser_genpistol" } },
	{ id = "silencieux", grade = 6, nom = "Silencieux", texte = "Et les freins de bouche.",
		exemples = { "go_supp_m4", "go_supp_pbs01", "go_muzzle_ar15" } },
	{ id = "loupe", grade = 8, nom = "Viseurs avec loupe", texte = "Un viseur, et une loupe x2 qui bascule.",
		exemples = { "csgo_optic_2x_eotech", "csgo_optic_2x_aimpoint", "csgo_optic_2x_kobra" } },
	{ id = "lunette", grade = 9, nom = "Lunettes x3 et x4", texte = "ACOG, Specter, C79.",
		exemples = { "csgo_optic_acog_mount", "csgo_optic_specter", "csgo_optic_c79" } },
	{ id = "canon", grade = 9, nom = "Canons et chargeurs", texte = "Les pièces propres à chaque arme.",
		exemples = { "csgo_m4_barrel_long", "go_mag_extended", "csgo_p2000_slide_long" } },
	{ id = "tout", grade = 10, nom = "Tout le reste", texte = "Munitions, atouts et vue thermique.",
		exemples = { "csgo_ammo_subsonic", "csgo_perk_fastreload", "csgo_optic_nvis" } },
}
AR.FamilleParId = {}
for _, f in ipairs(AR.Familles) do AR.FamilleParId[f.id] = f end




local REGLES = {
	{ "lampe", { "^csgo_rail_", "_view%d*$", "_view_alt$", "^go_holdstyle" } },
	{ "lampe", { "flashl?ight", "^go_tac_laser_m3x$" } },
	{ "point", { "^csgo_optic_t1", "^csgo_optic_trijicon", "^csgo_optic_rmr", "^csgo_optic_acog_rmr", "^csgo_optic_barska$" } },
	{ "holo", { "^csgo_optic_eotech$", "^csgo_optic_compm4$", "^csgo_optic_kobra$", "^csgo_optic_cmore$",
		"^csgo_optic_okp$", "^csgo_optic_pkas$", "^csgo_optic_m21$", "^csgo_optic_mars$" } },
	{ "loupe", { "^csgo_optic_2x_" } },
	{ "lunette", { "^csgo_optic_acog", "^csgo_optic_specter$", "^csgo_optic_c79$" } },
	{ "poignee", { "^go_grip_", "^csgo_grip_", "stock", "_tube" } },
	{ "laser", { "^go_tac_laser", "laser" } },
	{ "silencieux", { "^go_supp_", "^go_muzzle_", "_supp", "silencer", "muzzle", "^csgo_deagle_s$", "^csgo_deagle_c" } },
	{ "canon", { "_barrel", "_slide", "_mag_", "_mag$", "^go_mag", "reciever", "receiver" } },
}

local familles = {}

function AR.FamilleDe(att)
	if not isstring(att) or att == "" then return nil end
	local f = familles[att]
	if f then return f end
	local nom = string.lower(att)
	for _, r in ipairs(REGLES) do
		for _, motif in ipairs(r[2]) do
			if string.find(nom, motif) then f = AR.FamilleParId[r[1]] break end
		end
		if f then break end
	end
	f = f or AR.FamilleParId.tout
	familles[att] = f
	return f
end

AR.GradeMax = 12





function AR.GradeAccessoires(ply)
	if SERVER then
		local s = IsValid(ply) and ply.KvnPolService
		if not s then return 0 end
		local ok, g = pcall(KvnPolice.GradeDe, ply)
		return ok and tonumber(g) or 1
	end
	if ply ~= LocalPlayer() then return 0 end
	local m = KvnPolice.Moi
	if not (m and m.service) then return 0 end
	return tonumber(m.grade) or 1
end



function AR.ArmeDeService(arme, ply)
	if not (IsValid(arme) and IsValid(ply)) then return false end
	if SERVER then return arme.KvnPolice == ply and ply.KvnPolService ~= nil end
	return arme:GetNW2Entity("KvnPolice") == ply
end

if SERVER then

	function AR.MarquerArmeService(w, ply)
		if IsValid(w) and IsValid(ply) and w:GetNW2Entity("KvnPolice") ~= ply then w:SetNW2Entity("KvnPolice", ply) end
	end
	KvnPolice.MarquerArmeService = AR.MarquerArmeService
end


function AR.AccessoireDeService(ply, att, arme)
	if not IsValid(ply) then return false end
	if arme == nil and ply.GetActiveWeapon then arme = ply:GetActiveWeapon() end
	if not AR.ArmeDeService(arme, ply) then return false end
	local A = KAVEN and KAVEN.Armes
	local info = A and A.Infos and A.Infos[att]
	if not info or info.interdit or info.cosmetique then return false end
	local f = AR.FamilleDe(att)
	return f ~= nil and AR.GradeAccessoires(ply) >= f.grade
end







function AR.EtatPolice(ply, att, arme)
	local origine = AR.EtatOrigine
	if not origine then return "libre" end
	local etat, prix = origine(ply, att, arme)
	if (etat == "achat" or etat == "vip") and AR.AccessoireDeService(ply, att, arme) then return "libre" end
	return etat, prix
end

function AR.BrancherAccessoires()
	local A = KAVEN and KAVEN.Armes
	if not (A and isfunction(A.Etat)) then return false end
	if A.Etat ~= AR.EtatPolice then
		AR.EtatOrigine = A.Etat
		A.Etat = AR.EtatPolice
	end
	return true
end


hook.Add("InitPostEntity", "KvnPolice_Armurerie_Accessoires", function() AR.BrancherAccessoires() end)
hook.Add("OnReloaded", "KvnPolice_Armurerie_Accessoires", function()
	timer.Simple(0, function() AR.BrancherAccessoires() end)
end)
AR.BrancherAccessoires()

