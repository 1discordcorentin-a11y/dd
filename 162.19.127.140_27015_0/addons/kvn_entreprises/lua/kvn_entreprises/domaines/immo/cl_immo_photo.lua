-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/immo/cl_immo_photo.lua















local E = KvnEntreprises
local IM = E.Immo
local CM = E.Commandes
local S = IM and IM.cl
if not (S and CM and CM.HUD) then return end
local H = CM.HUD
local C2 = S.C
local F = S.F
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp
local LEFT, CENTER, RIGHT, TOP = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP
local CP = E.Config.Immo.photo






local PW, PH, PAS = 384, 256, 256
IM.RT = IM.RT or {}
local function cible(i)
	local c = IM.RT[i]
	if c then return c end
	local rt = GetRenderTargetEx("kvn_immo_photo_" .. i, 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 256 + 4 + 8, 0, IMAGE_FORMAT_RGB888)
	local mat = CreateMaterial("kvn_immo_photo_m" .. i, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	c = { rt = rt, mat = mat }
	IM.RT[i] = c
	return c
end
S.CibleRendu = cible


function S.Capturer(i, region, origine, angles, champ)
	local c = cible(i)
	if not c then return false end

	local f43 = 2 * math.deg(math.atan(math.tan(math.rad(champ / 2)) * (4 / 3) / (PW / PH)))
	S.enCapture = true
	render.PushRenderTarget(c.rt)
	render.RenderView({ origin = origine, angles = angles, x = 0, y = region * PAS, w = PW, h = PH, fov = f43, aspectratio = PW / PH,
		drawhud = false, drawviewmodel = false, dopostprocess = false, drawmonitors = false })
	render.PopRenderTarget()
	S.enCapture = false
	return true
end


function S.DessinerPhoto(i, region, x, y, w, h, a)
	local c = IM.RT[i]
	if not c then return end
	surface.SetMaterial(c.mat)
	surface.SetDrawColor(255, 255, 255, 255 * (a or 1))
	surface.DrawTexturedRectUV(x, y, w, h, 0, region * PAS / 512, PW / 512, (region * PAS + PH) / 512)
end






function S.Viseur(W, Hh)
	local k = min(W / 1920, Hh / 1080)
	local mx = max(560 * k, 0.2802 * W + 24 * k, 360 * k + 24 * k)
	local fw = W - 2 * mx
	local fh = fw * 2 / 3
	local hmax = min(Hh * 0.66, 2 * (Hh / 2 - 110 * k))
	if fh > hmax then fh = hmax fw = fh * 3 / 2 end
	local x0, y0 = floor(W / 2 - fw / 2), floor(Hh / 2 - fh / 2)
	local V = { k = k, cadre = { x0, y0, floor(fw), floor(fh) } }
	V.lettre = { x0 + floor(16 * k), y0 + floor(14 * k), floor(68 * k), floor(68 * k) }
	V.conseil = { x0 + floor(96 * k), y0 + floor(18 * k), floor(min(fw - 112 * k, 420 * k)), floor(26 * k) }
	V.jauges = { x0 + floor(96 * k), y0 + floor(50 * k), floor(3 * 92 * k), floor(30 * k) }
	V.aide = { x0 + floor(16 * k), y0 + floor(fh - 38 * k), floor(fw - 32 * k), floor(24 * k) }
	local pw, ph = floor(176 * k), floor(99 * k)
	V.tirage = { x0 + floor(fw - pw - 16 * k), y0 + floor(fh - ph - 48 * k), pw, ph }
	V.liste = { x0, y0 + floor(fh + 12 * k), floor(fw), floor(30 * k) }
	return V
end



local function fovDe(m) return m.ga and CP.fov_grand_angle or CP.fov end

local function debut(m)
	m.bien = IM.Bien(net.ReadUInt(8))
	m.nuit, m.flash, m.ga_ok = net.ReadBool(), net.ReadBool(), net.ReadBool()
	m.cibles, m.cibleDe, m.best, m.region, m.lettres = {}, {}, {}, {}, {}
	for t = 1, net.ReadUInt(3) do
		local piece = net.ReadUInt(4)
		m.cibles[t] = { piece = piece, nom = m.bien and m.bien.pieces[piece] and m.bien.pieces[piece].nom or "Façade" }
		if piece > 0 then m.cibleDe[piece] = t end
	end
	m.lampes = {}
	for i = 1, net.ReadUInt(3) do
		local p = net.ReadVector()

		local b = IM.Bornes[IM.Modele(IM.Modeles.lampe) or ""]
		local hl = b and math.max(30, (b[6] - b[3]) - 14) or 52
		m.lampes[i] = { pos = p, piece = net.ReadUInt(4), on = false, rayon = 18, haut = 40, lumiere = p + Vector(0, 0, hl), prompt = p + Vector(0, 0, 40) }
	end
	m.desordre = {}
	for i = 1, net.ReadUInt(2) do
		local p = net.ReadVector()
		m.desordre[i] = { pos = p, piece = net.ReadUInt(4), rayon = 18, haut = 8, prompt = p + Vector(0, 0, 8) }
	end
	if net.ReadBool() then
		m.facade = { cercle = net.ReadVector(), centre = net.ReadVector() }
		for t, c in ipairs(m.cibles) do if c.piece == 0 then m.facade.t = t c.nom = "Façade" end end
	end
	m.panneau = net.ReadVector()
	m.lacet_panneau = net.ReadUInt(9)
	m.o = { flash = m.flash, nuit = m.nuit, lampes = 0, lampes_n = 0, desordre = false }
	m.tirages = {}


	m.liste = nil
end

local function etat(quoi, m)
	if quoi == IM.ETAT.LAMPE then
		local n, on = net.ReadUInt(3), net.ReadBool()
		if m.lampes[n] then m.lampes[n].on = on end
	elseif quoi == IM.ETAT.RANGE then
		local n = net.ReadUInt(2)
		if m.desordre[n] then m.desordre[n].cache = true end
	elseif quoi == IM.ETAT.APPAREIL then
		m.ga = net.ReadBool()
	end
end


local function photo(r)
	local m = S.m
	if not m or m.genre ~= IM.GENRE.PHOTO then return end
	local tir = m.tirages[#m.tirages]
	if tir and not tir.note then tir.note = r tir.lettre = r.t > 0 and IM.Lettre(r.score) or "–" end
	if r.t > 0 and r.score > (m.best[r.t] or -1) then
		m.best[r.t] = r.score
		m.lettres[r.t] = IM.Lettre(r.score)

		if tir and tir.t == r.t then m.region[r.t] = tir.region end
		m.liste = nil
	end
end



local O = Vector()


local function noteDirecte(m, moi)
	local pos = moi:GetPos()
	local eye, dir = moi:EyePos(), moi:GetAimVector()
	if m.facade and not IM.Dedans(m.bien, pos) then
		local s, c, r, l, mot = IM.NoterFacade(m.facade.cercle, m.facade.centre, eye, dir)
		return s, c, r, l, mot, m.facade.t
	end
	local i = IM.PieceDe(m.bien, pos)
	m.vpiece = i
	local t = i and m.cibleDe[i]
	if not t then return 0, 0, 0, 0, "hors", nil end
	local o = m.o
	o.lampes, o.lampes_n, o.desordre = 0, 0, false
	for _, l in ipairs(m.lampes) do if l.piece == i then o.lampes_n = o.lampes_n + 1 if l.on then o.lampes = o.lampes + 1 end end end
	for _, x in ipairs(m.desordre) do if x.piece == i and not x.cache then o.desordre = true end end
	local s, c, r, l, mot = IM.NoterPhoto(m.bien.pieces[i], eye, dir, fovDe(m), o)
	return s, c, r, l, mot, t
end

local function think(m, now, dt, moi)

	local cm = CM.cl and CM.cl.m
	local w = moi:GetActiveWeapon()
	local outil = IsValid(w) and w:GetClass() == E.Config.Commandes.outil
	local pos = moi:GetPos()
	local dedans = m.bien and (IM.Dedans(m.bien, pos) or (m.facade and pos:DistToSqr(m.facade.cercle) < (CP.facade_rayon * 3) ^ 2))
	local visee = moi:Alive() and outil and cm ~= nil and cm.i >= 2 and dedans == true
	if visee ~= S.visee then S.visee = visee m.lettreA = nil end

	E.OutilCache = visee == true

	for i, l in ipairs(m.lampes) do
		if l.on then
			local dl = DynamicLight(moi:EntIndex() * 16 + i)
			if dl then
				dl.pos = l.lumiere
				dl.r, dl.g, dl.b = 255, 214, 160
				dl.brightness = m.nuit and 3 or 2
				dl.decay = 0
				dl.size = 340
				dl.dietime = CurTime() + 0.2
			end
		end
	end
	if visee then
		local s, c, r, l, mot, t = noteDirecte(m, moi)
		m.vs, m.vc, m.vr, m.vl, m.vmot, m.vt = s, c, r, l, mot, t
		local lettre = t and IM.Lettre(s) or "–"
		if lettre == "A" and m.lettreA ~= true then
			m.lettreA = true
			moi:EmitSound(IM.Modeles.sons.mise_au_point, 45, 120, 0.25, CHAN_STATIC)
		elseif lettre ~= "A" then
			m.lettreA = false
		end
		m.vlettre = lettre
	end
end


local function declic()
	local m = S.m
	if not (m and m.genre == IM.GENRE.PHOTO and S.visee) then return end
	local now = RealTime()
	if now < (m.cliche_t or 0) then return end
	m.cliche_t = now + CP.cadence
	m.capture = now
end

local function capturer(m, now)
	local moi = LocalPlayer()
	local V = S.lay
	local t = m.vt
	local i = t or 8
	local region = t and (1 - (m.region[t] or 1)) or 0

	local fovEcran = moi:GetFOV()
	local W, Hh = ScrW(), ScrH()
	local hs = math.atan(math.tan(math.rad(fovEcran / 2)) * (W / Hh) / (4 / 3))
	local hf = math.deg(math.atan(math.tan(hs) * V.cadre[3] / W))
	S.Capturer(i, region, EyePos(), EyeAngles(), 2 * hf)
	m.tirages[#m.tirages + 1] = { t = t, i = i, region = region, t0 = now, lettre = t and IM.Lettre(m.vs or 0) or "–" }
	while #m.tirages > 3 do table.remove(m.tirages, 1) end
	m.flash_t = now
end

local COUL_LETTRE = { A = C2["or"], B = C2.sarcelle, C = C2.c100, D = C2.corail, E = C2.corail, F = C2.corail }
S.CoulLettre = COUL_LETTRE

local function coin(x, y, dx, dy, l, e, c, a)
	surface.SetDrawColor(c.r, c.g, c.b, 255 * a)
	surface.DrawRect(dx > 0 and x or x - l, y - (dy > 0 and 0 or e), l, e)
	surface.DrawRect(x - (dx > 0 and 0 or e), dy > 0 and y or y - l, e, l)
end

local BLANC = Color(255, 255, 255, 230)
local BOITE = { Vector(), Vector(), Vector(), Vector(), Vector(), Vector(), Vector(), Vector() }
local NOMS_J = { "Cadre", "Recul", "Lumière" }
local VALS = { 0, 0, 0 }

local function viseur(m, now)
	local W, Hh = ScrW(), ScrH()
	if not S.lay or S.lay.W ~= W or S.lay.H ~= Hh then
		S.lay = S.Viseur(W, Hh)
		S.lay.W, S.lay.H = W, Hh
	end
	local V = S.lay
	local k = V.k
	if m.capture then
		m.capture = nil
		capturer(m, now)
	end
	local x0, y0, fw, fh = V.cadre[1], V.cadre[2], V.cadre[3], V.cadre[4]

	local l, e = floor(30 * k), max(2, floor(2 * k))
	coin(x0, y0, 1, 1, l, e, BLANC, 0.9)
	coin(x0 + fw, y0, -1, 1, l, e, BLANC, 0.9)
	coin(x0, y0 + fh, 1, -1, l, e, BLANC, 0.9)
	coin(x0 + fw, y0 + fh, -1, -1, l, e, BLANC, 0.9)
	surface.SetDrawColor(255, 255, 255, 46)
	surface.DrawRect(x0 + floor(fw / 3), y0, 1, fh)
	surface.DrawRect(x0 + floor(2 * fw / 3), y0, 1, fh)
	surface.DrawRect(x0, y0 + floor(fh / 3), fw, 1)
	surface.DrawRect(x0, y0 + floor(2 * fh / 3), fw, 1)

	local t = m.vt
	local pc = t and m.cibles[t] and m.bien.pieces[m.cibles[t].piece]
	if pc or (t and m.facade and t == m.facade.t) then
		local cx, cy, cz, hx, hy, hz
		if pc then
			cx, cy, cz = pc.pos.x, pc.pos.y, pc.pos.z + 40
			hx, hy, hz = (pc.mx.x - pc.mn.x) * 0.22, (pc.mx.y - pc.mn.y) * 0.22, 26
		else
			cx, cy, cz = m.facade.centre.x, m.facade.centre.y, m.facade.centre.z
			hx, hy, hz = 160, 160, 110
		end
		local bx0, by0, bx1, by1, vis = math.huge, math.huge, -math.huge, -math.huge, 0
		local j = 0
		for sx = -1, 1, 2 do for sy = -1, 1, 2 do for sz = -1, 1, 2 do
			j = j + 1
			local v = BOITE[j]
			v:SetUnpacked(cx + sx * hx, cy + sy * hy, cz + sz * hz)
			local sc = v:ToScreen()
			if sc.visible then
				vis = vis + 1
				bx0, by0, bx1, by1 = min(bx0, sc.x), min(by0, sc.y), max(bx1, sc.x), max(by1, sc.y)
			end
		end end end
		if vis >= 4 then
			bx0, by0 = Clamp(bx0, x0 + 4, x0 + fw - 4), Clamp(by0, y0 + 4, y0 + fh - 4)
			bx1, by1 = Clamp(bx1, x0 + 4, x0 + fw - 4), Clamp(by1, y0 + 4, y0 + fh - 4)
			if bx1 - bx0 > 12 and by1 - by0 > 12 then
				local lg = floor(min(bx1 - bx0, by1 - by0) * 0.22)
				local c = C2["or"]
				coin(bx0, by0, 1, 1, lg, e, c, 0.85)
				coin(bx1, by0, -1, 1, lg, e, c, 0.85)
				coin(bx0, by1, 1, -1, lg, e, c, 0.85)
				coin(bx1, by1, -1, -1, lg, e, c, 0.85)
			end
		end
	end

	local lettre = m.vlettre or "–"
	local lb = V.lettre
	H.Panneau(lb[1], lb[2], lb[3], lb[4], 1, true)
	H.Texte(lettre, F.lettre, lb[1] + lb[3] / 2, lb[2] + lb[4] / 2, COUL_LETTRE[lettre] or C2.c66, CENTER, CENTER)
	local mot = m.vmot or "hors"
	local cb = V.conseil
	H.TexteMonde(IM.Conseils[mot] or IM.Conseils.hors, F.nom, F.nomO, cb[1], cb[2] + cb[4] / 2, mot == "parfait" and C2["or"] or C2.mondeC, LEFT, CENTER)
	local jb = V.jauges
	local jw = floor(84 * k)
	local valeurs = VALS
	valeurs[1], valeurs[2], valeurs[3] = (m.vc or 0) / 40, (m.vr or 0) / 30, (m.vl or 0) / 30
	for i = 1, 3 do
		local jx = jb[1] + (i - 1) * floor(92 * k)
		H.TexteMonde(NOMS_J[i], F.petit, nil, jx, jb[2], C2.mondeC66, LEFT, TOP)
		surface.SetDrawColor(255, 255, 255, 60)
		surface.DrawRect(jx, jb[2] + floor(21 * k), jw, max(2, floor(4 * k)))
		local v = Clamp(valeurs[i], 0, 1)
		local c = v >= 0.85 and C2["or"] or (v >= 0.5 and C2.sarcelle or C2.corail)
		surface.SetDrawColor(c.r, c.g, c.b, 255)
		surface.DrawRect(jx, jb[2] + floor(21 * k), floor(jw * v), max(2, floor(4 * k)))
	end


	local ab = V.aide
	local cm = CM.cl and CM.cl.m
	local prete = cm ~= nil and cm.i >= 3


	local lampeIci, desordreIci = false, false
	for _, l in ipairs(m.lampes) do if l.piece == m.vpiece then lampeIci = true end end
	for _, x in ipairs(m.desordre) do if x.piece == m.vpiece and not x.cache then desordreIci = true end end
	if not m.aideTexte or m.aideGa ~= m.ga_ok or m.aidePrete ~= prete or m.aideL ~= lampeIci or m.aideD ~= desordreIci then
		m.aideGa, m.aidePrete, m.aideL, m.aideD = m.ga_ok, prete, lampeIci, desordreIci
		m.aideTexte = prete and "Annonce prête : publie-la au panneau"
			or ("Clic gauche : photo" .. (m.ga_ok and "   ·   Clic droit : grand-angle" or "") .. (lampeIci and "   ·   E : lampe" or "")
			.. (desordreIci and "   ·   E : ranger" or ""))
	end
	H.TexteMonde(m.aideTexte, prete and F.nom or F.petit, prete and F.nomO or nil, ab[1] + ab[3] / 2, ab[2] + ab[4] / 2,
		prete and C2.jaune or C2.mondeC66, CENTER, CENTER, prete and 1 or 0.8)

	local tir = m.tirages[#m.tirages]
	if tir and now - tir.t0 < 2.6 then
		local age = now - tir.t0
		local tb = V.tirage
		local f = Clamp(age / 0.28, 0, 1)
		f = 1 - (1 - f) * (1 - f)
		local x = Lerp(f, x0 + fw / 2 - tb[3] / 2, tb[1])
		local y = Lerp(f, y0 + fh / 2 - tb[4] / 2, tb[2])
		local a = age > 2.2 and (2.6 - age) / 0.4 or 1
		local bord = max(3, floor(5 * k))
		surface.SetDrawColor(250, 248, 240, 255 * a)
		surface.DrawRect(x - bord, y - bord, tb[3] + 2 * bord, tb[4] + 2 * bord + floor(16 * k))
		S.DessinerPhoto(tir.i, tir.region, x, y, tb[3], tb[4], a)
		if m.nuit then surface.SetDrawColor(10, 20, 50, 90 * a) surface.DrawRect(x, y, tb[3], tb[4]) end
		local lt = tir.lettre or "–"
		H.Texte(lt, F.nom, x + tb[3] - floor(10 * k), y + tb[4] + floor(1 * k), COUL_LETTRE[lt] or C2.encre, RIGHT, TOP, a)
	end

	if m.flash_t and now - m.flash_t < 0.16 then
		surface.SetDrawColor(255, 255, 255, 235 * (1 - (now - m.flash_t) / 0.16))
		surface.DrawRect(x0, y0, fw, fh)
	end

	if not m.liste then
		m.liste = {}
		for tt, c in ipairs(m.cibles) do m.liste[tt] = c.nom .. "  " .. (m.lettres[tt] or "–") end
		m.listeTexte = table.concat(m.liste, "     ·     ")
	end
	local lb2 = V.liste
	H.TexteMonde(m.listeTexte or "", F.nom, F.nomO, lb2[1] + lb2[3] / 2, lb2[2] + lb2[4] / 2, C2.mondeC, CENTER, CENTER)


	local vd = S.Vise(m.desordre, 120, 18, 8)
	if vd then S.Prompt(m.desordre[vd].prompt, "Ranger", "e", true)
	else
		local vl = S.Vise(m.lampes, 120, 18, 40)
		if vl then S.Prompt(m.lampes[vl].prompt, m.lampes[vl].on and "Éteindre la lampe" or "Allumer la lampe", "e", true) end
	end
end


local function liste(m, now)
	local kk = S.k or 1
	local w = floor(220 * kk)
	local n = #m.cibles
	local h = floor((16 + 24 + n * 24 + 10) * kk)
	local x, y = S.PlaceCote(w)
	H.Panneau(x, y, w, h, 1)
	H.Texte(m.nuit and "Photos de nuit" or "Photos de l'annonce", F.nom, x + 14 * kk, y + 14 * kk, C2.c100, LEFT, TOP)
	for t, c in ipairs(m.cibles) do
		local yy = y + (16 + 24 + (t - 1) * 24) * kk
		H.Texte(c.nom, F.texte2, x + 14 * kk, yy, C2.c66, LEFT, TOP)
		local lt = m.lettres[t] or "–"
		H.Texte(lt, F.nom, x + w - 14 * kk, yy, COUL_LETTRE[lt] or C2.c46, RIGHT, TOP)
	end
	S.Cote(x, y, w, h)
end

local function hud(m, now)
	if S.visee then viseur(m, now) else liste(m, now) end
end


local ANG0 = Angle(0, 0, 0)
local function monde(m, now, eye)
	if not m.facade then return end
	local c = m.facade.cercle
	local mat = H.Mat and H.Mat.anneau
	if not mat then return end
	O:SetUnpacked(c.x, c.y, c.z + 2)
	cam.Start3D2D(O, ANG0, 1)
		surface.SetMaterial(mat)
		local col = C2["or"]
		surface.SetDrawColor(col.r, col.g, col.b, 200 + 55 * math.sin(now * 3))
		local r = CP.facade_rayon
		surface.DrawTexturedRect(-r, -r, 2 * r, 2 * r)
	cam.End3D2D()
end


local function recap(r, now)
	local age = now - r.t0
	if age > 6 then return false end
	local L = CM.cl and CM.cl.L
	local rb = L and L.recap
	if not rb then return age < 1 end
	local kk = L.k
	local n = #r.photos
	if n == 0 then return false end
	local pw, ph, gap = floor(150 * kk), floor(84 * kk), floor(12 * kk)
	local tot = n * pw + (n - 1) * gap
	local x = floor(L.W / 2 - tot / 2)
	local y = rb.y + rb.h + floor(14 * kk)
	local a = Clamp(min((age - 0.6) / 0.3, (6 - age) / 0.4), 0, 1)
	local bord = max(2, floor(4 * kk))
	local bas = floor(26 * kk)
	for j, p in ipairs(r.photos) do
		local px = x + (j - 1) * (pw + gap)
		surface.SetDrawColor(250, 248, 240, 255 * a)
		surface.DrawRect(px - bord, y - bord, pw + 2 * bord, ph + 2 * bord + bas)
		S.DessinerPhoto(p.i, p.region, px, y, pw, ph, a)
		if r.nuit then surface.SetDrawColor(10, 20, 50, 90 * a) surface.DrawRect(px, y, pw, ph) end
		H.Texte(p.nom, F.petit, px + 2 * kk, y + ph + 1 * kk, C2.encre, LEFT, TOP, a)
		H.Texte(p.lettre, F.nom, px + pw - 2 * kk, y + ph, COUL_LETTRE[p.lettre] or C2.encre, RIGHT, TOP, a)
	end
	S.boiteRecap = S.boiteRecap or {}
	S.boiteRecap[1], S.boiteRecap[2], S.boiteRecap[3], S.boiteRecap[4] = x - bord, y - bord, tot + 2 * bord, ph + 2 * bord + bas
	return true
end

local function fin(m)
	S.visee = false
	E.OutilCache = false
	local photos = {}
	for t, c in ipairs(m.cibles) do
		if m.best[t] then photos[#photos + 1] = { i = t, region = m.region[t] or 1, lettre = m.lettres[t] or "–", nom = c.nom } end
	end
	if #photos > 0 then S.recap = { genre = IM.GENRE.PHOTO, t0 = RealTime(), photos = photos, nuit = m.nuit } end
end



local NUIT = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.02, ["$pp_colour_brightness"] = -0.10,
	["$pp_colour_contrast"] = 0.85, ["$pp_colour_colour"] = 0.55, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local function crochets(oui)
	if oui and S.m and S.m.genre == IM.GENRE.PHOTO then
		hook.Add("PlayerBindPress", "KvnEnt_Immo", function(_, bind, presse)
			if presse and string.find(bind, "+attack", 1, true) and not string.find(bind, "+attack2", 1, true) then declic() end
		end)
		hook.Add("KvnEnt_PleinEcran", "KvnEnt_Immo", function() if S.visee and not S.enCapture then return true end end)
		hook.Add("RenderScreenspaceEffects", "KvnEnt_Immo", function()
			local m = S.m
			if m and m.nuit and S.visee and DrawColorModify then DrawColorModify(NUIT) end
		end)
	else
		E.OutilCache = false
		hook.Remove("PlayerBindPress", "KvnEnt_Immo")
		hook.Remove("KvnEnt_PleinEcran", "KvnEnt_Immo")
		hook.Remove("RenderScreenspaceEffects", "KvnEnt_Immo")
	end
end

S.genres[IM.GENRE.PHOTO] = { debut = debut, etat = etat, photo = photo, think = think, hud = hud, monde = monde, fin = fin,
	recap = recap, crochets = crochets }

