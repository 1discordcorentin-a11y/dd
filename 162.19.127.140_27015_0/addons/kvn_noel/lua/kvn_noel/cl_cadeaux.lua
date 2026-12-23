-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_cadeaux.lua















local N = KVN_NOEL
local C = N.Cadeaux

hook.Remove("HUDPaint", "kvn_noel_cadeau")



local k = 1
local function px(v) return math.max(1, math.Round(v * k)) end

local function polices()
	k = math.min(ScrW() / 1920, ScrH() / 1080)

	surface.CreateFont("kvn_noel_b_tag", { font = "Kaven Titre", size = px(19), weight = 400, antialias = true, extended = true })
	surface.CreateFont("kvn_noel_b_somme", { font = "Kaven Titre", size = px(52), weight = 400, antialias = true, extended = true })
	surface.CreateFont("kvn_noel_b_gros", { font = "Kaven Titre", size = px(62), weight = 400, antialias = true, extended = true })
	surface.CreateFont("kvn_noel_b_ligne", { font = "Kaven Texte Fort", size = px(19), weight = 600, antialias = true, extended = true })
	surface.CreateFont("kvn_noel_b_ligne_or", { font = "Kaven Titre", size = px(19), weight = 400, antialias = true, extended = true })
end
local couronnePreparer
polices()
hook.Add("OnScreenSizeChanged", "kvn_noel_cadeau_polices", function() polices() if couronnePreparer then couronnePreparer() end end)

local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
local ENCRE = hex("0F2A33")
local ENCRE_0 = hex("06181E")
local LAGON = hex("22C9BE")
local LAGON_SOMBRE = hex("1A9F97")
local MENTHE = hex("7FE8DC", 90)
local OR = hex("FFD166")
local OR_CLAIR = hex("FFE29A")
local OR_SOMBRE = hex("D9A73A")
local CRAIE = hex("F4F7F3")
local VERRE = hex("0F2A33", 228)
local LISERE = hex("7FE8DC", 64)
local REFLET = Color(255, 255, 255, 0)
local OMBRE_TEXTE = hex("06181E", 150)
local DESSIN = Color(255, 255, 255)
local M = Matrix()
local V = Vector()
local A = Angle()
local COURONNE_CAS = { { ENCRE, true }, { OR, false } }

local MAT_ETOILE = Material("kaven/noel/jeu/eclat")
local MAT_PIECE = Material("kaven/noel/jeu/confetti")


local CONTOUR = {}
for i = 0, 11 do
	local a = i * math.pi / 6
	CONTOUR[#CONTOUR + 1] = { math.cos(a), math.sin(a) }
end

local function milliers(n)
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end



local function texteContour(t, x, y, couleur, contour, r, ombre)
	if ombre then
		surface.SetTextColor(ENCRE_0.r, ENCRE_0.g, ENCRE_0.b, contour.a)
		for _, d in ipairs(CONTOUR) do
			surface.SetTextPos(x + d[1] * r, y + d[2] * r + ombre)
			surface.DrawText(t)
		end
	end
	surface.SetTextColor(contour.r, contour.g, contour.b, contour.a)
	for _, d in ipairs(CONTOUR) do
		surface.SetTextPos(x + d[1] * r, y + d[2] * r)
		surface.DrawText(t)
	end
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a)
	surface.SetTextPos(x, y)
	surface.DrawText(t)
end


local function autocollant(x, y, w, h, r, fond, fondBas, filet)
	local c = px(4)
	draw.RoundedBox(r + c, x - c, y - c + px(6), w + 2 * c, h + 2 * c, ENCRE_0)
	draw.RoundedBox(r + c, x - c, y - c, w + 2 * c, h + 2 * c, ENCRE)
	draw.RoundedBox(r, x, y, w, h, fondBas)
	draw.RoundedBoxEx(r, x, y, w, math.floor(h * 0.58), fond, true, true, false, false)
	draw.RoundedBoxEx(r, x + px(3), y + px(3), w - px(6), math.floor(h * 0.3), MENTHE, true, true, false, false)
	if filet then
		surface.SetDrawColor(filet.r, filet.g, filet.b, filet.a)
		surface.DrawOutlinedRect(x + px(6), y + px(6), w - px(12), h - px(12), px(2))
	end
