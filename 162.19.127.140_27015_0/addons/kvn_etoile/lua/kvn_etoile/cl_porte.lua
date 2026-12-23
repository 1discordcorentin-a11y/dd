-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_porte.lua










local E = KvnEtoile
local C = E.Config
local L = E.Lieux

local function stocke(classe) local s = scripted_ents.GetStored(classe) return s and s.t end

local function modele(cle)
	E.CacheModeles = E.CacheModeles or {}
	local m = E.CacheModeles[cle]
	if m ~= nil then return IsValid(m) and m or nil end
	local chemin = E.Modele(cle)
	m = chemin and ClientsideModel(chemin, RENDERGROUP_OPAQUE) or false
	if m then m:SetNoDraw(true) end
	E.CacheModeles[cle] = m
	return m or nil
end

local function dessinerA(mdl, pos, ang)
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()
end



local OUVERTURE_BATTANT = 105
local function temps()
	local et = E.Etat
	if not et.ouvertureA then return nil end
	return CurTime() - et.ouvertureA
end


local function ouverture()
	local t = temps()
	if not t then return 0 end
	local debut, fin = C.Ouverture * 0.42, C.Ouverture
	if t <= debut then return 0 end
	local f = math.Clamp((t - debut) / (fin - debut), 0, 1)
	return 1 - (1 - f) ^ 3
end

local emetteur
local prochaineEtincelle = 0
local verrousSautes = 0


local function chaleurPorte()
	local et = E.Etat
	local l = et.lance or {}
	if l.etat == 1 or l.etat == 2 then return E.ProgresLance(et) end
	if l.etat == 3 then return math.max(0, 1 - (temps() or 0) / 12) end
	return 0
end




local ECRAN_LANCE = { coin = Vector(53.42, -6, 5.4), l = 12, h = 9, ech = 0.05 }
local VOYANT_LANCE = Vector(49, 0, 12.2)
local lueur = Material("sprites/light_glow02_add")

