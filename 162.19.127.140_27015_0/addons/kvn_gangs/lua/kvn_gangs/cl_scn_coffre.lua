-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_scn_coffre.lua










local G = KvnGangs
local S = G.Scn
local CO = S.Geo.coffre

local C = {}
S.Client = S.Client or {}
S.Client.coffre = C

local SANS, TOURNE, CALEE, ARRET, OUVERT = 0, 1, 2, 3, 4
local LOIN, DETAILS = 4000, 2500
local MONTAGE = 0.45
local LIASSE = "models/props/cs_assault/money.mdl"
local COULEURS = { Color(236, 178, 28), Color(204, 52, 44), Color(36, 136, 146) }



local SOMBRE = Color(40, 42, 46)
local GRIS = Color(112, 116, 122)
local ACIER = Color(176, 180, 186)
local NOIR = Color(22, 23, 25)
local AIMANT = Color(170, 36, 30)

local corps = {}
local function corpsDe(i)
	if corps[i] then return corps[i] end
	local c = COULEURS[i] or COULEURS[1]
	local m = S.Maillage()
	m:Boite(Vector(0, -4.5, -3.5), Vector(5.5, 4.5, 3.5), SOMBRE)
	m:Boite(Vector(0.1, -4.7, -3.7), Vector(1.0, 4.7, 3.7), AIMANT)
	m:Boite(Vector(1.2, -1.3, 3.5), Vector(3.8, 1.3, 19), GRIS)
	m:Boite(Vector(3.8, -2.8, 5.5), Vector(9.5, 2.8, 15.5), c)
	m:Cylindre(Vector(6.6, 0, 15.5), Vector(0, 0, 9.5), 3.1, 16, c, true)
	m:Cylindre(Vector(6.6, 0, 25), Vector(0, 0, 1.4), 2.9, 16, NOIR, true)
	m:Boite(Vector(5.2, -0.7, 26.4), Vector(8.0, 0.7, 27.4), NOIR)
	m:Boite(Vector(9.5, -2.5, 8.2), Vector(9.7, 2.5, 13.0), NOIR)
	corps[i] = m:Fin()
	return corps[i]
end

local mandrin, croisillon
local function construire()
	local m = S.Maillage()
	m:Cylindre(Vector(3.8, 0, 0), Vector(-2.8, 0, 0), 1.6, 12, ACIER, true)
	m:Cylindre(Vector(1.0, 0, 0), Vector(-1.8, 0, 0), 1.15, 12, Color(198, 200, 206), true)
	m:Boite(Vector(1.4, -1.7, -0.25), Vector(3.4, 1.7, 0.25), SOMBRE)
	mandrin = m:Fin()
	local x = S.Maillage()
	x:Cylindre(Vector(0, 0, 0), Vector(0, -1.2, 0), 1.0, 10, GRIS, true)
	for i = 0, 2 do
		local a = math.rad(i * 120)
		local d = Vector(math.cos(a), 0, math.sin(a))
		x:Cylindre(Vector(0, -0.6, 0), d * 6, 0.32, 6, ACIER, false)
		x:Cylindre(d * 6 + Vector(0, -0.6, 0), d * 1.4, 0.7, 8, NOIR, true)
	end
	croisillon = x:Fin()
end



local POURCENTS = {}
for i = 0, 100 do POURCENTS[i] = i .. " %" end
local TXT_CALE, TXT_ARRET, TXT_POSE = "CALÉ", "ARRÊT", "AIMANT"
local police
local function lcd()
	if not police then
		police = "KvnScn.Ecran"
		surface.CreateFont(police, { font = "Kaven Titre", size = 46, weight = 400, antialias = true, extended = true })
		surface.CreateFont(police .. ".p", { font = "Kaven Texte Fort", size = 22, weight = 400, antialias = true, extended = true })
	end
	return police
end

local CLES_LIASSE = {}
for i = 1, 12 do CLES_LIASSE[i] = "liasse" .. i end

