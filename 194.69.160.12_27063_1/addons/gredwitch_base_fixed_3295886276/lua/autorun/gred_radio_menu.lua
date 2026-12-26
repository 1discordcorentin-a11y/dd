-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/autorun/gred_radio_menu.lua
--[[---------------------------------------------------------------------------
	Gredwitch vehicle radio - frequency menu + radio_ww2 compatibility

	Provides the missing client menu (OpenRadioMenu) that the server's
	ALT + RIGHT-CLICK control opens through "gred_net_radio_open_menu", plus the
	server handler that applies the chosen frequency back onto the seat.

	The menu is built with the native LimuleLib UI (LimuleLib.UI.CreateStringRequest)
	so it matches the rest of the server's interface, with a plain-Derma fallback.

	The seat's "Channel" networked var is kept on the SAME integer scale used by
	the radio_ww2 addons (radio_ww2_sv / radio_ww2_fixe_linked):

		channel (int) = math.Round((freq - 90) * 100)   -- freq 90.01 .. 99.99 MHz
		freq          = 90 + channel / 100

	DEBUG: set the convar "gred_radio_debug" to 0 to silence the [GRED RADIO]
	console output once everything works. Client command "gred_radio_debug_state"
	dumps the radio state of the seat you are currently sitting in.

	NOTE: re-enabling the radio + the "give the last seat a radio if the vehicle has
	none" policy are handled below by ApplyTankRadioPolicy (it mutates the shared
	gred.simfphys seat configs on both realms). LimuleLib's old LimuleLib_DisableTankRadio
	hook (which forced HasRadio = false) has been removed from sh_starting.lua.
	OpenRadioMenu is intentionally kept *local* so the legacy
	bare-key handler in gred_cl_simfphys_functions.lua (gated on a *global*
	OpenRadioMenu) stays disabled; all radio input flows through the server-side
	ALT-modifier scheme (HandleSeats).
-----------------------------------------------------------------------------]]

if SERVER then AddCSLuaFile() end

CreateConVar("gred_radio_debug", "0", FCVAR_ARCHIVE, "Affiche les logs debug [GRED RADIO]")

local function dprint(...)
	local cv = GetConVar("gred_radio_debug")
	if cv and cv:GetBool() then
		print("[GRED RADIO]" .. (SERVER and " [SV]" or " [CL]"), ...)
	end
end

-- Bannière de chargement (toujours affichée) : permet de vérifier QUELLE version
-- tourne réellement sur le serveur. Si ce tag ne s'affiche pas au démarrage,
-- c'est que le fichier n'a pas été ré-uploadé / le serveur pas redémarré.
print("[GRED RADIO] gred_radio_menu.lua chargé — build 2026-06-17-G (" .. (SERVER and "SERVEUR" or "CLIENT") .. ")")

local FREQ_MIN = 90.01
local FREQ_MAX = 99.99

local function FreqToChannel(freq)
	freq = math.Clamp(tonumber(freq) or FREQ_MIN, FREQ_MIN, FREQ_MAX)
	return math.Clamp(math.Round((freq - 90) * 100), 1, 999)
end

local function ChannelToFreq(chan)
	return 90 + (tonumber(chan) or 1) / 100
end

local function GetVehicleRoot(seat)
	if not IsValid(seat) then return nil end
	local root = seat:GetParent()
	if not IsValid(root) then return nil end

	local parent = root:GetParent()
	local limit = 0
	while IsValid(parent) and limit < 5 do
		root = parent
		parent = root:GetParent()
		limit = limit + 1
	end
	return root
end

-- BLACKLIST : véhicules Gredwitch qui ne doivent PAS recevoir de radio.
-- Par défaut tous les véhicules dans gred.simfphys reçoivent une radio.
-- Ajoutez ici les SpawnNames des véhicules à exclure.
GredRadio_Blacklist = {
	-- ["gred_simfphys_some_vehicle"] = true,
}

-- Vérifie si un véhicule Gredwitch est éligible à la radio
local function IsGredVehicleWithRadio(spawnName)
	if not spawnName then return false end
	if GredRadio_Blacklist[spawnName] then return false end
	if not gred or not istable(gred.simfphys) then return false end
	return gred.simfphys[spawnName] ~= nil
end

