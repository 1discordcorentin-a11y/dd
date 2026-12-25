-- oink.industries
-- lua source: gamemodes/sandbox/entities/effects/phys_unfreeze.lua

local effects_unfreeze = CreateClientConVar( "effects_unfreeze", "1", true, false, "Whether to display Physics Gun unfreeze effects?" )

local ActiveUnfreezeEffects = {}
local haloColor = Color(255, 0, 0)

local function GetActiveUnfreezeEntities()
	local entities = {}

	for effect, data in pairs(ActiveUnfreezeEffects) do

		local ent = data.Entity

		if not IsValid(ent) then
			ActiveUnfreezeEffects[effect] = nil
			continue
		end

		entities[#entities + 1] = ent
	end

	return entities
end

function EFFECT:Init( data )
	if not effects_unfreeze:GetBool() then return end

	self.EndTime = CurTime() + 0.3

	ActiveUnfreezeEffects[self] = {
		Entity = data:GetEntity()
	}
end

function EFFECT:Think()
	if not effects_unfreeze:GetBool() then
		ActiveUnfreezeEffects[self] = nil
		return false
	end

	local alive = CurTime() < self.EndTime

	if not alive then ActiveUnfreezeEffects[self] = nil end

	return alive
end

function EFFECT:Render()
	if not effects_unfreeze:GetBool() then return end

	if next(ActiveUnfreezeEffects) ~= self then return end

	local entities = GetActiveUnfreezeEntities()
	if #entities == 0 then return end 

	halo.Add(entities, haloColor, 1, 1, 1, true, false)
end
