-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_lance_pompe.lua
AddCSLuaFile()

local CONFIG = BsppLance.Config

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pompe de camion"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

local FLOTTANTS = {
	"Regime", "Sortie", "Entree", "Debit", "Eau", "Mousse", "Temperature",
	"Vanne1", "Vanne2", "Vanne3", "Vanne4",
	"Pression1", "Pression2", "Pression3", "Pression4",
	"Debit1", "Debit2", "Debit3", "Debit4",
	"RegimeVoulu",
}
local BOOLEENS = {
	"Prise", "Citerne", "Borne", "Remplissage", "Panne",
	"MousseLigne1", "MousseLigne2", "MousseLigne3", "MousseLigne4",
}

function ENT:SetupDataTables()
	for i, nom in ipairs(FLOTTANTS) do
		self:NetworkVar("Float", i - 1, nom)
	end

	for i, nom in ipairs(BOOLEENS) do
		self:NetworkVar("Bool", i - 1, nom)
	end

	self:NetworkVar("String", 0, "NomVehicule")
end

function ENT:Vanne(i) return self["GetVanne" .. i](self) end
function ENT:Pression(i) return self["GetPression" .. i](self) end
function ENT:DebitLigne(i) return self["GetDebit" .. i](self) end
function ENT:MousseActive(i) return self["GetMousseLigne" .. i](self) end

function ENT:PointsModele()
	local camion = self:GetParent()
	if not IsValid(camion) then return end

	local parNom = BsppLance.PointsParNom[self:GetNomVehicule()]
	if parNom then return parNom end

	return BsppLance.Points[string.lower(camion:GetModel() or "")]
end

function ENT:SansPompe()
	local points = self:PointsModele()

	return points ~= nil and points.sansPompe == true
end

-- 31/12 (Liberty Paris) : réserve d'eau par engin. Par défaut celle de sh_config.lua (CapaciteEau, la même pour tous) ;
-- un modèle de camion peut avoir la sienne : champ « capaciteEau », en litres, dans ses points d'accroche.
local LITRES_PAR_GALLON = 3.78541

function ENT:CapaciteEau()
	local points = self:PointsModele()
	local propre = points and tonumber(points.capaciteEau)

	return propre and propre / LITRES_PAR_GALLON or CONFIG.CapaciteEau
end

function ENT:PosPoint(ligne)
	local points = self:PointsModele()
	if not points then return self:GetPos(), self:GetAngles() end

	local point = points.aspiration
	if ligne ~= BsppLance.LIGNE_ALIMENTATION then point = points.sorties[ligne] end
	if not point then return self:GetPos(), self:GetAngles() end

	local camion = self:GetParent()

	return camion:LocalToWorld(point.pos), camion:LocalToWorldAngles(point.ang)
end

function ENT:Initialize()
	BsppLance.Pompes[self] = true
	self:DrawShadow(false)
	if CLIENT then return end

	self:SetSolid(SOLID_NONE)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetRegime(CONFIG.RegimeRalenti)
	local capaciteEau = self:CapaciteEau()

	self:SetEau(capaciteEau)
	self:SetMousse(CONFIG.CapaciteMousse)
	self:SetTemperature(BsppLance.TEMP_AMBIANTE)
	self:SetCiterne(capaciteEau > 0)
	self:SetBorne(capaciteEau <= 0)

	self:SetRegimeVoulu(CONFIG.RegimeRalenti)
	self.eclatement = {}

	for genre in ipairs(CONFIG.Extincteurs) do
		self:SetNWInt("bspp_extincteur" .. genre, BsppLance.DotationExtincteur(self, genre))
	end
end

function ENT:OnRemove()
	BsppLance.Pompes[self] = nil
	if CLIENT then BsppLance.CouperSons(self) end
end

function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end

if CLIENT then
	local DISTANCE_SON = 2200 ^ 2

	function ENT:Draw() end

	function ENT:Think()
		local proche = self:GetPos():DistToSqr(EyePos()) < DISTANCE_SON

		if not self:GetPrise() or not proche then
			BsppLance.CouperSons(self)

			return
		end

		local fraction = math.Remap(self:GetRegime(), CONFIG.RegimeRalenti, CONFIG.RegimeMax, 0, 1)
		local force = math.Clamp(self:GetSortie() / 250, 0, 1)
		local sons = CONFIG.Sons

		BsppLance.ReglerSon(self, "moteur", self, sons.moteur, 0.6 + 0.4 * fraction, 92 + 42 * fraction)
		BsppLance.ReglerSon(self, "grave", self, sons.grave, 0.45 + 0.4 * fraction, 85 + 45 * fraction)
		BsppLance.ReglerSon(self, "pompe", self, sons.pompe, force, 85 + 45 * fraction)
	end

	return
end

local INTERVALLE = 0.2
local INERTIE_REGIME = 450
local VITESSE_MAX_POMPE = 60
local SECONDES_MINUTE = 60

function ENT:Think()
	self:NextThink(CurTime() + INTERVALLE)

	local camion = self:GetParent()

	if not IsValid(camion) then
		SafeRemoveEntityDelayed(self, 0)

		return true
	end

	if self:SansPompe() then return true end

	if self:GetPrise() and camion:GetVelocity():Length() > VITESSE_MAX_POMPE then
		self:CouperPompe("Le camion roule : prise de mouvement désengagée.")
	end

	self:Simuler(INTERVALLE)

	return true
end

function ENT:CouperPompe(raison)
	self:SetPrise(false)
	self:SetRegimeVoulu(CONFIG.RegimeRalenti)
	if not raison then return end

	for _, ply in player.Iterator() do
		if ply:GetPos():DistToSqr(self:GetPos()) < 500 ^ 2 then BsppLance.Notifier(ply, raison, true) end
	end
