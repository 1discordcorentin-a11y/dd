-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/42-profil.lua












KAVEN = KAVEN or {}
KAVEN.Profil = KAVEN.Profil or {}
local P = KAVEN.Profil
local C = KAVEN.ProfilConfig or {}

local floor, max, min, clamp = math.floor, math.max, math.min, math.Clamp
local PIEDS = 0.845



local function hex(c)
	if not IsColor(c) and not (istable(c) and c.r) then return nil end
	return string.format("#%02X%02X%02X", clamp(c.r, 0, 255), clamp(c.g, 0, 255), clamp(c.b, 0, 255))
end
local function appel(fn, ...)
	if not isfunction(fn) then return nil end
	local ok, r = pcall(fn, ...)
	if ok then return r end
end
local function var(ply, cle) return appel(ply.getDarkRPVar, ply, cle) end



function P.Demander()
	if (P.ProchaineDemande or 0) > RealTime() then return end
	P.ProchaineDemande = RealTime() + 1.2
	net.Start("kvn_profil_demande")
	net.SendToServer()
end

net.Receive("kvn_profil", function()
	local n = net.ReadUInt(16)
	local brut = util.Decompress(net.ReadData(n) or "")
	local t = brut and util.JSONToTable(brut)
	if not istable(t) then return end
	P.Serveur = t
	local F4 = KAVEN.F4
	local frame = F4 and F4.CachedPanel
	if IsValid(frame) then
		P.EnvoyerMiniatures(frame)
		frame.LastPayload = nil
		if frame.Push then frame.Push() end
	end
end)