----------------------------------------------------------------------
-- POLITIQUE RADIO (client + serveur)
-- Réactive la radio des chars Gredwitch et, si un véhicule n'a AUCUNE radio
-- d'origine, attribue une radio à sa DERNIÈRE place. On modifie directement les
-- configs gred.simfphys (sur les deux réalms) pour que le serveur ET le HUD
-- client soient d'accord. Indépendant de LimuleLib.
----------------------------------------------------------------------
local function ApplyTankRadioPolicy()
	if not gred or not istable(gred.simfphys) then
		dprint("Politique: gred.simfphys introuvable (gredwitch pas encore chargé ?)")
		return
	end
	if LimuleLib and LimuleLib.Config and LimuleLib.Config.RadioEnabled == false then
		dprint("Politique: RadioEnabled = false -> on ne touche à rien")
		return
	end

	local modes = { "ArcadeMode", "NormalMode" }
	local added, total = 0, 0

	for name, info in pairs(gred.simfphys) do
		if GredRadio_Blacklist[name] then continue end
		if istable(info) and istable(info.Seats) then
			total = total + 1
			local hasAny, lastID = false, nil

			for id, seatEntry in pairs(info.Seats) do
				if istable(seatEntry) then
					for _, mk in ipairs(modes) do
						local st = seatEntry[mk]
						if istable(st) and (st.HasRadio or st.IsCommander) then
							hasAny = true
						end
					end
					if isnumber(id) and (lastID == nil or id > lastID) then
						lastID = id
					end
				end
			end

			if not hasAny and lastID ~= nil then
				local seatEntry = info.Seats[lastID]
				if istable(seatEntry.ArcadeMode) then seatEntry.ArcadeMode.HasRadio = true end
				if istable(seatEntry.NormalMode) then seatEntry.NormalMode.HasRadio = true end
				added = added + 1
				dprint("Radio -> dernière place (id " .. tostring(lastID) .. ") du véhicule '" .. tostring(name) .. "'")
			end
		end
	end

	dprint("Politique radio appliquée :", added, "véhicule(s) équipé(s) /", total, "total gredwitch")
end

hook.Add("InitPostEntity", "GredRadio_TankPolicy", ApplyTankRadioPolicy)
-- Filet de sécurité si gred.simfphys se peuple après InitPostEntity
timer.Simple(5, ApplyTankRadioPolicy)

