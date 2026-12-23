-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_police_radar.lua






















AddCSLuaFile()

SWEP.PrintName = "Radar"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche tenu : mesurer · Clic droit : effacer"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.ViewModelFOV = 56
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.HoldType = "pistol"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

local PORTEE = 3000
local CADENCE = 0.25
local KMH = 0.09144
local METRE = 0.0254
local GARDE = 12
local TAILLE_VISEE = Vector(5, 5, 5)

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Vitesse")
	self:NetworkVar("Int", 1, "Distance")
	self:NetworkVar("Float", 0, "Mesure")
	self:NetworkVar("Bool", 0, "Visee")
	self:NetworkVar("String", 0, "NomCible")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then self:SetVitesse(-1) end
end


local function vehiculeDe(e)
	if not IsValid(e) then return nil end
	if e:IsPlayer() then
		if not e:InVehicle() then return nil end
		e = e:GetVehicle()
		if not IsValid(e) then return nil end
	end
	local parent = e:GetParent()
	if IsValid(parent) and (parent:IsVehicle() or parent.IsGlideVehicle) then e = parent end
	if e:IsVehicle() or e.IsGlideVehicle then return e end
	return nil
end
SWEP.VehiculeDe = vehiculeDe

local function nomVehicule(v)
	if v.VehicleName and v.VehicleName ~= "" then return v.VehicleName end
	if v.PrintName and v.PrintName ~= "" and v.IsGlideVehicle then return v.PrintName end
	local classe = v.GetVehicleClass and v:GetVehicleClass()
	local t = classe and list.Get("Vehicles")[classe]
	return t and t.Name or "Véhicule"
end

function SWEP:Mesurer()
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	local debut = ply:GetShootPos()
	local tr = util.TraceHull({ start = debut, endpos = debut + ply:GetAimVector() * PORTEE, filter = ply,
		mins = -TAILLE_VISEE, maxs = TAILLE_VISEE, mask = MASK_SHOT_HULL })
	local v = vehiculeDe(tr.Entity)
	if v then
		self:SetVitesse(math.floor(v:GetVelocity():Length() * KMH + 0.5))
		self:SetDistance(math.floor(tr.HitPos:Distance(debut) * METRE + 0.5))
		self:SetNomCible(string.sub(nomVehicule(v), 1, 48))
	else
		self:SetVitesse(-1)
		self:SetNomCible("")
	end
	self:SetMesure(CurTime())
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + CADENCE)
	if CLIENT then return end
	local premier = not self:GetVisee()
	self:SetVisee(true)
	self:Mesurer()

	if premier then self:EmitSound("buttons/blip1.wav", 55, self:GetVitesse() >= 0 and 128 or 92, 0.45) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
	if SERVER then
		self:SetMesure(0)
		self:SetVitesse(-1)
		self:SetNomCible("")
	end
end

function SWEP:Reload() end

function SWEP:Think()
	if SERVER and self:GetVisee() then
		local ply = self:GetOwner()
		if not IsValid(ply) or not ply:KeyDown(IN_ATTACK) then self:SetVisee(false) end
	end
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	if SERVER then
		self:SetVisee(false)
	else

		local ply = self:GetOwner()
		local vm = IsValid(ply) and ply.GetViewModel and ply:GetViewModel()
		if IsValid(vm) then vm:SetMaterial("") end
	end
	return true
end

if SERVER then return end






KvnPolice = KvnPolice or {}
local MX = KvnPolice.Maille or {}
KvnPolice.Maille = MX

local sqrt, min, max, cos, sin, pi = math.sqrt, math.min, math.max, math.cos, math.sin, math.pi


function MX.Lot(studio, albedo, brillance, echelleUV)
	return { s = studio, a = albedo, b = brillance or { 10, 0 }, e = echelleUV or 0.1, t = {} }
end


function MX.Repere(L, ang, centre) L.ang, L.c = ang, centre end

