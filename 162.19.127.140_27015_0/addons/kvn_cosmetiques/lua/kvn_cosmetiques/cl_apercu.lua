-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_apercu.lua


























local CL = KvnCosm.Client

local SANS = NULL
local GRIS = Vector(0.5, 0.5, 0.5)
local function porte(self) return self.KvnPortes or "" end
KvnCosm.Cales = {
	Alive = function(self) return not self.kvnMort end,
	Armor = function(self) return self.kvnArmure or 100 end,
	GetMaxArmor = function() return 100 end,
	IsBot = function() return false end,
	GetActiveWeapon = function(self) return self.kvnArme or SANS end,
	Crouching = function() return false end,
	GetRenderAngles = function(self) return self:GetAngles() end,
	GetObserverMode = function() return OBS_MODE_NONE end,
	ShouldDrawLocalPlayer = function() return true end,
	IsSpeaking = function() return false end,
	VoiceVolume = function() return 0 end,

	isWanted = function(self)
		if porte(self) ~= "helico" then return false end
		return (CurTime() + (self.kvnDecalage or 0)) % 26 > 14
	end,
	GetPlayerColor = function(self) return self.kvnCouleurVue or GRIS end,
}



local CIV_H = "models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_pm.mdl"
local CIV_H2 = "models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl"
local CIV_F = "models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl"
local CIV_F2 = "models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl"
local COSTUME = "models/player/suits/group1/male_07_open_tie.mdl"
local COSTUME2 = "models/player/suits/group2/male_08_open.mdl"
KvnCosm.ApercuSkins = {
	baignoire     = { CIV_F, Vector(0.13, 0.79, 0.75) },
	helico        = { COSTUME2, Vector(1, 0.82, 0.4) },
	deuxieme_tete = { "models/humans/mafia/male_04.mdl", Vector(0.6, 0.6, 0.6) },
	microondes    = { CIV_H2, Vector(0.85, 0.3, 0.25) },
	gardes        = { "models/humans/mafia/male_07.mdl", Vector(0.2, 0.2, 0.22) },
	collier_or    = { "models/humans/mafia/male_09.mdl", Vector(1, 1, 1) },
	violon        = { "models/humans/mafia/male_06.mdl", Vector(0.25, 0.25, 0.3) },
	ange_demon    = { CIV_F2, Vector(0.9, 0.9, 0.95) },
	bouton_rouge  = { "models/player/mechanic.mdl", Vector(0.9, 0.55, 0.15) },
	hotdog        = { "models/humans/mafia/male_02.mdl", Vector(0.85, 0.2, 0.2) },
	poule         = { "models/player/guard_pack/guard_01.mdl", Vector(0.3, 0.4, 0.7) },
	bebe          = { "models/humans/mafia/male_08.mdl", Vector(0.4, 0.4, 0.45) },
	gants_boxe    = { CIV_H, Vector(0.8, 0.15, 0.15) },
	pq            = { COSTUME, Vector(0.3, 0.35, 0.5) },
}
local SKIN_DEFAUT = { COSTUME, Vector(0.5, 0.5, 0.5) }


local CADRAGES = {
	pied  = { centre = 37, hauteur = 92, dist = 150 },
	buste = { centre = 57, hauteur = 40, dist = 110 },
	large = { centre = 33, hauteur = 96, dist = 160 },
	haut  = { centre = 62, hauteur = 52, dist = 120 },
}
local AUTO = { baignoire = "pied", gardes = "large", pq = "pied", gants_boxe = "pied", helico = "haut", bebe = "buste",
	bouton_rouge = "buste", hotdog = "buste", collier_or = "buste", violon = "buste", ange_demon = "buste",
	microondes = "buste", poule = "buste", deuxieme_tete = "buste" }

local LACETS = { pq = 205, gardes = 20, baignoire = 25 }


