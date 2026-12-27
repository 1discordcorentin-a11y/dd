-- oink.industries
-- lua source: lua/autorun/missile_explode.lua
function Splode()

end
game.AddParticles( "particles/vman_explosion.pcf" )
hook.Add("Think", "Splode", Splode)
