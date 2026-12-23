-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/14-vip.lua








































KAVEN.VIP = KAVEN.VIP or {}
local V = KAVEN.VIP

V.NW = "kvn_vip"





V.NW_SIMULE = "kvn_vip_simule"




V.NW_CARTE_VUE = "kvn_vip_carte_vue"





V.NW_CADEAUX = "kvn_vip_cadeaux"







V.NW_COLLECTION = "kvn_vie_n"


V.SocleArmes = { "arc9_go_glock", "rust_rock" }




V.DansLeSocle = { farm = true, places = true }







V.Modules = {

	beretta      = { arme = "arc9_go_elite_single", illegal = true },
	usp          = { arme = "arc9_go_usp",     illegal = true },
	deagle       = { arme = "arc9_go_deagle",  illegal = true },
	mac10        = { arme = "arc9_go_mac10",   illegal = true },
	sawedoff     = { arme = "arc9_go_sawedoff", illegal = true },
	mp9          = { arme = "arc9_go_mp9",     illegal = true },
	nova         = { arme = "arc9_go_nova",    illegal = true },
	mp7          = { arme = "arc9_go_mp7",     illegal = true },
	xm1014       = { arme = "arc9_go_xm1014",  illegal = true },
	famas        = { arme = "arc9_go_famas",   illegal = true },
	ak47         = { arme = "arc9_go_ak47",    illegal = true },
	m4a1         = { arme = "arc9_go_m4a1",    illegal = true },


	m4a4         = { arme = "arc9_go_m4a4",    illegal = true },
	scout        = { arme = "arc9_go_scout",   illegal = true },
	awp          = { arme = "arc9_go_awp",     illegal = true },




	os                 = { arme = "rust_bone_club",          illegal = true },
	masse              = { arme = "rust_mace",               illegal = true },
	fourche            = { arme = "rust_pitchfork",          illegal = true },
	hachoir            = { arme = "rust_salvaged_cleaver",   illegal = true },
	couteau_standard   = { arme = "csgo_default_t_golden",   illegal = true },
	couteau_flip       = { arme = "csgo_flip_lore",          illegal = true },
	couteau_baionnette = { arme = "csgo_bayonet_fade",       illegal = true },
	couteau_papillon   = { arme = "csgo_butterfly_bright_water", illegal = true },
	couteau_karambit   = { arme = "csgo_karambit_fade",      illegal = true },

	gilet_leger  = { armure = 100 },
	gilet_moyen  = { armure = 150 },
	gilet_lourd  = { armure = 250 },

	crochet      = { arme = "dsr_lockpick",   illegal = true },
	digicode     = { arme = "keypad_cracker", illegal = true },


	hacker       = {},
	faussaire    = {},
	urssaf       = {},


	places       = {},

	socle_vie    = {},






	pack_builder = {},



	munitions_infinies = {},



	familles     = {},




	voiture_kart     = { voiture = "electric_gokart" },
	voiture_m3       = { voiture = "bmw_m3_g80" },
	voiture_rs6      = { voiture = "crsk_audi_rs6_milltek" },
	voiture_bentayga = {},
	voiture_gt2rs    = { voiture = "gt2rs" },
	voiture_urus     = { voiture = "urus_mansory" },
	voiture_brabus   = { voiture = "brabus_rocket_900" },
	voiture_675lt    = { voiture = "r4_675" },
	voiture_f40      = {},
	voiture_svj      = { voiture = "svj_63" },
	voiture_lykan    = {},
	voiture_bugatti  = { voiture = "bugatti_chiron_mansory_centuria" },




	voiture_gn_m5    = { voiture = "kvn_gn_m5" },




	farm         = {},


	skins        = {},
	accessoires  = {},



	viseur_barska = {}, viseur_cmore = {}, viseur_kobra = {}, viseur_okp7 = {}, viseur_eotech = {},
	viseur_kobra_x2 = {}, viseur_okp7_x2 = {}, viseur_eotech_x2 = {},






	skin_gn_usp = {}, skin_gn_ump = {}, skin_gn_mp5sd = {}, skin_gn_nova = {}, skin_gn_famas = {},
	skin_gn_m4a4 = {}, skin_gn_fiveseven = {}, skin_gn_aug = {}, skin_gn_deagle = {}, skin_gn_m4a1 = {},
	skin_gign_usp = {}, skin_gign_m4a1 = {}, skin_gign_m4a4 = {}, skin_gign_awp = {}, skin_gign_fiveseven = {},
	skin_gign_m3 = {}, skin_gign_xm1014 = {}, skin_gign_mp5sd = {},


	vape_fruitee     = { arme = "weapon_vape_juicy" },
	vape_papillon    = { arme = "weapon_vape_butterfly" },
	vape_americaine  = { arme = "weapon_vape_american" },
	vape_hallu       = { arme = "weapon_vape_hallucinogenic" },





	emotes = { arme = { "dab", "facepunch", "flip", "frontflip", "middlefinger", "salute" }, exclusif = true },
	pipi   = { arme = "weapon_gpee", exclusif = true },



	argent_1m = {}, argent_3m = {}, argent_5m = {}, argent_10m = {}, argent_20m = {},





	carte_gold = {}, carte_platine = {}, carte_black = {},
}












