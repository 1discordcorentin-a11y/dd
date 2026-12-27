-- oink.industries
-- lua source: addons/marnal_camouflages/lua/autorun/marnal_camouflages.lua
-- Camouflages en tissu, feuillage et jute pour les armes TFA et leurs accessoires.
-- Les matières sont partagées par toutes les armes ; seule la forme change d'un modèle à l'autre.
MarnalCamouflages = MarnalCamouflages or {}
local C = MarnalCamouflages

-- L'identifiant du style est aussi le dossier de ses modèles.
C.Styles = {
	{id = "feuilles", nom = "Feuilles", court = "FEUILLES", texte = "Filet imprimé couvert de feuilles découpées"},
	{id = "filet", nom = "Filet déchiré", court = "FILET", texte = "Filet de camouflage déchiré et cordelettes"},
	{id = "jute", nom = "Jute", court = "JUTE", texte = "Toile de jute et mèches de raphia"},
	{id = "toile", nom = "Toile et raphia", court = "TOILE", texte = "Bandes de toile nouées, larges feuilles et raphia"},
	{id = "sousbois", nom = "Sous-bois", court = "BOIS", texte = "Filet garni de feuilles mortes, d'herbes et de racines"},
}

-- Le rang de chaque couleur est aussi le numéro de matière (skin) dans les modèles, à partir de 0.
C.Couleurs = {
	{id = "fr_bme", nom = "BME", court = "BME", texte = "Bariolage multi-environnement français"},
	{id = "fr_foret", nom = "Forêt française", court = "FORÊT FR", texte = "Bariolage centre-Europe français"},
	{id = "fr_desert", nom = "Désert français", court = "DÉSERT", texte = "Bariolage désert français"},
	{id = "fr_neige", nom = "Neige, chasseur alpin", court = "ALPIN", texte = "Blanc de montagne des chasseurs alpins"},
	{id = "ru_foret", nom = "Forêt russe", court = "FORÊT RU", texte = "Motif numérique vert de l'armée russe"},
	{id = "ru_sable", nom = "Sable russe", court = "SABLE RU", texte = "Motif numérique sable de l'armée russe"},
	{id = "ru_neige", nom = "Neige russe", court = "NEIGE RU", texte = "Motif d'hiver de l'armée russe"},
	{id = "gign_vert", nom = "GIGN vert-gris", court = "GIGN V", texte = "Teinte unie vert-gris du GIGN"},
	{id = "gign_bleu", nom = "GIGN bleu nuit", court = "GIGN B", texte = "Teinte unie bleu nuit du GIGN"},
	{id = "noir", nom = "Noir", court = "NOIR", texte = "Teinte unie noire"},
	{id = "sable", nom = "Sable", court = "SABLE", texte = "Teinte unie sable"},
	{id = "coyote", nom = "Coyote", court = "COYOTE", texte = "Teinte unie coyote"},
	{id = "vert", nom = "Vert", court = "VERT", texte = "Teinte unie verte"},
	{id = "gris", nom = "Gris", court = "GRIS", texte = "Teinte unie grise"},
	{id = "blanc", nom = "Blanc", court = "BLANC", texte = "Teinte unie blanche"},
}

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("marnal_camouflages/sh_armes.lua")
	AddCSLuaFile("marnal_camouflages/sh_choix.lua")
	AddCSLuaFile("marnal_camouflages/cl_modeles.lua")
	AddCSLuaFile("marnal_camouflages/cl_rendu.lua")
else
	include("marnal_camouflages/cl_rendu.lua")
end

include("marnal_camouflages/sh_choix.lua")