----------------------------------------------------------------------
-- SERVER
----------------------------------------------------------------------
if SERVER then
	util.AddNetworkString("gred_net_radio_setchannel")

	net.Receive("gred_net_radio_setchannel", function(len, ply)
		if not IsValid(ply) then return end

		-- light anti-spam
		ply.GredRadioNextSet = ply.GredRadioNextSet or 0
		if ply.GredRadioNextSet > CurTime() then return end
		ply.GredRadioNextSet = CurTime() + 0.15

		local freq = net.ReadFloat()
		dprint("setchannel recu de", ply, "freq demandee:", freq, "InVehicle:", ply:InVehicle())

		if not ply:InVehicle() then return end

		local seat = ply:GetVehicle()
		if not IsValid(seat) or not seat:GetNWBool("HasRadio") then
			dprint("REFUSE : siege invalide ou HasRadio=false", "seat:", seat, "HasRadio:", IsValid(seat) and seat:GetNWBool("HasRadio"))
			return
		end

		local channel = FreqToChannel(freq)
		
		-- Synchronise le canal uniquement sur les sièges radio du même véhicule
		local veh = ply.GetSimfphys and ply:GetSimfphys() or NULL
		if not IsValid(veh) then veh = GetVehicleRoot(seat) end

		local seats = {}
		if IsValid(veh) then
			if veh.GetDriverSeat then
				local d = veh:GetDriverSeat()
				if IsValid(d) then table.insert(seats, d) end
			end
			if istable(veh.pSeat) then
				for k, s in pairs(veh.pSeat) do
					if IsValid(s) then table.insert(seats, s) end
				end
			end
		end
		if next(seats) == nil then table.insert(seats, seat) end

		for _, s in ipairs(seats) do
			if IsValid(s) and s:GetNWBool("HasRadio") then
				s:SetNWInt("Channel", channel)
			end
		end

		seat:EmitSound("snd_jack_job_radioswitch.wav", 60, 100)
		dprint("OK -> Channel reglé sur", channel, "(", string.format("%.2f", ChannelToFreq(channel)), "MHz )")

		if LimuleLib and LimuleLib.Notify then
			LimuleLib.Notify(ply, "Fréquence radio réglée sur " .. string.format("%.2f", ChannelToFreq(channel)) .. " MHz", LIMULE_NOTIFY_SUCCESS)
		end
	end)

	----------------------------------------------------------------------
	-- HOOK VOIX : permet aux joueurs dans un véhicule Gredwitch avec radio
	-- de s'entendre entre eux ET avec les porteurs de la SWEP wep_radio_usa_ww2.
	-- Indépendant de la fonction Radioed() dans le fichier SWEP — on refait
	-- toute la logique ici pour être sûr que ça tourne.
	----------------------------------------------------------------------
	local function GetPlayerRadioState(ply)
		if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then
			return false, false, 0, false
		end

		-- 1) Radio du siège véhicule (prioritaire)
		if ply:InVehicle() then
			local seat = ply:GetVehicle()
			if IsValid(seat) and seat:GetNWBool("HasRadio") then
				return true, seat:GetNWBool("RadioActive"), seat:GetNWInt("Channel", 0), seat:GetNWBool("MicMuted")
			end
		end

		-- 2) Radio SWEP portée
		if ply:HasWeapon("wep_radio_usa_ww2") then
			local wep = ply:GetWeapon("wep_radio_usa_ww2")
			if IsValid(wep) and wep.GetActive and wep.GetChannel then
				local held = ply:GetActiveWeapon() == wep
				local earpiece = wep.GetEarpiece and wep:GetEarpiece() or false
				return true, wep:GetActive() and (held or earpiece), wep:GetChannel(), false
			end
		end

		return false, false, 0, false
	end

	hook.Add("PlayerCanHearPlayersVoice", "GredRadio_VehicleVoice", function(listener, speaker)
		local sHasRadio, sActive, sChannel, sMuted = GetPlayerRadioState(speaker)
		if not sHasRadio or not sActive or sMuted or sChannel <= 0 then return end

		local lHasRadio, lActive, lChannel = GetPlayerRadioState(listener)
		if not lHasRadio or not lActive or lChannel <= 0 then return end

		if sChannel == lChannel then
			dprint("VOIX OK:", speaker:Nick(), "->", listener:Nick(), "| canal:", sChannel)
			-- LBDH : clic et gresillement chez l'auditeur (lbdh_radio_bruit, radio_ww2_sv)
			if LBDH_RadioBruit and LBDH_RadioBruit.Marquer then LBDH_RadioBruit.Marquer(listener, speaker) end
			return true, false
		end
	end)

	-- FILET DE SÉCURITÉ (niveau entité) : à l'entrée dans un véhicule, si AUCUN
	-- siège n'a la radio, on l'ajoute directement sur l'entité de la dernière place.
	-- Marche quelle que soit la config gred.simfphys.
	hook.Add("PlayerEnteredVehicle", "GredRadio_EnsureSeat", function(ply, seat)
		timer.Simple(0.3, function()
			if not IsValid(ply) or not IsValid(seat) then return end

			-- Évite de donner une radio aux fesses des gens s'asseyant par terre/sur des chaises
			if seat.playerdynseat or seat:GetNWBool("playerdynseat") then return end

			local veh = ply.GetSimfphys and ply:GetSimfphys() or NULL
			if not IsValid(veh) then veh = GetVehicleRoot(seat) end

			if not IsValid(veh) or veh:IsPlayer() then return end

			-- Vérifie que le véhicule est un Gredwitch enregistré (auto-détection)
			local spawnName = veh.CachedSpawnList or veh:GetClass()
			if not IsGredVehicleWithRadio(spawnName) then return end

			-- Rassemble tous les sièges (conducteur + passagers)
			local seats = {}
			if IsValid(veh) then
				if veh.GetDriverSeat then
					local d = veh:GetDriverSeat()
					if IsValid(d) then seats[0] = d end
				end
				if istable(veh.pSeat) then
					for k, s in pairs(veh.pSeat) do
						if IsValid(s) then seats[k] = s end
					end
				end
			end
			if next(seats) == nil then seats[0] = seat end -- repli ultime

			local hasAny, maxk, lastSeat = false, nil, nil
			for k, s in pairs(seats) do
				if s:GetNWBool("HasRadio") then hasAny = true end
				if isnumber(k) and (maxk == nil or k > maxk) then maxk, lastSeat = k, s end
			end

			local cfgOK = not LimuleLib or not LimuleLib.Config or LimuleLib.Config.RadioEnabled ~= false

			-- Si aucune place du véhicule n'a encore de radio, on l'attribue à la dernière place par défaut (filet de sécurité)
			if not hasAny and cfgOK and IsValid(lastSeat) then
				lastSeat:SetNWBool("HasRadio", true)
				if lastSeat:GetNWInt("Channel", 0) <= 0 then lastSeat:SetNWInt("Channel", 1) end
				lastSeat:SetNWBool("MicMuted", false)
				hasAny = true
			end

			-- Active la radio sur le siège du joueur qui vient d'entrer
			-- (indispensable pour que Radioed() dans radio_ww2 reconnaisse le joueur)
			if seat:GetNWBool("HasRadio") then
				seat:SetNWBool("RadioActive", true)
				seat:SetNWBool("MicMuted", false)
				dprint("RadioActive activé sur le siège de", ply, "| HasRadio:", seat:GetNWBool("HasRadio"))
			end

			-- Si le véhicule possède des radios, on synchronise leur canal
			if hasAny then
				local sharedChannel = 1
				-- Récupère le premier canal configuré
				for k, s in pairs(seats) do
					if s:GetNWBool("HasRadio") then
						local ch = s:GetNWInt("Channel", 0)
						if ch > 0 then
							sharedChannel = ch
							break
						end
					end
				end

				-- Synchronise uniquement les sièges qui possèdent légitimement une radio
				for k, s in pairs(seats) do
					if s:GetNWBool("HasRadio") then
						if s:GetNWInt("Channel", 0) <= 0 then
							s:SetNWInt("Channel", sharedChannel)
						end
					end
				end
				dprint(">> Radio synchronisée uniquement sur les sièges radio du véhicule", veh, "| canal:", sharedChannel)
			end
		end)
	end)

	-- Commande serveur pour diagnostiquer l'état radio de tous les joueurs en véhicule
	concommand.Add("gred_radio_debug_all", function(ply)
		if IsValid(ply) and not ply:IsAdmin() then return end

		local target = IsValid(ply) and ply or nil
		local function out(msg)
			if target then target:PrintMessage(HUD_PRINTCONSOLE, msg) end
			print(msg)
		end

		out("======== [GRED RADIO] ETAT SERVEUR (build 2026-06-17-G) ========")
		out("gred.simfphys: " .. (gred and istable(gred.simfphys) and table.Count(gred.simfphys) or 0) .. " véhicule(s) Gredwitch")

		for _, p in ipairs(player.GetAll()) do
			if not p:InVehicle() then continue end
			local s = p:GetVehicle()
			local veh = p.GetSimfphys and p:GetSimfphys() or NULL
			local spawnName = IsValid(veh) and (veh.CachedSpawnList or veh:GetClass()) or "N/A"

			out("--- " .. p:Nick() .. " (" .. p:SteamID() .. ") ---")
			out("  Véhicule: " .. tostring(veh) .. " | SpawnName: " .. spawnName)
			out("  Gredwitch: " .. tostring(IsGredVehicleWithRadio(spawnName)))
			out("  Siège: " .. tostring(s))
			out("  HasRadio: " .. tostring(s:GetNWBool("HasRadio")))
			out("  RadioActive: " .. tostring(s:GetNWBool("RadioActive")))
			out("  MicMuted: " .. tostring(s:GetNWBool("MicMuted")))
			out("  Channel: " .. tostring(s:GetNWInt("Channel", -1)) .. " -> " .. string.format("%.2f MHz", ChannelToFreq(s:GetNWInt("Channel", 1))))

			-- Vérifie si la SWEP radio est aussi équipée
			if p:HasWeapon("wep_radio_usa_ww2") then
				local wep = p:GetWeapon("wep_radio_usa_ww2")
				out("  [SWEP] Active: " .. tostring(wep:GetActive()) .. " | Channel: " .. tostring(wep:GetChannel()))
			end
		end

		-- Vérifie la présence du hook voice radio
		local hooks = hook.GetTable()
		local voiceHooks = hooks["PlayerCanHearPlayersVoice"] or {}
		out("--- Hooks PlayerCanHearPlayersVoice enregistrés ---")
		for name, fn in pairs(voiceHooks) do
			out("  " .. tostring(name))
		end

		out("=============================================================")
	end)

	return
