-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/68b-vendeur-armes.lua










local VA = KAVEN.VendeurArmes
local N = KAVEN.Net
local C = KAVEN.Charte
local I = KAVEN.Interface

local ECHELLE = 0.05
local PORTEE_VUE = 1600
local OUVERTURE = 0.35

local FOND = C.Alpha(C.EncreProfond, 244)
local LISERE = C.Alpha(C.Craie, 46)
local HALO = C.Turquoise



local function polices()
	surface.CreateFont("KvnArmes.Titre", { font = "Kaven Titre", size = 104, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnArmes.Ligne", { font = "Kaven Texte Fort", size = 56, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnArmes.Petit", { font = "Kaven Texte Moyen", size = 40, weight = 400, antialias = true, extended = true })
end
polices()
hook.Add("Kaven_PolicesRefaites", "kaven_vendeur_armes", function() polices() end)



local function disque(cx, cy, r, col)
	draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, col)
end


local function poly(pts, col)
	local s = 0
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		s = s + (b.x - a.x) * (b.y + a.y)
	end
	if s > 0 then
		local r = {}
		for i = #pts, 1, -1 do r[#r + 1] = pts[i] end
		pts = r
	end
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(pts)
end


local function pistolet(cx, cy, k, col)
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawRect(cx - 42 * k, cy - 26 * k, 86 * k, 22 * k)
	surface.DrawRect(cx + 30 * k, cy - 32 * k, 8 * k, 7 * k)
	poly({ { x = cx - 36 * k, y = cy - 6 * k }, { x = cx - 10 * k, y = cy - 6 * k },
		{ x = cx - 18 * k, y = cy + 40 * k }, { x = cx - 44 * k, y = cy + 40 * k } }, col)
	surface.DrawRect(cx - 12 * k, cy + 10 * k, 24 * k, 6 * k)
	surface.DrawRect(cx + 7 * k, cy - 6 * k, 5 * k, 22 * k)
end



local ouv = 0
local geo

local function nombre()
	return TEAM_GUN and team.NumPlayers(TEAM_GUN) or 0
end

