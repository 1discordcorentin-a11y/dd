-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/37b-muet-ecran.lua








KAVEN.Muet = KAVEN.Muet or {}
local M = KAVEN.Muet
M.NW = "kvn_muet_fin"

if SERVER then

	function M.Fin(ply)
		local maintenant, fin = SysTime(), nil
		local u = ply.sam_get_pdata and ply:sam_get_pdata("unmute_time")
		if u then
			if u == 0 then return 0 end
			if u > maintenant then fin = u end
		end
		local CP = KAVEN.ChatPropre
		local e = CP and CP.Etats and CP.Etats[ply:SteamID64() or "?"]
		local s = e and e.silence
		if s and s > maintenant then fin = math.max(fin or 0, s) end
		return fin
	end

	timer.Create("kaven_muet_ecran", 1, 0, function()
		local maintenant = SysTime()
		for _, ply in ipairs(player.GetHumans()) do
			local fin = M.Fin(ply)
			local valeur = fin == nil and 0 or (fin == 0 and -1 or (CurTime() + (fin - maintenant)))
			local avant = ply:GetNW2Float(M.NW, 0)
			if (valeur <= 0 and avant ~= valeur) or (valeur > 0 and math.abs(valeur - avant) > 1) then
				ply:SetNW2Float(M.NW, valeur)
			end
		end
	end)
	return
end



surface.CreateFont("Kaven.Muet.Titre", { font = "Kaven Titre", size = 26, weight = 400, antialias = true, extended = true })
surface.CreateFont("Kaven.Muet.Sous", { font = "Kaven Texte Fort", size = 16, weight = 600, antialias = true, extended = true })


local function duree(s)
	s = math.max(0, math.ceil(s))
	local h, m = math.floor(s / 3600), math.floor(s % 3600 / 60)
	if h > 0 then return string.format("%d h %02d", h, m) end
	return string.format("%d:%02d", m, s % 60)
end


hook.Add("HUDPaint", "kaven_muet_ecran", function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local fin = moi:GetNW2Float(M.NW, 0)
	if fin == 0 then return end
	local reste = fin > 0 and (fin - CurTime()) or nil
	if reste and reste <= 0 then return end
	local Ch = KAVEN.Charte
	local titre = "Tu es muet"
	local sous = reste and ("Ton chat est coupé · encore " .. duree(reste)) or "Ton chat est coupé jusqu'à ce qu'un staff te le rende"
	surface.SetFont("Kaven.Muet.Titre")
	local w1, h1 = surface.GetTextSize(titre)
	surface.SetFont("Kaven.Muet.Sous")
	local w2, h2 = surface.GetTextSize(sous)
	local w, h = math.max(w1, w2) + 48, h1 + h2 + 22
	local cx = math.floor(ScrW() / 2)
	local x, y = cx - math.floor(w / 2), math.floor(ScrH() * 0.12)
	draw.RoundedBox(10, x, y, w, h, Ch.Verre)
	draw.RoundedBox(2, x + 12, y + h - 4, w - 24, 2, Ch.Alerte)
	draw.SimpleText(titre, "Kaven.Muet.Titre", cx, y + 8, Ch.Alerte, TEXT_ALIGN_CENTER)
	draw.SimpleText(sous, "Kaven.Muet.Sous", cx, y + 10 + h1, Ch.Craie, TEXT_ALIGN_CENTER)
end)

