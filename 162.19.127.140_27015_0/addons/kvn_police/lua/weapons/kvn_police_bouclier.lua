-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_police_bouclier.lua






















AddCSLuaFile()

SWEP.PrintName = "Bouclier"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "En main : arrête ce qui vient de devant"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false
SWEP.KvnBouclier = true
SWEP.KvnLettres = { "R", "A", "I", "D" }
SWEP.KvnMarqueDos = "GIGN"

local CONE = math.cos(math.rad(55))
local VITESSE = 0.65

local PASSE = { balle = 0.2, melee = 0.2, explosion = 0.5 }







local JAMBES = { [HITGROUP_LEFTLEG] = true, [HITGROUP_RIGHTLEG] = true }
local RESISTANCE = 800
SWEP.KvnResistance = RESISTANCE

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Impact")
end

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.5) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 0.5) end
function SWEP:Reload() end

function SWEP:Deploy()
	if CLIENT then self.KvnSortie = RealTime() end
	return true
end


local function enMain(ply)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return nil end
	local w = ply:GetActiveWeapon()
	if IsValid(w) and w.KvnBouclier == true then return w end
	return nil
end


hook.Add("SetupMove", "KvnPolice_Bouclier", function(ply, mv)
	local w = enMain(ply) if not w then return end
	local v = ply:GetWalkSpeed() * (tonumber(w.KvnVitesse) or VITESSE)
	if mv:GetMaxClientSpeed() > v then mv:SetMaxClientSpeed(v) end
	if mv:GetMaxSpeed() > v then mv:SetMaxSpeed(v) end
end)

if SERVER then

	local function deDevant(ply, origine)
		local v = origine - ply:EyePos()
		v.z = 0
		if v:LengthSqr() < 1 then return false, v end
		v:Normalize()
		local f = ply:EyeAngles():Forward()
		f.z = 0
		f:Normalize()
		return v:Dot(f) >= CONE, v
	end

	local derniers = {}
	hook.Add("EntityTakeDamage", "KvnPolice_Bouclier", function(cible, dmg)
		local w = enMain(cible)
		if not w then return end
		local genre
		if dmg:IsBulletDamage() or dmg:IsDamageType(DMG_BUCKSHOT) then genre = "balle"
		elseif dmg:IsExplosionDamage() then genre = "explosion"
		elseif dmg:IsDamageType(DMG_CLUB) or dmg:IsDamageType(DMG_SLASH) then genre = "melee" end
		if not genre then return end
		local source = dmg:GetAttacker()
		local origine
		if genre == "explosion" then
			origine = dmg:GetDamagePosition()
		elseif IsValid(source) and source ~= cible then
			origine = source.EyePos and source:EyePos() or source:GetPos()
		end
		if not origine then return end


		if genre == "balle" and JAMBES[cible:LastHitGroup()] then return end
		local devant, dir = deDevant(cible, origine)
		if not devant then return end
		local arrete = dmg:GetDamage() * (1 - PASSE[genre])
		dmg:ScaleDamage(PASSE[genre])

		local avant = w.KvnUsure or 0
		w.KvnUsure = avant + arrete
		local resistance = tonumber(w.KvnResistance) or RESISTANCE
		if w.KvnUsure >= resistance and not w.KvnCasse then
			w.KvnCasse = true
			local p = cible:WorldSpaceCenter() + dir * 18
			local ed = EffectData()
			ed:SetOrigin(p)
			ed:SetNormal(dir)
			ed:SetMagnitude(4)
			util.Effect("MetalSpark", ed, true, true)
			cible:EmitSound("physics/metal/metal_box_break" .. math.random(1, 2) .. ".wav", 80, 95, 1)
			cible:EmitSound("physics/glass/glass_largesheet_break" .. math.random(1, 3) .. ".wav", 75, 105, 0.8)
			if DarkRP and DarkRP.notify then
				DarkRP.notify(cible, 1, 6, "Ton bouclier a cédé. Tu en retrouves un neuf à ta prochaine apparition.")
			end

			local classe = w:GetClass()
			timer.Simple(0, function()
				if IsValid(cible) and IsValid(w) and w:GetOwner() == cible then cible:StripWeapon(classe) end
			end)
			return
		elseif avant < resistance / 2 and w.KvnUsure >= resistance / 2 and DarkRP and DarkRP.notify then
			DarkRP.notify(cible, 0, 4, "Ton bouclier est à moitié usé.")
		end
		local maintenant = CurTime()
		if (derniers[cible] or 0) > maintenant - 0.06 then return end
		derniers[cible] = maintenant
		w:SetImpact(maintenant)

		local p = cible:WorldSpaceCenter() + dir * 18 + Vector(0, 0, 6)
		local ed = EffectData()
		ed:SetOrigin(p)
		ed:SetNormal(dir)
		ed:SetMagnitude(genre == "explosion" and 3 or 1)
		util.Effect("MetalSpark", ed, true, true)
		cible:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 75, math.random(92, 108), 0.9)
	end)
	hook.Add("PlayerDisconnected", "KvnPolice_Bouclier", function(ply) derniers[ply] = nil end)
	return
