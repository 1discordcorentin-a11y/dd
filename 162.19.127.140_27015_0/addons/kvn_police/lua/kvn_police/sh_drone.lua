-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_drone.lua









KvnPolice = KvnPolice or {}
local C = KvnPolice.Config or {}
KvnPolice.Config = C


C.Drone = {
	classe = "kvn_drone_psig",
	tablette = "kvn_drone_tablette",
	vie = 150,
	portee = 7000,
	alerte = 0.8,
	altitudeMax = 1650,

	vitesse = 420,
	vitesseRapide = 760,
	montee = 280,
	descente = 230,
	autonomie = 420,
	recharge = 180,
	batterieMin = 15,
	batterieAlerte = 20,
	delaiAbattu = 180,
	delaiPerte = 20,
	verrou = { distance = 4500, perteVue = 4 },
	suivi = { hauteur = 650, distanceMin = 240, distanceMax = 520 },
	zoom = { min = 8, max = 75, defaut = 70 },
	spectateurs = 4,
	flux = { images = 15 },

	zonesInterdites = {},
}

KvnPolice.DRONE_MODES = { "JOUR", "NUIT", "THERM" }

local D = C.Drone


function KvnPolice.DroneBatterie(niveau, dt, enVol)
	niveau = tonumber(niveau) or 0
	dt = math.max(0, tonumber(dt) or 0)
	if enVol then
		niveau = niveau - dt * 100 / D.autonomie
	else
		niveau = niveau + dt * 100 / D.recharge
	end
	if niveau < 0 then return 0 end
	if niveau > 100 then return 100 end
	return niveau
end


function KvnPolice.DroneConsigne(av, cote, haut, rapide, cap)
	local v = rapide and D.vitesseRapide or D.vitesse
	local r = math.rad(tonumber(cap) or 0)
	local c, s = math.cos(r), math.sin(r)

	local vx = (av * c + cote * s) * v
	local vy = (av * s - cote * c) * v
	local n = math.sqrt(vx * vx + vy * vy)
	if n > v then vx, vy = vx * v / n, vy * v / n end
	local vz = haut > 0 and haut * D.montee or haut * D.descente
	return vx, vy, vz
end



function KvnPolice.DroneBorner(vx, vy, vz, dx, dy, dz, sol)
	local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
	local liaison = 1
	if dist > D.portee * D.alerte then liaison = 2 end
	if dist > D.portee * 1.15 then liaison = 3 end
	if dist > D.portee and dist > 0 then

		local ux, uy, uz = dx / dist, dy / dist, dz / dist
		local sortant = vx * ux + vy * uy + vz * uz
		if sortant > 0 then vx, vy, vz = vx - sortant * ux, vy - sortant * uy, vz - sortant * uz end
		local rappel = math.min(200, (dist - D.portee) * 2)
		vx, vy, vz = vx - ux * rappel, vy - uy * rappel, vz - uz * rappel
	end
	if sol ~= nil and sol >= D.altitudeMax and vz > 0 then vz = 0 end
	if sol ~= nil and sol > D.altitudeMax + 40 then vz = math.min(vz, -120) end
	return vx, vy, vz, liaison
end


function KvnPolice.DronePointSuivi(tx, ty, tz, px, py)
	local S = D.suivi
	local ex, ey = px - tx, py - ty
	local d = math.sqrt(ex * ex + ey * ey)
	local voulu = math.Clamp and math.Clamp(d, S.distanceMin, S.distanceMax) or math.max(S.distanceMin, math.min(S.distanceMax, d))
	if d < 1 then ex, ey, d = 1, 0, 1 end
	return tx + ex / d * voulu, ty + ey / d * voulu, tz + S.hauteur
end



local BLOQUEES = bit.bor(IN_JUMP, IN_DUCK, IN_SPEED, IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_WALK)
hook.Add("SetupMove", "kvn_drone", function(ply, mv, cmd)
	local w = ply:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == D.tablette and w.GetPilote and w:GetPilote()) then return end
	if SERVER and KvnPolice.DroneEntrees then KvnPolice.DroneEntrees(w, cmd) end
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
	mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(BLOQUEES)))
end)

