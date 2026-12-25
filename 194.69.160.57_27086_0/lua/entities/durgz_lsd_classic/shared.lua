-- oink.industries
-- lua source: lua/entities/durgz_lsd_classic/shared.lua
ENT.Type = "anim"
ENT.Base = "durgz_base"
ENT.PrintName = "2C-B"
ENT.Author = "Alexander \"Sasha\" Shulgin"
ENT.Spawnable = true
ENT.AdminSpawnable = true 
ENT.Information	 = " lol high scientists" 
ENT.Category = "Drugs"
ENT.TRANSITION_TIME = 6

--function for high visuals

if (CLIENT) then

	killicon.Add("durgz_lsd_classic","killicons/durgz_lsd_classic_killicon",Color(255, 80, 0, 255))

	local TRANSITION_TIME = ENT.TRANSITION_TIME --transition effect from sober to high, high to sober, in seconds how long it will take etc.
	local HIGH_INTENSITY = 0.77 --1 is max, 0 is nothing at all

	local function DoLSD()
		if not DURGZ_LOST_VIRGINITY then return end
		local ply = LocalPlayer()

		local tab = {}
		tab[ "$pp_colour_addr" ] = 0
		tab[ "$pp_colour_addg" ] = 0
		tab[ "$pp_colour_addb" ] = 0
		tab[ "$pp_colour_mulr" ] = 0
		tab[ "$pp_colour_mulg" ] = 0
		tab[ "$pp_colour_mulb" ] = 0

		if (ply:GetNWFloat("durgz_lsd_classic_high_start") and ply:GetNWFloat("durgz_lsd_classic_high_end") > CurTime()) then
			if (ply:GetNWFloat("durgz_lsd_classic_high_start") + TRANSITION_TIME > CurTime()) then
				local s = ply:GetNWFloat("durgz_lsd_classic_high_start")
				local e = s + TRANSITION_TIME
				local c = CurTime()
				local pf = (c-s) / (e-s)
				
				tab[ "$pp_colour_colour" ] =   1 + pf*3
				tab[ "$pp_colour_brightness" ] = -pf*0.19
				tab[ "$pp_colour_contrast" ] = 1 + pf*5.31
				DrawBloom(0.65, (pf^2)*0.1, 9, 9, 4, 7.7,255,255,255)
				DrawColorModify(tab)
			elseif (ply:GetNWFloat("durgz_lsd_classic_high_end") - TRANSITION_TIME < CurTime()) then
				local e = ply:GetNWFloat("durgz_lsd_classic_high_end")
				local s = e - TRANSITION_TIME
				local c = CurTime()
				local pf = 1 - (c-s) / (e-s)
				
				tab[ "$pp_colour_colour" ] =   1 + pf*3
				tab[ "$pp_colour_brightness" ] = -pf*0.19
				tab[ "$pp_colour_contrast" ] = 1 + pf*5.31
				DrawBloom(0.65, (pf^2)*0.1, 9, 9, 4, 7.7,255,255,255)
				DrawColorModify(tab) 
			else
				tab[ "$pp_colour_colour" ] =   1 + 3
				tab[ "$pp_colour_brightness" ] = -0.19
				tab[ "$pp_colour_contrast" ] = 1 + 5.31
				DrawBloom(0.65, 0.1, 9, 9, 4, 7.7,255,255,255)
				DrawColorModify(tab) 
			end
		end
	end
	hook.Add("RenderScreenspaceEffects", "durgz_lsd_classic_high", DoLSD)
end
