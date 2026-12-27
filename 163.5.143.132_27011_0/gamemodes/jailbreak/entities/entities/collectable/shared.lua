-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/collectable/shared.lua
ENT.Type = "anim" 
ENT.Base = "base_gmodentity" 
ENT.PrintName = "Collectable"
ENT.Category = "Jailbreak"
ENT.Spawnable = true

-- Players walk through resources, but resources still collide with the world (dropped ones must land on the floor)
hook.Add( "ShouldCollide", "JailBreak:CollectableCollisions", function( ent1, ent2 )
	if ent1:GetClass() == "collectable" and ent2:IsPlayer() then return false end
	if ent2:GetClass() == "collectable" and ent1:IsPlayer() then return false end
end )
