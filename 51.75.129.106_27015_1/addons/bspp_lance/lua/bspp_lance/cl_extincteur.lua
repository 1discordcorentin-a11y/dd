-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_extincteur.lua
local CONFIG = BsppLance.Config
local S = BsppLance.S
local THEME = BsppLance.Theme
local OS = "ValveBiped.Bip01_"
local NOIR = Color(30, 30, 32)
local RAYON_TUYAU = 0.7
local BUSE_AVANT = 6.2
local BUSE_ARRIERE = -2.1

function BsppLance.ExtincteurEnMain(ply)
	local arme = IsValid(ply) and ply:GetActiveWeapon()
	if IsValid(arme) and arme.EstExtincteurBsppLance then return arme end
end

function BsppLance.DessinerExtincteur(id, pos, ang, accroche)
	BsppLance.DessinerModele("extincteur_" .. id, pos, ang)
	if accroche then BsppLance.DessinerModele("extincteur_" .. id .. "_tuyau", pos, ang) end
end

local MAIN_REPOS = Vector(14.53, -7.66, -7.82)
local BUSE_VUE = Vector(20, -7, -3.7)
local BRAS_GAUCHE = Vector(-1.4, -1, 3.6)
local BUSE_BAISSEE = Vector(-1.5, -0.4, -2)
local PIQUE_REPOS = 12
local VITESSE_LEVER = 6
local BRAS_DROIT_CACHE = 60
local COURBE = {Vector(-4, -0.3, -0.8), Vector(-8, -1.6, -4), Vector(-12, -3.6, -10), Vector(-16, -6, -19)}

local leve = 0

local function DecalageRepos()
	return BUSE_BAISSEE * (1 - leve)
end

local function DecalerOs(vm, os, decalage)
	local m = vm:GetBoneMatrix(os)
	if not m then return end

	m:SetTranslation(m:GetTranslation() + decalage)
	vm:SetBoneMatrix(os, m)
end

function BsppLance.BrasExtincteurVue(vm, nombre)
	local joueur = LocalPlayer()
	if vm ~= joueur:GetViewModel() or not BsppLance.ExtincteurEnMain(joueur) then return end

	local droite = vm:LookupBone(OS .. "R_Hand")
	local m = droite and vm:GetBoneMatrix(droite)
	if m then vm.bsppLanceMain = m:GetTranslation() end

	local ang = vm:GetAngles()
	local d = BRAS_GAUCHE + DecalageRepos()
	local versGauche = ang:Forward() * d.x - ang:Right() * d.y + ang:Up() * d.z
	local versBas = ang:Up() * -BRAS_DROIT_CACHE

	local bras = BsppLance.OsDesBras(vm, nombre)

	for _, os in ipairs(bras.gauche) do
		DecalerOs(vm, os, versGauche)
	end

	for _, os in ipairs(bras.droite) do
		DecalerOs(vm, os, versBas)
	end
end

local function Vibration(arme)
	if not arme:EnMarche() then return vector_origin end

	local t = CurTime() * 40

	return Vector(math.sin(t * 1.3), math.sin(t), math.cos(t * 0.8)) * 0.05
end

function BsppLance.DessinerExtincteurVue(vm, arme)
	BsppLance.SuivreBrasVue(vm)
	if not vm.bsppLanceMain then return end

	leve = math.Approach(leve, arme:EnMarche() and 1 or 0, FrameTime() * VITESSE_LEVER)

	local base, ang = vm:GetPos(), vm:GetAngles()
	local main = WorldToLocal(vm.bsppLanceMain, angle_zero, base, ang)
	local origine = BUSE_VUE + DecalageRepos() + (main - MAIN_REPOS) + Vibration(arme)
	local pos, angBuse = LocalToWorld(origine, Angle(PIQUE_REPOS * (1 - leve), 0, 0), base, ang)

	BsppLance.DessinerModele("extincteur_buse", pos, angBuse)

	local points = {pos + angBuse:Forward() * BUSE_ARRIERE}
	local depart = WorldToLocal(points[1], angle_zero, base, ang)

	for i, q in ipairs(COURBE) do
		points[i + 1] = LocalToWorld(depart + q, angle_zero, base, ang)
	end

	BsppLance.DessinerSouple(points, -angBuse:Forward(), RAYON_TUYAU, NOIR)
end