local function sommet(L, p, n, u, v)
	local P, N = Vector(p), Vector(n)
	if L.ang then P:Rotate(L.ang) N:Rotate(L.ang) end
	if L.c then P:Add(L.c) end
	local S = L.s
	local d, s = S.ambiant, 0
	local ox, oy, oz = S.oeil.x - P.x, S.oeil.y - P.y, S.oeil.z - P.z
	local ol = sqrt(ox * ox + oy * oy + oz * oz)
	ox, oy, oz = ox / ol, oy / ol, oz / ol
	local e, f = L.b[1], L.b[2]
	for i = 1, #S.lumieres do
		local l = S.lumieres[i]
		local lx, ly, lz = l.pos.x - P.x, l.pos.y - P.y, l.pos.z - P.z
		local ll = sqrt(lx * lx + ly * ly + lz * lz)
		lx, ly, lz = lx / ll, ly / ll, lz / ll
		local nl = N.x * lx + N.y * ly + N.z * lz
		if nl > 0 then
			d = d + l.diffus * nl
			local hx, hy, hz = lx + ox, ly + oy, lz + oz
			local hl = sqrt(hx * hx + hy * hy + hz * hz)
			local nh = (N.x * hx + N.y * hy + N.z * hz) / hl
			if nh > 0 then s = s + l.brillance * f * nh ^ e end
		end
	end
	d, s = min(d, 1.25), min(s, 1)
	local a = L.a
	L.t[#L.t + 1] = { pos = P, normal = N, u = u, v = v, color = Color(min(255, (a[1] * d + s) * 255),
		min(255, (a[2] * d + s) * 255), min(255, (a[3] * d + s) * 255), a[4] or 255) }
end


local function uv(L, p, n)
	local e = L.e
	local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
	if ax >= ay and ax >= az then return p.y * e, -p.z * e end
	if ay >= az then return p.x * e, -p.z * e end
	return p.x * e, p.y * e
end


function MX.Tri(L, a, b, c, n)
	if (b - a):Cross(c - a):Dot(n) > 0 then b, c = c, b end
	local ua, va = uv(L, a, n)
	local ub, vb = uv(L, b, n)
	local uc, vc = uv(L, c, n)
	sommet(L, a, n, ua, va) sommet(L, b, n, ub, vb) sommet(L, c, n, uc, vc)
end


function MX.Quad(L, a, b, c, d, n)
	MX.Tri(L, a, b, c, n)
	MX.Tri(L, a, c, d, n)
end


function MX.TriN(L, a, b, c, na, nb, nc, nf)
	if (b - a):Cross(c - a):Dot(nf) > 0 then b, c, nb, nc = c, b, nc, nb end
	local ua, va = uv(L, a, nf)
	local ub, vb = uv(L, b, nf)
	local uc, vc = uv(L, c, nf)
	sommet(L, a, na, ua, va) sommet(L, b, nb, ub, vb) sommet(L, c, nc, uc, vc)
end

function MX.QuadN(L, a, b, c, d, na, nb, nc, nd, nf)
	MX.TriN(L, a, b, c, na, nb, nc, nf)
	MX.TriN(L, a, c, d, na, nc, nd, nf)
end


function MX.Boite(L, c, h, b)
	local function P(x, y, z) return Vector(c.x + x, c.y + y, c.z + z) end
	local hx, hy, hz = h.x, h.y, h.z
	b = min(b or 0, hx * 0.9, hy * 0.9, hz * 0.9)
	local ix, iy, iz = hx - b, hy - b, hz - b
	for s = -1, 1, 2 do
		MX.Quad(L, P(s * hx, -iy, -iz), P(s * hx, iy, -iz), P(s * hx, iy, iz), P(s * hx, -iy, iz), Vector(s, 0, 0))
		MX.Quad(L, P(-ix, s * hy, -iz), P(ix, s * hy, -iz), P(ix, s * hy, iz), P(-ix, s * hy, iz), Vector(0, s, 0))
		MX.Quad(L, P(-ix, -iy, s * hz), P(ix, -iy, s * hz), P(ix, iy, s * hz), P(-ix, iy, s * hz), Vector(0, 0, s))
	end
	if b <= 0 then return end
	local r2, r3 = 1 / sqrt(2), 1 / sqrt(3)
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			MX.Quad(L, P(sx * hx, sy * iy, -iz), P(sx * ix, sy * hy, -iz), P(sx * ix, sy * hy, iz), P(sx * hx, sy * iy, iz),
				Vector(sx * r2, sy * r2, 0))
		end
		for sz = -1, 1, 2 do
			MX.Quad(L, P(sx * hx, -iy, sz * iz), P(sx * ix, -iy, sz * hz), P(sx * ix, iy, sz * hz), P(sx * hx, iy, sz * iz),
				Vector(sx * r2, 0, sz * r2))
		end
	end
	for sy = -1, 1, 2 do
		for sz = -1, 1, 2 do
			MX.Quad(L, P(-ix, sy * hy, sz * iz), P(-ix, sy * iy, sz * hz), P(ix, sy * iy, sz * hz), P(ix, sy * hy, sz * iz),
				Vector(0, sy * r2, sz * r2))
		end
	end
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				MX.Tri(L, P(sx * hx, sy * iy, sz * iz), P(sx * ix, sy * hy, sz * iz), P(sx * ix, sy * iy, sz * hz),
					Vector(sx * r3, sy * r3, sz * r3))
			end
		end
	end
