-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/cl_main.lua





























local K = KvnCarte
local C = K.Config
local OP = K.OP
local ARME = C.Arme
local VM_MODELE = "models/weapons/c_bugbait.mdl"





local G = {

	prise = { pos = Vector(3.538, -4.468, -2.164), ang = Angle(-14.78, 88.88, -134.36), rot = 0 },
	priseMontrer = nil,

	doigts = { { -26, -8, -8 }, { -31, -12, -10 }, { -36, -45, -35 }, { -40, -48, -38 } },
	pouce = { Angle(15, 10, 0), Angle(0, 0, 0), Angle(0, 0, 0) },
	ouverture = { -16, 18 },
	doigtsMontrer = nil, pouceMontrer = nil,
	poses = {
		poche = { o = Vector(6.0, -9.2, 10.5), t = 55, l = -24, r = 30 },
		repos = { o = Vector(2.78, -2.72, 11.82), t = 26, l = -16, r = 0.7 },
		lecture = { o = Vector(-0.04, -0.08, 7.86), t = 5, l = -7, r = -2.9 },
		montrer = { o = Vector(2.22, -0.64, 13.12), t = 4, l = -26, r = -0.7 },
	},
	fov = { repos = 54, lecture = 47 },
	durees = { sortie = 0.35, lever = 0.30, baisser = 0.42, montrer = 0.38, tenir = 1.1, retour = 0.42, retourner = 0.45 },
	bob = 1, souffle = 1, retard = 1, balancier = 1,
	assombrir = 41,

	contacts = {
		{ os = "ValveBiped.Bip01_R_Finger02", bout = 0.35, r = 0.45, etire = 2.15, force = 0.35, dx = -0.08, dy = -0.08 },
		{ os = "ValveBiped.Bip01_R_Finger12", bout = 0.45, r = 0.30, etire = 1.6, force = 0.25 },
		{ os = "ValveBiped.Bip01_R_Finger22", bout = 0.45, r = 0.28, etire = 1.6, force = 0.20 },
	},

	priseMonde = { pos = Vector(3.690, -3.510, -0.764), ang = Angle(17.13, 86.71, -126.39), rot = 0 },
}
K.Reglages = G
G.version = 0

function K.Regler(t)
	for k, v in pairs(t) do G[k] = v end
	G.version = G.version + 1
end


local A = {
	sortie = { de = 0, vers = 1, debut = 0, duree = 0 },
	lecture = { de = 0, vers = 0, debut = 0, duree = 0 },
	face = { de = 0, vers = 0, debut = 0, duree = 0 },
	montrerDebut = nil,
	retardY = 0, retardP = 0, angPrec = nil,
}
K.Etat = A

local mienne = { t = nil, tex = nil, cle = nil }

local mienneGN = { t = nil, tex = nil, cle = nil, gn = true }
K.Mienne, K.MienneGN = mienne, mienneGN
local function mienneDe(classe) return classe == C.ArmeGN and mienneGN or mienne end
local tenue = mienne


local function easeOut(x) return 1 - (1 - x) ^ 3 end
local function easeInOut(x) return x < 0.5 and 4 * x * x * x or 1 - (-2 * x + 2) ^ 3 / 2 end

local function valeur(tw)
	if tw.duree <= 0 then return tw.vers end
	local k = math.Clamp((RealTime() - tw.debut) / tw.duree, 0, 1)
	return Lerp((tw.courbe or easeInOut)(k), tw.de, tw.vers)
end

local function lancer(tw, vers, duree, courbe)
	tw.de = valeur(tw)
	tw.vers = vers
	tw.debut = RealTime()
	tw.duree = duree
	tw.courbe = courbe or easeInOut
end

local function valeurMontrer()
	local d0 = A.montrerDebut
	if not d0 then return 0 end
	local t = RealTime() - d0
	local D = G.durees
	if t < D.montrer then return easeOut(t / D.montrer) end
	t = t - D.montrer
	if t < D.tenir then return 1 end
	t = t - D.tenir
	if t < D.retour then return 1 - easeInOut(t / D.retour) end
	A.montrerDebut = nil
	A.aideDebut = RealTime()
	return 0
end



local function repereYeux(pos, ang)
	local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
	local m = Matrix()
	m:SetUnpacked(Rt.x, U.x, -F.x, pos.x, Rt.y, U.y, -F.y, pos.y, Rt.z, U.z, -F.z, pos.z, 0, 0, 0, 1)
	return m
end


