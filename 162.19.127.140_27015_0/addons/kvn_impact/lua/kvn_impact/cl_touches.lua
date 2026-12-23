-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_touches.lua













local I = KvnImpact
local C = I.Config
local CO = C.Couleurs
local R = I.R
local D = I.D

local T_TETE, T_MORT, T_GILET, T_CASSE = 1, 2, 4, 8
local band = bit.band


local G_CORPS, G_GILET, G_TETE, G_KILL, G_KILLTETE = 1, 2, 3, 4, 5



local marque = { t = -10, genre = 0 }

local function dureeDe(g)
	local M = C.Marqueur
	if g >= G_KILL then return M.dureeKill end
	if g == G_TETE then return M.dureeTete end
	return M.duree
end


local function poserMarque(g)
	local maintenant = RealTime()

	if maintenant - marque.t < dureeDe(marque.genre) and marque.genre >= G_KILL and g < G_KILL then return end
	marque.t, marque.genre = maintenant, g
end
I.PoserMarque = poserMarque

local DIAG = { 45, 135, 225, 315 }



function I.DessinerMarque(cx, cy, g, age, rayon, s)
	local duree = dureeDe(g)
	if age > duree then return end
	local kill, tete = g >= G_KILL, g == G_TETE or g == G_KILLTETE

	local a = 255 * math.Clamp((duree - age) / (duree * 0.4), 0, 1)

	local pop = (tete or kill) and (1 + 0.28 * (1 - D.Sortie(age / 0.06))) or 1
	local de = math.max((rayon or 8 * s) * 0.75 + 2 * s, 6 * s) * pop
	local long = (kill and 10 or (tete and 8.5 or 6.5)) * s * pop
	local ep = (kill and 3.2 or (tete and 2.6 or 2.1)) * s
	local coul = kill and CO.rouge or (tete and CO["or"]) or (g == G_GILET and CO.acier) or CO.craie
	local e = CO.encreProfond

	surface.SetDrawColor(e.r, e.g, e.b, a * 0.7)
	for _, ang in ipairs(DIAG) do D.RayonDoux(cx, cy, ang, de - 1.2 * s, de + long + 1.2 * s, ep + 2.4 * s) end
	surface.SetDrawColor(coul.r, coul.g, coul.b, a)
	for _, ang in ipairs(DIAG) do D.RayonDoux(cx, cy, ang, de, de + long, ep) end

	if g == G_KILLTETE then
		surface.SetDrawColor(CO["or"].r, CO["or"].g, CO["or"].b, a)
		for _, ang in ipairs(DIAG) do D.RayonDoux(cx, cy, ang, de, de + long * 0.38, ep) end
	end
	draw.NoTexture()
end

I.Couche("marqueur", 50, function()
	if marque.genre == 0 or not R.marqueur then return end
	local age = RealTime() - marque.t
	if age > dureeDe(marque.genre) then marque.genre = 0 return end
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:Alive() then return end
	local cx, cy = I.CentreReticule()
	I.DessinerMarque(cx, cy, marque.genre, age, I.RayonReticule, D.s)
end)



local chiffres = {}
local POS0 = Vector()
local rang = {}

local function genreDe(drap)
	local mort, tete = band(drap, T_MORT) ~= 0, band(drap, T_TETE) ~= 0
	if mort then return tete and G_KILLTETE or G_KILL end
	if tete then return G_TETE end
	if band(drap, T_GILET) ~= 0 then return G_GILET end
	return G_CORPS
end



local function ajouterChiffre(idx, val, drap, pos)
	if val <= 0 or (R.chiffres or 0) <= 0 then return end
	val = math.Round(val)
	if val <= 0 then return end
	local maintenant = RealTime()
	local Ch = C.Chiffres
	local r = rang[idx]
	if not r or maintenant - r.t > Ch.vie + Ch.montee then r = { n = 0 } rang[idx] = r end
	r.n, r.t = r.n % #Ch.places + 1, maintenant
	local place = Ch.places[r.n]
	local g = genreDe(drap)
	if #chiffres >= Ch.max then table.remove(chiffres, 1) end
	chiffres[#chiffres + 1] = { val = tostring(val), pos = pos, t0 = maintenant, genre = g, dx = place[1], dy = place[2],
		tete = band(drap, T_TETE) ~= 0, monte = 0 }