local LUMIERES = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.35, 1.25, 1.05), dir = Vector(-0.7, -0.45, -0.55):GetNormalized() },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.2, 0.7, 0.68), dir = Vector(0.85, 0.35, -0.2):GetNormalized() },
}
local SANS_LUMIERE = {}

local function lieuApercu()


	local moi = LocalPlayer()
	local o = IsValid(moi) and moi:EyePos() or Vector(0, 0, 0)
	local tr = util.TraceLine({ start = o, endpos = o + Vector(0, 0, 6000), mask = MASK_SOLID_BRUSHONLY })
	local h = (tr.HitPos.z - o.z) - 150
	if h > 300 then return o + Vector(0, 0, h) end
	return o + Vector(0, 0, 80)
end

local function preparerModele(p)
	local cosm = p.kvnCosm
	local sk = KvnCosm.ApercuSkins[cosm] or SKIN_DEFAUT
	local mdl = p.kvnModeleVoulu or sk[1]
	local md = p.kvnMd
	if not IsValid(md) or md:GetModel() ~= mdl then
		if IsValid(md) then md:Remove() end
		md = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if not IsValid(md) then p.kvnMd = nil return nil end
		md:SetNoDraw(true)
		for nom, f in pairs(KvnCosm.Cales) do md[nom] = f end
		md.KvnMannequin, md.KvnApercu = true, true
		md.kvnDecalage = math.Rand(0, 26)
		md:AddFlags(FL_ONGROUND)
		local q = md:LookupSequence("idle_all_01")
		md:ResetSequence(q >= 0 and q or 0)
		md.kvnDureeRepos = math.max(md:SequenceDuration(q >= 0 and q or 0), 1)
		p.kvnMd = md
	end
	md.KvnPortes = cosm
	md.kvnCouleurVue = p.kvnCouleur or sk[2]
	return md
end

local function dessinerApercu(p, w, h)
	local cosm = p.kvnCosm
	if not cosm then return end
	local md = preparerModele(p)
	if not md then return end
	local c = CADRAGES[p.kvnCadrage] or CADRAGES[AUTO[cosm] or "buste"]
	local P = p.kvnLieu
	if not P then P = lieuApercu() p.kvnLieu = P end
	md.KvnSol = P.z

	local now = RealTime()
	local lacet = p.kvnLacet
	if p.kvnBalance ~= false and not p.kvnTire and now - (p.kvnLache or 0) > 2.5 then
		lacet = lacet + 22 * math.sin((now - (p.kvnT0 or now)) * 0.45)
	end
	md:SetPos(P)
	md:SetAngles(Angle(0, lacet, 0))
	md:SetCycle(((now + md.kvnDecalage) / md.kvnDureeRepos) % 1)
	md:InvalidateBoneCache()

	local camPos = Vector(P.x + c.dist, P.y, P.z + c.centre)
	local vfov = 2 * math.atan(c.hauteur * 0.5 / c.dist)
	local fov = p.kvnFov or math.deg(2 * math.atan(math.tan(vfov / 2) * w / math.max(h, 1)))
	local x, y = p:LocalToScreen(0, 0)
	cam.Start3D(camPos, Angle(0, 180, 0), fov, x, y, w, h, 4, 2000)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(P + Vector(0, 0, 40))
		render.ResetModelLighting(0.3, 0.31, 0.34)
		render.SetModelLighting(BOX_TOP, 0.95, 0.92, 0.85)
		render.SetModelLighting(BOX_FRONT, 0.9, 0.84, 0.74)
		render.SetModelLighting(BOX_BACK, 0.22, 0.5, 0.5)
		render.SetModelLighting(BOX_LEFT, 0.38, 0.42, 0.48)
		render.SetModelLighting(BOX_RIGHT, 0.6, 0.55, 0.48)
		render.SetModelLighting(BOX_BOTTOM, 0.1, 0.1, 0.12)
		render.SetLocalModelLights(LUMIERES)
		md:SetupBones()
		md:DrawModel()
		local def = CL[cosm]
		if def then
			local e = KvnCosm.Etat(md, cosm)
			local ok, err
			if def.dessiner then ok, err = pcall(def.dessiner, md, e)
			elseif def.apercu then ok, err = pcall(def.apercu, md, e) end

			if ok == false and not p.kvnErreur then
				p.kvnErreur = true
				ErrorNoHalt("[cosmetiques] apercu de " .. cosm .. " : " .. tostring(err) .. "\n")
			end
		end
		render.SetLocalModelLights(SANS_LUMIERE)
		render.SuppressEngineLighting(false)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
	cam.End3D()