end





local W2, H2, EP, RC = 10, 16, 0.7, 30
local CH_HAUT, CH_BAS = 2.6, 1.4
local FEN = { y0 = -6, y1 = 6, z0 = 7.2, z1 = 10.8 }
local JONC = 0.8

local function xAvant(y) return -(y * y) / (2 * RC) end
local function nAvant(y) return Vector(1, y / RC, 0):GetNormalized() end
local function hautDe(y, w, h, ch) return h - math.max(0, math.abs(y) - (w - ch)) end
local function basDe(y, w, h, ch) return -h + math.max(0, math.abs(y) - (w - ch)) end


local function bandes(w, ch1, ch2, fen)
	local l = { -w, w, -(w - ch1), w - ch1, -(w - ch2), w - ch2 }
	if fen then l[#l + 1], l[#l + 2] = fen.y0, fen.y1 end
	for y = -w + 2, w - 2, 2 do l[#l + 1] = y end
	table.sort(l)
	local r = {}
	for _, y in ipairs(l) do
		if #r == 0 or y - r[#r] > 0.01 then r[#r + 1] = y end
	end
	return r
end


local function face(MX, L, w, h, ch1, ch2, fen, dx, s)
	local ys = bandes(w, ch1, ch2, fen)
	for i = 1, #ys - 1 do
		local y0, y1 = ys[i], ys[i + 1]
		local x0, x1 = xAvant(y0) + dx, xAvant(y1) + dx
		local n0, n1 = nAvant(y0) * s, nAvant(y1) * s
		local nf = nAvant((y0 + y1) / 2) * s
		local b0, b1 = basDe(y0, w, h, ch2), basDe(y1, w, h, ch2)
		local t0, t1 = hautDe(y0, w, h, ch1), hautDe(y1, w, h, ch1)
		local function q(za0, za1, zb0, zb1)
			MX.QuadN(L, Vector(x0, y0, za0), Vector(x1, y1, za1), Vector(x1, y1, zb1), Vector(x0, y0, zb0), n0, n1, n1, n0, nf)
		end
		if fen and y0 >= fen.y0 - 0.001 and y1 <= fen.y1 + 0.001 then
			q(b0, b1, fen.z0, fen.z0)
			q(fen.z1, fen.z1, t0, t1)
		else
			q(b0, b1, t0, t1)
		end
	end
end


local function chants(MX, L)
	local ys = bandes(W2, CH_HAUT, CH_BAS, nil)
	for i = 1, #ys - 1 do
		local y0, y1 = ys[i], ys[i + 1]
		local x0, x1 = xAvant(y0), xAvant(y1)
		for _, bord in ipairs({ { hautDe, CH_HAUT, 1 }, { basDe, CH_BAS, -1 } }) do
			local z0, z1 = bord[1](y0, W2, H2, bord[2]), bord[1](y1, W2, H2, bord[2])
			local dy, dz = y1 - y0, z1 - z0
			local n = Vector(0, -dz, dy):GetNormalized()
			if n.z * bord[3] < 0 then n = -n end
			MX.Quad(L, Vector(x0, y0, z0), Vector(x1, y1, z1), Vector(x1 - EP, y1, z1), Vector(x0 - EP, y0, z0), n)
		end
	end
	for s = -1, 1, 2 do
		local y = s * W2
		local x = xAvant(y)
		local b, t = basDe(y, W2, H2, CH_BAS), hautDe(y, W2, H2, CH_HAUT)
		MX.Quad(L, Vector(x, y, b), Vector(x, y, t), Vector(x - EP, y, t), Vector(x - EP, y, b), Vector(0, s, 0))
	end

	local yf = bandes(-FEN.y0, 0, 0, nil)
	for i = 1, #yf - 1 do
		local y0, y1 = yf[i], yf[i + 1]
		if y0 >= FEN.y0 - 0.001 and y1 <= FEN.y1 + 0.001 then
			local x0, x1 = xAvant(y0), xAvant(y1)
			MX.Quad(L, Vector(x0, y0, FEN.z1), Vector(x1, y1, FEN.z1), Vector(x1 - EP, y1, FEN.z1), Vector(x0 - EP, y0, FEN.z1), Vector(0, 0, -1))
			MX.Quad(L, Vector(x0, y0, FEN.z0), Vector(x1, y1, FEN.z0), Vector(x1 - EP, y1, FEN.z0), Vector(x0 - EP, y0, FEN.z0), Vector(0, 0, 1))
		end
	end
	for s = -1, 1, 2 do
		local y = s > 0 and FEN.y1 or FEN.y0
		local x = xAvant(y)
		MX.Quad(L, Vector(x, y, FEN.z0), Vector(x, y, FEN.z1), Vector(x - EP, y, FEN.z1), Vector(x - EP, y, FEN.z0), Vector(0, -s, 0))
	end
end



local function galbe(MX, L, y0, y1, z0, z1, dx0, dx1, b)
	local ys = { y0 }
	local n = math.max(1, math.ceil((y1 - y0) / 2))
	for i = 1, n do ys[#ys + 1] = y0 + (y1 - y0) * i / n end
	local bas, haut = Vector(0, 0, -1), Vector(0, 0, 1)
	for i = 1, #ys - 1 do
		local ya, yb = ys[i], ys[i + 1]
		local na, nb, nf = -nAvant(ya), -nAvant(yb), -nAvant((ya + yb) / 2)
		local fa, fb = xAvant(ya) + dx1, xAvant(yb) + dx1
		local ca, cb = fa + b, fb + b
		local da, db = xAvant(ya) + dx0, xAvant(yb) + dx0
		MX.QuadN(L, Vector(fa, ya, z0 + b), Vector(fb, yb, z0 + b), Vector(fb, yb, z1 - b), Vector(fa, ya, z1 - b), na, nb, nb, na, nf)
		for _, cote in ipairs({ { z0, z0 + b, bas }, { z1, z1 - b, haut } }) do
			local zp, zf, nz = cote[1], cote[2], cote[3]
			local nc = (nf + nz):GetNormalized()
			MX.Quad(L, Vector(fa, ya, zf), Vector(fb, yb, zf), Vector(cb, yb, zp), Vector(ca, ya, zp), nc)
			MX.Quad(L, Vector(ca, ya, zp), Vector(cb, yb, zp), Vector(db, yb, zp), Vector(da, ya, zp), nz)
		end
	end
	for _, bout in ipairs({ { y0, -1 }, { y1, 1 } }) do
		local y, s = bout[1], bout[2]
		local nb = Vector(-y / RC * s, s, 0):GetNormalized()
		local f, d = xAvant(y) + dx1, xAvant(y) + dx0
		MX.Quad(L, Vector(f, y, z0 + b), Vector(f, y, z1 - b), Vector(d, y, z1), Vector(d, y, z0), nb)
	end
end


local function vitre(MX, L)
	local ys = bandes(-FEN.y0, 0, 0, nil)
	for i = 1, #ys - 1 do
		local y0, y1 = ys[i], ys[i + 1]
		if y0 >= FEN.y0 - 0.001 and y1 <= FEN.y1 + 0.001 then
			local x0, x1 = xAvant(y0) - EP / 2, xAvant(y1) - EP / 2
			for s = -1, 1, 2 do
				local n0, n1, nf = nAvant(y0) * s, nAvant(y1) * s, nAvant((y0 + y1) / 2) * s
				MX.QuadN(L, Vector(x0, y0, FEN.z0), Vector(x1, y1, FEN.z0), Vector(x1, y1, FEN.z1), Vector(x0, y0, FEN.z1),
					n0, n1, n1, n0, nf)
			end
		end
	end
end

local STUDIO_AVANT = {
	lumieres = { { pos = Vector(30, 26, 34), diffus = 0.6, brillance = 1.0 }, { pos = Vector(18, -34, 4), diffus = 0.25, brillance = 0.5 },
		{ pos = Vector(-10, 0, 40), diffus = 0.2, brillance = 0.6 } },
	oeil = Vector(44, 8, 10), ambiant = 0.3,
}
local STUDIO_DOS = {
	lumieres = { { pos = Vector(-24, 18, 30), diffus = 0.6, brillance = 0.9 }, { pos = Vector(-30, -20, 6), diffus = 0.24, brillance = 0.45 },
		{ pos = Vector(-8, -6, 44), diffus = 0.12, brillance = 0.7 } },
	oeil = Vector(-26, -8, 10), ambiant = 0.4,
}

local parts
local construire
local function demanderConstruction()
	if parts or not (KvnPolice and KvnPolice.Maille and KvnPolice.Maille.Lot) then return end
	local t = hook.GetTable().HUDPaint
	if t and t.KvnPolice_BouclierConstruire then return end
	hook.Add("HUDPaint", "KvnPolice_BouclierConstruire", function()
		hook.Remove("HUDPaint", "KvnPolice_BouclierConstruire")
		if not parts then construire() end
	end)
end

function construire()
	local MX = KvnPolice.Maille
	local plaque = MX.Lot(STUDIO_AVANT, { 0.075, 0.078, 0.085 }, { 30, 0.45 }, 0.06)
	local gomme = MX.Lot(STUDIO_AVANT, { 0.055, 0.055, 0.06 }, { 6, 0.05 }, 0.1)


	local tissu = MX.Lot(STUDIO_DOS, { 0.27, 0.275, 0.29 }, { 5, 0.05 }, 0.12)
	local panneau = MX.Lot(STUDIO_DOS, { 0.24, 0.245, 0.26 }, { 16, 0.22 }, 0.06)
	local gommeDos = MX.Lot(STUDIO_DOS, { 0.1, 0.1, 0.11 }, { 8, 0.14 }, 0.1)
	local metal = MX.Lot(STUDIO_DOS, { 0.3, 0.31, 0.33 }, { 30, 0.8 })
	local verre = MX.Lot(STUDIO_AVANT, { 0.05, 0.07, 0.09, 120 }, { 80, 1.0 })

	face(MX, gomme, W2, H2, CH_HAUT, CH_BAS, FEN, 0, 1)
	chants(MX, gomme)

	local m = JONC
	local fenP = { y0 = FEN.y0 - 0.55, y1 = FEN.y1 + 0.55, z0 = FEN.z0 - 0.55, z1 = FEN.z1 + 0.55 }
	face(MX, plaque, W2 - m, H2 - m, CH_HAUT - m * 0.586, CH_BAS - m * 0.586, fenP, 0.05, 1)

	face(MX, gommeDos, W2, H2, CH_HAUT, CH_BAS, FEN, -EP, -1)
	face(MX, panneau, W2 - m, H2 - m, CH_HAUT - m * 0.586, CH_BAS - m * 0.586, fenP, -EP - 0.05, -1)
	galbe(MX, tissu, -6.2, 7.4, -12.2, 4.6, -EP - 0.05, -EP - 0.6, 0.22)


	local yp = 1.5
	local xd = xAvant(yp) - EP - 0.6
	MX.Boite(gommeDos, Vector(xd - 1.6, yp, -2), Vector(0.34, 0.34, 2.5), 0.15)
	for _, z in ipairs({ -4.3, 0.3 }) do
		MX.Boite(metal, Vector(xd - 0.8, yp, z), Vector(0.8, 0.26, 0.26), 0.08)
		MX.Boite(metal, Vector(xd - 0.06, yp, z), Vector(0.06, 0.5, 0.5), 0.04)
	end
	MX.Boite(tissu, Vector(xd - 0.55, yp, -9), Vector(0.55, 2.5, 1.7), 0.42)
	MX.Boite(gommeDos, Vector(xd - 1.15, yp, -9), Vector(0.06, 2.62, 0.55), 0.03)
	MX.Boite(metal, Vector(xd - 1.24, yp - 1.7, -9), Vector(0.05, 0.32, 0.42), 0.03)

	for _, y in ipairs({ -7.4, 0, 7.4 }) do
		for _, z in ipairs({ 6.3, 11.7 }) do
			MX.Boite(metal, Vector(xAvant(y) - EP - 0.15, y, z), Vector(0.1, 0.19, 0.19), 0.08)
		end
	end
	vitre(MX, verre)
	local mats = {
		plaque = MX.Matiere("bouclier_plaque", MX.Bruit("plastique", 128, 210, 22), { ["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[0.07 0.07 0.08]" }),
		gomme = MX.Matiere("bouclier_gomme", MX.Bruit("gomme", 128, 190, 30)),
		tissu = MX.Matiere("bouclier_tissu", MX.Bruit("tissu", 128, 175, 46, 6000)),
		uni = MX.Matiere("uni"),
		verre = MX.Matiere("bouclier_verre", nil, { ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.28 0.31 0.36]",
			["$translucent"] = 1, ["$vertexalpha"] = 1 }),
	}
	parts = {
		{ MX.Construire(gomme), mats.gomme }, { MX.Construire(plaque), mats.plaque }, { MX.Construire(gommeDos), mats.gomme },
		{ MX.Construire(panneau), mats.plaque }, { MX.Construire(tissu), mats.tissu }, { MX.Construire(metal), mats.uni },
		{ MX.Construire(verre), mats.verre },
	}
end

function SWEP.ConstruireApercu() construire() end



local poseVue = CreateClientConVar("kvn_bouclier_pose", "0 0 0 0 0 0", false, false, "Décalage du bouclier en vue à la 1re personne")
local poseMonde = CreateClientConVar("kvn_bouclier_pose_monde", "0 0 0 0 0 0", false, false, "Décalage du bouclier vu des autres")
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



local VUE_P, VUE_A = Vector(27, 10.5, -10), Angle(2, 10, 0)

local MONDE_P = Vector(15, 2.5, -8)

local matrice = Matrix()
local function poser(pos, ang)
	matrice:SetTranslation(pos)
	matrice:SetAngles(ang)
end






local GRIS, GRIS_FAIBLE = Color(206, 210, 218, 120), Color(206, 210, 218, 80)
local POS_ETIQUETTE = Vector(xAvant(0) - EP - 0.69, 0, 3.6)
local ANG_ETIQUETTE = Vector(0, -1, 0):AngleEx(Vector(-1, 0, 0))
local function marquageDos(pos, ang, texte)
	local R = KvnPolice.Rendu
	if not (R and R.TexteEspace) then return end
	texte = texte or "GIGN"
	local lp, la = LocalToWorld(POS_ETIQUETTE, ANG_ETIQUETTE, pos, ang)
	cam.Start3D2D(lp, la, 0.012)
		local f1, f2 = R.Police("titre", 44), R.Police("fort", 28)
		local w1, w2 = R.LargeurEspace(texte, f1, 12), R.LargeurEspace("NIJ IIIA", f2, 6)
		R.TexteEspace(texte, f1, -w1 / 2, 0, GRIS, 12)
		R.TexteEspace("NIJ IIIA", f2, -w2 / 2, 52, GRIS_FAIBLE, 6)
	cam.End3D2D()
end

function SWEP:PreDrawViewModel(vm)
	vm:SetMaterial("Debug/hsv")
end

local function sortie(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end

function SWEP:PostDrawViewModel(vm)
	vm:SetMaterial("")
	if not parts then return demanderConstruction() end
	local MX = KvnPolice.Maille
	local maintenant = RealTime()

	local s = sortie((maintenant - (self.KvnSortie or 0)) / 0.4)
	local p = Vector(VUE_P)
	local a = Angle(VUE_A.p, VUE_A.y, VUE_A.r)
	p.z = p.z - (1 - s) * 16
	a.p = a.p + (1 - s) * 25
	local age = CurTime() - self:GetImpact()
	if age >= 0 and age < 0.25 then
		local f = 1 - age / 0.25
		p.x = p.x - 1.4 * f * f
		a.r = a.r + math.sin(age * 90) * 1.5 * f
	end
	local dp, da = lirePose(poseVue, cacheVue)
	p = p + dp
	a = Angle(a.p + da.p, a.y + da.y, a.r + da.r)
	local wp, wa = LocalToWorld(p, a, vm:GetPos(), vm:GetAngles())
	poser(wp, wa)
	MX.Dessiner(parts, matrice, MX.Lumiere(EyePos(), 0.5))
	marquageDos(wp, wa, self.KvnMarqueDos)
end

function SWEP:Holster()
	local ply = self:GetOwner()
	local vm = IsValid(ply) and ply.GetViewModel and ply:GetViewModel()
	if IsValid(vm) then vm:SetMaterial("") end
	return true
end



local OR, BLANC = Color(214, 178, 96, 235), Color(226, 230, 236, 150)
local LETTRES = { "R", "A", "I", "D" }
local function marquage(pos, ang, lettres)
	local R = KvnPolice.Rendu
	if not R then return end
	lettres = istable(lettres) and lettres or LETTRES
	local police = R.Police("titre", 120)
	surface.SetFont(police)
	local pas = 3.15
	local milieu = (#lettres + 1) / 2
	for i, l in ipairs(lettres) do
		local y = (i - milieu) * pas
		local x = xAvant(y) + 0.09
		local tangente = Vector(-y / RC, 1, 0):GetNormalized()
		local lp, la = LocalToWorld(Vector(x, y, 3.4), tangente:AngleEx(nAvant(y)), pos, ang)
		cam.Start3D2D(lp, la, 0.03)
			draw.SimpleText(l, police, 0, 0, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		cam.End3D2D()
	end
	local lp, la = LocalToWorld(Vector(xAvant(0) + 0.09, 0, -1.2), Vector(0, 1, 0):AngleEx(Vector(1, 0, 0)), pos, ang)
	cam.Start3D2D(lp, la, 0.012)
		local f = R.Police("fort", 46)
		local w = R.LargeurEspace("GENDARMERIE DE KAVEN", f, 6)
		R.TexteEspace("GENDARMERIE DE KAVEN", f, -w / 2, 0, BLANC, 6)
	cam.End3D2D()
end

function SWEP:DrawWorldModel()
	if not parts then return demanderConstruction() end
	local MX = KvnPolice.Maille
	local ply = self:GetOwner()
	local pos, ang
	if IsValid(ply) then
		local os_ = ply:LookupBone("ValveBiped.Bip01_Spine2")
		local bp = os_ and ply:GetBonePosition(os_)
		if bp then
			local ea = ply:EyeAngles()
			ang = Angle(math.Clamp(ea.p, -30, 30) * 0.4, ea.y, 0)
			pos = LocalToWorld(MONDE_P, Angle(0, 0, 0), bp, ang)
		end
	end
	if not pos then pos, ang = self:GetPos(), self:GetAngles() end
	local dp, da = lirePose(poseMonde, cacheMonde)
	pos, ang = LocalToWorld(dp, da, pos, ang)
	poser(pos, ang)
	MX.Dessiner(parts, matrice, MX.Lumiere(pos))
	marquage(pos, ang, self.KvnLettres)
	marquageDos(pos, ang, self.KvnMarqueDos)
end