local function matricePose(p)
	local m = Matrix()
	m:SetTranslation(Vector(p.o.x, p.o.y, -p.o.z))
	m:Rotate(Angle(p.l, 0, 0))
	m:Rotate(Angle(0, 0, -p.t))
	m:Rotate(Angle(0, p.r, 0))
	return m
end

local function melanger(a, b, k)
	if k <= 0 then return a end
	if k >= 1 then return b end
	return { o = LerpVector(k, a.o, b.o), t = Lerp(k, a.t, b.t), l = Lerp(k, a.l, b.l), r = Lerp(k, a.r, b.r) }
end

local function matricePrise(p)
	local m = Matrix()
	m:SetTranslation(p.pos)
	m:SetAngles(p.ang)
	if p.rot and p.rot ~= 0 then m:Rotate(Angle(0, p.rot, 0)) end
	return m
end


local function poseCourante()
	local P = G.poses
	local eS = valeur(A.sortie)
	local eL = valeur(A.lecture)
	local eM = valeurMontrer()
	local p = melanger(P.repos, P.lecture, eL)
	p = melanger(p, P.montrer, eM)

	local ct = RealTime()
	local ply = LocalPlayer()
	local q = { o = Vector(p.o.x, p.o.y, p.o.z), t = p.t, l = p.l, r = p.r }
	local calme = (1 - eM)
	local v = math.min(ply:GetVelocity():Length2D() / 220, 1) * (1 - 0.65 * eL) * calme * G.bob
	if not ply:OnGround() then v = 0 end
	local ph = ct * 5.6
	q.o.x = q.o.x + math.cos(ph) * 0.32 * v
	q.o.y = q.o.y - math.abs(math.sin(ph)) * 0.42 * v
	q.r = q.r + math.cos(ph) * 1.4 * v
	q.o.y = q.o.y + math.sin(ct * 1.15) * 0.05 * G.souffle
	q.t = q.t + math.sin(ct * 0.8) * 0.5 * G.souffle

	q.l = q.l + math.sin(ct * 0.85) * 3.2 * eL * G.balancier * calme
	q.t = q.t + math.sin(ct * 0.63 + 1.3) * 2.2 * eL * G.balancier * calme
	q.l = q.l + math.Clamp(A.retardY * 0.55, -7, 7) * G.retard
	q.t = q.t + math.Clamp(A.retardP * 0.45, -6, 6) * G.retard
	q.o.x = q.o.x - math.Clamp(A.retardY * 0.035, -0.5, 0.5) * G.retard
	q.o.y = q.o.y + math.Clamp(A.retardP * 0.03, -0.4, 0.4) * G.retard

	if eS < 1 then q = melanger(G.poses.poche, q, eS) end
	return q, eL, eM
end


local function suivreRegard()
	local img = FrameNumber()
	if A.image == img then return end
	A.image = img
	local ang = EyeAngles()
	local dt = FrameTime()
	if A.angPrec then
		local dy = math.AngleDifference(ang.y, A.angPrec.y)
		local dp = math.AngleDifference(ang.p, A.angPrec.p)
		local amort = math.exp(-dt * 9)
		A.retardY = A.retardY * amort + dy
		A.retardP = A.retardP * amort + dp
	end
	A.angPrec = ang
end


local osManip, cleDoigts
local nomsDoigts = {}
for d = 1, 4 do
	nomsDoigts[d] = { "ValveBiped.Bip01_R_Finger" .. d, "ValveBiped.Bip01_R_Finger" .. d .. "1", "ValveBiped.Bip01_R_Finger" .. d .. "2" }
end
local nomsPouce = { "ValveBiped.Bip01_R_Finger0", "ValveBiped.Bip01_R_Finger01", "ValveBiped.Bip01_R_Finger02" }

local function angleDoigt(v)
	if type(v) == "number" then return Angle(0, v, 0) end
	return v
end

