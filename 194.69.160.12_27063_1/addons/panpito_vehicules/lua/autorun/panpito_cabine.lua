-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_cabine.lua
-- Sons de cabine des vehicules Panpito (genere par panpito/cabine_lua.py, 27/10 nuit, sa demande :
-- « qu'on ait vraiment l'impression d'etre dans une cabine de char, comme Hell Let Loose : le bruit de moteur constant
-- a l'interieur » + « un son quand tu rentres dans le char »).
-- Client : a bord en vue interieure, boucles moteur INTERIEURES (Hell Let Loose : Puma pour l'Axe, M8 pour les US,
-- cabine de camion) en fondu ralenti / moyen / haut regime selon le regime simfphys, cliquetis de tolerie selon la
-- vitesse, ambiance de caisse ; le moteur exterieur simfphys du vehicule baisse a la part « f ». Sons non spatialises
-- (niveau 0), prefixe « # » : hors DSP. Reglages : panpito_cabine 0/1, panpito_cabine_volume (1 = normal).
-- Serveur : a l'entree, trappe (blindes), portiere (conducteur des vehicules a portiere animee) ou montee.
Panpito_Cabine = {
	["panpito_blitz3_6"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_blitz3_6_art_ammo"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_blitz3_6_flak30"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_blitz3_6_fuel"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_blitz3_6_radio"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_blitz3_6_sanitaire"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_cckw"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_cckw_art_ammo"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_cckw_engineer"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_cckw_engineer_late"] = { m = "camion", f = 0.4, e = "montee", ec = "portiere" },
	["panpito_cckw_fuel"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_cckw_redball"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_citroen_7_ger"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_ford_gpa"] = { e = "montee", ec = "montee" },
	["panpito_kettenkrad"] = { e = "montee", ec = "montee" },
	["panpito_kfz15"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_kfz70"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_kubelwagen"] = { e = "montee", ec = "montee" },
	["panpito_kubelwagen_dak"] = { e = "montee", ec = "montee" },
	["panpito_kubelwagen_mg"] = { e = "montee", ec = "montee" },
	["panpito_m13_mgmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m15a1_cgmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m16_mgmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m20"] = { m = "us", r = 2, a = true, f = 0.25, e = "trappe", ec = "trappe" },
	["panpito_m21_mortar_carrier"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m2_halftrack"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3_ambulance"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3_gmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3_halftrack"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3a1_commander"] = { m = "us", r = 2, a = true, f = 0.25, e = "trappe", ec = "portiere" },
	["panpito_m3a1_gmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3a1_halftrack"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m3a1_scout"] = { m = "us", r = 2, a = true, f = 0.25, e = "trappe", ec = "portiere" },
	["panpito_m3a1_transport"] = { m = "us", r = 2, a = true, f = 0.25, e = "trappe", ec = "portiere" },
	["panpito_m4a1_mortar_carrier"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_m5_hst"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_m6_gmc"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_m8_greyhound"] = { m = "us", r = 2, a = true, f = 0.25, e = "trappe", ec = "trappe" },
	["panpito_opel_maultier"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_panzerwerfer42"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_schwimmwagen"] = { e = "montee", ec = "montee" },
	["panpito_sdkfz10"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz10_4"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz10_pak38"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz222a"] = { m = "ger", r = 2, a = true, f = 0.25, e = "trappe", ec = "portiere" },
	["panpito_sdkfz231"] = { m = "ger", r = 2, a = true, f = 0.25, e = "trappe", ec = "portiere" },
	["panpito_sdkfz250a_1"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz250a_3"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz250a_9"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251b"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251c"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251c_2"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_16"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_17"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_1"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_1_stuka"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_21"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz251d_22"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz6_2"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz6_cargo"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz7"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_sdkfz8_flak18"] = { m = "ger", r = 1, a = true, f = 0.45, e = "montee", ec = "montee" },
	["panpito_t19_hmc"] = { m = "us", r = 1, a = true, f = 0.45, e = "montee", ec = "portiere" },
	["panpito_wc51"] = { e = "montee", ec = "montee" },
	["panpito_wc52_50cal"] = { m = "camion", f = 0.4, e = "montee", ec = "montee" },
	["panpito_willys_mb"] = { e = "montee", ec = "montee" },
	["panpito_willys_mb_30cal"] = { e = "montee", ec = "montee" },
	["panpito_willys_mb_50cal"] = { e = "montee", ec = "montee" },
	["panpito_willys_mb_sanitaire"] = { e = "montee", ec = "montee" },
}
local NB = { trappe = 3, portiere = 4, montee = 3 }

if SERVER then
	hook.Add("PlayerEnteredVehicle", "panpito_cabine", function(ply, pod)
		local veh = IsValid(pod) and pod:GetParent()
		if not (IsValid(veh) and veh.GetSpawn_List) then return end
		local c = Panpito_Cabine[veh:GetSpawn_List()]
		if not c then return end
		local s = (veh.GetDriverSeat and veh:GetDriverSeat() == pod) and c.ec or c.e
		if not s or not NB[s] then return end
		pod:EmitSound("panpito/cabine/" .. s .. math.random(NB[s]) .. ".wav", 75, math.random(95, 105), 1)
	end)
	return
end

local CV = CreateClientConVar("panpito_cabine", "1", true, false, "Sons de cabine des vehicules Panpito (0 = coupes)")
local CVV = CreateClientConVar("panpito_cabine_volume", "1", true, false, "Volume des sons de cabine Panpito (1 = normal)")
local MOTEUR = { "Idle", "LowRPM", "HighRPM", "Valves" }
local etat

local function Arreter()
	if not etat then return end
	for _, s in pairs(etat.sons) do s:FadeOut(0.4) end
	if IsValid(etat.veh) then etat.veh.LBDH_Assourdi = nil end
	etat = nil
end

-- moteur exterieur simfphys de CE vehicule assourdi en vue interieure : apres chaque reglage de volume de simfphys
local function Envelopper(veh)
	if veh.LBDH_CabineOrig then return end
	veh.LBDH_CabineOrig = veh.ManageSounds
	veh.ManageSounds = function(self, ...)
		self.LBDH_CabineOrig(self, ...)
		local k = self.LBDH_Assourdi
		if not k or k >= 1 then return end
		for _, n in ipairs(MOTEUR) do
			local p = self[n]
			if p and p:IsPlaying() then p:ChangeVolume(p:GetVolume() * k) end
		end
	end
end

local function Regler(nom, vol, pitch)
	local s = etat.sons[nom]
	if not s then return end
	s:ChangeVolume(math.Clamp(vol, 0, 1), 0.15)
	s:ChangePitch(math.Clamp(pitch, 60, 160), 0.15)
end

hook.Add("Think", "panpito_cabine", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local pod = ply:GetVehicle()
	local veh = IsValid(pod) and pod:GetParent()
	local c = IsValid(veh) and veh.GetSpawn_List and Panpito_Cabine[veh:GetSpawn_List()]
	if not (c and c.m and CV:GetBool()) then
		if etat then Arreter() end
		return
	end
	if not etat or etat.veh ~= veh then
		Arreter()
		etat = { veh = veh, sons = {} }
		local function Boucle(cle, fichier)
			local s = CreateSound(ply, "#panpito/cabine/" .. fichier .. ".wav")
			s:SetSoundLevel(0)
			s:PlayEx(0, 100)
			etat.sons[cle] = s
		end
		Boucle("ralenti", c.m .. "_ralenti")
		Boucle("moyen", c.m .. "_moyen")
		Boucle("haut", c.m .. "_haut")
		if c.r then Boucle("cliq", "cliquetis" .. c.r) end
		if c.a then Boucle("amb", "ambiance") end
		Envelopper(veh)
	end
	local interieur = not pod:GetThirdPersonMode()
	local base = CVV:GetFloat() * (interieur and 1 or 0.3)
	veh.LBDH_Assourdi = interieur and c.f or nil
	local idle, lim = veh:GetIdleRPM(), math.max(veh:GetLimitRPM(), 1)
	local rpm = veh.GetRPM and veh:GetRPM() or veh:GetFlyWheelRPM()
	local marche = veh:GetFlyWheelRPM() > 0 and 1 or 0
	local x = math.Clamp((rpm - idle) / math.max(lim - idle, 1), 0, 1)
	local charge = 0.75 + 0.25 * veh:GetThrottle()
	-- fondu des trois regimes : ralenti jusqu'a 30 % du regime, haut regime au-dela de 45 %
	local wR = math.Clamp(1 - x / 0.3, 0, 1)
	local wH = math.Clamp((x - 0.45) / 0.35, 0, 1)
	local wM = math.Clamp(1 - wR - wH, 0, 1)
	local v = base * marche
	Regler("ralenti", v * wR * 0.9, 95 + x * 30)
	Regler("moyen", v * wM * charge, 85 + x * 35)
	Regler("haut", v * wH * charge, 80 + x * 30)
	local vitesse = math.Clamp(veh:GetVelocity():Length() / 600, 0, 1)
	Regler("cliq", base * vitesse * 0.8, 90 + vitesse * 15)
	Regler("amb", base * (0.25 + 0.2 * vitesse), 100)
end)

