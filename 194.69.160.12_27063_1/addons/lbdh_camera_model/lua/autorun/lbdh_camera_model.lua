-- oink.industries
-- lua source: addons/lbdh_camera_model/lua/autorun/lbdh_camera_model.lua
-- Remplace le modele monde de la camera de base (SWEP gmod_camera).
--
-- Le SWEP d'origine (gamemodes/sandbox/entities/weapons/gmod_camera.lua) definit
--   SWEP.WorldModel = "models/MaxOfS2D/camera.mdl"
-- C'est ce modele que voient les AUTRES joueurs quand quelqu'un tient la camera
-- en 3e personne. On le remplace par un prop deja monte sur le serveur.
--
-- La vue 1re personne n'est pas concernee : le ViewModel du SWEP, ce sont les
-- mains (c_arms_animations.mdl), pas un modele de camera. Rien a toucher la.
--
-- Fichier SHARED (lua/autorun, pas autorun/server) volontairement : le rendu du
-- world model se fait cote client. Si on ne changeait le champ que sur le
-- serveur, les clients continueraient de dessiner l'ancien modele.

local NEW_MODEL = "models/codww2/auto/hur_c2_camera_01.mdl"

if SERVER then
	util.PrecacheModel(NEW_MODEL)
end

local function applyCameraModel()
	local swep = weapons.GetStored("gmod_camera")
	if not swep then return false end

	-- Reassignation inconditionnelle : reste correct apres un lua_reload.
	swep.WorldModel = NEW_MODEL

	-- Cameras deja en main au moment du chargement : on force le modele tout de
	-- suite plutot que d'attendre un respawn de l'arme.
	for _, w in ipairs(ents.FindByClass("gmod_camera")) do
		if IsValid(w) then w:SetModel(NEW_MODEL) end
	end

	return true
end

-- Le SWEP est enregistre au chargement des addons ; on applique tot, puis on
-- reste correct apres un rechargement Lua.
-- Enveloppe obligatoire : applyCameraModel renvoie true/false, et hook.Call
-- s'arrete au premier abonne qui renvoie une valeur. Branchee telle quelle,
-- elle privait d'Initialize tous les abonnes passant apres elle (lbdh_metrics :
-- "attempt to call method 'GetWeaponClassifications'" a chaque tir).
hook.Add("Initialize", "lbdh_camera_model", function() applyCameraModel() end)
hook.Add("OnReloaded",  "lbdh_camera_model", function() applyCameraModel() end)
applyCameraModel()

