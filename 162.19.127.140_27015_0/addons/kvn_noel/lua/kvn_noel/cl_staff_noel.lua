-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_staff_noel.lua















local N = KVN_NOEL


if N.Staff and N.Staff.Retirer then N.Staff.Retirer() end
local S = { Pose = false, Liste = {}, Portes = {}, DansAile = false, DansHall = false }
N.Staff = S
S.Mesure = {}



local F = -8000
local HC = Vector(-8000, 0, F)
local D_SALLE, R_PORTE, R_HALL = 776, 434, 384
local PORTES = { 90, 162, 234, 306, 18 }
local AILE_MIN, AILE_MAX = Vector(-9110, -1000, -8030), Vector(-6890, 1150, -7550)
local DOS = "models/kaven/noel/staff/"
local MEDAILLON = Vector(-8000, 0, F + 325)
local CHEMINEE = Vector(-8000, -352, F + 28)
local FENETRES = { 54, 126, 198, 342 }
local EMBLEME = Vector(-8000, 0, -7804)

local function dir(deg)
	local a = math.rad(deg)
	return Vector(math.cos(a), math.sin(a), 0)
end




local BLANC = Vector(1, 0.94, 0.86)
S.Lum = S.Lum or {


	hall = {
		amb = { haut = 0.34, bas = 0.20, cote = 0.24 },
		lumieres = {
			{ pos = HC + Vector(0, 0, 250), coul = BLANC * 2.2, mi = 240, zero = 900 },
		},
		feu = { coul = Vector(1, 0.52, 0.2) * 0.9, mi = 70, zero = 360 },
	},
	sapin = {
		amb = { haut = 0.50, bas = 0.30, cote = 0.44 },
		lumieres = {},
	},
	salle = {
		amb = { haut = 0.34, bas = 0.20, cote = 0.24 },
		lumieres = { { pos = Vector(0, 0, 220), coul = BLANC * 2.0, mi = 220, zero = 900 } },
	},
}

local BOX = { BOX_TOP, BOX_BOTTOM, BOX_FRONT, BOX_BACK, BOX_LEFT, BOX_RIGHT }

local function feu_force()
	local t = CurTime()
	return 0.82 + 0.1 * math.sin(t * 7.3) + 0.06 * math.sin(t * 13.1 + 1.7) + 0.04 * math.sin(t * 23.9)
end


local function lumieres(preset, centre, avecFeu)
	local L = {}
	for _, l in ipairs(preset.lumieres or {}) do
		L[#L + 1] = { type = MATERIAL_LIGHT_POINT, color = l.coul, pos = (centre and centre + l.pos) or l.pos,
			fiftyPercentDistance = l.mi, zeroPercentDistance = l.zero }
	end
	if avecFeu and preset.feu then
		L[#L + 1] = { type = MATERIAL_LIGHT_POINT, color = preset.feu.coul, pos = CHEMINEE,
			fiftyPercentDistance = preset.feu.mi, zeroPercentDistance = preset.feu.zero, feu = preset.feu.coul }
	end
	return L
end

local function dessiner(self, flags)
	local o = self.kvnStaff
	if not o then return self:DrawModel(flags) end
	local a = o.preset.amb
	render.SuppressEngineLighting(true)
	render.SetModelLighting(BOX_TOP, a.haut, a.haut * 0.97, a.haut * 0.92)
	render.SetModelLighting(BOX_BOTTOM, a.bas, a.bas * 0.98, a.bas * 0.95)
	for i = 3, 6 do render.SetModelLighting(BOX[i], a.cote, a.cote * 0.97, a.cote * 0.92) end
	local L = o.lumieres
	for i = 1, #L do
		if L[i].feu then L[i].color = L[i].feu * feu_force() end
	end
	render.SetLocalModelLights(L)
	self:DrawModel(flags)
	render.SetLocalModelLights()
	render.SuppressEngineLighting(false)
end


local function present(m)
	S.Presents = S.Presents or {}
	if S.Presents[m] == nil then S.Presents[m] = file.Exists(DOS .. m .. ".mdl", "GAME") end
	return S.Presents[m]
end

