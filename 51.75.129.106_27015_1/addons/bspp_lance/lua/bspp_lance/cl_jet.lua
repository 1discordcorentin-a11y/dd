-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_jet.lua
local CONFIG = BsppLance.Config
local MAT_JET = Material("bspp_lance/jet")
local BRUME = "bspp_lance/brume"
local GOUTTE = "bspp_lance/goutte"
local FILET = "bspp_lance/filet"
local MAT_NAPPE = Material("bspp_lance/nappe")
local FLAQUE_MOUSSE = "bspp_lance/mousse"

local INTERVALLE_PAQUET = 1 / 40
local PAQUETS_MAX = 110
local VIE_PAQUET = 2.4
local PRESSION_MIN = 4
local DISTANCE_RENDU = 5000 ^ 2
local INTERVALLE_ECLABOUSSURE = 0.035
local BRUME_PAR_SECONDE = 95
local GRAVITE = BsppLance.GRAVITE_JET

local jets = {}
local emetteur

local function Emetteur(pos)
	if not IsValid(emetteur) then emetteur = ParticleEmitter(pos) end
	emetteur:SetPos(pos)

	return emetteur
end

local function SortieBuse(arme)
	if arme.EstExtincteurBsppLance then return BsppLance.SortieExtincteur(arme) end

	local porteur = arme:GetOwner()

	if porteur == LocalPlayer() and not porteur:ShouldDrawLocalPlayer() then
		return BsppLance.BuseEnVue(porteur)
	end

	local pos, ang = BsppLance.PoseEnMain(porteur)

	return pos + ang:Forward() * BsppLance.OBJETS.lance.avant, ang:Forward()
end

local LUMIERE_EAU_MIN = 0.3
local teinte = Color(255, 255, 255)

local function ReglerTeinte(pos, mousse)
	local r, g, b = BsppLance.Eclairage(pos)
	local blanc = mousse and 255 or 238
	teinte.r = blanc * math.max(r, LUMIERE_EAU_MIN)
	teinte.g = (blanc + 4) * math.max(g, LUMIERE_EAU_MIN)
	teinte.b = 255 * math.max(b, LUMIERE_EAU_MIN * 1.05)
end

local function Particule(pos, matiere, vie, taille, tailleFin, alpha)
	local p = Emetteur(pos):Add(matiere, pos)
	if not p then return end

	p:SetDieTime(vie)
	p:SetStartAlpha(alpha)
	p:SetEndAlpha(0)
	p:SetStartSize(taille)
	p:SetEndSize(tailleFin)
	p:SetRoll(math.Rand(0, 360))
	p:SetColor(teinte.r, teinte.g, teinte.b)

	return p
end

local GRAVITE_GOUTTE = Vector(0, 0, -600)
local GRAVITE_BRUME = Vector(0, 0, -60)

local function Eclabousser(pos, normale, force, mousse)
	ReglerTeinte(pos + normale * 6, mousse)

	for _ = 1, 4 do
		local filet = Particule(pos + normale * 2, FILET, math.Rand(0.25, 0.55), 1.5, math.Rand(5, 10), 190)

		if filet then
			filet:SetVelocity((normale * math.Rand(0.4, 1) + VectorRand() * 0.95) * math.Rand(90, 260) * force)
			filet:SetGravity(GRAVITE_GOUTTE)
			filet:SetStartLength(4)
			filet:SetEndLength(math.Rand(14, 28))
		end
	end

	for _ = 1, 4 do
		local goutte = Particule(pos + normale * 2, GOUTTE, math.Rand(0.4, 0.9), math.Rand(0.4, 1.1), 0.3, 230)

		if goutte then
			goutte:SetVelocity((normale + VectorRand() * 0.9) * math.Rand(80, 280) * force)
			goutte:SetGravity(GRAVITE_GOUTTE)
		end
	end

	local brume = Particule(pos + normale * 6, BRUME, math.Rand(0.7, 1.3), 9, 48 * force + 18, mousse and 100 or 24)

	if brume then
		brume:SetVelocity(normale * 70 * force + VectorRand() * 50)
		brume:SetGravity(GRAVITE_BRUME)
		brume:SetAirResistance(90)
	end

	if not mousse or math.random() > 0.35 then return end

	local tas = Particule(pos + normale * 3 + VectorRand() * 10, FLAQUE_MOUSSE, math.Rand(9, 14), 7, 13, 235)
	if tas then tas:SetRollDelta(0) end
end

