-- oink.industries
-- lua source: lua/tfa/external/igla.lua
local igla = "igla/"

TFA.AddFireSound("Igla.1", "igla/motor_fire.wav", CHAN_STATIC )

TFA.AddWeaponSound("Igla.ready", "igla/retract.wav")
TFA.AddWeaponSound("Igla.clank", "igla/clank.wav")
TFA.AddWeaponSound("Igla.insert", "igla/insert.wav")
TFA.AddWeaponSound("Igla.slide", "igla/slide.wav")
TFA.AddWeaponSound("Igla.insert_2", "igla/second_insert.wav")
TFA.AddWeaponSound("Igla.click", "igla/click.wav")
TFA.AddWeaponSound("Igla.return", "igla/return.wav")
TFA.AddWeaponSound("Igla.draw", "igla/draw.wav")
TFA.AddWeaponSound("Igla.holster", "igla/holster.wav")

--TFA.AddAmmo( "igla_missiles", "Igla Missiles" )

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
			sound.Play("igla/explosion_close_".. math.random(0,2) ..".wav", pos, 160, 100, 1)
		elseif (dist >= 2000 and dist < 4000)  then
			sound.Play("igla/explosion_medium_close_".. math.random(0,2) ..".wav", pos, 160, 100, 1)
		elseif (dist >= 4000 and dist < 6000) then
			sound.Play("igla/explosion_medium_".. math.random(0,2) ..".wav", pos, 160, 100, 1)
		else
			sound.Play("igla/explosion_far_".. math.random(0,2) ..".wav", pos, 160, 100, 1)
		end
	end)
end





