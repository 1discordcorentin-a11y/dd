-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe6_client.lua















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

local VRAI = K.passe6Vrai or {}
K.passe6Vrai = VRAI
local function origine(nom, fn)
	if VRAI[nom] == nil then VRAI[nom] = fn end
	return VRAI[nom]
end













local function modeleMondePlusTard(base)
	local vrai = origine("OwnerChanged", base.OwnerChanged)


	if not (empreinte(vrai, "arc9_base/sh_init.lua", 238, 242) or empreinte(vrai, "arc9_base/sh_init.lua", 223, 227)) then
		return note("p6_arc9_proprietaire", false, "OwnerChanged different de la version lue")
	end
	local f = function(self)
		if self.WModel then self:KillSpecificModel(true) end
	end
	base.OwnerChanged = f
	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() and rawget(e:GetTable(), "OwnerChanged") then e.OwnerChanged = f end
	end
	note("p6_arc9_proprietaire", true, "modele monde construit au premier dessin, pas a chaque changement de proprietaire")
end








local FrameNumber = FrameNumber
local imageJoueur, px, py, pz, ex, ey, ez = -1, 0, 0, 0, 0, 0, 0
local function joueur()
	local f = FrameNumber()
	if f ~= imageJoueur then
		imageJoueur = f
		local lp = LocalPlayer()
		if IsValid(lp) then
			local p = lp:GetPos()
			px, py, pz = p.x, p.y, p.z
			local o = lp:EyePos()
			ex, ey, ez = o.x, o.y, o.z
		end
	end
	return f
end
K.p6Joueur = function() joueur() return px, py, pz, ex, ey, ez end

local positions = setmetatable({}, { __mode = "k" })
local function posFixe(e, f)
	local c = positions[e]
	if not c then c = { 0, 0, 0, 0 } positions[e] = c end
	if f >= c[4] then
		c[4] = f + 20
		local p = e:GetPos()
		c[1], c[2], c[3] = p.x, p.y, p.z
	end
	return c
end


local function d2Pieds(e)
	local f = joueur()
	local c = posFixe(e, f)
	local dx, dy, dz = c[1] - px, c[2] - py, c[3] - pz
	return dx * dx + dy * dy + dz * dz
end

local function d2Oeil(e)
	local f = joueur()
	local c = posFixe(e, f)
	local dx, dy, dz = c[1] - ex, c[2] - ey, c[3] - ez
	return dx * dx + dy * dy + dz * dz
end