end

----------------------------------------------------------------------
-- CLIENT
----------------------------------------------------------------------
local function ApplyFrequency(text)
	local clean = string.gsub(tostring(text or ""), ",", ".")
	local val = tonumber(clean)
	dprint("ApplyFrequency texte:", text, "-> parse:", val)

	if val and val >= FREQ_MIN and val <= FREQ_MAX then
		net.Start("gred_net_radio_setchannel")
			net.WriteFloat(val)
		net.SendToServer()
		dprint("Envoi setchannel au serveur :", val)
		return true
	end

	if LimuleLib and LimuleLib.UI and LimuleLib.UI.Sounds then
		surface.PlaySound(LimuleLib.UI.Sounds.Error)
	else
		surface.PlaySound("buttons/button10.wav")
	end
	if LimuleLib and LimuleLib.AddNotification then
		LimuleLib.AddNotification("Fréquence invalide (90.01 - 99.99 MHz).", LIMULE_NOTIFY_ERROR)
	end
	return false
end

local function OpenRadioMenu(seat)
	seat = IsValid(seat) and seat or (LocalPlayer():InVehicle() and LocalPlayer():GetVehicle() or nil)
	dprint("OpenRadioMenu seat:", seat, "| HasRadio:", IsValid(seat) and seat:GetNWBool("HasRadio"),
		"| LimuleLib.UI:", (LimuleLib and LimuleLib.UI and LimuleLib.UI.CreateStringRequest) ~= nil)

	if not IsValid(seat) or not seat:GetNWBool("HasRadio") then
		dprint("OpenRadioMenu ANNULE : pas de siege radio valide")
		return
	end

	local curFreq = string.format("%.2f", ChannelToFreq(seat:GetNWInt("Channel", 1)))

	-- 1) Réutilise directement le menu de la radio WW2 (même UI que la SWEP / le poste fixe)
	if OpenWW2RadioMenu then
		dprint("Ouverture du menu radio_ww2 (OpenWW2RadioMenu)")
		-- 3e paramètre : la phrase propre au véhicule (ignoré par une radio_ww2 qui ne le connaît pas).
		OpenWW2RadioMenu(curFreq, function(freq) ApplyFrequency(freq) end,
			"Règle la fréquence, de 90.01 à 99.99 MHz. Prends la même que l'infanterie pour communiquer.")
		return
	end

	-- 2) UI native LimuleLib (repli)
	if LimuleLib and LimuleLib.UI and LimuleLib.UI.CreateStringRequest then
		LimuleLib.UI.CreateStringRequest(
			"Radio du véhicule",
			"Règle la fréquence radio (90.01 - 99.99 MHz).\nUtilise la même fréquence que l'infanterie pour communiquer.",
			curFreq,
			function(text) ApplyFrequency(text) end
		)
		return
	end

	-- Fallback Derma si LimuleLib.UI n'est pas disponible
	dprint("LimuleLib.UI indisponible -> fallback Derma_StringRequest")
	Derma_StringRequest(
		"Radio du véhicule",
		"Fréquence radio (90.01 - 99.99 MHz) :",
		curFreq,
		function(text) ApplyFrequency(text) end
	)