end

function KvnCosm.Apercu(parent, cosm, x, y, w, h, o)
	o = o or {}
	local p = vgui.Create("DPanel", parent)
	p:SetPos(x or 0, y or 0)
	p:SetSize(w or 300, h or 404)
	p:SetPaintBackground(false)
	p.kvnCosm = cosm
	p.kvnCadrage = o.cadrage ~= "auto" and o.cadrage or nil
	p.kvnModeleVoulu = o.modele
	p.kvnCouleur = o.couleur
	p.kvnFov = o.fov
	p.kvnBalance = o.balance
	p.kvnLacet = o.lacet or LACETS[cosm] or 25
	p.kvnT0 = RealTime()
	p:SetMouseInputEnabled(o.souris ~= false)
	p.Paint = function(s, pw, ph) dessinerApercu(s, pw, ph) end
	function p:SetCosm(id)
		if self.kvnCosm == id then return end
		self.kvnCosm = id
		self.kvnLacet = LACETS[id] or 25
		self.kvnErreur = nil
		if IsValid(self.kvnMd) then self.kvnMd:Remove() end
		self.kvnMd = nil
	end
	function p:SetCadrage(c) self.kvnCadrage = (c ~= "auto") and c or nil end
	function p:SetModele(mdl) self.kvnModeleVoulu = mdl end
	p.OnMousePressed = function(s, b)
		if b ~= MOUSE_LEFT then return end
		s.kvnTire = gui.MouseX()
		s:MouseCapture(true)
	end
	p.OnMouseReleased = function(s)
		if s.kvnTire then s.kvnLache = RealTime() s.kvnT0 = RealTime() end
		s.kvnTire = nil
		s:MouseCapture(false)
	end
	p.Think = function(s)
		if s.kvnTire then
			local mx = gui.MouseX()
			s.kvnLacet = s.kvnLacet + (mx - s.kvnTire) * 0.6
			s.kvnTire = mx
			if not input.IsMouseDown(MOUSE_LEFT) then s:OnMouseReleased(MOUSE_LEFT) end
		end
	end
	p.OnRemove = function(s)
		if IsValid(s.kvnMd) then s.kvnMd:Remove() end
		s.kvnMd = nil
	end
	return p
end


concommand.Add("kvn_cosm_apercu", function(_, _, args)
	local cosm = args[1]
	if not (cosm and KvnCosm.Liste[cosm]) then
		local ids = {}
		for id in pairs(KvnCosm.Liste) do ids[#ids + 1] = id end
		table.sort(ids)
		print("kvn_cosm_apercu <" .. table.concat(ids, "|") .. "> [pied|buste|large|haut|auto]")
		return
	end
	if IsValid(KvnCosm.CadreApercu) then KvnCosm.CadreApercu:Remove() end
	local f = vgui.Create("DFrame")
	KvnCosm.CadreApercu = f
	f:SetSize(340, 470)
	f:Center()
	f:SetTitle(KvnCosm.Liste[cosm].nom)
	f:MakePopup()
	f.Paint = function(_, w, h) draw.RoundedBox(16, 0, 0, w, h, Color(15, 42, 51)) end
	KvnCosm.Apercu(f, cosm, 20, 40, 300, 404, { cadrage = args[2] or "auto" })
end)

