-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/zz_panpito_conduite.lua
-- Conduite des vehicules Panpito (23/12, « beaucoup ont du mal a rouler »). Charge apres toutes les fiches panpito_*.lua
-- (ordre alphabetique) et corrige leurs reglages en un seul endroit ; les fiches generees ne sont pas touchees.
--
-- Quatre causes, mesurees au banc srcds a la cadence de la prod (25 ticks/s) :
--  1. simfphys pousse, freine et retient les roues avec une force fixe (x 185) quelle que soit la masse. Les fiches Panpito
--     ont les masses reelles (4 a 20 t) : un semi-chenille de 9 t recevait par tonne 6 a 8 fois moins qu'une Jeep.
--  2. Cette force est donnee une fois par calcul : 33 fois par seconde a 66 ticks/s (solo, ou les fiches ont ete reglees),
--     25 fois seulement sur la prod, donc un quart de moins. Et sans Maj, simfphys ne donne que la moitie des gaz et son
--     embrayage automatique patine sous 2 x PowerbandStart : en cote, W seul ne passait qu'une partie du couple.
--  3. Quatre roues aux extremites et une caisse a 5-9 u du sol au milieu : le ventre se posait sur la moindre bosse.
--  4. Une fois la poussee rendue, les Willys, le WC51, le Blitz 3,6 t de base et le Schwimmwagen partaient en tete-a-queue braques a fond.
-- Resultat au banc (69 vehicules, 14 s, sans Maj) : cote 12 degres 1 -> 69, cote 16 degres 1 -> 64, dos d'ane 16 degres 15 -> 69.
if not (list and list.GetForEdit) then return end

local MASSE_REF = 4000      -- au-dela, poussee / frein / adherence suivent la masse (kg)
local PENTE_MAINTIEN = 36   -- cote visee par le calcul du couple en 1re SANS Maj (degres) ; pertes comprises, 64 sur 69 passent 16 degres au banc
local COUPLE_MAX = 5        -- le couple d'une fiche n'est jamais multiplie par plus que ca
local PAS_REGLAGE = 0.03    -- duree d'un calcul simfphys a 66 ticks/s, ou les fiches ont ete reglees (s)
local GRIP_ARRIERE = -0.1   -- vehicules de STABLE : part d'adherence enlevee a l'avant et donnee a l'arriere
local GRIP_STABLE = 70      -- adherence minimale des STABLE regles comme des voitures (celle du WC52)

-- Plus d'adherence a l'arriere qu'a l'avant, contre le tete-a-queue braque a fond (mesure sur les Willys, le WC51, le Blitz de
-- base et le Schwimmwagen ; les autres Blitz y sont par prudence).
local STABLE = {
	panpito_wc51 = true, panpito_schwimmwagen = true,
	panpito_willys_mb = true, panpito_willys_mb_30cal = true, panpito_willys_mb_50cal = true, panpito_willys_mb_sanitaire = true,
	panpito_blitz3_6 = true, panpito_blitz3_6_fuel = true, panpito_blitz3_6_art_ammo = true,
	panpito_blitz3_6_flak30 = true, panpito_blitz3_6_radio = true, panpito_blitz3_6_sanitaire = true,
}