local PAUME = 3.2
local BOUTEILLE_PENCHEE = -8
local ECART_JAMBE = 1.4
local POIGNET = Vector(13, 6, -3)
local BUSE_PAUME = Vector(5, 1.7, 0.4)
local VALVE = Vector(-5.1, 0, 0.3)
local MOU_TUYAU = 7

local function Decaler(pos, ang, d)
	return pos + ang:Forward() * d.x + ang:Right() * d.y + ang:Up() * d.z
end

local function PositionOs(ply, nom)
	local os = ply:LookupBone(OS .. nom)
	local m = os and ply:GetBoneMatrix(os)

	return m and m:GetTranslation(), m
end

local function PoignetVoulu(ply, ang)
	local epaule = PositionOs(ply, "L_UpperArm") or ply:GetShootPos() - ang:Up() * 12 - ang:Right() * 6

	return Decaler(epaule, ang, POIGNET)
end

local function PoseBuse(ply)
	local ang = ply:EyeAngles()

	return Decaler(PoignetVoulu(ply, ang), ang, BUSE_PAUME), ang
end

function BsppLance.BrasExtincteur(ply)
	local arme = BsppLance.ExtincteurEnMain(ply)
	if arme and arme:EnMarche() then BsppLance.PlierBras(ply, PoignetVoulu(ply, ply:EyeAngles()), true) end
end

local function PoseBouteille(ply)
	local corps = ply:GetRenderAngles() or ply:EyeAngles()
	local ang = Angle(BOUTEILLE_PENCHEE, corps.y, 0)
	local main, m = PositionOs(ply, "R_Hand")
	local pos = main and main + m:GetForward() * PAUME or ply:GetPos() + Vector(0, 0, 30) + ang:Right() * 9

	return pos + ang:Right() * ECART_JAMBE, ang
end

function BsppLance.DessinerExtincteurPorte(arme, ply)
	local id = arme:Infos().id
	local jet = arme:EnMarche()
	local pos, ang = PoseBouteille(ply)

	BsppLance.DessinerExtincteur(id, pos, ang, not jet)
	if not jet then return end

	local buse, angBuse = PoseBuse(ply)
	BsppLance.DessinerModele("extincteur_buse", buse, angBuse)

	local depart = LocalToWorld(VALVE, angle_zero, pos, ang)
	local fin = buse + angBuse:Forward() * BUSE_ARRIERE
	local milieu = (depart + fin) / 2 - Vector(0, 0, MOU_TUYAU)

	BsppLance.DessinerSouple({
		depart,
		depart - ang:Forward() * 4 - Vector(0, 0, 2),
		milieu,
		fin - angBuse:Forward() * 4 - Vector(0, 0, 1.5),
		fin,
	}, -ang:Forward(), RAYON_TUYAU, NOIR)
end

function BsppLance.SortieExtincteur(arme)
	local porteur = arme:GetOwner()

	if porteur == LocalPlayer() and not porteur:ShouldDrawLocalPlayer() then
		return BsppLance.BuseEnVue(porteur, BUSE_VUE, BUSE_AVANT)
	end

	local pos, ang = PoseBuse(porteur)

	return pos + ang:Forward() * BUSE_AVANT, ang:Forward()
end

local BRUME = "bspp_lance/brume"
local COULEUR_POUDRE = Color(250, 245, 222)
local LUMIERE_MIN = 0.22
local NUAGES_PAR_SECONDE = 70
local JETS_PAR_SECONDE = 55
local VITESSE_POUDRE = 520
local OUVERTURE = 0.13
local REBOND = 0.12
local DISTANCE_RENDU = 3500 ^ 2

local nuages = {}
local emetteur

local function Emetteur(pos)
	if not IsValid(emetteur) then emetteur = ParticleEmitter(pos) end
	emetteur:SetPos(pos)

	return emetteur
end

local function Bouffee(pos, vitesse, vie, taille, tailleFin, alpha, r, g, b)
	local p = emetteur:Add(BRUME, pos)
	if not p then return end

	p:SetVelocity(vitesse)
	p:SetDieTime(vie)
	p:SetStartAlpha(alpha)
	p:SetEndAlpha(0)
	p:SetStartSize(taille)
	p:SetEndSize(tailleFin)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.6, 0.6))
	p:SetColor(COULEUR_POUDRE.r * r, COULEUR_POUDRE.g * g, COULEUR_POUDRE.b * b)

	return p
end

