-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/68-tirages.lua















local T = KAVEN.Tirages
local Ch = KAVEN.Charte



local NUIT, ENCRE, ENCRE2, CONTOUR = Color(11, 26, 32), Color(15, 42, 51), Color(21, 58, 70), Color(7, 17, 27)
local LAGON, TURQ, OR, OR_PALE = Color(127, 232, 220), Color(34, 201, 190), Color(255, 209, 102), Color(255, 226, 154)
local CRAIE, GRIS, CORAIL = Color(244, 247, 243), Color(157, 183, 189), Color(240, 106, 90)
local CONFETTIS = { OR, LAGON, CORAIL, Color(183, 140, 242), TURQ, OR_PALE }
local BLANC = Color(255, 255, 255)



local echelle, polices = 1, nil
local function P(nom) return "KvnTirage." .. nom end
local function u(v) return math.floor(v * echelle + 0.5) end

local function preparerPolices()
	local s = math.Clamp(ScrH() / 1080, 0.6, 1.6)
	if polices == s then return end
	polices, echelle = s, s

	local function titre(nom, css) surface.CreateFont(P(nom), { font = "Kaven Titre", size = math.floor(css * 1.145 * s), weight = 400, antialias = true, extended = true }) end
	local function texte(nom, css, famille) surface.CreateFont(P(nom), { font = famille or "Kaven Texte Fort", size = math.floor(css * 1.251 * s), weight = 400, antialias = true, extended = true }) end
	titre("Titre", 34) titre("Lot", 25) titre("Puce", 20) titre("Gagnant", 21) titre("K", 28) titre("Menu", 32) titre("Carte", 21) titre("Bouton", 18) titre("Section", 17)
	texte("Etiquette", 13) texte("Nom", 15) texte("Pied", 18, "Kaven Texte Moyen") texte("EnLice", 16, "Kaven Texte Moyen")
	texte("Corps", 15, "Kaven Texte Moyen") texte("Petit", 13, "Kaven Texte Moyen") texte("Champ", 22, "Kaven Titre")
end



local SONS = {}
local volume = CreateClientConVar("kaven_tirage_volume", "0.8", true, false, "Volume des sons du tirage au sort (0 a 1)")

local function chargerSon(nom)
	if SONS[nom] ~= nil then return end
	SONS[nom] = false
	sound.PlayURL(T.Sons .. nom .. ".ogg", "noplay noblock", function(ch)
		if IsValid(ch) then SONS[nom] = ch else SONS[nom] = nil end
	end)
end

local function jouer(nom, vitesse, vol)
	local ch = SONS[nom]
	if not IsValid(ch) then chargerSon(nom) return end
	ch:SetTime(0)
	ch:SetPlaybackRate(vitesse or 1)
	local maitre = GetConVar("volume")
	ch:SetVolume(math.Clamp(volume:GetFloat(), 0, 1) * (vol or 1) * (maitre and math.Clamp(maitre:GetFloat() * 1.6, 0.2, 1) or 1))
	ch:Play()
end

local function prechargerSons()
	for _, n in ipairs({ "annonce", "tic", "depart", "gagnant" }) do chargerSon(n) end
end




