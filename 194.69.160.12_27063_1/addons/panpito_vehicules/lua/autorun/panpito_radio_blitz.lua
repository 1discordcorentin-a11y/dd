-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_radio_blitz.lua
-- Radio de l'Opel Blitz 3,6 radio (04/11, retour du superadmin du serveur de test : « il serait sympathique d'integrer
-- la radio dans l'Opel Blitz Radio »). Le camion n'a pas d'arme, donc pas de fiche gred.simfphys : la radio des
-- vehicules Gredwitch (gred_radio_menu.lua : voix par les NW du siege HasRadio / RadioActive / Channel / MicMuted, meme
-- echelle de frequences que les radios de l'infanterie) ne lui etait jamais donnee. Ici toutes ses places l'ont, avec
-- les memes touches que dans les chars : ALT + clic droit = frequence, ALT + espace = radio coupee / active,
-- ALT + R = micro coupe.
local CLASSES = { ["panpito_blitz3_6_radio"] = true }

local function Camion(seat)
	if not IsValid(seat) then return nil end
	local veh = seat:GetParent()
	if not (IsValid(veh) and veh.GetSpawn_List and CLASSES[veh:GetSpawn_List()]) then return nil end
	return veh
end

if SERVER then
	util.AddNetworkString("gred_net_radio_open_menu")

	local function Sieges(veh)
		local t = {}
		if veh.GetDriverSeat and IsValid(veh:GetDriverSeat()) then t[#t + 1] = veh:GetDriverSeat() end
		for _, s in pairs(veh.pSeat or {}) do
			if IsValid(s) then t[#t + 1] = s end
		end
		return t
	end

	hook.Add("PlayerEnteredVehicle", "panpito_radio_blitz", function(ply, seat)
		local veh = Camion(seat)
		if not veh then return end
		-- toutes les places sur le meme canal (le premier deja regle, sinon 90.01)
		local canal = 0
		for _, s in ipairs(Sieges(veh)) do
			if s:GetNWBool("HasRadio") and s:GetNWInt("Channel", 0) > 0 then canal = s:GetNWInt("Channel", 0) break end
		end
		if canal <= 0 then canal = 1 end
		for _, s in ipairs(Sieges(veh)) do
			s:SetNWBool("HasRadio", true)
			if s:GetNWInt("Channel", 0) <= 0 then s:SetNWInt("Channel", canal) end
		end
		seat:SetNWBool("RadioActive", true)
		seat:SetNWBool("MicMuted", false)
	end)

	hook.Add("KeyPress", "panpito_radio_blitz", function(ply, key)
		if not (ply:InVehicle() and ply:KeyDown(IN_WALK)) then return end
		local seat = ply:GetVehicle()
		if not (Camion(seat) and seat:GetNWBool("HasRadio")) then return end
		if key == IN_ATTACK2 then
			net.Start("gred_net_radio_open_menu")
			net.WriteEntity(seat)
			net.Send(ply)
		elseif key == IN_JUMP then
			seat:SetNWBool("RadioActive", not seat:GetNWBool("RadioActive"))
			seat:EmitSound("snd_jack_job_radioswitch.wav", 60, 100)
		elseif key == IN_RELOAD then
			seat:SetNWBool("MicMuted", not seat:GetNWBool("MicMuted"))
			seat:EmitSound("snd_jack_job_radioswitch.wav", 60, 100)
		end
	end)
	return
end

-- HUD : memes lignes que le HUD des chars Gredwitch (coin haut gauche)
local JAUNE = Color(255, 220, 40)
hook.Add("HUDPaint", "panpito_radio_blitz", function()
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:InVehicle()) then return end
	local seat = ply:GetVehicle()
	if not (Camion(seat) and seat:GetNWBool("HasRadio")) then return end
	local f = 90 + seat:GetNWInt("Channel", 1) / 100
	local lignes = {
		string.format("RADIO : %.2f MHz", f),
		seat:GetNWBool("RadioActive") and "RADIO ACTIVE - ALT + ESPACE POUR COUPER/ACTIVER" or "RADIO COUPEE - ALT + ESPACE POUR COUPER/ACTIVER",
		seat:GetNWBool("MicMuted") and "MICRO COUPE - ALT + R POUR LE REMETTRE" or "APPUYEZ SUR ALT + R POUR COUPER LE MICRO",
		"APPUYEZ SUR ALT + CLIC DROIT POUR CHANGER LA FREQUENCE",
	}
	local y = ScrH() * 0.15
	for _, t in ipairs(lignes) do
		draw.SimpleTextOutlined(t, "DermaDefaultBold", 8, y, JAUNE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
		y = y + 18
	end
end)

