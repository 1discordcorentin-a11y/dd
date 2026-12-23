-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_otage.lua








local S = KvnSerflex
local C = S.C
local O = S.Otage or {}
S.Otage = O




local TISSU = GetRenderTarget("kvn_serflex_tissu", 512, 512)
local mat = CreateMaterial("kvn_serflex_tissu_mat", "UnlitGeneric", { ["$basetexture"] = TISSU:GetName(), ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$translucent"] = "1" })
local fait = false

local function fabriquer()
	fait = true
	render.PushRenderTarget(TISSU)
	render.Clear(11, 8, 9, 255)
	cam.Start2D()
	for i = 0, 127 do
		local c = (i % 2 == 0) and 7 or 2
		surface.SetDrawColor(62, 30, 32, c + math.random(0, 5))
		surface.DrawRect(i * 4, 0, 2, 512)
		surface.SetDrawColor(62, 30, 32, (i % 2 == 0 and 2 or 7) + math.random(0, 5))
		surface.DrawRect(0, i * 4, 512, 2)
	end
	for i = 0, 9 do
		local y = 30 + i * 50 + math.random(-8, 8)
		for j = -9, 9 do
			surface.SetDrawColor(0, 0, 0, 10 - math.abs(j))
			surface.DrawRect(0, y + j, 512, 1)
		end
	end
	cam.End2D()
	render.PopRenderTarget()
end

local DEGRADE = Material("gui/gradient_up")
local function bandeau(v)
	if not fait then fabriquer() end
	local w, h = ScrW(), ScrH()
	surface.SetDrawColor(6, 4, 5, 255 * v)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 200 * v)
	surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, w / 620, h / 620)

	local l = render.GetLightColor(EyePos())
	local f = math.Clamp((l.x + l.y + l.z) * 1.6, 0.05, 1)
	surface.SetMaterial(DEGRADE)
	surface.SetDrawColor(math.min(l.x * 420 + 12, 190), math.min(l.y * 380 + 8, 170), math.min(l.z * 360 + 8, 160), 62 * f * v)
	surface.DrawTexturedRect(0, h * 0.80, w, h * 0.20)
end



local ROUGE, BAS, HAUT_ = Color(92, 24, 27), Material("gui/gradient_down"), Material("gui/gradient_up")
local function tissu(v)
	local w, h = ScrW(), ScrH()
	local e = h * (0.10 + 1.25 * v * v)
	local y = h * (0.40 + 0.10 * v) - e / 2
	local flou = h * (0.05 + 0.10 * v)
	local a = math.Clamp(v * 5, 0, 1) * 255
	local s = 1 - 0.75 * v
	surface.SetDrawColor(6 + ROUGE.r * s, 4 + ROUGE.g * s, 5 + ROUGE.b * s, a)
	surface.DrawRect(0, y, w, e)
	surface.SetMaterial(HAUT_)
	surface.DrawTexturedRect(0, y - flou, w, flou + 1)
	surface.SetMaterial(BAS)
	surface.DrawTexturedRect(0, y + e - 1, w, flou)
end


hook.Add("HUDPaintBackground", "KvnSerflex_Bandeau", function()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local e, g = S.De(p), S.Subit and S.Subit[p:UserID()]
	local mis = e and e.yeux and 1 or 0
	if g and not g.arret then
		local t, d = S.Temps(g), S.Gestes[g.nom]
		if g.nom == "foulard" then
			local v = S.Lisse(t, d.pose[1] - 0.10, d.pose[1] + 0.20)
			if v > 0 and v < 1 then tissu(v) O.bandeau = 0 return end
			mis = v
			if v >= 1 then O.bandeau = 1 end
		elseif g.nom == "foulard_retirer" then
			local v = S.Lisse(t, d.ote - 0.02, d.ote + 0.14)
			if v > 0 then
				mis = 0
				O.bandeau = 0
				if v < 1 then
					if not fait then fabriquer() end
					local h = ScrH() * (1 - v)
					surface.SetDrawColor(6, 4, 5, 255)
					surface.DrawRect(0, 0, ScrW(), h)
					surface.SetMaterial(BAS)
					surface.SetDrawColor(6, 4, 5, 255)
					surface.DrawTexturedRect(0, h - 1, ScrW(), ScrH() * 0.16)
				end
				O.eblouiT = O.eblouiT or RealTime()
			end
		elseif g.nom == "ruban" and t > d.pose[1] then

			local v = 1 - S.Lisse(t, d.pose[1] + 0.1, d.duree)
			surface.SetMaterial(HAUT_)
			surface.SetDrawColor(168, 172, 178, 170 * v)
			surface.DrawTexturedRect(0, ScrH() * 0.86, ScrW(), ScrH() * 0.14)
		end
	end
	if O.eblouiT then
		local v = 1 - (RealTime() - O.eblouiT) / 0.9
		if v <= 0 then O.eblouiT = nil
		else
			surface.SetDrawColor(255, 250, 238, 120 * v * v)
			surface.DrawRect(0, 0, ScrW(), ScrH())
		end
	end
	local v = O.bandeau or 0
	if v == 0 and mis == 0 then return end
	v = math.Approach(v, mis, RealFrameTime() / (mis == 1 and 0.35 or 0.25))
	O.bandeau = v
	bandeau(v)
end)

