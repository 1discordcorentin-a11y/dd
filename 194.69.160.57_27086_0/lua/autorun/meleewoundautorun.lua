-- oink.industries
-- lua source: lua/autorun/meleewoundautorun.lua
if SERVER then AddCSLuaFile() end

MAWoundage = {}
MAWoundage.Effects = {
	["cripple"] = {
		["string"] = "Cripple",
		["function"] =
			function(target, attacker, effect, level, cripple_time)
				if target:IsPlayer() then
					target:SetNW2Int( 'MA_LastCrippleDuration', cripple_time )
					target:SetNW2Int( 'MA_CrippleLevel', level * 2 )
					target:SetNW2Int( 'MA_CrippleTime', CurTime() + cripple_time )
				end
			end
		},
	["expose"] = {
		["string"] = "Expose",
		["function"] =
			function(target, attacker, effect, level)
				--[[if target:IsPlayer() then
					target:ScreenFade( SCREENFADE.IN, Color( 255, 255, 255, 128 ), 0.5, 0 )
				end]]
				for ent in pairs(MA2_Exposed) do
					if not IsValid(ent) then MA2_Exposed[ent] = nil end
				end
				if target:Health() > 0 then
					MA2_Exposed[target] = level
				end
			end
		},
	["bleed"] = {
		["string"] = "Bleed",
		["function"] =
			function(target, attacker, effect, level)
				local reps = 20
				local damage = (0.25 * (level / 2))
				--if !(target:IsPlayer() or target:IsNPC()) then return false end
				local timerID = "bleedTime" .. target:EntIndex()
				--[[
				if target:IsPlayer() then
					target:ScreenFade( SCREENFADE.IN, Color( 255, 0, 0, 128 ), 0.3, 0 )
				end]]

				if timer.Exists(timerID) then
					timer.Remove(timerID)
				end
				timer.Create(timerID, .5, reps, function()
					if IsValid(target) and target:Alive() and target:Health()>1 then
						local d = DamageInfo()

						if target:Health() - damage < 1 and MA2_CV.togglebleedkill:GetFloat() == 0 then
							d:SetDamage(target:Health() - 1)
						else
							d:SetDamage( damage )
						end

						if IsValid(attacker) then
							if attacker:IsPlayer() then
								d:SetAttacker( attacker )
							end
						end
						d:SetDamageType( 65536 )
				
						target:TakeDamageInfo(d)
						
						local w = math.random(1)
						w = math.random(1,2)
						if w == 1 then  
							local effectdata = EffectData() 
							local blood = target:GetBloodColor()
							effectdata:SetColor(blood)
							effectdata:SetOrigin( target:LocalToWorld(target:OBBCenter()) ) 
							effectdata:SetNormal( target:GetPos():GetNormal() ) 
							effectdata:SetEntity( target ) 
							if target:GetBloodColor()==0 then
								util.Effect( "bleedingsplat", effectdata )
							else
								util.Effect( "bleedingyellow", effectdata )
							end
						end
					else
						if IsValid(target) then
							target:SetHealth(1)
						end
						timer.Remove(timerID)
					end
				end)
			end 
		},
}

function MAWoundage:AddStatus(target, attacker, type, a, b, c)
	if target:IsPlayer() or target:IsNPC() then
		MAWoundage.Effects[type]["function"](target, attacker, c, a, b)
	end
end