end

net.Receive("gred_net_radio_open_menu", function()
	local seat = net.ReadEntity()
	dprint("Reçu gred_net_radio_open_menu, seat:", seat)
	OpenRadioMenu(seat)
end)

-- Commande client de diagnostic : tape "gred_radio_debug_state" dans la console
concommand.Add("gred_radio_debug_state", function()
	local ply = LocalPlayer()
	print("======== [GRED RADIO] ETAT ========")
	print("InVehicle:", ply:InVehicle())
	if ply:InVehicle() then
		local s = ply:GetVehicle()
		print("Siege:", s)
		print("HasRadio:", s:GetNWBool("HasRadio"))
		print("RadioActive:", s:GetNWBool("RadioActive"))
		print("MicMuted:", s:GetNWBool("MicMuted"))
		print("Channel:", s:GetNWInt("Channel", -1), "->", string.format("%.2f MHz", ChannelToFreq(s:GetNWInt("Channel", 1))))
	end
	print("LimuleLib chargé:", LimuleLib ~= nil)
	print("LimuleLib.Config.RadioEnabled:", LimuleLib and LimuleLib.Config and LimuleLib.Config.RadioEnabled)
	print("LimuleLib.UI.CreateStringRequest:", (LimuleLib and LimuleLib.UI and LimuleLib.UI.CreateStringRequest) ~= nil)
	print("===================================")
end)