local poserDoigts
function poserDoigts(vm, kM, ouvre)
	ouvre = ouvre or 0
	if vm:GetModel() ~= VM_MODELE then return end
	if not osManip then
		osManip = {}
		cleDoigts = nil
		for i = 0, vm:GetBoneCount() - 1 do
			if not string.find(vm:GetBoneName(i), "^ValveBiped%.Bip01") then
				vm:ManipulateBoneScale(i, Vector(0, 0, 0))
				osManip[i] = true
			end
		end
	end
	local cle = G.version * 1000000 + math.floor(kM * 60 + 0.5) * 1000 + math.floor(ouvre * 60 + 0.5)

	local b1 = vm:LookupBone(nomsDoigts[2][2])
	if b1 and cleDoigts and vm:GetManipulateBoneAngles(b1) == angle_zero then
		osManip = nil
		return poserDoigts(vm, kM, ouvre)
	end
	if cleDoigts == cle then return end
	cleDoigts = cle
	local dM, pM = G.doigtsMontrer or G.doigts, G.pouceMontrer or G.pouce
	for d = 1, 4 do
		for j = 1, 3 do
			local b = vm:LookupBone(nomsDoigts[d][j])
			if b then
				local a = LerpAngle(kM, angleDoigt(G.doigts[d][j]), angleDoigt(dM[d][j]))

				if j == 1 and d <= 2 then a = a + Angle(0, G.ouverture[2] * ouvre, 0) end
				vm:ManipulateBoneAngles(b, a)
				osManip[b] = true
			end
		end
	end
	for j = 1, 3 do
		local b = vm:LookupBone(nomsPouce[j])
		if b then
			local a = LerpAngle(kM, angleDoigt(G.pouce[j]), angleDoigt(pM[j]))
			if j == 1 then a = a + Angle(G.ouverture[1] * ouvre, 0, 0) end
			vm:ManipulateBoneAngles(b, a)
			osManip[b] = true
		end
	end
end

local function relacher()
	A.Bh, A.BhInv = nil, nil
	local vm = LocalPlayer():GetViewModel()
	if IsValid(vm) and osManip then
		for b in pairs(osManip) do
			vm:ManipulateBoneAngles(b, Angle(0, 0, 0))
			vm:ManipulateBoneScale(b, Vector(1, 1, 1))
		end
	end
	osManip, cleDoigts = nil, nil
end
K.Relacher = relacher


local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function dessinerMains()
	local ply = LocalPlayer()
	local h = ply:GetHands()
	if not IsValid(h) or not IsValid(h:GetParent()) then return end
	local o = ply:EyePos()
	render.SuppressEngineLighting(true)
	for i = 0, 5 do
		local l = render.ComputeLighting(o, DIRS[i + 1])
		render.SetModelLighting(i, math.max(l.x, 0.05), math.max(l.y, 0.05), math.max(l.z, 0.05))
	end
	h:DrawModel()
	render.SuppressEngineLighting(false)
end



local SONS = {
	sortie = { "npc/combine_soldier/zipline_clothing1.wav", 45, 135, 0.25 },
	lire = { "physics/cardboard/cardboard_box_impact_soft1.wav", 40, 150, 0.12 },
	retourner = { "physics/cardboard/cardboard_box_impact_soft2.wav", 40, 160, 0.14 },
	montrer = { "npc/combine_soldier/zipline_clothing2.wav", 45, 140, 0.2 },
}
for nom, son in pairs(SONS) do
	if not file.Exists("sound/" .. son[1], "GAME") then SONS[nom] = nil end
end
local function jouer(nom)
	local son = SONS[nom]
	if son then LocalPlayer():EmitSound(son[1], son[2], son[3], son[4], CHAN_STATIC) end
end


local suivi = false
local function rangee()
	suivi = false
	relacher()



	local w = LocalPlayer():GetActiveWeapon()
	if IsValid(w) and w:GetClass() == "kvn_telephone" and KvnTel and KvnTel.Tenir and KvnTel.Tenir.Relacher then
		KvnTel.Tenir.Relacher()
	end
	A.montrerDebut = nil
	A.lecture.de, A.lecture.vers, A.lecture.duree = 0, 0, 0
	A.face.de, A.face.vers, A.face.duree = 0, 0, 0
	A.angPrec = nil
	A.retardY, A.retardP = 0, 0
end

local function suivre()
	if suivi then return end
	suivi = true
	hook.Add("Think", "KvnCarte_Suivi", function()
		local p = LocalPlayer()
		local w = IsValid(p) and p:GetActiveWeapon()

		if IsValid(w) and w:GetClass() == A.classe and p:Alive() then return end
		hook.Remove("Think", "KvnCarte_Suivi")
		rangee()
	end)
end

local function demanderCarte()
	if tenue.gn then

		if (tenue.demandeT or 0) > RealTime() then return end
		tenue.demandeT = RealTime() + 2
		K.Envoyer(OP.DEMANDE, { gn = true, force = tenue.t == nil })
		return
	end
	if mienne.t or (mienne.demandeT or 0) > RealTime() then return end
	mienne.demandeT = RealTime() + 6
	K.Envoyer(OP.DEMANDE, {})