end

function ENT:BorneOuverte()
	local tuyau = BsppLance.TuyauDe(self, BsppLance.LIGNE_ALIMENTATION)
	if not tuyau then return false end

	local borne = tuyau:GetExtremite()

	return IsValid(borne) and BsppLance.Bornes[borne] ~= nil and tuyau:GetBorneOuverte()
end

function ENT:EtatLignes()
	local lignes, armes = {}, {}

	for i = 1, BsppLance.MAX_LIGNES do
		local tuyau = BsppLance.TuyauDe(self, i)
		local arme = tuyau and tuyau:Arme()
		local ouverte = arme and arme:GetOuvert() or false
		local coef = arme and BsppLance.Modes[arme:GetMode()].debit or 1
		local vanne = tuyau and self:Vanne(i) or 0

		lignes[i] = {vanne = vanne, lance = ouverte, coef = coef}
		armes[i] = tuyau
	end

	return lignes, armes
end

function ENT:Simuler(dt)
	local cible = self:GetPrise() and self:GetRegimeVoulu() or CONFIG.RegimeRalenti
	self:SetRegime(math.Round(math.Approach(self:GetRegime(), cible, INERTIE_REGIME * dt)))

	local borneOuverte = self:BorneOuverte()
	local viaBorne = borneOuverte and self:GetBorne()
	local viaCiterne = self:GetCiterne() and self:GetEau() > 0
	local lignes, tuyaux = self:EtatLignes()

	local sortie, entree, debit, parLigne = BsppLance.CalculerPompe({
		prise = self:GetPrise(),
		regime = self:GetRegime(),
		citerne = viaCiterne,
		borne = viaBorne,
		debitPrecedent = self:GetDebit(),
		lignes = lignes,
	})

	self:SetSortie(self:Lisser(self:GetSortie(), sortie))
	self:SetEntree(self:Lisser(self:GetEntree(), borneOuverte and not viaBorne and CONFIG.PressionBorne or entree))
	self:SetDebit(self:Lisser(self:GetDebit(), debit))

	for i = 1, BsppLance.MAX_LIGNES do
		self["SetPression" .. i](self, self:Lisser(self:Pression(i), parLigne[i].pression))
		self["SetDebit" .. i](self, self:Lisser(self:DebitLigne(i), parLigne[i].debit))
		self:SurveillerTuyau(i, tuyaux[i], dt)
	end

	self:Consommer(dt, borneOuverte, viaBorne)
	self:Chauffer(dt)
end

local LISSAGE = 0.55

function ENT:Lisser(actuel, voulu)
	if math.abs(voulu - actuel) < 1 then return math.Round(voulu) end

	return math.Round(Lerp(LISSAGE, actuel, voulu), 1)
end

function ENT:Consommer(dt, borneOuverte, viaBorne)
	local minutes = dt / SECONDES_MINUTE
	local apport = viaBorne and CONFIG.DebitBorne or 0
	local puise = math.max(0, self:GetDebit() - apport) * CONFIG.MultiplicateurConso
	local eau = self:GetEau()

	if self:GetCiterne() or not viaBorne then eau = eau - puise * minutes end
	if borneOuverte and self:GetRemplissage() then eau = eau + CONFIG.DebitRemplissage * minutes end

	self:SetEau(math.Clamp(eau, 0, self:CapaciteEau()))

	local mousse = self:GetMousse()

	for i = 1, BsppLance.MAX_LIGNES do
		if self:MousseActive(i) then
			mousse = mousse - self:DebitLigne(i) * CONFIG.DosageMousse * minutes * CONFIG.MultiplicateurConso
		end
	end

	if not self:GetPrise() then mousse = mousse + CONFIG.RechargeMousse * minutes end
	self:SetMousse(math.Clamp(mousse, 0, CONFIG.CapaciteMousse))
end

local TEMP_REPRISE = 60
local DEBIT_REFROIDISSEMENT = 20
local PRESSION_CHAUFFE = 90
local CHAUFFE_PAR_SECONDE = 0.5
local REFROIDIT_PAR_SECONDE = 1.6

function ENT:Chauffer(dt)
	if not CONFIG.Surchauffe then return end

	local force = self:GetPrise() and self:GetDebit() < DEBIT_REFROIDISSEMENT
	local aSec = self:GetPrise() and self:GetSortie() < 1
	local chauffe = force and (self:GetSortie() > PRESSION_CHAUFFE or aSec)
	local variation = chauffe and CHAUFFE_PAR_SECONDE or -REFROIDIT_PAR_SECONDE
	local temperature = math.max(BsppLance.TEMP_AMBIANTE, self:GetTemperature() + variation * dt)

	self:SetTemperature(temperature)

	if temperature >= BsppLance.TEMP_PANNE and not self:GetPanne() then
		self:SetPanne(true)
		self:CouperPompe("Pompe en surchauffe ! Laissez-la refroidir.")
		self:EmitSound("ambient/machines/steam_release_2.wav", 80)
	elseif self:GetPanne() and temperature < TEMP_REPRISE then
		self:SetPanne(false)
	end
end

function ENT:SurveillerTuyau(i, tuyau, dt)
	if not tuyau or self:Pression(i) < CONFIG.PressionEclatement then
		self.eclatement[i] = 0

		return
	end

	self.eclatement[i] = (self.eclatement[i] or 0) + dt
	if self.eclatement[i] < CONFIG.DelaiEclatement then return end

	self.eclatement[i] = 0
	self["SetVanne" .. i](self, 0)
	tuyau:Eclater()
end