local function guichet()
	local G = KvnMairie and KvnMairie.Objets and KvnMairie.Objets.Guichet
	if not (G and isfunction(G.Dessiner)) then return note("p6_guichet", false, "kvn_mairie absent") end
	local vrai = origine("guichet", G.Dessiner)
	if not empreinte(vrai, "kvn_mairie/cl_objets_guichet.lua", 84, 126) then
		return note("p6_guichet", false, "G.Dessiner different de la version lue")
	end
	local up = {}
	for i = 1, 40 do
		local n, v = debug.getupvalue(vrai, i)
		if not n then break end
		up[n] = v
	end
	local banquier, clientProche, enseigne, SEQUENCES = up.banquier, up.clientProche, up.enseigne, up.SEQUENCES
	if not (isfunction(banquier) and isfunction(clientProche) and isfunction(enseigne) and istable(SEQUENCES)) then
		return note("p6_guichet", false, "variables capturees absentes")
	end
	local function procheGarde(ent)
		local t = RealTime()
		if t >= (ent.kvnP6CibleT or 0) then
			ent.kvnP6CibleT = t + 0.1
			ent.kvnP6Cible = clientProche(ent)
		end
		local c = ent.kvnP6Cible
		if c ~= nil and not IsValid(c) then c = nil ent.kvnP6Cible = nil end
		return c
	end
	G.Dessiner = function(ent)
		local b = banquier(ent)
		if not IsValid(b) then ent:DrawModel() return end

		local nom = SEQUENCES[ent.kvnSeq]
		local seq = b:LookupSequence(nom)
		if seq and seq >= 0 then
			if b:GetSequence() ~= seq then b:ResetSequence(seq) end
			local duree = math.max(b:SequenceDuration(seq), 1) * 1.35
			local c = (CurTime() - ent.kvnDebutSeq) / duree
			if c >= 1 then
				ent.kvnDebutSeq = CurTime()
				ent.kvnSeq = ent.kvnSeq % #SEQUENCES + 1
				c = 0
			end
			b:SetCycle(c % 1)
		end
		b:SetPos(ent:GetPos())
		b:SetAngles(ent:GetAngles())

		local cible = procheGarde(ent)
		local ty, tp = 0, 0
		if IsValid(cible) then
			local dir = ent:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)
			local a = dir:Angle()
			ty = math.Clamp(math.NormalizeAngle(a.y), -60, 60)
			tp = math.Clamp(math.NormalizeAngle(a.p), -30, 30)
			b:SetEyeTarget(cible:EyePos())
		else
			ty = math.sin(CurTime() * 0.23) * 12
			b:SetEyeTarget(b:GetPos() + ent:GetForward() * 100 + Vector(0, 0, 64))
		end
		local k = math.min(1, FrameTime() * 3)
		ent.kvnYaw = ent.kvnYaw + (ty - ent.kvnYaw) * k
		ent.kvnPitch = ent.kvnPitch + (tp - ent.kvnPitch) * k
		b:SetPoseParameter("head_yaw", ent.kvnYaw)
		b:SetPoseParameter("head_pitch", ent.kvnPitch)
		b:SetPoseParameter("aim_yaw", ent.kvnYaw * 0.25)
		b:InvalidateBoneCache()
		b:SetupBones()
		b:DrawModel()
		if EyePos():DistToSqr(ent:GetPos()) < 900 * 900 then enseigne(ent, cible == LocalPlayer()) end
	end
	note("p6_guichet", true, "client le plus proche cherche 10 fois par seconde au lieu de chaque image")
end










local CASINO = {

	{ "pcasino_slot_machine", "Draw", 25000, true, 32, 70 },
	{ "pcasino_wheel_slot_machine", "Draw", 25000, true, 24, 72 },
	{ "pcasino_roulette_table", "Draw", 25000, true, 30, 125 },
	{ "pcasino_npc", "Draw", 200000, true, 26, 57 },
	{ "pcasino_prize_plinth", "Draw", 1000000, true, 40, 49 },
	{ "pcasino_sign_interior_standing", "Draw", 1000000, true, 7, 33 },
	{ "pcasino_sign_interior_wall", "Draw", 1000000, true, 6, 26 },
	{ "pcasino_sign_plaque", "Draw", 1000000, true, 47, 56 },
	{ "pcasino_sign_stand", "Draw", 1000000, true, 70, 79 },
	{ "pcasino_blackjack_panel", "DrawTranslucent", 25000, false, 18, 175 },
	{ "pcasino_blackjack_table", "DrawTranslucent", 25000, false, 49, 110 },
	{ "pcasino_mystery_wheel", "DrawTranslucent", 1000000, false, 30, 95 },


	{ "pcasino_roulette_table", "Think", 25000, false, 138, 183 },
}



local function relancerLointaines()
	local L = K.lointaines
	if not (L and L.Installer and L.n and L.n > 0) then return end
	local avant = L.n
	pcall(L.Installer)
	L.n = avant + (L.n or 0)
end