-- Paire de roues motrices cachees au milieu (chenille ou chassis) : meme rayon que l'arriere, bas de roue sur la ligne
-- avant-arriere. x choisi d'apres la collision du modele (.phy) pour passer le plus gros dos d'ane possible.
local MILIEU = {
	-- { x, y gauche, y droite, z }
	panpito_blitz3_6_art_ammo = { 16.2, 34.6, -35.4, 19.6 },
	panpito_blitz3_6_flak30 = { 6.9, 35.0, -35.0, 19.6 },
	panpito_blitz3_6_fuel = { 5.7, 35.0, -35.0, 19.4 },
	panpito_blitz3_6_radio = { 5.7, 35.0, -35.0, 19.5 },
	panpito_blitz3_6_sanitaire = { 1.1, 35.0, -35.0, 19.5 },
	panpito_citroen_7_ger = { 5.6, 34.0, -33.9, 16.4 },
	panpito_ford_gpa = { -2.8, 30.0, -30.0, 16.9 },
	panpito_kettenkrad = { 1.0, 20.9, -21.0, 15.2 },
	panpito_m13_mgmc = { -21.9, 36.4, -36.4, 23.0 },
	panpito_m15a1_cgmc = { -21.9, 36.4, -36.4, 22.8 },
	panpito_m16_mgmc = { -21.9, 36.4, -36.4, 22.9 },
	panpito_m21_mortar_carrier = { -21.9, 36.4, -36.4, 22.8 },
	panpito_m2_halftrack = { -21.9, 36.4, -36.4, 23.1 },
	panpito_m3_ambulance = { -21.9, 36.4, -36.4, 23.2 },
	panpito_m3_gmc = { -21.9, 36.4, -36.4, 22.8 },
	panpito_m3_halftrack = { -21.9, 36.4, -36.4, 23.2 },
	panpito_m3a1_commander = { 4.0, 36.8, -36.9, 19.8 },
	panpito_m3a1_gmc = { -21.9, 36.4, -36.4, 22.8 },
	panpito_m3a1_halftrack = { -21.9, 36.4, -36.4, 23.2 },
	panpito_m3a1_scout = { 4.0, 36.8, -36.9, 19.8 },
	panpito_m3a1_transport = { 4.0, 36.8, -36.9, 19.8 },
	panpito_m4a1_mortar_carrier = { -21.9, 36.4, -36.4, 23.0 },
	panpito_m5_hst = { -14.3, 43.0, -42.8, 16.9 },
	panpito_opel_maultier = { -9.9, 37.4, -37.8, 21.5 },
	panpito_panzerwerfer42 = { -12.7, 39.4, -39.4, 22.8 },
	panpito_sdkfz10 = { 9.9, 38.3, -38.2, 20.0 },
	panpito_sdkfz10_4 = { 4.8, 39.0, -39.2, 20.2 },
	panpito_sdkfz10_pak38 = { 9.9, 38.3, -38.2, 20.0 },
	panpito_sdkfz222a = { -1.2, 36.2, -36.3, 18.8 },
	panpito_sdkfz231 = { -1.7, 35.8, -35.8, 16.3 },
	panpito_sdkfz250a_1 = { -4.4, 38.3, -38.3, 18.3 },
	panpito_sdkfz250a_3 = { -4.4, 38.3, -38.3, 18.3 },
	panpito_sdkfz250a_9 = { -4.5, 38.5, -38.4, 18.8 },
	panpito_sdkfz251b = { 5.9, 35.6, -35.2, 15.7 },
	panpito_sdkfz251c = { 3.7, 35.5, -35.5, 12.4 },
	panpito_sdkfz251c_2 = { 3.7, 35.5, -35.5, 12.4 },
	panpito_sdkfz251d_1 = { 12.7, 35.8, -35.8, 16.2 },
	panpito_sdkfz251d_16 = { 7.4, 35.8, -35.8, 15.9 },
	panpito_sdkfz251d_17 = { 7.4, 35.8, -35.8, 15.8 },
	panpito_sdkfz251d_1_stuka = { 12.7, 35.8, -35.8, 15.8 },
	panpito_sdkfz251d_21 = { 2.2, 35.8, -35.8, 16.0 },
	panpito_sdkfz251d_22 = { 7.4, 35.8, -35.8, 16.2 },
	panpito_sdkfz6_2 = { -0.9, 41.7, -39.9, 21.3 },
	panpito_sdkfz6_cargo = { -7.6, 41.7, -39.9, 20.4 },
	panpito_sdkfz8_flak18 = { -2.8, 46.0, -46.0, 23.3 },
	panpito_t19_hmc = { -21.9, 36.4, -36.4, 22.8 },
}

local L = list.GetForEdit("simfphys_vehicles")

-- duree reelle entre deux calculs simfphys (ENT:Think : NextTick = CurTime() + 0.025, arrondi au tick suivant)
local function PasReel()
	local ti = engine.TickInterval()
	return (math.floor(0.025 / ti + 1e-4) + 1) * ti
end

