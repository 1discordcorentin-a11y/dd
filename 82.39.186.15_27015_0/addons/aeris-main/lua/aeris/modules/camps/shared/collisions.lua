-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/shared/collisions.lua
function Aeris.Camps.IsPassable(eEnt)
	return eEnt.AerisWildPokemon and not eEnt.AerisDummy
end

local IsPassable = Aeris.Camps.IsPassable

hook.Add("ShouldCollide", "aeris/camps/pass-through-players", function(eFirst, eSecond)
	if eFirst:IsPlayer() and IsPassable(eSecond) or eSecond:IsPlayer() and IsPassable(eFirst) then return false end
end)

