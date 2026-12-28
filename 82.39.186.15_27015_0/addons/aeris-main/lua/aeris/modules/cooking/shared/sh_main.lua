-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cooking/shared/sh_main.lua
local Cooking = Aeris.Cooking
local CFG = Cooking.Config
local FURNITURE_CLASS = "ent_aeris_furniture"

Cooking.RECIPE_BITS = 4

function Cooking:GetKitchen(entity)
	if not IsValid(entity) or entity:GetClass() ~= FURNITURE_CLASS or entity:GetCarried() then return end

	local item = Aeris.Houses.Furniture.ById[entity:GetItemId()]

	return item and item.kitchen
end

function Cooking:CanReach(ply, entity)
	local eye = ply:EyePos()

	return eye:DistToSqr(entity:NearestPoint(eye)) <= CFG.MaxDistance * CFG.MaxDistance
end

