-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_amphibies.lua
-- Vehicules amphibies (04/11, sa remarque : « les vehicules censes etre amphibies ne le sont pas ») : Schwimmwagen et
-- Ford GPA. simfphys ne fait rien flotter et coupe le moteur des que WaterLevel depasse 1 (ENT:WaterPhysics), sauf
-- SetDoNotStall(true). Ici : le moteur ne cale plus, la caisse flotte a sa ligne de flottaison (poussee d'Archimede
-- amortie sur la masse caisse + roues), l'eau freine, et le conducteur avance / recule / tourne a l'helice
-- (Z/S/Q/D), roues ou non au fond.
if CLIENT then return end

-- flot : hauteur de la ligne de flottaison au-dessus de l'origine du vehicule (u) ; vitesse en u/s ; virage en deg/s
local AMPHIBIES = {
	panpito_schwimmwagen = { flot = 22, vitesse = 220, virage = 35 },
	panpito_ford_gpa = { flot = 26, vitesse = 230, virage = 28 },
}
local G = 600
local suivis = {}

hook.Add("simfphysOnSpawn", "panpito_amphibies", function(veh)
	local cl = veh.GetSpawn_List and veh:GetSpawn_List()
	if not AMPHIBIES[cl] then return end
	suivis[veh] = AMPHIBIES[cl]
	timer.Simple(0, function() if IsValid(veh) and veh.SetDoNotStall then veh:SetDoNotStall(true) end end)
end)

local function Masse(veh)
	local m = 0
	local p = veh:GetPhysicsObject()
	if IsValid(p) then m = p:GetMass() end
	for _, w in pairs(veh.Wheels or {}) do
		local pw = IsValid(w) and w:GetPhysicsObject()
		if IsValid(pw) then m = m + pw:GetMass() end
	end
	return m
end

local trace = { mask = MASK_WATER }
hook.Add("Tick", "panpito_amphibies", function()
	if not next(suivis) then return end
	local dt = engine.TickInterval()
	for veh, c in pairs(suivis) do
		if not IsValid(veh) then suivis[veh] = nil continue end
		local p = veh:GetPhysicsObject()
		if not IsValid(p) or veh:WaterLevel() < 1 then continue end
		local pos = veh:GetPos()
		trace.start = pos + Vector(0, 0, 300)
		trace.endpos = pos - Vector(0, 0, 50)
		local tr = util.TraceLine(trace)
		if not tr.Hit then continue end
		local prof = tr.HitPos.z - (pos.z + c.flot)          -- enfoncement sous la ligne de flottaison
		if prof <= -20 then continue end
		local M = Masse(veh)
		local vel = p:GetVelocity()
		-- poussee : equilibre a la ligne de flottaison, ressort de 4 % de g par unite, amortie verticalement
		local pousse = M * (G + math.Clamp(prof, -20, 30) * 0.04 * G) - M * vel.z * 2.5
		local impulsion = Vector(0, 0, math.max(pousse, 0) * dt)
		-- frein de l'eau (horizontal)
		impulsion:Add(Vector(-vel.x, -vel.y, 0) * M * 0.6 * dt)
		-- helice : avant / arriere selon le conducteur
		local drv = veh.GetDriver and veh:GetDriver()
		local av = veh:GetForward()
		av.z = 0
		av:Normalize()
		if IsValid(drv) then
			local cible = (drv:KeyDown(IN_FORWARD) and c.vitesse or 0) - (drv:KeyDown(IN_BACK) and c.vitesse * 0.4 or 0)
			local actuel = vel:Dot(av)
			impulsion:Add(av * (cible - actuel) * M * 0.8 * dt)
			local tourne = (drv:KeyDown(IN_MOVELEFT) and 1 or 0) - (drv:KeyDown(IN_MOVERIGHT) and 1 or 0)
			if tourne ~= 0 then
				local av_ang = p:GetAngleVelocity()
				p:AddAngleVelocity(Vector(0, 0, (tourne * c.virage - av_ang.z) * 4 * dt))
			end
		end
		p:ApplyForceCenter(impulsion)
		-- stabilite : roulis et tangage amortis
		local av_ang = p:GetAngleVelocity()
		p:AddAngleVelocity(Vector(-av_ang.x * 3 * dt, -av_ang.y * 3 * dt, 0))
	end
end)

