-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_bouton_rouge.lua










local B = KvnCosm.Bouton
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau


local D = {

	dome = { 0.933, 0.032, 0.457 },
	course = 0.55,
	demi = { 2.8, 2.793 },
}




local R = {



	ancre = { -1.5, 5.2 },
	decolle = 0.15,
	appui = 0.12,
	remonte = 0.35,
}




local places = {}
local DEFAUT = { R.ancre[1], 7.6, R.ancre[2], 0, 1, 0 }

local function mesurer(mdl, corps, b4, tete, cou)
	local T, n = Pe.Lire(mdl, corps, b4, tete, cou, false)
	if not T or n == 0 then return nil end
	local G = Pe.Grille(T, n)
	local function point(x, z)
		local d = Pe.Impact(x, 30, z, 0, -1, 0, T, G, 40)
		if not d or d > 39 then return nil end
		return Vector(x, 30 - d, z)
	end
	local ax, az = R.ancre[1], R.ancre[2]
	local c = point(ax, az)
	if not c then return nil end
	local xp, xm, zp, zm = point(ax + 1.5, az), point(ax - 1.5, az), point(ax, az + 1.5), point(ax, az - 1.5)


	local nrm = Vector(0, 1, 0)
	if xp and xm and zp and zm then
		nrm = (zp - zm):Cross(xp - xm)
		if nrm.y < 0 then nrm = -nrm end
		nrm.z = 0
		nrm:Normalize()
	end

	local haut = Vector(1, 0, 0) - nrm * nrm.x
	haut:Normalize()
	local gauche = haut:Cross(nrm)
	local pousse = 0
	for _, u in ipairs({ -1, -0.5, 0, 0.5, 1 }) do
		for _, v in ipairs({ -1, -0.5, 0, 0.5, 1 }) do
			local q = c + gauche * (u * D.demi[1]) + haut * (v * D.demi[2])
			local s = point(q.x, q.z)
			if s then pousse = math.max(pousse, (s - c):Dot(nrm)) end
			Pe.Pause()
		end
	end
	local p = c + nrm * (pousse + R.decolle)
	return { p.x, p.y, p.z, nrm.x, nrm.y, nrm.z }
end

local function place(ent, b4)
	local mdl = ent:GetModel() or ""
	local corps = Pe.Corps(ent)
	local cle = mdl .. "|" .. corps
	local p = places[cle]
	if p then return p end
	if p == nil then
		places[cle] = false
		local tete, cou = ent:LookupBone("ValveBiped.Bip01_Head1"), ent:LookupBone("ValveBiped.Bip01_Neck1")
		Pe.Executer(function() return mesurer(mdl, corps, b4, tete, cou) end, function(res)
			places[cle] = res or DEFAUT
		end, "bouton " .. cle)
	end
	return DEFAUT
end



if B.CS then for _, m in pairs(B.CS) do if IsValid(m) then m:Remove() end end end
B.CS = nil
local function modeles()
	local M = B.CS
	if M and IsValid(M.boite) and IsValid(M.dome) then return M end
	if B.absent and RealTime() < B.absent then return nil end
	if not file.Exists(B.Modele, "GAME") or not file.Exists(B.ModeleDome, "GAME") then B.absent = RealTime() + 30 return nil end
	M = { boite = ClientsideModel(B.Modele, RENDERGROUP_OPAQUE), dome = ClientsideModel(B.ModeleDome, RENDERGROUP_OPAQUE) }
	if not (IsValid(M.boite) and IsValid(M.dome)) then return nil end
	M.boite:SetNoDraw(true)
	M.dome:SetNoDraw(true)
	B.CS = M
	return M
end



local L, W = Matrix(), Matrix()
local VX, VY, VZ = Vector(), Vector(), Vector()
local POS, ANG = Vector(), Angle()
B.DernierVu = 0