local cacheDeblocage = {}
local function deblocage(niveau)
	if cacheDeblocage.niveau == niveau then return cacheDeblocage.valeur end
	local mini, noms = nil, {}
	for _, job in pairs(RPExtraTeams or {}) do
		local a, b = tonumber(job.kaven_niveau), tonumber(job.level)
		local requis = a and b and max(a, b) or a or b
		if requis and requis > niveau and not job.kaven_vip then
			if not mini or requis < mini then mini, noms = requis, { job.name } elseif requis == mini then noms[#noms + 1] = job.name end
		end
	end
	table.sort(noms)
	cacheDeblocage = { niveau = niveau, valeur = mini and { level = mini, names = noms } or nil }
	return cacheDeblocage.valeur
end

local function famille()
	local VF = VoidFactions
	local m = VF and VF.PlayerMember
	local f = m and m.faction
	if not istable(f) or not f.name or f.isDefaultFaction then return nil end
	return { name = tostring(f.name), rank = istable(m.rank) and m.rank.name and tostring(m.rank.name) or "", color = hex(f.color) }
end

function P.Payload(joueurF4)
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end
	local s = P.Serveur or {}
	local grade = KAVEN.Roles and appel(KAVEN.Roles.Grade, ply) or {}
	local niveau = tonumber(var(ply, "level")) or 0
	local j = joueurF4 or {}
	local cfgNiv = LevelSystemConfiguration or {}
	return {
		name = ply:Nick(), model = ply:GetModel(),
		job = j.job or team.GetName(ply:Team()), jobColor = hex(team.GetColor(ply:Team())),
		grade = { id = grade.id, name = grade.nom, color = hex(grade.couleur), genre = grade.genre },
		family = famille(),
		playtime = floor((tonumber(appel(ply.sam_get_play_time, ply)) or 0) / 60) * 60,
		firstDay = s.firstDay,
		level = niveau, xp = tonumber(var(ply, "xp")) or 0, xpNext = j.xpNext, maxLevel = tonumber(cfgNiv.MaxLevel) or 99,

		cadre = KAVEN.Niveaux and tonumber(appel(KAVEN.Niveaux.Cadre, ply)) or 0,
		unlock = deblocage(niveau),
		money = tonumber(var(ply, "money")) or 0, bank = s.bank,
		cap = s.cap, stats = s.stats,
	}
end


function P.Brancher()
	local F = KAVEN.F4Data
	if not F or not F.Snapshot or F.Snapshot == F._ProfilSnapshot then return end
	local origine = F.Snapshot
	F._ProfilSnapshot = function(...)
		local payload = origine(...)
		if istable(payload) then
			local ok, profil = pcall(P.Payload, payload.player)
			if ok then payload.profile = profil else ErrorNoHalt("[Profil] " .. tostring(profil) .. "\n") end
		end
		return payload
	end
	F.Snapshot = F._ProfilSnapshot
end
P.Brancher()





function P.EnvoyerMiniatures(frame)
	if not IsValid(frame) or not frame.BrowserReady or not IsValid(frame.HTML) then return end
	local cap = P.Serveur and P.Serveur.cap
	if not istable(cap) or not istable(cap.affaires) or #cap.affaires == 0 then return end
	local KC = KavenCapital
	if not (KC and KC.Ressources) then return end
	frame.KvnMiniatures = frame.KvnMiniatures or {}
	local manquantes = {}
	for _, a in ipairs(cap.affaires) do
		if isstring(a.type) and not frame.KvnMiniatures[a.type] then manquantes[a.type] = true end
	end
	if not next(manquantes) then return end
	local ok, images = pcall(KC.Ressources)
	if not ok or not istable(images) then return end
	local paquet = {}
	for _, img in ipairs(images) do
		local type = isstring(img[1]) and img[1]:match("^lieux/(.-)_mini$")
		if type and manquantes[type] then
			paquet[#paquet + 1] = string.format("%q:%q", type, img[2])
			frame.KvnMiniatures[type] = true
		end
	end
	if #paquet > 0 then frame.HTML:QueueJavascript("window.KavenF4 && KavenF4.thumbs({" .. table.concat(paquet, ",") .. "});") end
end



local mats = {}
local function materiaux()
	if mats.studio then return mats end
	file.CreateDir("kaven_profil")
	for nom, b64 in pairs(KAVEN.ProfilImages or {}) do
		local chemin = "kaven_profil/" .. util.CRC(b64) .. "_" .. nom
		if not file.Exists(chemin, "DATA") then file.Write(chemin, util.Base64Decode(b64)) end
		mats[nom:match("^(.-)%.")] = Material("../data/" .. chemin, "smooth")
	end
	KAVEN.ProfilImages = nil
	return mats
end

surface.CreateFont("KvnProfilPuce", { font = "Kaven Texte Fort", size = 15, weight = 600, extended = true, antialias = true })
surface.CreateFont("KvnProfilPuceTitre", { font = "Kaven Titre", size = 15, weight = 400, extended = true, antialias = true })
surface.CreateFont("KvnProfilAide", { font = "Kaven Texte Moyen", size = 13, weight = 500, extended = true, antialias = true })
local echellePolices
local function polices(k)
	k = math.Round(k * 20) / 20
	if echellePolices == k then return end
	echellePolices = k
	surface.CreateFont("KvnProfilPuce", { font = "Kaven Texte Fort", size = math.Round(15 * k), weight = 600, extended = true, antialias = true })
	surface.CreateFont("KvnProfilPuceTitre", { font = "Kaven Titre", size = math.Round(15 * k), weight = 400, extended = true, antialias = true })
	surface.CreateFont("KvnProfilAide", { font = "Kaven Texte Moyen", size = math.Round(13 * k), weight = 500, extended = true, antialias = true })
end



local RT_TAILLE = 1024
local rtVille, matVille
local function texturesVille()
	if rtVille then return end
	rtVille = GetRenderTargetEx("kvn_profil_ville", RT_TAILLE, RT_TAILLE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGB888)
	matVille = CreateMaterial("kvn_profil_ville_mat", "UnlitGeneric", {
		["$basetexture"] = rtVille:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nolod"] = 1,
	})
end



local demandeVille
local function rendreVille()
	hook.Remove("PreRender", "kvn_profil_ville")
	local d = demandeVille
	demandeVille = nil
	if not d then return end
	texturesVille()
	local w, h = d.w, d.h
	local debut = SysTime()
	render.PushRenderTarget(rtVille, 0, 0, RT_TAILLE, RT_TAILLE)
	render.Clear(8, 26, 32, 255, true, true)
	local ok, err = pcall(render.RenderView, {
		origin = d.pos, angles = d.ang, x = 0, y = 0, w = w, h = h, fov = d.fov, aspectratio = w / h,
		drawhud = false, drawviewmodel = false, dopostprocess = false, drawmonitors = false, bloomtone = false, znear = 6,
	})
	render.PopRenderTarget()
	if not ok then ErrorNoHalt("[Profil] rendu de la ville : " .. tostring(err) .. "\n") return end
	P.DureeVille = (SysTime() - debut) * 1000
	if d.fin then d.fin(w / RT_TAILLE, h / RT_TAILLE) end
end

local function demanderVille(scene, w, h, fin)
	local pos = scene.pos
	local ang = scene.ang
	if not istable(pos) or not istable(ang) then return end

	local k = min(RT_TAILLE / w, RT_TAILLE / h, 2)


	local fov43 = clamp(tonumber(scene.fov) or 90, 30, 120)
	local fov = math.deg(2 * math.atan(math.tan(math.rad(fov43 / 2)) * 0.75 * w / h))
	demandeVille = { pos = Vector(pos[1], pos[2], pos[3]), ang = Angle(ang[1], ang[2], ang[3] or 0),
		fov = fov, w = floor(w * k), h = floor(h * k), fin = fin }
	hook.Add("PreRender", "kvn_profil_ville", rendreVille)
end



local SEQ_REPOS = { "idle_all_01", "pose_standing_02", "idle_all_02", "idle_subtle", "idle" }
local SEQ_SALUT = { "gesture_wave_original", "gesture_salute_original", "gesture_bow_original",
	"gesture_agree_original", "gesture_becon_original", "taunt_cheer_base" }

local function premiereSequence(ent, liste)
	for _, nom in ipairs(liste) do
		local s = ent:LookupSequence(nom)
		if s and s >= 0 then return s end
	end
	return 0
end

local function habiller(ent, ply)
	ent:SetSkin(ply:GetSkin())
	for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
	for i = 0, min(#(ply:GetMaterials() or {}), 31) do
		local m = ply:GetSubMaterial(i)
		if ent:GetSubMaterial(i) ~= m then ent:SetSubMaterial(i, m) end
	end
	ent:SetMaterial(ply:GetMaterial())
end


local function cadrer(ent)
	ent:SetupBones()
	local function os_(nom)
		local b = ent:LookupBone(nom)
		local m = b and ent:GetBoneMatrix(b)
		return m and ent:WorldToLocal(m:GetTranslation())
	end
	local tete = os_("ValveBiped.Bip01_Head1")
	local pg, pd = os_("ValveBiped.Bip01_L_Foot"), os_("ValveBiped.Bip01_R_Foot")
	local haut, bas, provisoire





	if tete and tete.z > 40 and tete.z < 120 then
		haut = tete.z + 9
		bas = min(pg and pg.z or 0, pd and pd.z or 0, 0)
	else
		local mi, ma = ent:GetRenderBounds()
		if ma.z > 40 and ma.z < 120 and mi.z > -20 then haut, bas = ma.z, min(mi.z, 0) else haut, bas = 76, 0 end
		provisoire = true
	end
	ent:SetRenderBounds(Vector(-30, -30, bas - 4), Vector(30, 30, haut + 6))
	return { haut = haut, bas = bas, provisoire = provisoire }
end

local function poserCamera(pnl, w, h)
	local c = pnl.Cadre


	local vertical = 24
	local tv = math.tan(math.rad(vertical / 2))
	local fov = math.deg(2 * math.atan(tv * w / h))
	local hauteur = c.haut - c.bas

	local tete = pnl.Decor and 0.34 or 0.14
	local visible = hauteur / (PIEDS - tete)
	local distance = (visible / 2) / tv
	local centre = c.bas + (PIEDS - 0.5) * visible
	pnl.CamPos = Vector(distance, 0, centre)
	pnl.CamAng = Angle(0, 180, 0)
	pnl.CamFov = fov
end



local SCENE = {}

function SCENE:Init()
	self:SetPaintBackground(false)
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)
	self:SetCursor("sizewe")
	self.Yaw, self.Vitesse = 24, 0
	self.Aide = 1
end

function SCENE:OnRemove()
	if IsValid(self.Ent) then self.Ent:Remove() end
end

function SCENE:Modele(chemin)
	if self.Chemin == chemin and IsValid(self.Ent) then return self.Ent end
	if IsValid(self.Ent) then self.Ent:Remove() end
	self.Chemin = chemin
	if not isstring(chemin) or not util.IsValidModel(chemin) then chemin = "models/player/kleiner.mdl" end
	local ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetIK(false)
	ent:SetPos(vector_origin)
	ent:SetAngles(Angle(0, self.Yaw, 0))
	ent.GetPlayerColor = function() local p = LocalPlayer() return IsValid(p) and p:GetPlayerColor() or Vector(0.13, 0.79, 0.75) end
	self.Repos = premiereSequence(ent, SEQ_REPOS)
	ent:ResetSequence(self.Repos)
	ent:SetCycle(0)
	self.Ent = ent
	self.Cadre = cadrer(ent)
	self.Recadrages, self.Recadrer = 0, 0
	self.Habille = 0
	return ent
end

function SCENE:OnMousePressed(bouton)
	if bouton ~= MOUSE_LEFT then return end
	self.Appui = { x = gui.MouseX(), yaw = self.Yaw, t = RealTime(), bouge = false }
	self.Vitesse = 0
	self:MouseCapture(true)
end

function SCENE:OnMouseReleased(bouton)
	if bouton ~= MOUSE_LEFT or not self.Appui then return end
	self:MouseCapture(false)
	local a = self.Appui
	self.Appui = nil
	if not a.bouge then self:Saluer() end
	self.Aide = min(self.Aide, 0.999)
end

function SCENE:OnMouseWheeled() return true end

function SCENE:Saluer()
	local ent = self.Ent
	if not IsValid(ent) or (self.Geste and RealTime() < self.Geste.fin) then return end
	local choix = {}
	for _, nom in ipairs(SEQ_SALUT) do
		local s = ent:LookupSequence(nom)
		if s and s >= 0 then choix[#choix + 1] = s end
	end
	if #choix == 0 then return end
	local s = choix[math.random(#choix)]
	if #choix > 1 and s == self.DernierGeste then s = choix[(table.KeyFromValue(choix, s) % #choix) + 1] end
	self.DernierGeste = s
	local duree = max(ent:SequenceDuration(s), 0.5)
	self.Geste = { seq = s, debut = RealTime(), fin = RealTime() + duree }
	ent:ResetSequence(s)
end

function SCENE:Think()
	local maintenant = RealTime()
	local dt = min(FrameTime(), 0.05)
	if self.Appui then
		local dx = gui.MouseX() - self.Appui.x
		if math.abs(dx) > 3 then self.Appui.bouge = true end
		local avant = self.Yaw
		self.Yaw = self.Appui.yaw + dx * 0.5
		self.Vitesse = (self.Yaw - avant) / max(dt, 0.001)
	elseif math.abs(self.Vitesse) > 1 then
		self.Yaw = self.Yaw + self.Vitesse * dt
		self.Vitesse = self.Vitesse * math.exp(-5 * dt)
	end
	if self.Aide < 1 then self.Aide = max(0, self.Aide - dt * 1.5) end

	local ent = self.Ent
	if not IsValid(ent) then return end
	ent:SetAngles(Angle(0, self.Yaw, 0))
	local g = self.Geste
	if g then
		if maintenant >= g.fin then
			self.Geste = nil
			ent:ResetSequence(self.Repos)
		else
			ent:SetCycle((maintenant - g.debut) / (g.fin - g.debut))
		end
	end
	if not self.Geste then
		local duree = max(ent:SequenceDuration(self.Repos), 1)
		ent:SetCycle((maintenant / duree) % 1)
	end


	local c = self.Cadre
	if c and c.provisoire and (self.Recadrages or 0) < 20 and maintenant > (self.Recadrer or 0) then
		self.Recadrer = maintenant + 0.2
		self.Recadrages = (self.Recadrages or 0) + 1
		local nouveau = cadrer(ent)
		if not nouveau.provisoire then
			self.Cadre = nouveau
			local w, h = self:GetWide(), self:GetTall()
			if w > 8 and h > 8 then poserCamera(self, w, h) end
		end
	end
	if maintenant > (self.Habille or 0) then
		self.Habille = maintenant + 1
		local ply = LocalPlayer()
		if IsValid(ply) then habiller(ent, ply) end
	end
	if maintenant > (self.Suivi or 0) then
		self.Suivi = maintenant + 0.25
		self:SuivreDecor()
	end
end



function SCENE:SuivreDecor()
	local w, h = self:GetWide(), self:GetTall()
	if w < 8 or h < 8 then return end
	local scene = P.Serveur and P.Serveur.cap and P.Serveur.cap.scene
	scene = istable(scene) and istable(scene.pos) and istable(scene.ang) and scene or nil
	local cle = scene and (tostring(scene.type) .. ":" .. table.concat(scene.pos, ",") .. ":" .. table.concat(scene.ang, ",") .. ":" .. w .. "x" .. h) or nil
	if cle ~= self.DecorCle then
		local avant = self.Decor ~= nil
		self.DecorCle, self.Decor, self.VilleUV = cle, scene, nil
		if avant ~= (scene ~= nil) and self.Cadre then poserCamera(self, w, h) end
		if scene then
			local pnl = self
			demanderVille(scene, w, h, function(u, v) if IsValid(pnl) then pnl.VilleUV = { u, v } pnl.VilleT = RealTime() end end)
		end
	elseif scene and self.VilleT and RealTime() - self.VilleT > 30 then
		self.VilleT = RealTime()
		local pnl = self
		demanderVille(scene, w, h, function(u, v) if IsValid(pnl) then pnl.VilleUV = { u, v } end end)
	end
	local ply = LocalPlayer()
	if IsValid(ply) and ply:GetModel() ~= self.Chemin then
		local ent = self:Modele(ply:GetModel())
		if IsValid(ent) then poserCamera(self, w, h) end
	end
end



local function eclairer()
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(vector_origin)
	render.ResetModelLighting(0.22, 0.26, 0.28)
	render.SetModelLighting(BOX_FRONT, 1.45, 1.36, 1.24)
	render.SetModelLighting(BOX_LEFT, 0.45, 1.15, 1.08)
	render.SetModelLighting(BOX_RIGHT, 0.42, 0.56, 0.68)
	render.SetModelLighting(BOX_TOP, 1.1, 1.12, 1.08)
	render.SetModelLighting(BOX_BOTTOM, 0.05, 0.16, 0.16)
	render.SetModelLighting(BOX_BACK, 0.3, 0.95, 0.9)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end

local matriceMiroir = Matrix()
matriceMiroir:Scale(Vector(1, 1, -1))



local formes = {}
local function forme(r, w, h)
	local cle = r .. ":" .. w .. ":" .. h
	if formes.cle == cle then return formes.poly end

	local poly = {}
	local function arc(cx, cy, debut)
		for i = 0, 8 do
			local a = math.rad(debut + i * 90 / 8)
			poly[#poly + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
		end
	end
	arc(r, r, 180) arc(w - r, r, 270) arc(w - r, h - r, 0) arc(r, h - r, 90)
	formes.cle, formes.poly = cle, poly
	return poly
end

local function arrondi(r, w, h)

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	local poly = forme(r, w, h)
	draw.NoTexture()
	surface.SetDrawColor(0, 0, 0, 1)
	surface.DrawPoly(poly)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end

local couleurAnneau = Color(127, 232, 220, 90)

function SCENE:Dessiner(w, h)
	local ent = self.Ent
	local M = materiaux()
	local k = h / 580
	polices(k)
	local sx, sy = self:LocalToScreen(0, 0)
	local scene = self.Decor

	arrondi(floor(24 * k), w, h)


	surface.SetDrawColor(255, 255, 255, 255)
	if scene and self.VilleUV then

		local t = (math.sin(RealTime() * math.pi / 18) + 1) / 2
		local z = 1 + 0.05 * t
		local u1, v1 = self.VilleUV[1], self.VilleUV[2]
		local du, dv = u1 * (1 - 1 / z) / 2, v1 * (1 - 1 / z) / 2
		surface.SetMaterial(matVille)
		surface.DrawTexturedRectUV(0, 0, w, h, du, dv * 0.6, u1 - du, v1 - dv * 1.4)
		surface.SetMaterial(M.voile)
		surface.DrawTexturedRect(0, 0, w, h)
		surface.SetMaterial(M.lueur)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		surface.SetMaterial(M.studio)
		surface.DrawTexturedRect(0, 0, w, h)
	end

	if not IsValid(ent) or not self.CamPos then
		render.SetStencilEnable(false)
		return
	end


	cam.Start3D(self.CamPos, self.CamAng, self.CamFov, sx, sy, w, h, 5, 4096)
	self.En3D = true
		render.ClearDepth(false)
		eclairer()
		if not scene then

			local decoupe = render.EnableClipping(true)
			render.PushCustomClipPlane(Vector(0, 0, -1), 0)
			ent:EnableMatrix("RenderMultiply", matriceMiroir)
			render.CullMode(MATERIAL_CULLMODE_CW)
			render.SetBlend(0.22)
			ent:SetupBones()
			ent:DrawModel()
			render.CullMode(MATERIAL_CULLMODE_CCW)
			ent:DisableMatrix("RenderMultiply")
			render.PopCustomClipPlane()
			render.EnableClipping(decoupe)
			render.SetBlend(1)
		end
	cam.End3D()
	self.En3D = false


	if not scene then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(M.fondu)
		local y0 = floor(h * (PIEDS - 0.01))
		surface.DrawTexturedRect(0, y0, w, h - y0)
	end
	surface.SetDrawColor(255, 255, 255, scene and 235 or 200)
	surface.SetMaterial(M.ombre)
	local ow, oh = w * 0.52, h * 0.07
	surface.DrawTexturedRect(w / 2 - ow / 2, h * PIEDS - oh / 2, ow, oh)

	cam.Start3D(self.CamPos, self.CamAng, self.CamFov, sx, sy, w, h, 5, 4096)
	self.En3D = true
		render.ClearDepth(false)
		eclairer()


		ent:SetupBones()
		ent:DrawModel()
		render.SuppressEngineLighting(false)


		render.SetColorMaterial()
		local r1, r2, n = 23, 24.6, 40
		local tour = RealTime() * 0.3
		for i = 0, n - 1, 2 do
			local a1, a2 = tour + i / n * math.pi * 2, tour + (i + 1) / n * math.pi * 2
			local c1, s1, c2, s2 = math.cos(a1), math.sin(a1), math.cos(a2), math.sin(a2)
			render.DrawQuad(Vector(c1 * r1, s1 * r1, 0.3), Vector(c1 * r2, s1 * r2, 0.3), Vector(c2 * r2, s2 * r2, 0.3), Vector(c2 * r1, s2 * r1, 0.3), couleurAnneau)
		end
	cam.End3D()
	self.En3D = false


	if scene then
		local titre = "Ton affaire"
		local nom = tostring(scene.name or "")
		surface.SetFont("KvnProfilPuce")
		local tw, th = surface.GetTextSize(nom)
		surface.SetFont("KvnProfilPuceTitre")
		local lw = surface.GetTextSize(titre)
		local px, py, pad = floor(14 * k), floor(14 * k), floor(10 * k)
		local bw, bh = lw + tw + pad * 3 + floor(8 * k), th + floor(12 * k)
		draw.RoundedBox(floor(bh / 2), px, py, bw, bh, Color(10, 29, 36, 215))
		draw.RoundedBox(floor(bh / 2), px + floor(3 * k), py + floor(3 * k), lw + pad * 2, bh - floor(6 * k), Color(255, 209, 102))
		draw.SimpleText(titre, "KvnProfilPuceTitre", px + floor(3 * k) + pad, py + bh / 2, Color(15, 42, 51), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(nom, "KvnProfilPuce", px + floor(3 * k) + lw + pad * 2 + pad, py + bh / 2, Color(244, 247, 243), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	if self.Aide > 0 then
		draw.SimpleText("Glisse pour tourner · clique pour saluer", "KvnProfilAide", w / 2, h - floor(16 * k),
			Color(212, 232, 236, 120 * self.Aide), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	render.SetStencilEnable(false)
end

function SCENE:Paint(w, h)
	local ok, err = pcall(self.Dessiner, self, w, h)
	if ok then return end
	if self.En3D then cam.End3D() self.En3D = false end
	if IsValid(self.Ent) then self.Ent:DisableMatrix("RenderMultiply") end
	render.SetStencilEnable(false)
	render.SuppressEngineLighting(false)
	render.CullMode(MATERIAL_CULLMODE_CCW)
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	if not self.ErreurVue then self.ErreurVue = true ErrorNoHalt("[Profil] scène : " .. tostring(err) .. "\n") end
end

vgui.Register("KvnProfilScene", SCENE, "DPanel")




function P.Placer(frame, rect, place)
	local pnl = frame.KvnScene
	if not IsValid(pnl) then
		pnl = vgui.Create("KvnProfilScene", frame)
		pnl:SetZPos(20)
		frame.KvnScene = pnl
	end
	local x, y, w, h = floor(rect.x), floor(rect.y), math.ceil(rect.w), math.ceil(rect.h)
	place(pnl, x, y, w, h)
	local ply = LocalPlayer()
	local ent = pnl:Modele(IsValid(ply) and ply:GetModel() or rect.model)
	if IsValid(ent) and (pnl.CamW ~= w or pnl.CamH ~= h or pnl.CadreEnt ~= ent) then
		pnl.CamW, pnl.CamH, pnl.CadreEnt = w, h, ent
		poserCamera(pnl, w, h)
	end

	if not pnl:IsVisible() then
		pnl:SetVisible(true)
		P.Demander()
	end
	return pnl
end

function P.Cacher(frame)
	local pnl = frame and frame.KvnScene
	if IsValid(pnl) and pnl:IsVisible() then
		pnl:SetVisible(false)
		if pnl.Appui then pnl.Appui = nil pnl:MouseCapture(false) end
	end
end


timer.Create("kvn_profil_rafraichir", 10, 0, function()
	local F4 = KAVEN.F4
	if F4 and IsValid(F4.Panel) and F4.Panel:IsVisible() then P.Demander() end
end)
hook.Add("InitPostEntity", "kvn_profil", function() timer.Simple(6, P.Demander) end)
if IsValid(LocalPlayer()) then timer.Simple(1, P.Demander) end

concommand.Add("kvn_profil_mesure", function()
	MsgN(string.format("[Profil] dernier rendu de la ville : %.2f ms", P.DureeVille or -1))
end)

