-- oink.industries
-- lua source: lua/autorun/client/shared.lua
if CLIENT then
		net.Receive("Krazys_Missile_Explosion_Sounds", function(len, ply)
		local pos = net.ReadVector()
		local dist = LocalPlayer():GetPos():Distance(pos)
		
		--Distance of when the explosion will shake the screen
		local strg = (3000 - dist) / 100
		if strg > 0.1 then
			util.ScreenShake(pos, strg, 20, 0.5, 10)
		end
		
		--Explosion distance sound conditionals
		if dist < 2000 then
			sound.Play("igla/explosion_close_".. math.random(0,2) ..".wav", pos, 180, 100)
		elseif (dist >= 2000 and dist < 4000)  then
			sound.Play("igla/explosion_medium_close_".. math.random(0,2) ..".wav", pos, 180, 100)
		elseif (dist >= 4000 and dist < 6000) then
			sound.Play("igla/explosion_medium_".. math.random(0,2) ..".wav", pos, 180, 100)
		else
			sound.Play("igla/explosion_far_".. math.random(0,2) ..".wav", pos, 180, 100)
		end
	end)
end
