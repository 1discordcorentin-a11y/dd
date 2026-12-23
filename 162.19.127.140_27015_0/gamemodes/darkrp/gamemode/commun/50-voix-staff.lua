-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/50-voix-staff.lua











KAVEN.VoixStaff = KAVEN.VoixStaff or {}
local VS = KAVEN.VoixStaff

VS.NW = "kvn_voix_ville"
VS.Commandes = { ["!voix"] = true, ["/voix"] = true }

if SERVER then
	VS.Actifs = VS.Actifs or {}

	local function dire(ply, texte)
		if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 6, texte) end
	end



	function VS.Publier(ply, allume)
		local i = ply:EntIndex()
		SetGlobal2Bool(VS.NW .. "_" .. i, allume == true)
		SetGlobal2String(VS.NW .. "_nom_" .. i, allume and ply:Nick() or "")
	end

	function VS.Basculer(ply)
		local R = KAVEN.Roles
		if not (R and R.EstStaff and R.EstStaff(ply)) then
			dire(ply, "Réservé au staff.")
			return
		end
		local allume = not VS.Actifs[ply]
		VS.Actifs[ply] = allume or nil
		ply:SetNW2Bool(VS.NW, allume)
		VS.Publier(ply, allume)
		dire(ply, allume and "Ta voix porte dans toute la ville. Tape !voix pour la couper." or "Ta voix redevient normale.")
		MsgN(string.format("[KAVEN] voix du staff dans toute la ville : %s pour %s (%s)", allume and "allumée" or "coupée", ply:Nick(), ply:SteamID64() or "?"))
	end


	hook.Add("PlayerCanHearPlayersVoice", "kaven_voix_staff", function(_, parleur)
		if VS.Actifs[parleur] then

			if not parleur:Alive() then return false end
			local g = parleur.GlobalSetting
			if parleur.sam_gagged or (g and g.FAdmin_voicemuted) then return false end
			return true, false
		end
	end)

	hook.Add("PlayerSay", "kaven_voix_staff", function(ply, texte)
		if VS.Commandes[string.lower(string.Trim(texte or ""))] then
			VS.Basculer(ply)
			return ""
		end
	end)

	hook.Add("PlayerDisconnected", "kaven_voix_staff", function(ply)
		if VS.Actifs[ply] then VS.Publier(ply, false) end
		VS.Actifs[ply] = nil
	end)


	timer.Create("kaven_voix_staff", 5, 0, function()
		local R = KAVEN.Roles
		for ply in pairs(VS.Actifs) do
			if not IsValid(ply) then
				VS.Actifs[ply] = nil
			elseif R and R.EstStaff and not R.EstStaff(ply) then
				VS.Actifs[ply] = nil
				ply:SetNW2Bool(VS.NW, false)
				VS.Publier(ply, false)
			end
		end
	end)
end

if CLIENT then
	surface.CreateFont("KvnVoixVille", { font = "Fredoka", size = 24, weight = 600, antialias = true, extended = true })

	local parlent = {}
	hook.Add("PlayerStartVoice", "kaven_voix_staff", function(ply, i)
		i = i or (IsValid(ply) and ply:EntIndex())
		if i then parlent[i] = true end
	end)
	hook.Add("PlayerEndVoice", "kaven_voix_staff", function(ply, i)
		i = i or (IsValid(ply) and ply:EntIndex())
		if i then parlent[i] = nil end
	end)

	local FOND, OR, BLANC = Color(6, 24, 30, 225), Color(255, 209, 102), Color(244, 247, 243)
	hook.Add("HUDPaint", "kaven_voix_staff", function()
		if next(parlent) == nil then return end
		local y = 70
		for i in pairs(parlent) do
			local ply = Entity(i)
			local nom = IsValid(ply) and ply:Nick() or GetGlobal2String(VS.NW .. "_nom_" .. i, "")
			if GetGlobal2Bool(VS.NW .. "_" .. i, false) and nom ~= "" then
				local texte = "Staff · " .. nom .. " parle à toute la ville"
				surface.SetFont("KvnVoixVille")
				local l = surface.GetTextSize(texte) + 36
				draw.RoundedBox(10, ScrW() / 2 - l / 2, y, l, 36, FOND)
				draw.SimpleText(texte, "KvnVoixVille", ScrW() / 2, y + 18, ply == LocalPlayer() and OR or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				y = y + 42
			end
		end
	end)
end