end



function MX.Prisme(L, profil, hy, b)
	local n = #profil

	local aire = 0
	for i = 1, n do
		local a, c = profil[i], profil[i % n + 1]
		aire = aire + (a[1] * c[2] - c[1] * a[2])
	end
	local sens = aire > 0 and 1 or -1
	local normales = {}
	for i = 1, n do
		local a, c = profil[i], profil[i % n + 1]
		local dx, dz = c[1] - a[1], c[2] - a[2]
		local l = sqrt(dx * dx + dz * dz)
		normales[i] = { sens * dz / l, -sens * dx / l }
	end

	local dedans = {}
	for i = 1, n do
		local m1, m2 = normales[(i - 2) % n + 1], normales[i]
		local k = 1 + m1[1] * m2[1] + m1[2] * m2[2]
		dedans[i] = { profil[i][1] - b * (m1[1] + m2[1]) / k, profil[i][2] - b * (m1[2] + m2[2]) / k }
	end
	local iy = hy - b
	local r2 = 1 / sqrt(2)
	for i = 1, n do
		local j = i % n + 1
		local a, c, ne = profil[i], profil[j], normales[i]
		local N = Vector(ne[1], 0, ne[2])
		MX.Quad(L, Vector(a[1], -iy, a[2]), Vector(c[1], -iy, c[2]), Vector(c[1], iy, c[2]), Vector(a[1], iy, a[2]), N)
		for s = -1, 1, 2 do
			MX.Quad(L, Vector(a[1], s * iy, a[2]), Vector(c[1], s * iy, c[2]), Vector(dedans[j][1], s * hy, dedans[j][2]),
				Vector(dedans[i][1], s * hy, dedans[i][2]), Vector(ne[1] * r2, s * r2, ne[2] * r2))
		end
	end
	for s = -1, 1, 2 do
		for i = 2, n - 1 do
			MX.Tri(L, Vector(dedans[1][1], s * hy, dedans[1][2]), Vector(dedans[i][1], s * hy, dedans[i][2]),
				Vector(dedans[i + 1][1], s * hy, dedans[i + 1][2]), Vector(0, s, 0))
		end
	end
end


function MX.Tube(L, x0, x1, cy, cz, r, seg, face)
	seg = seg or 24
	for i = 0, seg - 1 do
		local a0, a1 = i / seg * 2 * pi, (i + 1) / seg * 2 * pi
		local am = (a0 + a1) / 2
		MX.Quad(L, Vector(x0, cy + cos(a0) * r, cz + sin(a0) * r), Vector(x1, cy + cos(a0) * r, cz + sin(a0) * r),
			Vector(x1, cy + cos(a1) * r, cz + sin(a1) * r), Vector(x0, cy + cos(a1) * r, cz + sin(a1) * r),
			Vector(0, cos(am), sin(am)))
		if face then
			MX.Tri(L, Vector(x1, cy, cz), Vector(x1, cy + cos(a0) * r, cz + sin(a0) * r),
				Vector(x1, cy + cos(a1) * r, cz + sin(a1) * r), Vector(1, 0, 0))
		end
	end
end


