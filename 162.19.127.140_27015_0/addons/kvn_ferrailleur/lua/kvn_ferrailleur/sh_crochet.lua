-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/sh_crochet.lua


























KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local CP = F.Config.CrochetPortes
F.Crochet = F.Crochet or {}
local K = F.Crochet

K.Classe = F.Config.Crochet.classe
local PORTEE2 = 4000
local SONS = { 1, 3, 4 }

local function vitesse(i) return CP.vitesses[math.Clamp(i, 1, #CP.vitesses)] end
local function largeur(i) return CP.largeurs[math.Clamp(i, 1, #CP.largeurs)] end
K.Vitesse, K.Largeur = vitesse, largeur


local function ecart(a, b) return math.abs(((a - b + 540) % 360) - 180) end
K.Ecart = ecart



function K.Goupilles(ply, duree)
	local n = math.Clamp(math.Round(CP.goupilles * (tonumber(duree) or CP.reference) / CP.reference), 2, #CP.vitesses)
	local O = KAVEN and KAVEN.OutilsBoutique
	if O and O.Rapide and O.Rapide(ply, "crochet") then
		n = math.max(1, math.Round(n * CP.boutique / CP.goupilles))
	end
	return n
end


function K.Angle(arme, t)
	local s = arme:GetKvnSens() and 1 or -1
	return (arme:GetKvnA0() + s * vitesse(arme:GetKvnFaites() + 1) * (t - arme:GetKvnT0())) % 360
end



local function relancer(arme, a, sens, t)
	arme:SetKvnA0(a)
	arme:SetKvnT0(t)
	arme:SetKvnSens(sens)
	local d = util.SharedRandom("KvnCrochetZone", CP.ecart[1], CP.ecart[2], arme:GetKvnFaites() * 17 + arme:GetKvnRates() * 131)
	arme:SetKvnZone((a + (sens and d or -d)) % 360)
end


local function demarrer(arme)
	arme:SetKvnPins(K.Goupilles(arme:GetOwner(), arme:GetLockpickDuration()))
	arme:SetKvnFaites(0)
	arme:SetKvnRates(0)
	relancer(arme, util.SharedRandom("KvnCrochetDepart", 0, 360), true, CurTime())
	arme:SetLockpickEndTime(0)
end

local function dire(ply, texte)
	if SERVER and IsValid(ply) and DarkRP and DarkRP.notify then DarkRP.notify(ply, 1, 4, texte) end
end


local function essai(arme)
	local t = CurTime()
	arme:SetNextPrimaryFire(t + 0.25)
	arme:SetNextSecondaryFire(t + 0.25)
	local ply = arme:GetOwner()
	local premier = IsFirstTimePredicted()
	local a = K.Angle(arme, t)
	local faites = arme:GetKvnFaites()
	if ecart(a, arme:GetKvnZone()) <= largeur(faites + 1) / 2 + CP.marge then
		faites = faites + 1
		arme:SetKvnFaites(faites)
		if faites >= arme:GetKvnPins() then
			if premier then
				arme:EmitSound("doors/door_latch3.wav", 65, 110)
				if CLIENT and F.Sons then F.Sons.Jouer("ouvert") end
			end
			arme:Succeed()
			return
		end
		if premier then
			arme:EmitSound("buttons/lever7.wav", 55, math.random(115, 130), 0.6)
			if CLIENT and F.Sons then F.Sons.Jouer("clic") end
		end
		relancer(arme, a, not arme:GetKvnSens(), t)
	else
		local rates = arme:GetKvnRates() + 1
		arme:SetKvnRates(rates)
		if premier then
			arme:EmitSound("physics/metal/metal_box_impact_soft" .. math.random(1, 3) .. ".wav", 62, math.random(90, 105), 0.7)
			if CLIENT and F.Sons then F.Sons.Jouer("rate") end
		end
		if rates >= CP.ratesMax then
			arme:Fail()
			dire(ply, "Le crochet a glissé. Recommence.")
			return
		end

		arme:SetKvnFaites(math.max(0, faites - 1))
		relancer(arme, a, arme:GetKvnSens(), t)
	end
end




function K.Poser(SW)
	if not istable(SW) or SW.KvnCrochet then return end
	SW.KvnCrochet = true
	SW.Instructions = "Clic sur une porte, puis clic quand l'aiguille passe dans la zone."

	SW.Primary = SW.Primary or {}
	SW.Secondary = SW.Secondary or {}
	SW.Primary.Automatic = false
	SW.Secondary.Automatic = false

	local origine = {
		SetupDataTables = SW.SetupDataTables, PrimaryAttack = SW.PrimaryAttack, Think = SW.Think, DrawHUD = SW.DrawHUD,
	}
	K.Origine = origine


	SW.SetupDataTables = function(self)
		if origine.SetupDataTables then origine.SetupDataTables(self) end
		self:NetworkVar("Int", 2, "KvnPins")
		self:NetworkVar("Int", 3, "KvnFaites")
		self:NetworkVar("Int", 4, "KvnRates")
		self:NetworkVar("Float", 4, "KvnT0")
		self:NetworkVar("Float", 5, "KvnA0")
		self:NetworkVar("Float", 6, "KvnZone")
		self:NetworkVar("Bool", 2, "KvnSens")
	end

	SW.PrimaryAttack = function(self, ...)
		if not self.GetKvnPins then return origine.PrimaryAttack(self, ...) end
		if self:GetIsLockpicking() then return essai(self) end

		local r = origine.PrimaryAttack(self, ...)
		if self:GetIsLockpicking() then demarrer(self) end
		return r
	end

	SW.Think = function(self, ...)
		if not self.GetKvnPins then return origine.Think and origine.Think(self, ...) end

		if CLIENT and IsFirstTimePredicted() then self.KvnTPred, self.KvnTReel = CurTime(), RealTime() end
		if not self:GetIsLockpicking() then return end
		local ply = self:GetOwner()
		if not IsValid(ply) then return end

		local tr = ply:GetEyeTrace()


		if SERVER and not IsValid(self:GetLockpickEnt()) then
			self:SetIsLockpicking(false)
			self:SetHoldType("normal")
			self:SetLockpickEnt(nil)
			self:SendWeaponAnim(ACT_VM_IDLE)
			self:SetIsStuck(false)
			self:SetStage(1)
			return
		end
		if not IsValid(tr.Entity) or tr.Entity ~= self:GetLockpickEnt() or tr.HitPos:DistToSqr(ply:GetShootPos()) > PORTEE2 then
			self:Fail()
			return
		end
		if CurTime() >= self:GetNextSoundTime() then
			self:SetNextSoundTime(CurTime() + 1.1)
			local n = SONS[math.Round(util.SharedRandom("KvnCrochetSon" .. CurTime(), 1, #SONS))]
			self:EmitSound("weapons/357/357_reload" .. n .. ".wav", 50, 100)
		end
	end

	if CLIENT then
		SW.DrawHUD = function(self, ...)
			if not self.GetKvnPins then return origine.DrawHUD and origine.DrawHUD(self, ...) end
			if K.Dessiner then K.Dessiner(self) end
		end
	end
end



hook.Add("PreRegisterSWEP", "KvnFerrailleur_Crochet", function(SW, classe)
	if classe == K.Classe then K.Poser(SW) end
end)


if weapons.GetStored(K.Classe) then K.Poser(weapons.GetStored(K.Classe)) end



if CLIENT then






	function K.Maintenant(arme)
		local tp, tr = arme.KvnTPred, arme.KvnTReel
		local ecoule = tp and RealTime() - tr
		if not ecoule or ecoule < 0 or ecoule > 0.5 then return CurTime() end
		return tp + ecoule
	end


	function K.Titre(ent)
		if not IsValid(ent) then return "Serrure" end
		if ent:IsPlayer() then return "Menottes de " .. ent:Nick() end
		if ent:IsVehicle() or string.find(string.lower(ent:GetClass()), "vehicle", 1, true) then return "Voiture" end
		local PR = KAVEN and KAVEN.Proprietes
		local p = PR and PR.DeLaPorte and PR.DeLaPorte(ent)
		if istable(p) and isstring(p.nom) then return p.nom end
		if ent.isDoor and ent:isDoor() then
			local titre = ent.getKeysTitle and ent:getKeysTitle()
			return (isstring(titre) and titre ~= "") and titre or "Porte"
		end
		return "Serrure"
	end



	function K.Dessiner(arme)
		local J = F.Jeu
		if not (J and J.Cadran and arme:GetIsLockpicking()) then return end
		local w, h = ScrW(), ScrH()
		local k = math.min(w / 1920, h / 1080) * CP.echelle
		local maintenant = RealTime()

		local rates = arme:GetKvnRates()
		if arme.KvnVuRates ~= nil and rates > arme.KvnVuRates then arme.KvnRateT = maintenant end
		arme.KvnVuRates = rates
		local choc = maintenant - (arme.KvnRateT or -10)
		local sx = choc < 0.32 and math.sin(choc * 60) * 12 * k * (1 - choc / 0.32) or 0
		local cx, cy = w / 2 + sx, h / 2
		local faites, pins = arme:GetKvnFaites(), arme:GetKvnPins()


		local titre = K.Titre(arme:GetLockpickEnt())
		surface.SetFont(J.Police("T", 30, k))
		local tw = surface.GetTextSize(titre) + 56 * k
		draw.RoundedBox(26 * k, w / 2 - tw / 2, cy - 330 * k - 26 * k, tw, 52 * k, J.C.fond)
		J.Texte(titre, "T", 30, w / 2, cy - 330 * k, J.C.craie, k)
		J.Cadran(cx, cy, k, K.Angle(arme, K.Maintenant(arme)), { c = arme:GetKvnZone(), l = largeur(faites + 1) }, false)
		local rw = J.LargeurRangee(pins, CP.ratesMax, k) + 48 * k
		draw.RoundedBox(34 * k, w / 2 - rw / 2, cy + 300 * k - 34 * k, rw, 76 * k, J.C.fond)
		J.Rangee(w / 2, cy + 300 * k, k, pins, faites + 1, rates, CP.ratesMax)
		if choc < 0.7 then
			local mot = rates >= CP.ratesMax - 1 and "Encore un et il glisse" or "Ça grince…"
			surface.SetFont(J.Police("T", 21, k))
			local mw = surface.GetTextSize(mot) + 40 * k
			draw.RoundedBox(10 * k, w / 2 - mw / 2, cy - 274 * k - 21 * k, mw, 42 * k, J.C.fond)
			J.Grince(w / 2, cy - 274 * k, k, mot)
		end
		J.Touche("CLIC", "dans la zone", w / 2, cy + 392 * k, k)
		arme.KvnLigneY = cy + 392 * k + 28 * k + 10
	end
end