end



function K.Sortie(arme)
	if suivi then return end
	A.classe = IsValid(arme) and arme:GetClass() or ARME
	tenue = mienneDe(A.classe)
	suivre()
	relacher()
	A.sortie = { de = 0, vers = 1, debut = RealTime(), duree = G.durees.sortie, courbe = easeOut }
	A.aideDebut = RealTime()
	demanderCarte()
	jouer("sortie")
end


function K.Lire()
	if A.montrerDebut then return end
	if A.lecture.vers < 0.5 then
		lancer(A.lecture, 1, G.durees.lever, easeOut)
	else
		lancer(A.lecture, 0, G.durees.baisser, easeInOut)
		if A.face.vers > 0.5 then lancer(A.face, 0, G.durees.baisser, easeInOut) end
	end
	A.aideDebut = RealTime()
	jouer("lire")
end


function K.Retourner()
	if A.montrerDebut or A.lecture.vers < 0.5 then return end
	lancer(A.face, A.face.vers > 0.5 and 0 or 1, G.durees.retourner, easeInOut)
	A.aideDebut = RealTime()
	jouer("retourner")
end


function K.MontrerAnim()
	if A.montrerDebut then return end
	A.montrerDebut = RealTime()

	if A.face.vers > 0.5 then lancer(A.face, 0, G.durees.montrer, easeInOut) end
	jouer("montrer")
end




local function mesurerMain(vm)
	if not IsValid(vm) or vm:GetModel() ~= VM_MODELE then return false end
	local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	if not b then return false end
	vm:SetupBones()
	local h = vm:GetBoneMatrix(b)

	vm:InvalidateBoneCache()
	if not h then return false end
	local v = Matrix()
	v:SetTranslation(vm:GetPos())
	v:SetAngles(vm:GetAngles())
	local Bh = v:GetInverseTR() * h
	local inv = Bh:GetInverse()
	if not inv then return false end
	A.Bh, A.BhInv = Bh, inv
	return true
end


function K.PositionVue(arme, pos, ang)
	if not suivi then K.Sortie(arme) end
	suivreRegard()
	local p, eL, eM = poseCourante()
	arme.ViewModelFOV = Lerp(eL, G.fov.repos, G.fov.lecture)
	local cible = repereYeux(pos, ang) * matricePose(p)

	local f = valeur(A.face)
	f = f + (1 - f) * eM
	A.eL, A.eM, A.f = eL, eM, f
	if not A.BhInv and not mesurerMain(LocalPlayer():GetViewModel()) then


		return pos, ang
	end
	local P = matricePrise(G.prise)
	if G.priseMontrer and eM > 0 then
		P = matricePrise({ pos = LerpVector(eM, G.prise.pos, G.priseMontrer.pos), ang = LerpAngle(eM, G.prise.ang, G.priseMontrer.ang) })
	end
	A.P = P
	local vm = cible * P:GetInverse() * A.BhInv
	return vm:GetTranslation(), vm:GetAngles()
end


local function voile()
	local a = (A.eL or 0) * G.assombrir
	if a < 1 then return end
	cam.Start2D()
		surface.SetDrawColor(6, 24, 30, a)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
end

function K.AvantVue(arme, vm)

	if vm:GetModel() ~= VM_MODELE then return true end
	poserDoigts(vm, A.eM or 0, math.sin(math.pi * math.Clamp(A.f or 0, 0, 1)))
	voile()
end


