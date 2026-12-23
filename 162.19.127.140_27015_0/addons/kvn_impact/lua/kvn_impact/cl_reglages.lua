-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_reglages.lua






local I = KvnImpact
local CR = I.Config.Reticule

local function options(liste)
	local o = {}
	for i, x in ipairs(liste) do o[i] = { i, x[2] or x[1] } end
	return o
end

I.Reglages = {

	{ "kvn_impact", "1", "Tout activer", "Coupe tout d'un coup (rien ne s'affiche, rien ne sonne).", "case" },
	{ "kvn_impact_sons", "1", "Sons de touche", "Le tok du corps, le tink de la tête, le kevlar qui casse.", "case" },
	{ "kvn_impact_volume", "1", "Volume", "Le volume de ces sons.", "curseur" },
	{ "kvn_impact_marqueur", "1", "Croix de touche", "Autour du réticule, à chaque balle qui porte.", "case" },
	{ "kvn_impact_chiffres", "1", "Dégâts de chaque balle", "Un petit chiffre là où la balle entre.", "case" },
	{ "kvn_impact_recu", "1", "Bord rouge", "Le bord de l'écran rougit du côté du tireur.", "case" },
	{ "kvn_impact_secousse", "1", "Secousse de l'écran", "Une petite secousse quand tu prends une balle.", "case" },
	{ "kvn_impact_coeur", "1", "Cœur qui bat", "Sous 20 PV.", "case" },
	{ "kvn_impact_munitions", "1", "Fin de chargeur", "Un petit clic sur les dernières balles.", "case" },

	{ "kvn_impact_reticule", "1", "Réticule KAVEN", "Fixe, sur toutes les armes. Coupé : celui de l'arme.", "case", colonne = 2 },
	{ "kvn_impact_reticule_forme", "1", "Forme", nil, "choix", options(CR.formes), colonne = 2 },
	{ "kvn_impact_reticule_taille", "2", "Taille", nil, "choix", options(CR.tailles), colonne = 2 },
	{ "kvn_impact_reticule_couleur", "1", "Couleur", nil, "couleur", options(CR.couleurs), colonne = 2 },
	{ "kvn_impact_son_tete", "1", "Son de la tête", "Aigu et sec, ou plus rond.", "choix",
		{ { 1, "Tink" }, { 2, "Ding" } }, colonne = 2 },
}

I.R = I.R or {}
local R = I.R
local CV = {}
local GENRE = {}

local function lire(nom)
	local cv = CV[nom]
	if not cv then return end
	local cle = string.gsub(nom, "^kvn_impact_?", "")
	if cle == "" then cle = "actif" end
	local g = GENRE[nom]
	if g == "curseur" then
		R[cle] = math.Clamp(cv:GetFloat(), 0, 1)
	elseif g == "choix" or g == "couleur" then
		R[cle] = math.max(1, cv:GetInt())
	elseif nom == "kvn_impact_chiffres" then
		R.chiffres = cv:GetInt() > 0 and 1 or 0
	else
		R[cle] = cv:GetBool()
	end
end

for _, r in ipairs(I.Reglages) do
	GENRE[r[1]] = r[5]
	CV[r[1]] = CreateClientConVar(r[1], r[2], true, false, r[4] or r[3])
	lire(r[1])
	cvars.AddChangeCallback(r[1], function(nom) lire(nom) end, "kvn_impact")
end


function I.Defaut(nom)
	for _, r in ipairs(I.Reglages) do
		if r[1] == nom then RunConsoleCommand(nom, r[2]) end
	end
end