local function casino()
	local L = K.lointaines
	local n, refus = 0, {}
	for _, c in ipairs(CASINO) do
		local classe, methode, R2, modele, debut, fin = c[1], c[2], c[3], c[4], c[5], c[6]
		local s = scripted_ents.GetStored(classe)
		local t = s and s.t
		local actuel = t and rawget(t, methode)

		local orig = actuel and L and L.versOrigine and L.versOrigine[actuel] or actuel
		orig = origine("casino_" .. classe .. "_" .. methode, orig)
		if not empreinte(orig, "entities/" .. classe .. "/cl_init.lua", debut, fin) then
			refus[#refus + 1] = classe
		else
			local w
			if modele then
				w = function(self, ...)
					if d2Pieds(self) > R2 then self:DrawModel() return end
					return orig(self, ...)
				end
			else
				w = function(self, ...)
					if d2Pieds(self) > R2 then return end
					return orig(self, ...)
				end
			end
			t[methode] = w
			for _, e in ipairs(ents.FindByClass(classe)) do
				local et = e:GetTable()
				if et then
					local f = rawget(et, methode)
					if f == orig or f == actuel then et[methode] = w end
				end
			end
			n = n + 1
		end
	end

	relancerLointaines()
	note("p6_casino", n > 0, n .. " dessins du casino sans objet jete" .. (#refus > 0 and (" ; differents de la version lue : " .. table.concat(refus, ", ")) or ""))
end







local function armoire()
	local s = scripted_ents.GetStored("bodyman_closet")
	local t = s and s.t
	if not t then return note("p6_armoire", false, "Bodygroupr absent") end
	local L = K.lointaines
	local actuel = rawget(t, "Draw")
	local orig = origine("armoire", actuel and L and L.versOrigine and L.versOrigine[actuel] or actuel)
	if not empreinte(orig, "entities/bodyman_closet/cl_init.lua", 17, 55) then
		return note("p6_armoire", false, "Draw different de la version lue")
	end
	local w = function(self, ...)
		local max = BODYMAN and BODYMAN.ClosetViewDistance

		if max and d2Oeil(self) > max * max then self:DrawModel() return end
		return orig(self, ...)
	end
	t.Draw = w
	for _, e in ipairs(ents.FindByClass("bodyman_closet")) do
		local et = e:GetTable()
		local f = et and rawget(et, "Draw")
		if f == orig or f == actuel then et.Draw = w end
	end
	relancerLointaines()
	note("p6_armoire", true, "texte calcule seulement a portee de vue")
end












local function chaufferMenuQ()
	local m = g_SpawnMenu
	if not IsValid(m) or m:IsVisible() then return end
	m:SetAlpha(0)
	m:SetVisible(true)
	timer.Simple(1, function()
		if IsValid(m) and m:GetAlpha() == 0 then
			m:SetVisible(false)
			m:SetAlpha(255)
		end
	end)
	note("p6_chauffe_menuq", true, "menu Q mis en page a l'arrivee")
end

local function chaufferTelephone()
	local Mo = KvnTel and KvnTel.Modele
	if not (Mo and isfunction(Mo.Dessiner)) then return note("p6_chauffe_tel", false, "kvn_telephone absent") end
	local rt = GetRenderTargetEx("kvn_p6_chauffe", 64, 64, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_BGRA8888)
	local ok, err
	render.PushRenderTarget(rt)
	cam.Start3D(Vector(-30, 0, 0), Angle(0, 0, 0), 60, 0, 0, 64, 64, 1, 200)
		local mat = Matrix()
		ok, err = pcall(Mo.Dessiner, mat, {})
	cam.End3D()
	render.PopRenderTarget()
	note("p6_chauffe_tel", ok, ok and "telephone construit a l'arrivee" or ("erreur : " .. tostring(err)))
end


local function chaufferPlusTard()
	timer.Simple(12, function() pcall(chaufferMenuQ) end)
	timer.Simple(18, function()
		hook.Add("PostRender", "kvn_p6_chauffe_tel", function()
			hook.Remove("PostRender", "kvn_p6_chauffe_tel")
			local okc, e = pcall(chaufferTelephone)
			if not okc then note("p6_chauffe_tel", false, "erreur : " .. tostring(e)) end
		end)
	end)
end



local function appliquer()
	local base = weapons.GetStored("arc9_base")
	if base then
		local ok, err = pcall(modeleMondePlusTard, base)
		if not ok then note("p6_arc9_proprietaire", false, "erreur : " .. tostring(err)) end
	else
		note("p6_arc9_proprietaire", false, "ARC9 absent")
	end
	for nom, f in pairs({ p6_guichet = guichet, p6_casino = casino, p6_armoire = armoire }) do
		local ok, err = pcall(f)
		if not ok then note(nom, false, "erreur : " .. tostring(err)) end
	end
end

hook.Add("InitPostEntity", "kvn_passe6_client", function()
	timer.Simple(0, appliquer)
	chaufferPlusTard()
end)
if IsValid(LocalPlayer()) then appliquer() end

