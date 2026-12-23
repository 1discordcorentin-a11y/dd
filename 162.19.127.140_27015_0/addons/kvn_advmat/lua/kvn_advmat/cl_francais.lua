-- oink.industries
-- lua source: addons/kvn_advmat/lua/kvn_advmat/cl_francais.lua





KvnAdvmat = KvnAdvmat or {}

KvnAdvmat.Textes = {
	["tool.advmat.desc"]   = "Pose n'importe quelle texture sur tes props. Copie celle d'un mur ou d'un prop au clic droit.",
	["tool.advmat.left"]   = "Poser le matériau",
	["tool.advmat.right"]  = "Copier le matériau visé",
	["tool.advmat.reload"] = "Retirer le matériau",

	["tool.advmat.texture"]  = "Matériau à poser",
	["tool.advmat.scalex"]   = "Largeur",
	["tool.advmat.scaley"]   = "Hauteur",
	["tool.advmat.offsetx"]  = "Décalage horizontal",
	["tool.advmat.offsety"]  = "Décalage vertical",
	["tool.advmat.roffset"]  = "Rotation",

	["tool.advmat.usebump"]          = "Garder le relief",
	["tool.advmat.usebump.helptext"] = "Si la texture a du relief, on le garde.",
	["tool.advmat.usenoise"]          = "Texture de détail",
	["tool.advmat.usenoise.helptext"] = "Ajoute un grain fin par-dessus, réglé juste en dessous.",
	["tool.advmat.reset.base"]  = "Remettre la texture à zéro",
	["tool.advmat.reset.noise"] = "Remettre le détail à zéro",

	["tool.advmat.noisesetting"]     = "Type de détail",
	["tool.advmat.details.concrete"] = "Béton",
	["tool.advmat.details.plaster"]  = "Plâtre",
	["tool.advmat.details.metal"]    = "Métal",
	["tool.advmat.details.wood"]     = "Bois",
	["tool.advmat.details.rock"]     = "Roche",

	["tool.advmat.advancedsettings"]   = "Réglages avancés",
	["tool.advmat.alphatype"]          = "Transparence",
	["tool.advmat.alphatype.0"]        = "Aucune",
	["tool.advmat.alphatype.1"]        = "Découpe (grillage, feuillage)",


	["tool.advmat.alphatype.2"]        = "Alpha des sommets",
	["tool.advmat.alphatype.3"]        = "Translucide (vitre)",
	["tool.advmat.alphatype.helptext"] = "Pour les vitres, grillages et feuillages. Dans le doute : Aucune. Les props invisibles sont interdits (règle 8.4).",

	["tool.advmat.stepoverride"]          = "Bruit des pas",
	["tool.advmat.stepoverride.helptext"] = "Auto : le bruit suit la texture. Aucun : le bruit normal du prop.",
	["tool.advmat.stepoverride.none"]          = "Aucun",
	["tool.advmat.stepoverride.auto"]          = "Auto",
	["tool.advmat.stepoverride.metal"]         = "Métal",
	["tool.advmat.stepoverride.metalbox"]      = "Caisse en métal",
	["tool.advmat.stepoverride.vent"]          = "Aération",
	["tool.advmat.stepoverride.grate"]         = "Grille",
	["tool.advmat.stepoverride.ladder"]        = "Échelle",
	["tool.advmat.stepoverride.weapon"]        = "Arme",
	["tool.advmat.stepoverride.grenade"]       = "Grenade",
	["tool.advmat.stepoverride.chainlink"]     = "Grillage",
	["tool.advmat.stepoverride.snow"]          = "Neige",
	["tool.advmat.stepoverride.dirt"]          = "Terre",
	["tool.advmat.stepoverride.sand"]          = "Sable",
	["tool.advmat.stepoverride.grass"]         = "Herbe",
	["tool.advmat.stepoverride.gravel"]        = "Gravier",
	["tool.advmat.stepoverride.mud"]           = "Boue",
	["tool.advmat.stepoverride.slime"]         = "Vase",
	["tool.advmat.stepoverride.water"]         = "Eau",
	["tool.advmat.stepoverride.wade"]          = "Eau (profonde)",
	["tool.advmat.stepoverride.flesh"]         = "Chair",
	["tool.advmat.stepoverride.fleshsquish"]   = "Chair (molle)",
	["tool.advmat.stepoverride.concrete"]      = "Béton",
	["tool.advmat.stepoverride.tile"]          = "Carrelage",
	["tool.advmat.stepoverride.glass"]         = "Verre",
	["tool.advmat.stepoverride.drywall"]       = "Placo",
	["tool.advmat.stepoverride.celingtile"]    = "Dalle de plafond",
	["tool.advmat.stepoverride.glassbottle"]   = "Bouteille",
	["tool.advmat.stepoverride.rubber"]        = "Caoutchouc",
	["tool.advmat.stepoverride.cardboard"]     = "Carton",
	["tool.advmat.stepoverride.plasticbox"]    = "Caisse en plastique",
	["tool.advmat.stepoverride.plasticbarrel"] = "Baril en plastique",
	["tool.advmat.stepoverride.wood"]          = "Bois",
	["tool.advmat.stepoverride.woodbox"]       = "Caisse en bois",
	["tool.advmat.stepoverride.woodcrate"]     = "Cageot",
	["tool.advmat.stepoverride.woodpanel"]     = "Panneau de bois",
}

local function traduire()
	for cle, texte in pairs(KvnAdvmat.Textes) do language.Add(cle, texte) end
end

hook.Add("InitPostEntity", "kvn_advmat_francais", traduire)
hook.Add("PreReloadToolsMenu", "kvn_advmat_francais", traduire)

