-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_mortiers.lua
-- Mortiers des vehicules Panpito (M21, M4A1, 251/2), 30/10 (sa demande : « quand le mortier tire dans les airs, l'obus ne
-- retombe pas ») : a 100 m/s et plus de 60 deg de hausse, l'obus balistique montait au-dessus du plafond de la carte et
-- y explosait. Meme mecanique que les mortiers fixes Gredwitch (gred_emp_base:FireMortar) : l'obus part cache et
-- retombe la ou regarde le tireur, apres un delai selon la distance. L'original gred.TankShootCannon garde effets,
-- recul, munitions et rechargement : on lui donne un obus factice et on pose le vrai au-dessus du point vise.
if CLIENT then return end

local MORTIERS = {
	panpito_m21_mortar_carrier = true,
	panpito_m4a1_mortar_carrier = true,
	panpito_sdkfz251c_2 = true,
}
local CALIBRE = 81
local reachSky = Vector(0, 0, 9999999999)
local vec_down = Vector(0, 0, -1000)
local MortarNum = -1 * 10 ^ (-6)
local FACTICE = { Launch = function() end, Arm = function() end, SetModel = function() end, IsValid = function() return false end }

-- 01/11 (« ca va au hasard, pas loin, et a l'envers du canon ») : le regard du tireur assis ne vaut rien ; le point
-- de chute vient de l'ORIENTATION ET DE LA HAUSSE DU TUBE (position/angle de la bouche captes a la place de l'obus
-- balistique) : portee = PORTEE_MAX x sin(2 x hausse), dans l'axe du tube
local PORTEE_MAX = 6000      -- u, a 45 deg (85 deg -> 1 040 u, 60 deg -> 5 200 u)
local function ObusMortier(vehicle, ply, ST, bouche, ang)
	local hausse = math.Clamp(-ang.p, 5, 89)
	local portee = PORTEE_MAX * math.sin(math.rad(2 * hausse))
	local dir = Angle(0, ang.y, 0):Forward()
	local vise = bouche + dir * portee
	-- sol sous le point vise (depuis le ciel), puis altitude de depart de l'obus cache
	local sol = util.TraceLine({ start = vise + Vector(0, 0, 4000), endpos = vise - Vector(0, 0, 8000), mask = MASK_SOLID_BRUSHONLY })
	local cible = sol.Hit and sol.HitPos or vise
	local tr0 = { HitPos = cible, StartPos = bouche }
	local haut = util.TraceLine({ start = cible, endpos = cible + Vector(0, 0, 1000), mask = MASK_SOLID_BRUSHONLY })
	-- dispersion des mortiers fixes (LimuleLib.Config.ArtilleryRanges si la classe y est, sinon 3 % / 400 u)
	local spreadMult, spreadMin = 0.03, 150
	local cfg = LimuleLib and LimuleLib.Config and LimuleLib.Config.ArtilleryRanges and LimuleLib.Config.ArtilleryRanges[vehicle:GetSpawn_List()]
	if cfg then
		spreadMult, spreadMin = cfg.SpreadMult or spreadMult, cfg.SpreadMin or spreadMin
	end
	local spread = math.max(haut.HitPos:Distance(tr0.StartPos) * spreadMult, spreadMin)
	local BPos = haut.HitPos + Vector(math.random(-spread, spread), math.random(-spread, spread), -1)
	if not util.IsInWorld(BPos) then BPos = haut.HitPos end
	local dist = math.abs(util.QuickTrace(BPos, BPos - reachSky).HitPos.z - BPos.z)
	local snd = "artillery/flyby/artillery_strike_incoming_0" .. math.random(1, 4) .. ".wav"
	local dur = SoundDuration(snd)
	local filtre = vehicle.FILTER
	timer.Simple(gred.CVars.gred_sv_shell_arrival_time:GetFloat(), function()
		if not IsValid(ply) then return end
		local time = dist * MortarNum + (dur - 0.2)
		local b = gred.CreateShell(BPos, Angle(90), ply, filtre, ST.Caliber, ST.ShellType, ST.MuzzleVelocity, ST.Mass, ST.TracerColor,
			ST.CustomDamage, ST.CallBack, ST.TNTEquivalent, ST.ExplosiveMass, ST.LinearPenetration, ST.Normalization, ST.CoreMass)
		if not IsValid(b) then return end
		b:SetModel("models/gredwitch/bombs/artillery_shell.mdl")
		b:Arm()
		local phys = b:GetPhysicsObject()
		if IsValid(phys) then phys:EnableDrag(false) end
		b.PhysicsUpdate = function(_, p) p:SetVelocityInstantaneous(vec_down) end
		if time < 0 then
			timer.Simple(-time, function()
				if IsValid(b) then b:EmitSound(snd, 140, 100, 1) end
			end)
			return
		end
		-- vol cache : obus invisible et fige, sifflement, puis lache a la verticale
		b:SetBodygroup(0, 1)
		b:SetNoDraw(true)
		b:SetMoveType(MOVETYPE_NONE)
		if IsValid(phys) then phys:EnableMotion(false) end
		b:EmitSound(snd, 140, 100, 1)
		timer.Simple(time, function()
			if not IsValid(b) then return end
			b:SetNoDraw(false)
			b:SetMoveType(MOVETYPE_VPHYSICS)
			local p = b:GetPhysicsObject()
			if IsValid(p) then
				p:EnableMotion(true)
				p:Wake()
			end
			b:Arm()
			b.PhysicsUpdate = function(_, p2) p2:SetVelocityInstantaneous(vec_down) end
		end)
	end)
end

local function Accrocher()
	if not (gred and gred.TankShootCannon and gred.CreateShell) or gred.Panpito_Mortiers then return end
	gred.Panpito_Mortiers = true
	local Origine = gred.TankShootCannon
	gred.TankShootCannon = function(vehicle, seat, ply, ct, SeatTab, WeaponTab, SeatID, SeatSlotTab, SlotID)
		local cl = IsValid(vehicle) and vehicle.GetSpawn_List and vehicle:GetSpawn_List()
		local ST = WeaponTab and WeaponTab.ShellTypes and SeatSlotTab and WeaponTab.ShellTypes[SeatSlotTab.CurShellID]
		if not (cl and MORTIERS[cl] and ST and ST.Caliber == CALIBRE and IsValid(ply)) then
			return Origine(vehicle, seat, ply, ct, SeatTab, WeaponTab, SeatID, SeatSlotTab, SlotID)
		end
		local Creer = gred.CreateShell
		local tire, bouche, ang = false, nil, nil
		gred.CreateShell = function(pos, a) tire, bouche, ang = true, pos, a return FACTICE end
		local ok, err = pcall(Origine, vehicle, seat, ply, ct, SeatTab, WeaponTab, SeatID, SeatSlotTab, SlotID)
		gred.CreateShell = Creer
		if not ok then ErrorNoHalt(tostring(err) .. "\n") end
		if tire and bouche and ang then ObusMortier(vehicle, ply, ST, bouche, ang) end
	end
end
Accrocher()
hook.Add("InitPostEntity", "panpito_mortiers", Accrocher)

