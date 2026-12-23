-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_arc9_client.lua

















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

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end




local function poser(nom, fn)
	local base = weapons.GetStored("arc9_base")
	base[nom] = fn
	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() then e[nom] = fn end
	end
end

local VRAI = {}
local function origine(nom, fn)
	if VRAI[nom] == nil then VRAI[nom] = fn end
	return VRAI[nom]
end








local function tablesSansCopie(base)
	local vrai = origine("GetFinalAttTable", base.GetFinalAttTable)
	if not empreinte(vrai, "arc9_base/sh_0_stats.lua", 149, 151) then
		return note("arc9_tables", false, "GetFinalAttTable different de la version lue")
	end
	poser("GetFinalAttTable", function(self, slot)
		if not slot or not slot.Installed then return {} end
		local c = self.AttTableCache and self.AttTableCache[slot]
		if c == nil or c.ToggleStats then return vrai(self, slot) end
		return c
	end)
	note("arc9_tables", true, "tables d'accessoires lues sans copie profonde")
end









local function passeTranslucide()
	local h = hook.GetTable().PostDrawTranslucentRenderables
	local vrai = h and h.ARC9_TranslucentDraw
	if not empreinte(vrai, "arc9_base/cl_wm.lua", 29, 39) and not (h and h.ARC9_TranslucentDraw and K.arc9Translucide == h.ARC9_TranslucentDraw) then
		return note("arc9_translucide", false, "ARC9_TranslucentDraw different de la version lue")
	end
	local cvToutesLampes = GetConVar("arc9_allflash")
	local function aUnLaser(w)
		local m = w.WModel
		if not m then return false end
		if w.kvnLaserDe ~= m then
			w.kvnLaserDe, w.kvnLaser = m, false
			for i = 1, #m do
				local s = m[i].slottbl
				local a = s and s.Installed and w:GetFinalAttTable(s)
				if a and a.Laser then w.kvnLaser = true break end
			end
		end
		return w.kvnLaser
	end







	local function aDesTranslucides(w)
		local m = w.WModel
		if not m then return true end
		local n = #m
		if w.kvnTrDe ~= m or w.kvnTrN ~= n then
			w.kvnTrDe, w.kvnTrN, w.kvnTr = m, n, false
			for i = 1, n do
				if m[i].istranslucent then w.kvnTr = true break end
			end
		end
		return w.kvnTr
	end
	K.arc9ADesTranslucides = aDesTranslucides
	local base = weapons.GetStored("arc9_base")
	local sauter = base and empreinte(base.DrawTranslucentPass, "arc9_base/cl_drawmodel.lua", 246, 287)
	if not sauter then aDesTranslucides = function() return true end end
	local FrameNumber = FrameNumber
	local fn = function(profondeur, ciel)
		if profondeur or ciel then return end
		local lp, image = LocalPlayer(), FrameNumber()
		for _, ply in player.Iterator() do
			if ply == lp or not ply:IsDormant() then
				local w = ply:GetActiveWeapon()
				if IsValid(w) and w.ARC9 then
					if ply == lp or aUnLaser(w) then w:DrawLasers(true) end
					if ply == lp or (cvToutesLampes and cvToutesLampes:GetBool()) then w:DrawFlashlightsWM() end
					if image == w.LastWMDrawn and aDesTranslucides(w) then w:DrawTranslucentPass(true) end
				end
			end
		end
	end
	K.arc9Translucide = fn
	hook.Add("PostDrawTranslucentRenderables", "ARC9_TranslucentDraw", fn)
	note("arc9_translucide", true, "vue principale, joueurs non dormants, lasers seulement s'il y en a"
		.. (sauter and ", passe translucide sautee pour une arme sans verre" or ""))
end










local function armesDesAutres(base)
	local vrai = origine("DrawWorldModel", base.DrawWorldModel)
	if not empreinte(vrai, "arc9_base/cl_wm.lua", 3, 27) then
		return note("arc9_armes_autres", false, "DrawWorldModel different de la version lue")
	end
	local FrameNumber, RealTime = FrameNumber, RealTime
	poser("DrawWorldModel", function(self, flags)
		local owner, lp = self:GetOwner(), LocalPlayer()




		if owner ~= lp then
			local relire = self.kvnArbreAttente
			if not relire and K.arc9ArbreActif then
				local image = FrameNumber()
				if self.kvnArbreImage ~= image then
					self.kvnArbreImage = image
					relire = self:GetNW2String("kvn_arc9", "") ~= (self.kvnArbreS or "")
				end
			end
			if relire then
				local f = K.arc9ArbreAJour
				if f then f(self) end
			end
		end


		self.kvnVu = RealTime()
		if not IsValid(owner) or owner == lp or not self.MirrorVMWM then return vrai(self, flags) end
		if self:ShouldLOD() >= 2 then
			self:DrawModel()
			self.kvnGroupes = nil
			return
		end



		if not self.WModel then self:KillModel() self:SetupModel(true) end
		self:DrawCustomModel(true, nil, nil, flags)
		if owner:GetActiveWeapon() == self then
			local t = RealTime()
			if self.kvnGroupes ~= self.ModelVersion or t >= (self.kvnGroupesT or 0) then
				self.kvnGroupes, self.kvnGroupesT = self.ModelVersion, t + 0.25
				self:DoBodygroups(true)
			end
			self.LastWMDrawn = FrameNumber()
		end
	end)
	note("arc9_armes_autres", true, "groupes des armes des autres 4 fois/s, rien de plus au niveau de detail 2")
end








