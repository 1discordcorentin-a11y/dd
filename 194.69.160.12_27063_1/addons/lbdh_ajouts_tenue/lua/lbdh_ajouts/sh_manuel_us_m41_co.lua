-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/lbdh_ajouts/sh_manuel_us_m41_co.lua
--[[ LBDH : paquetage de l'officier US M41 en ajout de tenue (10/11). ÉCRIT À LA MAIN : ce fichier n'est pas produit par
     generer_catalogue.py (qui n'efface que les sh_catalogue_*.lua) ; il est inclus par autorun/lbdh_ajouts_tenue.lua
     APRÈS sh_catalogue.lua.

     Le modèle models/combat/infantry/co/m41_s1_01/04/06.mdl avait 18 bodygroups dont le produit dépassait 2^31
     (3 429 216 000) : son dernier groupe, le paquetage, ne répondait pas en jeu. Le groupe est retiré du modèle
     (chantier Desktop\PM_US_M41_PAQUETAGE_v01, retirer_paquetage.py) et ses deux pièces vivent dans un modèle d'ajout,
     collé par bonemerge et choisi dans l'armoire. Les trois visages partagent le même corps, donc le même ajout.
     Refusé le 10/11 : fusionner les grades du casque et ceux du calot (ils ne s'affichent pas de la même façon).
     Tant que le modèle d'ajout n'est pas chez le joueur (pack US pas republié), le point n'apparaît pas dans l'armoire. ]]

LBDH_Ajouts = LBDH_Ajouts or {}
LBDH_Ajouts.Catalogue = LBDH_Ajouts.Catalogue or {}

local cat = {
	ajouts = "models/lbdh/ajouts/m41_co_paquetage.mdl",
	groupes = {
		{ id = "Paquetage", titre = "Paquetage", modele = 1, bg = 0, ordre = 45, lacet = 160, glyphe = "etoile", entrees = {
			{ id = "aj_havresac_pelle", cle = "aj_havresac_pelle", texte = "Havresac et pelle" },
			{ id = "aj_bretelles", cle = "aj_bretelles", texte = "Bretelles de suspension" },
		} },
	},
}

for _, v in ipairs({ "01", "04", "06" }) do
	LBDH_Ajouts.Catalogue["models/combat/infantry/co/m41_s1_" .. v .. ".mdl"] = cat
end

