-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/32-ac-saut.lua




























local MARGE       = 12
local MARGE_VOL   = 15
local A_COUP      = 35


local actif = CreateConVar("kaven_saut_plafond", "1", FCVAR_REPLICATED,
	"1 : le saut en chaine ne fait plus gagner de vitesse (KAVEN)")

local sqrt, max = math.sqrt, math.max

hook.Add("SetupMove", "kaven_ac_saut", function(ply, mv)
	if ply:GetMoveType() ~= MOVETYPE_WALK then
		ply.kacSol = true
		return
	end

	local sol = ply:IsOnGround()







	if sol and not mv:KeyPressed(IN_JUMP) then
		ply.kacSol = true
		return
	end
	local vel = mv:GetVelocity()
	local vx, vy = vel.x, vel.y
	local v2 = vx * vx + vy * vy




	if v2 < 62500 then



		if not sol and ply.kacSol then
			ply.kacRef = max(ply:GetRunSpeed() * 1.1, ply:GetWalkSpeed() * 1.5) + MARGE
		end
		ply.kacSol, ply.kacV = sol, 250
		return
	end
	if not actif:GetBool() then return end



	local v = sqrt(v2)
	local plafond = max(ply:GetRunSpeed() * 1.1, ply:GetWalkSpeed() * 1.5) + MARGE
	local cible

	if sol then
		if mv:KeyPressed(IN_JUMP) and v > plafond then cible = plafond end
		ply.kacRef = plafond
	else
		if ply.kacSol then


			ply.kacRef = max(plafond, v)
		else
			local ref = ply.kacRef or max(plafond, v)
			if v - (ply.kacV or v) > A_COUP then
				ref = max(ref, v)
			elseif v > ref + MARGE_VOL and ply:WaterLevel() < 2 then
				cible = ref
			end
			ply.kacRef = ref
		end
	end

	if cible then
		local f = cible / v
		vel.x, vel.y = vx * f, vy * f
		mv:SetVelocity(vel)
		v = cible
	end
	ply.kacSol, ply.kacV = sol, v
end)

