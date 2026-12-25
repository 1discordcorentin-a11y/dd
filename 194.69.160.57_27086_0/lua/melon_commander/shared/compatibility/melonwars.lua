-- oink.industries
-- lua source: lua/melon_commander/shared/compatibility/melonwars.lua
-- MelonWars compatibility code.

-- MW Outpost and Cap Point (Water tower) entities.
local mwCapPoint = scripted_ents.Get("ent_melon_cap_point")
local mwOutpostPoint = scripted_ents.Get("ent_melon_outpost_point")

-- We don't want to replace MW entities if they actually exist. 
if mwCapPoint == nil then
  scripted_ents.Alias("ent_melon_cap_point", "ent_melon_commander_water_tower")
end

if mwOutpostPoint == nil then
  scripted_ents.Alias("ent_melon_outpost_point", "ent_melon_commander_outpost")
end