end



local POINTES = {}
function couronnePreparer()
	local w, h = px(54), px(30)
	local x0 = -w / 2
	for _, cas in ipairs({ { "encre", px(3) }, { "or", 0 } }) do
		local e = cas[2]
		local l = {}
		for i = 0, 2 do
			local cx = x0 + w * (0.17 + 0.33 * i)
			local haut = (i == 1) and 0 or h * 0.22
			l[#l + 1] = { { x = cx - w * 0.2 - e, y = h * 0.72 + e }, { x = cx, y = haut - e * 1.6 },
				{ x = cx + w * 0.2 + e, y = h * 0.72 + e } }
		end
		POINTES[cas[1]] = l
	end
	POINTES.w, POINTES.h = w, h
end

local M2 = Matrix()
local function couronne(y, s)
	M2:Identity()
	V:SetUnpacked(0, y, 0) M2:Translate(V)
	V:SetUnpacked(s, s, 1) M2:Scale(V)
	cam.PushModelMatrix(M2, true)
	local w, h = POINTES.w, POINTES.h
	local x0 = -w / 2
	draw.NoTexture()
	for _, cas in ipairs(COURONNE_CAS) do
		local col, e = cas[1], cas[2] and px(3) or 0
		surface.SetDrawColor(col.r, col.g, col.b, col.a)
		for _, tri in ipairs(POINTES[cas[2] and "encre" or "or"]) do surface.DrawPoly(tri) end
		draw.RoundedBox(px(3), x0 - e, h * 0.62 - e, w + 2 * e, h * 0.38 + 2 * e, col)
		for i = 0, 2 do
			local cx = x0 + w * (0.17 + 0.33 * i)
			local haut = (i == 1) and 0 or h * 0.22
			local rb = px(5) + e
			draw.RoundedBox(rb, cx - rb, haut - rb - px(2), rb * 2, rb * 2, col)
		end
	end
	draw.RoundedBox(0, x0 + px(4), h * 0.68, w - px(8), px(3), OR_SOMBRE)
	cam.PopModelMatrix()
end


local REFLET_POLY = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
couronnePreparer()



local annonce

local DUREE = 5.4
local function ressort(t) return 1 - math.exp(-7 * t) * math.cos(12 * t) end

local presents = {}
local function present(son)
	local p = presents[son]
	if p == nil then p = file.Exists("sound/" .. son, "GAME") presents[son] = p end
	return p
end

local function jouer(son, repli, hauteur, volume)
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if present(son) then
		lp:EmitSound(son, 75, hauteur or 100, volume or 1, CHAN_STATIC)
	elseif repli then
		surface.PlaySound(repli)
	end
end


local function preparerGain(montant)
	local gros = montant >= C.SeuilAnnonce
	local a = { genre = 0, montant = montant, gros = gros, debut = CurTime() + 0.18,
		police = gros and "kvn_noel_b_gros" or "kvn_noel_b_somme", tag = gros and "GROS CADEAU" or "CADEAU DE NOËL" }
	a.paliers = gros and 36 or 24
	a.compte = gros and 1.9 or (0.85 + 0.35 * math.Clamp(math.log10(montant / C.Min) / math.log10(C.Max / C.Min), 0, 1))
	a.textes = {}
	for j = 0, a.paliers do
		local v = math.floor(montant * j / a.paliers / 500 + 0.5) * 500
		if j == a.paliers then v = montant end
		a.textes[j] = "+" .. milliers(v) .. " $"
	end
	surface.SetFont(a.police)
	a.lf, a.hf = surface.GetTextSize(a.textes[a.paliers])
	a.largeurs = {}
	for j = 0, a.paliers do a.largeurs[j] = surface.GetTextSize(a.textes[j]) end
	surface.SetFont("kvn_noel_b_tag")
	a.ltag, a.htag = surface.GetTextSize(a.tag)
	a.j = -1

	a.ex, a.ey, a.evx, a.evy, a.et, a.er = {}, {}, {}, {}, {}, {}
	for i = 1, gros and 16 or 10 do
		local ang = (i / (gros and 16 or 10)) * math.pi * 2 + math.Rand(-0.2, 0.2)
		a.ex[i], a.ey[i] = math.cos(ang), math.sin(ang) * 0.55
		local v = math.Rand(140, 260)
		a.evx[i], a.evy[i] = math.cos(ang) * v, math.sin(ang) * v * 0.6
		a.et[i] = math.Rand(px(14), px(24))
		a.er[i] = math.Rand(0, 360)
	end

	if gros then
		a.px, a.py, a.pv, a.pr, a.ps, a.pt, a.pe = {}, {}, {}, {}, {}, {}, {}
		for i = 1, 60 do
			a.px[i] = math.Rand(-1, 1)
			a.py[i] = -math.Rand(0, 1.4)
			a.pv[i] = math.Rand(0.32, 0.55)
			a.pr[i] = math.Rand(0, 360)
			a.ps[i] = math.Rand(-420, 420)
			a.pt[i] = math.Rand(px(9), px(20))
			a.pe[i] = math.random() < 0.45
		end
	end
	return a
