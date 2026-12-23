-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_correctifs_client.lua








if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end












local function oilrush()
	local h = hook.GetTable().Think
	local orig = h and h["ZRUSH.Think.VFX.UPDATER"]
	if not orig then return note("oilrush_vfx", false, "OilRush absent") end
	local prochain = 0
	hook.Add("Think", "ZRUSH.Think.VFX.UPDATER", function()
		local t = RealTime()
		if t < prochain then return end
		prochain = t + 0.2
		return orig()
	end)
	note("oilrush_vfx", true, "60-150 Hz -> 5 Hz")
end












local function svmod()
	if not (SVMOD and SVMOD.Render and SVMOD.RenderLights and SVMOD.Metatable) then
		return note("svmod_feux", false, "SVMod absent")
	end
	local spriteMaterial = Material("sprites/light_ignorez")
	local LocalToWorld = FindMetaTable("Entity").LocalToWorld
	local PixelVisible, NewHandle = util.PixelVisible, util.GetPixelVisibleHandle
	local SetMaterial, DrawSprite = render.SetMaterial, render.DrawSprite
	local couleur, zero = Color(255, 255, 255, 255), Vector(0, 0, 0)
	local mathCos, mathSin = math.cos, math.sin






	local FrameNumber = FrameNumber
	local reperes = setmetatable({}, { __mode = "k" })
	local tmp = Vector()
	local function repere(veh)
		local f = FrameNumber()
		local m = reperes[veh]
		if m and m[1] == f then return m end
		m = m or {}
		local o, a = veh:GetPos(), veh:GetAngles()
		local av, dr, ht = a:Forward(), a:Right(), a:Up()
		m[1], m[2], m[3], m[4] = f, o.x, o.y, o.z
		m[5], m[6], m[7] = av.x, av.y, av.z
		m[8], m[9], m[10] = -dr.x, -dr.y, -dr.z
		m[11], m[12], m[13] = ht.x, ht.y, ht.z
		reperes[veh] = m
		return m
	end
	local function versMonde(veh, lx, ly, lz)
		local m = repere(veh)
		tmp:SetUnpacked(m[2] + m[5] * lx + m[8] * ly + m[11] * lz,
			m[3] + m[6] * lx + m[9] * ly + m[12] * lz,
			m[4] + m[7] * lx + m[10] * ly + m[13] * lz)
		return tmp
	end





	local visVoiture = nil
	local function sprite(veh, position, width, height, color, handler)
		if not handler then handler = NewHandle() end
		local p = position or zero
		p = versMonde(veh, p.x, p.y, p.z)
		couleur.r, couleur.g, couleur.b = color.r or 255, color.g or 255, color.b or 255
		couleur.a = (visVoiture or PixelVisible(p, 1, handler)) * color.a
		SetMaterial(spriteMaterial)
		DrawSprite(p, width or 20, height or 20, couleur)
		return handler
	end

	local function pointsLigne(sl)
		local pts = sl.KvnPts
		if pts and sl.KvnA == sl.Position1 and sl.KvnN == sl.Count then return pts end
		local A, B = sl.Position1, sl.Position2
		local C = sl.Position3 or sl.Position2
		pts = {}
		for i = 0, sl.Count do
			local t = i * 1 / sl.Count
			pts[i] = Vector(
				(1 - t) ^ 2 * A.x + 2 * (1 - t) * t * B.x + t ^ 2 * C.x,
				(1 - t) ^ 2 * A.y + 2 * (1 - t) * t * B.y + t ^ 2 * C.y,
				(1 - t) ^ 2 * A.z + 2 * (1 - t) * t * B.z + t ^ 2 * C.z)
		end
		sl.KvnPts, sl.KvnA, sl.KvnN = pts, sl.Position1, sl.Count
		return pts
	end

	local function rotateAroundAxis(ang1, ang2)
		ang1:RotateAroundAxis(ang1:Forward(), ang2.p)
		ang1:RotateAroundAxis(ang1:Right(), ang2.r)
		ang1:RotateAroundAxis(ang1:Up(), ang2.y)
		return ang1
	end








	local PHARES_MAX, PHARES_RAYON2 = 3, 1840 * 1840
	local phares = { retenues = {}, prochain = 0, actif = false }
	local function parDistance(a, b) return a[2] < b[2] end
	local function majPhares()
		local t = RealTime()
		if t < phares.prochain then return end
		phares.prochain = t + 1
		phares.actif = GetGlobalBool("kvn_phares_proches", false)
		local r = phares.retenues
		for k in pairs(r) do r[k] = nil end
		if not phares.actif then return end
		local oeil, liste = EyePos(), {}
		for _, e in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
			if IsValid(e) and not e:IsDormant() and (not istable(e.SV_States) or e.SV_States.Headlights) then
				local d = e:GetPos():DistToSqr(oeil)
				if d <= PHARES_RAYON2 then liste[#liste + 1] = { e, d } end
			end
		end
		table.sort(liste, parDistance)
		for i = 1, math.min(PHARES_MAX, #liste) do r[liste[i][1]] = true end
		local lp = LocalPlayer()
		local siege = IsValid(lp) and lp:GetVehicle()
		if IsValid(siege) then
			r[siege] = true
			local parent = siege:GetParent()
			if IsValid(parent) then r[parent] = true end
		end
	end

	local function pharePermis(veh)
		return not phares.actif or phares.retenues[veh] == true
	end

	local function lacherPhare(pt)
		if phares.actif and pt.Entity then
			if pt.Entity.Remove then pt.Entity:Remove() end
			pt.Entity = nil
		end
	end
	SVMOD.KvnPhares = phares

	function SVMOD:RenderLights(veh, lights)
		for _, v in ipairs(lights) do
			local s = v.Sprite
			if s then s.Handler = sprite(veh, s.Position, s.Width, s.Height, s.Color, s.Handler) end
			local sl = v.SpriteLine
			if sl then
				if not sl.Handler then sl.Handler = {} end
				local pts, h = pointsLigne(sl), sl.Handler
				for i = 0, sl.Count do
					h[i] = sprite(veh, pts[i], sl.Width, sl.Height, sl.Color, h[i])
				end
			end
			local sc = v.SpriteCircle
			if sc then
				sc.CurrentAngle = ((sc.CurrentAngle or 0) % 360) + (sc.Speed / (1 / FrameTime()) * 60)
				local pos = sc.KvnPos
				if not pos then pos = Vector() sc.KvnPos = pos end
				pos:SetUnpacked(sc.Position.x + mathCos(sc.CurrentAngle) * (sc.Radius / 5),
					sc.Position.y + mathSin(sc.CurrentAngle) * (sc.Radius / 5), sc.Position.z)
				sc.Handler = sprite(veh, pos, sc.Width, sc.Height, sc.Color, sc.Handler)
			end
			local pt = v.ProjectedTexture
			if pt then
				local permis = pharePermis(veh)
				if not permis then lacherPhare(pt) end
				if SVMOD.CFG.Lights.DrawProjectedLights and permis and not pt.Entity then
					pt.Entity = veh:SV_CreateProjectedTexture(pt.Position, pt.Angles, pt.Color, pt.Size, pt.FOV)
				end
				if pt.Entity then
					pt.Entity:SetAngles(rotateAroundAxis(veh:GetAngles(), pt.Angles or Angle(0, 0, 0)))
					pt.Entity:SetPos(veh:LocalToWorld(pt.Position or zero))
					pt.Entity:Update()
				end
			end
		end
	end






	local origRender = SVMOD.kvnRenderOrig or SVMOD.Render
	SVMOD.kvnRenderOrig = origRender
	local derriere = {}
	local ex, ey, ez, fx, fy, fz = 0, 0, 0, 0, 0, 0
	local rl




	local function seulementSuivre(veh, lights)
		for _, v in ipairs(lights) do
			local sc = v.SpriteCircle
			if sc then sc.CurrentAngle = ((sc.CurrentAngle or 0) % 360) + (sc.Speed / (1 / FrameTime()) * 60) end
			local pt = v.ProjectedTexture
			if pt and pt.Entity and not pharePermis(veh) then lacherPhare(pt) end
			if pt and pt.Entity then
				pt.Entity:SetAngles(rotateAroundAxis(veh:GetAngles(), pt.Angles or Angle(0, 0, 0)))
				pt.Entity:SetPos(veh:LocalToWorld(pt.Position or zero))
				pt.Entity:Update()
			end
		end
	end
	local LOIN2 = 1500 * 1500
	local function lumieresFiltrees(me, veh, lights)



		if veh:IsDormant() then return seulementSuivre(veh, lights) end
		local d = derriere[veh]
		if d == nil then
			local c = veh:WorldSpaceCenter()
			local dx, dy, dz = c.x - ex, c.y - ey, c.z - ez
			d = dx * fx + dy * fy + dz * fz < -veh:BoundingRadius()
			derriere[veh] = d
			if not d and dx * dx + dy * dy + dz * dz > LOIN2 then
				veh.kvnVisHandle = veh.kvnVisHandle or NewHandle()
				visVoiture = PixelVisible(c, veh:BoundingRadius(), veh.kvnVisHandle)
				local r = rl(me, veh, lights)
				visVoiture = nil
				return r
			end
		end
		if not d then return rl(me, veh, lights) end
		return seulementSuivre(veh, lights)
	end
	function SVMOD:Render()
		majPhares()
		local e, v = EyePos(), EyeVector()
		ex, ey, ez, fx, fy, fz = e.x, e.y, e.z, v.x, v.y, v.z
		if self.RenderLights ~= lumieresFiltrees then rl = self.RenderLights end
		self.RenderLights = lumieresFiltrees


		local ok, err = pcall(origRender, self)
		self.RenderLights = rl
		for k in pairs(derriere) do derriere[k] = nil end
		if not ok then ErrorNoHalt("[KAVEN] feux SVMod : " .. tostring(err) .. "\n") end
	end





	local function poser()
		hook.Add("PostDrawTranslucentRenderables", "SV_PostDrawVehicle", function()
			SVMOD:Render()
		end)
	end
	if hook.GetTable().PostDrawTranslucentRenderables and hook.GetTable().PostDrawTranslucentRenderables.SV_PostDrawVehicle then poser() end

	hook.Add("SV_Enabled", "kvn_svmod_feux", function() timer.Simple(0, poser) end)
	note("svmod_feux", true, "toutes les passes comme l'original, un repere par voiture et par image, aucun Vector par sprite, une requete d'occlusion par voiture au-dela de 1 500 u, rien pour les dormantes")
end










local function rcdCompteur()
	if not (RCD and RCD.DrawComplexCircle) then return note("rcd_compteur", false, "RCD absent") end
	local cache, taille = {}, 0
	local rad, cos, sin, floor, min, max = math.rad, math.cos, math.sin, math.floor, math.min, math.max
	function RCD.DrawComplexCircle(x, y, radius, angle_start, angle_end, color)
		angle_start = angle_start or 0
		angle_end = floor(angle_end or 360)
		radius = floor(radius * 4 + 0.5) / 4
		local cle = x .. "|" .. y .. "|" .. radius .. "|" .. angle_start .. "|" .. angle_end
		local poly = cache[cle]
		if not poly then
			poly = { { x = x, y = y } }
			for i = min(angle_start, angle_end), max(angle_start, angle_end) do
				local a = rad(i)
				if angle_start < 0 then
					poly[#poly + 1] = { x = x + cos(a) * radius, y = y + sin(a) * radius }
				else
					poly[#poly + 1] = { x = x - cos(a) * radius, y = y - sin(a) * radius }
				end
			end
			poly[#poly + 1] = { x = x, y = y }
			if taille >= 600 then cache, taille = {}, 0 end
			cache[cle], taille = poly, taille + 1
		end
		draw.NoTexture()
		surface.SetDrawColor(color or color_white)
		surface.DrawPoly(poly)
		return poly
	end
	note("rcd_compteur", true, "polygones en cache (0 table par image a vitesse stable)")
end









local function sitAnywhere()
	local h = hook.GetTable().CalcMainActivity
	if not (h and h.SitAnyG_CalcMainActivity) then return note("sit_anywhere", false, "absent") end
	hook.Add("CalcMainActivity", "SitAnyG_CalcMainActivity", function(ply, vel)
		if not ply:GetNWBool("SitAnyG_") then return end
		local seq = ply:LookupSequence("pose_ducking_02")
		if seq and vel:Length2DSqr() < 1 then return ACT_MP_SWIM, seq end
	end)
	note("sit_anywhere", true, "test « assis » avant la recherche de sequence")
end






local function bouche()
	if not (GAMEMODE and GAMEMODE.MouthMoveAnimation) then return note("bouche", false, "gamemode absent") end
	if Vape_OriginalMouthMove then return note("bouche", false, "deja enveloppe par le Vape SWEP") end
	local NOMS = { "jaw_drop", "left_part", "right_part", "left_mouth_drop", "right_mouth_drop" }
	local parModele = {}
	local Clamp = math.Clamp
	function GAMEMODE:MouthMoveAnimation(ply)
		local mdl = ply:GetModel()
		local ids = parModele[mdl]
		if not ids then

			ids = { n = 0 }
			for _, nom in ipairs(NOMS) do
				local id = ply:GetFlexIDByName(nom)
				if id == nil then break end
				ids.n = ids.n + 1
				ids[ids.n] = id
			end
			parModele[mdl] = ids
		end
		local weight = ply:IsSpeaking() and Clamp(ply:VoiceVolume() * 2, 0, 2) or 0
		for i = 1, ids.n do ply:SetFlexWeight(ids[i], weight) end
	end
	note("bouche", true, "indices de flex gardes par modele")
end




local function tfaOpaque()
	local h = hook.GetTable().PreDrawOpaqueRenderables
	if not (h and h.tfaweaponspredrawopaque) then return note("tfa_opaque", false, "TFA absent") end
	local porteurs, n = {}, 0
	timer.Create("kvn_tfa_porteurs", 0.25, 0, function()
		n = 0
		for _, p in ipairs(player.GetAll()) do
			local w = p:GetActiveWeapon()
			if IsValid(w) and w.IsTFAWeapon and w.PreDrawOpaqueRenderables then
				n = n + 1
				porteurs[n] = p
			end
		end
		for i = #porteurs, n + 1, -1 do porteurs[i] = nil end
	end)
	hook.Add("PreDrawOpaqueRenderables", "tfaweaponspredrawopaque", function()
		for i = 1, n do
			local p = porteurs[i]
			if IsValid(p) then
				local w = p:GetActiveWeapon()
				if IsValid(w) and w.IsTFAWeapon and w.PreDrawOpaqueRenderables then w:PreDrawOpaqueRenderables() end
			end
		end
	end)
	note("tfa_opaque", true, "porteurs d'armes TFA releves 4 fois/s")
end




local function zfsHalos()
	local h = hook.GetTable().PreDrawHalos
	local orig = h and h.zfs_AddHalos
	if not orig then return note("fruitslicer_halos", false, "absent") end
	local derniers, prochain = nil, 0
	hook.Add("PreDrawHalos", "zfs_AddHalos", function()
		local t = RealTime()
		if t >= prochain then
			prochain = t + 0.1
			local capte
			local ha = halo.Add
			halo.Add = function(...) capte = { ... } end
			pcall(orig)
			halo.Add = ha
			derniers = capte
		end
		if derniers and istable(derniers[1]) and next(derniers[1]) then halo.Add(unpack(derniers)) end
	end)
	note("fruitslicer_halos", true, "10 Hz au lieu de chaque image")
end









local function fumigene()
	local h = hook.GetTable().RenderScreenspaceEffects
	local orig = h and h.ARC9GSRSmokeBlind
	if not orig then return note("gsr_fumigene", false, "Gunsmith absent") end
	local fumees = {}
	for _, e in ipairs(ents.FindByClass("arc9_gsr_thrownsmoke")) do fumees[e] = true end
	hook.Add("OnEntityCreated", "kvn_gsr_fumigene", function(e)
		timer.Simple(0, function()
			if IsValid(e) and e:GetClass() == "arc9_gsr_thrownsmoke" then fumees[e] = true end
		end)
	end)
	hook.Add("EntityRemoved", "kvn_gsr_fumigene", function(e) fumees[e] = nil end)
	hook.Add("RenderScreenspaceEffects", "ARC9GSRSmokeBlind", function()
		if next(fumees) == nil then return end
		return orig()
	end)
	note("gsr_fumigene", true, "seulement quand un fumigene existe")
end

















local function distributeurs()
	local h = hook.GetTable().PreDrawTranslucentRenderables
	local orig = h and h["SlownLS:ATM:Draw"]
	local ent = scripted_ents.GetStored("slownls_atm")
	if not (orig and SlownLS and SlownLS.ATM and ent and ent.t and ent.t.Think) then
		return note("atm", false, "SlownLS ATM absent")
	end
	local PORTEE2, ECRAN2, DEVANT2 = 2000 * 2000, 300 * 300, 100 * 100
	local angleZero = Angle(0, 0, 0)
	local rose = Color(255, 0, 255, 1)
	local FrameNumber = FrameNumber

	local infos = setmetatable({}, { __mode = "k" })
	local function lire(v, f)
		local c = infos[v]
		if c and f < c[4] then return c end
		local pos = v:GetPos()
		if not c or c[1] ~= pos.x or c[2] ~= pos.y or c[3] ~= pos.z then
			local angPos = v:GetAngles()
			angPos:RotateAroundAxis(angPos:Right(), -90)
			angPos:RotateAroundAxis(angPos:Up(), 90)
			c = c or { 0, 0, 0, 0, nil, nil, 0, nil }
			c[1], c[2], c[3] = pos.x, pos.y, pos.z
			c[5] = angPos
			c[6] = pos + v:GetRight() * 12 + v:GetUp() * 12
			infos[v] = c
		end
		c[4] = f + 240
		return c
	end

	local function ecran(v, c, px, py, pz, now)

		if not isfunction(v.GetScene) then return end
		local scene = v:GetScene()
		if not scene then return end
		local dx, dy, dz = c[1] - px, c[2] - py, c[3] - pz
		local d2 = dx * dx + dy * dy + dz * dz
		if d2 > ECRAN2 then
			if v.strScene ~= "homescreen" then v:SetScene("homescreen", true) end
			return
		end


		render.PushRenderTarget(v.matScreenRender, 630 + 210, 575 + 195, 650, 438)
			render.Clear(0, 0, 0, 0, true, true)
			cam.Start2D()
				scene:Draw(v, 650, 438)
				v:DrawBtns()
			cam.End2D()
		render.PopRenderTarget()
		local m = v.bModel
		if IsValid(m) and c[8] ~= m then
			c[8] = m
			m:SetSubMaterial(0, "!" .. v.matScreenRender:GetName())
		end
	end

	local function dessiner(v, c)
		v.bModel:DrawModel()
		render.ClearStencil()
		render.SetStencilEnable(true)
			render.SetStencilReferenceValue(4)
			render.SetStencilTestMask(255)
			render.SetStencilWriteMask(255)
			render.SetStencilCompareFunction(STENCIL_ALWAYS)
			render.SetStencilPassOperation(STENCIL_REPLACE)
			cam.Start3D2D(c[6], c[5], 0.5)
				draw.NoTexture()
				draw.RoundedBox(0, 0, 0, 50, 50, rose)
			cam.End3D2D()
			render.SetStencilCompareFunction(STENCIL_EQUAL)
			render.OverrideDepthEnable(true, false)
			cam.IgnoreZ(true)
				v.bModel:DrawModel()
			cam.IgnoreZ(false)
			render.OverrideDepthEnable(false, false)
		render.SetStencilEnable(false)
	end




	hook.Add("PreDrawTranslucentRenderables", "SlownLS:ATM:Draw", function(depth, sky)
		if depth or sky then return end
		local tous = SlownLS.ATM.Cache
		if not tous or next(tous) == nil then return end
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		local f, now = FrameNumber(), RealTime()
		local e, d, p = EyePos(), EyeVector(), lp:GetPos()
		local ex, ey, ez, fx, fy, fz, px, py, pz = e.x, e.y, e.z, d.x, d.y, d.z, p.x, p.y, p.z
		for _, v in pairs(tous) do




			if IsValid(v) and not v:IsDormant() and IsValid(v.bModel) then
				local c = lire(v, f)
				local dx, dy, dz = c[1] - ex, c[2] - ey, c[3] - ez

				if dx * fx + dy * fy + dz * fz > -48 then
					ecran(v, c, px, py, pz, now)
					dessiner(v, c)
				end
			end
		end
	end)




	local origThink = ent.t.kvnThinkOrig or ent.t.Think
	ent.t.kvnThinkOrig = origThink
	local function think(self)
		if not self.bModel or not IsValid(self.bModel) then return origThink(self) end
		local pos = self:GetPos()
		if self.kvnPos ~= pos then
			self.kvnPos = pos
			self.bModel:SetPos(pos)
			self.bModel:SetAngles(self:LocalToWorldAngles(angleZero))
		end
		self:SetNextClientThink(CurTime())
		if self:TooFar() then return true end
		self:CheckButtons()
		self:CheckKeypad()
		return true
	end
	ent.t.Think = think
	for _, e in ipairs(ents.FindByClass("slownls_atm")) do e.Think = think end
	note("atm", true, "dessin et Think comme l'original, sans allocation (positions gardees)")
end







local function jambes()
	local h = hook.GetTable().UpdateAnimation
	local Legs = g_Legs
	if not (h and h["GML:UpdateAnimation"] and Legs and Legs.Think and Legs.SetUp) then
		return note("jambes", false, "Enhanced Legs absent")
	end
	local dernierJoueur, dernieresJambes, differents = nil, nil, false





	local origWC = Legs.WeaponChanged
	local derniereArme, prochainWC = nil, 0
	Legs.WeaponChanged = function(self, weap)
		local now = RealTime()
		if weap == derniereArme and now < prochainWC then return end
		derniereArme, prochainWC = weap, now + 1
		return origWC(self, weap)
	end
	hook.Add("UpdateAnimation", "GML:UpdateAnimation", function(ply, velocity, maxseqgroundspeed)
		if ply ~= LocalPlayer() then return end
		if not IsValid(Legs.LegEnt) then Legs:SetUp() return end
		Legs:Think(maxseqgroundspeed)
		local mj, ml = ply:GetLegModel(), Legs.LegEnt:GetModel()
		if mj ~= dernierJoueur or ml ~= dernieresJambes then
			dernierJoueur, dernieresJambes = mj, ml
			differents = string.lower(mj) ~= string.lower(ml)
		end
		if differents then Legs:SetUp() end
	end)
	note("jambes", true, "modeles compares sans allocation, os remis a zero seulement au changement d'arme")
end














local function mainsArc9()
	local h = hook.GetTable().PrePlayerDraw
	local orig = h and h.ARC9_TPIK
	if orig ~= nil and orig == K.arc9MainsEnveloppe then orig = K.arc9MainsOrig end
	local cv = GetConVar("arc9_tpik_others")
	if not (orig and cv) then return note("arc9_mains", false, "ARC9 absent") end
	local fn = function(ply, flags)
		if ply ~= LocalPlayer() then
			local proche = K.Arc9TpikProche
			if not (cv:GetBool() and proche and proche(ply)) then return end


			local w = ply:GetActiveWeapon()
			if w and w.kvnArbreAttente and K.arc9ArbreAJour then K.arc9ArbreAJour(w) end
		end
		return orig(ply, flags)
	end
	K.arc9MainsOrig, K.arc9MainsEnveloppe = orig, fn
	hook.Add("PrePlayerDraw", "ARC9_TPIK", fn)
	note("arc9_mains", true, "mains des autres seulement pour les joueurs proches choisis (kvn_arc9_client, C10)")
end









local function egouts()
	local ent = scripted_ents.GetStored("ztm_manhole")
	local h = hook.GetTable().PreDrawTranslucentRenderables
	local pochoir = h and h.a_ztm_stencil
	if not (ent and ent.t and ent.t.Think and ztm and ztm.f and ztm.f.InDistance) then
		return note("egouts", false, "Trashman absent")
	end
	local origThink = ent.t.Think
	local function think(self)
		local now = RealTime()
		if now < (self.kvnProchain or 0) then




			self:SetNextClientThink(CurTime())
			return true
		end
		self.kvnProchain = now + 0.1
		return origThink(self)
	end
	ent.t.Think = think
	for _, e in ipairs(ents.FindByClass("ztm_manhole")) do e.Think = think end
	if pochoir then



		local positions = setmetatable({}, { __mode = "k" })
		local FrameNumber = FrameNumber




		local function uneProche(liste, ox, oy, oz, f, ouverteSeulement)
			for _, s in pairs(liste) do
				if IsValid(s) and (not ouverteSeulement or s.RenderStencil ~= false) then
					local c = positions[s]
					if not c or f >= c[4] then
						local p = s:GetPos()
						c = c or {}
						c[1], c[2], c[3], c[4] = p.x, p.y, p.z, f + 240
						positions[s] = c
					end
					local dx, dy, dz = c[1] - ox, c[2] - oy, c[3] - oz
					if dx * dx + dy * dy + dz * dz < 400 * 400 then return true end
				end
			end
			return false
		end
		hook.Add("PreDrawTranslucentRenderables", "a_ztm_stencil", function(depth, skybox)
			if depth ~= false or skybox ~= false then return end
			local bouches, machines = ztm.manhole_stencils, ztm.buyermachine_stencils
			local rienBouches = not bouches or next(bouches) == nil
			local rienMachines = not machines or next(machines) == nil
			if rienBouches and rienMachines then return end
			local lp = LocalPlayer()
			if not IsValid(lp) then return end
			local o = lp:GetPos()
			local ox, oy, oz, f = o.x, o.y, o.z, FrameNumber()
			local proche = (not rienBouches and uneProche(bouches, ox, oy, oz, f, true))
				or (not rienMachines and uneProche(machines, ox, oy, oz, f, false))
			if not proche then return end
			return pochoir(depth, skybox)
		end)
	end
	note("egouts", true, "Think a 10 Hz, pochoir seulement avec une bouche ou une machine de rachat a moins de 400 unites")
end









local function gprotectInfo()
	local h = hook.GetTable().HUDPaint
	local orig = h and h["gP:EntInfo"]
	if not (orig and gProtect and slib and slib.getLang) then return note("gprotect_info", false, "gProtect absent") end
	local origGetLang = slib.getLang
	local memo, memoJusqua = {}, 0
	local function getLangMemo(a, b, c)
		local k = tostring(c)
		local r = memo[k]
		if r == nil then
			r = origGetLang(a, b, c)
			memo[k] = (r == nil) and false or r
		end
		return r or nil
	end








	local vise
	timer.Create("kvn_gprotect_vise", 0.05, 0, function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local detecte
		local trace = ply:GetEyeTraceNoCursor()
		local e = trace and trace.Entity
		if e and IsValid(e) and not e:IsPlayer() then
			detecte = e
		elseif trace then
			for _, v in ipairs(ents.FindAlongRay(trace.StartPos, trace.HitPos) or {}) do
				if IsValid(v) and not v:IsWeapon() and not v:IsPlayer() then detecte = v end
			end
		end
		vise = detecte
	end)
	local function objetDeLaCarte()
		local e = vise
		if not IsValid(e) then return true end
		if gProtect.GetOwner and gProtect.GetOwner(e) then return false end
		local brut = e:GetNWString("gPOwner", "")
		return brut == "" or not string.find(brut, "STEAM", 1, true)
	end
	hook.Add("HUDPaint", "gP:EntInfo", function()
		if objetDeLaCarte() then return end
		local now = RealTime()
		if now > memoJusqua then memo, memoJusqua = {}, now + 0.25 end
		slib.getLang = getLangMemo
		local ok, err = pcall(orig)
		slib.getLang = origGetLang
		if not ok then ErrorNoHalt(tostring(err)) end
	end)
	note("gprotect_info", true, "traduction du proprietaire gardee 0,25 s, rien pour les objets de la carte")
end



local function appliquer()
	for nom, f in pairs({ oilrush = oilrush, svmod = svmod, rcd = rcdCompteur,
		sit = sitAnywhere, bouche = bouche, tfa = tfaOpaque, zfs = zfsHalos,
		fumigene = fumigene, atm = distributeurs, jambes = jambes, mains = mainsArc9, egouts = egouts, gprotect = gprotectInfo }) do
		local ok, err = pcall(f)
		if not ok then note(nom, false, "erreur : " .. tostring(err)) end
	end
end
hook.Add("InitPostEntity", "kvn_correctifs_client", appliquer)
if IsValid(LocalPlayer()) then appliquer() end

concommand.Add("kvn_correctifs_client", function()
	for nom, e in SortedPairs(K.client) do
		MsgN(string.format("  %-18s %s %s", nom, e.ok and "OK " or "-- ", e.detail or ""))
	end
end)