local function reflets()
	local p = matproxy and matproxy.ProxyList and matproxy.ProxyList.Arc9EnvMapTint
	if not (p and empreinte(origine("EnvMapTint", p.bind), "arc9/client/cl_matproxy.lua", 239, 251)) then
		return note("arc9_reflets", false, "proxy Arc9EnvMapTint different de la version lue")
	end
	local cache = setmetatable({}, { __mode = "k" })
	local tmp = Vector()
	local RealTime, RealFrameTime, Lerp, min = RealTime, RealFrameTime, Lerp, math.min
	local GetLightColor = render.GetLightColor
	local function bind(self, mat, ent)
		if not IsValid(ent) then return end
		local now, c = RealTime(), cache[ent]
		if not c then c = { 0, 0 } cache[ent] = c end
		if now >= c[2] then
			local l = GetLightColor(ent:GetPos())
			c[1] = min(((l.x * 0.2126) + (l.y * 0.7152) + (l.z * 0.0722)) * 2, 1)
			c[2] = now + 0.1
		end
		local t = Lerp(10 * RealFrameTime(), ent.m_Arc9EnvMapTint or 0, c[1])
		if ent.PhongMultSoLowerEnvmapPls then t = t * 0.3 end
		ent.m_Arc9EnvMapTint = t
		local k = Lerp(t, self.min, self.max)
		local col = self.color
		tmp:SetUnpacked(col.x * k, col.y * k, col.z * k)
		mat:SetVector("$envmaptint", tmp)
	end
	p.bind = bind
	local n = 0
	for _, a in pairs(matproxy.ActiveList or {}) do
		if a.name == "Arc9EnvMapTint" then a.bind = bind n = n + 1 end
	end
	note("arc9_reflets", true, "lumiere relevee par arme 10 fois/s (" .. n .. " materiaux actifs)")
end








local function respiration(base)
	local vrai = origine("HoldBreathPP", base.HoldBreathPP)
	if not empreinte(vrai, "arc9_base/sh_sway.lua", 131, 161) then
		return note("arc9_respiration", false, "HoldBreathPP different de la version lue")
	end
	local RealTime = RealTime
	poser("HoldBreathPP", function(self)
		local dt, t = self.dt, RealTime()
		if dt and ((dt.SightAmount or 0) >= 0.05 or (dt.Breath or 100) < 100 or dt.OutOfBreath) then self.kvnPP = t + 0.5 end
		if t > (self.kvnPP or 0) then return end
		return vrai(self)
	end)
	note("arc9_respiration", true, "effet de respiration seulement quand il se voit")
end






local function hudArc9()
	local h = hook.GetTable().HUDShouldDraw
	local vrai = h and h.ARC9_HideHUD
	if not (ARC9 and ARC9.ShouldDrawHUD and (empreinte(vrai, "arc9/client/cl_hud.lua", 9, 13) or (vrai and vrai == K.arc9Hud))) then
		return note("arc9_hud", false, "ARC9_HideHUD different de la version lue")
	end
	local CACHER = { CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudGMod = true }
	local FrameNumber = FrameNumber
	local image, dessine, perso = -1, false, false
	local fn = function(nom)
		if not CACHER[nom] then return end
		local f = FrameNumber()
		if f ~= image then
			image = f
			dessine = ARC9.ShouldDrawHUD() and true or false
			local lp = LocalPlayer()
			local w = IsValid(lp) and lp:GetActiveWeapon()
			perso = (IsValid(w) and w.ARC9 and not w.NotAWeapon and w:GetCustomize()) and true or false
		end
		if not dessine then return end
		if nom == "CHudGMod" then
			if perso then return false end
			return
		end
		return false
	end
	K.arc9Hud = fn
	hook.Add("HUDShouldDraw", "ARC9_HideHUD", fn)
	note("arc9_hud", true, "decision du HUD ARC9 une fois par image")
end










local function filDesMorts()
	local vrai = ARC9NEWKillicondraw
	if not (killicon and empreinte(vrai, "arc9/client/cl_killicons.lua", 9, 78) and ARC9OLDKilliconDraw) then
		return note("arc9_fil_morts", false, "fil des morts ARC9 different de la version lue")
	end
	local ancien = ARC9OLDKilliconDraw
	local armes = {}
	local function arme(nom)
		local v = armes[nom]
		if v == nil then v = weapons.Get(nom) or false armes[nom] = v end
		return v or nil
	end
	local noms, icones, temps = {}, {}, {}
	local logo = Material("arc9/arc9_logo.png", "mips smooth")
	local cvActif = GetConVar("arc9_killfeed_enable")
	local cvDynamique = GetConVar("arc9_killfeed_dynamic")
	local function dessiner(x, y, name, alpha, dontEqualizeHeight)
		if not cvActif:GetBool() then return ancien(x, y, name, alpha, dontEqualizeHeight) end
		local wpn = arme(name)
		if wpn and wpn.ARC9 and wpn.NoDynamicKillIcon then return ancien(x, y, name, alpha, dontEqualizeHeight) end
		if noms[name] == true then
			local w, h = 96, 96
			x = x - (killicon.Render and 25 or 48)
			y = y - (killicon.Render and 25 or 34)
			cam.Start2D()
			local selecticon = icones[name]
			if cvDynamique:GetBool() and (not temps[name] or temps[name] < CurTime()) then
				temps[name] = CurTime() + 5
				icones[name] = nil
			end
			if not selecticon then
				local filename = ARC9.PresetPath .. (wpn and wpn.SaveBase or name) .. "_icon." .. ARC9.PresetIconFormat
				local loadedmat = Material("data/" .. filename, "smooth")
				if not loadedmat or loadedmat:IsError() then
					local found
					if game.SinglePlayer() then
						local probablythegun = LocalPlayer():GetActiveWeapon()
						if IsValid(probablythegun) and probablythegun:GetClass() == name then
							loadedmat = probablythegun:DoIconCapture(true)
							found = true
						end
					end
					if not found then
						for _, v in ipairs(ents.FindByClass(name)) do
							loadedmat = v:DoIconCapture(true)
							break
						end
					end
				end
				loadedmat = loadedmat or Material("data/" .. filename, "smooth")
				icones[name] = loadedmat
				selecticon = loadedmat
			end
			surface.SetDrawColor(255, 255, 255, alpha)
			surface.SetMaterial(selecticon or logo)
			surface.DrawTexturedRectUV(x, y, w, h, 1, 0, 0, 1)
			cam.End2D()
		else
			if noms[name] == nil then
				noms[name] = (wpn and wpn.ARC9) or false
			else
				return ancien(x, y, name, alpha, dontEqualizeHeight)
			end
		end
	end
	killicon.Render, killicon.Draw = dessiner, dessiner
	note("arc9_fil_morts", true, "arme lue une fois par nom, une seule photo par classe")
