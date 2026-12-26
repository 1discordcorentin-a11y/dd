-- oink.industries
-- lua source: addons/lbdh_lvs_patch/lua/autorun/client/lvs_equipage_tenue.lua
-- Tenue des servants LVS dessines sur le vehicule (Flak 18 88mm, Bofors L60, chars).
-- Fichier separe du Workshop : jamais ecrase par les mises a jour des addons LVS.
--
-- LE SYMPTOME (signale le 2026-09-11)
-- -----------------------------------
-- En entrant dans la Flak 18 88mm, le joueur change de tenue ; en sortant, il
-- retrouve la bonne.
--
-- LA CAUSE
-- --------
-- Le siege de la piece cache le vrai joueur (lvs_trailer_flak_18_88mm/init.lua :
-- DriverSeat.HidePlayer = true) et la piece dessine a sa place une COPIE de son
-- modele, assise sur l'affut (cl_attached_playermodels.lua, ENT:DrawDriver). Cette
-- copie vient de lvs_base (lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua) :
--
--     local model = ClientsideModel( ply:GetModel() )
--     model.GetPlayerColor = function() return ply:GetPlayerColor() end
--     model:SetSkin( ply:GetSkin() )
--
-- Le modele, le skin et la couleur, mais PAS les bodygroups. Or sur LBDH une tenue,
-- ce sont justement des bodygroups : le vestiaire (closetter), le F4 (lbdh_f4,
-- sv_jobs.lua) et les kits (limule_kits, sv_speed.lua : equipement selon les armes
-- portees). La copie sort avec les bodygroups par defaut du modele, donc une autre
-- tenue ; a la sortie, le vrai joueur reapparait avec les siens.
--
-- Deux defauts de plus dans la meme fonction : la copie est gardee en cache par
-- siege et jamais remise a jour (tenue changee en cours de route, joueur qui change
-- de modele, autre joueur qui prend la place sans que la piece ait ete redessinee
-- entre-temps), et sa couleur reste celle du premier occupant (closure).
--
-- LE CORRECTIF
-- ------------
-- On enveloppe ENT:CreatePlayerModel sur toutes les classes qui l'ont (le module
-- est inclus par les chars LVS et les deux DCA) : apres la fonction d'origine, on
-- recopie bodygroups, skin, materiau et sous-materiaux du joueur, et on refait la
-- copie s'il a change de modele. DrawDriver l'appelle a chaque image : la
-- recopie ne se fait qu'au changement d'occupant, puis deux fois par seconde.
--
-- CLIENT SEULEMENT : la copie est un ClientsideModel, le serveur n'en sait rien.

if SERVER then return end

LBDH_LVS_Tenue = LBDH_LVS_Tenue or {}
local M = LBDH_LVS_Tenue

-- Fonctions deja enveloppees : un lua refresh ou un second passage ne doit pas
-- empiler les enveloppes.
M.Wrapped = M.Wrapped or setmetatable({}, { __mode = "k" })

local SYNC_EVERY = 0.5   -- secondes entre deux recopies pour un meme occupant

local function SamePath(a, b)
	a = string.lower(string.gsub(a or "", "\\", "/"))
	b = string.lower(string.gsub(b or "", "\\", "/"))
	return a == b
end

local function CopyOutfit(model, ply)
	model:SetSkin(ply:GetSkin())

	for i = 0, ply:GetNumBodyGroups() - 1 do
		local value = ply:GetBodygroup(i)
		if model:GetBodygroup(i) ~= value then model:SetBodygroup(i, value) end
	end

	model:SetMaterial(ply:GetMaterial())
	for i = 0, #ply:GetMaterials() - 1 do
		model:SetSubMaterial(i, ply:GetSubMaterial(i))
	end

	-- Couleur du joueur (proxy de materiau) : celle de l'occupant ACTUEL.
	model.GetPlayerColor = function()
		if IsValid(ply) then return ply:GetPlayerColor() end
		return Vector(1, 1, 1)
	end
end

local function Wrap(orig)
	if M.Wrapped[orig] then return orig end

	local function CreatePlayerModel(self, ply, name, ...)
		local model = orig(self, ply, name, ...)
		if not IsValid(model) or not IsValid(ply) then return model end

		-- Modele du joueur change depuis la creation de la copie (ou autre joueur a
		-- la place) : LVS garde sa copie en cache et ne la referait jamais.
		if not SamePath(model:GetModel(), ply:GetModel()) then
			model:Remove()
			model = orig(self, ply, name, ...)
			if not IsValid(model) then return model end
		end

		local now = CurTime()
		if model.LBDH_TenuePly ~= ply or (model.LBDH_TenueNext or 0) <= now then
			CopyOutfit(model, ply)
			model.LBDH_TenuePly = ply
			model.LBDH_TenueNext = now + SYNC_EVERY
		end

		return model
	end

	M.Wrapped[CreatePlayerModel] = true
	return CreatePlayerModel
end

local function ApplyPatch()
	local found = 0

	for class in pairs(scripted_ents.GetList()) do
		local stored = scripted_ents.GetStored(class)
		local t = stored and stored.t or nil

		if t and isfunction(t.CreatePlayerModel) then
			t.CreatePlayerModel = Wrap(t.CreatePlayerModel)
			found = found + 1
		end
	end

	-- Vehicules deja crees : leur table d'instance porte une copie de la fonction
	-- d'origine (scripted_ents.Get copie la table de classe a la creation).
	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) and isfunction(ent.CreatePlayerModel) then
			ent.CreatePlayerModel = Wrap(ent.CreatePlayerModel)
		end
	end

	return found
end

-- Les SENT du Workshop ne sont pas encore enregistrees quand cet autorun passe :
-- on retente tant qu'on n'a rien trouve, puis on s'arrete.
local function TryApplyPatch(attempt)
	if ApplyPatch() > 0 then return end

	if attempt < 15 then
		timer.Simple(1, function() TryApplyPatch(attempt + 1) end)
	end
end

hook.Add("InitPostEntity", "lbdh_lvs_equipage_tenue", function()
	TryApplyPatch(1)
end)

TryApplyPatch(1)