local function poser(ent, e)
	local b4 = e.b4
	if not b4 or e.mdl ~= ent:GetModel() then
		b4 = ent:LookupBone("ValveBiped.Bip01_Spine4")
		e.b4, e.mdl = b4, ent:GetModel()
	end
	if not b4 then return nil end
	local m = ent:GetBoneMatrix(b4)
	if not m then return nil end
	local p = place(ent, b4)

	VX:SetUnpacked(p[4], p[5], p[6])
	VZ:SetUnpacked(1 - p[4] * p[4], -p[4] * p[5], -p[4] * p[6])
	VZ:Normalize()
	VY:Set(VZ:Cross(VX))
	L:Identity()
	L:SetForward(VX) L:SetRight(-VY) L:SetUp(VZ)
	L:SetTranslation(Vector(p[1], p[2], p[3]))
	W:Set(m)
	W:Mul(L)
	return W
end

local function dessinerBouton(ent, e)
	local M = modeles()
	if not M then return end
	local w = poser(ent, e)
	if not w then return end
	local s = w:GetForward():Length()
	local o, a = w:GetTranslation(), w:GetAngles()
	e.pos, e.ang, e.ech, e.vu = o, a, s, RealTime()
	B.DernierVu = e.vu
	if M.boite.kvnEch ~= s then M.boite:SetModelScale(s, 0) M.dome:SetModelScale(s, 0) M.boite.kvnEch = s end
	M.boite:SetPos(o) M.boite:SetAngles(a) M.boite:SetupBones() M.boite:DrawModel()

	local enf = 0
	if e.appui then
		local t = RealTime() - e.appui
		if t < R.appui then enf = t / R.appui
		elseif t < R.appui + R.remonte then enf = 1 - (t - R.appui) / R.remonte
		else e.appui = nil end
	end
	local f, l_, u = a:Forward(), -a:Right(), a:Up()
	local dx, dy, dz = (D.dome[1] - D.course * enf) * s, D.dome[2] * s, D.dome[3] * s
	POS:SetUnpacked(o.x + f.x * dx + l_.x * dy + u.x * dz, o.y + f.y * dx + l_.y * dy + u.y * dz, o.z + f.z * dx + l_.z * dy + u.z * dz)
	M.dome:SetPos(POS) M.dome:SetAngles(a) M.dome:SetupBones() M.dome:DrawModel()
	e.domePos = Vector(POS)
end

CL.bouton_rouge = {
	distance = 1200,
	dessiner = function(ply, e) dessinerBouton(ply, e) end,
	ragdoll = function(rag, ply, e) dessinerBouton(rag, e) end,
}