local function dessinerEcran(n, vise, maintenant)
	local W, H = VA.Ecran.l / ECHELLE, VA.Ecran.h / ECHELLE
	local x0, y0 = -W / 2, -H / 2

	local k = math.ease and math.ease.OutBack and math.ease.OutBack(ouv) or ouv
	local hk = math.max(12, H * math.Clamp(k, 0, 1.06))
	local yk = -hk / 2
	local contenu = math.Clamp((ouv - 0.55) / 0.45, 0, 1)
	local pouls = 0.5 + 0.5 * math.sin(maintenant * 2.4)

	cam.Start3D2D(geo.pos, geo.ang, ECHELLE)
		draw.RoundedBox(76, x0 - 30, yk - 30, W + 60, hk + 60, C.Alpha(HALO, (10 + 14 * pouls) * ouv))
		draw.RoundedBox(62, x0 - 6, yk - 6, W + 12, hk + 12, C.Alpha(LISERE, LISERE.a * ouv))
		draw.RoundedBox(56, x0, yk, W, hk, C.Alpha(FOND, FOND.a * ouv))
		if contenu > 0 then
			surface.SetAlphaMultiplier(contenu)
			draw.RoundedBox(6, x0 + 90, y0, W - 180, 12, C.Turquoise)

			I.TexteEspace("ARMURERIE", "KvnArmes.Petit", 0, y0 + 64, C.TurquoiseClair, 10, TEXT_ALIGN_CENTER)
			draw.SimpleText("VENDEUR", "KvnArmes.Titre", 0, y0 + 112, C.Craie, TEXT_ALIGN_CENTER)
			draw.SimpleText("D'ARMES", "KvnArmes.Titre", 0, y0 + 206, C.Craie, TEXT_ALIGN_CENTER)


			local cy = y0 + 520
			for j = 0, 1 do
				local t = (maintenant * 0.6 + j * 0.5) % 1
				disque(0, cy, 150 + 90 * t, C.Alpha(C.Turquoise, (1 - t) * (1 - t) * 70))
			end
			disque(0, cy, 158, C.Alpha(C.Craie, 230))
			disque(0, cy, 150, C.Turquoise)
			pistolet(0, cy + 4, 2.1, C.EncreProfond)

			local ligne = n > 1 and (n .. " vendeurs en ville") or "En service en ville"
			draw.SimpleText(ligne, "KvnArmes.Ligne", 0, y0 + 730, C.Etincelle, TEXT_ALIGN_CENTER)


			local lp = LocalPlayer()
			local seul = IsValid(lp) and lp:Team() == TEAM_GUN and n <= 1
			local texte = seul and "C'est toi !" or (VA.Repere and "Suis le repère" or "Le localiser")
			surface.SetFont("KvnArmes.Ligne")
			local lt = surface.GetTextSize(texte)
			local cote = 112
			local gx = -(cote + 30 + lt) / 2
			local gy = y0 + 900
			local touche = vise and C.Etincelle or C.Craie
			draw.RoundedBox(26, gx, gy + (vise and 6 or 10), cote, cote, C.Alpha(C.Encre, 255))
			draw.RoundedBox(26, gx, gy - (vise and 4 or 0), cote, cote, touche)
			draw.SimpleText("E", "KvnArmes.Titre", gx + cote / 2, gy - (vise and 4 or 0) + cote / 2 - 4, C.EncreProfond,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(texte, "KvnArmes.Ligne", gx + cote + 30, gy + cote / 2, vise and C.Etincelle or C.Craie,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetAlphaMultiplier(1)
		end
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "kaven_vendeur_armes", function(profondeur, ciel)
	if profondeur or ciel then return end
	if not VA.Present() then ouv = 0 return end
	local maintenant = RealTime()
	local n = nombre()
	local cible = n > 0 and 1 or 0
	ouv = math.Approach(ouv, cible, FrameTime() / OUVERTURE)
	if ouv <= 0 then return end
	local e = VA.Ecran
	local oeil = EyePos()
	if (oeil - e.centre):Dot(e.normale) <= 0 or oeil:DistToSqr(e.centre) > PORTEE_VUE * PORTEE_VUE then return end
	if not geo then
		local lacet = e.normale:Angle().y
		geo = { pos = e.centre + e.normale * 0.6, ang = Angle(0, lacet + 90, 90) }
	end
	local vise = false
	if oeil:DistToSqr(e.centre) < 200 * 200 then
		local lp = LocalPlayer()
		vise = IsValid(lp) and VA.Vise(oeil, lp:GetAimVector()) ~= nil
	end
	dessinerEcran(math.max(n, 1), vise, maintenant)
end)



local cibles = {}
local recu = 0
local alpha = 0
local RING = 300

N.Recevoir("kvn.armes.vendeur", function(d)
	local n = math.Clamp(math.floor(tonumber(d.n) or 0), 0, VA.Max)
	if n > 0 and not VA.Repere then surface.PlaySound("buttons/blip1.wav") end
	cibles = {}
	for i = 1, n do
		cibles[i] = Vector(tonumber(d["x" .. i]) or 0, tonumber(d["y" .. i]) or 0, (tonumber(d["z" .. i]) or 0) + 76)
	end
	VA.Repere = n > 0 or nil
	recu = RealTime()
end)

local function metres(u) return math.max(1, math.floor(u * 0.01905 + 0.5)) .. " m" end

local function etiquette(cx, y, dist, a)
	local nom = "Vendeur d'armes"
	surface.SetFont("Kaven.Petit")
	local wn = surface.GetTextSize(nom)
	local d = metres(dist)
	local wd = surface.GetTextSize(d)
	local pad, ecart = I.E(12), I.E(8)
	local w, h = pad + wn + ecart + wd + pad, I.E(28)
	local x = cx - w / 2
	draw.RoundedBox(h / 2, x, y, w, h, C.Alpha(C.Encre, 228 * a))
	draw.SimpleText(nom, "Kaven.Petit", x + pad, y + h / 2, C.Alpha(C.Craie, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(d, "Kaven.Petit", x + pad + wn + ecart, y + h / 2, C.Alpha(C.Etincelle, 255 * a), TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end

local function pastille(cx, cy, a, maintenant)
	local r = I.E(21)
	for j = 0, 1 do
		local t = (maintenant * 0.75 + j * 0.5) % 1
		disque(cx, cy, r + I.E(22) * t, C.Alpha(C.Turquoise, (1 - t) * (1 - t) * 150 * a))
	end
	disque(cx, cy + I.E(3), r, C.Alpha(C.EncreProfond, 110 * a))
	disque(cx, cy, r + I.E(2), C.Alpha(C.Craie, 255 * a))
	disque(cx, cy, r, C.Alpha(C.Turquoise, 255 * a))
	pistolet(cx, cy + I.E(1), r * 0.017, C.Alpha(C.EncreProfond, 255 * a))
end

hook.Add("HUDPaint", "kaven_vendeur_armes", function()
	local maintenant = RealTime()
	local vivant = VA.Repere and maintenant - recu < 4
	alpha = math.Approach(alpha, vivant and 1 or 0, FrameTime() / 0.4)
	if alpha <= 0 then
		if not vivant then VA.Repere = nil end
		return
	end
	local lp = LocalPlayer()
	if not IsValid(lp) or #cibles == 0 then return end
	local oeil, vue = EyePos(), EyeAngles()
	local av, dr, ha = vue:Forward(), vue:Right(), vue:Up()
	local W, H = ScrW(), ScrH()
	local cx, cy = W / 2, H / 2
	local marge = I.E(70)
	for _, c in ipairs(cibles) do
		local v = c - oeil
		local dist = lp:GetPos():Distance(c)
		local sp = c:ToScreen()
		local devant = v:Dot(av) > 0
		if devant and sp.visible and sp.x > marge and sp.x < W - marge and sp.y > marge and sp.y < H - marge then
			local y = sp.y - I.E(34)
			pastille(sp.x, y, alpha, maintenant)
			etiquette(sp.x, y + I.E(32), dist, alpha)
		else

			local x, y = v:Dot(dr), -v:Dot(ha)
			if math.abs(x) + math.abs(y) < 1 then x, y = 0, 1 end
			local l = math.sqrt(x * x + y * y)
			x, y = x / l, y / l
			local R = I.E(RING)
			local px, py = cx + x * R, cy + y * R
			local nx, ny = -y, x
			poly({ { x = px + x * I.E(40), y = py + y * I.E(40) }, { x = px + x * I.E(18) + nx * I.E(13), y = py + y * I.E(18) + ny * I.E(13) },
				{ x = px + x * I.E(18) - nx * I.E(13), y = py + y * I.E(18) - ny * I.E(13) } }, C.Alpha(C.Turquoise, 255 * alpha))
			pastille(px, py, alpha, maintenant)
			draw.SimpleText(metres(dist), "Kaven.Petit", px, py + I.E(30), C.Alpha(C.Etincelle, 255 * alpha), TEXT_ALIGN_CENTER)
		end
	end
end)

