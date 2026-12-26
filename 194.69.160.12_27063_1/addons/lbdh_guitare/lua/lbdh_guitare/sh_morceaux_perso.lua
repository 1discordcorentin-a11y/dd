-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/sh_morceaux_perso.lua
-- Airs personnalises, vendus avec la guitare sur la boutique Tebex (pack « Guitare », 9,99 EUR) :
-- l'acheteur envoie son fichier par ticket Discord, on l'ajoute ici et dans le pack Workshop
-- « LBDH Airs perso ». L'air n'apparait que dans SA roue (groupe « Mon air ») et lui seul peut
-- le lancer (sh_guitare revalide cote serveur) ; les joueurs autour l'entendent.
--
-- Avant d'ajouter un air :
--   * le morceau doit etre libre de droits ou une creation de l'acheteur (jamais un titre du
--     commerce : il serait diffuse sur le serveur et dans un pack Workshop public) ;
--   * mp3 mono 44,1 kHz 160 k, volume aligne sur les autres airs (loudnorm ~ -16 LUFS) ;
--   * fichier sous sound/lbdh/guitare_perso/<id>.mp3 dans le pack « LBDH Airs perso » ;
--   * duree MESUREE sur le mp3 (elle arrete l'animation des mains), tempo = grattage par seconde.
--
-- Une entree :
--   { id = "perso_<pseudo>", titre = "...", detail = "Air de <pseudo>",
--     fichier = "lbdh/guitare_perso/<id>.mp3", duree = 123.4, tempo = 2.2,
--     proprietaire = "7656119XXXXXXXXXX" },   -- SteamID64 de l'acheteur

local G = LBDH_Guitare

local AIRS_PERSO = {
}

for _, m in ipairs(AIRS_PERSO) do
	m.groupe = "Mon air"
	G.Ajouter(m)
end