local function Filets(jet, pos, direction, vitesse, infos, dt)
	local cone = infos.cone
	local ouverture = math.tan(math.rad(cone))
	local vie = math.min(jet.vieImpact or 10, cone > 0 and 0.9 or 1.5)
	jet.cumulFilets = (jet.cumulFilets or 0) + dt * (cone > 0 and 260 or 170) * jet.finesse

	while jet.cumulFilets > 1 do
		jet.cumulFilets = jet.cumulFilets - 1

		local ecart = VectorRand() * 0.016

		if cone > 0 then
			local tour = math.Rand(0, math.pi * 2)
			local bord = ouverture * math.Rand(0.55, 1.05)
			ecart = jet.droite * (math.cos(tour) * bord) + jet.haut * (math.sin(tour) * bord)
		end

		local avance = math.Rand(0, dt) * vitesse
		local filet = Particule(
			pos + direction * avance,
			FILET,
			vie * math.Rand(0.85, 1),
			(cone > 0 and 0.35 or 0.7) * jet.finesse,
			(cone > 0 and math.Rand(2, 5) or math.Rand(4, 9)) * jet.finesse,
			cone > 0 and 105 or 205
		)

		if filet then
			filet:SetVelocity((direction + ecart) * vitesse * math.Rand(0.94, 1.03))
			filet:SetGravity(Vector(0, 0, -GRAVITE))
			filet:SetAirResistance(cone > 0 and 60 or 6)
			filet:SetStartLength(6)
			filet:SetEndLength(math.Rand(25, 55))
			filet:SetRoll(0)
		end
	end
end

