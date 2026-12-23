-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81m-caisses-apercu.lua












KAVEN.Caisses = KAVEN.Caisses or {}
local C = KAVEN.Caisses
local G = KAVEN.Gants

local BRAS = "models/weapons/c_arms_citizen.mdl"
local LUMIERES = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.45, 1.35, 1.15), dir = Vector(-0.55, -0.45, -0.7):GetNormalized() },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.25, 0.85, 0.8), dir = Vector(0.75, 0.5, -0.1):GetNormalized() },
}
local SANS_LUMIERE = {}

local function lieu()
	local moi = LocalPlayer()
	local o = IsValid(moi) and moi:EyePos() or Vector(0, 0, 0)
	local tr = util.TraceLine({ start = o, endpos = o + Vector(0, 0, 6000), mask = MASK_SOLID_BRUSHONLY })
	local h = (tr.HitPos.z - o.z) - 150
	if h > 300 then return o + Vector(0, 0, h) end
	return o + Vector(0, 0, 80)
end







local DECALE = Vector(-2.5, 5.2, 1.2)
local MILIEU_D = Vector(-2.25, -24.25, 38.6)
local MAIN_G_VERS_D = Vector(0, -45.4, 0)
local ROULIS = 140
local TAILLE = 14
local HEROS = 270
local CENTRE = -15
local BALANCE = 25
local PERIODE = 10

local function cibleDe(p, b)
	local c = p.kvnCible
	if c and c.b == b then return c end


	c = { b = b, gauche = {}, t = Vector(0, 0, 0) }
	c.IsValid = function() return IsValid(b) end
	c.GetModel = function() return "kvn_apercu_paire|" .. b:GetModel() end
	c.GetPos = function() return b:GetPos() end
	c.LookupBone = function(_, n) return b:LookupBone(n) end
	c.GetBoneMatrix = function(_, i)
		local m = b:GetBoneMatrix(i)
		if c.gauche[i] == nil then c.gauche[i] = string.find(b:GetBoneName(i) or "", "_L_", 1, true) ~= nil end
		if not m or not c.gauche[i] then return m end
		local d = Matrix()
		d:Set(m)
		d:SetTranslation(m:GetTranslation() + c.t)
		return d
	end
	p.kvnCible = c
	return c
end


local function preparer(p)
	if not (G and G.Creer and G.Habiller) then return end
	if not IsValid(p.kvnBras) then
		local b = ClientsideModel(BRAS, RENDERGROUP_OPAQUE)
		if not IsValid(b) then return end
		b:SetNoDraw(true)
		b.kvnR = b:LookupBone("ValveBiped.Bip01_R_Hand")
		b.kvnL = b:LookupBone("ValveBiped.Bip01_L_Hand")
		b.kvnD = b:LookupBone("ValveBiped.Bip01_R_Finger21") or b:LookupBone("ValveBiped.Bip01_R_Finger2")
		p.kvnBras = b
	end
	if not IsValid(p.kvnGant) or p.kvnGant.KvnGant ~= p.kvnId then
		if IsValid(p.kvnGant) then p.kvnGant:Remove() end
		p.kvnGant = G.Creer(p.kvnId)
		if not IsValid(p.kvnGant) then return end
	end
	return p.kvnBras, p.kvnGant
end

local function dessiner(p, w, h)
	local b, g = preparer(p)
	if not b then return end
	local P = p.kvnLieu
	if not P then P = lieu() p.kvnLieu = P end
	local now = RealTime()

	if not p.kvnTire then p.kvnPhase = (p.kvnPhase or 0) + (now - (p.kvnT or now)) end
	p.kvnT = now
	local tour = CENTRE + p.kvnLacet + BALANCE * math.sin(p.kvnPhase * math.pi * 2 / PERIODE)
	local c = cibleDe(p, b)

	local taille = TAILLE
	local dist = taille * 2.4
	local camPos = P + Vector(dist, 0, dist * 0.18)
	local ang = (P - camPos):Angle()
	ang.r = ROULIS






	local a = Angle(0, HEROS, 0)
	a:RotateAroundAxis(ang:Up(), tour)
	local f, d, u = a:Forward(), a:Right(), a:Up()
	local function monde(v) return f * v.x - d * v.y + u * v.z end
	b:SetAngles(a)
	b:SetPos(P - monde(MILIEU_D + DECALE * 0.5))
	b:InvalidateBoneCache()
	b:SetupBones()
	c.t = monde(MAIN_G_VERS_D + DECALE)
	G.Habiller(g, c, P)
	g:InvalidateBoneCache()
	local vfov = 2 * math.atan(taille * 0.5 / dist)
	local fov = math.deg(2 * math.atan(math.tan(vfov / 2) * w / math.max(h, 1)))
	local x, y = p:LocalToScreen(0, 0)
	cam.Start3D(camPos, ang, fov, x, y, w, h, 2, 1000)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(P)
		render.ResetModelLighting(0.34, 0.35, 0.38)
		render.SetModelLighting(BOX_TOP, 1, 0.97, 0.9)
		render.SetModelLighting(BOX_FRONT, 1, 0.95, 0.88)
		render.SetModelLighting(BOX_BACK, 1, 0.95, 0.88)
		render.SetModelLighting(BOX_LEFT, 0.5, 0.53, 0.58)
		render.SetModelLighting(BOX_RIGHT, 0.7, 0.65, 0.6)
		render.SetModelLighting(BOX_BOTTOM, 0.18, 0.18, 0.2)
		render.SetLocalModelLights(LUMIERES)
		g:SetupBones()
		g:DrawModel()
		render.SetLocalModelLights(SANS_LUMIERE)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

local function panneau(page)
	local p = vgui.Create("DPanel", page)
	p:SetPaintBackground(false)
	p:SetMouseInputEnabled(true)
	p.kvnLacet = 0
	p.Paint = function(s, pw, ph)
		local ok, err = pcall(dessiner, s, pw, ph)
		if not ok and not s.kvnErreur then
			s.kvnErreur = true
			ErrorNoHalt("[caisses] apercu 3D : " .. tostring(err) .. "\n")
		end
	end
	p.OnMousePressed = function(s, m)
		if m ~= MOUSE_LEFT then return end
		s.kvnTire = gui.MouseX()
		s:MouseCapture(true)
	end
	p.OnMouseReleased = function(s)
		s.kvnTire = nil
		s.kvnT = RealTime()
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
		if IsValid(s.kvnBras) then s.kvnBras:Remove() end
		if IsValid(s.kvnGant) then s.kvnGant:Remove() end
	end
	return p
end


function C.Vue3D(page, d)
	if not IsValid(page) then return end
	local p = page.kvnVue3D
	local bon = istable(d) and d.visible == true and d.genre == "gant" and isstring(d.id) and G and G.Var and G.Var[d.id] and G.Creer
	if not bon then
		if IsValid(p) then p:SetVisible(false) end
		return
	end
	if not IsValid(p) then
		p = panneau(page)
		page.kvnVue3D = p

		page:RunJavascript("if(window.KavenCaisses&&KavenCaisses.recevoir)KavenCaisses.recevoir('vue3d',{ok:true});")
	end
	if p.kvnId ~= d.id then p.kvnId = d.id p.kvnLacet = 0 p.kvnPhase = 0 p.kvnErreur = nil end
	p:SetPos(math.floor(tonumber(d.x) or 0), math.floor(tonumber(d.y) or 0))
	p:SetSize(math.max(1, math.floor(tonumber(d.w) or 10)), math.max(1, math.floor(tonumber(d.h) or 10)))
	p:SetVisible(true)
end

