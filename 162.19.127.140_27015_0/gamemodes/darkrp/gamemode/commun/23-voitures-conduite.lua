-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/23-voitures-conduite.lua














KAVEN = KAVEN or {}
KAVEN.Conduite = KAVEN.Conduite or {}
local C = KAVEN.Conduite

C.Nitro = false











local DIRECTION_M5 = { degreesSlow = 40, degreesFast = 9, speedSlow = 5, speedFast = 50 }
C.Reglages = {



	kvn_camaro_ledoux = { puissance = 0.8, vitesse = 0.8 },
	audi_rs7_2020_mlw = {
		modele = "models/mlw/audi_rs7.mdl",
		puissance = 780 / 624,
		vitesse = 150 / 120,
		freins = 1.3,
		direction = {
			degreesSlow = 40, degreesFast = 7, speedSlow = 2, speedFast = 60,
			steeringRateSlow = 2.9, steeringRateFast = 2,
			turnThrottleReduceSlow = 0.01, turnThrottleReduceFast = 0.6,
		},

		ressorts = { { springConstant = 110, springDamping = 0.8, springDampingCompression = 5.7 },
			{ springConstant = 115, springDamping = 0.8, springDampingCompression = 5.7 } },
	},




	bugatti_chiron_mansory_centuria = { direction = DIRECTION_M5 },
	crsk_audi_rs6_milltek = { direction = DIRECTION_M5 },
	ctv_bmw_m8 = { direction = DIRECTION_M5 },
	ctv_rr_cullinan = { direction = DIRECTION_M5 },
	ferrari_laferrari_lw = { direction = DIRECTION_M5 },
	jesko_absolut = { direction = DIRECTION_M5 },






















	kvn_gn_duster = {
		modele = "models/lonewolfie/dacia_duster.mdl",
		direction = {
			degreesSlow = 40, degreesFast = 12, speedSlow = 5, speedFast = 65,
			steeringRateSlow = 2.7, steeringRateFast = 1.5, steeringRestRateSlow = 2.7, steeringRestRateFast = 1.5,
			brakeSteeringRateFactor = 2, turnThrottleReduceFast = 0.5,
		},
	},
}


















C.KMH = 0.09144
C.MPH_KMH = 1.6093
C.VitessePrix = { prix0 = 60000, kmh0 = 140, prix1 = 10000000, kmh1 = 300 }
C.HorsEchelle = { porcycletdm = true, merc_sprinter_swb_lw = true, merc_sprinter_boxtruck_lw = true,
	scania09jigtdm = true, volvofh16shorttdm = true }
C.Vitesses = C.Vitesses or {}


function C.KmhPourPrix(prix)
	local V = C.VitessePrix
	local f = math.log(prix / V.prix0) / math.log(V.prix1 / V.prix0)
	return math.floor(V.kmh0 + (V.kmh1 - V.kmh0) * f + 0.5)
end

