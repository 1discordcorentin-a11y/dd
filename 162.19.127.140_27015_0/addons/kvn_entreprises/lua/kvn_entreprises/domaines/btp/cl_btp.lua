-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/btp/cl_btp.lua













KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local BT = E.BTP
local CM = E.Commandes
if not (BT and CM) then return end
local C = E.Config
local OP = BT.OP
local SONS = C.Modeles.btp.sons
local floor, abs, sin, cos, rad, Clamp = math.floor, math.abs, math.sin, math.cos, math.rad, math.Clamp


local CROCHETS = { "PostDrawTranslucentRenderables", "Think", "CalcView", "HUDPaint", "PostRender", "SetupMove" }
for _, h in ipairs(CROCHETS) do hook.Remove(h, "KvnEnt_Btp") end
if BT.cl then
	for _, m in pairs(BT.cl.csm or {}) do if IsValid(m) then m:Remove() end end
	for _, m in ipairs(BT.cl.souvenir and BT.cl.souvenir.modeles or {}) do if IsValid(m) then m:Remove() end end
end
BT.cl = { csm = {}, csmM = {}, anims = {}, tours = {}, mots = {}, poses = {}, id = nil }
local S = BT.cl



local K = {
	blanc = Color(244, 247, 243), blanc66 = Color(244, 247, 243, 170), jaune = Color(255, 209, 102), vert = Color(155, 225, 93),
	sarcelle = Color(34, 201, 190), corail = Color(240, 106, 90), or_ = Color(245, 195, 74), encre = Color(15, 42, 51, 235),
	encre2 = Color(15, 42, 51, 200), ombre = Color(0, 0, 0, 200), rubR = Color(206, 36, 36), rubB = Color(246, 246, 246),
	fissure = Color(52, 48, 44, 230), trou = Color(58, 54, 50), trou2 = Color(30, 28, 26), enduit = Color(204, 198, 186, 238),
	platre = Color(214, 208, 196), tableau = Color(31, 58, 46, 250), cadre = Color(120, 88, 56), carte = Color(240, 236, 224),
	carteM = Color(255, 236, 160), noirT = Color(28, 32, 36), gris = Color(120, 126, 130), cable = Color(40, 40, 42),
	fantome = Color(34, 201, 190), fantomeV = Color(155, 225, 93), anneauF = Color(244, 247, 243, 40), bloque = Color(240, 106, 90),
	jauneP = Color(250, 204, 30), noirP = Color(20, 20, 20), drap = Color(120, 24, 32), laiton = Color(196, 160, 84),
	peint = Color(255, 255, 255), lumiere = Color(255, 236, 190), boite = Color(229, 174, 12), boite2 = Color(80, 84, 88),
	enduitTrait = Color(186, 180, 168, 80),

	enduitCouches = { Color(204, 198, 186, 70), Color(204, 198, 186, 130), Color(206, 200, 188, 210) },
	trouCouches = { Color(150, 140, 126, 110), Color(84, 78, 70, 200), Color(40, 37, 34, 235) },
	chape = Color(118, 116, 110), chapeBord = Color(86, 84, 80), brut = Color(168, 166, 160),
}
local PEINT = { Color(0, 0, 0), Color(0, 0, 0) }



local MAT_BLANC = CreateMaterial("kvn_ent_btp_blanc", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1,
	["$vertexalpha"] = 1 })
local MAT_CABLE = Material("cable/cable2")
local MAT_LUEUR = Material("sprites/light_glow02_add")

local POL = { mot = "KvnEnt.Btp.Mot", texte = "KvnEnt.Btp.Texte", petit = "KvnEnt.Btp.Petit", gros = "KvnEnt.Btp.Gros",
	carte = "KvnEnt.Btp.Carte", mini = "KvnEnt.Btp.Mini", titre2d = "KvnEnt.Btp.Titre2D", ligne2d = "KvnEnt.Btp.Ligne2D",
	tableau = "KvnEnt.Btp.Tableau" }