end
I.AjouterChiffre = ajouterChiffre



local places, nPlaces = {}, 0

I.Couche("chiffres", 40, function()
	if #chiffres == 0 then return end
	if (R.chiffres or 0) <= 0 then chiffres = {} return end
	local maintenant = RealTime()
	local s = D.s
	local Ch = C.Chiffres
	local vie, montee = Ch.vie, Ch.montee
	local total = vie + montee
	for i = #chiffres, 1, -1 do
		if maintenant - chiffres[i].t0 > total then table.remove(chiffres, i) end
	end
	local n = 0
	for _, c in ipairs(chiffres) do
		local age = maintenant - c.t0
		POS0:Set(c.pos)
		local ecran = POS0:ToScreen()
		if ecran.visible then
			local police = c.tete and "KvnImp.ChiffreG" or "KvnImp.Chiffre"
			local w, h = D.Taille(c.val, police)
			w, h = w + 3 * s, h * 0.72
			local x = ecran.x + c.dx * s
			local y = ecran.y + (c.dy - c.monte - Ch.saut * D.Sortie(age / total)) * s

			for _ = 1, 8 do
				local pousse = 0
				for j = 1, n do
					local q = places[j]
					if math.abs(x - q[1]) < (w + q[3]) / 2 and math.abs(y - q[2]) < (h + q[4]) / 2 then
						pousse = math.max(pousse, y - (q[2] - (h + q[4]) / 2))
					end
				end
				if pousse <= 0 then break end
				c.monte = c.monte + pousse / s
				y = y - pousse
			end
			n = n + 1
			local q = places[n] or {}
			q[1], q[2], q[3], q[4] = x, y, w, h
			places[n] = q
			local a = 255 * (1 - math.Clamp((age - vie) / montee, 0, 1))

			local k = 1 + 0.35 * (1 - D.Sortie(age / 0.07))
			local coul = c.tete and CO["or"] or (c.genre == G_GILET and CO.acier) or CO.craie
			if k ~= 1 then D.Echelle(x, y, k) end
			D.TexteCerne(c.val, police, x, y, coul, a, 0.5, 0.5, math.max(1, math.Round(1.2 * s)), a * 0.9)
			if k ~= 1 then D.FinEchelle() end
		end
	end
	nPlaces = n
end)



local function lirePos()
	return Vector(net.ReadInt(16), net.ReadInt(16), net.ReadInt(16))
end

net.Receive("kvn_impact_t", function()
	if not R.actif then return end
	local n = net.ReadUInt(4)
	local meilleur = 0
	local tete, casse, gilet = false, false, false
	for _ = 1, n do
		local idx = net.ReadUInt(13)
		local dmg = net.ReadUInt(12)
		local drap = net.ReadUInt(5)
		local pos = lirePos()
		local g = genreDe(drap)
		meilleur = math.max(meilleur, g)
		if band(drap, T_CASSE) ~= 0 then casse = true end
		if band(drap, T_TETE) ~= 0 then tete = true end
		if band(drap, T_GILET) ~= 0 then gilet = true end
		ajouterChiffre(idx, dmg, drap, pos)
	end
	if meilleur == 0 then return end
	poserMarque(meilleur)

	if I.BaisserArmes then I.BaisserArmes() end
	if casse then I.Son("giletCasse")
	elseif tete then I.Son("tete", 1, math.random(99, 101))
	elseif gilet then I.Son("gilet", 1, math.random(97, 103))
	else I.Son("corps", 1, math.random(97, 103)) end
end)





local suivi = { arme = nil, balles = -1 }
I.Couche("munitions", 1, function()
	if not R.munitions or not R.sons then return end
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:Alive() then return end
	local arme = moi:GetActiveWeapon()
	if not IsValid(arme) then suivi.arme = nil return end
	local balles = arme:Clip1()
	if arme ~= suivi.arme then suivi.arme, suivi.balles = arme, balles return end
	if balles < suivi.balles and balles >= 0 then
		local plein = arme:GetMaxClip1()
		if plein >= 5 then
			local seuil = math.Clamp(math.ceil(plein * 0.2), 2, 6)
			if balles < seuil then I.Son("munitions", 1, 100 + (seuil - balles) * 9) end
		end
	end
	suivi.balles = balles
end)