if SERVER then
	util.AddNetworkString("kvn_conduite_vitesses")



	function C.CalculerVitesses()
		local K = KAVEN.Concession
		if not (K and istable(K.Voitures)) then return false end
		local t = {}
		for _, v in ipairs(K.Voitures) do
			local classe, prix = v[1], tonumber(v[3]) or 0
			if prix > 0 and not C.HorsEchelle[classe] then t[classe] = C.KmhPourPrix(prix) end
		end
		C.Vitesses = t
		return true
	end

	function C.EnvoyerVitesses(qui)
		if not next(C.Vitesses) then return end
		local brut = util.Compress(util.TableToJSON(C.Vitesses) or "{}") or ""
		net.Start("kvn_conduite_vitesses")
		net.WriteUInt(#brut, 16)
		net.WriteData(brut, #brut)
		if qui then net.Send(qui) else net.Broadcast() end
	end


	function C.VitesseParScript(script)
		if not isstring(script) then return nil end
		script = string.lower(script)
		local V = list.Get("Vehicles")
		for classe, kmh in pairs(C.Vitesses) do
			local d = V[classe]
			local s = d and d.KeyValues and d.KeyValues.vehiclescript
			if isstring(s) and string.lower(s) == script then return kmh end
		end
		return nil
	end



	function C.ClasseConduite(veh)
		local comme = veh.KavenConduiteComme
		if istable(comme) and isstring(comme.classe) then return comme.classe end
		return isfunction(veh.GetVehicleClass) and veh:GetVehicleClass() or ""
	end





	function C.VitesseDe(veh)
		if not next(C.Vitesses) then C.CalculerVitesses() end
		local classe = C.ClasseConduite(veh)
		local kmh = C.Vitesses[classe]
		if kmh then return kmh end

		local comme = veh.KavenConduiteComme
		local prix = istable(comme) and tonumber(comme.prix)
		if prix and prix > 0 and not C.HorsEchelle[classe] then return C.KmhPourPrix(prix) end
		local VO = KAVEN.Statue and KAVEN.Statue.VoitureOr
		if VO and ((VO.Config and classe == VO.Config.Classe) or veh:GetNW2String("kvn_voiture_or", "") ~= "") then
			local v = isfunction(VO.Voiture) and VO.Voiture()
			return C.VitesseParScript(v and v.script)
		end
		return nil
	end


	hook.Add("InitPostEntity", "kaven_conduite_vitesses", function()
		timer.Simple(1, function() if C.CalculerVitesses() then C.EnvoyerVitesses() end end)
	end)
	hook.Add("PlayerInitialSpawn", "kaven_conduite_vitesses", function(ply)
		timer.Simple(8, function() if IsValid(ply) then C.EnvoyerVitesses(ply) end end)
	end)
else
	net.Receive("kvn_conduite_vitesses", function()
		local n = net.ReadUInt(16)

		local t = util.JSONToTable(util.Decompress(net.ReadData(n), 1048576) or "") or {}
		if istable(t) then C.Vitesses = t end
	end)



	function C.PoserFiche()
		local S = istable(RCD) and istable(RCD.SettingsSlider) and RCD.SettingsSlider.default
		if not istable(S) then return false end
		local function classe()
			local sel = RCD.ClientTable and RCD.ClientTable.vehicleSelected
			return sel and sel.class
		end
		for _, l in ipairs(S) do
			if l.name == "maxSpeed" and not l.kvnOrigine then
				l.kvnOrigine = l.func
				l.max = 320
				l.func = function(tbl)
					local kmh = C.Vitesses[classe() or ""]
					if kmh then return kmh end
					local mph = l.kvnOrigine(tbl)
					return math.floor((tonumber(mph) or 0) * C.MPH_KMH + 0.5)
				end
			elseif l.name == "horsePower" and not l.kvnOrigine then
				l.kvnOrigine = l.func
				l.func = function(tbl)
					local cv = tonumber(l.kvnOrigine(tbl)) or 0
					local cl = classe() or ""
					local r = C.Reglages[cl]
					if r and r.puissance then cv = cv * r.puissance end
					local kmh = C.Vitesses[cl]
					local mph = tbl and tbl.engine and tonumber(tbl.engine.maxspeed)
					if kmh and mph and mph > 0 then cv = cv * math.max(1, kmh / (mph * C.MPH_KMH)) end
					return math.floor(cv + 0.5)
				end
			end
		end
		return true
	end
	if not C.PoserFiche() then
		hook.Add("InitPostEntity", "kaven_conduite_fiche", function()
			if not C.PoserFiche() then timer.Simple(5, C.PoserFiche) end
		end)
	end
end

if SERVER then
	function C.PoserNitro()
		if not (istable(RCD) and isfunction(RCD.SetBoost)) then return false end
		if RCD.SetBoost == C.NitroEnveloppe then return true end
		C.NitroOrigine = RCD.SetBoost
		C.NitroEnveloppe = function(...)
			if not C.Nitro then return end
			return C.NitroOrigine(...)
		end
		RCD.SetBoost = C.NitroEnveloppe
		return true
	end
	if not C.PoserNitro() then
		hook.Add("InitPostEntity", "kaven_conduite_nitro", function()
			if not C.PoserNitro() then timer.Simple(5, C.PoserNitro) end
		end)
	end
end



if SERVER then

	C.ReglageParModele = {}
	for _, r in pairs(C.Reglages) do
		if r.modele then C.ReglageParModele[string.lower(r.modele)] = r end
	end


	function C.ReglageDe(veh)
		local classe = C.ClasseConduite(veh)
		return C.Reglages[classe] or C.ReglageParModele[string.lower(veh:GetModel() or "")]
	end



	function C.Appliquer(veh)
		if not IsValid(veh) or veh:GetClass() ~= "prop_vehicle_jeep" or veh.KavenConduite then return false end
		local r = C.ReglageDe(veh)
		local kmh = C.VitesseDe(veh)
		if not (r or kmh) or not isfunction(veh.GetVehicleParams) then return false end
		r = r or {}
		local ok, p = pcall(veh.GetVehicleParams, veh)
		if not (ok and istable(p) and istable(p.engine) and istable(p.steering) and istable(p.axles)) then return false end
		veh.KavenConduite = true
		local e = p.engine
		if r.puissance and isnumber(e.horsepower) then e.horsepower = e.horsepower * r.puissance end
		if kmh and isnumber(e.maxSpeed) and e.maxSpeed > 0 then



			if veh:GetNW2String("kvn_voiture_or", "") ~= "" then
				local VO = KAVEN.Statue and KAVEN.Statue.VoitureOr
				local m = VO and VO.Concession and VO.Concession.Moteur
				kmh = kmh * (m and m.vitesse or 1)
			end

			local voulu = kmh / C.KMH
			local k = voulu / e.maxSpeed
			e.maxSpeed = voulu
			if k > 1 and isnumber(e.horsepower) then e.horsepower = e.horsepower * k end
		elseif r.vitesse and isnumber(e.maxSpeed) then
			e.maxSpeed = e.maxSpeed * r.vitesse
		end
		for k, v in pairs(r.direction or {}) do
			if p.steering[k] ~= nil then p.steering[k] = v end
		end
		for i, a in ipairs(p.axles) do
			if r.freins and isnumber(a.brakeFactor) then a.brakeFactor = a.brakeFactor * r.freins end
			local su, voulu = a.suspension, r.ressorts and r.ressorts[math.min(i, #r.ressorts)]
			if istable(su) and voulu then
				for k, v in pairs(voulu) do
					if su[k] ~= nil then su[k] = v end
				end
			end
		end
		veh:SetVehicleParams(p)
		return true
	end



	hook.Add("OnEntityCreated", "kaven_conduite_reglages", function(ent)
		if not IsValid(ent) or ent:GetClass() ~= "prop_vehicle_jeep" then return end
		timer.Simple(0, function() C.Appliquer(ent) end)
	end)
end




















C.Scripts = {

	audir8tdm = "scripts/vehicles/kaven/audir8tdm_v2.txt",
	bmw1mtdm = "scripts/vehicles/kaven/bmw1mtdm.txt",
	bmw_340itdm = "scripts/vehicles/kaven/bmw_340itdm.txt",
	bugatti_chiron_mansory_centuria = "scripts/vehicles/kaven/bugatti_chiron_mansory_centuria_v2.txt",
	c32amgtdm = "scripts/vehicles/kaven/c32amgtdm.txt",
	courier_trucktdm = "scripts/vehicles/kaven/courier_trucktdm.txt",
	crsk_audi_rs6_milltek = "scripts/vehicles/kaven/crsk_audi_rs6_milltek.txt",
	ctv_bmw_m8 = "scripts/vehicles/kaven/ctv_bmw_m8.txt",
	ctv_mercedes_w213_brabus = "scripts/vehicles/kaven/ctv_mercedes_w213_brabus.txt",
	ctv_rr_cullinan = "scripts/vehicles/kaven/ctv_rr_cullinan.txt",
	electric_gokart = "scripts/vehicles/kaven/electric_gokart.txt",
	ferrari_458_lw = "scripts/vehicles/kaven/ferrari_458_lw_v2.txt",
	ferrari_laferrari_lw = "scripts/vehicles/kaven/ferrari_laferrari_lw_v2.txt",
	jesko_absolut = "scripts/vehicles/kaven/jesko_absolut.txt",
	kvn_brabus_mocro = "scripts/vehicles/kaven/kvn_brabus_mocro.txt",
	kvn_gn_kuga = "scripts/vehicles/kaven/kvn_gn_kuga.txt",
	mer300seltdm = "scripts/vehicles/kaven/mer300seltdm.txt",
	mer300slgulltdm = "scripts/vehicles/kaven/mer300slgulltdm.txt",
	mer_g65 = "scripts/vehicles/kaven/mer_g65.txt",
	merc_sprinter_boxtruck_lw = "scripts/vehicles/kaven/merc_sprinter_boxtruck_lw.txt",
	merc_sprinter_swb_lw = "scripts/vehicles/kaven/merc_sprinter_swb_lw.txt",

	rs4avanttdm = "scripts/vehicles/kaven/rs4avanttdm.txt",

	["911_turbo_s"] = "scripts/vehicles/kaven/911_turbo_s.txt",
	crsk_aston_db11_2017 = "scripts/vehicles/kaven/crsk_aston_db11_2017.txt",
	crsk_honda_nsx_2017 = "scripts/vehicles/kaven/crsk_honda_nsx_2017.txt",
	gt2rs = "scripts/vehicles/kaven/gt2rs.txt",
	lykan_hypersport_lw = "scripts/vehicles/kaven/lykan_hypersport_lw.txt",
	r4_675 = "scripts/vehicles/kaven/r4_675.txt",
	senna_gtr = "scripts/vehicles/kaven/senna_gtr.txt",
	svj_63 = "scripts/vehicles/kaven/svj_63.txt",
}

if SERVER then


	function C.PoserScripts()
		local L = list.GetForEdit("Vehicles")
		local R = istable(RCD) and istable(RCD.VehiclesList) and RCD.VehiclesList or {}
		local n = 0
		for classe, s in pairs(C.Scripts) do
			if file.Exists(s, "GAME") and L[classe] then
				n = n + 1
				for _, t in ipairs({ L[classe], R[classe] }) do
					if istable(t) then
						t.KeyValues = istable(t.KeyValues) and t.KeyValues or {}
						t.KeyValues.vehiclescript = s
					end
				end
			end
		end
		return n
	end
	C.PoserScripts()


	hook.Add("InitPostEntity", "kaven_conduite_scripts", function()
		C.PoserScripts()
		timer.Simple(15, C.PoserScripts)
		timer.Simple(90, C.PoserScripts)
	end)
end