local function polices()
	local k = math.min(ScrW() / 1920, ScrH() / 1080)
	if S.polices and S.k == k then return end
	S.polices = true
	surface.CreateFont(POL.mot, { font = "Kaven Titre", size = 96, weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.texte, { font = "Kaven Texte Fort", size = 44, weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.petit, { font = "Kaven Texte Moyen", size = 30, weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.gros, { font = "Kaven Texte Fort", size = 64, weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.carte, { font = "Kaven Texte Fort", size = 26, weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.mini, { font = "Kaven Texte Moyen", size = 20, weight = 400, antialias = true, extended = true })

	surface.CreateFont(POL.tableau, { font = "Kaven Texte Fort", size = 23, weight = 400, antialias = true, extended = true })
	S.k = k
	surface.CreateFont(POL.titre2d, { font = "Kaven Texte Fort", size = math.max(10, floor(20 * 1.251 * k + 0.5)), weight = 400, antialias = true, extended = true })
	surface.CreateFont(POL.ligne2d, { font = "Kaven Texte Moyen", size = math.max(9, floor(16 * 1.251 * k + 0.5)), weight = 400, antialias = true, extended = true })
end



local function son(cle, pos, niveau)
	local s = SONS[cle]
	if istable(s) then s = s[math.random(#s)] end
	if isstring(s) and isvector(pos) then sound.Play(s, pos, niveau or 70, 100, 0.85) end
end

local function csmSocle(oid)
	local o = CM.cl and CM.cl.objets and CM.cl.objets[oid]
	return o and IsValid(o.csm) and o.csm or nil
end


local function modele(cle, chemin, auto)
	local m = S.csm[cle]
	if IsValid(m) and S.csmM[cle] == chemin then return m end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	S.csm[cle], S.csmM[cle] = m, chemin
	if IsValid(m) and not auto then m:SetNoDraw(true) end
	return m
end

local function retirer(cle)
	local m = S.csm[cle]
	if IsValid(m) then m:Remove() end
	S.csm[cle], S.csmM[cle] = nil, nil
end

local function echelleDe(chemin)
	for cle, e in pairs(BT.Echelles) do if BT.M(cle) == chemin then return e end end
	return 1
end


local function angleFace(yaw, a)
	a = a or Angle()
	a:SetUnpacked(0, yaw + 90, 90)
	return a
end

local ANG_B = Angle()

local function versOeil(pos)
	local e = EyePos()
	local yaw = math.deg(math.atan2(e.y - pos.y, e.x - pos.x))
	ANG_B:SetUnpacked(0, yaw + 90, 90)
	return ANG_B
end

local function texteOmbre(t, police, x, y, c, ax, ay)
	draw.SimpleText(t, police, x + 2, y + 2, K.ombre, ax, ay)
	draw.SimpleText(t, police, x, y, c, ax, ay)
end



local function emetteur(pos) return ParticleEmitter(pos, false) end

local EFFETS = {}
EFFETS[1] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	for _ = 1, 10 do
		local p = em:Add("particle/particle_smokegrenade", pos + VectorRand() * 8)
		if p then
			p:SetVelocity(VectorRand() * 40 + Vector(0, 0, 30)) p:SetDieTime(1.4 + math.random()) p:SetStartAlpha(110) p:SetEndAlpha(0)
			p:SetStartSize(8) p:SetEndSize(34) p:SetColor(168, 160, 148) p:SetAirResistance(60) p:SetGravity(Vector(0, 0, -10))
		end
	end
	em:Finish()
end
EFFETS[2] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	for _ = 1, 14 do
		local p = em:Add(math.random(2) == 1 and "effects/fleck_cement1" or "effects/fleck_cement2", pos)
		if p then
			p:SetVelocity(VectorRand() * 90 + Vector(0, 0, 40)) p:SetDieTime(1.2) p:SetStartAlpha(255) p:SetEndAlpha(255)
			p:SetStartSize(1.4) p:SetEndSize(1.4) p:SetGravity(Vector(0, 0, -500)) p:SetCollide(true) p:SetBounce(0.3)
			p:SetRoll(math.random() * 6) p:SetColor(190, 184, 172)
		end
	end
	em:Finish()
	EFFETS[1](pos)
end
EFFETS[3] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	for _ = 1, 12 do
		local p = em:Add("effects/spark", pos)
		if p then
			p:SetVelocity(VectorRand() * 120) p:SetDieTime(0.35) p:SetStartAlpha(255) p:SetEndAlpha(0)
			p:SetStartSize(1.6) p:SetEndSize(0) p:SetStartLength(6) p:SetEndLength(0) p:SetGravity(Vector(0, 0, -300))
		end
	end
	em:Finish()
end
EFFETS[4] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	for _ = 1, 22 do
		local p = em:Add("particle/water/waterdrop_001a", pos)
		if p then
			p:SetVelocity(VectorRand() * 40 + Vector(0, 0, 60)) p:SetDieTime(0.9) p:SetStartAlpha(220) p:SetEndAlpha(0)
			p:SetStartSize(2) p:SetEndSize(1) p:SetGravity(Vector(0, 0, -400)) p:SetCollide(true)
		end
	end
	em:Finish()
end
EFFETS[5] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	local c = PEINT[1]
	for _ = 1, 10 do
		local p = em:Add("particle/particle_glow_04", pos + VectorRand() * 30)
		if p then
			p:SetVelocity(VectorRand() * 20) p:SetDieTime(0.8) p:SetStartAlpha(160) p:SetEndAlpha(0)
			p:SetStartSize(3) p:SetEndSize(6) p:SetColor(c.r, c.g, c.b)
		end
	end
	em:Finish()
end
EFFETS[6] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	local p = em:Add("sprites/light_glow02_add", pos)
	if p then p:SetDieTime(0.6) p:SetStartAlpha(200) p:SetEndAlpha(0) p:SetStartSize(10) p:SetEndSize(40) p:SetColor(155, 225, 93) end
	em:Finish()
end
EFFETS[7] = function(pos) EFFETS[1](pos) end
EFFETS[8] = function(pos)
	local em = emetteur(pos)
	if not em then return end
	local p = em:Add("sprites/light_glow02_add", pos)
	if p then p:SetDieTime(0.5) p:SetStartAlpha(230) p:SetEndAlpha(0) p:SetStartSize(30) p:SetEndSize(60) p:SetColor(240, 106, 90) end
	em:Finish()
end
EFFETS[9] = function(pos)
	S.rubaliseT = CurTime()
	EFFETS[1](pos - Vector(0, 0, 80))
end
EFFETS[10] = function(pos) EFFETS[1](pos) end
EFFETS[11] = function(pos)
	EFFETS[1](pos)
	S.rubanT = CurTime()
	for i = 1, 4 do timer.Simple(0.2 + i * 0.35, function() son("bravo", pos, 72) end) end
end




local SEQ = {
	idle_all_01 = { "idle_all_01", "idle_subtle", "idle" },
	walk_all = { "walk_all", "walk_all_moderate", "idle_all_01" },
	travail_marteau = { "range_melee_shove_2hand", "idle_melee", "idle_all_01" },
	travail_pelle = { "idle_melee2", "idle_all_02", "idle_all_01" },
	taunt_cheer = { "taunt_cheer", "gesture_agree", "idle_all_01" },
	gesture_agree = { "gesture_agree", "gesture_bow", "idle_all_01" },
	gesture_disagree = { "gesture_disagree", "gesture_agree", "idle_all_01" },
	gesture_item_give = { "gesture_item_give", "gesture_wave", "idle_all_01" },
}
local function sequence(csm, nom)
	for _, s in ipairs(SEQ[nom] or { nom, "idle_all_01" }) do
		local i = csm:LookupSequence(s)
		if i and i > 0 then

			local info = csm:GetSequenceInfo(i)
			if not (info and info.flags and bit.band(info.flags, 4) ~= 0) then return i end
		end
	end
	return nil
end

local function animer(now)
	for oid, a in pairs(S.anims) do
		local csm = csmSocle(oid)
		if csm then
			if a.csm ~= csm or not a.seq then
				a.csm = csm
				a.seq = sequence(csm, a.nom)
				a.duree = a.seq and math.max(csm:SequenceDuration(a.seq), 0.5) or 1
				a.t0 = now
			end
			if a.seq then
				if csm:GetSequence() ~= a.seq then csm:ResetSequence(a.seq) end
				local t = (now - a.t0) / a.duree
				if a.boucle then csm:SetCycle(t % 1)
				elseif t >= 1 then
					a.nom, a.boucle, a.seq = "idle_all_01", true, nil
				else csm:SetCycle(t) end
			end
			if a.vers then
				local p = Clamp((now - a.mt0) / a.mduree, 0, 1)
				csm:SetPos(LerpVector(p, a.de, a.vers))
				if p >= 1 then
					a.vers = nil
					csm:SetAngles(Angle(0, a.lacet, 0))
					a.nom, a.boucle, a.seq = a.apres or "idle_all_01", true, nil
				end
			end
		end
	end
	for oid, t in pairs(S.tours) do
		local csm = csmSocle(oid)
		if csm then
			local p = Clamp((now - t.t0) / t.duree, 0, 1)
			local e = p * p * (3 - 2 * p)
			csm:SetAngles(LerpAngle(e, t.de, t.vers))
			csm:SetPos(LerpVector(e, t.pde, t.pvers))
			if p >= 1 then S.tours[oid] = nil end
		end
	end

	if (S.pnjT or 0) < now and CM.cl and CM.cl.objets then
		S.pnjT = now + 0.5
		for oid, o in pairs(CM.cl.objets) do
			if not S.anims[oid] and isstring(o.modele) and string.find(o.modele, "models/player/", 1, true) then
				S.anims[oid] = { nom = "idle_all_01", boucle = true }
			end
		end
	end
end



local function dessinerRubalise(now, P)
	P = P or S.poteaux
	if not P or #P < 2 then return end
	local chute = S.rubaliseT and Clamp((now - S.rubaliseT) / 0.7, 0, 1) or 0
	if chute >= 1 and now - S.rubaliseT > 3 then return end
	render.SetMaterial(MAT_BLANC)
	local h = 26 * (1 - chute)
	for i = 1, #P do
		local a, b = P[i], P[i % #P + 1]
		local la = a:Distance(b)
		local n = math.max(2, floor(la / 14))
		for k = 0, n - 1 do
			local t0, t1 = k / n, (k + 1) / n
			local pa = LerpVector(t0, a, b)
			local pb = LerpVector(t1, a, b)
			local creux = sin(t0 * math.pi) * 3 * (1 - chute)
			pa.z = pa.z + h - creux + 2
			pb.z = pb.z + h - sin(t1 * math.pi) * 3 * (1 - chute) + 2
			render.DrawBeam(pa, pb, 2.2, 0, 1, k % 2 == 0 and K.rubR or K.rubB)
		end
	end
end

local ANG_P = Angle()

local ANG_COUVERCLE = Angle(0, 0, 0)

local COUVERCLE, COUVERCLE_R = { { x = 0, y = 0 } }, { { x = 0, y = 0 } }
for i = 0, 24 do
	local a = (i % 24) / 24 * math.pi * 2
	COUVERCLE[#COUVERCLE + 1] = { x = math.cos(a) * 46, y = math.sin(a) * 46 }
	COUVERCLE_R[#COUVERCLE_R + 1] = { x = math.cos(-a) * 46, y = math.sin(-a) * 46 }
end
local PAN_POS = Vector()
local MAT_EMBLEME = Material("kaven/entreprises/emblemes/btp.png", "smooth mips")

local function embleme()
	local KL = E.Logo
	local moi = E.Moi
	local m = KL and KL.DeEntreprise and moi and KL.DeEntreprise(moi.id)
	if m then return m end
	return MAT_EMBLEME and not MAT_EMBLEME:IsError() and MAT_EMBLEME or nil
end
local function dessinerPanneau(p, lacet, site)
	p, lacet, site = p or S.panneau, lacet or S.panneauLacet, site or S.site
	if not p then return end


	local em = embleme()
	PAN_POS:SetUnpacked(p.x, p.y, p.z + 112)
	for k = 0, 1 do
		angleFace(lacet + 180 * k, ANG_P)
		cam.Start3D2D(PAN_POS, ANG_P, 0.1)
			draw.RoundedBox(24, -250, -150, 500, 300, K.noirP)
			draw.RoundedBox(18, -240, -140, 480, 280, K.jauneP)
			if em then
				draw.RoundedBox(12, -226, -126, 132, 132, K.noirP)
				surface.SetMaterial(em)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(-220, -120, 120, 120)
			end
			draw.SimpleText("TRAVAUX", POL.gros, em and 60 or 0, -60, K.noirP, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(S.entreprise or "", POL.petit, 0, 44, K.noirP, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(site or "", POL.petit, 0, 96, K.noirP, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end







BT.Horloge = BT.Horloge or { pred = nil, avance = nil }
local HORL = BT.Horloge
local function mesurerPrediction()
	if IsFirstTimePredicted() then HORL.pred = CurTime() - SysTime() end
end

function BT.HeureJugee()
	local now = CurTime()
	local tick = engine and engine.TickInterval and engine.TickInterval() or 0.015
	local a = HORL.pred and Clamp(HORL.pred - (now - SysTime()), 0, 0.35) or 2 * tick
	HORL.avance = HORL.avance and (HORL.avance + (a - HORL.avance) * 0.25) or a
	return now + HORL.avance
end

local function dessinerRythme(now)
	local r = S.rythme
	if not r then return end
	local t = BT.HeureJugee()
	local ph, ecart = BT.Rythme(r.genre == 1 and "cercle" or "balayage", r.t0, r.periode, t)
	local juste = ecart <= r.fenetre / 2 and t >= r.t0
	if r.genre == 1 then

		local a = versOeil(r.pos)
		cam.IgnoreZ(true)
		cam.Start3D2D(r.pos, a, 0.1)
			local base = r.largeur * 10
			surface.DrawCircle(0, 0, base, K.blanc66.r, K.blanc66.g, K.blanc66.b, 200)
			surface.DrawCircle(0, 0, base + 1, K.blanc66.r, K.blanc66.g, K.blanc66.b, 120)
			local rr = base * BT.Cercle(ph)
			local c = juste and K.vert or K.jaune
			for e = 0, 3 do surface.DrawCircle(0, 0, rr + e, c.r, c.g, c.b, 255) end
			draw.RoundedBox(6, -6, -6, 12, 12, c)
		cam.End3D2D()
		cam.IgnoreZ(false)
	else

		if r.csm and IsValid(r.csm) then
			render.SetBlend(0.45)
			local c = juste and K.fantomeV or K.fantome
			render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
			r.csm:DrawModel()
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(1)
		end
		local ax = r.axe
		local x = BT.Trait(ph) * r.largeur * 0.5
		local p = r.pos + ax * x + Vector(0, 0, 7)
		render.SetMaterial(MAT_BLANC)
		render.DrawBeam(p - r.cote * 8, p + r.cote * 8, juste and 2.4 or 1.6, 0, 1, juste and K.vert or K.jaune)
		render.DrawBeam(r.pos - ax * 1 + Vector(0, 0, 7.5), r.pos + ax * 1 + Vector(0, 0, 7.5), 3, 0, 1, K.blanc)
	end
end



local NX, NY = 16, 10
local ANG_M = Angle()

local function formesFissure(f)

	local g = f.graine
	local pts = { { 0, 0 } }
	local x, y = 0, 0
	for i = 1, 6 do
		x = x + ((g * (i + 3)) % 23 - 11) * 1.2
		y = y + 9 + (g * i) % 7
		pts[#pts + 1] = { x, y - 28 }
	end

	local blob, blob2 = { { x = 0, y = 0 } }, { { x = 0, y = 0 } }
	for i = 0, 10 do
		local a = (i % 10) / 10 * math.pi * 2
		local r = 9 + ((g * ((i % 10) + 8)) % 5)
		blob[i + 2] = { x = cos(a) * r * 4, y = sin(a) * r * 4 }
		blob2[i + 2] = { x = cos(a) * r * 2.6, y = sin(a) * r * 2.6 }
	end
	f.pts, f.blob, f.blob2 = pts, blob, blob2


	local function couches(pts, echelles)
		local l = {}
		for k, e in ipairs(echelles) do
			local c = { { x = 0, y = 0 } }
			for _, v in ipairs(pts) do c[#c + 1] = { x = v.x * e, y = v.y * e } end
			c[#c + 1] = { x = pts[1].x * e, y = pts[1].y * e }
			l[k] = c
		end
		return l
	end
	local pate, geste = BT.FormePate(g)
	f.pate, f.geste = couches(pate, { 1.0, 0.86, 0.7 }), geste
	f.trou = couches(BT.FormeTrou(g), { 1.0, 0.8, 0.5 })
end


local POLY_TACHE = {}
local function dessinerTache(couches, fx, fy, couleurs)
	for k, c in ipairs(couches) do
		local p = POLY_TACHE[k] or {}
		POLY_TACHE[k] = p
		for i, v in ipairs(c) do
			p[i] = p[i] or {}
			p[i].x, p[i].y = fx + v.x, fy + v.y
		end
		for i = #c + 1, #p do p[i] = nil end
		surface.SetDrawColor(couleurs[k])
		surface.DrawPoly(p)
	end
end

local function dessinerMur(now)
	local m = S.mur
	if not m then return end
	angleFace(m.yaw, ANG_M)
	local sc = 0.25
	local origine = m.O + Vector(0, 0, m.H) + m.n * 0.35
	cam.Start3D2D(origine, ANG_M, sc)
		local W, H = m.W / sc, m.H / sc
		if m.cloison then
			surface.SetDrawColor(K.platre)
			surface.DrawRect(0, 0, W, H)
		end
		draw.NoTexture()
		for _, f in ipairs(m.fissures) do
			local fx, fy = f.u / sc, (m.H - f.v) / sc
			if f.etat == 0 then
				surface.SetDrawColor(K.fissure)
				local p = f.pts
				for i = 1, #p - 1 do
					local x0, y0, x1, y1 = fx + p[i][1] * 4, fy + p[i][2] * 4, fx + p[i + 1][1] * 4, fy + p[i + 1][2] * 4
					local dx, dy = x1 - x0, y1 - y0
					surface.DrawTexturedRectRotated((x0 + x1) / 2, (y0 + y1) / 2, math.sqrt(dx * dx + dy * dy) + 2, 3, -math.deg(math.atan2(dy, dx)))
				end
			elseif f.etat == 2 then



				dessinerTache(f.pate, fx, fy, K.enduitCouches)
				surface.SetDrawColor(K.enduitTrait)
				for k = -1, 1, 2 do surface.DrawTexturedRectRotated(fx + k * 4, fy + k * 3, 52, 1.5, -f.geste) end
			elseif f.etat == 1 then
				dessinerTache(f.trou, fx, fy, K.trouCouches)
			end
		end

		local cw, ch = W / NX, H / NY
		for j = 1, NY do
			for i = 1, NX do
				local k = (j - 1) * NX + i
				local v = m.cases[k]
				if v == 0 then v = m.loc[k] or 0 end
				if v > 0 then
					surface.SetDrawColor(PEINT[v])
					surface.DrawRect((i - 1) * cw - 1, H - j * ch - 1, cw + 2, ch + 2)
				end
			end
		end
	cam.End3D2D()
end


local function predirePeinture(now)
	local m = S.mur
	if not (m and m.rouleau > 0) then return end
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:KeyDown(IN_USE)) then return end
	local o, dir = ply:EyePos(), ply:GetAimVector()
	local den = dir:Dot(m.n)
	if den > -0.15 then return end
	local t = (m.O - o):Dot(m.n) / den
	if t <= 0 or t > 190 then return end
	local hit = o + dir * t
	local rel = hit - m.O
	local hu, hv = rel:Dot(m.u), rel.z

	if hu < m.u0 - 10 or hu > m.u1 + 10 or hv < -10 or hv > m.H + 10 then return end
	local cw, ch = m.W / NX, m.H / NY
	local R = m.rayon
	local change = false
	for j = 1, NY do
		local cv = (j - 0.5) * ch
		if abs(cv - hv) <= R + ch * 0.5 then
			for i = 1, NX do
				local cu = (i - 0.5) * cw
				if cu >= m.u0 and cu <= m.u1 and abs(cu - hu) <= R + cw * 0.5 then
					local k = (j - 1) * NX + i
					if m.loc[k] ~= m.rouleau then m.loc[k] = m.rouleau change = true end
				end
			end
		end
	end
	if change and (S.rouleauT or 0) < now then
		S.rouleauT = now + 0.35
		son("rouleau", hit, 60)
	end
end


local function dessinerPorte()
	local R = S.reno
	if not R then return end
	local dv = Angle(0, R.dedans, 0):Forward()
	local dr = Angle(0, R.dedans + 90, 0):Forward()
	local c = Vector(R.porte.x - dv.x * 7, R.porte.y - dv.y * 7, R.zSol + 52)
	render.SetMaterial(MAT_BLANC)
	for k = -1, 1, 2 do
		local a, b = c - dr * 22 * k - Vector(0, 0, 46), c + dr * 22 * k + Vector(0, 0, 46)
		for i = 0, 5 do
			render.DrawBeam(LerpVector(i / 6, a, b), LerpVector((i + 1) / 6, a, b), 2.2, 0, 1, i % 2 == 0 and K.rubR or K.rubB)
		end
	end
end

local ANG_N = Angle()
local ANG_E = Angle()



local function dessinerReno()
	local R = S.reno
	if not R then return end
	if R.chapeC and not R.sdb then
		local c = R.chapeC
		render.SetMaterial(MAT_BLANC)
		render.DrawQuad(c[1], c[2], c[3], c[4], K.chape)
		render.DrawQuad(c[4], c[3], c[2], c[1], K.chape)
		for i = 1, 4 do render.DrawBeam(c[i], c[i % 4 + 1], 1.2, 0, 1, K.chapeBord) end
	end
	local nu = csmSocle(R.nuancier)
	if nu and not nu:GetNoDraw() then
		local a = nu:GetAngles()
		local fwd = a:Forward()
		angleFace(a.y, ANG_N)
		cam.Start3D2D(nu:GetPos() + fwd * 2.2 + Vector(0, 0, 20), ANG_N, 0.1)
			draw.RoundedBox(12, -200, -70, 400, 60 * #R.teintes + 30, K.encre)
			for i, t in ipairs(R.teintes) do
				draw.RoundedBox(8, -184, -60 + (i - 1) * 60, 44, 44, t.c)
				draw.SimpleText(t.nom, POL.carte, -128, -38 + (i - 1) * 60, K.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			draw.SimpleText(R.sol, POL.carte, 184, -38, K.blanc66, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end


	angleFace((R.yaw or 0) + 180, ANG_E)
	for _, p in ipairs(R.pots) do
		local csm = csmSocle(p.oid)
		if csm then
			local pos = csm:GetPos() + Vector(0, 0, 7)
			cam.Start3D2D(pos, ANG_COUVERCLE, 0.1)
				draw.NoTexture()
				surface.SetDrawColor(p.c)
				surface.DrawPoly(COUVERCLE)
				surface.DrawPoly(COUVERCLE_R)
			cam.End3D2D()
			cam.Start3D2D(pos + Vector(0, 0, 12), ANG_E, 0.045)
				local w = 280
				draw.RoundedBox(14, -w / 2, -26, w, 52, K.encre2)
				draw.RoundedBox(8, -w / 2 + 12, -14, 28, 28, p.c)
				draw.SimpleText(p.nom, POL.carte, -w / 2 + 52, 0, K.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end



local ANG_T = Angle()
local function arc(cx, cy, r, ep, part, c)
	surface.SetDrawColor(c)
	draw.NoTexture()
	local n = 28
	local fin = floor(n * Clamp(part, 0, 1) + 0.5)
	for i = 0, fin - 1 do
		local a = (i + 0.5) / n * math.pi * 2 - math.pi / 2
		surface.DrawTexturedRectRotated(cx + cos(a) * r, cy + sin(a) * r, ep, r * math.pi * 2 / n + 1, -math.deg(a))
	end
end

local ICONES = { maconnerie = Color(196, 120, 72), electricite = Color(250, 204, 30), peinture = Color(86, 150, 220), engins = Color(150, 110, 70), levage = Color(160, 170, 180) }

local ANG_TD = Angle()
local function dessinerTableau(now)
	local T = S.trois
	if not T then return end

	if E.DecorHorsInstance and E.DecorHorsInstance("btp") then return end
	local rt = BT.Repere(T.pos, T.lacet)

	T.dos = T.dos or BT.Local(rt, Vector(-2.2, 46, 23))
	angleFace(T.lacet + 180, ANG_TD)
	cam.Start3D2D(T.dos, ANG_TD, 0.1)
		draw.RoundedBox(8, 0, 0, 920, 460, K.cadre)
		draw.SimpleText("Tableau des chantiers", POL.texte, 460, 190, K.carte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Passe de l'autre côté", POL.petit, 460, 260, K.jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
	angleFace(T.lacet, ANG_T)
	local origine = BT.Local(rt, Vector(2.2, -46, 23))
	cam.Start3D2D(origine, ANG_T, 0.1)
		draw.RoundedBox(8, 0, 0, 920, 460, K.tableau)
		draw.SimpleText("Chantiers · " .. (T.entreprise or ""), POL.carte, 20, 22, K.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		for k, ch in ipairs(T.sites) do
			local cx = 460 + (-35 + (k - 1) * 21) * 10
			draw.RoundedBox(10, cx - 90, 50, 180, 390, K.encre2)
			draw.SimpleText("Chantier " .. k, POL.carte, cx, 72, K.jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if ch.nomTableau2 then
				draw.SimpleText(ch.nomTableau, POL.mini, cx, 97, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(ch.nomTableau2, POL.mini, cx, 116, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(ch.nomTableau, POL.tableau, cx, 104, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local sp = BT.Specialites[ch.besoin]
			draw.RoundedBox(20, cx - 20, 130, 40, 40, ICONES[ch.besoin] or K.gris)
			draw.SimpleText(sp and sp.icone or "?", POL.carte, cx, 150, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(sp and sp.nom or "", POL.tableau, cx, 194, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if ch.ouvrier ~= "" then
				draw.RoundedBox(8, cx - 80, 226, 160, 64, ch.juste and K.vert or K.carte)
				draw.SimpleText(ch.ouvrier, POL.carte, cx, 246, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(ch.juste and "Bon métier" or "Équipe", POL.mini, cx, 274, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText("À pourvoir", POL.carte, cx, 258, K.corail, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local pct = ch.pctAff or ch.pct
			draw.RoundedBox(6, cx - 80, 330, 160, 16, K.anneauF)
			draw.RoundedBox(6, cx - 80, 330, 160 * Clamp(pct / 100, 0, 1), 16, ch.etat == 2 and K.bloque or K.sarcelle)
			draw.SimpleText(ch.etat == 3 and "Livré" or (ch.etat == 2 and "Bloqué" or floor(pct) .. " %"), POL.carte, cx, 376,
				ch.etat == 2 and K.corail or K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		for i, o in ipairs(T.ouvriers) do
			local col, lig = (i - 1) % 2, floor((i - 1) / 2)
			local cx, cy = 460 + (26 + col * 13) * 10, 230 - (14 - lig * 10) * 10
			local main = T.main == i
			local w, h = 120, 90
			if o.site > 0 then
				draw.RoundedBox(8, cx - w / 2, cy - h / 2, w, h, K.anneauF)
				draw.SimpleText(o.nom, POL.carte, cx, cy - 12, K.blanc66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("Chantier " .. o.site, POL.mini, cx, cy + 18, K.blanc66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				if main then draw.RoundedBox(10, cx - w / 2 - 6, cy - h / 2 - 6, w + 12, h + 12, K.jaune) end
				draw.RoundedBox(8, cx - w / 2, cy - h / 2, w, h, main and K.carteM or K.carte)
				draw.SimpleText(o.nom, POL.carte, cx, cy - 20, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				local sp = BT.Specialites[o.spec]

				local role = o.spec == "tout" and "Chef d'équipe" or (sp and sp.nom or "Intérim")
				if ICONES[o.spec] then draw.RoundedBox(4, cx - 54, cy + 1, 8, 10, ICONES[o.spec]) end
				draw.SimpleText(role, POL.mini, cx + 4, cy + 6, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if o.interim then
					draw.SimpleText("intérim", POL.mini, cx, cy + 30, K.gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				else
					for g = 1, o.grade do draw.RoundedBox(4, cx - 22 + (g - 1) * 16, cy + 26, 12, 12, K.or_) end
				end
			end
		end
	cam.End3D2D()
end

local function dessinerAnneaux(now)
	local T = S.trois
	if not T then return end
	local eye = EyePos()
	cam.IgnoreZ(true)
	for k, ch in ipairs(T.sites) do
		local pct = ch.pct
		if ch.etat == 1 then pct = math.min(100, ch.pct + ch.vitesse * (CurTime() - ch.t)) end
		ch.pctAff = pct
		local pos = ch.pos + Vector(0, 0, 170)
		local d = eye:Distance(pos)
		local sc = Clamp(d / 1400, 0.06, 1.6)
		cam.Start3D2D(pos, versOeil(pos), sc)
			arc(0, 0, 60, 10, 1, K.anneauF)
			arc(0, 0, 60, 10, pct / 100, ch.etat == 2 and K.bloque or (ch.etat == 3 and K.vert or K.sarcelle))
			texteOmbre(ch.etat == 3 and "OK" or floor(pct) .. "%", POL.carte, 0, 0, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			texteOmbre(k .. " · " .. ch.nomCourt, POL.carte, 0, 92, ch.etat == 2 and K.corail or K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
	cam.IgnoreZ(false)
end



local G = BT.Grue


local function lacetGrue(now)
	local g = S.grue
	if not g then return 0 end
	local dt = Clamp(now - (g.lt or now), 0, 0.1)
	g.lt = now
	local cible = g.lacetServeur
	if g.dans then
		local ply = LocalPlayer()
		if IsValid(ply) then cible = BT.Lacet(ply:GetAimVector()) end
	end
	local e = BT.Ecart(cible, g.lacet)
	local pas = g.pivote * dt
	local tour = Clamp(e, -pas, pas)
	g.lacet = (g.lacet + tour) % 360



	g.cumT, g.cumTour = (g.cumT or 0) + dt, (g.cumTour or 0) + abs(tour)
	if g.cumT >= 0.1 then
		g.amp = BT.Inertie(g.amp, g.accroche > 0 and g.cumTour / g.cumT or 0, g.cumT, BT.SeuilBalance(g.pivote))
		g.cumT, g.cumTour = 0, 0
	end
	return g.lacet
end


local function partieGrue(g, cle, pos, lacet)
	local s = g.s
	local t = g.tr[cle]
	t.pos = pos
	t[1]:SetUnpacked(0, lacet, 0)
	local chemin = BT.M("grue_" .. cle)
	if not E.ModeleValide(chemin) then retirer("grue_" .. cle) return end
	local m = modele("grue_" .. cle, chemin, true)
	if not IsValid(m) then return end
	m:SetPos(pos) m:SetAngles(t[1]) m:SetModelScale(s, 0)
	if g.rouge and cle ~= "crochet" then m:SetColor(K.corail) end
end

local function placerGrue(now)
	local g = S.grue
	if not g then return end
	local lacet = lacetGrue(now)
	local s = g.s
	local axe = g.A + Vector(0, 0, G.couronne.z * s)
	local dirL = Angle(0, lacet, 0):Forward()
	g.tete = axe + dirL * (G.tete.x * s) + Vector(0, 0, G.tete.z * s)

	local p = g.accroche > 0 and g.pieces[g.accroche] or nil
	local haut = g.O.z + 150
	if p then

		local top = 0
		for k, x in ipairs(g.pieces) do
			if g.poses[k] then top = math.max(top, x.final.z - g.O.z + x.h)
			elseif k ~= g.accroche then top = math.max(top, x.sol.z - g.O.z + x.h) end
		end
		haut = g.O.z + math.max(top + p.h + 40, p.h + 120)
	end


	if g.dans then
		local lp = LocalPlayer()
		g.h = IsValid(lp) and BT.HauteurCharge(lp:EyeAngles().p) or 0

		local sous = g.O.z + 70
		if not p then
			for k, x in ipairs(g.pieces) do
				if not g.poses[k] and abs(BT.Ecart(lacet, x.beta)) <= 10 then sous = math.max(sous, x.sol.z + x.h + 4) end
			end
		end
		local bas = p and (p.final.z + G.crochet_charge * s + p.h + 6) or sous
		haut = haut + (bas - haut) * g.h
	else
		g.h = 0
	end
	haut = math.min(haut, g.tete.z - 60)
	g.crochetZ = g.crochetZ or haut
	g.crochetZ = g.crochetZ + Clamp(haut - g.crochetZ, -260 * FrameTime(), 260 * FrameTime())
	g.crochet = Vector(g.tete.x, g.tete.y, g.crochetZ)

	g.tr = g.tr or { porteur = { Angle(), Vector(-245 * s, -130 * s, 0), Vector(250 * s, 130 * s, 126 * s) },
		tourelle = { Angle(), Vector(-160 * s, -80 * s, 0), Vector(120 * s, 80 * s, 160 * s) },
		crochet = { Angle(), Vector(-8 * s, -12 * s, 0), Vector(8 * s, 12 * s, 48 * s) } }
	partieGrue(g, "porteur", g.porteur, g.beta0)
	partieGrue(g, "tourelle", axe, lacet)
	partieGrue(g, "crochet", g.crochet - Vector(0, 0, G.crochet_attache * s), lacet)

	for k, x in ipairs(g.pieces) do
		x.ang = x.ang or Angle()
		if g.poses[k] then
			x.pos = x.final
			x.ang:SetUnpacked(0, g.psi, 0)
		elseif g.accroche == k then
			local balance = BT.Vent(g.vent, CurTime(), g.ventT0) + (g.amp or 0) * sin(CurTime() * 2.6)
			local bas = g.crochet - Vector(0, 0, G.crochet_charge * s + x.h + 6)
			x.pos = bas + Angle(0, lacet + 90, 0):Forward() * sin(rad(balance)) * 60
			x.ang:SetUnpacked(0, x.lacetSol + BT.Ecart(lacet, x.beta) + 90 * g.rot, balance)
		else
			x.pos = x.sol
			x.ang:SetUnpacked(0, x.lacetSol, 0)
		end

		local an = x.anim
		if an then
			local p = Clamp((CurTime() - an.t0) / an.duree, 0, 1)
			local e = p * p * (3 - 2 * p)
			if p >= 1 then x.anim = nil
			else
				x.pos = LerpVector(e, an.de, x.pos)
				x.ang = LerpAngle(e, an.deA, x.ang)
			end
		end
		if E.ModeleValide(x.mdl) then
			local m = modele("piece" .. k, x.mdl, true)
			if IsValid(m) then
				m:SetPos(x.pos) m:SetAngles(x.ang)

				local c = g.peint and K.peint or K.brut
				if m.kvnTeinte ~= c then m:SetColor(c) m.kvnTeinte = c end
			end
		else
			retirer("piece" .. k)
			x.boite = true
		end
	end
end


local function boitesGrue(g)
	render.SetColorMaterial()
	for cle, t in pairs(g.tr or {}) do
		if t.pos and not IsValid(S.csm["grue_" .. cle]) then render.DrawBox(t.pos, t[1], t[2], t[3], K.boite) end
	end
	if g.tete and not IsValid(S.csm.grue_tourelle) then
		render.SetMaterial(MAT_BLANC)
		render.DrawBeam(g.A + Vector(0, 0, 120 * g.s), g.tete, 14 * g.s, 0, 1, K.boite)
	end
	render.SetColorMaterial()
	for _, x in ipairs(g.pieces) do
		if x.boite and x.pos then render.DrawBox(x.pos, x.ang, Vector(-x.p / 2, -x.l / 2, 0), Vector(x.p / 2, x.l / 2, x.h), K.boite2) end
	end
end

local ANG_F = Angle()




CreateMaterial("kvn_ent_btp_vide", "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$no_draw"] = 1 })
local VIDE = "!kvn_ent_btp_vide"
local RUBAN = { y = 56.7, z = 36.6 }
local PUPITRE = { recul = 13, x = 0.24, z = 52.36, nx = 0.437, nz = 0.9, inclinaison = 25.9, echelle = 0.054 }
local R_POS, R_A, R_B, P_POS, P_ZONE = Vector(), Vector(), Vector(), Vector(), Vector()
local ANG_R = Angle()


local function indexRuban(m)
	if m.kvnRuban ~= nil then return m.kvnRuban end
	m.kvnRuban = false
	for i, nom in ipairs(m:GetMaterials() or {}) do
		if string.match(string.lower(nom), "([^/\\]+)$") == "ruban" then m.kvnRuban = i - 1 break end
	end
	return m.kvnRuban
end



local function dessinerRuban(g)
	local coupe = g.inaugure and S.rubanT and CurTime() - S.rubanT > 2
	local chute = g.inaugure and Clamp((CurTime() - (S.rubanT or CurTime())) / 0.6, 0, 1) or 0
	local chemin = BT.MPresent("ruban_modele")
	if chemin then
		local m = modele("ruban", chemin, true)
		if not IsValid(m) then return end
		R_POS:SetUnpacked((g.ruban1.x + g.ruban2.x) / 2, (g.ruban1.y + g.ruban2.y) / 2, math.min(g.ruban1.z, g.ruban2.z))
		ANG_R:SetUnpacked(0, g.psi, 0)
		m:SetPos(R_POS)
		m:SetAngles(ANG_R)
		local i = indexRuban(m)
		local cache = g.inaugure == true
		if i and m.kvnCache ~= cache then
			m:SetSubMaterial(i, cache and VIDE or "")
			m.kvnCache = cache
		end
		if not g.inaugure or coupe then return end

		local gx, gy = -sin(rad(g.psi)) * RUBAN.y, cos(rad(g.psi)) * RUBAN.y
		local z = R_POS.z + RUBAN.z * (1 - chute) + 1
		R_A:SetUnpacked(R_POS.x - gx, R_POS.y - gy, z)
		R_B:SetUnpacked(R_POS.x + gx, R_POS.y + gy, z)
	else
		retirer("ruban")
		if coupe then return end
		R_A:SetUnpacked(g.ruban1.x, g.ruban1.y, g.ruban1.z + 30 * (1 - chute) + 1)
		R_B:SetUnpacked(g.ruban2.x, g.ruban2.y, g.ruban2.z + 30 * (1 - chute) + 1)
	end
	render.SetMaterial(MAT_BLANC)
	render.DrawBeam(R_A, R_B, 3, 0, 1, K.rubR)
end


local function dessinerPlaque(g)
	local chemin = BT.MPresent("plaque")
	local echelle = 0.08
	if chemin then
		local m = modele("plaque", chemin, true)
		if not IsValid(m) then return end
		local c, s_ = cos(rad(g.psi)), sin(rad(g.psi))

		P_POS:SetUnpacked(g.plaque.x + c * PUPITRE.recul, g.plaque.y + s_ * PUPITRE.recul, g.plaque.z - 30)
		ANG_R:SetUnpacked(0, g.psi, 0)
		m:SetPos(P_POS)
		m:SetAngles(ANG_R)
		local dx = PUPITRE.x + PUPITRE.nx * 0.15
		P_ZONE:SetUnpacked(P_POS.x + c * dx, P_POS.y + s_ * dx, P_POS.z + PUPITRE.z + PUPITRE.nz * 0.15)
		ANG_F:SetUnpacked(0, g.psi + 90, PUPITRE.inclinaison)
		echelle = PUPITRE.echelle
	else
		retirer("plaque")
		P_ZONE:SetUnpacked(g.plaque.x, g.plaque.y, g.plaque.z + 4)
		angleFace(g.psi, ANG_F)
	end
	cam.Start3D2D(P_ZONE, ANG_F, echelle)
		if g.inaugure then
			draw.RoundedBox(10, -230, -60, 460, 120, K.laiton)
			draw.SimpleText("Réalisé par", POL.petit, 0, -26, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(g.entreprise or "", POL.texte, 0, 18, K.noirT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(10, -240, -66, 480, 132, K.drap)
			draw.SimpleText("Inauguration", POL.petit, 0, 0, K.blanc66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

local function dessinerGrue(now)
	local g = S.grue
	if not (g and g.tete) then return end
	boitesGrue(g)
	render.SetMaterial(MAT_CABLE)
	render.DrawBeam(g.tete, g.crochet + Vector(0, 0, 2), 1.4, 0, (g.tete.z - g.crochet.z) / 40, K.cable)

	if g.accroche > 0 then
		local x = g.pieces[g.accroche]
		local f = modele("fantome", x.mdl)
		if IsValid(f) then
			f:SetPos(x.final) ANG_F:SetUnpacked(0, g.psi, 0) f:SetAngles(ANG_F)
			local CG = C.BTP.grand
			local ouv = BT.Ouvrages[g.cle]
			local sens = (ouv and ouv.sym == 4) or (g.rot % 4) == (x.tours % 4)
			local calme = (g.amp or 0) <= CG.calme_deg and BT.Calme(g.vent, CurTime(), g.ventT0, CG.calme_deg)
			local dessus = abs(BT.Ecart(g.lacet, g.beta0)) <= CG.poser_deg
			local bas = (g.h or 0) >= CG.hauteur.poser
			local bon = dessus and sens and calme and bas
			local c = bon and K.fantomeV or K.fantome
			render.SetBlend(0.35)
			render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
			f:DrawModel()
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(1)


			local pos = x.final + Vector(0, 0, x.h + 40)

			local quoi = not sens and "Clic droit : tourner" or (not calme and "Elle balance : attends" or (not dessus and "Amène-la au-dessus"
				or (not bas and "Baisse les yeux : descends-la" or "Clic gauche : poser")))
			cam.Start3D2D(pos, versOeil(pos), math.max(0.3, EyePos():Distance(pos) / 900))
				texteOmbre(quoi, POL.texte, 0, 0, bon and K.vert or (sens and calme and K.blanc or K.jaune), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			cam.End3D2D()
		end
	end




	if not g.dans and g.etape3 and g.reste then
		local pos = g.cabine + Vector(0, 0, 80)
		cam.Start3D2D(pos, versOeil(pos), 0.08)
			draw.RoundedBox(16, -170, -30, 340, 60, K.encre2)
			draw.SimpleText("E · Monter dans la grue", POL.carte, 0, 0, K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end

	if g.ruban1 and g.ruban2 then dessinerRuban(g) end
	if g.plaque and g.plaquePosee then dessinerPlaque(g) else retirer("plaque") end

	if g.eclairage then
		for _, oid in ipairs(g.projecteurs) do
			local csm = csmSocle(oid)
			if csm then
				render.SetMaterial(MAT_LUEUR)
				render.DrawSprite(csm:GetPos() + Vector(0, 0, 78), 64, 64, K.lumiere)
			end
		end
	end
end



local function dessinerMots(now)
	for i = #S.mots, 1, -1 do
		local m = S.mots[i]
		local t = (now - m.t0) / 2.6
		if t >= 1 then
			table.remove(S.mots, i)
		else
			local pos = m.pos + Vector(0, 0, 30 * t)
			local d = EyePos():Distance(pos)
			cam.IgnoreZ(true)
			cam.Start3D2D(pos, versOeil(pos), Clamp(d / 1600, 0.12, 1.2))
				surface.SetAlphaMultiplier(t < 0.8 and 1 or (1 - (t - 0.8) / 0.2))
				texteOmbre(m.texte, m.gros and POL.mot or POL.texte, 0, 0, m.gros and K.or_ or K.vert, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetAlphaMultiplier(1)
			cam.End3D2D()
			cam.IgnoreZ(false)
		end
	end
end



local RT_A, RT_B, MAT_A, MAT_B
local function cibles()
	if RT_A then return end
	local f = bit.bor(4, 8, 256)
	RT_A = GetRenderTargetEx("kvn_btp_avant", 512, 256, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, f, 0, IMAGE_FORMAT_BGRA8888)
	RT_B = GetRenderTargetEx("kvn_btp_apres", 512, 256, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, f, 0, IMAGE_FORMAT_BGRA8888)
	MAT_A = CreateMaterial("kvn_btp_avant_m", "UnlitGeneric", { ["$basetexture"] = RT_A:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	MAT_B = CreateMaterial("kvn_btp_apres_m", "UnlitGeneric", { ["$basetexture"] = RT_B:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
end

local function photo()
	local ph = S.photo
	S.photo = nil
	hook.Remove("PostRender", "KvnEnt_Btp")
	if not ph then return end
	cibles()
	render.PushRenderTarget(ph.apres and RT_B or RT_A)
	render.Clear(30, 34, 38, 255, true, true)
	render.RenderView({ origin = ph.pos, angles = ph.ang, x = 0, y = 0, w = 512, h = 256, fov = 96, drawviewmodel = false,
		drawhud = false, dopostprocess = false, bloomtone = false })
	render.PopRenderTarget()
	if ph.apres then S.carte = { t0 = RealTime(), etoiles = ph.etoiles } end
end


local ETOILE = {}
for i = 1, 12 do ETOILE[i] = { x = 0, y = 0 } end
local function etoilePoly(cx, cy, r)
	ETOILE[1].x, ETOILE[1].y = cx, cy
	for i = 0, 10 do
		local a = (i % 10) / 10 * math.pi * 2 - math.pi / 2
		local rr = (i % 2 == 0) and r or r * 0.45
		ETOILE[i + 2].x, ETOILE[i + 2].y = cx + cos(a) * rr, cy + sin(a) * rr
	end
	return ETOILE
end



local DUREE_CARTE = 3.8
function BT.DessinerAvantApres(now)
	local c = S.carte
	if not c then return end
	local t = now - c.t0
	if t > DUREE_CARTE or (CM.cl and CM.cl.r) then S.carte = nil return end
	if CM.PleinEcran and CM.PleinEcran() then return end
	polices()
	local k = S.k or 1
	local W, H = ScrW(), ScrH()


	local w, h = floor(636 * k), floor(228 * k)
	local x, y = floor(W / 2 - w / 2), floor(H - 160 * k - h)
	local a = Clamp(t / 0.2, 0, 1) * Clamp((DUREE_CARTE - t) / 0.3, 0, 1)
	local HUD = CM.HUD
	if HUD and HUD.Panneau then HUD.Panneau(x, y, w, h, a) else draw.RoundedBox(floor(16 * k), x, y, w, h, K.encre) end
	surface.SetAlphaMultiplier(a)
	local pw, ph = floor((w - 36 * k) / 2), floor((w - 36 * k) / 4)
	local py = y + floor(34 * k)
	draw.SimpleText("Avant", POL.ligne2d, x + floor(12 * k) + pw / 2, y + floor(18 * k), K.blanc66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Après", POL.ligne2d, x + floor(24 * k) + pw * 1.5, y + floor(18 * k), K.jaune, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if MAT_A then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(MAT_A) surface.DrawTexturedRect(x + floor(12 * k), py, pw, ph)
		surface.SetMaterial(MAT_B) surface.DrawTexturedRect(x + floor(24 * k) + pw, py, pw, ph)
	end

	local n = c.etoiles or 0
	draw.NoTexture()
	for i = 1, 5 do
		local ti = t - 0.6 - (i - 1) * 0.35
		local cx = x + w / 2 + (i - 3) * floor(44 * k)
		local cy = y + h - floor(26 * k)
		if i <= n and ti >= 0 then
			if not c["son" .. i] then c["son" .. i] = true surface.PlaySound(SONS.etoile) end
			local chute = Clamp(1 - ti / 0.25, 0, 1)
			surface.SetDrawColor(K.or_)
			surface.DrawPoly(etoilePoly(cx, cy - chute * 30 * k, 16 * k))
		else
			surface.SetDrawColor(K.anneauF)
			surface.DrawPoly(etoilePoly(cx, cy, 16 * k))
		end
	end
	surface.SetAlphaMultiplier(1)
end



local dessinerMonde, penser, vue, dessinerHUD

local function actif() return S.id ~= nil or #S.mots > 0 or S.carte ~= nil or S.souvenir ~= nil end




local DUREE_SOUVENIR = 6
local SOUV_C = Color(255, 255, 255, 255)
local function releverSouvenir(now)
	if not S.souvenirArme or (S.souvenirT or 0) > now then return end
	S.souvenirT = now + 0.25
	local l = {}
	for _, o in pairs(CM.cl and CM.cl.objets or {}) do
		local m = o.csm
		if IsValid(m) and not m:GetNoDraw() and isstring(o.modele) then l[#l + 1] = { o.modele, m:GetPos(), m:GetAngles() } end
	end
	if #l > 0 then S.releve = l end
end
local function poserSouvenir()
	local l = {}
	local poteau = BT.M("panneau")
	for _, x in ipairs(S.releve or {}) do
		if x[1] ~= poteau then
			local m = ClientsideModel(x[1], RENDERGROUP_OPAQUE)
			if IsValid(m) then
				m:SetPos(x[2]) m:SetAngles(x[3])

				if string.find(x[1], "models/player/", 1, true) then
					local sq = sequence(m, "idle_all_01")
					if sq then m:ResetSequence(sq) m:SetCycle(0) end
				end
				l[#l + 1] = m
			end
		end
	end

	for cle, m in pairs(S.csm) do
		if IsValid(m) and (string.sub(cle, 1, 4) == "pose" or string.sub(cle, 1, 5) == "piece") and not m:GetNoDraw() then
			l[#l + 1] = m
			S.csm[cle], S.csmM[cle] = nil, nil
		end
	end
	S.souvenir = #l > 0 and { modeles = l, t0 = CurTime() } or nil
	S.souvenirArme, S.releve, S.souvenirT = nil, nil, nil
end
local function finirSouvenir(now)
	local sv = S.souvenir
	if not sv then return end
	local t = now - sv.t0
	if t < DUREE_SOUVENIR then
		if t > DUREE_SOUVENIR - 1 then
			SOUV_C.a = floor(255 * Clamp(DUREE_SOUVENIR - t, 0, 1))
			for _, m in ipairs(sv.modeles) do if IsValid(m) then m:SetRenderMode(RENDERMODE_TRANSCOLOR) m:SetColor(SOUV_C) end end
		end
		return
	end
	for _, m in ipairs(sv.modeles) do if IsValid(m) then m:Remove() end end
	S.souvenir = nil
end

function BT.RafraichirCl()
	if actif() then
		polices()
		hook.Add("PostDrawTranslucentRenderables", "KvnEnt_Btp", dessinerMonde)
		hook.Add("Think", "KvnEnt_Btp", penser)
	else
		hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Btp")
		hook.Remove("Think", "KvnEnt_Btp")
	end
	if S.carte or (S.grue and S.grue.dans) then hook.Add("HUDPaint", "KvnEnt_Btp", dessinerHUD) else hook.Remove("HUDPaint", "KvnEnt_Btp") end
	if S.grue and S.grue.dans then hook.Add("CalcView", "KvnEnt_Btp", vue) else hook.Remove("CalcView", "KvnEnt_Btp") end

	if S.rythme then hook.Add("SetupMove", "KvnEnt_Btp", mesurerPrediction) else hook.Remove("SetupMove", "KvnEnt_Btp") end
	if S.photo then hook.Add("PostRender", "KvnEnt_Btp", photo) end
end



local function vivant() local lp = LocalPlayer() return IsValid(lp) and lp:Alive() end

dessinerMonde = function(profondeur, ciel)
	if ciel or not vivant() then return end
	local now = CurTime()
	if S.genre == BT.GENRE.PETIT then
		dessinerRubalise(now)
		dessinerPanneau()
	elseif S.genre == BT.GENRE.RENO then
		dessinerMur(now)
		dessinerReno()
		dessinerPorte()
	elseif S.genre == BT.GENRE.TROIS then
		dessinerTableau(now)
		dessinerAnneaux(now)
		for _, b in ipairs(S.trois and S.trois.balises or {}) do
			dessinerRubalise(now, b.cones)
			if b.panneau then dessinerPanneau(b.panneau, b.lacet, b.nom) end
		end
	elseif S.genre == BT.GENRE.GRAND then
		dessinerGrue(now)
		dessinerPanneau()
	end
	dessinerRythme(now)
	dessinerMots(now)
end



local function eclairerPiece(now)
	local m = S.mur
	if not (m and m.lumiere) then return end
	local dl = DynamicLight(7351)
	if not dl then return end
	dl.pos = m.lumiere
	dl.r, dl.g, dl.b = 255, 238, 206
	dl.brightness = 1.4
	dl.decay = 600
	dl.size = 560
	dl.dietime = now + 0.5
end

penser = function()
	local now = CurTime()
	releverSouvenir(now)
	finirSouvenir(now)
	animer(now)
	if S.genre == BT.GENRE.RENO then
		predirePeinture(now)
		eclairerPiece(now)
	end
	if S.genre == BT.GENRE.GRAND then placerGrue(now) end
	if not actif() then timer.Simple(0, BT.RafraichirCl) end
end


local AIDE_A = "Clic gauche : accrocher · Clic droit : tourner la pièce · E : sortir"
local AIDE_B = "Lève les yeux : monter · baisse-les : descendre · tourne doucement"
function BT.DessinerAideGrue()
	local g = S.grue
	if not (g and g.dans) or (CM.PleinEcran and CM.PleinEcran()) then return end
	polices()
	local k = S.k or 1
	local W, H = ScrW(), ScrH()
	local w, h = floor(720 * k), floor(58 * k)
	local x, y = floor(W / 2 - w / 2), floor(H - 160 * k - h)
	local HUD = CM.HUD
	if HUD and HUD.Panneau then HUD.Panneau(x, y, w, h, 1) else draw.RoundedBox(floor(12 * k), x, y, w, h, K.encre) end
	draw.SimpleText(AIDE_A, POL.ligne2d, W / 2, y + floor(18 * k), K.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(AIDE_B, POL.ligne2d, W / 2, y + floor(40 * k), K.blanc66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

dessinerHUD = function()
	if vivant() then
		BT.DessinerAvantApres(RealTime())
		BT.DessinerAideGrue()
	end
	if not S.carte and not (S.grue and S.grue.dans) then timer.Simple(0, BT.RafraichirCl) end
end




vue = function(ply, origine, angles, fov)
	local g = S.grue
	if not (g and g.dans) or not ply:Alive() then return end
	local s = g.s
	local a = Angle(Clamp(angles.p, 8, 70), angles.y, 0)
	local axe = g.A + Vector(0, 0, G.couronne.z * s)
	local av = Angle(0, angles.y, 0)
	local o = axe + Vector(0, 0, 700 * s) - av:Forward() * (430 * s) + av:Right() * (300 * s)
	return { origin = o, angles = a, fov = fov, drawviewer = false }
end



local LIRE = {}

local function lireCouleur() return Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)) end

local DEBUT = {}
DEBUT[BT.GENRE.PETIT] = function()
	S.site = E.Couper(net.ReadString(), 30)
	S.entreprise = E.Couper(net.ReadString(), 26)
	S.poteaux = {}
	for i = 1, net.ReadUInt(3) do S.poteaux[i] = net.ReadVector() end
	if net.ReadBool() then S.panneau = net.ReadVector() S.panneauLacet = net.ReadFloat() end
end
DEBUT[BT.GENRE.RENO] = function()
	local R = { porte = net.ReadVector(), dedans = net.ReadFloat(), zSol = net.ReadFloat(), cliente = net.ReadString(), teintes = {}, pots = {} }
	for i = 1, net.ReadUInt(2) do R.teintes[i] = { nom = net.ReadString(), c = lireCouleur() } end
	R.sol = net.ReadString()
	for i = 1, net.ReadUInt(3) do R.pots[i] = { oid = net.ReadUInt(CM.BITS.OBJ), nom = net.ReadString(), c = lireCouleur() } end
	R.client = net.ReadUInt(CM.BITS.OBJ)
	R.nuancier = net.ReadUInt(CM.BITS.OBJ)
	R.sdb = net.ReadBool()

	local cp, l, pr = net.ReadVector(), net.ReadFloat(), net.ReadFloat()
	R.yaw = net.ReadFloat()
	local u = Angle(0, R.yaw - 90, 0):Forward()
	local n = Angle(0, R.yaw, 0):Forward()
	local z = Vector(0, 0, 0.35)
	R.chapeC = { cp + u * l + n * pr + z, cp - u * l + n * pr + z, cp - u * l - n * pr + z, cp + u * l - n * pr + z }
	S.reno = R
	PEINT[1] = R.teintes[1] and R.teintes[1].c or PEINT[1]
	PEINT[2] = R.teintes[2] and R.teintes[2].c or PEINT[1]
end
DEBUT[BT.GENRE.TROIS] = function()
	S.trois = { pos = net.ReadVector(), lacet = net.ReadFloat(), entreprise = net.ReadString(), sites = {}, ouvriers = {}, balises = {} }
	S.entreprise = E.Couper(S.trois.entreprise, 26)

	local cone, poteau = BT.M("cone"), BT.M("panneau")
	for k = 1, net.ReadUInt(2) do
		if net.ReadBool() then
			local b = { cones = {} }
			for i = 1, 4 do
				local v = net.ReadVector()
				b.cones[i] = v
				local m = modele("tcone" .. k .. "_" .. i, cone, true)
				if IsValid(m) then m:SetPos(v + Vector(0, 0, 15.2)) m:SetAngles(Angle(0, i * 37, 0)) end
			end
			if net.ReadBool() then
				b.panneau, b.lacet = net.ReadVector(), net.ReadFloat()
				local m = modele("tpoteau" .. k, poteau, true)
				if IsValid(m) then m:SetPos(b.panneau) m:SetAngles(Angle(0, b.lacet, 0)) end
			end
			b.nom = net.ReadString()
			S.trois.balises[#S.trois.balises + 1] = b
		end
	end
end
DEBUT[BT.GENRE.GRAND] = function()
	local g = { O = net.ReadVector(), psi = net.ReadFloat(), A = net.ReadVector(), s = net.ReadFloat(), porteur = net.ReadVector(),
		beta0 = net.ReadFloat(), cabine = net.ReadVector(), pivote = net.ReadFloat(), rouge = net.ReadBool(), vent = net.ReadUInt(8),
		cle = net.ReadString(), entreprise = net.ReadString(), pieces = {}, poses = {}, accroche = 0, rot = 0, dans = false }
	for k = 1, net.ReadUInt(3) do
		g.pieces[k] = { mdl = net.ReadString(), nom = net.ReadString(), final = net.ReadVector(), l = net.ReadFloat(), p = net.ReadFloat(),
			h = net.ReadFloat(), sol = net.ReadVector(), lacetSol = net.ReadFloat(), beta = net.ReadFloat(), tours = net.ReadUInt(2) }
	end
	g.public = {}
	for i = 1, 4 do g.public[i] = net.ReadUInt(CM.BITS.OBJ) end
	g.ruban1, g.ruban2 = net.ReadVector(), net.ReadVector()
	g.plaque = net.ReadVector()
	g.projecteurs = { net.ReadUInt(CM.BITS.OBJ), net.ReadUInt(CM.BITS.OBJ) }
	if net.ReadBool() then
		S.panneau, S.panneauLacet = net.ReadVector(), net.ReadFloat()
		S.site, S.entreprise = net.ReadString(), E.Couper(g.entreprise or "", 26)
	end

	g.palissade = net.ReadUInt(6)
	local heras = BT.M("heras")
	for i = 1, g.palissade do
		local v, l = net.ReadVector(), net.ReadFloat()
		local m = modele("heras" .. i, heras, true)
		if IsValid(m) then m:SetPos(Vector(v.x, v.y, v.z + (heras == "models/props_wasteland/barricade002a.mdl" and 32.3 or 0))) m:SetAngles(Angle(0, l, 0)) end
	end
	g.lacet, g.lacetServeur, g.lt = g.beta0 + 40, g.beta0 + 40, CurTime()
	S.grue = g
end

local function vider()
	if S.souvenirArme then poserSouvenir() end
	for cle in pairs(S.csm) do retirer(cle) end
	S.id, S.genre, S.poteaux, S.panneau, S.rythme, S.mur, S.reno, S.trois, S.grue = nil, nil, nil, nil, nil, nil, nil, nil, nil
	S.rubaliseT, S.rubanT, S.poses = nil, nil, {}
	S.anims, S.tours = {}, {}
end

LIRE[OP.DEBUT] = function(id)
	vider()
	S.id = id
	S.genre = net.ReadUInt(3)
	local f = DEBUT[S.genre]
	if f then f() end
end

LIRE[OP.FIN] = function(id)
	if S.id ~= id then return end
	vider()
end

LIRE[OP.ANIM] = function(id)
	local oid, nom, boucle = net.ReadUInt(CM.BITS.OBJ), net.ReadString(), net.ReadBool()
	local a = { nom = nom, boucle = boucle }
	if net.ReadBool() then
		a.vers, a.mduree, a.lacet = net.ReadVector(), net.ReadFloat(), net.ReadFloat()
		local csm = csmSocle(oid)
		a.de = csm and csm:GetPos() or a.vers
		a.mt0 = CurTime()
		a.apres = "idle_all_01"
		a.nom, a.boucle = "walk_all", true
		if csm then csm:SetAngles(Angle(0, BT.Lacet(a.vers - a.de), 0)) end
	end
	if S.id ~= id then return end
	S.anims[oid] = a
end

LIRE[OP.EFFET] = function(id)
	local genre, pos, cleSon, texte = net.ReadUInt(4), net.ReadVector(), net.ReadString(), net.ReadString()
	if S.id ~= id then return end
	local f = EFFETS[genre]
	if f then f(pos) end
	if cleSon ~= "" then son(cleSon, pos) end
	if texte ~= "" then S.mots[#S.mots + 1] = { pos = pos, texte = texte, t0 = CurTime(), gros = genre == 9 } end
end

LIRE[OP.RYTHME] = function(id)
	local genre = net.ReadUInt(2)
	local r
	if genre > 0 then
		r = { genre = genre, pos = net.ReadVector(), ang = net.ReadAngle(), largeur = net.ReadFloat(), t0 = net.ReadFloat(),
			periode = net.ReadFloat(), fenetre = net.ReadFloat(), apercu = net.ReadString(), skin = net.ReadUInt(5) }
	end
	if S.id ~= id then return end
	S.rythme = r
	if r then
		r.axe = Angle(0, r.ang.y, 0):Forward()
		r.cote = Angle(0, r.ang.y + 90, 0):Forward()
		if r.apercu ~= "" then
			r.csm = modele("apercu", r.apercu)
			if IsValid(r.csm) then
				r.csm:SetPos(r.pos) r.csm:SetAngles(r.ang) r.csm:SetSkin(r.skin) r.csm:SetModelScale(echelleDe(r.apercu), 0)
			end
		end
	else
		retirer("apercu")
	end
end

LIRE[OP.POSE] = function(id)
	local l = {}
	for i = 1, net.ReadUInt(5) do l[i] = { modele = net.ReadString(), pos = net.ReadVector(), ang = net.ReadAngle(), skin = net.ReadUInt(5) } end
	if S.id ~= id then return end
	for i, p in ipairs(l) do
		local m = modele("pose" .. i, p.modele, true)
		if IsValid(m) then m:SetPos(p.pos) m:SetAngles(p.ang) m:SetSkin(p.skin) m:SetModelScale(echelleDe(p.modele), 0) end
	end
	for i = #l + 1, 24 do retirer("pose" .. i) end
end

LIRE[OP.PEINTURE] = function(id)
	local m = { O = net.ReadVector(), u = net.ReadVector(), n = net.ReadVector(), W = net.ReadFloat(), H = net.ReadFloat(), cloison = net.ReadBool(),
		fissures = {}, cases = {} }
	for i = 1, net.ReadUInt(3) do m.fissures[i] = { u = net.ReadFloat(), v = net.ReadFloat(), etat = net.ReadUInt(2), graine = net.ReadUInt(8) } end
	local c1, c2 = lireCouleur(), lireCouleur()
	for j = 1, NY do
		local row = net.ReadUInt(32)
		for i = 1, NX do
			m.cases[(j - 1) * NX + i] = row % 4
			row = floor(row / 4)
		end
	end
	m.rouleau, m.rayon, m.u0, m.u1 = net.ReadUInt(2), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
	if S.id ~= id then return end
	PEINT[1], PEINT[2] = c1, c2
	m.yaw = BT.Lacet(m.n)
	m.lumiere = m.O + m.u * (m.W / 2) + m.n * 130 + Vector(0, 0, math.min(m.H - 20, 120))


	m.loc = {}
	for _, f in ipairs(m.fissures) do formesFissure(f) end
	S.mur = m
end

LIRE[OP.GRUE] = function(id)
	local dans, lacet, acc, rot, poses, vt0, ecl, inau = net.ReadBool(), net.ReadFloat(), net.ReadUInt(3), net.ReadUInt(2), net.ReadUInt(6),
		net.ReadFloat(), net.ReadBool(), net.ReadBool()
	local plaque, replie, peint = net.ReadBool(), net.ReadBool(), net.ReadBool()
	local g = S.grue
	if S.id ~= id or not g then return end

	for k, x in ipairs(g.pieces) do
		local pose = floor(poses / 2 ^ (k - 1)) % 2 == 1

		local reposee = g.accroche == k and acc ~= k and not pose
		if (pose and not g.poses[k]) or (acc == k and g.accroche ~= k) or reposee then
			if x.pos then x.anim = { t0 = CurTime(), duree = (pose or reposee) and 0.7 or 0.8, de = Vector(x.pos.x, x.pos.y, x.pos.z), deA = Angle(x.ang.p, x.ang.y, x.ang.r) } end
		end
	end
	local entre = dans and not g.dans
	g.dans, g.lacetServeur, g.accroche, g.rot, g.ventT0, g.eclairage, g.inaugure = dans, lacet, acc, rot, vt0, ecl, inau
	g.plaquePosee = plaque
	g.peint = peint
	if replie then
		S.panneau = nil
		for i = 1, g.palissade or 0 do retirer("heras" .. i) end
	end
	if entre then g.lacet = lacet end
	g.etape3 = true
	g.reste = false
	for k = 1, #g.pieces do
		g.poses[k] = floor(poses / 2 ^ (k - 1)) % 2 == 1
		if not g.poses[k] then g.reste = true end
	end
end

LIRE[OP.CHANTIERS] = function(id)
	local sites, ouv = {}, {}
	for k = 1, net.ReadUInt(2) do
		sites[k] = { pos = net.ReadVector(), nom = net.ReadString(), besoin = net.ReadString(), pct = net.ReadFloat(), vitesse = net.ReadFloat(),
			t = net.ReadFloat(), etat = net.ReadUInt(2), ouvrier = net.ReadString(), juste = net.ReadBool() }
		local court = E.Couper(sites[k].nom, 24)
		sites[k].nomCourt = court ~= sites[k].nom and (court .. "…") or court
		sites[k].nomTableau, sites[k].nomTableau2 = BT.DeuxLignes(sites[k].nom, 15)
	end
	for i = 1, net.ReadUInt(4) do
		ouv[i] = { oid = net.ReadUInt(CM.BITS.OBJ), nom = net.ReadString(), spec = net.ReadString(), grade = net.ReadUInt(2), interim = net.ReadBool(),
			site = net.ReadUInt(2) }
	end
	local cols = {}
	for k = 1, C.BTP.trois.chantiers do cols[k] = net.ReadUInt(CM.BITS.OBJ) end
	local main = net.ReadUInt(4)
	local T = S.trois
	if S.id ~= id or not T then return end
	T.sites, T.ouvriers, T.cols, T.main = sites, ouv, cols, main > 0 and main or nil
end

LIRE[OP.TOURNER] = function(id)
	local oid, ade, avers, pde, pvers, duree = net.ReadUInt(CM.BITS.OBJ), net.ReadAngle(), net.ReadAngle(), net.ReadVector(), net.ReadVector(), net.ReadFloat()
	if S.id ~= id then return end
	S.tours[oid] = { de = ade, vers = avers, pde = pde, pvers = pvers, t0 = CurTime(), duree = math.max(0.05, duree) }
end

LIRE[OP.VUE] = function(id)
	local mode = net.ReadUInt(3)
	local ph = { pos = net.ReadVector(), ang = net.ReadAngle() }
	if mode == 2 then ph.apres, ph.etoiles = true, net.ReadUInt(3) end
	if S.id ~= id then return end
	S.photo = ph
end

LIRE[OP.SOUVENIR] = function(id)
	if S.id ~= id then return end
	S.souvenirArme, S.souvenirT = true, nil
end

LIRE[OP.CASSE] = function()
	net.ReadVector()
	net.ReadFloat()
end

net.Receive(BT.NET, function()
	local op = net.ReadUInt(4)
	local id = net.ReadUInt(16)
	local f = LIRE[op]
	if f then f(id) end
	BT.RafraichirCl()
end)

