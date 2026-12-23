-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/21-ecrans.lua


























KAVEN.Ecrans = KAVEN.Ecrans or {}
local EC = KAVEN.Ecrans

EC.Carte = "rp_rockford_glife_new_v1b"



EC.CssParUnite = 3


















local MUR_EST = Vector(-1, 0, 0)
local MUR_NORD = Vector(0, -1, 0)
local FACADE = Vector(0, -0.992278, -0.124035)

EC.Liste = {







	{ id = "titre_honneur", type = "panneau", contenu = "titre_honneur", centre = Vector(-6160, 3379.5, 546), normale = MUR_EST, l = 500, h = 52, densite = 4, lieu = "mairie" },
	{ id = "niveau", type = "niveau", centre = Vector(-6160, 3583.5, 367), normale = MUR_EST, l = 190, h = 290, densite = 5, css = 2.8421, lieu = "mairie" },
	{ id = "fortune", type = "fortune", centre = Vector(-6160, 3379.5, 367), normale = MUR_EST, l = 190, h = 290, densite = 5, css = 2.8421, lieu = "mairie" },
	{ id = "vip", type = "vip", centre = Vector(-6160, 3175.5, 367), normale = MUR_EST, l = 190, h = 290, densite = 5, css = 2.8421, lieu = "mairie" },



	{ id = "titre_semaine", type = "panneau", contenu = "titre_semaine", centre = Vector(-6160, 3975, 546), normale = MUR_EST, l = 480, h = 52, densite = 4, lieu = "mairie" },
	{ id = "gains", type = "gains", centre = Vector(-6160, 4085, 367), normale = MUR_EST, l = 190, h = 290, densite = 5, css = 2.8421, lieu = "mairie" },
	{ id = "temps", type = "temps", centre = Vector(-6160, 3865, 367), normale = MUR_EST, l = 190, h = 290, densite = 5, css = 2.8421, lieu = "mairie" },










	{ id = "lois_mairie", type = "lois", contenu = "lois", centre = Vector(-7130, 3687, 392), normale = MUR_NORD, l = 380, h = 320, densite = 4, lieu = "mairie" },


	{ id = "lois_banque", type = "lois", contenu = "lois", centre = Vector(-6333, 5790, 175), normale = Vector(1, 0, 0), l = 214, h = 180, densite = 4, lieu = "banque" },


	{ id = "lois_commissariat", type = "lois", contenu = "lois_large", centre = Vector(-9975, 2672, 100), normale = Vector(1, 0, 0), l = 160, h = 80, densite = 10, css = 7.5, lieu = "commissariat" },

	{ id = "lois_hopital", type = "lois", contenu = "lois_large", centre = Vector(-2360, 2365, 128), normale = Vector(0, -1, 0), l = 180, h = 90, densite = 10, css = 7.5, lieu = "hopital" },







	{ id = "enseigne", type = "panneau", contenu = "enseigne", centre = Vector(-7008, 2813.5, 660), normale = FACADE, l = 680, h = 150, densite = 2.5, decalage = 3, lieu = "facade" },









	{ id = "skins", type = "skins", centre = Vector(-5120, 3930, 370), normale = Vector(1, 0, 0), l = 600, h = 400, densite = 3.4, css = 2.5, decalage = 1.5, lieu = "parking" },
















	{ id = "affiche_gn", type = "affiche", centre = Vector(-10248, 2804, 88), normale = Vector(0, -1, 0), l = 224, h = 126, densite = 6, css = 6, decalage = 4, lieu = "gendarmerie" },
	{ id = "affiche_gign", type = "affiche", centre = Vector(-11148, 3520, 96), normale = Vector(0, -1, 0), l = 116, h = 126, densite = 7, css = 7, decalage = 1.5, lieu = "gign" },






































	{ id = "ent_logistique", type = "entreprise", domaine = "logistique", centre = Vector(4680, -3792, 188), normale = Vector(0, -1, 0), l = 180, h = 108, decalage = 1.5, lieu = "port" },
	{ id = "ent_btp", type = "entreprise", domaine = "btp", centre = Vector(-1600, 6856, 72), normale = Vector(0, -1, 0), l = 180, h = 108, decalage = 1.5, lieu = "chantier" },
	{ id = "ent_boite", type = "entreprise", domaine = "boite", centre = Vector(-6370, 2830, -337), normale = Vector(-1, 0, 0), l = 210, h = 126, decalage = 2.5, lieu = "club", portee = 1600 },
	{ id = "ent_immo", type = "entreprise", domaine = "immo", centre = Vector(11504, -6764, 192), normale = Vector(-1, 0, 0), l = 180, h = 108, decalage = 1.5, lieu = "lascaris", portee = 1200 },


	{ id = "ent_hotel", type = "entreprise", domaine = "hotel", centre = Vector(7737, -6885, 205), normale = Vector(1, 0, 0), l = 170, h = 102, decalage = 1.5, lieu = "castelmar", cache_si = "KvnEnt_HotGalaSalle", portee = 1200 },
	{ id = "ent_auto", type = "entreprise", domaine = "auto", centre = Vector(-8225, 7736, 200), normale = Vector(0, -1, 0), l = 240, h = 144, decalage = 1.5, lieu = "concession", portee = 1600 },
}