local function Poussee(masse)
	return 185 * math.max(1, masse / MASSE_REF)
end

for classe, V in pairs(L) do
	local m = string.StartWith(classe, "panpito_") and istable(V) and V.Members
	if not (m and m.Mass and m.PeakTorque and m.Gears and m.DifferentialGear) then continue end
	if m.LBDH_Conduite then continue end
	m.LBDH_Conduite = true

	local mil = MILIEU[classe]
	if mil and not m.CustomWheelPosML then
		-- roues cote serveur seulement : l'apercu du parc (client) ne doit pas les dessiner
		if SERVER then
			m.CustomWheelPosML = Vector(mil[1], mil[2], mil[4])
			m.CustomWheelPosMR = Vector(mil[1], mil[3], mil[4])
		end
		-- Gredwitch additionne les roues 3+5 et 4+6 : chenilles et galets defileraient deux fois trop vite
		local G = gred and gred.simfphys and gred.simfphys[classe]
		local T = G and G.Tracks
		if T and T.Divider then T.Divider = T.Divider * 2 end
		if G and T and G.OnCSTick then
			local origine = G.OnCSTick
			G.OnCSTick = function(vehicle, ...)
				local g, d = vehicle.trackspin_l, vehicle.trackspin_r
				vehicle.trackspin_l, vehicle.trackspin_r = (g or 0) * 0.5, (d or 0) * 0.5
				origine(vehicle, ...)
				vehicle.trackspin_l, vehicle.trackspin_r = g, d
			end
		end
	end

	if SERVER then
		-- sans Maj, l'embrayage automatique patine tant que le regime est sous 2 x PowerbandStart (Clutch = PowerbandStart / RPM - 0.5) :
		-- W seul ne transmettait en cote qu'environ la moitie du couple. Un seuil proche du ralenti le fait coller plus tot.
		if m.PowerbandStart and m.IdleRPM then m.PowerbandStart = math.min(m.PowerbandStart, m.IdleRPM * 1.2) end
		if STABLE[classe] and m.MaxGrip then
			-- WC51 et Blitz 3,6 t de base : camions regles comme des voitures ; memes valeurs que le WC52 (meme chassis que le WC51)
			if (m.PowerBias or 0) > 0 and m.Mass > 2000 then
				m.PowerBias = -0.3
				m.MaxGrip = math.max(m.MaxGrip, GRIP_STABLE)
			end
			m.GripOffset = GRIP_ARRIERE * m.MaxGrip -- simfphys : avant = MaxGrip + GripOffset, arriere = MaxGrip - GripOffset
		end
		local roues = m.CustomWheelPosML and 6 or 4
		local pb = m.PowerBias or 0
		local parts = (1 - pb) + (roues - 2) * (1 + pb) * 0.5 -- somme des parts de couple (simfunc.lua, PowerBiasMul)
		local masse = m.Mass * (0.9375 + roues / 32)          -- caisse 0,75 + lest 0,1875 + roues 1/32 chacune
		local acc = 0.5 * m.PeakTorque / (m.Gears[3] * m.DifferentialGear * 50) * parts * Poussee(m.Mass) / PAS_REGLAGE / masse
		local voulu = 600 * math.sin(math.rad(PENTE_MAINTIEN))
		if acc < voulu then m.PeakTorque = m.PeakTorque * math.min(voulu / acc, COUPLE_MAX) end
	end
end

if SERVER then
	hook.Add("simfphysOnSpawn", "panpito_conduite", function(ent)
		local classe = ent.GetSpawn_List and ent:GetSpawn_List() or ""
		if not string.StartWith(classe, "panpito_") then return end
		-- lu par simfphys (simfunc.lua, ENT:SimulateWheels) a la place de 185
		ent.LBDH_PousseeRoue = Poussee(ent.Mass or MASSE_REF) * PasReel() / PAS_REGLAGE
		if not MILIEU[classe] then return end
		timer.Simple(0.2, function()
			if not (IsValid(ent) and ent.GhostWheels) then return end
			for i = 5, 6 do
				local w = ent.GhostWheels[i]
				if IsValid(w) then w:SetNoDraw(true) end
			end
		end)
	end)
end