local function poser_modele(nom, pos, ang, preset, centre, avecFeu, extra)
	if not present(nom) then
		S.Mesure.sautes = (S.Mesure.sautes or 0) + 1
		return nil
	end
	local e = ClientsideModel(DOS .. nom .. ".mdl", RENDERGROUP_BOTH)
	if not IsValid(e) then return nil end
	e:SetPos(pos)
	e:SetAngles(ang)
	e:DrawShadow(false)
	e:SetNoDraw(true)
	e.kvnStaff = { preset = preset, lumieres = lumieres(preset, centre, avecFeu) }
	e.RenderOverride = dessiner
	local o = { e = e, nom = nom }
	if extra then for k, v in pairs(extra) do o[k] = v end end
	S.Liste[#S.Liste + 1] = o
	return o
end


local function cacher_embleme()
	if IsValid(S.Embleme) then return end
	for _, e in ipairs(ents.FindInSphere(EMBLEME, 48)) do
		if IsValid(e) and string.find(e:GetModel() or "", "embleme_k", 1, true) then
			e.kvnStaffAvant = e.RenderOverride
			e.RenderOverride = function() end
			S.Embleme = e
			return
		end
	end
end

local function rendre_embleme()
	local e = S.Embleme
	if IsValid(e) then e.RenderOverride = e.kvnStaffAvant end
	S.Embleme = nil
end


local function trouver_porte(k)
	local c = HC + dir(PORTES[k]) * R_PORTE + Vector(0, 0, 64)
	local meilleur, dmin = nil, 200
	for _, e in ipairs(ents.FindInSphere(c, 200)) do
		if IsValid(e) and (e:GetClass() == "func_door" or string.sub(e:GetModel() or "", 1, 1) == "*") and e:EntIndex() > 0 then
			local d = e:LocalToWorld(e:OBBCenter()):Distance(c)
			if d < dmin then meilleur, dmin = e, d end
		end
	end
	return meilleur
end

local function suivre_portes()
	for k = 1, #PORTES do
		local p = S.Portes[k]
		if p and IsValid(p.e) then
			if not IsValid(p.porte) then p.porte = trouver_porte(k) end
			local d = p.porte
			if IsValid(d) then
				local decal = d:LocalToWorld(d:OBBCenter()) - p.ferme
				if decal ~= p.decal then
					p.decal = decal
					p.e:SetPos(p.pos + decal)
				end
			end
		end
	end
end

function S.Retirer()
	for _, o in ipairs(S.Liste or {}) do
		if IsValid(o.e) then o.e:Remove() end
	end
	if S.Son then S.Son:Stop() S.Son = nil end
	if IsValid(S.SonEnt) then S.SonEnt:Remove() end
	S.SonEnt = nil
	rendre_embleme()
	S.Liste, S.Portes, S.Fenetres = {}, {}, nil
	S.Pose, S.DansAile, S.DansHall = false, false, false
end

function S.Poser()
	S.Retirer()
	local t0 = SysTime()
	S.Mesure = { sautes = 0 }
	local ZERO = Angle(0, 0, 0)
	poser_modele("hall_coque", HC, ZERO, S.Lum.hall, nil, true)
	poser_modele("hall_lumieres", HC, ZERO, S.Lum.hall, nil, false)
	poser_modele("hall_fenetres", HC, ZERO, S.Lum.hall, nil, false)
	poser_modele("hall_cheminee", HC, ZERO, S.Lum.hall, nil, true)
	poser_modele("hall_sapin", HC + Vector(0, 0, 3), ZERO, S.Lum.sapin, nil, false)
	for k, th in ipairs(PORTES) do
		local a = Angle(0, th, 0)
		poser_modele("sas", HC, a, S.Lum.hall, nil, false)
		local ferme = HC + dir(th) * R_PORTE
		local o = poser_modele("porte", ferme, a, S.Lum.hall, nil, false,
			{ pos = ferme, ferme = ferme + Vector(0, 0, 64) })
		if o then S.Portes[k] = o end
		local c = HC + dir(th) * D_SALLE
		poser_modele("salle_coque", c, a, S.Lum.salle, c, false)
		poser_modele("salle_deco", c, a, S.Lum.salle, c, false)
	end
	S.Pose = true
	S.Mesure.ms = (SysTime() - t0) * 1000
	S.Mesure.modeles = #S.Liste
	MsgN(string.format("[KAVEN] Noël : aile du staff habillée (%d modèles en %.1f ms, %d sautés faute de contenu)",
		#S.Liste, S.Mesure.ms, S.Mesure.sautes))
end


local function dedans(p, mn, mx)
	return p.x >= mn.x and p.y >= mn.y and p.z >= mn.z and p.x <= mx.x and p.y <= mx.y and p.z <= mx.z
end

local function son_feu(oui)
	if oui and not S.Son then
		if not IsValid(S.SonEnt) then
			S.SonEnt = ClientsideModel("models/hunter/plates/plate.mdl", RENDERGROUP_OTHER)
			if IsValid(S.SonEnt) then
				S.SonEnt:SetPos(CHEMINEE)
				S.SonEnt:SetNoDraw(true)
			end
		end
		if IsValid(S.SonEnt) then
			S.Son = CreateSound(S.SonEnt, "ambient/fire/fire_small_loop2.wav")
			S.Son:SetSoundLevel(62)
			S.Son:PlayEx(0.5, 100)
		end
	elseif not oui and S.Son then
		S.Son:Stop()
		S.Son = nil
	end
end

local function verifier()
	local voulu = N.Pose and N.CarteOk()
	if voulu and not S.Pose then
		S.Poser()
	elseif not voulu and S.Pose then
		S.Retirer()
		MsgN("[KAVEN] Noël : aile du staff rendue telle quelle")
		return
	end
	if not S.Pose then return end
	for _, o in ipairs(S.Liste) do
		if not IsValid(o.e) then S.Poser() return end
	end
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local oeil = lp:EyePos()
	local aile = dedans(oeil, AILE_MIN, AILE_MAX)
	if aile ~= S.DansAile then
		S.DansAile = aile
		for _, o in ipairs(S.Liste) do o.e:SetNoDraw(not aile) end
	end
	S.DansHall = aile and oeil:Distance2DSqr(HC) < 520 * 520
	if aile then cacher_embleme() end
	son_feu(S.DansHall)
end
S.Verifier = verifier

timer.Create("kvn_noel_staff", 0.25, 0, verifier)


hook.Add("Think", "kvn_noel_staff", function()
	if S.DansAile then suivre_portes() end
end)



local MAT_MED, MAT_HALO
local BLANC_C = Color(255, 255, 255, 255)
hook.Add("PostDrawTranslucentRenderables", "kvn_noel_staff", function(profondeur, ciel)
	if not S.DansAile or profondeur or ciel then return end
	MAT_MED = MAT_MED or Material("kaven/noel/deco/medaillon")
	MAT_HALO = MAT_HALO or Material("kaven/noel/deco/medaillon_halo")
	render.SetMaterial(MAT_HALO)
	render.DrawSprite(MEDAILLON, 118, 118, BLANC_C)
	render.SetMaterial(MAT_MED)
	render.DrawSprite(MEDAILLON, 46, 46, BLANC_C)
end)





local FEN = { demi = 70, bas = 112, ressaut = 208, R = R_HALL - 0.6, x = 0.35 }
local TAN48 = math.tan(math.rad(48))
S.Couches = S.Couches or {




	{ mat = "kaven/noel/staff/vue_ciel", w = 14000, s0 = -0.3, s1 = 4.14 },
	{ mat = "kaven/noel/staff/vue_far_%d", w = 8000, s0 = 0.30, s1 = 0.855 },
	{ mat = "kaven/noel/staff/vue_mid_%d", w = 1600, s0 = 0.04, s1 = 0.595 },
	{ mat = "kaven/noel/staff/flocons_loin", w = 300, demi = 1200, z0 = -300, z1 = 1500, periode = 340, vper = 340 },
	{ mat = "kaven/noel/staff/vue_near", w = 240, s0 = -0.05, s1 = 0.505, miroir = true },
	{ mat = "kaven/noel/staff/flocons_pres", w = 40, demi = 360, z0 = 0, z1 = 640, periode = 120, vper = 120 },
}


local function repere(phi)
	local a = math.rad(phi)
	return HC + Vector(math.cos(a), math.sin(a), 0) * FEN.R, Vector(math.cos(a), math.sin(a), 0),
		Vector(math.sin(a), -math.cos(a), 0)
end

local function sur_mur(phi, x, y, z)
	local a = math.rad(phi) - y / FEN.R
	local r = FEN.R - x
	return Vector(HC.x + r * math.cos(a), HC.y + r * math.sin(a), F + z)
end

local function contour()
	local W, zb, zr = FEN.demi, FEN.bas, FEN.ressaut
	local pts = { { W, zb }, { W, zr } }
	for k = 1, 23 do
		local a = math.pi * k / 24
		pts[#pts + 1] = { W * math.cos(a), zr + W * math.sin(a) }
	end
	pts[#pts + 1] = { -W, zr }
	pts[#pts + 1] = { -W, zb }
	return pts
end

local function construire_fenetres()
	local liste = {}
	local pts = contour()
	for i, phi in ipairs(FENETRES) do
		local f = { phi = phi, ref = i, couches = {} }

		local c = sur_mur(phi, FEN.x, 0, (FEN.bas + FEN.ressaut + FEN.demi) / 2)
		local vitre = Mesh()
		mesh.Begin(vitre, MATERIAL_TRIANGLES, #pts)
		for k = 1, #pts do
			local p1 = pts[k]
			local p2 = pts[k % #pts + 1]


			for _, v in ipairs({ c, sur_mur(phi, FEN.x, p2[1], p2[2]), sur_mur(phi, FEN.x, p1[1], p1[2]) }) do
				mesh.Position(v)
				mesh.TexCoord(0, 0, 0)
				mesh.Color(255, 255, 255, 255)
				mesh.AdvanceVertex()
			end
		end
		mesh.End()
		f.vitre = vitre
		local O, sortant, droite = repere(phi)
		for _, cc in ipairs(S.Couches) do
			local m = Material(string.find(cc.mat, "%d", 1, true) and string.format(cc.mat, i) or cc.mat)
			if not m:IsError() then
				local base = O + sortant * cc.w
				local x0, x1, z0, z1, u_0, u_1, v_0, v_1
				if cc.s0 then
					local D = 200 + cc.w
					x1 = D * TAN48
					x0 = -x1
					z0, z1 = 64 + D * cc.s0, 64 + D * cc.s1
					u_0, u_1, v_0, v_1 = 0, 1, 0, 1
					if cc.miroir and i % 2 == 0 then u_0, u_1 = 1, 0 end
				else
					x0, x1, z0, z1 = -cc.demi, cc.demi, cc.z0, cc.z1
					local u0 = (i - 1) * 0.37
					u_0, u_1 = u0 + x0 / cc.periode, u0 + x1 / cc.periode
					v_0, v_1 = 0, (z1 - z0) / cc.vper
				end
				local q = Mesh()
				mesh.Begin(q, MATERIAL_QUADS, 1)

				for _, s in ipairs({ { x0, z0, u_0, v_1 }, { x0, z1, u_0, v_0 }, { x1, z1, u_1, v_0 }, { x1, z0, u_1, v_1 } }) do
					mesh.Position(base + droite * s[1] + Vector(0, 0, s[2]))
					mesh.TexCoord(0, s[3], s[4])
					mesh.Color(255, 255, 255, 255)
					mesh.AdvanceVertex()
				end
				mesh.End()
				f.couches[#f.couches + 1] = { mat = m, mesh = q }
			end
		end
		liste[#liste + 1] = f
	end
	return liste
end

local function liberer_fenetres()
	for _, f in ipairs(S.Fenetres or {}) do
		if f.vitre then f.vitre:Destroy() end
		for _, c in ipairs(f.couches) do c.mesh:Destroy() end
	end
	S.Fenetres = nil
end
S.LibererFenetres = liberer_fenetres
local retirer_avant = S.Retirer
function S.Retirer()
	retirer_avant()
	liberer_fenetres()
end

hook.Add("PostDrawOpaqueRenderables", "kvn_noel_staff_fenetres", function(profondeur, ciel, ciel3d)
	if not S.DansAile or profondeur or ciel or ciel3d then return end
	if not S.Fenetres then S.Fenetres = construire_fenetres() end
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)

	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SetColorMaterial()
	for _, f in ipairs(S.Fenetres) do
		render.SetStencilReferenceValue(f.ref)
		f.vitre:Draw()
	end
	render.OverrideColorWriteEnable(false)
	render.OverrideDepthEnable(false)

	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	cam.IgnoreZ(true)
	for _, f in ipairs(S.Fenetres) do
		render.SetStencilReferenceValue(f.ref)
		for _, c in ipairs(f.couches) do
			render.SetMaterial(c.mat)
			c.mesh:Draw()
		end
	end
	cam.IgnoreZ(false)
	render.SetStencilEnable(false)
end)


local function demarrer() verifier() end
hook.Add("InitPostEntity", "kvn_noel_staff", demarrer)
if IsValid(LocalPlayer()) then demarrer() end