local function preparer(ent)
	if ent.kvnPret then return true end
	local graine = ent:GetNW2Int("Graine", -1)
	if graine < 0 then return false end
	if not mandrin then construire() end
	local r = S.Fige(ent)
	local h = S.Hasard(graine)
	ent.kvnCouleur = h(#COULEURS)
	ent.kvnMat = S.Matiere("uni")
	ent:SetRenderBounds(Vector(-30, -60, -45), Vector(60, 60, 45))

	local p = CO.perceuse
	ent.kvnPerceuse = Matrix()
	ent.kvnPerceuse:Set(r.m)
	ent.kvnPerceuse:Translate(p)
	ent.kvnPointe = S.VersMonde(r, p.x - 0.6, p.y, p.z + 9, Vector())
	ent.kvnSortie = Vector(r.fx, r.fy, r.fz)
	ent.kvnPosLum = S.VersMonde(r, p.x + 10, p.y, p.z + 10, Vector())

	local a = r.ang * 1
	a:RotateAroundAxis(a:Up(), 90)
	a:RotateAroundAxis(a:Forward(), 90)
	ent.kvnEcranAng = a

	local pts = {}
	local depart = { p.x + 6.6, p.y + 2.8, p.z + 22 }
	local sol = CO.mins.z + 0.6
	for i = 0, 9 do
		local t = i / 9
		local x = depart[1] + (8 + 10 * t) * math.sin(t * math.pi * 0.5)
		local y = depart[2] + 9 * t
		local z = Lerp(t * t, depart[3], sol) + 6 * math.sin(t * math.pi)
		pts[i + 1] = S.VersMonde(r, x, y, z, Vector())
	end
	ent.kvnCable = pts

	local n = 0
	for _, z in ipairs(CO.etageres) do
		for _, pile in ipairs({ { -1.5, -6.5 }, { 1.2, 6.5 } }) do
			for etage = 0, 2 do
				n = n + 1
				local m = S.Modele(ent, CLES_LIASSE[n], LIASSE)
				if IsValid(m) then
					S.Placer(ent, m, Vector(pile[1] + S.Entre(h, -0.6, 0.6), pile[2] + S.Entre(h, -0.5, 0.5), z + 0.25 + etage * 1.3),
						Angle(0, S.Entre(h, -9, 9), 0))
				end
			end
		end
	end
	ent.kvnNbLiasses = n
	ent.kvnEtat = ent:GetNW2Int("Etat", SANS)
	ent.kvnPret = true
	return true
end



local function moteur(ent)
	return S.Boucle(ent, "moteur", ")vehicles/digger_grinder_loop1.wav", 72)
end

local function changer(ent, avant, apres, recent)
	local s = moteur(ent)
	if apres == TOURNE then
		if s then
			s:PlayEx(0.5, 60)
			s:ChangePitch(124, 0.8)
		end
		if avant == SANS and recent then S.Son(ent, "physics/metal/metal_box_impact_hard1.wav", 75, 110, 0.9) end
	elseif avant == TOURNE then
		if s then
			s:ChangePitch(40, 0.5)
			s:FadeOut(0.7)
		end
		if recent then
			S.Son(ent, ")vehicles/digger_grinder_stop1.wav", 74, 115, 0.7)
			if apres == CALEE then
				S.Son(ent, "physics/metal/metal_box_impact_hard3.wav", 72, 85, 0.8)
				ent.kvnFumee = CurTime() + 3
			end
		end
	end
	if apres == OUVERT and recent then ent.kvnPorteSons = 1 end
end

local vFumee = Vector()

local SONS_PORTE = {
	{ 0.4, "doors/latchunlocked1.wav", 75, 95 },
	{ 0.55, "doors/heavy_metal_move1.wav", 76, 112 },
	{ 2.3, "doors/heavy_metal_stop1.wav", 74, 120 },
}

function C.Penser(ent)
	if not preparer(ent) then return end
	local et = ent:GetNW2Int("Etat", SANS)
	local maintenant = CurTime()
	if et ~= ent.kvnEtat then
		local recent = maintenant - ent:GetNW2Float("EtatT", 0) < 1.5 and not S.Loin(ent, 2200)
		changer(ent, ent.kvnEtat, et, recent)
		ent.kvnEtat = et
	end

	if et == TOURNE and not ent.kvnBoucle and not S.Loin(ent, 2200) then
		local s = moteur(ent)
		if s and not s:IsPlaying() then s:PlayEx(0.5, 124) end
	end
	ent.kvnBoucle = et == TOURNE
	if et == OUVERT and ent.kvnPorteSons and ent.kvnPorteSons <= #SONS_PORTE then
		local t = maintenant - ent:GetNW2Float("EtatT", maintenant)
		local e = SONS_PORTE[ent.kvnPorteSons]
		while e and t >= e[1] do
			S.Son(ent, e[2], e[3], e[4], 1)
			ent.kvnPorteSons = ent.kvnPorteSons + 1
			e = SONS_PORTE[ent.kvnPorteSons]
		end
	end
	if S.Loin(ent, 1400) then return end

	if et == TOURNE and maintenant - ent:GetNW2Float("Pose", 0) > MONTAGE and (ent.kvnEtincelle or 0) < maintenant then
		ent.kvnEtincelle = maintenant + 0.06
		S.Etincelles(ent, ent.kvnPointe, ent.kvnSortie, 2, 130)
		local dl = DynamicLight(ent:EntIndex())
		if dl then
			dl.pos = ent.kvnPointe
			dl.r, dl.g, dl.b = 255, 160, 70
			dl.brightness = math.Rand(0.8, 1.6)
			dl.size = 72
			dl.decay = 900
			dl.dietime = maintenant + 0.12
		end
	end
	if (ent.kvnFumee or 0) > maintenant and (ent.kvnBouffee or 0) < maintenant then
		ent.kvnBouffee = maintenant + 0.25
		local em = S.Emetteur(ent, ent.kvnPosLum)
		local q = em and em:Add("particle/smokesprites_0001", ent.kvnPosLum)
		if q then
			vFumee:SetUnpacked(math.Rand(-6, 6), math.Rand(-6, 6), 18 + math.Rand(-3, 3))
			q:SetVelocity(vFumee)
			q:SetDieTime(2.2)
			q:SetStartAlpha(70)
			q:SetEndAlpha(0)
			q:SetStartSize(3)
			q:SetEndSize(16)
			q:SetRoll(math.Rand(0, 360))
			q:SetColor(160, 160, 160)
		end
	end
end



local mDessin, mPiece, mInv = Matrix(), Matrix(), Matrix()
local aTmp, vTmp = Angle(), Vector()
local cLcd = Color(120, 255, 168)
local CABLE = Color(30, 30, 32)
local MAT_CABLE = Material("cable/cable2")

local function avance(ent)
	local a = ent:GetNW2Float("Avance", 0)
	if ent.kvnEtat == TOURNE then
		local tenir = (G.Config.Casse and G.Config.Casse.Tenir) or 300
		a = a + math.Clamp(CurTime() - ent:GetNW2Float("AvanceT", CurTime()), 0, 1.5) / tenir
	end
	return math.Clamp(a, 0, 1)
end

local function ecran(ent, m, lum)

	local x, y, z = 9.75, 0, 10.6
	local e11, e12, e13, e14, e21, e22, e23, e24, e31, e32, e33, e34 = m:Unpack()
	vTmp:SetUnpacked(e11 * x + e12 * y + e13 * z + e14, e21 * x + e22 * y + e23 * z + e24, e31 * x + e32 * y + e33 * z + e34)
	cam.Start3D2D(vTmp, ent.kvnEcranAng, 0.034)
		local et = ent.kvnEtat

		local l = math.Clamp(lum * 255, 100, 255)
		surface.SetDrawColor(10, 16, 14, 255)
		surface.DrawRect(-68, -52, 136, 104)
		local texte = nil
		cLcd.r, cLcd.g, cLcd.b = 120, 255, 168
		if et == CALEE then
			if CurTime() % 0.8 < 0.5 then texte = TXT_CALE end
			cLcd.r, cLcd.g, cLcd.b = 255, 84, 70
		elseif et == ARRET then
			texte = TXT_ARRET
			cLcd.r, cLcd.g, cLcd.b = 255, 196, 80
		elseif CurTime() - ent:GetNW2Float("Pose", 0) < MONTAGE + 0.6 and et == TOURNE then
			texte = TXT_POSE
		else
			texte = POURCENTS[math.floor(avance(ent) * 100)]
		end
		cLcd.a = l
		if texte then
			draw.SimpleText(texte, lcd(), 0, -10, cLcd, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		surface.SetDrawColor(40, 60, 52, 255)
		surface.DrawRect(-56, 26, 112, 10)
		surface.SetDrawColor(cLcd.r, cLcd.g, cLcd.b, l)
		surface.DrawRect(-56, 26, 112 * avance(ent), 10)
	cam.End3D2D()
end

function C.Dessiner(ent)
	if not preparer(ent) then ent:DrawModel() return end
	if S.Loin(ent, LOIN) then return end
	local et = ent.kvnEtat
	local maintenant = CurTime()

	local porte = nil
	if et == OUVERT then
		local seq = ent.kvnSeq or ent:LookupSequence("open")
		ent.kvnSeq = seq
		if seq and seq >= 0 then
			ent.kvnSeqDuree = ent.kvnSeqDuree or math.max(0.5, ent:SequenceDuration(seq))
			local c = math.Clamp((maintenant - ent:GetNW2Float("EtatT", 0) - 0.4) / ent.kvnSeqDuree, 0, 1)
			ent:SetSequence(seq)
			ent:SetCycle(c)
			ent:InvalidateBoneCache()
			porte = c
		end
	end
	ent:DrawModel()
	if S.Loin(ent, DETAILS) then return end

	if porte and porte > 0.02 then
		local l = ent.kvnModeles
		for i = 1, ent.kvnNbLiasses do
			local m = l[CLES_LIASSE[i]]
			if IsValid(m) then m:DrawModel() end
		end
	end
	local pose = ent:GetNW2Float("Pose", 0)
	if et == SANS or pose <= 0 then return end
	local lum = S.Lumiere(ent, ent.kvnPosLum)

	mDessin:Set(ent.kvnPerceuse)
	local montage = (maintenant - pose) / MONTAGE
	if montage < 1 then
		vTmp:SetUnpacked(14 * (1 - S.Sortie(montage)), 0, 0)
		mDessin:Translate(vTmp)
	elseif et == TOURNE then
		vTmp:SetUnpacked(math.Rand(-0.06, 0.06), math.Rand(-0.06, 0.06), math.Rand(-0.05, 0.05))
		mDessin:Translate(vTmp)
	end
	if porte then

		local b = ent.kvnOsPorte or ent:LookupBone("safe_door")
		ent.kvnOsPorte = b
		if b and not ent.kvnPorte0 then

			ent:SetCycle(0)
			ent:InvalidateBoneCache()
			ent:SetupBones()
			local m0 = ent:GetBoneMatrix(b)
			ent.kvnPorte0 = m0 and m0:GetInverse() or false
			ent:SetCycle(porte)
			ent:InvalidateBoneCache()
		end
		if b and ent.kvnPorte0 and porte > 0 then
			ent:SetupBones()
			local mb = ent:GetBoneMatrix(b)
			if mb then
				mPiece:Set(mb)
				mPiece:Mul(ent.kvnPorte0)
				mInv:Set(mDessin)
				mDessin:Set(mPiece)
				mDessin:Mul(mInv)
			end
		end
	end
	S.Dessiner(corpsDe(ent.kvnCouleur), ent.kvnMat, mDessin, lum)

	mPiece:Set(mDessin)
	vTmp:SetUnpacked(6.6, -2.8, 10.6)
	mPiece:Translate(vTmp)
	aTmp:SetUnpacked(avance(ent) * 720, 0, 0)
	mPiece:Rotate(aTmp)
	S.Dessiner(croisillon, ent.kvnMat, mPiece, lum)
	mPiece:Set(mDessin)
	vTmp:SetUnpacked(0, 0, 9)
	mPiece:Translate(vTmp)
	if et == TOURNE and montage >= 1 then
		aTmp:SetUnpacked(0, 0, (maintenant * 1700) % 360)
		mPiece:Rotate(aTmp)
	end
	S.Dessiner(mandrin, ent.kvnMat, mPiece, lum)

	if not porte or porte <= 0 then ecran(ent, mDessin, lum) end

	if not porte and montage >= 1 then
		render.SetMaterial(MAT_CABLE)
		local pts = ent.kvnCable
		render.StartBeam(#pts)
		for i = 1, #pts do render.AddBeam(pts[i], 0.7, i / 3, CABLE) end
		render.EndBeam()
	end
end


local lueur = Material("sprites/light_glow02_add")
local ORANGE = Color(255, 150, 60)
function C.DessinerLueurs(ent)
	if not ent.kvnPret or ent.kvnEtat ~= TOURNE or S.Loin(ent, 1600) then return end
	if CurTime() - ent:GetNW2Float("Pose", 0) < MONTAGE then return end
	render.SetMaterial(lueur)
	local s = math.Rand(5, 9)
	render.DrawSprite(ent.kvnPointe, s, s, ORANGE)
end



local TXT_POSER, TXT_RELANCER, TXT_REPRENDRE = "Poser la perceuse", "Relancer la perceuse", "Reprendre le coffre"
function C.Invite(ent, tr, e)
	if not ent.kvnPret then return nil end
	local et = ent.kvnEtat
	if et == SANS then
		if e.action then return nil end
		return TXT_POSER, S.DUREES.perceuse, true
	end
	if et == OUVERT then return nil end
	if et == CALEE and e.nous then return TXT_RELANCER, 0, true end
	if e.action and not e.nous then return TXT_REPRENDRE, S.DureeReprise(), true end
	return nil
end