V.Ordre = {}
for id in pairs(V.Modules) do V.Ordre[#V.Ordre + 1] = id end
table.sort(V.Ordre)
V.Rang = {}
for i, id in ipairs(V.Ordre) do V.Rang[id] = i end


function V.Encoder(liste)
	local bits = {}
	for _, id in ipairs(liste or {}) do
		local r = V.Rang[id]
		if r then bits[r] = true end
	end
	local hex = {}
	for debut = 1, #V.Ordre, 4 do
		local n = 0
		for j = 0, 3 do
			if bits[debut + j] then n = n + 2 ^ j end
		end
		hex[#hex + 1] = string.format("%x", n)
	end
	return "v1:" .. table.concat(hex)
end


function V.Decoder(s)
	local t = {}
	if not isstring(s) or s == "" or s == "aucun" then return t end
	local hex = string.match(s, "^v1:(%x*)$")
	if not hex then
		for id in string.gmatch(s, "[^,]+") do t[id] = true end
		return t
	end
	for k = 1, #hex do
		local n = tonumber(string.sub(hex, k, k), 16) or 0
		for j = 0, 3 do
			if n % 2 == 1 then
				local id = V.Ordre[(k - 1) * 4 + j + 1]
				if id then t[id] = true end
			end
			n = math.floor(n / 2)
		end
	end
	t.socle = true
	return t
end







V.PropsSansVIP = 50
V.PropsVIP = 80
V.PropsBuilder = 200


function V.Armes(id)
	local m = V.Modules[id]
	if not (m and m.arme) then return {} end
	return istable(m.arme) and m.arme or { m.arme }
end


V.Exclusives = {}
for id, m in pairs(V.Modules) do
	if m.exclusif then
		for _, classe in ipairs(V.Armes(id)) do V.Exclusives[classe] = id end
	end
end





local function groupe(ply)
	if V.GroupeReel then return V.GroupeReel(ply) end
	return ply.GetUserGroup and ply:GetUserGroup() or "user"
end


function V.Simule(ply)
	return IsValid(ply) and ply:GetNWString(V.NW_SIMULE, "") ~= ""
end



V.GradesTout = { vip = true, gerant = true, responsable = true }

function V.Tout(ply)
	if not IsValid(ply) then return false end
	if V.Simule(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	return V.GradesTout[groupe(ply)] == true
end


function V.Liste(ply)
	local t = {}
	if not IsValid(ply) then return t end
	local s = V.Simule(ply) and ply:GetNWString(V.NW_SIMULE, "") or ply:GetNWString(V.NW, "")
	return V.Decoder(s)
end


function V.Actif(ply)
	if not IsValid(ply) then return false end
	if V.Simule(ply) then return ply:GetNWString(V.NW_SIMULE, "") ~= "aucun" end
	return ply:GetNWString(V.NW, "") ~= ""
end


function V.Socle(ply)
	if V.Simule(ply) then return V.Actif(ply) end
	return V.Actif(ply) or V.Tout(ply) or (IsValid(ply) and groupe(ply) == "booster") or V.SocleAVie(ply)
end


function V.Euros(c)
	return (string.gsub(string.format("%.2f", (tonumber(c) or 0) / 100), "%.", ",")) .. " €"
end




function V.SousVie()
	return "clique ou F7"
end


function V.SocleAVie(ply)
	if not IsValid(ply) or V.Simule(ply) then return false end
	return V.Decoder(ply:GetNWString(V.NW_CADEAUX, "")).socle_vie == true
end



function V.Cadeaux(ply)
	if not IsValid(ply) or V.Simule(ply) then return {} end
	local t = V.Decoder(ply:GetNWString(V.NW_CADEAUX, ""))
	t.socle = nil
	return t
end





V.HorsTout = { munitions_infinies = true, voiture_gn_m5 = true }





V.ModulesParGrade = { sadmin = { accessoires = true }, responsable = { accessoires = true } }


function V.A(ply, id)
	if V.Tout(ply) and (not V.HorsTout[id] or ply:IsSuperAdmin()) then return true end
	if V.DansLeSocle[id] and V.Socle(ply) then return true end
	if IsValid(ply) and not V.Simule(ply) then
		local parGrade = V.ModulesParGrade[groupe(ply)]
		if parGrade and parGrade[id] then return true end
	end
	return V.Liste(ply)[id] == true or V.Cadeaux(ply)[id] == true
end








V.MetiersModules = {

	["Hacker"] = "hacker",


	["Tueur à gages"] = "faussaire",
	["URSSAF"] = "urssaf",
}




V.ModulesParCarte = { urssaf = true }








V.URSSAF_CANDIDATURE = "Le métier URSSAF est sur candidature : il y a eu trop d'abus. Fais ta demande sur le Discord (discord.gg/kavenrp)."


function V.UrssafCandidature(ply)
	if not IsValid(ply) or V.MetierVIP(ply, "URSSAF") then return false end
	local c = V.Carte(ply)
	local min = V.CarteDuModule and V.CarteDuModule.urssaf or "carte_black"
	return c ~= nil and V.Cartes[c] ~= nil and V.Cartes[min] ~= nil and V.Cartes[c].rang < V.Cartes[min].rang
end


function V.MetierVIP(ply, nom)
	local id = V.MetiersModules[nom]
	if id and V.ModulesParCarte[id] then
		return V.Tout(ply) or V.Cadeaux(ply)[id] == true or V.CarteDonne(ply, id)
	end
	if id then return V.A(ply, id) or V.CarteDonne(ply, id) end
	return V.Socle(ply)
end



function V.CarteDonne(ply, id)
	local carte = V.Carte(ply)
	local min = V.CarteDuModule and V.CarteDuModule[id]
	return carte ~= nil and min ~= nil and V.Cartes[min] ~= nil and V.Cartes[carte].rang >= V.Cartes[min].rang
end















local EXCLUES = { police = true, gouvernement = true, famille = true }

function V.PoserPlaces()
	for _, metier in ipairs(RPExtraTeams or {}) do
		local famille = KAVEN.Roles and KAVEN.Roles.Categories[string.lower(metier.category or "")]
		if not metier.kvn_maxNormal and (metier.max or 0) > 0 and not EXCLUES[famille]
			and not EXCLUES[string.lower(metier.category or "")] then
			metier.kvn_maxNormal = metier.max
			metier.max = metier.max + 1
		end
	end
end
hook.Add("InitPostEntity", "kaven_vip_places", V.PoserPlaces)

if GAMEMODE then V.PoserPlaces() end

V.PlaceMessage = "Complet : la dernière place est réservée aux VIP."


function V.PlaceRefusee(ply, equipe)
	local metier = RPExtraTeams and RPExtraTeams[equipe]
	if not (metier and metier.kvn_maxNormal) or ply:Team() == equipe then return false end
	return team.NumPlayers(equipe) >= metier.kvn_maxNormal and not V.A(ply, "places")
end





if CLIENT then
	hook.Add("playerCanChangeTeam", "kaven_vip_places", function(ply, equipe)
		if V.PlaceRefusee(ply, equipe) then return false, V.PlaceMessage end
	end)
end












function V.Depense(ply)
	local prix, total = V.Prix or {}, 0
	for id in pairs(V.Liste(ply)) do total = total + (prix[id] or 0) end
	return total
end


local paliers = setmetatable({}, { __mode = "k" })






function V.CarteEquivalente(depense)
	local choix
	for id, c in pairs(V.Cartes) do
		if c.prix <= depense and (not choix or c.prix > V.Cartes[choix].prix) then choix = id end
	end
	return choix or "carte_gold"
end





function V.Palier(ply)
	if not V.Actif(ply) then return nil end
	local vue = V.Simule(ply) and "" or ply:GetNWString(V.NW_CARTE_VUE, "")
	local cle = ply:GetNWString(V.NW, "") .. "|" .. ply:GetNWString(V.NW_SIMULE, "") .. "|" .. vue
	local c = paliers[ply]
	if c and c[1] == cle then return c[2] end

	local carte = V.CarteDeListe(V.Liste(ply))
	if carte then
		paliers[ply] = { cle, V.Cartes[carte].nom }
		return V.Cartes[carte].nom
	end


	local nom = V.Cartes[vue] and V.Cartes[vue].nom or V.Cartes[V.CarteEquivalente(V.Depense(ply) + (V.PrixSocle or 0))].nom
	paliers[ply] = { cle, nom }
	return nom
end








V.RecettesMeth = { [3] = true, [5] = true, [7] = true }



function V.PoserMeth()
	local types = zmlab2 and zmlab2.config and zmlab2.config.MethTypes
	if not istable(types) then return end
	for rang in pairs(V.RecettesMeth) do
		local t = types[rang]
		if t then
			t.customcheck = function(ply)
				if CLIENT then return true end
				if V.A(ply, "farm") then return true end
				local B = KAVEN.Boutique
				if B and B.Proposer then
					B.Proposer(ply, { "farm" }, "La recette « " .. tostring(t.KvnNom or t.name) .. " » se débloque " .. (V.OuLePrendre("farm") or "avec le VIP") .. ".", "prop:meth")
				end
				return false
			end
			if CLIENT and isstring(t.name) then
				t.KvnNom = t.KvnNom or t.name
				t.name = V.A(LocalPlayer(), "farm") and t.KvnNom or (t.KvnNom .. " · VIP")
			end
		end
	end
end

hook.Add("InitPostEntity", "kaven_vip_meth", function()
	timer.Simple(2, V.PoserMeth)
end)
V.PoserMeth()


















V.Cartes = {


	carte_gold    = { nom = "Carte Gold",    rang = 1, prix = 999, salaire = 1.25,
		modules = { "farm", "places", "voiture_kart", "voiture_m3", "vape_fruitee", "vape_papillon", "vape_hallu" } },
	carte_platine = { nom = "Carte Platine", rang = 2, prix = 2499, salaire = 1.35, passe = true,
		modules = { "faussaire", "voiture_rs6", "emotes", "pipi" } },
	carte_black   = { nom = "Carte Black",   rang = 3, prix = 4999, salaire = 1.50, passe = true, annonce = true,
		modules = { "voiture_brabus", "accessoires", "hacker", "urssaf" } },
}


function V.CarteDeListe(liste)
	local meilleure
	for id, c in pairs(V.Cartes) do
		local a = liste[id] == true
		if not a then
			for _, x in ipairs(liste) do if x == id then a = true break end end
		end
		if a and (not meilleure or c.rang > V.Cartes[meilleure].rang) then meilleure = id end
	end
	return meilleure
end


function V.Carte(ply)
	if not V.Actif(ply) then return nil end
	return V.CarteDeListe(V.Liste(ply))
end












V.CarteDuModule = { socle = "carte_gold" }
for id, c in pairs(V.Cartes) do
	V.CarteDuModule[id] = id
	for _, m in ipairs(c.modules or {}) do
		local avant = V.CarteDuModule[m]
		if not avant or V.Cartes[avant].rang > c.rang then V.CarteDuModule[m] = id end
	end
end


V.AVie = {
	ak47 = true, m4a1 = true, m4a4 = true, awp = true, deagle = true, mac10 = true, mp9 = true, nova = true, sawedoff = true,
	gilet_moyen = true, gilet_lourd = true, crochet = true, digicode = true,
	os = true, fourche = true, hachoir = true, voiture_bugatti = true, familles = true,



	accessoires = true, voiture_svj = true, voiture_675lt = true, voiture_gt2rs = true, voiture_urus = true,

	pack_builder = true,

	munitions_infinies = true,

	viseur_barska = true, viseur_cmore = true, viseur_kobra = true, viseur_okp7 = true, viseur_eotech = true,
	viseur_kobra_x2 = true, viseur_okp7_x2 = true, viseur_eotech_x2 = true,
}



function V.OuLePrendre(id)
	if not isstring(id) then return nil end
	local carte = V.CarteDuModule[id] or (V.DansLeSocle[id] and "carte_gold")
	if carte then return "avec la " .. V.Cartes[carte].nom end
	if V.AVie[id] or string.StartWith(id, "couteau_") or string.StartWith(id, "argent_") then
		return "en permanent sur kavenrp.fr/boutique"
	end
	return nil
end