end












local function rappelsArc9()
	local h = hook.GetTable().HUDPaint
	local vrai = h and h.ARC9_DrawHud
	if not (ARC9 and vrai and vrai == ARC9.DrawHUD and empreinte(vrai, "arc9/client/cl_hud.lua", 581, 1308)) then
		return note("arc9_rappels", false, "ARC9.DrawHUD different de la version lue")
	end
	local dsh
	for i = 1, 250 do
		local n, v = debug.getupvalue(vrai, i)
		if not n then break end
		if n == "DrawSimpleHints" then dsh = v break end
	end
	if not isfunction(dsh) then return note("arc9_rappels", false, "DrawSimpleHints introuvable") end
	local iAlpha, iFade
	for i = 1, 80 do
		local n = debug.getupvalue(dsh, i)
		if not n then break end
		if n == "hint_alpha" then iAlpha = i elseif n == "hidefadetime" then iFade = i end
	end
	if not (iAlpha and iFade) then return note("arc9_rappels", false, "etat des rappels introuvable") end
	local getup, cvHints = debug.getupvalue, GetConVar("arc9_hud_hints")
	local prochain = 0
	hook.Add("HUDPaint", "ARC9_DrawHud", function()
		if ARC9.ShouldDrawHUD() then return vrai() end
		EyeAngles()
		EyePos()
		local lp = LocalPlayer()
		local w = IsValid(lp) and lp:GetActiveWeapon()
		if not (IsValid(w) and w.ARC9) or w.NotAWeapon then return end
		local ct = CurTime()
		local _, alpha = getup(dsh, iAlpha)
		local _, fade = getup(dsh, iFade)
		if (alpha or 0) > 0 or (fade or 0) + 1.5 > ct or ct >= prochain or ARC9.RadialMenuOpen
			or (cvHints and cvHints:GetFloat() == 2) or w:GetInSights() then
			prochain = ct + 0.2
			return dsh()
		end
	end)
	note("arc9_rappels", true, "rappels de touches dessines quand ils se voient, 5 fois/s sinon")
end

















