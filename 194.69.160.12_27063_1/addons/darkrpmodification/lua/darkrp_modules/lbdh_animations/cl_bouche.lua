-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/lbdh_animations/cl_bouche.lua
--[[ ============================================================================
    LBDH perf — bouche qui bouge à la voix (GM:MouthMoveAnimation)      [CLIENT]

    POURQUOI : GM:UpdateAnimation (celle du gamemode de base, que personne ne
    surcharge dans le dépôt) appelle GM:MouthMoveAnimation pour CHAQUE joueur
    du PVS, à CHAQUE image. La version de base fait à chaque fois cinq
    GetFlexIDByName (recherche du nom parmi tous les flex du modèle) et
    construit une table neuve. Mesure prod (bilans à >= 12 joueurs, 20-30/09) :
    GM:UpdateAnimation = 0,135 ms par image en moyenne, 0,17 à 23 joueurs et +.

    CORRECTIF : mêmes flex, même arrêt au premier flex absent (celui de
    l'ipairs de la version de base), même poids. Les numéros de flex ne
    dépendent que du fichier .mdl : ils sont gardés par modèle. Un modèle sans
    flex n'est pas mémorisé (on ne fige jamais « aucun flex » sur un modèle
    pas encore prêt).

    weapon_ciga (military_stuff) emballe GAMEMODE.MouthMoveAnimation à
    InitPostEntity + 1 s et garde la fonction emballée dans la globale
    ciga_OriginalMouthMove. Chargé dans DarkRPFinishedLoading, ce module pose
    sa fonction sur le gamemode avant : la cigarette l'emballe comme elle
    emballait celle de base. Rechargé à chaud APRÈS cet emballage, il remplace
    la fonction emballée au lieu d'écraser l'emballage (sinon la bouche ne
    s'ouvrirait plus en fumant jusqu'au changement de carte).
============================================================================ ]]

local FLEX_BOUCHE = { "jaw_drop", "left_part", "right_part", "left_mouth_drop", "right_mouth_drop" }
local flexParModele = {} -- [chemin du modele] = { id, id, ... }

local function flexBouche(ply)
	local mdl = ply:GetModel()
	local ids = flexParModele[mdl]
	if ids then return ids end

	-- modele sans flex : pas memorise (rien a faire, comme la version de base)
	if ply:GetFlexNum() <= 0 then return nil end

	ids = {}

	-- meme arret que l'ipairs de la version de base : au premier flex absent
	for _, nom in ipairs(FLEX_BOUCHE) do
		local id = ply:GetFlexIDByName(nom)
		if not id then break end
		ids[#ids + 1] = id
	end

	flexParModele[mdl] = ids
	return ids
end

local function BougerBouche(self, ply)
	local ids = flexBouche(ply)
	if not ids or ids[1] == nil then return end

	local weight = ply:IsSpeaking() and math.Clamp(ply:VoiceVolume() * 2, 0, 2) or 0

	for i = 1, #ids do
		ply:SetFlexWeight(ids[i], weight)
	end
end

if ciga_OriginalMouthMove ~= nil then
	-- rechargement a chaud : weapon_ciga a deja emballe la fonction du gamemode
	ciga_OriginalMouthMove = BougerBouche
else
	GAMEMODE.MouthMoveAnimation = BougerBouche
end