surface.CreateFont("KvnCosm.BoutonAide", { font = "Kaven Titre", size = 30, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCosm.Pouet", { font = "Kaven Titre", size = 140, weight = 400, antialias = true, extended = true })

local function viseBouton()
	local moi = LocalPlayer()
	local o = moi:GetShootPos()

	local tr = util.TraceLine({ start = o, endpos = o + moi:GetAimVector() * B.Portee, filter = moi, mask = MASK_SHOT })
	local p = tr.Entity
	if not (IsValid(p) and p:IsPlayer() and p ~= moi and KvnCosm.Porte(p, "bouton_rouge")) then return nil end
	local e = KvnCosm.Etat(p, "bouton_rouge")
	if not e.pos or RealTime() - (e.vu or 0) > 0.3 then return nil end
	local b = p:LookupBone("ValveBiped.Bip01_Spine4")
	if not b then return nil end
	local o, a = p:GetBonePosition(b)
	local l = WorldToLocal(tr.HitPos, angle_zero, o, a)
	if l.x < B.ZoneX[1] or l.x > B.ZoneX[2] or l.z < B.ZoneZ[1] or l.z > B.ZoneZ[2] then return nil end
	return p
end

hook.Add("HUDPaint", "KvnCosm_BoutonAide", function()
	if RealTime() - B.DernierVu > 0.5 then return end
	if not viseBouton() then return end
	local x, y = ScrW() / 2, ScrH() / 2 + 46
	draw.SimpleTextOutlined("[E] Appuyer", "KvnCosm.BoutonAide", x, y, Color(255, 214, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, Color(20, 10, 10))
end)



local PALETTE = { Color(255, 214, 40), Color(230, 40, 40), Color(40, 210, 200), Color(255, 255, 255), Color(255, 90, 170), Color(150, 90, 255) }
local actifs = {}
B.Actifs = actifs




local function confettis(pos, avant)
	local em = ParticleEmitter(pos)
	if not em then return end
	for _ = 1, 120 do
		local p = em:Add("particles/balloon_bit", pos + VectorRand() * 1.5)
		if p then
			local v = Vector(0, 0, math.Rand(230, 340)) + avant * math.Rand(40, 110) + VectorRand() * 95
			p:SetVelocity(v)
			p:SetDieTime(math.Rand(3.0, 4.2))
			p:SetStartAlpha(255) p:SetEndAlpha(255)
			local t = math.Rand(1.2, 2.0)
			p:SetStartSize(t) p:SetEndSize(t)
			p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-14, 14))
			local c = PALETTE[math.random(#PALETTE)]
			p:SetColor(c.r, c.g, c.b)
			p:SetGravity(Vector(0, 0, -230))
			p:SetAirResistance(95)
			p:SetCollide(true) p:SetBounce(0.1)
		end
	end
	em:Finish()
end




local function eclats(pos)
	local em = ParticleEmitter(pos)
	if not em then return end
	local c0 = PALETTE[math.random(#PALETTE)]
	local f = em:Add("sprites/light_glow02_add", pos)
	if f then
		f:SetDieTime(0.3) f:SetStartAlpha(255) f:SetEndAlpha(0)
		f:SetStartSize(150) f:SetEndSize(40) f:SetColor(255, 250, 230)
	end
	for _ = 1, 110 do
		local p = em:Add("sprites/light_glow02_add", pos)
		if p then
			local c = math.random() < 0.7 and c0 or PALETTE[math.random(#PALETTE)]
			p:SetVelocity(VectorRand():GetNormalized() * math.Rand(230, 330))
			p:SetDieTime(math.Rand(1.3, 2.0))
			p:SetStartAlpha(255) p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(12, 18)) p:SetEndSize(2)
			p:SetColor(c.r, c.g, c.b)
			p:SetGravity(Vector(0, 0, -140))
			p:SetAirResistance(110)
		end
	end
	for _ = 1, 50 do
		local p = em:Add("effects/spark", pos)
		if p then
			p:SetVelocity(VectorRand():GetNormalized() * math.Rand(120, 260))
			p:SetDieTime(math.Rand(1.6, 2.4))
			p:SetStartAlpha(255) p:SetEndAlpha(0)
			p:SetStartSize(2.5) p:SetEndSize(0.5)
			p:SetStartLength(10) p:SetEndLength(2)
			p:SetColor(255, 235, 170)
			p:SetGravity(Vector(0, 0, -200))
			p:SetAirResistance(80)
		end
	end
	em:Finish()
	local dl = DynamicLight(4242 + math.random(1, 200))
	if dl then
		dl.pos = pos dl.r, dl.g, dl.b = c0.r, c0.g, c0.b
		dl.brightness = 6 dl.size = 700 dl.decay = 1100 dl.dietime = CurTime() + 0.8
	end
end

local function trainee(pos)
	local em = ParticleEmitter(pos)
	if not em then return end
	local p = em:Add("sprites/light_glow02_add", pos)
	if p then
		p:SetDieTime(0.5) p:SetStartAlpha(255) p:SetEndAlpha(0)
		p:SetStartSize(7) p:SetEndSize(1) p:SetColor(255, 190, 110)
		p:SetVelocity(VectorRand() * 14 + Vector(0, 0, -40))
	end
	local f = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos)
	if f then
		f:SetDieTime(1.1) f:SetStartAlpha(90) f:SetEndAlpha(0)
		f:SetStartSize(2.5) f:SetEndSize(9) f:SetColor(210, 210, 210)
		f:SetVelocity(VectorRand() * 6) f:SetRoll(math.Rand(0, 360))
	end
	em:Finish()
end

local GAGS, nuage
net.Receive("kvn_cosm_bouton", function()
	local porteur = net.ReadEntity()
	local genre = B.EFFETS[net.ReadUInt(3) + 1]
	net.ReadEntity()
	if not IsValid(porteur) or not genre then return end
	local e = KvnCosm.Etat(porteur, "bouton_rouge")
	local vu = e.pos and RealTime() - (e.vu or 0) < 0.5
	local pos = vu and e.domePos or porteur:WorldSpaceCenter()
	local avant = vu and e.ang:Forward() or porteur:GetForward()
	e.appui = RealTime()
	sound.Play(B.Sons.clic, pos, 70, 100, 1)
	local a = { genre = genre, porteur = porteur, t0 = RealTime(), pos = pos, avant = avant }
	if genre == "confettis" then
		sound.Play(B.Sons.confettis, pos, 75, math.random(96, 104), 1)
		if vu then confettis(pos + avant * 2, avant) end
		return
	elseif GAGS[genre] then
		sound.Play(B.Sons[genre], pos, GAGS[genre].niveau, math.random(97, 103), 1)
		a.tete = porteur:LookupBone("ValveBiped.Bip01_Head1")
		if genre == "prout" then nuage(porteur) end
	elseif genre == "gonfle" then
		sound.Play(B.Sons.gonfle, pos, 72, 100, 1)
		a.tete = porteur:LookupBone("ValveBiped.Bip01_Head1")
	elseif genre == "fusee" then
		sound.Play(B.Sons.fusee, pos, 80, 100, 1)
		a.dep = pos + avant * 3
	end
	actifs[#actifs + 1] = a
end)



GAGS = {
	prout = { texte = "PROUT !", couleur = Color(150, 220, 70), duree = 1.7, niveau = 80 },
	trombone = { texte = "WAH WAH WAAAH...", couleur = Color(120, 180, 255), duree = 3.2, niveau = 78, taille = 0.7 },
	boing = { texte = "BOING !", couleur = Color(255, 150, 40), duree = 1.5, niveau = 76 },
}
nuage = function(porteur)
	local b = porteur:LookupBone("ValveBiped.Bip01_Pelvis")
	local p = b and porteur:GetBonePosition(b) or porteur:WorldSpaceCenter()
	local arriere = -Angle(0, (porteur:GetRenderAngles() or porteur:GetAngles()).y, 0):Forward()
	local em = ParticleEmitter(p)
	if not em then return end
	for _ = 1, 14 do
		local q = em:Add("particle/smokesprites_000" .. math.random(1, 9), p + arriere * 6 + VectorRand() * 2)
		if q then
			q:SetVelocity(arriere * math.Rand(25, 55) + VectorRand() * 12 + Vector(0, 0, math.Rand(4, 14)))
			q:SetAirResistance(70)
			q:SetDieTime(math.Rand(1.4, 2.2))
			q:SetStartAlpha(150) q:SetEndAlpha(0)
			q:SetStartSize(4) q:SetEndSize(math.Rand(16, 24))
			q:SetColor(140, 175, 60)
			q:SetRoll(math.Rand(0, 360)) q:SetRollDelta(math.Rand(-1, 1))
		end
	end
	em:Finish()
end


local function echelleTete(t)
	if t < 0.45 then
		local u = t / 0.45 - 1
		local k = 1 + 2.70158 * u ^ 3 + 1.70158 * u ^ 2
		return 1 + 0.95 * k
	elseif t < 2.0 then
		return 1.95 + 0.05 * math.sin((t - 0.45) * 18)
	elseif t < 2.6 then
		local u = (t - 2.0) / 0.6
		return 1.95 - 1.05 * u + 0.08 * math.sin(u * 40) * (1 - u)
	elseif t < 2.85 then
		return 0.9 + 0.1 * ((t - 2.6) / 0.25)
	end
	return nil
end


local function fuseePos(a, u)
	return a.dep + a.avant * (30 * u) + Vector(0, 0, 110 * u ^ 0.75) + Vector(math.sin(u * 9), math.cos(u * 7), 0) * 2.5 * u
end

local UN3 = Vector(1, 1, 1)
local ECH = Vector(1, 1, 1)
hook.Add("Think", "KvnCosm_BoutonEffets", function()
	if #actifs == 0 then return end
	local now = RealTime()
	for i = #actifs, 1, -1 do
		local a = actifs[i]
		local t = now - a.t0
		local fini = false
		if not IsValid(a.porteur) then
			fini = true
		elseif a.genre == "gonfle" then
			local s = a.tete and echelleTete(t)
			if a.tete then
				if s then ECH:SetUnpacked(s, s, s) a.porteur:ManipulateBoneScale(a.tete, ECH)
				else a.porteur:ManipulateBoneScale(a.tete, UN3) end
			end
			fini = not s
		elseif GAGS[a.genre] then
			fini = t > GAGS[a.genre].duree
		elseif a.genre == "fusee" then
			if t < 0.7 then
				a.cur = fuseePos(a, t / 0.7)
				if (a.n or 0) < t * 80 then a.n = (a.n or 0) + 1 trainee(a.cur) end
			elseif not a.boum then
				a.boum = true
				eclats(a.cur or fuseePos(a, 1))
			end
			fini = t > 2.2
		end
		if fini then
			if a.genre == "gonfle" and a.tete and IsValid(a.porteur) then a.porteur:ManipulateBoneScale(a.tete, UN3) end
			table.remove(actifs, i)
		end
	end
end)




local GLOW = Material("sprites/light_glow02_add")
local ANG3D = Angle()
hook.Add("PostDrawTranslucentRenderables", "KvnCosm_BoutonMonde", function(profondeur, ciel)
	if profondeur or ciel or #actifs == 0 then return end
	local now = RealTime()
	for _, a in ipairs(actifs) do
		local t = now - a.t0
		local g = GAGS[a.genre]
		if g and IsValid(a.porteur) then
			local hp = a.tete and a.porteur:GetBonePosition(a.tete) or a.porteur:EyePos()
			local p = hp + Vector(0, 0, 13 + 7 * t)

			local vers = EyePos() - p
			vers.z = 0
			ANG3D:Set(vers:Angle())
			ANG3D:RotateAroundAxis(ANG3D:Up(), 90)
			ANG3D:RotateAroundAxis(ANG3D:Forward(), 90)
			ANG3D:RotateAroundAxis(ANG3D:Up(), -6 + 5 * math.sin(t * 9))
			local k = 0.05 * (t < 0.12 and (0.4 + 5 * t) or (1 + 0.07 * math.sin(t * 22)))
			if a.genre == "boing" then k = k * (1 + 0.25 * math.exp(-t * 3) * math.sin(t * 80)) end
			local fin = g.duree - 0.35
			local al = t > fin and math.Clamp(1 - (t - fin) / 0.35, 0, 1) or 1
			local c = g.couleur
			cam.Start3D2D(p, ANG3D, k * (g.taille or 1))
				draw.SimpleTextOutlined(g.texte, "KvnCosm.Pouet", 0, 0, Color(c.r, c.g, c.b, 255 * al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 7, Color(30, 10, 10, 255 * al))
			cam.End3D2D()
		elseif a.genre == "fusee" and a.cur and not a.boum then
			render.SetMaterial(GLOW)
			render.DrawSprite(a.cur, 14, 14, Color(255, 230, 180))
			render.DrawSprite(a.cur, 30, 30, Color(255, 150, 60, 120))
		end
	end
end)