function MX.Anneau(L, x, cy, cz, r0, r1, seg)
	seg = seg or 24
	for i = 0, seg - 1 do
		local a0, a1 = i / seg * 2 * pi, (i + 1) / seg * 2 * pi
		MX.Quad(L, Vector(x, cy + cos(a0) * r0, cz + sin(a0) * r0), Vector(x, cy + cos(a0) * r1, cz + sin(a0) * r1),
			Vector(x, cy + cos(a1) * r1, cz + sin(a1) * r1), Vector(x, cy + cos(a1) * r0, cz + sin(a1) * r0), Vector(1, 0, 0))
	end
end

function MX.Construire(L)
	if #L.t == 0 then return nil end
	local m = Mesh()
	m:BuildFromTriangles(L.t)
	L.t = nil
	return m
end


local bruits = {}
function MX.Bruit(nom, taille, base, grain, n)
	if bruits[nom] then return bruits[nom] end
	local rt = GetRenderTarget("kvn_police_maille_" .. nom .. "_v1", taille, taille)
	render.PushRenderTarget(rt)
		render.Clear(base, base, base, 255, true, true)
		cam.Start2D()
			draw.NoTexture()
			local graine = 1
			for i = 1, n or taille * taille / 6 do

				graine = (graine * 1103515245 + 12345) % 2147483648
				local x = graine % taille
				graine = (graine * 1103515245 + 12345) % 2147483648
				local y = graine % taille
				graine = (graine * 1103515245 + 12345) % 2147483648
				local c = (graine % 2 == 0) and 255 or 0
				surface.SetDrawColor(c, c, c, 6 + graine % grain)
				surface.DrawRect(x, y, 1 + (graine % 3 == 0 and 1 or 0), 1)
			end
		cam.End2D()
	render.PopRenderTarget()
	bruits[nom] = rt
	return rt
end


local matieres = {}
function MX.Matiere(nom, tex, cles)
	if matieres[nom] then return matieres[nom] end
	cles = cles or {}
	cles["$basetexture"] = "color/white"
	cles["$vertexcolor"] = 1
	cles["$vertexalpha"] = cles["$vertexalpha"] or 0
	local m = CreateMaterial("kvn_police_maille_" .. nom .. "_v1", "UnlitGeneric", cles)
	if tex then m:SetTexture("$basetexture", tex) end
	matieres[nom] = m
	return m
end


function MX.Lumiere(pos, plancher)
	local l = render.GetLightColor(pos)
	local t = (l.x + l.y + l.z) / 3
	return math.Clamp(0.42 + t * 1.15, max(0.42, plancher or 0), 1.05)
end

local vtmp = Vector()

function MX.Dessiner(parts, matrice, nl)
	cam.PushModelMatrix(matrice, true)
	for i = 1, #parts do
		local p = parts[i]
		if p[1] then
			vtmp:SetUnpacked(nl * (p[3] or 1), nl * (p[3] or 1), nl * (p[3] or 1))
			p[2]:SetVector("$color", vtmp)
			render.SetMaterial(p[2])
			p[1]:Draw()
		end
	end
	cam.PopModelMatrix()
end





local STUDIO = {
	lumieres = {
		{ pos = Vector(8, 14, 16), diffus = 0.62, brillance = 1.0 },
		{ pos = Vector(-6, -14, 6), diffus = 0.26, brillance = 0.55 },
		{ pos = Vector(-16, 4, 12), diffus = 0.24, brillance = 0.9 },
	},
	oeil = Vector(-20, 7, 6),
	ambiant = 0.3,
}

local ECRAN = { s0 = 0.14, s1 = 0.86, demi = 0.95 }
local NORMALE_ECRAN = Vector(-1, 0, 1):GetNormalized()

local parts
local construire


local function demanderConstruction()
	if parts or hook.GetTable().HUDPaint and hook.GetTable().HUDPaint.KvnPolice_RadarConstruire then return end
	hook.Add("HUDPaint", "KvnPolice_RadarConstruire", function()
		hook.Remove("HUDPaint", "KvnPolice_RadarConstruire")
		if not parts then construire() end
	end)
end