local function afficheur(lance, l)
	local et = E.Etat
	local a = Angle(lance.ang.p, lance.ang.y, lance.ang.r)
	a:RotateAroundAxis(a:Up(), 90)
	a:RotateAroundAxis(a:Forward(), 90)
	local coin = LocalToWorld(ECRAN_LANCE.coin, angle_zero, lance.pos, lance.ang)
	local w, h = ECRAN_LANCE.l / ECRAN_LANCE.ech, ECRAN_LANCE.h / ECRAN_LANCE.ech
	local pc = math.floor(E.ProgresLance(et) * 100)
	cam.Start3D2D(coin, a, ECRAN_LANCE.ech)
		surface.SetDrawColor(6, 14, 10, 255)
		surface.DrawRect(0, 0, w, h)
		local vert, rouge = Color(120, 255, 150), Color(255, 80, 60)
		if l.etat == 2 then
			if math.floor(CurTime() * 3) % 2 == 0 then
				draw.SimpleText("SURCHAUFFE", E.D.PoliceFixe("titre", 30), w / 2, h * 0.36, rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		elseif l.etat == 3 then
			draw.SimpleText("PERCÉ", E.D.PoliceFixe("titre", 44), w / 2, h * 0.36, E.D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(pc .. " %", E.D.PoliceFixe("titre", 58), w / 2, h * 0.38, vert, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local bx, by, bw, bh = 16, h - 46, w - 32, 22
		surface.SetDrawColor(30, 60, 40, 255)
		surface.DrawRect(bx, by, bw, bh)
		surface.SetDrawColor(l.etat == 2 and rouge or (l.etat == 3 and E.D.Or or vert))
		surface.DrawRect(bx + 2, by + 2, math.floor((bw - 4) * math.Clamp(pc / 100, 0, 1)), bh - 4)

		draw.SimpleText(math.floor(900 + 1600 * chaleurPorte()) .. " °C", E.D.PoliceFixe("fort", 18), w - 16, 10, Color(vert.r, vert.g, vert.b, 170), TEXT_ALIGN_RIGHT)
	cam.End3D2D()
end

local PORTE = stocke("kvn_etoile_porte")
if PORTE then
	function PORTE:Draw()
		local et = E.Etat
		local B = L.coffre.porte.battant
		local charniere = self:GetCharniere()
		local f = self:GetOuverte() and 1 or ouverture()
		local yaw = -OUVERTURE_BATTANT * f
		local rot = Angle(0, yaw, 0)
		local rel = self:GetPos() - charniere
		rel:Rotate(rot)
		local pos = charniere + rel
		local ang = self:GetAngles() + rot


		local l = et.lance or {}
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
		self:SetRenderOrigin(nil)
		self:SetRenderAngles(nil)


		local V = L.coffre.porte.volant
		local volant = V and modele("porte_volant")
		if volant then
			local lp, la = WorldToLocal(V.pos, V.ang, B.pos, B.ang)
			local wp, wa = LocalToWorld(lp, la, pos, ang)
			local t = temps()
			if t then wa:RotateAroundAxis(wa:Forward(), math.min(t, C.Ouverture * 0.3) / (C.Ouverture * 0.3) * 540) end
			dessinerA(volant, wp, wa)
		end

		local lance = L.coffre.lance
		local mdlLance = lance and modele("lance")
		if mdlLance and (l.etat or 0) >= 1 and f < 0.2 then
			dessinerA(mdlLance, lance.pos, lance.ang)
			if LocalPlayer():GetPos():DistToSqr(lance.pos) < 900 * 900 then afficheur(lance, l) end
		end

		local verrou = modele("porte_verrou")
		if verrou then
			local t = temps() or -1
			for i, vr in ipairs(L.coffre.porte.verrous or {}) do
				local lp, la = WorldToLocal(vr.pos, vr.ang, B.pos, B.ang)
				local depart = C.Ouverture * 0.15 + (i - 1) * 0.18
				local g = math.Clamp((t - depart) / 0.25, 0, 1)
				lp = lp - la:Forward() * (L.coffre.porte.course or 24) * g
				local wp, wa = LocalToWorld(lp, la, pos, ang)
				dessinerA(verrou, wp, wa)
			end
		end
	end

	function PORTE:Think()
		local et = E.Etat
		local l = et.lance or {}
		local lance = L.coffre.lance

		if l.etat == 1 and lance then
			if not emetteur then emetteur = ParticleEmitter(lance.pos) end

			if CurTime() >= (self.KvnSonLance or 0) then
				self.KvnSonLance = CurTime() + 4.6
				E.Son("lance_boucle", lance.pos, 88, 0.9)
			end
			if CurTime() >= prochaineEtincelle and emetteur then
				prochaineEtincelle = CurTime() + 0.03


				local f, r, u = lance.ang:Forward(), lance.ang:Right(), lance.ang:Up()
				for _ = 1, 5 do
					local p = emetteur:Add("effects/spark", lance.pos + f * 2)
					if p then
						local dir = f * math.Rand(120, 260) + r * math.Rand(-70, 70) + u * math.Rand(-20, 110)
						p:SetVelocity(dir)
						p:SetDieTime(math.Rand(0.35, 0.9))
						p:SetStartAlpha(255)
						p:SetEndAlpha(0)
						p:SetStartSize(math.Rand(0.8, 1.6))
						p:SetEndSize(0)
						p:SetStartLength(math.Rand(3, 7))
						p:SetEndLength(1)
						p:SetGravity(Vector(0, 0, -500))
						p:SetCollide(true)
						p:SetBounce(0.35)
						p:SetColor(255, math.random(170, 230), 120)
					end
				end
			end
			local dl = DynamicLight(self:EntIndex())
			if dl then
				dl.pos = lance.pos + lance.ang:Forward() * 10
				dl.r, dl.g, dl.b = 255, 150, 60
				dl.brightness = math.Rand(1, 2.4)
				dl.Decay = 2000
				dl.Size = math.Rand(150, 230)
				dl.DieTime = CurTime() + 0.1
			end
		elseif l.etat == 2 and lance and emetteur and CurTime() >= prochaineEtincelle then

			prochaineEtincelle = CurTime() + 0.12
			local p = emetteur:Add("particle/smokesprites_000" .. math.random(1, 9), lance.pos)
			if p then
				p:SetVelocity(Vector(0, 0, 30) + VectorRand() * 10)
				p:SetDieTime(2.5)
				p:SetStartAlpha(120)
				p:SetEndAlpha(0)
				p:SetStartSize(6)
				p:SetEndSize(40)
				p:SetColor(90, 90, 90)
			end
		end

		local t = temps()
		if t and t < C.Ouverture then
			local n = #(L.coffre.porte.verrous or {})
			n = n > 0 and n or 6
			local attendus = math.Clamp(math.floor((t - C.Ouverture * 0.15) / 0.18) + 1, 0, n)
			while verrousSautes < attendus do
				verrousSautes = verrousSautes + 1
				E.Son("verrou", self:GetPos(), 90, 1, 90 + verrousSautes * 3)
			end
		elseif not t then
			verrousSautes = 0
		end

		if ouverture() > 0.05 then
			local int = L.coffre.interieur
			local dl = DynamicLight(self:EntIndex() + 4096)
			if dl and int then
				dl.pos = (int.min + int.max) / 2
				dl.r, dl.g, dl.b = 255, 196, 90
				dl.brightness = 1.5 + ouverture() * 2
				dl.Decay = 500
				dl.Size = 600
				dl.DieTime = CurTime() + 0.2
			end
		end
		if l.etat ~= 1 and l.etat ~= 2 and emetteur and not (t and t < 3) then
			emetteur:Finish()
			emetteur = nil
		end
		self:SetNextClientThink(CurTime())
		return true
	end



	function PORTE:DrawTranslucent()
		local lance = L.coffre.lance
		if not lance then return end
		local l = E.Etat.lance or {}
		local c = chaleurPorte()
		if c <= 0 and (l.etat or 0) == 0 then return end
		local f = lance.ang:Forward()
		local point = lance.pos + f * 2
		render.SetMaterial(lueur)
		if c > 0 then
			local vacille = l.etat == 1 and math.Rand(0.85, 1.15) or 1
			render.DrawSprite(point, (14 + 46 * c) * vacille, (14 + 46 * c) * vacille, Color(255, 90, 20, 200 * math.min(1, c * 3)))
			render.DrawSprite(point, (6 + 18 * c) * vacille, (6 + 18 * c) * vacille, Color(255, 200, 120, 255 * math.min(1, c * 4)))
			if l.etat == 1 then render.DrawSprite(point, 8, 8, Color(255, 255, 240, 255)) end
		end
		if (l.etat or 0) >= 1 and ouverture() < 0.2 then
			local v = LocalToWorld(VOYANT_LANCE, angle_zero, lance.pos, lance.ang)
			local allume = l.etat ~= 2 or math.floor(CurTime() * 3) % 2 == 0
			if allume then
				render.DrawSprite(v, 9, 9, l.etat == 2 and Color(255, 40, 30, 255) or (l.etat == 3 and Color(255, 200, 80, 255) or Color(60, 255, 110, 255)))
			end
		end
	end
end


E.SurMoment.ouverture = function()
	local moi = LocalPlayer()
	local lance = L.coffre.lance
	if lance and moi:GetPos():DistToSqr(lance.pos) < 900 * 900 then
		util.ScreenShake(lance.pos, 3, 30, C.Ouverture * 0.5, 900)
		timer.Simple(C.Ouverture * 0.42, function() E.Son("porte", lance.pos, 95, 1, 70) end)
		timer.Simple(C.Ouverture * 0.6, function() E.Musique("ouverture") end)
	end
end

E.SurMoment.lance = function(t)
	local lance = L.coffre.lance
	if not lance then return end
	if t.etat == "pose" or t.etat == "relance" then
		E.Son(t.etat == "pose" and "lance" or "relance", lance.pos, 90)
		if E.MonRole() == "braqueur" then E.Musique("lance") end
	elseif t.etat == "surchauffe" then
		E.Son("surchauffe", lance.pos, 95)
	end
end



local halo = Material("sprites/light_glow02_add")
local ETOILE = stocke("kvn_etoile_etoile")
if ETOILE then
	function ETOILE:Draw()
		local pos, ang = self:GetPos(), self:GetAngles()
		if not self:GetAuSol() then
			pos = pos + Vector(0, 0, math.sin(CurTime() * 1.6) * 2)
			ang = Angle(0, (CurTime() * 35) % 360, 0)
		end
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
		self:SetRenderOrigin(nil)
		self:SetRenderAngles(nil)
	end
	function ETOILE:DrawTranslucent()
		local c = self:WorldSpaceCenter()
		render.SetMaterial(halo)
		local f = 1 + math.sin(CurTime() * 2.2) * 0.12
		render.DrawSprite(c, 90 * f, 90 * f, Color(255, 210, 110, 170))
		render.DrawSprite(c, 30, 30, Color(255, 255, 255, 220))
	end
	function ETOILE:Think()
		local dl = DynamicLight(self:EntIndex())
		if dl then
			dl.pos = self:WorldSpaceCenter() + Vector(0, 0, 20)
			dl.r, dl.g, dl.b = 255, 205, 110
			dl.brightness = 2
			dl.Decay = 400
			dl.Size = 260
			dl.DieTime = CurTime() + 0.2
		end
		self:SetNextClientThink(CurTime() + 0.1)
		return true
	end
end

E.SurMoment.etoile = function(t)
	E.Son("etoile")

	local qui = E.MonRole() == "braqueur" and (t.qui or "?") or "Un braqueur"
	chat.AddText(E.D.Or, "★ ", E.D.Blanc, qui .. " a pris l'Étoile (" .. E.Argent(t.valeur) .. ").")
end



local CAMERA = stocke("kvn_etoile_camera")
if CAMERA then
	local voyant = Material("sprites/light_glow02_add")
	function CAMERA:DrawTranslucent()
		if self:GetCassee() then return end
		if math.floor(CurTime() * 1.5) % 2 == 0 then
			render.SetMaterial(voyant)
			render.DrawSprite(self:GetPos() + self:GetForward() * 8, 10, 10, Color(255, 30, 30, 255))
		end
	end
	function CAMERA:Draw() self:DrawModel() end
	CAMERA.RenderGroup = RENDERGROUP_BOTH
end







local function boites()
	local P = L.coffre and L.coffre.porte
	if not (P and P.cadre) then return {} end
	local c, r = P.cadre.pos, (P.rayon or 88) + 24
	local t = { { c - Vector(48, r, r), c + Vector(24, r, r) } }
	local l = L.coffre.lance
	if l and E.Etat and E.Etat.lance and (E.Etat.lance.etat or 0) > 0 then
		t[#t + 1] = { l.pos + Vector(-130, -34, -66), l.pos + Vector(6, 34, 26) }
	end
	return t
end

hook.Add("KavenCamera3P", "KvnEtoile_Porte", function(ply, yeux, origine)
	local P = L.coffre and L.coffre.porte
	if not (P and P.cadre) or yeux:DistToSqr(P.cadre.pos) > 700 * 700 then return end
	local delta = origine - yeux
	local long = delta:Length()
	if long < 1 then return end
	local meilleur = nil
	for _, b in ipairs(boites()) do
		local dedans = yeux:WithinAABox(b[1], b[2])
		if not dedans then
			local ou = util.IntersectRayWithOBB(yeux, delta, vector_origin, angle_zero, b[1], b[2])
			if ou and (not meilleur or ou:DistToSqr(yeux) < meilleur:DistToSqr(yeux)) then meilleur = ou end
		end
	end
	if meilleur then return meilleur - delta / long * 6 end
end)

