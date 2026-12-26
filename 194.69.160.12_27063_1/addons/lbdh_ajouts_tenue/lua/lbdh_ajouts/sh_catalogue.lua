-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/lbdh_ajouts/sh_catalogue.lua
-- GENERE par CEREMONIE_US_v01/_outils/generer_catalogue.py depuis insignes/*.json : ne pas editer a la main.
-- Tenue (chemin du pack, minuscules) -> modele d'ajouts (insignes), modele de decorations (rubans, badges) et groupes.
-- Groupe : id STABLE, titre, modele (1 = ajouts, 2 = decorations), bg = numero de bodygroup dans ce modele ; entree 0 = rien.
-- Entree : id STABLE (les choix sont memorises par id), cle = meme piece selon le vetement porte, si = vetement requis
-- (chemise, vareuse, veste_longue, calot_kaki, calot_olive), v = true : piece du modele veste (vm = 3 insignes, 4 decorations ;
-- vbg = son bodygroup), bgv = valeur du bodygroup (sinon le numero de l'entree), k = variante de la
-- decoration (Legion of Merit : 1 legionnaire, 2 officier), agrafe = id de l'agrafe, materiau + vmt = materiau du ruban a remplacer
-- sur le modele de decorations (SetSubMaterial). decoration = true : groupe « avec / sans » montre sous le point Decorations.
-- haut / vhaut (CMB) : ajoutes a la valeur du bodygroup (decorations / veste) quand le CIB est porte aussi (pose au-dessus).
-- GMod refuse d'envoyer aux clients un fichier Lua de plus de 64 Ko compresse (le catalogue entier en fait ~94) :
-- une partie par tenue (sh_catalogue_<n>_<tenue>.lua), incluse ici ; les parties perimees sont effacees a la generation.
LBDH_Ajouts = LBDH_Ajouts or {}
LBDH_Ajouts.Catalogue = {}
local PARTIES = {
	"sh_catalogue_01_formal_co_01",
	"sh_catalogue_02_formal_co_04",
	"sh_catalogue_03_formal_co_06",
	"sh_catalogue_04_formal_en_01",
	"sh_catalogue_05_formal_en_04",
	"sh_catalogue_06_formal_en_06",
	"sh_catalogue_07_formal_nco_01",
	"sh_catalogue_08_formal_nco_04",
	"sh_catalogue_09_formal_nco_06",
	"sh_catalogue_10_general_01",
	"sh_catalogue_11_us_general_04",
	"sh_catalogue_12_us_general_06",
	"sh_catalogue_axe_m38_co",
	"sh_catalogue_axe_m40",
	"sh_catalogue_axe_panzer",
}
for _, p in ipairs(PARTIES) do
	if SERVER then AddCSLuaFile("lbdh_ajouts/" .. p .. ".lua") end
	include("lbdh_ajouts/" .. p .. ".lua")
end