local function contacts(vm)
	local t = {}
	for _, c in ipairs(G.contacts) do
		local b = vm:LookupBone(c.os)
		local m = b and vm:GetBoneMatrix(b)
		if m then
			local dir = m:GetForward()
			t[#t + 1] = { pos = m:GetTranslation() + dir * c.bout, dir = dir, r = c.r, etire = c.etire, force = c.force, dx = c.dx, dy = c.dy, portee = 0.3 }
		end
	end
	return t
end

function K.ApresVue(arme, vm)
	local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and vm:GetBoneMatrix(b)
	if not h then return end
	local v = Matrix()
	v:SetTranslation(vm:GetPos())
	v:SetAngles(vm:GetAngles())
	local Bh = v:GetInverseTR() * h
	local inv = Bh:GetInverse()
	if inv then A.Bh, A.BhInv = Bh, inv end
	local m = h * (A.P or matricePrise(G.prise))


	local f = A.f or 0
	if f > 0.001 then
		local r = Matrix()
		local arc = math.sin(math.pi * f)
		r:Translate(Vector(-arc * 0.25, 0, arc * 0.35))
		r:Rotate(Angle(180 * f, 0, 0))
		m = m * r
	end
	A.matrice = m
	local tex = tenue.tex
	K.Modele.Dessiner(m, {
		recto = tex and { tex = tex.recto, u1 = tex.u1, v1 = tex.v1 } or nil,
		verso = tex and { tex = tex.verso, u1 = tex.u1, v1 = tex.v1 } or nil,
		posLumiere = LocalPlayer():EyePos(),
		contacts = contacts(vm),
		main = h:GetTranslation(),
		holo = K.Modele.FilmDe(tenue.t and tenue.t.carte),
	})
	dessinerMains()
end







local kA = math.min(ScrW() / 1920, ScrH() / 1080)
local function px(v) return math.Round(v * kA) end
surface.CreateFont("KvnCarte.Touche", { font = "Kaven Titre", size = math.max(11, math.Round(13 * kA * 1.145)), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCarte.Libelle", { font = "Kaven Texte Fort", size = math.max(13, math.Round(18 * kA * 1.251)), weight = 400, antialias = true, extended = true })

local AIDES = {
	repos = { { "CLIC DROIT", "Lire" }, { "CLIC GAUCHE", "Montrer" } },
	lecture = { { "R", "Retourner" }, { "CLIC DROIT", "Baisser" }, { "CLIC GAUCHE", "Montrer" } },
	verso = { { "R", "Recto" }, { "CLIC DROIT", "Baisser" } },
}

local largeurs = {}
local function largeur(police, t)
	local cle = police .. t
	local w = largeurs[cle]
	if not w then
		surface.SetFont(police)
		w = surface.GetTextSize(t)
		largeurs[cle] = w
	end
	return w
end

local function touche(t, x, y, a)
	local w, h, c = largeur("KvnCarte.Touche", t) + px(24), px(30), math.max(1, px(3))
	draw.RoundedBox(px(8), x, y + px(3), w, h, Color(6, 24, 30, a))
	draw.RoundedBox(px(8), x, y, w, h, Color(6, 24, 30, a))
	draw.RoundedBox(math.max(px(8) - c, 0), x + c, y + c, w - c * 2, h - c * 2, Color(244, 247, 243, a))
	draw.SimpleText(t, "KvnCarte.Touche", x + w / 2, y + h / 2, Color(15, 42, 51, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w
end

function K.AideHUD(arme)
	local debut = A.aideDebut
	if not debut or A.montrerDebut then return end
	local e = RealTime() - debut
	local a = math.Clamp(e / 0.15, 0, 1) * math.Clamp(1 - (e - 4) / 0.3, 0, 1)
	if a <= 0 then return end
	local liste = AIDES.repos
	if (A.lecture.vers or 0) > 0.5 then liste = (A.face.vers or 0) > 0.5 and AIDES.verso or AIDES.lecture end
	local gap = px(12)
	local total = 0
	for i, g in ipairs(liste) do
		total = total + largeur("KvnCarte.Touche", g[1]) + px(24) + gap + largeur("KvnCarte.Libelle", g[2])
		if i < #liste then total = total + gap * 2 + px(4) end
	end
	local wP, hP = total + px(18) * 2, px(46)
	local x, y = math.Round(ScrW() / 2 - wP / 2), ScrH() - px(102)
	draw.RoundedBox(px(24), x, y, wP, hP, Color(6, 24, 30, 140 * a))
	local A255 = 255 * a
	local cx = x + px(18)
	for i, g in ipairs(liste) do
		cx = cx + touche(g[1], cx, y + px(8), A255) + gap
		draw.SimpleText(g[2], "KvnCarte.Libelle", cx, y + hP / 2, Color(244, 247, 243, A255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + largeur("KvnCarte.Libelle", g[2])
		if i < #liste then
			draw.RoundedBox(px(2), cx + gap, y + hP / 2 - px(2), px(4), px(4), Color(244, 247, 243, 77 * a))
			cx = cx + gap * 2 + px(4)
		end
	end
end





local function minuteur(m) return m.gn and "kvn_carte_fabrique_gn" or "kvn_carte_fabrique" end




local finArrivee = -math.huge
local function arriveeEnCours()
	if KvnAccueil and KvnAccueil.EnArrivee then return KvnAccueil.EnArrivee() end
	local A = KvnAccueil and KvnAccueil.Ecran
	local P = KvnPerso and KvnPerso.Ecran
	if (A and A.Actif and A.Actif()) or (P and P.Actif and P.Actif()) then
		finArrivee = RealTime()
		return true
	end
	return RealTime() - finArrivee < 4
end

local function fabriquer(m, essai)
	local t = m.t
	if not t or not t.carte then return end
	if arriveeEnCours() then

		local file = KvnAccueil and KvnAccueil.ApresArrivee
		if file then
			if not m.enFile then
				m.enFile = true
				file("carte en main", function() m.enFile = nil fabriquer(m, essai) end)
			end
		else
			timer.Create(minuteur(m), 2, 1, function() fabriquer(m, essai) end)
		end
		return
	end
	local cle = K.Empreinte(t.carte, t.photo)
	K.FabriquerMienne(t.carte, t.photo, function(res)
		if cle ~= K.Empreinte(m.t.carte, m.t.photo) then return end
		if not res then
			if (essai or 0) < 1 then timer.Create(minuteur(m), 3, 1, function() fabriquer(m, (essai or 0) + 1) end) end
			return
		end
		m.tex = res
		m.cle = cle
		hook.Run("KvnCarte_Prete", res, m.gn == true)
	end)
end
K.FabriquerLaMienne = function(essai) fabriquer(mienne, essai) end

local function recevoir(m, t)
	if type(t.carte) ~= "table" then return end
	m.t = t
	local cle = K.Empreinte(t.carte, t.photo)
	if m.cle == cle and m.tex then return end

	timer.Create(minuteur(m), m.tex and 0.3 or 2.5, 1, function() fabriquer(m, 0) end)
end
K.Recevoir[OP.MA_CARTE] = function(t) recevoir(mienne, t) end
K.Recevoir[OP.MA_CARTE_GN] = function(t) recevoir(mienneGN, t) end


if IsValid(LocalPlayer()) and LocalPlayer().Nick and not mienne.t then
	timer.Simple(1, function() K.Envoyer(OP.DEMANDE, {}) end)
end

concommand.Add("kvn_carte_refaire", function()
	mienne.tex, mienne.cle = nil, nil
	mienneGN.tex, mienneGN.cle = nil, nil
	for _, f in ipairs(file.Find("kvn_carte/c*.png", "DATA")) do file.Delete("kvn_carte/" .. f) end
	fabriquer(mienne, 0)
	fabriquer(mienneGN, 0)
end)


local porteurs, nPorteurs = {}, 0
local priseMondeM, priseMondeV

local function matriceMonde()
	if priseMondeV ~= G.version or not priseMondeM then
		priseMondeM = matricePrise(G.priseMonde)
		priseMondeV = G.version
	end
	return priseMondeM
end

local function dessinerTiers(ply)
	if not porteurs[ply] then return end
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or not K.EstCarte(w:GetClass()) or not ply:Alive() then return end
	local moi = ply == LocalPlayer()
	if moi and not ply:ShouldDrawLocalPlayer() then return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and ply:GetBoneMatrix(b)
	if not h then return end
	local d2 = EyePos():DistToSqr(h:GetTranslation())
	if d2 > 1200 * 1200 then return end
	local m = mienneDe(w:GetClass())
	local tex = moi and m.tex or nil
	K.Modele.Dessiner(h * matriceMonde(), {
		recto = tex and { tex = tex.recto, u1 = tex.u1, v1 = tex.v1 } or nil,
		verso = tex and { tex = tex.verso, u1 = tex.u1, v1 = tex.v1 } or nil,
		posLumiere = h:GetTranslation(),
		surcouches = d2 < 250 * 250,
		holo = moi and 0.6 * K.Modele.FilmDe(m.t and m.t.carte) or 0.6,
	})
end

local function nettoyer()
	local t = RealTime()
	nPorteurs = 0
	for p, vu in pairs(porteurs) do
		if not IsValid(p) or t - vu > 0.6 then porteurs[p] = nil else nPorteurs = nPorteurs + 1 end
	end
	if nPorteurs == 0 then
		hook.Remove("PostPlayerDraw", "KvnCarte_EnMain")
		timer.Remove("kvn_carte_porteurs")
	end
end


function K.Porteur(ply)
	if not IsValid(ply) then return end
	local neuf = not porteurs[ply]
	porteurs[ply] = RealTime()
	if neuf and nPorteurs == 0 then
		hook.Add("PostPlayerDraw", "KvnCarte_EnMain", dessinerTiers)
		timer.Create("kvn_carte_porteurs", 1, 0, nettoyer)
	end
	if neuf then nPorteurs = nPorteurs + 1 end
end

