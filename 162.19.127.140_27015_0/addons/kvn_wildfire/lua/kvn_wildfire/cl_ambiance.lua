-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_ambiance.lua












local W = KvnWildfire
local C = W.Config

local A = W.Ambiance or {}
W.Ambiance = A


function A.Niveau()
	local p = W.Phase()
	if p == W.RIEN then return 0 end
	if p == W.APPROCHE then return W.Approche() end
	if p == W.PREPARATION or p == W.RESULTATS then return 1 end
	return 1.2
end



A.Ciel = { zenith = { 18, 8, 10 }, milieu = { 78, 22, 14 }, horizon = { 236, 96, 34 }, bas = { 30, 10, 8 } }
A.Brouillard = { couleur = { 58, 20, 10 }, debut = 200, fin = 5200, densite = 0.72 }
A.Etalon = { addr = 0.03, mulr = 0.16, mulg = 0.03, couleur = 0.78, contraste = 1.12, lumiere = -0.06 }


A.Teinte = { 236, 150, 118 }
A.Voile = { 14, 4, 2, 190 }



local cielMat = CreateMaterial("kvn_wf_ciel", "UnlitGeneric", {
	["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1, ["$translucent"] = 1,
})
local cielMesh
local function couleurCiel(e)
	local c = A.Ciel
	local function mix(a, b, t) return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t end
	if e < 0 then return mix(c.horizon, c.bas, math.min(1, -e * 4)) end
	if e < 0.25 then return mix(c.horizon, c.milieu, (e / 0.25) ^ 0.7) end
	return mix(c.milieu, c.zenith, math.min(1, (e - 0.25) / 0.55))
end
local function construireCiel()
	if cielMesh then return end
	local R, NL, NH = 1000, 32, 16
	local tri = {}
	local function sommet(i, j)
		local lon = i / NL * math.pi * 2
		local lat = (j / NH - 0.5) * math.pi
		local v = Vector(math.cos(lat) * math.cos(lon), math.cos(lat) * math.sin(lon), math.sin(lat)) * R
		local r, g, b = couleurCiel(math.sin(lat))
		return { pos = v, r = r, g = g, b = b }
	end
	for i = 0, NL - 1 do
		for j = 0, NH - 1 do
			local a, b, c, d = sommet(i, j), sommet(i + 1, j), sommet(i + 1, j + 1), sommet(i, j + 1)
			tri[#tri + 1] = a tri[#tri + 1] = b tri[#tri + 1] = c
			tri[#tri + 1] = a tri[#tri + 1] = c tri[#tri + 1] = d
		end
	end
	cielMesh = Mesh()
	mesh.Begin(cielMesh, MATERIAL_TRIANGLES, #tri / 3)
	for _, v in ipairs(tri) do
		mesh.Position(v.pos) mesh.Color(v.r, v.g, v.b, 255) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
	end
	mesh.End()
end


local FUMEES = {}
for i = 1, 8 do FUMEES[i] = Material(string.format("particle/smokesprites_%04d", i)) end
local LUEUR = Material("sprites/light_glow02_add")
local COLONNES = {}
do
	local rnd = 2711
	local function h() rnd = (rnd * 1103515245 + 12345) % 2147483648 return rnd / 2147483648 end
	for i = 1, 9 do
		COLONNES[i] = { lon = h() * math.pi * 2, larg = 90 + h() * 80, vit = 0.6 + h() * 0.8, ph = h() * 10 }
	end
end





local pris = {}
local function prendre()
	if next(pris) then return end
	for _, ev in ipairs({ "PostDraw2DSkyBox", "SetupWorldFog", "SetupSkyboxFog" }) do
		local f = (hook.GetTable()[ev] or {}).kvn_ciel
		if f then pris[ev] = f hook.Remove(ev, "kvn_ciel") end
	end
end
local function rendre()
	for ev, f in pairs(pris) do hook.Add(ev, "kvn_ciel", f) end
	pris = {}
end
timer.Create("kvn_wildfire_ciel_kaven", 1, 0, function()
	if A.Niveau() > 0 then prendre() else rendre() end
end)



local MATRICE = Matrix()
hook.Add("PostDraw2DSkyBox", "kvn_wildfire_ciel", function()
	local n = A.Niveau()
	if n <= 0 then return end

	if pris.PostDraw2DSkyBox then pris.PostDraw2DSkyBox() end
	local t = CurTime()
	local o = render.GetViewSetup().origin
	render.OverrideDepthEnable(true, false)

	local couvre = math.Clamp((n - 0.5) / 0.45, 0, 1)
	if couvre > 0 then
		construireCiel()
		cielMat:SetFloat("$alpha", couvre)
		render.SetMaterial(cielMat)
		MATRICE:SetTranslation(o)
		cam.PushModelMatrix(MATRICE)
		cielMesh:Draw()
		cam.PopModelMatrix()
	end

	local haut = 0.35 + 0.65 * math.min(1, n)
	local a = 220 * math.min(1, 0.5 + n)
	for i, c in ipairs(COLONNES) do
		local dir = Vector(math.cos(c.lon), math.sin(c.lon), 0)
		render.SetMaterial(LUEUR)
		render.DrawSprite(o + dir * 950 + Vector(0, 0, 14), c.larg * 2.8, c.larg * 1.2, Color(255, 120, 40, 150 * math.min(1, 0.35 + n)))
		for k = 0, 6 do
			render.SetMaterial(FUMEES[(i + k) % #FUMEES + 1])
			local e = (k / 6) * 0.6 * haut
			local lat = e + 0.015 * math.sin(t * 0.05 * c.vit + c.ph + k)
			local lon = c.lon + 0.03 * k * math.sin(c.ph)
			local d = Vector(math.cos(lon), math.sin(lon), 0)
			local p = o + (d * math.cos(lat) + Vector(0, 0, math.sin(lat))) * 950
			local s = c.larg * (0.9 + k * 0.45)
			local feu = math.max(0, 1 - k / 2)
			render.DrawSprite(p, s, s, Color(56 + 100 * feu, 46 + 30 * feu, 44, a * (1 - k / 9)))
		end
	end
	render.OverrideDepthEnable(false)
end)




local function brouillard(echelle, ev)
	local n = A.Niveau()

	if n < 0.35 then
		local f = pris[ev or "SetupWorldFog"]
		if f then return f(echelle) end
		return
	end
	local f = math.Clamp((n - 0.35) / 0.65, 0, 1.2)
	local B = A.Brouillard
	echelle = echelle or 1
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(B.debut * echelle)
	render.FogEnd((B.fin + (1 - math.min(f, 1)) * 9000) * echelle)
	render.FogMaxDensity(B.densite * math.min(f, 1))
	render.FogColor(B.couleur[1], B.couleur[2], B.couleur[3])
	return true
end
hook.Add("SetupWorldFog", "kvn_wildfire", function() return brouillard(1, "SetupWorldFog") end)
hook.Add("SetupSkyboxFog", "kvn_wildfire", function(e) return brouillard(e, "SetupSkyboxFog") end)

local etalon = {}
local GRAD_H, GRAD_B = Material("vgui/gradient-u"), Material("vgui/gradient-d")
local GRAD_G, GRAD_D = Material("vgui/gradient-l"), Material("vgui/gradient-r")
hook.Add("RenderScreenspaceEffects", "kvn_wildfire", function()
	local n = A.Niveau()
	if n <= 0.1 then return end
	local f = math.min(1.2, n)
	local E = A.Etalon
	etalon["$pp_colour_addr"] = E.addr * f
	etalon["$pp_colour_addg"] = 0
	etalon["$pp_colour_addb"] = 0
	etalon["$pp_colour_brightness"] = E.lumiere * f
	etalon["$pp_colour_contrast"] = 1 + (E.contraste - 1) * f
	etalon["$pp_colour_colour"] = 1 + (E.couleur - 1) * f
	etalon["$pp_colour_mulr"] = E.mulr * f
	etalon["$pp_colour_mulg"] = E.mulg * f
	etalon["$pp_colour_mulb"] = 0
	DrawColorModify(etalon)

	local k = math.Clamp((n - 0.3) / 0.9, 0, 1)
	if k > 0 then
		local w, h = ScrW(), ScrH()
		local T, V = A.Teinte, A.Voile
		cam.Start2D()
		render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
		surface.SetDrawColor(255 + (T[1] - 255) * k, 255 + (T[2] - 255) * k, 255 + (T[3] - 255) * k, 255)
		surface.DrawRect(0, 0, w, h)
		render.OverrideBlend(false)
		surface.SetDrawColor(V[1], V[2], V[3], V[4] * k)
		surface.SetMaterial(GRAD_H) surface.DrawTexturedRect(0, 0, w, h * 0.3)
		surface.SetMaterial(GRAD_B) surface.DrawTexturedRect(0, h * 0.72, w, h * 0.28)
		surface.SetDrawColor(V[1], V[2], V[3], V[4] * 0.85 * k)
		surface.SetMaterial(GRAD_G) surface.DrawTexturedRect(0, 0, w * 0.24, h)
		surface.SetMaterial(GRAD_D) surface.DrawTexturedRect(w * 0.76, 0, w * 0.24, h)
		cam.End2D()
	end

	local me = LocalPlayer()

	if W.Combat() and IsValid(me) and me:Alive() and W.Joue(me) and me:GetObserverMode() == OBS_MODE_NONE then
		local d = W.Profondeur(me:GetPos())
		if d and d > -600 then
			local k = math.Clamp((d + 600) / 900, 0, 1)
			A.BordsChauds(k)
		end
	end
end)



function A.BordsChauds(k)
	local w, h = ScrW(), ScrH()
	local pulse = 0.85 + 0.15 * math.sin(CurTime() * 6)
	local bord, flammes = W.Mat and W.Mat("bord_chaleur"), W.Mat and W.Mat("flammes_bord_bas")
	cam.Start2D()
	if bord then
		surface.SetMaterial(bord)
		surface.SetDrawColor(255, 90, 31, 235 * k * pulse)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		surface.SetDrawColor(255, 80, 20, 200 * k * pulse)
		surface.SetMaterial(GRAD_H) surface.DrawTexturedRect(0, 0, w, h * 0.28)
		surface.SetMaterial(GRAD_B) surface.DrawTexturedRect(0, h * 0.72, w, h * 0.28)
		surface.SetMaterial(GRAD_G) surface.DrawTexturedRect(0, 0, w * 0.22, h)
		surface.SetMaterial(GRAD_D) surface.DrawTexturedRect(w * 0.78, 0, w * 0.22, h)
	end
	if flammes and k > 0.25 then


		local fh = h * (0.12 + 0.12 * k)
		local fw = fh * 8
		local dx = (CurTime() * 40) % fw
		surface.SetMaterial(flammes)
		surface.SetDrawColor(255, 255, 255, 255 * math.min(1, (k - 0.25) * 2))
		for x = -dx, w, fw do surface.DrawTexturedRect(x, h - fh * 0.82, fw, fh) end
	end
	cam.End2D()
end





local emetteur
local prochaine = 0
local CENDRES_JEU = { "effects/fleck_cement1", "effects/fleck_cement2" }
local function cendre() local m = W.Mat and W.Mat("cendre_" .. math.random(1, 3)) return m or CENDRES_JEU[math.random(1, 2)] end
local function braise() local m = W.Mat and W.Mat("braise_" .. math.random(1, 4)) return m or "sprites/light_glow02_add" end
hook.Add("Think", "kvn_wildfire_cendres", function()
	local n = A.Niveau()
	if n < 0.83 then
		if IsValid(emetteur) then emetteur:Finish() end
		emetteur = nil
		return
	end
	local t = CurTime()
	if t < prochaine then return end
	local par = W.Combat() and 0.045 or 0.08
	prochaine = t + par

	if not IsValid(emetteur) then emetteur = ParticleEmitter(EyePos(), false) end
	if not IsValid(emetteur) then return end
	local oeil = EyePos()
	emetteur:SetPos(oeil)

	local p = emetteur:Add(cendre(), oeil + Vector(math.Rand(-700, 700), math.Rand(-700, 700), math.Rand(250, 450)))
	if p then
		p:SetVelocity(Vector(math.Rand(-25, 25), math.Rand(-25, 25), math.Rand(-60, -35)))
		p:SetDieTime(8)
		p:SetStartAlpha(200) p:SetEndAlpha(0)
		p:SetStartSize(math.Rand(1.5, 3)) p:SetEndSize(1)
		p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-2, 2))
		p:SetColor(90, 80, 76)
		p:SetAirResistance(20)
		p:SetCollide(false)
	end

	if W.Combat() then
		local b = emetteur:Add(braise(), oeil + Vector(math.Rand(-600, 600), math.Rand(-600, 600), math.Rand(-120, 40)))
		if b then
			b:SetVelocity(Vector(math.Rand(-30, 30), math.Rand(-30, 30), math.Rand(40, 90)))
			b:SetDieTime(4)
			b:SetStartAlpha(255) b:SetEndAlpha(0)
			b:SetStartSize(math.Rand(3, 6)) b:SetEndSize(0)
			b:SetColor(255, math.random(110, 170), 40)
			b:SetAirResistance(10)
		end
	end
end)







local function flammes(nom, src)
	return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = src, ["$additive"] = 1, ["$nocull"] = 1,
		["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })
end
local FLAMMES = flammes("kvn_wf_flammes1", "effects/fire_cloud1")
local FLAMMES2 = flammes("kvn_wf_flammes2", "effects/fire_cloud2")
local murDA
function A.MurDA()
	if murDA ~= nil then return murDA or nil end
	local f = W.Mat and W.Mat("flammes_bas")
	if not f or not f:GetTexture("$basetexture") then return nil end
	murDA = CreateMaterial("kvn_wf_mur_da", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = 1, ["$nocull"] = 1,
		["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	murDA:SetTexture("$basetexture", f:GetTexture("$basetexture"))
	return murDA
end
local SEGMENTS = 360
local HAUT = 1600
local son



local RIDEAU = CreateMaterial("kvn_wf_rideau", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$translucent"] = 1,
	["$nocull"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
local COS, SIN = {}, {}
for i = 0, SEGMENTS do COS[i], SIN[i] = math.cos(i / SEGMENTS * math.pi * 2), math.sin(i / SEGMENTS * math.pi * 2) end
local VR = Vector()
local function rideau(c, r, base, oeil)
	render.SetMaterial(RIDEAU)
	local bas, haut = base, base + 2600
	mesh.Begin(MATERIAL_QUADS, SEGMENTS)
	for i = 0, SEGMENTS - 1 do
		local x1, y1 = c.x + COS[i] * r, c.y + SIN[i] * r
		local x2, y2 = c.x + COS[i + 1] * r, c.y + SIN[i + 1] * r

		local mx, my = (x1 + x2) / 2 - oeil.x, (y1 + y2) / 2 - oeil.y
		local f = math.Clamp((math.sqrt(mx * mx + my * my) - 2500) / 4000, 0, 0.5)
		local ah, ab = 70 * f, 165 * f
		VR:SetUnpacked(x1, y1, haut) mesh.Position(VR) mesh.Color(190, 34, 8, ah) mesh.AdvanceVertex()
		VR:SetUnpacked(x2, y2, haut) mesh.Position(VR) mesh.Color(190, 34, 8, ah) mesh.AdvanceVertex()
		VR:SetUnpacked(x2, y2, bas) mesh.Position(VR) mesh.Color(210, 40, 8, ab) mesh.AdvanceVertex()
		VR:SetUnpacked(x1, y1, bas) mesh.Position(VR) mesh.Color(210, 40, 8, ab) mesh.AdvanceVertex()
	end
	mesh.End()
end
hook.Add("HUDPaintBackground", "kvn_wildfire_dehors", function()
	if not W.Combat() then return end
	local me = LocalPlayer()
	if not IsValid(me) or (W.Phase() ~= W.FEU and not W.Joue(me)) then return end
	if not (W.DansLeFeu and W.DansLeFeu(EyePos())) then return end
	surface.SetDrawColor(170, 28, 6, 70 + 22 * math.sin(CurTime() * 3))
	surface.DrawRect(0, 0, ScrW(), ScrH())
end)
local COUL_F = Color(255, 150, 70, 210)

local SOL, tracesImage, imageT = {}, 0, 0
local function solDuMur(i, c, r, oeil, finale)
	if finale then return C.Arene.centre.z end
	local s = SOL[i]
	if s and math.abs(s.r - r) < 80 then return s.z end
	local fc = FrameNumber()
	if fc ~= imageT then imageT, tracesImage = fc, 0 end
	if tracesImage >= 10 then return s and s.z or (C.Centre.z) end
	tracesImage = tracesImage + 1
	local a = i * (math.pi * 2) / SEGMENTS
	local x, y = c.x + math.cos(a) * r, c.y + math.sin(a) * r
	local tr = util.TraceLine({ start = Vector(x, y, oeil.z + 400), endpos = Vector(x, y, oeil.z - 3000), mask = MASK_SOLID_BRUSHONLY })
	local z = (tr.Hit and not tr.StartSolid) and tr.HitPos.z or C.Centre.z
	SOL[i] = { r = r, z = z }
	return z
end


local emMur, accF, accS = nil, 0, 0
hook.Add("Think", "kvn_wildfire_mur_vie", function()
	if not W.Combat() then return end
	local c, r = W.Cercle()
	if not c or r <= 0 then return end
	local oeil = EyePos()
	local dx, dy = oeil.x - c.x, oeil.y - c.y
	local dc = math.sqrt(dx * dx + dy * dy)
	if math.abs(dc - r) > 2200 then return end
	if not IsValid(emMur) then emMur = ParticleEmitter(oeil, false) end
	if not IsValid(emMur) then return end
	local ft = FrameTime()
	accF, accS = accF + ft * 30, accS + ft * 6
	local a0 = math.atan2(dy, dx)
	local span = math.min(math.pi, 1800 / math.max(r, 1))
	local finale = W.Phase() == W.FINALE
	while accF >= 1 do
		accF = accF - 1
		local a = a0 + math.Rand(-span, span)
		local rj = r + math.Rand(-30, 60)
		local x, y = c.x + math.cos(a) * rj, c.y + math.sin(a) * rj
		local tr = util.TraceLine({ start = Vector(x, y, oeil.z + 400), endpos = Vector(x, y, oeil.z - 3000), mask = finale and MASK_SOLID or MASK_SOLID_BRUSHONLY })
		if tr.Hit then
			local p = emMur:Add("particles/flamelet" .. math.random(1, 5), tr.HitPos + Vector(0, 0, 8))
			if p then
				p:SetVelocity(Vector(math.Rand(-20, 20), math.Rand(-20, 20), math.Rand(70, 160)))
				p:SetDieTime(math.Rand(0.8, 1.5))
				p:SetStartAlpha(230) p:SetEndAlpha(0)
				p:SetStartSize(math.Rand(45, 95)) p:SetEndSize(math.Rand(8, 22))
				p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-1.5, 1.5))
				p:SetColor(255, math.random(150, 210), 120)
				p:SetAirResistance(30)
			end
		end
	end
	while accS >= 1 do
		accS = accS - 1
		local a = a0 + math.Rand(-span, span)
		local rj = r + math.Rand(60, 420)
		local x, y = c.x + math.cos(a) * rj, c.y + math.sin(a) * rj
		local tr = util.TraceLine({ start = Vector(x, y, oeil.z + 400), endpos = Vector(x, y, oeil.z - 3000), mask = finale and MASK_SOLID or MASK_SOLID_BRUSHONLY })
		if tr.Hit then
			local p = emMur:Add("particle/smokesprites_000" .. math.random(1, 9), tr.HitPos + Vector(0, 0, 40))
			if p then
				p:SetVelocity(Vector(math.Rand(-25, 25), math.Rand(-25, 25), math.Rand(40, 90)))
				p:SetDieTime(math.Rand(4, 6.5))
				p:SetStartAlpha(110) p:SetEndAlpha(0)
				p:SetStartSize(math.Rand(110, 170)) p:SetEndSize(math.Rand(300, 420))
				p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.3, 0.3))
				p:SetColor(120, math.random(38, 55), 30)
				p:SetAirResistance(20)
			end
		end
	end
end)

hook.Add("PostDrawTranslucentRenderables", "kvn_wildfire_mur", function(profondeur, ciel)
	if profondeur or ciel or not W.Combat() then return end
	local c, r = W.Cercle()
	if not c or r <= 0 then return end
	local oeil = EyePos()
	local t = CurTime()
	local dc = math.sqrt((oeil.x - c.x) ^ 2 + (oeil.y - c.y) ^ 2)

	local finale = W.Phase() == W.FINALE
	local base = finale and (C.Arene.centre.z - 64) or (C.Centre.z - 300)
	local haut = finale and 700 or HAUT
	if dc < r then rideau(c, r, base, oeil) end


	local pas = (math.pi * 2) / SEGMENTS
	local loin2 = 8000 * 8000
	local proches = {}
	for i = 0, SEGMENTS - 1 do
		local a = i * pas
		local x, y = c.x + math.cos(a) * r, c.y + math.sin(a) * r
		if (x - oeil.x) ^ 2 + (y - oeil.y) ^ 2 < loin2 then proches[#proches + 1] = i end
	end




	local finaleF = finale and 0.6 or 1
	render.SetMaterial(FLAMMES2)
	for _, i in ipairs(proches) do
		local a = i * pas
		local gz = solDuMur(i, c, r, oeil, finale)
		for j = 1, 3 do
			local s = ((i * 7 + j * 13) % 17) / 17
			local aj = a + (j - 2) * pas * 0.33
			local rj = r + (s - 0.5) * 70
			local fl = 0.78 + 0.22 * math.sin(t * (2.6 + s * 2.2) + i * 0.9 + j * 2.1)
			local taille = (240 + s * 300) * fl * finaleF
			VR:SetUnpacked(c.x + math.cos(aj) * rj, c.y + math.sin(aj) * rj, gz + taille * 0.42)
			COUL_F.a = 210
			render.DrawSprite(VR, taille * 0.75, taille, COUL_F)
		end
	end
	render.SetMaterial(FLAMMES)
	for _, i in ipairs(proches) do
		if i % 2 == 0 then
			local a = i * pas + pas * 0.5
			local gz = solDuMur(i, c, r, oeil, finale)
			local s = ((i * 11) % 13) / 13
			local fl = 0.8 + 0.2 * math.sin(t * 1.9 + i * 1.7)
			local taille = (420 + s * 360) * fl * finaleF
			local rj = r + 90
			VR:SetUnpacked(c.x + math.cos(a) * rj, c.y + math.sin(a) * rj, gz + taille * 0.4)
			COUL_F.a = 150
			render.DrawSprite(VR, taille * 0.8, taille, COUL_F)
		end
	end

	local proche = math.abs(dc - r)
	local vol = math.Clamp(1 - proche / 2500, 0, 1)
	if vol > 0.02 then
		if not son then
			son = CreateSound(LocalPlayer(), "ambient/fire/fire_big_loop1.wav")
			son:PlayEx(0, 100)
		end
		son:ChangeVolume(vol * 0.8, 0.3)
	elseif son then
		son:ChangeVolume(0, 0.5)
	end
end)





local nuit
timer.Create("kvn_wildfire_nuit", 2, 0, function()
	local s = GetGlobal2String("kvn_wf_nuit", "m")
	if s == nuit then return end
	nuit = s
	timer.Create("kvn_wf_lumiere1", 1, 1, function() render.RedownloadAllLightmaps(false) end)
	timer.Create("kvn_wf_lumiere2", 4, 1, function() render.RedownloadAllLightmaps(false) end)
end)

hook.Add("KvnWildfireFin", "kvn_wildfire_ambiance", function()
	if son then son:Stop() son = nil end
	if IsValid(emetteur) then emetteur:Finish() end
	emetteur = nil
end)





hook.Add("PostDrawTranslucentRenderables", "kvn_wildfire_phenix", function(profondeur, ciel)
	if profondeur or ciel or W.Phase() ~= W.RESULTATS or not W.Res then return end
	local k = (CurTime() - W.Res.t - 1) / 7
	if k < 0 or k > 1 then return end
	local m = W.Mat and W.Mat("phenix_envol")
	if not m then return end
	local c = C.Arene.centre
	local pos = c + Vector(-2600 + 5200 * k, -1200 + 600 * k, 1100 + 260 * math.sin(k * math.pi))
	local vers = (EyePos() - pos):GetNormalized()
	local ang = vers:Angle()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local a = 255 * math.min(1, k * 6, (1 - k) * 6)
	cam.Start3D2D(pos, ang, 1.4)
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, a)
	surface.DrawTexturedRect(-384, -255, 768, 510)
	cam.End3D2D()
end)