end

local function dessinerGain(a, t)
	local W = ScrW()
	local r = t - a.debut
	if r < 0 then return end

	local u = math.Clamp((r - 0.22) / a.compte, 0, 1)
	local j = math.floor(a.paliers * (1 - (1 - u) ^ 3) + 1e-6)
	if j ~= a.j then
		if j > 0 and j < a.paliers and a.j >= 0 then
			jouer(C.SonTic, nil, 92 + math.floor(38 * j / a.paliers), 0.5)
		end
		if j >= a.paliers and a.j < a.paliers then
			a.fin = t
			if a.gros and present(C.SonGros) then jouer(C.SonGros, nil, 100, 0.85)
			else jouer(C.Son, "garrysmod/save_load1.wav", 100, 0.8) end
		end
		a.j = j
	end
	local texte, lt = a.textes[j], a.largeurs[j]


	local s = ressort(r)
	local rot = -7 * math.exp(-6 * r) * math.cos(10 * r)
	local fe = a.fin and (t - a.fin) or -1
	if fe >= 0 then s = s * (1 + 0.1 * math.exp(-8 * fe) * math.sin(math.min(fe * 20, math.pi * 3))) end
	local sortie = math.Clamp((r - (DUREE - 0.35)) / 0.35, 0, 1)
	local alpha = 1 - sortie
	s = s * (1 - 0.06 * sortie)

	local w = math.max(a.lf + px(96), px(a.gros and 400 or 340))
	local h = px(a.gros and 104 or 94)
	local cx, cy = math.floor(W / 2), px(a.gros and 118 or 100) + math.floor(h / 2) - math.floor(px(14) * sortie)

	surface.SetAlphaMultiplier(alpha)
	M:Identity()
	V:SetUnpacked(cx, cy, 0) M:Translate(V)
	if math.abs(rot) > 0.02 then A:SetUnpacked(0, rot, 0) M:Rotate(A) end
	if math.abs(s - 1) > 0.002 then V:SetUnpacked(s, s, 1) M:Scale(V) end
	local filtre = math.abs(s - 1) > 0.002 or math.abs(rot) > 0.02
	if filtre then
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
	end
	cam.PushModelMatrix(M, true)


	local decoupe = DisableClipping(true)

	local x, y = -math.floor(w / 2), -math.floor(h / 2)
	autocollant(x, y, w, h, px(26), LAGON, LAGON_SOMBRE, a.gros and OR or nil)

	surface.SetFont(a.police)
	texteContour(texte, -math.floor(lt / 2), -math.floor(a.hf / 2) + px(5), OR, ENCRE, px(4), px(4))

	if fe >= 0 and fe < 0.5 then
		local p = fe / 0.5
		local bx = x - px(80) + (w + px(160)) * p
		REFLET.a = 70 * math.sin(p * math.pi)
		surface.SetDrawColor(REFLET.r, REFLET.g, REFLET.b, REFLET.a)
		draw.NoTexture()
		local q = REFLET_POLY
		q[1].x, q[1].y = bx, y + px(4)
		q[2].x, q[2].y = bx + px(34), y + px(4)
		q[3].x, q[3].y = bx + px(4), y + h - px(4)
		q[4].x, q[4].y = bx - px(30), y + h - px(4)
		surface.DrawPoly(q)
	end

	local tw, th = a.ltag + px(30), a.htag + px(10)
	local tx, ty = -math.floor(tw / 2), y - math.floor(th * 0.62)
	draw.RoundedBox(math.floor(th / 2) + px(3), tx - px(3), ty - px(3) + px(3), tw + px(6), th + px(6), ENCRE_0)
	draw.RoundedBox(math.floor(th / 2) + px(3), tx - px(3), ty - px(3), tw + px(6), th + px(6), ENCRE)
	draw.RoundedBox(math.floor(th / 2), tx, ty, tw, th, OR)
	draw.RoundedBoxEx(math.floor(th / 2), tx + px(2), ty + px(2), tw - px(4), math.floor(th * 0.4), OR_CLAIR, true, true, false, false)
	surface.SetFont("kvn_noel_b_tag")
	surface.SetTextColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
	surface.SetTextPos(-math.floor(a.ltag / 2), ty + math.floor((th - a.htag) / 2))
	surface.DrawText(a.tag)
	if a.gros then
		local sc = 1 + 0.08 * math.sin(r * 3)
		couronne(ty - px(32), sc)
	end
	DisableClipping(decoupe)
	cam.PopModelMatrix()
	if filtre then
		render.PopFilterMag()
		render.PopFilterMin()
	end


	if fe >= 0 and fe < 0.9 then
		surface.SetMaterial(MAT_ETOILE)
		local q = fe / 0.9
		for i = 1, #a.ex do
			local ex = cx + a.ex[i] * w * 0.5 + a.evx[i] * k * fe * (1 - q * 0.5)
			local ey = cy + a.ey[i] * h + a.evy[i] * k * fe * (1 - q * 0.5) + 120 * k * fe * fe
			local tl = a.et[i] * (1 - q) * (0.7 + 0.3 * math.sin(fe * 30 + i))
			DESSIN.r, DESSIN.g, DESSIN.b = 255, (i % 3 == 0) and 240 or 214, (i % 3 == 0) and 200 or 110
			surface.SetDrawColor(DESSIN.r, DESSIN.g, DESSIN.b, 255 * (1 - q))
			surface.DrawTexturedRectRotated(ex, ey, tl, tl, a.er[i] + fe * 200)
		end
	end
	if a.gros and r < 2.9 then
		local H = ScrH()
		local fin = 1 - math.Clamp((r - 2.4) / 0.5, 0, 1)
		for i = 1, #a.px do
			local yy = (a.py[i] + a.pv[i] * r) * H
			if yy > -px(30) and yy < H * 0.62 then
				local xx = cx + a.px[i] * px(560) + math.sin(r * 2 + i) * px(14)
				local al = 255 * fin * (1 - math.Clamp((yy / H - 0.42) / 0.2, 0, 1))
				local tl = a.pt[i]
				if a.pe[i] then
					surface.SetMaterial(MAT_ETOILE)
					surface.SetDrawColor(255, 222, 130, al)
					surface.DrawTexturedRectRotated(xx, yy, tl * 1.4, tl * 1.4, a.pr[i] + a.ps[i] * r * 0.3)
				else

					local c = math.abs(math.cos(math.rad(a.pr[i] + a.ps[i] * r)))
					surface.SetMaterial(MAT_PIECE)
					surface.SetDrawColor(255, 200 + 30 * c, 90 + 40 * c, al)
					surface.DrawTexturedRectRotated(xx, yy, math.max(1, tl * c), tl, a.pr[i] * 0.2)
				end
			end
		end
	end
	surface.SetAlphaMultiplier(1)
