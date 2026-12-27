-- oink.industries
-- lua source: addons/[simfphys]_nissan_skyline_gt-r_r34_2495777274/lua/autorun/simfphys_sim_fphys_nis_sky_r34_scripts.lua
if CLIENT then
	CreateClientConVar("simf_firstpersonsounds_enabled", "1", true, false)
	local model = "models/tdmcars/skyline_r34.mdl"
	local delay = CurTime()
	local rpm
	local turn = Material("sim_fphys_nis_sky_r34/turn")
	local brake = Material("sim_fphys_nis_sky_r34/brake")
	local light = Material("sim_fphys_nis_sky_r34/light")
	local light2 = Material("sim_fphys_nis_sky_r34/light2")
	
	local function Draw3D(veh, v1, v2, v3, v4, col, mat)
		if mat then render.SetMaterial( mat ) else render.SetColorMaterial() end
		render.DrawQuad(veh:LocalToWorld(v1), veh:LocalToWorld(v2), veh:LocalToWorld(v3), veh:LocalToWorld(v4), col)
	end
	
	hook.Add("PostDrawTranslucentRenderables", "Simfphys_Nissan_Skyline_R34_Scripts", function()
	
		for k,v in pairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
			if v:GetModel() == model then
				
				if v:GetLightsEnabled() then
					v:SetSubMaterial(24, "models/tdmcars/r34/interior_lod0")
					
					if v.Sprites then
						for k, sprite in pairs(v.Sprites) do
							if sprite.pos == Vector(0.2+30.897068023682, -100.91577148438, 0.2+44.296825408936) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(0.2+31.05+4.2, -101.5+0.3, 0.2+40.85-4.2),
									Vector(0.2+31.05-4.2, -101.5-2.3, 0.2+40.85-4.2), 
									Vector(0.1+31.05-4.2, -101.5-0.5, 0.2+40.85+4.2), 
									Vector(0.1+31.05+4.2, -101.5+2, 0.2+40.85+4.2), 
									Color(255, 140, 0, 255), 
									light
								)
							end
							if sprite.pos == Vector(21.832330703735, -103.51851654053, 42.65746307373) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(0.1+21.9+3.4, -104-0.1, 0.15+39.9-3.4),
									Vector(0.1+21.9-3.4, -104-1.2, 0.15+39.9-3.4), 
									Vector(21.9-3.4, -104, 0.15+39.9+3.4), 
									Vector(21.9+3.4, -104+1, 0.15+39.9+3.4), 
									Color(255, 140, 0, 255), 
									light2
								)
							end
							
							
							if sprite.pos == Vector(-0.2-30.897068023682, -100.91577148438, 0.2+44.296825408936) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(-0.2-31.05-4.2, -101.5+0.3, 0.2+40.85-4.2),
									Vector(-0.2-31.05+4.2, -101.5-2.3, 0.2+40.85-4.2), 
									Vector(-0.1-31.05+4.2, -101.5-0.5, 0.2+40.85+4.2), 
									Vector(-0.1-31.05-4.2, -101.5+2, 0.2+40.85+4.2), 
									Color(255, 140, 0, 255), 
									light
								)
							end
							if sprite.pos == Vector(-21.832330703735, -103.51851654053, 42.65746307373) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(-0.1-21.9-3.4, -104-0.1, 0.15+39.9-3.4),
									Vector(-0.1-21.9+3.4, -104-1.2, 0.15+39.9-3.4), 
									Vector(-21.9+3.4, -104, 0.15+39.9+3.4), 
									Vector(-21.9-3.4, -104+1, 0.15+39.9+3.4), 
									Color(255, 140, 0, 255), 
									light2
								)
							end
						end
					end
					
				else
					v:SetSubMaterial(24, "sim_fphys_nis_sky_r34/int_off")
				end
				
				if v:GetIsBraking() and v.Sprites then
					for k, sprite in pairs(v.Sprites) do
						if sprite.pos == Vector(0.2+30.897068023682, -100.91577148438, 0.2+44.296825408936) and not sprite.Damaged then
							Draw3D(
								v, 
								Vector(0.2+31.05+4.2, -101.5+0.3, 0.2+40.85-4.2),
								Vector(0.2+31.05-4.2, -101.5-2.3, 0.2+40.85-4.2), 
								Vector(0.1+31.05-4.2, -101.5-0.5, 0.2+40.85+4.2), 
								Vector(0.1+31.05+4.2, -101.5+2, 0.2+40.85+4.2), 
								Color(255, 200, 0, 175), 
								light
							)
						end
						
						if sprite.pos == Vector(-0.2-30.897068023682, -100.91577148438, 0.2+44.296825408936) and not sprite.Damaged then
							Draw3D(
								v, 
								Vector(-0.2-31.05-4.2, -101.5+0.3, 0.2+40.85-4.2),
								Vector(-0.2-31.05+4.2, -101.5-2.3, 0.2+40.85-4.2), 
								Vector(-0.1-31.05+4.2, -101.5-0.5, 0.2+40.85+4.2), 
								Vector(-0.1-31.05-4.2, -101.5+2, 0.2+40.85+4.2), 
								Color(255, 200, 0, 175), 
								light
							)
						end
						
						
						if sprite.pos == Vector(0, -103.7, 46.37) and not sprite.Damaged then
							Draw3D(
								v, 
								Vector(4.1, -103.7-0.4, 46.37-0.5),
								Vector(-4.1, -103.7-0.4, 46.37-0.5), 
								Vector(-4.1, -103.7+0.2, 46.37+0.6), 
								Vector(4.1, -103.7+0.2, 46.37+0.6), 
								Color(255, 200, 0, 200), 
								brake
							)
						end
						
					end
				end
				
				if v.flashnum == 1 then
					if v.signal_right then
						for k, sprite in pairs(v.Sprites) do
							if sprite.pos == Vector(21.9, -104, 39.9) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(21.88+3.4, -104-0.1, 0.2+39.9-3.4),
									Vector(21.88-3.4, -104-1.2, 0.2+39.9-3.4), 
									Vector(21.88-3.4, -104, 0.2+39.9+3.4), 
									Vector(21.88+3.4, -104+1, 0.2+39.9+3.4), 
									Color(255, 200, 0, 255), 
									turn
								)
							end
						end
					end
					if v.signal_left then
						for k, sprite in pairs(v.Sprites) do
							if sprite.pos == Vector(-21.9, -104, 39.9) and not sprite.Damaged then
								Draw3D(
									v, 
									Vector(-21.88-3.4, -104-0.1, 0.2+39.9-3.4),
									Vector(-21.88+3.4, -104-1.2, 0.2+39.9-3.4), 
									Vector(-21.88+3.4, -104, 0.2+39.9+3.4), 
									Vector(-21.88-3.4, -104+1, 0.2+39.9+3.4), 
									Color(255, 200, 0, 255), 
									turn
								)
							end
						end
					end
				end
				
				if v:GetRPM() > 3000 then 
					rpm = ((v:GetRPM()-3000) / v:GetLimitRPM())*(300)+40
				else	
					rpm = (v:GetRPM() / v:GetLimitRPM())*(90)^1.09 
				end
				
				if v.CurAngle == nil then v.CurAngle = 0 end
				v.CurAngle = Lerp(0.2,v.CurAngle,-rpm)	
				
				v:ManipulateBoneAngles(v:LookupBone("Speedo01"), Angle(0,0,v.CurAngle))
				
				local speed = v:GetVelocity():Length()*0.095
				v:ManipulateBoneAngles(v:LookupBone("Speedo02"), Angle(0, 0,-speed))
			
			end
		end
	
		if GetConVar("simf_firstpersonsounds_enabled"):GetBool() then
			local ply = LocalPlayer()
			if ply:InVehicle() then
				local vehicle = ply:GetVehicle()
				local parent =  vehicle:GetParent()
				if not IsValid(parent) then return end
				if parent:GetClass() == "gmod_sent_vehicle_fphysics_base" then
					local car = vehicle:GetParent()
					if car:GetModel():lower() == model then
						ply.lastvh = car
						car:SetEngineSoundPreset( -1 )

						if car.lastmod == nil then car.lastmod = -1 end
						
						local outputstring = {}
						if CurTime() > delay then
							if vehicle:GetThirdPersonMode() then -- если от третьего лица 
								if car:GetRPM() > 1 then
									outputstring[4] = "vehicles/sim_fphys_nis_sky_r34/idle.wav"  --  "Idle" 
								else
									outputstring[4] = "vehicles/sim_fphys_nis_sky_r34/idle2.wav"  --  "Idle" 
								end
								outputstring[1] = "1"  --  "Type" 
								outputstring[2] = "vehicles/sim_fphys_nis_sky_r34/mid.wav"  --  "High" 
								outputstring[3] = "0.55"  --  "HighPitch" 
								outputstring[5] = "1"  --  "IdlePitch" 
								outputstring[6] = "vehicles/sim_fphys_nis_sky_r34/low.wav"  --  "Mid" 
								outputstring[7] = "0.5"  --  "MidPitch" 
								outputstring[8] = "vehicles/sim_fphys_nis_sky_r34/low.wav"  --  "RevDown" 
								outputstring[9] = "vehicles/sim_fphys_nis_sky_r34/second.wav"  --  "ShiftDown" 
								outputstring[10] = "vehicles/sim_fphys_nis_sky_r34/second.wav"  --  "ShiftUp" 
								car:SetBackfireSound( "vehicles/sim_fphys_nis_sky_r34/backfire.wav" )
								car.mod = 1
							else -- если от первого
								if car:GetRPM() > 1 then
									outputstring[4] = "vehicles/sim_fphys_nis_sky_r34/salon/idle_s.wav"  --  "Idle" 
								else
									outputstring[4] = "vehicles/sim_fphys_nis_sky_r34/salon/idle2_s.wav"  --  "Idle" 
								end
								outputstring[1] = "1"  --  "Type" 
								outputstring[2] = "vehicles/sim_fphys_nis_sky_r34/salon/mid_s.wav"  --  "High" 
								outputstring[3] = "0.55"  --  "HighPitch" 
								outputstring[5] = "1"  --  "IdlePitch" 
								outputstring[6] = "vehicles/sim_fphys_nis_sky_r34/salon/low_s.wav"  --  "Mid" 
								outputstring[7] = "0.5"  --  "MidPitch" 
								outputstring[8] = "vehicles/sim_fphys_nis_sky_r34/salon/low_s.wav"  --  "RevDown" 
								outputstring[9] = "vehicles/sim_fphys_nis_sky_r34/salon/second_s.wav"  --  "ShiftDown" 
								outputstring[10] = "vehicles/sim_fphys_nis_sky_r34/salon/second_s.wav"  --  "ShiftUp" 
								car:SetBackfireSound( "vehicles/sim_fphys_nis_sky_r34/salon/backfire_s.wav" )
								car.mod = 0
							end

							if car.mod != car.lastmod then
								car.lastmod = car.mod
								car:SetActive(false)
								timer.Simple(.1, function()
									car:SetActive(true)
								end)
							end

							car:SetSoundoverride( string.Implode(",", outputstring )  )
							delay = CurTime() + 0.05
						end
					end
				end
			else
				if ply.lastvh and ply.lastvh != NULL then
					if ply.lastvh:GetModel():lower() == model then
						local outputstring = {}
						outputstring[1] = "1"  --  "Type" 
						outputstring[2] = "vehicles/sim_fphys_nis_sky_r34/mid.wav"  --  "High" 
						outputstring[3] = "0.55"  --  "HighPitch" 
						outputstring[4] = "vehicles/sim_fphys_nis_sky_r34/idle.wav"  --  "Idle" 
						outputstring[5] = "1"  --  "IdlePitch" 
						outputstring[6] = "vehicles/sim_fphys_nis_sky_r34/low.wav"  --  "Mid" 
						outputstring[7] = "0.5"  --  "MidPitch" 
						outputstring[8] = "vehicles/sim_fphys_nis_sky_r34/low.wav"  --  "RevDown" 
						outputstring[9] = "vehicles/sim_fphys_nis_sky_r34/second.wav"  --  "ShiftDown" 
						outputstring[10] = "vehicles/sim_fphys_nis_sky_r34/second.wav"  --  "ShiftUp" 
						ply.lastvh:SetBackfireSound( "vehicles/sim_fphys_nis_sky_r34/backfire.wav" )
						ply.lastvh.mod = 1
						
						if ply.lastvh.mod != ply.lastvh.lastmod then
							ply.lastvh.lastmod = ply.lastvh.mod
							ply.lastvh:SetActive(false)
							timer.Simple(.1, function()
								ply.lastvh:SetActive(true)
							end)
						end

						ply.lastvh:SetSoundoverride( string.Implode(",", outputstring )  )
					end
				end
			end
		end
	end)
end