local function effetsArc9()


	K.arc9EffetsTables = K.arc9EffetsTables or {}
	local trouves = K.arc9EffetsTables
	for _, t in ipairs(effects.GetList() or {}) do
		for _, f in ipairs({ t.Init, t.Think, t.Render }) do
			local src = isfunction(f) and debug.getinfo(f, "S").short_src or ""
			for _, nom in ipairs({ "arc9_shelleffect", "arc9_magdropeffect", "arc9_tracer" }) do
				if not trouves[nom] and string.EndsWith(src, "effects/" .. nom .. ".lua") then trouves[nom] = t end
			end
		end
	end
	K.arc9Effets = K.arc9Effets or {}
	local V = K.arc9Effets
	local faits = {}

	local douille = trouves.arc9_shelleffect
	if douille then
		V.douille = V.douille or douille.Think
		if empreinte(V.douille, "effects/arc9_shelleffect.lua", 191, 211) then
			douille.Think = function(self)
				local n = (self.kvnN or 0) + 1
				self.kvnN = n
				if n % 3 == 1 then
					local vel = self:GetVelocity():Length()
					if vel > 20 then self.SpawnTime = CurTime() end
					if vel < 5 and self.VMContext then self.VMContext = false self:SetNoDraw(false) end
				end

				self:StopSound("Default.ScrapeRough")

				if (self.SpawnTime + self.ShellTime) <= CurTime() then
					if not IsValid(self) then return end
					self:SetRenderFX(kRenderFxFadeFast)
					if (self.SpawnTime + self.ShellTime + 0.25) <= CurTime() then
						if not IsValid(self:GetPhysicsObject()) then return end
						self:GetPhysicsObject():EnableMotion(false)
						if (self.SpawnTime + self.ShellTime + 0.5) <= CurTime() then
							self:Remove()
							return
						end
					end
				end
				return true
			end
			faits[#faits + 1] = "douilles"
		end
	end






	if douille then
		V.douilleInit = V.douilleInit or douille.Init
		if empreinte(V.douilleInit, "effects/arc9_shelleffect.lua", 20, 175) then
			local vraiInit = V.douilleInit
			local D2 = 700 * 700





			local D2_PERF, MAX_AUTRES = 450 * 450, 16
			K.douillesAutres = K.douillesAutres or {}
			local autres = K.douillesAutres
			douille.Init = function(self, data)
				if K.douillesProches ~= false then
					local ent = data:GetEntity()
					local owner = IsValid(ent) and ent:GetOwner()
					local moi = LocalPlayer()



					if IsValid(owner) and owner ~= moi and IsValid(moi) then
						local simple = K.perfActif == true and K.arc9AutresSimples ~= false
						if owner:GetPos():DistToSqr(moi:GetPos()) > (simple and D2_PERF or D2) then
							self:Remove()
							return
						end
						if simple then
							local n = 0
							for i = #autres, 1, -1 do
								if IsValid(autres[i]) then n = n + 1 else table.remove(autres, i) end
							end
							if n >= MAX_AUTRES then
								self:Remove()
								return
							end
							autres[#autres + 1] = self
						end
					end
				end
				return vraiInit(self, data)
			end
			faits[#faits + 1] = "douilles lointaines"
		end
	end

	local chargeur = trouves.arc9_magdropeffect
	if chargeur then
		V.chargeur = V.chargeur or chargeur.Think
		if empreinte(V.chargeur, "effects/arc9_magdropeffect.lua", 132, 176) then
			chargeur.Think = function(self)
				local ct = CurTime()
				local n = (self.kvnN or 0) + 1
				self.kvnN = n
				local sonde = not self.AlreadyPlayedSound and (self.NextPhysCheck or 0) < ct
				local vel
				if sonde or n % 3 == 1 then
					vel = self:GetVelocity()
					local vellength = vel:Length()
					if vellength > 20 then self.SpawnTime = ct end
					if vellength < 5 and self.VMContext then self.VMContext = false self:SetNoDraw(false) end
				end

				self:StopSound("Default.ScrapeRough")

				if (self.SpawnTime + self.LifeTime) <= ct then
					if not IsValid(self) then return end
					self:SetRenderFX(kRenderFxFadeFast)
					if (self.SpawnTime + self.LifeTime + 0.25) <= ct then
						if not IsValid(self:GetPhysicsObject()) then return end
						self:GetPhysicsObject():EnableMotion(false)
						if (self.SpawnTime + self.LifeTime + 0.5) <= ct then
							self:Remove()
							return
						end
					end
				end






				local poss
				if sonde then
					self.NextPhysCheck = ct + FrameTime() * 2
					if vel:LengthSqr() < 25 then
						sonde = false
					else
						poss = self:GetPos()
						if K.p6Joueur then
							local qx, qy, qz = K.p6Joueur()
							local dx, dy, dz = poss.x - qx, poss.y - qy, poss.z - qz
							if dx * dx + dy * dy + dz * dz > 2250000 then sonde = false end
						end
					end
				end
				if sonde then
					local tr = util.TraceLine({
						start = poss,
						endpos = poss + (vel * 0.05),
						mask = MASK_PLAYERSOLID,
						filter = LocalPlayer()
					})
					if tr.Hit and tr.HitTexture == "**studio**" then
						tr.HitNormal = tr.Normal * -2
						self:PhysicsCollide(tr)
					end
				end

				return true
			end
			faits[#faits + 1] = "chargeurs"
		end
	end

	local traceur = trouves.arc9_tracer
	if traceur then
		V.traceur = V.traceur or traceur.Render
		local up = {}
		for i = 1, 20 do
			local n, v = debug.getupvalue(V.traceur, i)
			if not n then break end
			up[n] = v
		end
		if empreinte(V.traceur, "effects/arc9_tracer.lua", 73, 102) and up.head and up.tracer and up.smoke and up.smoker and up.smoked
			and isfunction(FindMetaTable("Vector").Unpack) and isfunction(FindMetaTable("Vector").SetUnpacked) then
			local head, tracer, smoke, smoker, smoked = up.head, up.tracer, up.smoke, up.smoker, up.smoked
			local bout, queue, depart = Vector(), Vector(), Vector()
			local col2 = Color(0, 0, 0, 0)
			local vitFrame, vx0, vy0, vz0 = -1, 0, 0, 0
			local sqrt, log, pow, abs, min, Clamp, Lerp = math.sqrt, math.log, math.pow, math.abs, math.min, math.Clamp, Lerp
			traceur.Render = function(self)
				if self.Cancelled or (IsValid(self.Weapon) and self.Weapon.TracerCancelled) then self.Cancelled = true return end
				if not self.Dir then self.Cancelled = true return end
				local maintenant = UnPredictedCurTime()
				local d = (maintenant - self.StartTime) / self.LifeTime
				local d2 = (maintenant - self.StartTime) / self.LifeTime2
				local sx, sy, sz = self.StartPos:Unpack()
				local ex, ey, ez = self.EndPos:Unpack()
				local dx, dy, dz = ex - sx, ey - sy, ez - sz
				local ax, ay, az = sx + d * 0.1 * dx, sy + d * 0.1 * dy, sz + d * 0.1 * dz
				local bx, by, bz = sx + d * dx, sy + d * dy, sz + d * dz
				local ox, oy, oz = EyePos():Unpack()
				local size = self.Size * Clamp(log(((bx - ox) ^ 2 + (by - oy) ^ 2 + (bz - oz) ^ 2) - pow(256, 2)), 0, math.huge)

				local col = self.Color
				col2.r, col2.g, col2.b, col2.a = Lerp(d2, smoker.r, smoked.r), Lerp(d2, smoker.g, smoked.g), Lerp(d2, smoker.b, smoked.b), Lerp(d2, smoker.a, smoked.a)


				local f = FrameNumber()
				if f ~= vitFrame then
					vitFrame = f
					vx0, vy0, vz0 = LocalPlayer():GetVelocity():Unpack()
				end
				local Dx, Dy, Dz = self.Dir:Unpack()
				local speed = self.Speed
				local vx, vy, vz = Dx * speed - vx0, Dy * speed - vy0, Dz * speed - vz0
				local vl = sqrt(vx * vx + vy * vy + vz * vz)
				local fx, fy, fz = EyeAngles():Forward():Unpack()
				local dot = vl > 0 and abs((fx * vx + fy * vy + fz * vz) / vl) or 0
				local headsize = size * dot * 2
				render.SetMaterial(head)
				bout:SetUnpacked(bx, by, bz)
				render.DrawSprite(bout, headsize, headsize, col)

				local lx, ly, lz = bx - ax, by - ay, bz - az
				local long = min(speed / 25, 512, sqrt(lx * lx + ly * ly + lz * lz) - 64)
				queue:SetUnpacked(bx - Dx * long, by - Dy * long, bz - Dz * long)
				render.SetMaterial(tracer)
				render.DrawBeam(bout, queue, size * 0.75, 1, 0, col)

				render.SetMaterial(smoke)
				depart:SetUnpacked(ax, ay, az)
				render.DrawBeam(queue, depart, size * d2, 0, 1, col2)
			end
			faits[#faits + 1] = "traceurs"
		end
	end
	note("arc9_effets", #faits > 0, #faits > 0 and (table.concat(faits, ", ") .. " sans objets jetes a chaque image") or "effets differents de la version lue")
end
















local function memeNoeud(recu, actuel, haut)
	local r = recu and recu.Installed
	local a = actuel and actuel.Installed
	if r ~= a then return false end
	if not r then return true end
	local tn = haut and (recu.ToggleNum or recu.t or 1) or (recu.ToggleNum or 1)
	if (actuel.ToggleNum or 1) ~= tn then return false end
	local atttbl = ARC9.GetAttTable(r)
	if atttbl and atttbl.Attachments then
		local rs, as = recu.SubAttachments or {}, actuel.SubAttachments or {}
		for j in pairs(atttbl.Attachments) do
			if not memeNoeud(rs[j], as[j], false) then return false end
		end
	end
	return true
end



local function indexCoherent(self)
	local ok, l = pcall(self.GetSubSlotList, self)
	if not ok or not istable(l) then return false end
	for _, slot in ipairs(l) do
		if slot.Address == nil or self:LocateSlotFromAddress(slot.Address) ~= slot then return false end
	end
	return true
end


local function arbreIdentique(self, tbl)
	for i, slot in pairs(self.Attachments or {}) do
		local k = tbl[i]

		if not istable(k) or (k.Installed and ARC9.Blacklist[k.Installed]) or not memeNoeud(k, slot, true) then
			return false
		end
	end
	return indexCoherent(self)
end


local function reconstruire(self, tbl)
	self:BuildSubAttachments(tbl)
	self:DoInvalidateCache()
	self:PruneAttachments()
	self:KillModel()
	self:SetupModel(true)
	self:SetupModel(false)
	self:RefreshCustomizeMenu()

	if not self.HasSightsPoseparam then
		if self:LookupPoseParameter("sights") ~= -1 then self.HasSightsPoseparam = true end
		if self:LookupPoseParameter("firemode") ~= -1 then self.HasFiremodePoseparam = true end
	end
end

local function armeRecue(base)
	local vrai = origine("ReceiveWeapon", base.ReceiveWeapon)
	if not empreinte(vrai, "arc9_base/sh_net.lua", 74, 152) then
		return note("arc9_arme_recue", false, "ReceiveWeapon different de la version lue")
	end
	if not (ARC9 and ARC9.GetAttTable and ARC9.Blacklist) then
		return note("arc9_arme_recue", false, "tables d'ARC9 absentes")
	end
	K.arc9ArmesRecues = K.arc9ArmesRecues or { inchangees = 0, reconstruites = 0, les_miennes = 0 }
	local S = K.arc9ArmesRecues
	S.les_miennes = S.les_miennes or 0
	poser("ReceiveWeapon", function(self)










		if self:GetOwner() == LocalPlayer() then
			S.les_miennes = S.les_miennes + 1
			return vrai(self)
		end
		local tbl = {}
		for i in pairs(self.Attachments or {}) do
			tbl[i] = self:ReceiveAttachmentTree()
		end



		if arbreIdentique(self, tbl) then
			S.inchangees = S.inchangees + 1
			return
		end
		S.reconstruites = S.reconstruites + 1
		reconstruire(self, tbl)
	end)
	note("arc9_arme_recue", true, "arme renvoyee identique : plus de reconstruction")
end






















local NW_ARBRE = "kvn_arc9"
K.arc9ArbreAttente = K.arc9ArbreAttente or setmetatable({}, { __mode = "k" })
local attente = K.arc9ArbreAttente

local function aRelire(e)
	if IsValid(e) and e:IsWeapon() then
		attente[e] = true
		e.kvnArbreAttente = true
	end
end




local function lireListe(s, i)
	local m = {}
	local c = string.sub(s, i, i)
	if c == "" or c == ")" then return m, i end
	while true do
		local a, b, k, id = string.find(s, "^([0-9a-z]+)=([0-9a-z]+)", i)
		if not a then return nil end
		local n = { id = tonumber(id, 36) }
		i = b + 1
		c = string.sub(s, i, i)
		if c == "~" then
			local a2, b2, t = string.find(s, "^~([0-9a-z]+)", i)
			if not a2 then return nil end
			n.t = tonumber(t, 36)
			i = b2 + 1
			c = string.sub(s, i, i)
		end
		if c == "(" then
			local sous, j = lireListe(s, i + 1)
			if not sous or string.sub(s, j, j) ~= ")" then return nil end
			n.sous = sous
			i = j + 1
			c = string.sub(s, i, i)
		end
		m[tonumber(k, 36)] = n
		if c == ";" then
			i = i + 1
		elseif c == "" or c == ")" then
			return m, i
		else
			return nil
		end
	end
end

local function arbreDe(n)
	local att = n and ARC9.Attachments_Index[n.id]
	local tree = { Installed = att, SubAttachments = {} }
	if not att then return tree end
	local atttbl = ARC9.GetAttTable(att)
	if not atttbl then return {} end
	if atttbl.ToggleStats then tree.ToggleNum = n.t or 1 end
	if atttbl.Attachments then
		local sous = n.sous or {}
		for j in pairs(atttbl.Attachments) do tree.SubAttachments[j] = arbreDe(sous[j]) end
	end
	return tree
end

local function decoder(self, s)
	if string.sub(s, 1, 1) ~= "#" then return nil end
	local m, j = lireListe(s, 2)
	if not m or j <= #s then return nil end
	local tbl = {}
	for i in pairs(self.Attachments or {}) do tbl[i] = arbreDe(m[i]) end
	return tbl
end
K.arc9DecoderArbre = decoder


local function dire(oui)
	K.arc9ArbreDit = oui
	net.Start("kvn_arc9_arbre")
	net.WriteBool(oui)
	net.SendToServer()
end

local function nonPose(raison)
	K.arc9ArbreActif = false
	if K.arc9ArbreDit and util.NetworkStringToID("kvn_arc9_arbre") ~= 0 then dire(false) end
	return note("arc9_arbre", false, raison)
end

local function horsService(raison)
	if not K.arc9ArbreActif then return end
	nonPose("arrete (le serveur renvoie le message d'ARC9) : " .. tostring(raison))
end




local function arbreAJour(self)
	attente[self] = nil
	self.kvnArbreAttente = nil
	if not K.arc9ArbreActif or not self.ARC9 or self:GetOwner() == LocalPlayer() then return end
	local s = self:GetNW2String(NW_ARBRE, "")
	if s == "" or (s == self.kvnArbreS and self.kvnArbreDe == self.DefaultAttachments) then return end
	local ok, tbl = pcall(decoder, self, s)
	if not ok or not tbl then return horsService(ok and ("texte illisible : " .. s) or tbl) end
	self.kvnArbreS, self.kvnArbreDe = s, self.DefaultAttachments
	local S = K.arc9ArmesRecues
	if arbreIdentique(self, tbl) then
		if S then S.nw2_inchangees = (S.nw2_inchangees or 0) + 1 end
		return
	end
	if S then S.nw2_reconstruites = (S.nw2_reconstruites or 0) + 1 end
	local ok2, err = pcall(reconstruire, self, tbl)
	if not ok2 then horsService(err) end
end
K.arc9ArbreAJour = arbreAJour

local function arbreNW2(base)
	if not (empreinte(base.ReceiveAttachmentTree, "arc9_base/sh_net.lua", 154, 180)
		and empreinte(origine("ReceiveWeapon", base.ReceiveWeapon), "arc9_base/sh_net.lua", 74, 152)) then
		return nonPose("ReceiveWeapon different de la version lue : message d'ARC9 comme avant")
	end
	if not (ARC9 and ARC9.GetAttTable and ARC9.Blacklist and ARC9.Attachments_Index) then
		return nonPose("tables d'ARC9 absentes : message d'ARC9 comme avant")
	end
	for _, m in ipairs({ "BuildSubAttachments", "DoInvalidateCache", "PruneAttachments", "KillModel", "SetupModel",
		"RefreshCustomizeMenu", "GetSubSlotList", "LocateSlotFromAddress" }) do
		if not isfunction(base[m]) then return nonPose(m .. " absent : message d'ARC9 comme avant") end
	end

	if util.NetworkStringToID("kvn_arc9_arbre") == 0 then
		return nonPose("serveur sans l'arbre en variable : message d'ARC9 comme avant")
	end
	hook.Add("EntityNetworkedVarChanged", "kvn_arc9_arbre", function(e, nom)
		if nom == NW_ARBRE then aRelire(e) end
	end)
	hook.Add("NotifyShouldTransmit", "kvn_arc9_arbre", function(e, transmis)
		if transmis then aRelire(e) end
	end)
	hook.Add("NetworkEntityCreated", "kvn_arc9_arbre", function(e) aRelire(e) end)
	local liste = {}
	hook.Add("PreRender", "kvn_arc9_arbre", function()
		if next(attente) == nil then return end
		local n = 0
		for w in pairs(attente) do
			n = n + 1
			liste[n] = w
		end
		for i = 1, n do
			local w = liste[i]
			liste[i] = nil
			if IsValid(w) then arbreAJour(w) else attente[w] = nil end
		end
	end)
	K.arc9ArbreActif = true

	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e:IsWeapon() then aRelire(e) end
	end
	dire(true)
	note("arc9_arbre", true, "arbre des armes des autres lu dans la variable de l'arme, avant son dessin")
end















local function vueArme(base)
	local faits = {}
	local tmp, tmpA, tmpB = Vector(), Vector(), Vector()

	local vraiRAP = origine("RotateAroundPoint", base.RotateAroundPoint)
	if empreinte(vraiRAP, "arc9_base/sh_util.lua", 155, 181) then
		local v = Vector()
		poser("RotateAroundPoint", function(self, pos, ang, point, offset, offset_ang)
			local R, F, U = ang:Right(), ang:Forward(), ang:Up()
			v:SetUnpacked(0, 0, 0)
			tmp:Set(R) tmp:Mul(point.x) v:Add(tmp)
			tmp:Set(F) tmp:Mul(point.y) v:Add(tmp)
			tmp:Set(U) tmp:Mul(point.z) v:Add(tmp)

			local newang = Angle()
			newang:Set(ang)
			newang:RotateAroundAxis(R, offset_ang.p)
			newang:RotateAroundAxis(F, offset_ang.r)
			newang:RotateAroundAxis(U, offset_ang.y)

			local R2, F2, U2 = newang:Right(), newang:Forward(), newang:Up()
			tmp:Set(R2) tmp:Mul(offset.x) v:Add(tmp)
			tmp:Set(F2) tmp:Mul(offset.y) v:Add(tmp)
			tmp:Set(U2) tmp:Mul(offset.z) v:Add(tmp)

			tmp:Set(R2) tmp:Mul(point.x) v:Sub(tmp)
			tmp:Set(F2) tmp:Mul(point.y) v:Sub(tmp)
			tmp:Set(U2) tmp:Mul(point.z) v:Sub(tmp)

			local res = Vector(v)
			res:Add(pos)
			return res, newang
		end)
		faits[#faits + 1] = "rotation"
	end

	local vraiAir = origine("GetMidAirBob", base.GetMidAirBob)
	if empreinte(vraiAir, "arc9_base/cl_sway.lua", 486, 505) then
		poser("GetMidAirBob", function(self, pos, ang)
			if self:GetCustomize() then return pos, ang end
			local v = -self:GetOwner():GetVelocity().z / 200
			v = math.Clamp(v, -1, 1)
			v = Lerp(5 * FrameTime(), self.LastViewModelVerticalVelocity, v)
			self.LastViewModelVerticalVelocity = v
			local d = self.ViewModelNotOnGround
			d = d * Lerp(self:GetSightAmount(), 1, 0.1)
			tmpA:Set(ang:Up()) tmpA:Mul(-v) tmpA:Mul(d) tmpA:Mul(2) tmpA:Mul(math.sin(CurTime() * 0.15))
			local res = Vector(pos)
			res:Add(tmpA)
			return res, ang
		end)
		faits[#faits + 1] = "saut"
	end

	local vraiBob = origine("GetViewModelBob", base.GetViewModelBob)
	local up = {}
	for i = 1, 30 do
		local n, val = debug.getupvalue(vraiBob or print, i)
		if not n then break end
		up[n] = val
	end
	local bobDefaut = up.ArcticBreadDarsuBob
	local style = GetConVar("arc9_vm_bobstyle")
	if empreinte(vraiBob, "arc9_base/cl_sway.lua", 457, 479) and empreinte(bobDefaut, "arc9_base/cl_sway.lua", 313, 386) and style then

		local E = { s = 0, j = 0 }
		for i = 1, 30 do
			local n, val = debug.getupvalue(bobDefaut, i)
			if not n then break end
			if n == "smoothsidemove" and isnumber(val) then E.s = val end
			if n == "smoothjumpmove" and isnumber(val) then E.j = val end
		end
		K.arc9BobEtat = E
		local function darsuBob(self, pos, ang)
			local step = 10
			local mag = 1
			local ts = 0
			if self:GetCustomize() then return pos, ang end

			local owner = self:GetOwner()
			local ft = FrameTime()

			local sharedmult = self:GetIsSprinting() and self:GetProcessedValue("BobSprintMult", true) or self:GetProcessedValue("BobWalkMult", true)
			local velocityangle = owner:GetVelocity()
			local v = velocityangle:Length()
			v = math.Clamp(v, 0, 350)
			self.ViewModelBobVelocity = math.Approach(self.ViewModelBobVelocity, v, ft * 10000)
			local d = math.Clamp(self.ViewModelBobVelocity / 350, 0, 1)
			if owner:OnGround() and owner:GetMoveType() ~= MOVETYPE_NOCLIP then
				self.ViewModelNotOnGround = math.Approach(self.ViewModelNotOnGround, 0, ft / 0.1)
			else
				self.ViewModelNotOnGround = math.Approach(self.ViewModelNotOnGround, 1, ft / 0.1)
			end

			local sightamount = self:GetSightAmount() - ((self.Peeking and not self.PeekingIsSight) and 0.72 or 0.1)

			d = d * Lerp(sightamount, 1, 0.03) * Lerp(ts, 1, 1.5)
			mag = d * 2
			mag = mag * Lerp(ts, 1, 2)
			step = 9.25


			local sidemove = (velocityangle:Dot(owner:EyeAngles():Right()) / owner:GetMaxSpeed()) * 4 * (1.5 - sightamount)
			E.s = Lerp(math.Clamp(ft * 8, 0, 1), E.s, sidemove)

			local crouchmult = 1
			if owner:Crouching() then
				crouchmult = 3.5 + sightamount * 3
				step = 6
			end

			local jumpmove = math.Clamp(math.ease.InExpo(math.Clamp(velocityangle.z, -150, 0) / -150) * 0.5 + math.ease.InExpo(math.Clamp(velocityangle.z, 0, 350) / 350) * -50, -4, 2.5) * 0.5
			E.j = Lerp(math.Clamp(ft * 8, 0, 1), E.j, jumpmove)
			local smoothjumpmove2 = math.Clamp(E.j, -0.3, 0.01) * (1.5 - sightamount) * 2

			if owner.GetSliding then if owner:GetSliding() then mag = 0 step = 5 E.s = 0 end end

			local ct = self.BobCT
			local res = Vector(pos)
			if self:GetIsSprinting() then
				local U = ang:Up()
				tmpB:Set(U) tmpB:Mul(math.sin(ct * step)) tmpB:Mul(0.45) tmpB:Mul((math.sin(ct * 3.515) * 0.2) + 1) tmpB:Mul(mag) tmpB:Mul(sharedmult)
				res:Sub(tmpB)
				local F = ang:Forward()
				tmpB:Set(F) tmpB:Mul(math.sin(ct * step * 0.3)) tmpB:Mul(0.13) tmpB:Mul((math.sin(ct * 2) * ts * 1.25) + 2) tmpB:Mul((math.sin(ct * 0.615) * 0.2) + 2) tmpB:Mul(mag) tmpB:Mul(sharedmult)
				res:Add(tmpB)
				local R = ang:Right()
				tmpB:Set(R) tmpB:Mul(math.sin(ct * step * 0.5) + (math.cos(ct * step * 0.5))) tmpB:Mul(0.55) tmpB:Mul(mag) tmpB:Mul(sharedmult)
				res:Add(tmpB)
				ang:RotateAroundAxis(ang:Forward(), math.sin(ct * step * 0.5) * ((math.sin(ct * 6.151) * 0.2) + 1) * 6 * d * sharedmult + E.s * 1.5)
				ang:RotateAroundAxis(ang:Right(), math.sin(ct * step * 0.12) * ((math.sin(ct * 1.521) * 0.2) + 1) * 1 * d * sharedmult)
				ang:RotateAroundAxis(ang:Up(), math.sin(ct * step * 0.5) * ((math.sin(ct * 1.521) * 0.2) + 1) * 3 * d * sharedmult)
				ang:RotateAroundAxis(ang:Right(), smoothjumpmove2 * 5)
			else
				local U = ang:Up()
				tmpB:Set(U) tmpB:Mul(math.sin(ct * step)) tmpB:Mul(0.1) tmpB:Mul((math.sin(ct * 3.515) * 0.2) + 1.5) tmpB:Mul(mag) tmpB:Mul(crouchmult) tmpB:Mul(sharedmult)
				res:Sub(tmpB)
				tmpB:Set(U) tmpB:Mul(E.s) tmpB:Mul(-0.05)
				res:Sub(tmpB)
				tmpB:Set(U) tmpB:Mul(smoothjumpmove2) tmpB:Mul(0.2)
				res:Sub(tmpB)
				local F = ang:Forward()
				tmpB:Set(F) tmpB:Mul(math.sin(ct * step * 0.3)) tmpB:Mul(0.11) tmpB:Mul((math.sin(ct * 2) * ts * 1.25) + 1) tmpB:Mul((math.sin(ct * 0.615) * 0.2) + 1) tmpB:Mul(mag) tmpB:Mul(sharedmult)
				res:Add(tmpB)
				local R = ang:Right()
				tmpB:Set(R) tmpB:Mul(math.sin(ct * step * 0.5) + (math.cos(ct * step * 0.5))) tmpB:Mul(0.2) tmpB:Mul(mag) tmpB:Mul(sharedmult)
				res:Add(tmpB)
				ang:RotateAroundAxis(ang:Forward(), math.sin(ct * step * 0.5) * ((math.sin(ct * 6.151) * 0.2) + 1) * 5 * d * sharedmult + E.s)
				ang:RotateAroundAxis(ang:Right(), math.sin(ct * step * 0.12) * ((math.sin(ct * 1.521) * 0.2) + 1) * 0.1 * d * sharedmult)
				ang:RotateAroundAxis(ang:Right(), smoothjumpmove2 * 5)
			end

			local steprate = Lerp(d, 1, 2.75)
			steprate = Lerp(self.ViewModelNotOnGround, steprate, 0.75)

			if IsFirstTimePredicted() or game.SinglePlayer() then
				self.BobCT = self.BobCT + (ft * steprate)
			end

			return res, ang
		end
		K.arc9DarsuBob = darsuBob
		poser("GetViewModelBob", function(self, pos, ang)
			if style:GetInt() ~= 0 then return vraiBob(self, pos, ang) end
			self.SwayScale = 0
			self.BobScale = 0
			return darsuBob(self, pos, ang)
		end)
		faits[#faits + 1] = "balancement"
	end

	K.arc9VraiVue = { rap = vraiRAP, air = vraiAir, bob = bobDefaut }
	note("arc9_vue_arme", #faits > 0, #faits > 0 and (table.concat(faits, ", ") .. " sans objets jetes") or "fonctions differentes de la version lue")
end

















local TPIK_MAX, TPIK_DIST = 6, 600
K.arc9TpikProches = K.arc9TpikProches or {}
local proches = K.arc9TpikProches
local vus = setmetatable({}, { __mode = "k" })
local candidats, distances = {}, {}
local prochainTri = 0
local function plusProche(a, b) return distances[a] < distances[b] end

local function trier(t)
	prochainTri = t + 0.2
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local oeil, n, max2 = lp:EyePos(), 0, TPIK_DIST * TPIK_DIST
	for p, vu in pairs(vus) do
		if t - vu < 0.5 and IsValid(p) and p ~= lp and p:Alive() and not p:IsDormant() then
			local w = p:GetActiveWeapon()
			if IsValid(w) and w.ARC9 then
				local d = oeil:DistToSqr(p:GetPos())
				if proches[p] then d = d * 0.7 end
				if d < max2 then
					n = n + 1
					candidats[n], distances[p] = p, d
				end
			end
		end
	end
	for i = #candidats, n + 1, -1 do candidats[i] = nil end
	if n > 1 then table.sort(candidats, plusProche) end
	for p in pairs(proches) do proches[p] = nil end
	for i = 1, math.min(n, TPIK_MAX) do proches[candidats[i]] = true end
	for p in pairs(distances) do distances[p] = nil end
end



function K.Arc9TpikProche(ply)
	if not K.arc9TpikBorne then return false end
	local t = RealTime()
	vus[ply] = t
	if t >= prochainTri then trier(t) end
	return proches[ply] == true
end

local function mainsProches(base)


	local vrai = K.arc9ShouldTPIKVrai or base.ShouldTPIK
	K.arc9ShouldTPIKVrai = vrai
	if not empreinte(vrai, "arc9_base/cl_tpik.lua", 1001, 1037) then

		K.arc9TpikBorne = false
		RunConsoleCommand("arc9_tpik_others", "0")
		return note("arc9_mains_proches", false, "ShouldTPIK different de la version lue : TPIK des autres coupe, comme avant")
	end
	poser("ShouldTPIK", function(self)
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() and owner ~= LocalPlayer() and not proches[owner] then

			local wm = self.WModel and self.WModel[1]
			if self.MirrorVMWM and IsValid(wm) and wm.slottbl and self.WorldModelOffset then
				wm.slottbl.Pos = self.WorldModelOffset.Pos
				wm.slottbl.Ang = self.WorldModelOffset.Ang
			end
			return false
		end
		return vrai(self)
	end)
	K.arc9TpikBorne = true

	if not K.arc9TpikPose then
		K.arc9TpikPose = true
		RunConsoleCommand("arc9_tpik_others", "1")
	end
	note("arc9_mains_proches", true, string.format("mains sur l'arme pour les %d joueurs proches (< %d u) vus a l'ecran", TPIK_MAX, TPIK_DIST))
end



local function appliquer()
	local base = weapons.GetStored("arc9_base")
	if not base then return note("arc9", false, "ARC9 absent") end
	for nom, f in pairs({ tables = tablesSansCopie, armes = armesDesAutres, respiration = respiration, arme_recue = armeRecue, vue_arme = vueArme, mains_proches = mainsProches, arbre = arbreNW2 }) do
		local ok, err = pcall(f, base)
		if not ok then note("arc9_" .. nom, false, "erreur : " .. tostring(err)) end
	end
	for nom, f in pairs({ translucide = passeTranslucide, reflets = reflets, hud = hudArc9, rappels = rappelsArc9, effets = effetsArc9 }) do
		local ok, err = pcall(f)
		if not ok then note("arc9_" .. nom, false, "erreur : " .. tostring(err)) end
	end
end



local function filPlusTard(essai)
	if killicon and killicon.Draw == ARC9NEWKillicondraw then
		local ok, err = pcall(filDesMorts)
		if not ok then note("arc9_fil_morts", false, "erreur : " .. tostring(err)) end
	elseif (essai or 0) < 6 then
		timer.Simple(5, function() filPlusTard((essai or 0) + 1) end)
	end
end

hook.Add("InitPostEntity", "kvn_arc9_client", function()
	timer.Simple(0, appliquer)
	timer.Simple(6, filPlusTard)
end)
if IsValid(LocalPlayer()) then
	appliquer()
	filPlusTard()
end