end


local function preparerLigne(genre, nom, montant)
	local a = { genre = genre, debut = CurTime() }
	if genre == 1 then
		a.t1 = string.format("%s a trouvé un cadeau de ", nom)
		a.t2 = milliers(montant) .. " $"
		a.t3 = " !"
	else
		a.t1, a.t2, a.t3 = "L'économie est en pause : le cadeau reste là, reviens dans un instant.", "", ""
	end
	surface.SetFont("kvn_noel_b_ligne")
	a.l1, a.h = surface.GetTextSize(a.t1)
	a.l3 = a.t3 ~= "" and surface.GetTextSize(a.t3) or 0
	surface.SetFont("kvn_noel_b_ligne_or")
	a.l2 = a.t2 ~= "" and surface.GetTextSize(a.t2) or 0
	return a
end

local function dessinerLigne(a, t)
	local r = t - a.debut
	local e = math.min(1, r / 0.25, (DUREE - r) / 0.3)
	e = e * e * (3 - 2 * e)
	local etoile = a.genre == 1 and px(18) or 0
	local w = a.l1 + a.l2 + a.l3 + px(36) + (etoile > 0 and etoile + px(8) or 0)
	local h = px(36)
	local x, y = math.floor(ScrW() / 2 - w / 2), px(96) - math.floor((1 - e) * px(10))
	surface.SetAlphaMultiplier(e)
	draw.RoundedBox(math.floor(h / 2), x, y, w, h, VERRE)
	surface.SetDrawColor(LISERE.r, LISERE.g, LISERE.b, LISERE.a)
	surface.DrawOutlinedRect(x + math.floor(h / 4), y, w - math.floor(h / 2), 1)
	local cx = x + px(18)
	if etoile > 0 then
		surface.SetMaterial(MAT_ETOILE)
		surface.SetDrawColor(OR.r, OR.g, OR.b, 255)
		surface.DrawTexturedRectRotated(cx + etoile / 2, y + h / 2, etoile * 1.3, etoile * 1.3, r * 40)
		cx = cx + etoile + px(8)
	end
	local ty = y + math.floor((h - a.h) / 2)
	surface.SetFont("kvn_noel_b_ligne")
	surface.SetTextColor(OMBRE_TEXTE.r, OMBRE_TEXTE.g, OMBRE_TEXTE.b, OMBRE_TEXTE.a)
	surface.SetTextPos(cx, ty + 1)
	surface.DrawText(a.t1)
	surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 255)
	surface.SetTextPos(cx, ty)
	surface.DrawText(a.t1)
	cx = cx + a.l1
	if a.t2 ~= "" then
		surface.SetFont("kvn_noel_b_ligne_or")
		surface.SetTextColor(OR.r, OR.g, OR.b, 255)
		surface.SetTextPos(cx, ty)
		surface.DrawText(a.t2)
		cx = cx + a.l2
		surface.SetFont("kvn_noel_b_ligne")
		surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 255)
		surface.SetTextPos(cx, ty)
		surface.DrawText(a.t3)
	end
	surface.SetAlphaMultiplier(1)
end

local function dessiner()
	local a = annonce
	local t = CurTime()
	if not a or t - a.debut > DUREE or not N.CV:GetBool() then
		annonce = nil
		hook.Remove("HUDPaint", "kvn_noel_cadeau")
		return
	end
	if a.genre == 0 then dessinerGain(a, t) else dessinerLigne(a, t) end
end

N.CadeauAnnonce = function() return annonce end

net.Receive("kvn_noel_cadeau", function()
	local genre = net.ReadUInt(2)
	local montant = net.ReadUInt(20)
	local nom = net.ReadString()
	if genre == 0 then
		if N.OuvertureConfirmee then N.OuvertureConfirmee(montant >= C.SeuilAnnonce) end
		annonce = preparerGain(montant)
	elseif genre == 1 then

		if annonce and annonce.genre == 0 then return end
		annonce = preparerLigne(1, nom, montant)
	else
		if N.OuvertureRefusee then N.OuvertureRefusee() end
		annonce = preparerLigne(2, "", 0)
	end
	hook.Add("HUDPaint", "kvn_noel_cadeau", dessiner)
end)

