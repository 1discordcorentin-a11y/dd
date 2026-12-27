-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/skins.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

SWEP.MaterialTable = {}
SWEP.MaterialTable_V = {}
SWEP.MaterialTable_W = {}

function SWEP:InitializeMaterialTable()
	local self2 = GetTable(self)
	if not self2.HasSetMaterialMeta then
		setmetatable(self2.MaterialTable_V, {
			["__index"] = function(t,k) return self:GetStatL("MaterialTable")[k] end
		})

		setmetatable(self2.MaterialTable_W, {
			["__index"] = function(t,k) return self:GetStatL("MaterialTable")[k] end
		})

		self2.HasSetMaterialMeta = true
	end
end

--if both nil then we can just clear it all
function SWEP:ClearMaterialCache(view, world)
	local self2 = GetTable(self)
	if view == nil and world == nil then
		self2.MaterialCached_V = nil
		self2.MaterialCached_W = nil
		self2.MaterialCached = nil
		self2.SCKMaterialCached_V = nil
		self2.SCKMaterialCached_W = nil
	else
		if view then
			self2.MaterialCached_V = nil
			self2.SCKMaterialCached_V = nil
		end

		if world then
			self2.MaterialCached_W = nil
			self2.SCKMaterialCached_W = nil
		end
	end
end

if SERVER then TFA.SWEP_LOAD_COMPLETE = true end
