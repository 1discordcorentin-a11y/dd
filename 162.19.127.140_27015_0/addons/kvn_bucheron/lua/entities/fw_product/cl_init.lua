-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_product/cl_init.lua
include("shared.lua")

local FW = ForestWorks

function ENT:VisualKey()
	local recipe = FW.Recipes[self:GetRecipeID()]

	return recipe and recipe.model
end

function ENT:DrawTranslucent()
end