hook.Add("HUDShouldDraw", "KvnSerflex_Bandeau", function(nom)
	if (O.bandeau or 0) < 0.5 then return end
	if nom == "KavenNoms" or nom == "CHudCrosshair" then return false end
end)




local function zone()
	O.zone = math.Rand(0.18, 0.82)
	O.large = math.max(0.085, 0.15 - (O.reussites or 0) * 0.011)
	O.t0 = RealTime()
end

local function curseur()
	local u = ((RealTime() - (O.t0 or 0)) / C.DebattreTour) % 2
	return u > 1 and 2 - u or u
end

local function peut(e)
	local p = LocalPlayer()
	return e ~= nil and not IsValid(e.tire) and not p:InVehicle() and CurTime() >= e.depuis + C.DebattreApres
end

function S.EssaiOtage()
	local e = S.De(LocalPlayer())
	if not peut(e) or RealTime() < (O.pause or 0) or not O.zone then return end
	O.pause = RealTime() + C.DebattrePause + 0.05
	local reussi = math.abs(curseur() - O.zone) <= O.large / 2
	O.flash, O.flashOk = RealTime(), reussi
	O.reussites = reussi and (O.reussites or 0) + 1 or math.max(0, (O.reussites or 0) - 1)
	S.DemanderEssai(reussi)
	S.JouerUI(reussi and S.Son.cran[2] or S.Son.ferme)
	timer.Simple(0.28, zone)
end

function S.OtageChange(id, e)
	local p = LocalPlayer()
	if not IsValid(p) or id ~= p:UserID() then return end
	if e then
		S.OnMeLigote = nil
		if S.FermerMenu then S.FermerMenu(true) end
		if S.FermerFenetre then S.FermerFenetre(true) end
		if not O.lie then O.lie, O.reussites, O.zone = true, 0, nil end
	else
		O.lie, O.reussites, O.zone = nil, 0, nil
		O.libre = RealTime()
	end
end

local function peindre()
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return end
	local k = S.Echelle()
	local cx, y = ScrW() / 2, ScrH() - 150 * k


	local g = S.OnMeLigote
	if g then
		local f = (CurTime() - g.debut) / g.duree
		if f > 1.4 then S.OnMeLigote = nil
		else
			local texte = "On te ligote !"
			local l = S.Largeur(texte, true)
			S.Ecrire(texte, cx - l / 2, ScrH() / 2 + 110 * k, 255, true)
			S.TraitFin(math.floor(cx - l / 2), math.floor(ScrH() / 2 + 125 * k), l, f, 255)
		end
	end

	local e = S.De(p)
	if not e then return end
	if not peut(e) then
		local texte = IsValid(e.tire) and "On t'emmène" or (e.ancre and "Tu es accroché" or "Tu es ligoté")
		S.Ecrire(texte, cx - S.Largeur(texte) / 2, y, 200)
		return
	end
	if not O.zone then zone() end

	local texte = "Défais-toi"
	local lt = S.Largeur(texte)
	local touche = string.upper(input.LookupBinding("+jump") or "ESPACE")
	if touche == "SPACE" then touche = "ESPACE" end
	surface.SetFont("KvnSerflex.Touche")
	local ltouche = math.max(20 * k, (surface.GetTextSize(touche)) + 10 * k)
	local tout = ltouche + 9 * k + lt
	S.PetiteTouche(touche, cx - tout / 2, y, 255)
	S.Ecrire(texte, cx - tout / 2 + ltouche + 9 * k, y, 255)

	local l, h = math.Round(230 * k), math.max(3, math.Round(4 * k))
	local x0, y0 = math.floor(cx - l / 2), math.floor(y + 26 * k)
	surface.SetDrawColor(0, 8, 12, 150)
	surface.DrawRect(x0 - 1, y0 - 1, l + 2, h + 2)
	surface.SetDrawColor(244, 247, 243, 46)
	surface.DrawRect(x0, y0, l, h)
	local flash = RealTime() - (O.flash or 0) < 0.28
	local r, v, b = 127, 232, 220
	if flash and not O.flashOk then r, v, b = 240, 106, 90 end
	surface.SetDrawColor(r, v, b, flash and 255 or 190)
	surface.DrawRect(math.floor(x0 + (O.zone - O.large / 2) * l), y0, math.floor(O.large * l), h)
	if not flash then
		local c = math.floor(x0 + curseur() * l)
		draw.RoundedBox(math.Round(2 * k), c - math.Round(2 * k), y0 - math.Round(6 * k), math.Round(4 * k), h + math.Round(12 * k), color_white)
	end

	local n, lc = C.DebattreReussites, math.Round(12 * k)
	local xc = math.floor(cx - (n * lc + (n - 1) * 5 * k) / 2)
	for i = 1, n do
		if i <= (O.reussites or 0) then surface.SetDrawColor(127, 232, 220, 255) else surface.SetDrawColor(244, 247, 243, 50) end
		surface.DrawRect(math.floor(xc + (i - 1) * (lc + 5 * k)), y0 + math.Round(16 * k), lc, math.max(2, math.Round(3 * k)))
	end
end
hook.Add("HUDPaint", "KvnSerflex_Otage", function()
	if not S.OnMeLigote and next(S.Lies) == nil then return end
	local ok, err = pcall(peindre)
	if not ok and not O.erreur then
		O.erreur = true
		ErrorNoHalt("[Kaven Serflex] otage : " .. tostring(err) .. "\n")
	end
end)