function EC.CarteV2()
	local V2 = KAVEN.V2
	local e = V2 and V2.Actif() and V2.D("commissariat.objets.ecran_lois")
	local c, n = istable(e) and V2.Vec(e.centre), istable(e) and V2.Vec(e.normale)
	if not (c and n) then return false end



	for i = #EC.Liste, 1, -1 do
		if EC.Liste[i].id == "lois_commissariat" then table.remove(EC.Liste, i) end
	end
	return true
end
EC.CarteV2()
hook.Add("InitPostEntity", "kaven_ecrans_carte_v2", function() EC.CarteV2() end)






EC.Affiches = {
	affiche_gn = {
		unite = "gn", fiche = "collection_gn", repli = "skin_gn_usp",
		prix = { skin = 1500, collection = 9000, barre = 15000, remise = 40 },
		skins = {
			{ id = "skin_gn_usp", arme = "USP-S", qui = "Gendarme adjoint volontaire" },
			{ id = "skin_gn_ump", arme = "UMP-45", qui = "Gendarme" },
			{ id = "skin_gn_mp5sd", arme = "MP5-SD", qui = "Maréchal des logis-chef" },
			{ id = "skin_gn_nova", arme = "Nova", qui = "Major" },
			{ id = "skin_gn_famas", arme = "FAMAS", qui = "Aspirant" },
			{ id = "skin_gn_m4a4", arme = "M4A4", qui = "Lieutenant" },
			{ id = "skin_gn_fiveseven", arme = "Five-seveN", qui = "Commandant" },
			{ id = "skin_gn_aug", arme = "AUG", qui = "Lieutenant-colonel" },
			{ id = "skin_gn_deagle", arme = "Desert Eagle", qui = "Lieutenant-colonel" },
			{ id = "skin_gn_m4a1", arme = "M4A1-S", qui = "Colonel" },
		},
	},
	affiche_gign = {
		unite = "gign", fiche = "collection_gign", repli = "skin_gign_usp",
		prix = { skin = 1500, collection = 7200, barre = 12000, remise = 40 },
		skins = {
			{ id = "skin_gign_usp", arme = "USP-S", qui = "Toutes les spécialités" },
			{ id = "skin_gign_m4a1", arme = "M4A1-S", qui = "Assaut" },
			{ id = "skin_gign_m4a4", arme = "M4A4", qui = "Assaut" },
			{ id = "skin_gign_awp", arme = "AWP", qui = "Tireur d'élite" },
			{ id = "skin_gign_fiveseven", arme = "Five-seveN", qui = "Tireur d'élite" },
			{ id = "skin_gign_m3", arme = "M3", qui = "Brécheur" },
			{ id = "skin_gign_xm1014", arme = "XM1014", qui = "Brécheur" },
			{ id = "skin_gign_mp5sd", arme = "MP5-SD", qui = "Médecin" },
		},
	},
}




EC.Panneaux = {
	titre_honneur = { titre = "TABLEAU D'HONNEUR", symetrique = true },
	titre_semaine = { titre = "LE TOP DE LA SEMAINE", symetrique = true },
	enseigne = { enseigne = true, gauche = "MAIRIE", droite = "KAVEN" },
}



EC.Tableaux = { "fortune", "niveau", "vip", "gains", "temps", "skins" }







local N = KAVEN.Net
if N and N.Declarer then
	if not N.Spec("kvn.ecrans.tableaux") then N.Declarer("kvn.ecrans.tableaux", { champs = {} }) end
	if not N.Spec("kvn.ecrans.moi") then N.Declarer("kvn.ecrans.moi", { champs = {} }) end



	if not N.Spec("kvn.ecrans.demande") then N.Declarer("kvn.ecrans.demande", { cadence = 1, champs = {} }) end

	if not N.Spec("kvn.ecrans.direct") then N.Declarer("kvn.ecrans.direct", { champs = { { nom = "json", type = "chaine", max = 50000 } } }) end


	if not N.Spec("kvn.ecrans.entreprises") then N.Declarer("kvn.ecrans.entreprises", { champs = {} }) end

	if not N.Spec("kvn.ecrans.places") then N.Declarer("kvn.ecrans.places", { champs = { { nom = "json", type = "chaine", max = 4000 } } }) end
end



EC.Reglables = { entreprise = true }

EC.EntrepriseRotation = 15
EC.EntrepriseFondu = 0.6