local ETOILE = {}
do
	for i = 0, 23 do
		local r = (i % 2 == 0) and 30 or 23.5
		local a = math.pi * i / 12 - math.pi / 2
		ETOILE[#ETOILE + 1] = { 32 + r * math.cos(a), 32 + r * math.sin(a) }
	end
end

local function etoile(x, y, taille, fond)
	local k = taille / 64
	local cx, cy = x + 32 * k, y + 32 * k
	draw.NoTexture()
	surface.SetDrawColor(fond)
	for i = 1, #ETOILE do
		local a, b = ETOILE[i], ETOILE[i % #ETOILE + 1]
		surface.DrawPoly({ { x = cx, y = cy }, { x = x + a[1] * k, y = y + a[2] * k }, { x = x + b[1] * k, y = y + b[2] * k } })
	end
end

local function logo(x, y, t)
	etoile(x, y + u(4), t, CONTOUR)
	etoile(x - u(2), y - u(2), t + u(4), CONTOUR)
	etoile(x, y, t, TURQ)
	draw.SimpleTextOutlined("K", P("K"), x + t / 2, y + t / 2 + u(1), CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, u(2.5), CONTOUR)
end


local function sticker(x, y, w, h, r, fond, contour, ep, ombre)
	if ombre and ombre > 0 then draw.RoundedBox(r, x, y + ombre, w, h, CONTOUR) end
	draw.RoundedBox(r, x, y, w, h, contour or CONTOUR)
	draw.RoundedBox(math.max(0, r - ep), x + ep, y + ep, w - 2 * ep, h - 2 * ep, fond)
end





local PAS_COIN = 8
local COINS = {}
for c, depart in ipairs({ -90, 0, 90, 180 }) do
	for k = 0, PAS_COIN do
		local a = math.rad(depart + k * 90 / PAS_COIN)
		COINS[#COINS + 1] = { math.cos(a), math.sin(a), c }
	end
end
local function nouvelleForme()
	local f = {}
	for i = 1, #COINS do f[i] = { x = 0, y = 0, u = 0, v = 0 } end
	return f
end
local function arrondi(f, x, y, w, h, r)
	r = math.min(r, w / 2, h / 2)
	for i = 1, #COINS do
		local c, s = COINS[i], f[i]
		local cx = (c[3] == 1 or c[3] == 2) and (x + w - r) or (x + r)
		local cy = (c[3] == 2 or c[3] == 3) and (y + h - r) or (y + r)
		s.x, s.y = cx + c[1] * r, cy + c[2] * r
		s.u, s.v = (s.x - x) / w, (s.y - y) / h
	end
	return f
end
local MASQUE = nouvelleForme()


local function anneau(x, y, w, h, r, ep, col)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255) render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(BLANC)
	surface.DrawPoly(arrondi(MASQUE, x + ep, y + ep, w - 2 * ep, h - 2 * ep, math.max(0, r - ep)))
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	draw.RoundedBox(r, x, y, w, h, col)
	render.SetStencilEnable(false)
end

local function triangle(x1, y1, x2, y2, x3, y3, col)
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly({ { x = x1, y = y1 }, { x = x2, y = y2 }, { x = x3, y = y3 } })
	surface.DrawPoly({ { x = x1, y = y1 }, { x = x3, y = y3 }, { x = x2, y = y2 } })
end

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

local function tronquer(texte, police, max)
	if largeur(texte, police) <= max then return texte end
	while #texte > 1 and largeur(texte .. "…", police) > max do texte = string.sub(texte, 1, -2) end
	return texte .. "…"
end



T.Etat = T.Etat or {}
local B = T.Etat
local confettis = {}
local panneau







local PHOTO = 184
local photos = {}

local function photo(i, sid)
	local ph = photos[i]
	if not ph then
		local rt = GetRenderTargetEx("kvn_tirage_photo_" .. i, PHOTO, PHOTO, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
		ph = { rt = rt, mat = CreateMaterial("kvn_tirage_photo_" .. i, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 }) }
		photos[i] = ph
	end
	if not IsValid(ph.av) then
		ph.av = vgui.Create("AvatarImage", panneau)
		ph.av:SetPaintedManually(true)
		ph.av:SetPos(0, 0)
		ph.av:SetSize(PHOTO, PHOTO)
		ph.sid = nil
	end
	if ph.sid ~= sid then
		ph.sid = sid
		if sid ~= "" then ph.av:SetSteamID(sid, 184) end
		ph.nee, ph.prochaine = RealTime(), 0
	end
	return ph
end


local function recopierPhotos(n)
	local now, faites = RealTime(), 0
	for i = 1, n do
		local ph = photos[i]
		if ph and IsValid(ph.av) and now >= ph.prochaine and faites < 6 then
			faites = faites + 1
			ph.prochaine = now + (now - ph.nee < 8 and 0.4 or 4)
			render.PushRenderTarget(ph.rt)
			render.Clear(0, 0, 0, 0, true, true)
			cam.Start2D()
			if ph.sid ~= "" then ph.av:PaintManual() end
			cam.End2D()
			render.PopRenderTarget()
		end
	end
end

local FORME_PHOTO = nouvelleForme()

local function dessinerPhoto(ph, x, y, t)
	surface.SetMaterial(ph.mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(arrondi(FORME_PHOTO, x, y, t, t, t * 22 / 92))
end


local function position(now)
	local sh = B.show
	if not sh then return 0 end
	if sh.phase == "annonce" or not B.K then return (B.derive or 0) + (now - (B.deriveT or now)) * 0.65 end
	if now <= sh.t0 then return B.p0 end
	local x = math.Clamp((now - sh.t0) / sh.duree, 0, 1)
	return B.p0 + (B.K - B.p0) * (1 - (1 - x) ^ 4.6)
end

local function viser(sh)

	local n = math.max(1, #sh.joueurs)
	B.p0 = position(CurTime())
	local K = math.ceil(B.p0 + math.max(36, n * 3))
	while K % n ~= ((sh.gagnant or 1) - 1) % n do K = K + 1 end
	B.K = K
end

local function moi()
	return IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or ""
end

local function recevoir(p)
	if p.phase == "fin" then
		if B.show and not B.sortie then B.sortie = RealTime() end
		return
	end
	local avant = B.show
	local nouveau = not avant or avant.id ~= p.id or B.sortie
	B.show = p
	B.sortie = nil
	if nouveau then
		B.apparu = RealTime()
		B.K, B.revele, B.dernierSlot = nil, nil, nil
		B.derive, B.deriveT = 0, CurTime()
		confettis = {}
		prechargerSons()
		if p.phase == "gagnant" then
			B.revele = RealTime() - 1
		else
			jouer(p.phase == "annonce" and "annonce" or "depart", 1, 0.9)
		end
	end
	if p.phase == "tourne" or p.phase == "gagnant" then
		if not B.K then
			viser(p)
			if not nouveau then jouer("depart", 1, 0.9) end
		end
	end
	if IsValid(panneau) then panneau:SetVisible(true) end
end

net.Receive(T.NetShow, function()
	local taille = net.ReadUInt(16)
	local brut = util.Decompress(net.ReadData(taille), 200000)
	local p = brut and util.JSONToTable(brut)
	if istable(p) then recevoir(p) end
end)



local function lancerConfettis(cx, cy)
	for i = 1, 110 do
		local a = math.rad(math.Rand(200, 340))
		local v = math.Rand(380, 980) * echelle
		confettis[#confettis + 1] = {
			x = cx + math.Rand(-40, 40) * echelle, y = cy, vx = math.cos(a) * v, vy = math.sin(a) * v,
			r = math.Rand(0, 360), vr = math.Rand(-540, 540), w = math.Rand(7, 13) * echelle, h = math.Rand(4, 6) * echelle,
			c = CONFETTIS[math.random(#CONFETTIS)], vie = math.Rand(2.4, 3.6), ne = RealTime(),
		}
	end
end

local function dessinerConfettis(dt)
	if #confettis == 0 then return end
	draw.NoTexture()
	local now = RealTime()
	for i = #confettis, 1, -1 do
		local c = confettis[i]
		local age = now - c.ne
		if age > c.vie then
			table.remove(confettis, i)
		else
			c.vy = c.vy + 1500 * echelle * dt
			c.vx = c.vx * (1 - 0.9 * dt)
			c.x, c.y, c.r = c.x + c.vx * dt, c.y + c.vy * dt, c.r + c.vr * dt
			local a = math.Clamp((c.vie - age) / 0.6, 0, 1) * 255
			surface.SetDrawColor(c.c.r, c.c.g, c.c.b, a)
			surface.DrawTexturedRectRotated(c.x, c.y, c.w, c.h * math.abs(math.cos(math.rad(c.r * 1.7))) + 1, c.r)
		end
	end
end



local MAT_G, MAT_D = Material("vgui/gradient-l"), Material("vgui/gradient-r")
local dernier = RealTime()

local function easeOutBack(x)
	local c1, c3 = 1.70158, 2.70158
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function textesDe(sh, now)
	local nb = sh.nb or #(sh.joueurs or {})
	local lice = nb .. (nb > 1 and " joueurs en lice" or " joueur en lice")
	if sh.phase == "annonce" then
		local reste = math.max(0, math.ceil((sh.fin or now) - now))
		return string.format("%d:%02d", math.floor(reste / 60), reste % 60), LAGON, lice, "tirage dans " .. reste .. " s", nil
	end
	local fini = B.revele ~= nil
	if not fini then return "En cours", OR, "Ça tourne…", "bonne chance à tous", nil end
	local g = sh.joueurs[sh.gagnant] or { n = "?", s = "" }
	if g.s == moi() then
		return "Gagné !", OR, "C'est toi ! Tu remportes " .. sh.lot, sh.genre == "argent" and "versés sur ton compte" or "le staff va te le remettre", true
	end
	return "Gagné !", OR, g.n .. " remporte " .. sh.lot, sh.genre == "argent" and "versés sur son compte" or "remis par le staff", true
end

local function peindre(pnl, W, H)
	local sh = B.show
	local real = RealTime()
	local dt = math.Clamp(real - dernier, 0, 0.1)
	dernier = real
	if not sh then dessinerConfettis(dt) return end
	preparerPolices()
	local now = CurTime()


	local entree = easeOutBack(math.Clamp((real - (B.apparu or real)) / 0.6, 0, 1))
	local sortie = B.sortie and math.Clamp((real - B.sortie) / 0.45, 0, 1) or 0
	if sortie >= 1 then
		B.show, B.sortie = nil, nil
		return
	end

	if sh.phase ~= "annonce" and sh.t0 and now > sh.t0 + sh.duree + T.DureeGagnant + 4 and not B.sortie then B.sortie = real end

	local LW = u(1180)
	local x0 = math.floor((W - LW) / 2)
	local y0 = u(26) - (1 - entree) * u(360) - sortie * sortie * u(380)


	local puce, puceFond, phrase, suite, gagne = textesDe(sh, now)
	local wTitre = largeur("TIRAGE AU SORT", P("Titre"))
	local wLot = largeur(sh.lot, P("Lot")) + largeur("À GAGNER", P("Etiquette")) + u(10) + u(32) + u(6)
	local wPuce = largeur(puce, P("Puce")) + u(32) + u(6)
	local lice = (sh.nb or #(sh.joueurs or {})) .. " en lice"
	local wLice = largeur(lice, P("EnLice"))
	local total = u(64) + u(14) + wTitre + u(14) + wLot + u(14) + wPuce + u(14) + wLice
	local x = x0 + math.floor((LW - total) / 2)
	local yH = y0 + u(4)
	logo(x, yH, u(64))
	x = x + u(64) + u(14)
	draw.SimpleTextOutlined("TIRAGE AU SORT", P("Titre"), x, yH + u(32), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, u(2), CONTOUR)
	x = x + wTitre + u(14)
	sticker(x, yH + u(8), wLot, u(48), u(24), ENCRE, OR, u(3), u(4))
	draw.SimpleText("À GAGNER", P("Etiquette"), x + u(17), yH + u(32), OR_PALE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleTextOutlined(sh.lot, P("Lot"), x + u(17) + largeur("À GAGNER", P("Etiquette")) + u(10), yH + u(32), OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, u(1.5), CONTOUR)
	x = x + wLot + u(14)
	sticker(x, yH + u(8), wPuce, u(48), u(24), puceFond, CONTOUR, u(3), u(4))
	draw.SimpleText(puce, P("Puce"), x + wPuce / 2, yH + u(32), NUIT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	x = x + wPuce + u(14)

	draw.SimpleTextOutlined(lice, P("EnLice"), x, yH + u(32), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, u(2), CONTOUR)


	local bx, by, bw, bh = x0 + u(20), y0 + u(78), u(1140), u(186)
	sticker(bx, by, bw, bh, u(30), ENCRE, CONTOUR, u(4), u(8))
	surface.SetDrawColor(LAGON.r, LAGON.g, LAGON.b, 40)
	surface.DrawOutlinedRect(bx + u(6), by + u(6), bw - u(12), bh - u(12), 1)

	local vx1, vx2 = bx + u(16), bx + bw - u(16)
	local cx = x0 + LW / 2
	local PAS = u(134)
	local pos = position(now)
	local joueurs = sh.joueurs or {}
	local n = #joueurs


	if n > 0 then
		local slot = math.floor(pos + 0.5)
		if B.dernierSlot and slot ~= B.dernierSlot and (sh.phase ~= "annonce") and not B.revele then
			local vitesse = math.abs(pos - (B.posAvant or pos)) / math.max(dt, 0.001)
			if real - (B.ticT or 0) > 0.03 then
				B.ticT = real
				jouer("tic", math.Clamp(0.85 + vitesse * 0.012, 0.85, 1.45), 0.55)
			end
		end
		B.dernierSlot = slot
		B.posAvant = pos
	end


	local revele = sh.phase ~= "annonce" and B.K and now >= (sh.t0 or now) + (sh.duree or 0)
	if revele and not B.revele then
		B.revele = real
		jouer("gagnant", 1, 1)
		lancerConfettis(cx, by + u(70))
	end


	for i = 1, n do photo(i, joueurs[i].s) end
	recopierPhotos(n)

	render.SetScissorRect(vx1, by, vx2, by + bh, true)
	if n > 0 then
		local premier = math.floor(pos - (cx - vx1) / PAS) - 1
		local dernierK = math.ceil(pos + (vx2 - cx) / PAS) + 1
		for k = premier, dernierK do
			local j = joueurs[(k % n) + 1]
			local c = cx + (k - pos) * PAS
			local estG = B.revele and B.K and k == B.K
			local echelleCarte = 1
			if estG then
				local t = math.Clamp((real - B.revele) / 0.5, 0, 1)
				echelleCarte = 1 + 0.12 * easeOutBack(t)
			end
			local ta = u(92) * echelleCarte
			local ax, ay = math.floor(c - ta / 2), math.floor(by + u(18) + (u(92) - ta) / 2)
			local bord = estG and OR or LAGON
			if estG then
				for g = 3, 1, -1 do draw.RoundedBox(u(30), ax - u(6) * g, ay - u(6) * g, ta + u(12) * g, ta + u(12) * g, Color(255, 209, 102, 22 * (4 - g))) end
			end
			draw.RoundedBox(u(30), ax - u(6), ay - u(6) + (estG and 0 or u(5)), ta + u(12), ta + u(12), CONTOUR)
			draw.RoundedBox(u(28), ax - u(4), ay - u(4), ta + u(8), ta + u(8), CONTOUR)
			draw.RoundedBox(u(26), ax - u(3), ay - u(3), ta + u(6), ta + u(6), bord)

			draw.RoundedBox(u(22), ax, ay, ta, ta, ENCRE2)
			dessinerPhoto(photo((k % n) + 1, j.s), ax, ay, ta)

			local nom = tronquer(j.n, P("Nom"), u(124))
			if estG then
				draw.SimpleTextOutlined(nom, P("Nom"), c, ay + ta + u(12), OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, u(1.5), CONTOUR)
			else
				draw.SimpleText(nom, P("Nom"), c, ay + ta + u(12), CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end

			if B.revele and not estG then
				local t = math.Clamp((real - B.revele) / 0.4, 0, 1)
				draw.RoundedBox(u(26), ax - u(8), ay - u(8), ta + u(16), ta + u(48), Color(ENCRE.r, ENCRE.g, ENCRE.b, 165 * t))
			end
		end
	end

	surface.SetDrawColor(ENCRE)
	surface.SetMaterial(MAT_G)
	surface.DrawTexturedRect(vx1, by + u(4), u(150), bh - u(8))
	surface.SetMaterial(MAT_D)
	surface.DrawTexturedRect(vx2 - u(150), by + u(4), u(150), bh - u(8))
	render.SetScissorRect(0, 0, 0, 0, false)


	local fx, fy, fw, fh = math.floor(cx - u(70)), by + u(8), u(140), u(162)
	local lueur = 0.55 + 0.25 * math.sin(real * (sh.phase == "annonce" and 3 or 9))
	for g = 1, 3 do anneau(fx - u(3) * g, fy - u(3) * g, fw + u(6) * g, fh + u(6) * g, u(26) + u(3) * g, u(3), Color(255, 209, 102, 30 * lueur * (4 - g))) end
	anneau(fx - u(3), fy - u(3), fw + u(6), fh + u(6), u(29), u(3), CONTOUR)
	anneau(fx, fy, fw, fh, u(26), u(4), OR)
	triangle(cx - u(18), by - u(4), cx + u(18), by - u(4), cx, by + u(21), CONTOUR)
	triangle(cx - u(15), by - u(2), cx + u(15), by - u(2), cx, by + u(18), OR)
	triangle(cx - u(18), by + bh + u(4), cx, by + bh - u(21), cx + u(18), by + bh + u(4), CONTOUR)
	triangle(cx - u(15), by + bh + u(2), cx, by + bh - u(18), cx + u(15), by + bh + u(2), OR)


	local wP = largeur(phrase, gagne and P("Gagnant") or P("Pied")) + u(12) + largeur(suite, P("Pied")) + u(44)
	local px, py = math.floor(x0 + (LW - wP) / 2), by + bh + u(12)
	sticker(px, py, wP, u(40), u(20), Color(11, 26, 32, 235), CONTOUR, u(3), 0)
	local tx = px + u(22)
	if gagne then
		draw.SimpleTextOutlined(phrase, P("Gagnant"), tx, py + u(20), OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, u(1.5), CONTOUR)
		tx = tx + largeur(phrase, P("Gagnant")) + u(12)
	else
		draw.SimpleText(phrase, P("Pied"), tx, py + u(20), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		tx = tx + largeur(phrase, P("Pied")) + u(12)
	end
	draw.SimpleText(suite, P("Pied"), tx, py + u(20), LAGON, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	dessinerConfettis(dt)
end

local function creerPanneau()
	if IsValid(panneau) then return end

	if IsValid(T.Panneau) then T.Panneau:Remove() end
	panneau = vgui.Create("DPanel")
	T.Panneau = panneau
	panneau:ParentToHUD()
	panneau:SetPos(0, 0)
	panneau:SetSize(ScrW(), ScrH())
	panneau:SetMouseInputEnabled(false)
	panneau:SetKeyboardInputEnabled(false)
	panneau.Paint = function(self, w, h)
		local ok, err = pcall(peindre, self, w, h)
		if not ok then
			render.SetStencilEnable(false)
			render.SetScissorRect(0, 0, 0, 0, false)
			ErrorNoHalt("[KAVEN] tirage (dessin) : " .. tostring(err) .. "\n")
			B.show = nil
		end
	end
	panneau.Think = function(self)
		if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then self:SetSize(ScrW(), ScrH()) end
		local actif = B.show ~= nil or #confettis > 0
		if self:IsVisible() ~= actif then self:SetVisible(actif) end
	end
	panneau:SetVisible(false)
end



local M = { liste = nil, choix = nil, form = nil }
local fen

local function envoyer(action, donnees)
	net.Start(T.NetCmd)
	net.WriteUInt(T.Actions[action], 4)
	net.WriteString(util.TableToJSON(donnees or {}) or "{}")
	net.SendToServer()
end

local function bouton(parent, texte, genre, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = function(self, w, h)
		local actif = self.kvnActif
		local survol = self:IsHovered() and self:IsEnabled()
		local enfonce = self:IsDown()
		local dy = enfonce and u(3) or 0
		local fond, bord, encre, police, ombre = ENCRE2, CONTOUR, CRAIE, P("Bouton"), u(4)
		if genre == "or" then fond, encre = OR, NUIT
		elseif genre == "lagon" then bord, encre = LAGON, LAGON
		elseif genre == "corail" then bord, encre = CORAIL, CORAIL
		elseif genre == "pilule" or genre == "carte" then
			police = genre == "pilule" and P("Corps") or P("Carte")
			if actif then fond, encre = (genre == "carte") and OR or LAGON, NUIT else ombre = 0 end
		end
		if not self:IsEnabled() then fond, encre, ombre = Color(21, 58, 70, 150), GRIS, 0 end
		local r = math.floor(math.min(h / 2, u(18)))
		if ombre > 0 and not enfonce then draw.RoundedBox(r, 0, ombre, w, h - ombre, CONTOUR) end
		draw.RoundedBox(r, 0, dy, w, h - ombre, bord)
		draw.RoundedBox(math.max(0, r - u(3)), u(3), u(3) + dy, w - u(6), h - ombre - u(6), fond)
		if survol then draw.RoundedBox(r, 0, dy, w, h - ombre, Color(255, 255, 255, 18)) end
		if self.kvnDetail then
			draw.SimpleText(texte, police, u(16), (h - ombre) / 2 - u(9) + dy, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(self.kvnDetail, P("Petit"), u(16), (h - ombre) / 2 + u(11) + dy, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(texte, police, w / 2, (h - ombre) / 2 + dy, encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") if rappel then rappel() end end
	return b
end

local function champ(parent, valeur, numerique)
	local e = vgui.Create("DTextEntry", parent)
	e:SetFont(P("Champ"))
	e:SetText(valeur or "")
	e:SetTextColor(CRAIE)
	e:SetCursorColor(LAGON)
	e:SetHighlightColor(Color(127, 232, 220, 90))
	if numerique then e:SetNumeric(true) end
	e:SetPaintBackground(false)
	e.Paint = function(self, w, h)
		draw.RoundedBox(u(16), 0, 0, w, h, self:HasFocus() and LAGON or CONTOUR)
		draw.RoundedBox(u(13), u(3), u(3), w - u(6), h - u(6), ENCRE2)
		self:DrawTextEntryText(numerique and OR or CRAIE, Color(127, 232, 220, 90), LAGON)
	end
	return e
end

local function libelle(parent, texte, x, y)
	local l = vgui.Create("DLabel", parent)
	l:SetFont(P("Corps"))
	l:SetTextColor(LAGON)
	l:SetText(texte)
	l:SizeToContents()
	l:SetPos(x, y)
	return l
end

local STATUTS = {
	pret = { "Prêt", LAGON }, annonce = { "Annoncé", OR }, tourne = { "En cours", OR },
	termine = { "Terminé", GRIS }, annule = { "Annulé", GRIS },
}

local construire

local function formulaireDe(t)
	if not t then return { id = 0, lot = "", genre = "argent", montant = "", sansStaff = true, sansAfk = true, delai = 60, statut = "pret" } end
	return { id = t.id, lot = t.lot, genre = t.genre, montant = t.genre == "argent" and tostring(t.montant) or "", sansStaff = t.sans_staff,
		sansAfk = t.sans_afk, delai = t.delai, statut = t.statut, gagnant = t.gagnant_nom, participants = t.participants, verse = t.verse }
end

local function lireForm()
	local f = M.form
	if IsValid(M.champLot) then f.lot = M.champLot:GetValue() end
	if IsValid(M.champMontant) then f.montant = M.champMontant:GetValue() end
	return f
end

construire = function()
	if not IsValid(fen) then return end
	fen.contenu:Clear()
	local C = fen.contenu
	local L = M.liste or { tirages = {}, compte = {} }
	M.form = M.form or formulaireDe(nil)
	local f = M.form


	local titreG = vgui.Create("DLabel", C)
	titreG:SetFont(P("Section")) titreG:SetTextColor(LAGON) titreG:SetText("TES TIRAGES") titreG:SizeToContents()
	titreG:SetPos(0, 0)
	local liste = vgui.Create("DScrollPanel", C)
	liste:SetPos(0, u(30))
	liste:SetSize(u(400), u(520))
	local vb = liste:GetVBar() vb:SetWide(u(6)) vb:SetHideButtons(true)
	vb.Paint = function() end
	vb.btnGrip.Paint = function(_, w, h) draw.RoundedBox(u(3), 0, 0, w, h, Color(127, 232, 220, 80)) end
	for _, t in ipairs(L.tirages or {}) do
		local carte = vgui.Create("DButton", liste)
		carte:SetText("")
		carte:Dock(TOP)
		carte:DockMargin(0, 0, u(8), u(10))
		carte:SetTall(u(78))
		local st = STATUTS[t.statut] or { t.statut, GRIS }
		local enCours = L.enCours == t.id
		carte.Paint = function(self, w, h)
			local choisi = f.id == t.id
			local fini = t.statut == "termine" or t.statut == "annule"
			draw.RoundedBox(u(20), 0, choisi and 0 or u(4), w, h - u(4), CONTOUR)
			draw.RoundedBox(u(20), 0, 0, w, h - u(4), choisi and OR or CONTOUR)
			draw.RoundedBox(u(17), u(3), u(3), w - u(6), h - u(10), fini and Color(17, 49, 59) or ENCRE2)
			if self:IsHovered() then draw.RoundedBox(u(17), u(3), u(3), w - u(6), h - u(10), Color(255, 255, 255, 12)) end
			draw.SimpleText(tronquer(t.lot, P("Carte"), w - u(150)), P("Carte"), u(16), u(22), t.genre == "argent" and OR or CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local etat = enCours and (L.phase == "annonce" and "Annoncé" or "En cours") or st[1]
			local pw = largeur(etat, P("Petit")) + u(20)
			draw.RoundedBox(u(12), w - pw - u(12), u(10), pw, u(24), CONTOUR)
			draw.RoundedBox(u(10), w - pw - u(10), u(12), pw - u(4), u(20), enCours and OR or (fini and NUIT or st[2]))
			draw.SimpleText(etat, P("Petit"), w - pw / 2 - u(12), u(22), (fini and not enCours) and GRIS or NUIT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local bas
			if t.statut == "termine" and t.gagnant_nom then
				bas = "Gagnant : " .. t.gagnant_nom .. " · " .. (t.participants or "?") .. " en lice" .. ((t.genre == "argent" and t.verse) and " · versé" or "")
			else
				bas = (t.genre == "argent" and "Argent · versé tout seul" or "Objet · remis par le staff")
			end
			draw.SimpleText(tronquer(bas, P("Petit"), w - u(30)), P("Petit"), u(16), u(52), t.statut == "termine" and CRAIE or GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		carte.DoClick = function()
			surface.PlaySound("garrysmod/ui_click.wav")
			M.form = formulaireDe(t)
			construire()
		end
	end
	local nouveau = bouton(C, "+ Nouveau tirage", "lagon", function() M.form = formulaireDe(nil) construire() end)
	nouveau:SetPos(0, u(560))
	nouveau:SetSize(u(400), u(56))


	local D = vgui.Create("DPanel", C)
	D:SetPos(u(422), 0)
	D:SetSize(u(698), u(616))
	D.Paint = function(_, w, h)
		draw.RoundedBox(u(24), 0, 0, w, h, CONTOUR)
		draw.RoundedBox(u(21), u(3), u(3), w - u(6), h - u(6), Color(11, 34, 41))
	end
	local modifiable = f.statut == "pret"
	local px, y = u(24), u(20)

	if not modifiable then
		local l = vgui.Create("DLabel", D)
		l:SetFont(P("Menu")) l:SetTextColor(f.genre == "argent" and OR or CRAIE) l:SetText(f.lot) l:SizeToContents() l:SetPos(px, y)
		y = y + u(56)
		local lignes = {
			(f.genre == "argent" and ("Argent : " .. T.Argent(tonumber(f.montant) or 0) .. (f.verse and " · versé" or "")) or "Objet · remis par le staff"),
			f.gagnant and ("Gagnant : " .. f.gagnant) or ("Statut : " .. ((STATUTS[f.statut] or { f.statut })[1])),
			f.participants and (f.participants .. " joueurs étaient en lice") or "",
		}
		for _, texte in ipairs(lignes) do
			if texte ~= "" then
				local d = vgui.Create("DLabel", D)
				d:SetFont(P("Corps")) d:SetTextColor(CRAIE) d:SetText(texte) d:SizeToContents() d:SetPos(px, y)
				y = y + u(30)
			end
		end
		if L.enCours == f.id and L.phase == "annonce" then
			local a = bouton(D, "Annuler l'annonce", "corail", function() envoyer("annuler") end)
			a:SetPos(px, u(540)) a:SetSize(u(240), u(56))
		elseif f.statut ~= "annonce" and f.statut ~= "tourne" then
			local s = bouton(D, "Retirer de la liste", "corail", function() envoyer("supprimer", { id = f.id }) M.form = formulaireDe(nil) end)
			s:SetPos(px, u(540)) s:SetSize(u(240), u(56))
		end
		return
	end

	libelle(D, "Le lot à gagner", px, y)
	M.champLot = champ(D, f.lot)
	M.champLot:SetPos(px, y + u(26)) M.champLot:SetSize(u(650), u(52))
	M.champLot:SetPlaceholderText(f.genre == "argent" and "laisse vide : le montant s'affiche" or "ex. Lamborghini Urus, VIP 1 mois…")
	y = y + u(92)

	libelle(D, "Type de lot", px, y)
	local function type_(id, titre, detail, x)
		local b = bouton(D, titre, "carte", function() lireForm() f.genre = id construire() end)
		b.kvnActif = f.genre == id
		b.kvnDetail = detail
		b:SetPos(x, y + u(26)) b:SetSize(u(318), u(72))
	end
	type_("argent", "Argent", "versé tout seul au gagnant", px)
	type_("objet", "Objet", "remis par le staff (voiture, VIP…)", px + u(332))
	y = y + u(112)

	if f.genre == "argent" then
		libelle(D, "Montant versé au gagnant ($)", px, y)
		M.champMontant = champ(D, f.montant, true)
		M.champMontant:SetPos(px, y + u(26)) M.champMontant:SetSize(u(260), u(50))
		local note = vgui.Create("DLabel", D)
		note:SetFont(P("Petit")) note:SetTextColor(GRIS) note:SetText("au grand livre, motif « tirage » (25 M$ au plus)") note:SizeToContents()
		note:SetPos(px + u(276), y + u(42))
		y = y + u(90)
	else
		M.champMontant = nil
	end



	libelle(D, "Qui participe", px, y)
	local regle = vgui.Create("DLabel", D)
	regle:SetFont(P("Corps")) regle:SetTextColor(CRAIE) regle:SetText("Tous les joueurs en ville, sauf :") regle:SizeToContents()
	regle:SetPos(px, y + u(26) + math.floor((u(46) - regle:GetTall()) / 2))
	local xf = px + regle:GetWide() + u(14)
	local function filtre(cle, titre, larg)
		local b = bouton(D, titre, "pilule", function() lireForm() f[cle] = not f[cle] construire() end)
		b.kvnActif = f[cle]
		b:SetPos(xf, y + u(26)) b:SetSize(larg, u(46))
		xf = xf + larg + u(10)
	end
	filtre("sansStaff", "le staff", u(130))
	filtre("sansAfk", "les absents (AFK)", u(200))
	y = y + u(86)

	libelle(D, "Annonce avant le tirage", px, y)
	local noms = { [0] = "Tout de suite", [30] = "30 s", [60] = "1 min", [120] = "2 min" }
	local xd = px
	for _, d in ipairs(T.Delais) do
		local larg = d == 0 and u(160) or u(100)
		local b = bouton(D, noms[d], "pilule", function() lireForm() f.delai = d construire() end)
		b.kvnActif = f.delai == d
		b:SetPos(xd, y + u(26)) b:SetSize(larg, u(46))
		xd = xd + larg + u(10)
	end


	local cpt = L.compte or {}
	local nb = (f.sansStaff and f.sansAfk) and cpt.lesDeux or (f.sansStaff and cpt.sansStaff) or (f.sansAfk and cpt.sansAfk) or cpt.tous or 0
	local info = vgui.Create("DLabel", D)
	info:SetFont(P("Corps")) info:SetTextColor(CRAIE)
	info:SetText((nb or 0) .. (nb == 1 and " joueur participerait" or " joueurs participeraient"))
	info:SizeToContents()
	info:SetPos(px, u(556))
	local enr = bouton(D, "Enregistrer", "lagon", function()
		local d = lireForm()
		if (d.id or 0) == 0 then M.attendNouveau = true end
		envoyer("enregistrer", { id = d.id, lot = d.lot, genre = d.genre, montant = tonumber(d.montant) or 0, sansStaff = d.sansStaff, sansAfk = d.sansAfk, delai = d.delai })
	end)
	enr:SetPos(u(280), u(540)) enr:SetSize(u(150), u(56))
	local lancer = bouton(D, "Lancer le tirage", "or", function()
		local d = lireForm()
		if (d.id or 0) == 0 then M.attendNouveau = true end
		envoyer("enregistrer", { id = d.id, lot = d.lot, genre = d.genre, montant = tonumber(d.montant) or 0, sansStaff = d.sansStaff, sansAfk = d.sansAfk, delai = d.delai, lancer = true })
	end)
	lancer:SetPos(u(442), u(540)) lancer:SetSize(u(232), u(56))
	if L.enCours then lancer:SetEnabled(false) end
	if f.id and f.id > 0 then
		local s = bouton(D, "Retirer", "corail", function() envoyer("supprimer", { id = f.id }) M.form = formulaireDe(nil) end)
		s:SetPos(u(442), u(476)) s:SetSize(u(232), u(50))
	end
end

local function ouvrirMenu()
	preparerPolices()
	if IsValid(fen) then fen:MakePopup() return end
	if IsValid(T.Fenetre) then T.Fenetre:Remove() end
	fen = vgui.Create("DFrame")
	T.Fenetre = fen
	fen:SetSize(math.min(u(1180), ScrW() - 40), math.min(u(760), ScrH() - 40))
	fen:Center()
	fen:SetTitle("")
	fen:ShowCloseButton(false)
	fen:SetDraggable(true)
	fen:MakePopup()
	fen.Paint = function(self, w, h)
		draw.RoundedBox(u(30), 0, u(10), w, h - u(10), CONTOUR)
		draw.RoundedBox(u(30), 0, 0, w, h - u(10), CONTOUR)
		draw.RoundedBox(u(27), u(4), u(4), w - u(8), h - u(18), ENCRE)
		logo(u(30), u(24), u(56))
		draw.SimpleTextOutlined("Tirages au sort", P("Menu"), u(100), u(40), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, u(2), CONTOUR)
		draw.SimpleText("Choisis le lot, lance : toute la ville voit le tirage en haut de l'écran.", P("Corps"), u(100), u(74), GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local fermer = bouton(fen, "X", "normal", function() fen:Close() end)
	fermer:SetPos(fen:GetWide() - u(76), u(26)) fermer:SetSize(u(46), u(46))
	fen.contenu = vgui.Create("DPanel", fen)
	fen.contenu:SetPos(u(30), u(110))
	fen.contenu:SetSize(fen:GetWide() - u(60), fen:GetTall() - u(130))
	fen.contenu.Paint = function() end
	fen.Think = function(self)
		if (self.kvnProchaine or 0) < RealTime() then
			self.kvnProchaine = RealTime() + 2
			envoyer("liste")
		end
	end
	construire()
	envoyer("liste")
end

net.Receive(T.NetListe, function()
	local taille = net.ReadUInt(16)
	local brut = util.Decompress(net.ReadData(taille), 200000)
	local l = brut and util.JSONToTable(brut)
	if not istable(l) then return end

	if brut == M.brut and not M.attendNouveau then return end
	M.brut = brut
	M.liste = l

	if M.form and M.form.id and M.form.id > 0 then
		for _, t in ipairs(l.tirages or {}) do
			if t.id == M.form.id and t.statut ~= M.form.statut then M.form = formulaireDe(t) end
		end
	elseif M.form and (M.form.id or 0) == 0 and l.tirages and l.tirages[1] and M.attendNouveau then
		M.form = formulaireDe(l.tirages[1])
		M.attendNouveau = nil
	end

	local tape = (IsValid(M.champLot) and M.champLot:HasFocus()) or (IsValid(M.champMontant) and M.champMontant:HasFocus())
	if IsValid(fen) and not tape then construire() end
end)

concommand.Add("kaven_tirage", function()
	if not T.Gerant(LocalPlayer()) then return end
	ouvrirMenu()
end)



local function demarrer()
	preparerPolices()
	creerPanneau()
	envoyer("etat")
	timer.Simple(6, prechargerSons)
end
hook.Add("InitPostEntity", "kaven_tirages", function() timer.Simple(2, demarrer) end)
if IsValid(LocalPlayer()) then demarrer() end