function construire()
	local corps = MX.Lot(STUDIO, { 0.17, 0.175, 0.19 }, { 14, 0.2 }, 0.09)
	local gomme = MX.Lot(STUDIO, { 0.075, 0.075, 0.08 }, { 6, 0.06 }, 0.12)
	local metal = MX.Lot(STUDIO, { 0.42, 0.43, 0.46 }, { 30, 0.7 })
	local bleu = MX.Lot(STUDIO, { 0.17, 0.36, 0.66 }, { 22, 0.3 })
	local verre = MX.Lot(STUDIO, { 0.03, 0.05, 0.085 }, { 60, 1.0 })


	MX.Prisme(corps, { { -0.2, -0.75 }, { -0.2, 1.55 }, { -0.45, 1.8 }, { -7.0, 1.8 }, { -8.2, 0.6 }, { -8.2, -0.75 },
		{ -7.95, -1.0 }, { -0.45, -1.0 } }, 1.25, 0.28)
	MX.Boite(corps, Vector(-3.2, 0, 2.15), Vector(2.0, 0.5, 0.38), 0.15)

	MX.Boite(gomme, Vector(-0.05, 0, 0.4), Vector(0.28, 1.36, 1.52), 0.25)
	MX.Boite(gomme, Vector(-5.29, 0, 2.15), Vector(0.1, 0.46, 0.34), 0.07)
	MX.Boite(gomme, Vector(-3.35, 0, -1.75), Vector(0.17, 0.22, 0.8), 0.06)
	MX.Boite(gomme, Vector(-4.25, 0, -2.5), Vector(0.95, 0.22, 0.14), 0.06)
	MX.Boite(metal, Vector(-4.1, 0, -1.45), Vector(0.13, 0.17, 0.45), 0.05)
	MX.Repere(gomme, Angle(16, 0, 0), Vector(-5.4, 0, -1.0))
	MX.Boite(gomme, Vector(0, 0, -2.2), Vector(0.95, 0.92, 2.3), 0.35)

	for i = 0, 3 do
		MX.Boite(gomme, Vector(0.97, 0, -1.1 - i * 0.85), Vector(0.05, 0.7, 0.16), 0.03)
	end
	MX.Repere(gomme, nil, nil)

	for s = -1, 1, 2 do
		MX.Boite(bleu, Vector(-3.8, s * 1.25, 0.18), Vector(2.6, 0.025, 0.12), 0.012)
	end

	MX.Tube(metal, 0.2, 0.34, 0, 0.85, 0.96, 28)
	MX.Anneau(metal, 0.34, 0, 0.85, 0.8, 0.96, 28)
	MX.Tube(verre, 0.2, 0.3, 0, 0.85, 0.8, 28, true)
	MX.Tube(metal, 0.2, 0.3, 0, -0.62, 0.42, 20)
	MX.Anneau(metal, 0.3, 0, -0.62, 0.3, 0.42, 20)
	MX.Tube(verre, 0.2, 0.27, 0, -0.62, 0.3, 20, true)

	MX.Quad(verre, Vector(-1.18, 0.36, 1.9), Vector(-1.18, -0.36, 1.9), Vector(-1.18, -0.36, 2.38), Vector(-1.18, 0.36, 2.38),
		Vector(1, 0, 0))
	local function pente(s, y) return Vector(-8.2 + 1.2 * s, y, 0.6 + 1.2 * s) + NORMALE_ECRAN * 0.02 end
	MX.Quad(verre, pente(ECRAN.s0, ECRAN.demi), pente(ECRAN.s0, -ECRAN.demi), pente(ECRAN.s1, -ECRAN.demi),
		pente(ECRAN.s1, ECRAN.demi), NORMALE_ECRAN)
	local mats = {
		corps = MX.Matiere("radar_corps", MX.Bruit("plastique", 128, 210, 22)),
		gomme = MX.Matiere("radar_gomme", MX.Bruit("gomme", 128, 190, 30)),
		uni = MX.Matiere("uni"),
		verre = MX.Matiere("radar_verre", nil, { ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.32 0.36 0.42]" }),
	}
	parts = {
		{ MX.Construire(corps), mats.corps }, { MX.Construire(gomme), mats.gomme }, { MX.Construire(metal), mats.uni },
		{ MX.Construire(bleu), mats.uni }, { MX.Construire(verre), mats.verre },
	}
end


local poseVue = CreateClientConVar("kvn_radar_pose", "0 0 0 0 0 0", false, false, "Décalage du radar en vue à la 1re personne")
local poseMonde = CreateClientConVar("kvn_radar_pose_monde", "0 0 0 0 0 0", false, false, "Décalage du radar dans la main")
local function lirePose(cv, cache)
	local brut = cv:GetString()
	if cache.brut ~= brut then
		local n = {}
		for x in string.gmatch(brut, "[-%d%.]+") do n[#n + 1] = tonumber(x) or 0 end
		cache.brut, cache.p, cache.a = brut, Vector(n[1] or 0, n[2] or 0, n[3] or 0), Angle(n[4] or 0, n[5] or 0, n[6] or 0)
	end
	return cache.p, cache.a
end
local cacheVue, cacheMonde = {}, {}




local VUE_P, VUE_A = Vector(-1.96, 4.24, -4.52), Angle(0, 0, 270)

local MONDE_P, MONDE_A = Vector(5.6, 0, 2.6), Angle(0, 0, 0)

local matrice = Matrix()
local function poser(pos, ang, dp, da)
	local p, a = LocalToWorld(dp, da, pos, ang)
	matrice:SetTranslation(p)
	matrice:SetAngles(a)
	return p, a
end



local LCD = Color(178, 228, 255)
local LCD_FAIBLE = Color(178, 228, 255, 70)
local FOND_LCD = Color(3, 9, 15, 255)

local function etatEcran(arme)
	local t = arme:GetMesure()
	local age = CurTime() - t
	if t <= 0 or age > GARDE then return "pret" end
	if arme:GetVitesse() < 0 then return "rien" end
	return arme:GetVisee() and "mesure" or "fige"
end

local function police(famille, px)
	local R = KvnPolice.Rendu
	return R and R.Police(famille, px) or "DermaLarge"
end

local function dessinerEcran(arme, pos, ang)
	local largeur = ECRAN.demi * 2
	local haut = (ECRAN.s1 - ECRAN.s0) * 1.2 * sqrt(2)

	local coin = Vector(-8.2 + 1.2 * ECRAN.s1, ECRAN.demi, 0.6 + 1.2 * ECRAN.s1) + NORMALE_ECRAN * 0.04
	local aLocal = Vector(0, -1, 0):AngleEx(NORMALE_ECRAN)
	local p, a = LocalToWorld(coin, aLocal, pos, ang)
	local k = 100
	cam.Start3D2D(p, a, 1 / k)
		local w, h = largeur * k, haut * k
		draw.RoundedBox(8, 0, 0, w, h, FOND_LCD)
		local e = etatEcran(arme)
		if e == "mesure" or e == "fige" then
			local v = tostring(math.min(arme:GetVitesse(), 999))
			draw.SimpleText(v, police("titre", 60), w / 2, h * 0.43, LCD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("km/h", police("fort", 15), w / 2, h * 0.76, LCD_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			if e == "fige" or (CurTime() * 4) % 2 < 1.3 then
				draw.RoundedBox(4, 10, 10, 8, 8, e == "mesure" and Color(255, 92, 80) or LCD)
			end
		elseif e == "rien" then
			draw.SimpleText("- - -", police("titre", 40), w / 2, h * 0.45, LCD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("aucun véhicule", police("fort", 14), w / 2, h * 0.78, LCD_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText("PRÊT", police("titre", 28), w / 2, h * 0.5, LCD_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end


local MARQUAGE = Color(214, 220, 230, 165)
local function dessinerMarquage(pos, ang)
	local R = KvnPolice.Rendu
	if not (R and R.TexteEspace) then return end
	local p, a = LocalToWorld(Vector(-1.05, 1.262, 1.42), Vector(-1, 0, 0):AngleEx(Vector(0, 1, 0)), pos, ang)
	cam.Start3D2D(p, a, 0.01)
		R.TexteEspace("GENDARMERIE", R.Police("fort", 24), 0, 0, MARQUAGE, 3)
	cam.End3D2D()
end







function SWEP:PreDrawViewModel(vm)
	render.SetBlend(0)
end




hook.Add("PreDrawPlayerHands", "KvnPolice_RadarMains", function(mains, vm, ply, arme)
	if IsValid(arme) and arme:GetClass() == "kvn_police_radar" then render.SetBlend(1) end
end)

function SWEP:PostDrawViewModel(vm)
	render.SetBlend(1)
	if not parts then return demanderConstruction() end
	local id = vm:LookupAttachment("muzzle")
	local att = vm:GetAttachment(id and id > 0 and id or 1)
	if not att then return end
	local p0, a0 = LocalToWorld(VUE_P, VUE_A, att.Pos, att.Ang)
	local dp, da = lirePose(poseVue, cacheVue)
	local pos, ang = poser(p0, a0, dp, da)
	MX.Dessiner(parts, matrice, MX.Lumiere(EyePos(), 0.5))
	dessinerEcran(self, pos, ang)
	dessinerMarquage(pos, ang)
end

function SWEP:DrawWorldModel()
	if not parts then return demanderConstruction() end
	local ply = self:GetOwner()
	local pos, ang
	if IsValid(ply) then
		local id = ply:LookupAttachment("anim_attachment_RH")
		local att = id and id > 0 and ply:GetAttachment(id)
		if att then pos, ang = att.Pos, att.Ang end
	end
	if not pos then pos, ang = self:GetPos(), self:GetAngles() end
	local dp, da = lirePose(poseMonde, cacheMonde)
	local p, a = LocalToWorld(MONDE_P, MONDE_A, pos, ang)
	poser(p, a, dp, da)
	MX.Dessiner(parts, matrice, MX.Lumiere(matrice:GetTranslation()))
end




local function visee(arme)
	local ply = LocalPlayer()
	local debut = ply:GetShootPos()
	local tr = util.TraceHull({ start = debut, endpos = debut + ply:GetAimVector() * PORTEE, filter = ply,
		mins = -TAILLE_VISEE, maxs = TAILLE_VISEE, mask = MASK_SHOT_HULL })
	return vehiculeDe(tr.Entity) ~= nil
end

local accroche = 0
function SWEP:DrawHUD()
	local D = KvnPolice.Dessin
	if not D then return end
	local k = D.k
	local cx, cy = ScrW() / 2, ScrH() / 2
	local cible = visee(self)
	accroche = D.Vers(accroche, cible and 1 or 0, 12, FrameTime())
	local t = D.ThemeDe and D.ThemeDe(LocalPlayer()) or D.T
	local c = t.accent
	local a = 150 + 105 * accroche
	local r = (16 - 4 * accroche) * k
	local l = 6 * k
	surface.SetDrawColor(c.r, c.g, c.b, a)
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			local x, y = cx + sx * r, cy + sy * r
			surface.DrawRect(math.min(x, x - sx * l), y - (sy > 0 and 1 or 0), l, math.max(1, math.floor(k * 1.5)))
			surface.DrawRect(x - (sx > 0 and 1 or 0), math.min(y, y - sy * l), math.max(1, math.floor(k * 1.5)), l)
		end
	end
	surface.SetDrawColor(255, 92, 80, 220)
	surface.DrawRect(cx - 1, cy - 1, 3, 3)

	local e = etatEcran(self)
	if e == "pret" then return end
	local age = CurTime() - self:GetMesure()
	local f = math.Clamp((GARDE - age) / 0.6, 0, 1)
	local y = cy + 40 * k
	D.Fondu = f
	if e == "rien" then
		D.TexteHaut("Aucun véhicule dans la visée", "fort", 15, cx, y, t.texte, 1, 200)
	else
		local v = math.min(self:GetVitesse(), 999)
		local wv = D.Largeur(tostring(v), "titre", 34)
		local wu = D.Largeur(" km/h", "fort", 16)
		local x0 = cx - (wv + wu) / 2
		D.Texte(tostring(v), "titre", 34, x0, y + 34 * k, t.texte, 0, 255)
		D.Texte(" km/h", "fort", 16, x0 + wv, y + 34 * k, t.texte, 0, 170)
		local sous = (self:GetNomCible() ~= "" and self:GetNomCible() or "Véhicule") .. " à " .. self:GetDistance() .. " m"
		D.TexteHaut(sous, "fort", 14, cx, y + 44 * k, t.texte, 1, 150)
	end
	D.Fondu = 1
end