local function Souffler(etat, arme, dt)
	local pos, direction = BsppLance.SortieExtincteur(arme)
	local r, g, b = BsppLance.Eclairage(pos + direction * 50)
	r, g, b = math.max(r, LUMIERE_MIN), math.max(g, LUMIERE_MIN), math.max(b, LUMIERE_MIN)
	Emetteur(pos)

	etat.jets = (etat.jets or 0) + dt * JETS_PAR_SECONDE
	etat.nuages = (etat.nuages or 0) + dt * NUAGES_PAR_SECONDE

	while etat.jets > 1 do
		etat.jets = etat.jets - 1
		local vitesse = (direction + VectorRand() * OUVERTURE * 0.5) * VITESSE_POUDRE * 1.2
		local p = Bouffee(pos + direction * math.Rand(0, 8), vitesse, math.Rand(0.25, 0.4), 1.5, 16, 190, r, g, b)
		if p then p:SetAirResistance(90) end
	end

	while etat.nuages > 1 do
		etat.nuages = etat.nuages - 1
		local vitesse = (direction + VectorRand() * OUVERTURE) * VITESSE_POUDRE * math.Rand(0.6, 1.1)
		local p = Bouffee(
			pos + direction * 10, vitesse, math.Rand(1.6, 3.4), 5, math.Rand(38, 72), math.Rand(80, 135), r, g, b
		)

		if p then
			p:SetAirResistance(150)
			p:SetGravity(Vector(math.Rand(-8, 8), math.Rand(-8, 8), math.Rand(-34, -10)))
			p:SetCollide(true)
			p:SetBounce(REBOND)
		end
	end
end

hook.Add("Think", "bspp/lance/souffler-poudre", function()
	local dt = math.min(FrameTime(), 0.1)
	if dt <= 0 then return end

	for _, ply in player.Iterator() do
		local arme = BsppLance.ExtincteurEnMain(ply)
		local actif = arme and arme:Infos().id == "poudre" and arme:EnMarche()

		if actif and ply:GetPos():DistToSqr(EyePos()) < DISTANCE_RENDU then
			local etat = nuages[arme] or {}
			nuages[arme] = etat
			etat.temps = CurTime()
			Souffler(etat, arme, dt)
			BsppLance.ReglerSon(etat, "poudre", ply, CONFIG.Sons.poudre, 1, 105)
		end
	end

	for arme, etat in pairs(nuages) do
		if etat.temps ~= CurTime() then
			BsppLance.CouperSons(etat)
			nuages[arme] = nil
		end
	end
end)

local PORTEE_PRISE = 85

local function DessinerJauge(arme)
	local charge = arme:GetCharge()
	local w, h = S(270), S(62)
	local x, y = ScrW() / 2 - w / 2, ScrH() - h - S(36)
	local couleur = charge < 0.25 and THEME.Accent or arme:Infos().id == "eau" and THEME.Bleu or THEME.Texte

	BsppLance.DessinerPlaque(x, y, w, h, S(6), THEME.FondLeger)
	BsppLance.DessinerIcone("extincteur", x + S(12), y + S(11), S(22), THEME.Texte)
	draw.SimpleText(arme:Infos().nom, "BsppLanceMenuTexte", x + S(44), y + S(12), THEME.Texte)
	draw.SimpleText(
		math.ceil(charge * 100) .. " %", "BsppLanceMenuPetit", x + w - S(14), y + S(14), couleur, TEXT_ALIGN_RIGHT
	)

	local largeur = w - S(28)
	draw.RoundedBox(S(3), x + S(14), y + S(43), largeur, S(7), THEME.Trait)
	if charge > 0 then draw.RoundedBox(S(3), x + S(14), y + S(43), largeur * charge, S(7), couleur) end
end

hook.Add("HUDPaint", "bspp/lance/interface-extincteur", function()
	local ply = LocalPlayer()
	if not ply:Alive() or ply:InVehicle() then return end

	local arme = BsppLance.ExtincteurEnMain(ply)
	if arme then DessinerJauge(arme) end
	if BsppLance.ExtincteurDe(ply) or not CONFIG.ExtincteurPourTous and not BsppLance.PeutUtiliser(ply) then return end

	local trace = ply:GetEyeTrace()
	local ent = trace.Entity
	if not IsValid(ent) or not ent.EstExtincteurBsppLance or trace.HitPos:Distance(ply:GetShootPos()) > PORTEE_PRISE then
		return
	end

	local ecran = (ent:GetPos() + Vector(0, 0, 8)):ToScreen()
	if ecran.visible then BsppLance.DessinerTouche("E", ent:Infos().nom, ecran.x, ecran.y - S(40)) end
end)