local function Embruns(jet, dt)
	local liste = jet.paquets
	if #liste < 3 then return end

	jet.cumulEmbruns = (jet.cumulEmbruns or 0) + dt * 26 * jet.finesse

	while jet.cumulEmbruns > 1 do
		jet.cumulEmbruns = jet.cumulEmbruns - 1
		local paquet = liste[math.random(#liste)]
		local taille = 3 + paquet.age * 14
		local brume = Particule(paquet.pos + VectorRand() * 2, BRUME, math.Rand(0.6, 1.1), taille * 1.4, taille * 4.5, 24)

		if brume then
			brume:SetVelocity(paquet.vel * 0.45 + VectorRand() * 18)
			brume:SetGravity(Vector(0, 0, -110))
			brume:SetAirResistance(70)
		end

		local goutte = Particule(paquet.pos, GOUTTE, 0.9, math.Rand(0.35, 0.8), 0.3, 220)

		if goutte then
			goutte:SetVelocity(paquet.vel * math.Rand(0.75, 0.95) + VectorRand() * 35)
			goutte:SetGravity(GRAVITE_GOUTTE)
		end
	end
end

local function Brouillard(pos, direction, vitesse, infos, mousse)
	local ouverture = math.tan(math.rad(infos.cone))
	local p = Particule(pos, BRUME, math.Rand(0.9, 1.5), 4, 45 + 95 * ouverture, mousse and 90 or 30)
	if not p then return end

	p:SetVelocity((direction + VectorRand() * ouverture * 0.8) * vitesse * math.Rand(0.55, 1.1))
	p:SetRollDelta(math.Rand(-0.8, 0.8))
	p:SetGravity(Vector(0, 0, -GRAVITE * 0.45))
	p:SetAirResistance(50 + infos.cone * 3)
end

local function NouveauPaquet(jet, pos, direction, vitesse, pression)
	local liste = jet.paquets
	if #liste >= PAQUETS_MAX then table.remove(liste, 1) end

	liste[#liste + 1] = {
		pos = Vector(pos),
		vel = direction * vitesse * math.Rand(0.98, 1.02),
		age = 0,
		epaisseur = math.Rand(0.65, 1.35),
		densite = math.Rand(0.45, 1),
		pression = pression,
		rupture = CurTime() - (jet.dernierPaquet or 0) > INTERVALLE_PAQUET * 6,
	}
	jet.dernierPaquet = CurTime()
end

local trace = {}
local donneesTrace = {output = trace, mask = MASK_SHOT}

local function Impact(jet, paquet)
	jet.vieImpact = jet.vieImpact and Lerp(0.3, jet.vieImpact, paquet.age) or paquet.age
	jet.impact = {
		pos = Vector(trace.HitPos),
		normale = Vector(trace.HitNormal),
		temps = CurTime(),
		force = math.Clamp(paquet.pression / 110, 0.2, 1),
	}

	if CurTime() > (jet.prochaineEclaboussure or 0) then
		jet.prochaineEclaboussure = CurTime() + INTERVALLE_ECLABOUSSURE
		Eclabousser(trace.HitPos, trace.HitNormal, math.Clamp(paquet.pression / 100, 0.2, 1.6), jet.mousse)
	end

end

local function AvancerPaquets(jet, dt)
	local liste = jet.paquets
	local garde = 0

	donneesTrace.filter = jet.porteur

	for i = 1, #liste do
		local paquet = liste[i]
		local suivant = paquet.pos + paquet.vel * dt

		donneesTrace.start = paquet.pos
		donneesTrace.endpos = suivant
		util.TraceLine(donneesTrace)

		paquet.age = paquet.age + dt

		if trace.Hit then
			Impact(jet, paquet)
		elseif paquet.age < VIE_PAQUET then
			paquet.pos = suivant
			paquet.vel.z = paquet.vel.z - GRAVITE * dt
			garde = garde + 1
			liste[garde] = paquet
		end
	end

	for i = #liste, garde + 1, -1 do
		liste[i] = nil
	end
end

local DUREE_IMPACT = 0.3

local function EntiteEcho(jet)
	if IsValid(jet.echo) then return jet.echo end

	jet.echo = ents.CreateClientside("bspp_lance_rendu")
	jet.echo:Spawn()

	return jet.echo
end

local function Sonoriser(jet, porteur, pression)
	local force = pression < PRESSION_MIN and 0 or math.Clamp(pression / 110, 0.2, 1)
	local hauteur = math.Clamp(82 + pression * 0.16, 82, 125) + (1 - (jet.finesse or 1)) * 40
	local sons = CONFIG.Sons

	BsppLance.ReglerSon(jet, "jet", porteur, sons.jet, force, hauteur)
	BsppLance.ReglerSon(jet, "souffle", porteur, sons.souffle, jet.finesse == 1 and force or 0, hauteur + 15)
end

local function SonoriserImpact(jet)
	local impact = jet.impact
	local actif = impact and CurTime() - impact.temps < DUREE_IMPACT
	if not actif and not IsValid(jet.echo) then return end

	local echo = EntiteEcho(jet)
	if actif then echo:SetPos(impact.pos + impact.normale * 4) end
	BsppLance.ReglerSon(jet, "impact", echo, CONFIG.Sons.impact, actif and impact.force or 0, 105)
end

local function Oublier(arme, jet)
	BsppLance.CouperSons(jet)
	if IsValid(jet.echo) then SafeRemoveEntityDelayed(jet.echo, 1) end
	jets[arme] = nil
end

local function Projeter(jet, arme, pression, dt)
	local mode = arme:GetMode()
	local infos = BsppLance.Modes[mode]
	local pos, direction = SortieBuse(arme)
	local vitesse = BsppLance.VitesseJet(pression, mode)

	jet.cumul = (jet.cumul or 0) + dt
	jet.droite, jet.haut = direction:Angle():Right(), direction:Angle():Up()
	if not jet.impact or CurTime() - jet.impact.temps > 0.3 then jet.vieImpact = nil end

	ReglerTeinte(pos + direction * 60, jet.mousse)
	Filets(jet, pos, direction, vitesse, infos, dt)

	if infos.cone > 0 then
		local intervalle = 1 / BRUME_PAR_SECONDE

		while jet.cumul > intervalle do
			jet.cumul = jet.cumul - intervalle
			Brouillard(pos, direction, vitesse, infos, jet.mousse)
		end

		if CurTime() - (jet.dernierPaquet or 0) > 0.08 then
			NouveauPaquet(jet, pos, direction, vitesse, pression)
			jet.paquets[#jet.paquets].cache = true
		end

		return
	end

	while jet.cumul > INTERVALLE_PAQUET do
		jet.cumul = jet.cumul - INTERVALLE_PAQUET
		NouveauPaquet(jet, pos, direction, vitesse, pression)
	end

	Embruns(jet, dt)
	jet.buse = pos
end

local function ActualiserArme(arme, dt)
	local porteur = arme:GetOwner()
	if not IsValid(porteur) or not porteur:IsPlayer() then return end

	local pression, _, mousse = arme:EtatJetBspp()
	local jet = jets[arme]
	if not jet and pression < PRESSION_MIN then return end
	if porteur:GetPos():DistToSqr(EyePos()) > DISTANCE_RENDU then pression = 0 end

	jet = jet or {paquets = {}}
	jets[arme] = jet
	jet.porteur = porteur
	jet.finesse = arme.FinesseJet or 1
	jet.mousse = mousse or jet.mousse and pression < PRESSION_MIN

	Sonoriser(jet, porteur, pression)

	if pression < PRESSION_MIN then
		jet.buse = nil

		return
	end

	Projeter(jet, arme, math.min(pression, 250), math.min(dt, 0.1))

	if porteur == LocalPlayer() and pression > CONFIG.PressionDanger then
		util.ScreenShake(porteur:GetPos(), 1.5, 8, 0.15, 60)
	end
end

hook.Add("Think", "bspp/lance/simuler-jets", function()
	local dt = FrameTime()
	if dt <= 0 then return end

	for _, ply in player.Iterator() do
		local arme = ply:GetActiveWeapon()
		if IsValid(arme) and arme.EtatJetBspp then ActualiserArme(arme, dt) end
	end

	for arme, jet in pairs(jets) do
		AvancerPaquets(jet, math.min(dt, 0.1))
		SonoriserImpact(jet)

		local porteur = IsValid(arme) and arme:GetOwner()
		local inactif = not IsValid(porteur) or porteur:GetActiveWeapon() ~= arme

		if inactif then
			Sonoriser(jet, nil, 0)
			jet.buse = nil
			if #jet.paquets == 0 then Oublier(arme, jet) end
		end
	end
end)

local couleur = Color(255, 255, 255)

local COUCHES = {
	{largeur = 1.3, ouverture = 3.2, alpha = 170},
	{largeur = 2.1, ouverture = 10, alpha = 95},
	{largeur = 3, ouverture = 26, alpha = 34},
}

local function DessinerNappe(jet)
	local impact = jet.impact
	local age = impact and CurTime() - impact.temps or 1
	if age > 0.25 then return end

	ReglerTeinte(impact.pos + impact.normale * 6, jet.mousse)
	teinte.a = 120 * (1 - age / 0.25)
	render.SetMaterial(MAT_NAPPE)

	for _ = 1, 2 do
		local taille = math.Rand(22, 48) * jet.finesse
		render.DrawQuadEasy(impact.pos + impact.normale * 1.2, impact.normale, taille, taille, teinte, math.Rand(0, 360))
	end

	teinte.a = 255
end

local function DessinerRuban(jet, premier, dernier, couche, lr, lg, lb)
	local liste = jet.paquets
	local versBuse = dernier == #liste and jet.buse ~= nil
	local points = dernier - premier + 1 + (versBuse and 1 or 0)
	if points < 2 then return end

	local defilement = CurTime() * -6
	local blanc = jet.mousse and 255 or 225

	render.StartBeam(points)

	for i = premier, dernier do
		local paquet = liste[i]
		local fondu = 1 - paquet.age / VIE_PAQUET

		couleur:SetUnpacked(blanc * lr, (blanc + 5) * lg, 255 * lb, couche.alpha * fondu * paquet.densite)
		render.AddBeam(
			paquet.pos,
			(couche.largeur + couche.ouverture * paquet.age) * paquet.epaisseur * jet.finesse,
			paquet.age * 5 + defilement,
			couleur
		)
	end

	if versBuse then
		couleur:SetUnpacked(blanc * lr, (blanc + 5) * lg, 255 * lb, couche.alpha)
		render.AddBeam(jet.buse, couche.largeur * 0.7 * jet.finesse, defilement, couleur)
	end

	render.EndBeam()
end

local function DessinerJet(jet)
	DessinerNappe(jet)

	local liste = jet.paquets
	if #liste == 0 or liste[#liste].cache then return end

	local lr, lg, lb = BsppLance.Eclairage(liste[math.ceil(#liste / 2)].pos)
	lr, lg, lb = math.max(lr, LUMIERE_EAU_MIN), math.max(lg, LUMIERE_EAU_MIN), math.max(lb, LUMIERE_EAU_MIN)
	render.SetMaterial(MAT_JET)

	local premier = 1

	for i = 2, #liste + 1 do
		if i > #liste or liste[i].rupture then
			for _, couche in ipairs(COUCHES) do
				DessinerRuban(jet, premier, i - 1, couche, lr, lg, lb)
			end

			premier = i
		end
	end
end

hook.Add("PostDrawTranslucentRenderables", "bspp/lance/dessiner-jets", function(_, _, ciel3d)
	if BsppLance.RenduInutile(ciel3d) then return end

	for _, jet in pairs(jets) do
		DessinerJet(jet)
	end
end)

