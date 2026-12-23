-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zerosyeastbeast/sv/zyb_shouldcollide_sv.lua
if not SERVER then return end
zyb = zyb or {}
zyb.hooks = zyb.hooks or {}

// This disables the collision betweent he smaller entities
local zyb_Ents = {"zyb_fuel", "zyb_jar", "zyb_motor", "zyb_paperbag", "zyb_sugar", "zyb_water", "zyb_yeast"}
hook.Add("ShouldCollide", "zyb.hooks.ShouldCollide", function(ent1, ent2)
	if (IsValid(ent1) and IsValid(ent2) and table.HasValue(zyb_Ents,ent1:GetClass()) and table.HasValue(zyb_Ents,ent2:GetClass())) then return false end
end)

