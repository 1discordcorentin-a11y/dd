-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/39-essentials.lua

















local C = KAVEN.Charte

KAVEN.Essentials = KAVEN.Essentials or {}
local E = KAVEN.Essentials





local function police(nom, famille, repli, taille)
	local absente = false
	for _, f in ipairs((KAVEN.Polices and KAVEN.Polices.Absentes) or {}) do
		if f == famille then absente = true end
	end
	surface.CreateFont(nom, { font = absente and repli or famille, size = taille,
		weight = 400, antialias = true, extended = true })
end

police("Kaven.Monde.Grand", "Kaven Titre", "Trebuchet MS", 120)
police("Kaven.Monde.Titre", "Kaven Titre", "Trebuchet MS", 90)
police("Kaven.Monde.Texte", "Kaven Texte Gras", "Segoe UI Bold", 60)
police("Kaven.Monde.Petit", "Kaven Texte Gras", "Segoe UI Bold", 40)



local PALE = C.Alpha(C.Turquoise, 70)
local TRAIT = 8
local PORTEE = 500




local function bandeau(texte, nomPolice, y, part, couleurTexte, couleurTrait)
	surface.SetFont(nomPolice)
	local tw, th = surface.GetTextSize(texte)
	local w, h = tw + 60, th + 14
	surface.SetDrawColor(C.Encre)
	surface.DrawRect(-w / 2, y, w, h)
	if part and part > 0 then
		surface.SetDrawColor(PALE)
		surface.DrawRect(-w / 2, y, w * math.min(part, 1), h)
	end
	surface.SetDrawColor(couleurTrait or C.Turquoise)
	surface.DrawRect(-w / 2, y + h, w, TRAIT)
	draw.SimpleText(texte, nomPolice, 0, y + h / 2, couleurTexte or C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return h + TRAIT
end


local function chrono(secondes)
	secondes = math.max(0, math.ceil(secondes))
	return string.format("%02d:%02d", math.floor(secondes / 60), secondes % 60)
end


local function ecoule(fin, duree)
	if not duree or duree <= 0 then return 1 end
	return math.Clamp(1 - (fin - CurTime()) / duree, 0, 1)
end



local function horloge(cx, cy, r, reste)
	draw.NoTexture()
	local ext, int = {}, {}
	for i = 0, 31 do
		local a = i / 32 * math.pi * 2
		ext[#ext + 1] = { x = cx + math.sin(a) * r, y = cy - math.cos(a) * r }
		int[#int + 1] = { x = cx + math.sin(a) * r * 0.78, y = cy - math.cos(a) * r * 0.78 }
	end
	surface.SetDrawColor(C.Craie)
	surface.DrawPoly(ext)
	surface.SetDrawColor(C.Encre)
	surface.DrawPoly(int)
	surface.SetDrawColor(C.Craie)


	surface.DrawRect(cx - 3, cy - r * 0.74, 6, r * 0.16)
	local angle = 360 * math.Clamp(reste, 0, 1)
	local rad, long = math.rad(angle), r * 0.6
	surface.DrawTexturedRectRotated(cx + math.sin(rad) * long / 2, cy - math.cos(rad) * long / 2, 8, long, -angle)
	surface.DrawTexturedRectRotated(cx, cy, 14, 14, 45)
end


local function face(ent, hauteur, echelle, frontale)
	local pos, ang = ent:GetPos(), ent:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	if frontale then ang:RotateAroundAxis(ang:Forward(), 90) end
	cam.Start3D2D(pos + ang:Up() * hauteur, ang, echelle)
end

local function proche(ent)
	return ent:GetPos():DistToSqr(LocalPlayer():GetPos()) <= PORTEE * PORTEE
end

local function ouvertA(equipes)
	return istable(equipes) and #equipes > 0
end



local function dessinerBanque(self)
	self:DrawModel()
	if not proche(self) then return end
	local cfg = CUSTOM_ADDONS and CUSTOM_ADDONS.CONFIG and CUSTOM_ADDONS.CONFIG.ENTS and CUSTOM_ADDONS.CONFIG.ENTS.BankVault
	if not cfg then return end

	face(self, 32, 0.06, true)
		local y = -900
		y = y + bandeau("Coffre fédéral", "Kaven.Monde.Titre", y) + 10

		local braquage = self:GetRobberyState()
		if not ouvertA(cfg.RobbableTeams) then

			bandeau("Fermé", "Kaven.Monde.Texte", y, nil, C.CraieFaible)
		else
			local argent = self:GetMoneyInVault()
			local plein = argent >= (cfg.MaxAmount or 0)
			local part = (not braquage and not plein) and ecoule(self:GetTimeLeft(), cfg.IncreaseTime) or nil
			bandeau(DarkRP.formatMoney(argent) .. (plein and "  ·  plein" or ""), "Kaven.Monde.Texte", y, part, C.Etincelle)

			local texte, avance, couleur
			if braquage then
				avance = ecoule(self:GetRobTimeLeft(), cfg.RobTime)
				texte, couleur = string.format("Braquage en cours · %d %%", math.floor(avance * 100)), C.Alerte
			elseif self:GetTimeLeftTillRobbery() > CurTime() then
				texte = "Protégé encore " .. chrono(self:GetTimeLeftTillRobbery() - CurTime())
				avance = 1 - ecoule(self:GetTimeLeftTillRobbery(), cfg.TimeBetweenRobberies)
			else
				texte, couleur = "Vulnérable", C.Alerte
			end
			bandeau(texte, "Kaven.Monde.Texte", -335, avance, couleur, braquage and C.Alerte or nil)
		end
	cam.End3D2D()
end



local function dessinerCoffres(self)
	self:DrawModel()
	if not proche(self) then return end
	local cfg = CUSTOM_ADDONS and CUSTOM_ADDONS.CONFIG and CUSTOM_ADDONS.CONFIG.ENTS and CUSTOM_ADDONS.CONFIG.ENTS.DepositBoxes
	if not cfg then return end

	face(self, 12, 0.06, true)
		local titre = "COFFRES DE DÉPÔT"
		local reste = math.max(0, self:GetTimeLeftTillRobbery() - CurTime())
		local droite, couleur
		if not ouvertA(cfg.RobbableTeams) then
			droite, couleur = "FERMÉS", C.CraieFaible
		elseif self:GetRobberyState() then
			droite, couleur = string.format("%d %%", math.floor(ecoule(self:GetRobTimeLeft(), cfg.RobTime) * 100)), C.Alerte
		else
			droite, couleur = chrono(reste), reste > 0 and C.Craie or C.Etincelle
		end

		surface.SetFont("Kaven.Monde.Grand")
		local lt, ht = surface.GetTextSize(titre)
		local ld = surface.GetTextSize(droite)
		local cadran = 100
		local w, h, y = 40 + lt + 30 + cadran + 25 + ld + 40, 150, -185
		surface.SetDrawColor(C.Encre)
		surface.DrawRect(-w / 2, y, w, h)
		surface.SetDrawColor(self:GetRobberyState() and C.Alerte or C.Turquoise)
		surface.DrawRect(-w / 2, y + h - TRAIT, w, TRAIT)
		local milieu = y + (h - TRAIT) / 2
		draw.SimpleText(titre, "Kaven.Monde.Grand", -w / 2 + 40, milieu, C.Craie, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		horloge(-w / 2 + 40 + lt + 30 + cadran / 2, milieu, cadran / 2,
			(cfg.TimeBetweenRobberies or 0) > 0 and reste / cfg.TimeBetweenRobberies or 0)
		draw.SimpleText(droite, "Kaven.Monde.Grand", -w / 2 + 40 + lt + 30 + cadran + 25, milieu, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end



local function dans(equipes, equipe)
	for _, t in pairs(equipes or {}) do
		if t == equipe then return true end
	end
	return false
end



local function dessinerArmurerie(self)
	self:DrawModel()
	if not proche(self) then return end

	face(self, 8.38, 0.06, true)
		local y = -285
		y = y + bandeau("Armurerie de la gendarmerie", "Kaven.Monde.Titre", y) + 10
		local equipe = LocalPlayer():Team()
		local conseil

		local H = KvnPolice and KvnPolice.Hud
		local enService = H and isfunction(H.EnService) and H.EnService()
		if enService then
			conseil = self:GetRobberyState() and "Braquage en cours !" or "Appuie sur E : tes armes et tes munitions"
		elseif dans(KAVEN.Addons and KAVEN.Addons.Gangs and KAVEN.Addons.Gangs() or {}, equipe) then
			if self:GetCanRob() then
				conseil = "Appuie sur E pour la braquer"
			elseif self:GetTimeLeft() > CurTime() then
				conseil = (self:GetRobberyState() and "Braquage : encore " or "Encore ") .. chrono(self:GetTimeLeft() - CurTime())
			end
		end
		if conseil then bandeau(conseil, "Kaven.Monde.Petit", y) end
	cam.End3D2D()
end




local function station(nom, variable, cfgNom, couleur)
	return function(self)
		self:DrawModel()
		self:SetColor(couleur)
		self:SetMaterial("models/shiny")
		if not proche(self) then return end
		local cfg = CUSTOM_ADDONS and CUSTOM_ADDONS.CONFIG and CUSTOM_ADDONS.CONFIG.ENTS and CUSTOM_ADDONS.CONFIG.ENTS[cfgNom]
		local charge = self:GetNWInt(variable)

		face(self, 8, 0.06, false)
			local y = -170
			y = y + bandeau(nom, "Kaven.Monde.Petit", y) + 6
			bandeau("Charge : " .. charge, "Kaven.Monde.Petit", y, cfg and cfg.Charge and charge / cfg.Charge or nil)
			local proprio = self.Getowning_ent and self:Getowning_ent()
			if IsValid(proprio) and proprio:IsPlayer() then
				bandeau(proprio:Nick(), "Kaven.Monde.Petit", -10)
			end
		cam.End3D2D()


		local pos, ang = self:GetPos(), self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)
		cam.Start3D2D(pos + ang:Up() * 10.7, ang, 0.11)
			surface.SetDrawColor(C.Encre)
			surface.DrawRect(-95, -65, 190, 47)
			if cfg and cfg.Charge and cfg.Charge > 0 then
				surface.SetDrawColor(C.Turquoise)
				surface.DrawRect(-95, -65, math.Clamp(charge / cfg.Charge, 0, 1) * 190, 47)
			end
		cam.End3D2D()
	end
end






local BRAQUAGES = {
	custom_bank = { texte = "Perçage du coffre", cfg = "BankVault" },
	custom_depositbox = { texte = "Ouverture des coffres", cfg = "DepositBoxes" },
}

local function penser(self)
	if self:GetRobberyState() and self:GetRobber() == LocalPlayer() then
		E.Braque = self
	elseif E.Braque == self then
		E.Braque = nil
	end
end


local CARTE_BRAQUAGE = { source = "Braquage en cours", icone = "sirene", direct = true, fixe = true }

hook.Add("HUDPaint", "kaven_essentials_braquage", function()
	local ent = E.Braque
	if not IsValid(ent) or not ent:GetRobberyState() or ent:GetRobber() ~= LocalPlayer() then
		E.Braque = nil
		E.BarreY = nil
		E.CarteNee = nil
		return
	end
	local def = BRAQUAGES[ent:GetClass()]
	local ents_cfg = CUSTOM_ADDONS and CUSTOM_ADDONS.CONFIG and CUSTOM_ADDONS.CONFIG.ENTS
	local cfg = def and ents_cfg and ents_cfg[def.cfg]
	if not cfg then return end
	local part = ecoule(ent:GetRobTimeLeft(), cfg.RobTime)
	local texte = string.format("%s · %d %%", def.texte, math.floor(part * 100))

	local I = KAVEN.Interface


	local KA = KAVEN.Annonces
	if KA and KA.CarteVerre and KA.Verre then
		if E.CarteNee == nil or E.CarteEnt ~= ent then E.CarteNee, E.CarteEnt = RealTime(), ent end
		CARTE_BRAQUAGE.couleur = C.Alerte
		CARTE_BRAQUAGE.titre = texte
		CARTE_BRAQUAGE.progression = part
		local mise = CARTE_BRAQUAGE.annonce and CARTE_BRAQUAGE.annonce.mise
		local l, h = mise and mise.l or I.E(500), mise and mise.h or I.E(75)
		local x, y = ScrW() / 2 - l / 2, I.E(96)
		local Z = KAVEN.Zones
		if Z and Z.Sous then
			y = Z.Sous("braquage", x, y, l, h, Z.RANG.braquage, I.E(8))
			Z.Poser("braquage", x, y, l, h, Z.RANG.braquage)
		end
		E.BarreY = E.BarreY and (E.BarreY + (y - E.BarreY) * math.min(1, FrameTime() * 12)) or y
		KA.CarteVerre(CARTE_BRAQUAGE, RealTime() - E.CarteNee, nil, math.floor(E.BarreY))
		return
	end
	surface.SetFont("Kaven.Gras")
	local tl, th = surface.GetTextSize(texte)
	local l, h = tl + I.E(48), th + I.E(22)
	local x, y = ScrW() / 2 - l / 2, I.E(96)




	local Z = KAVEN.Zones
	if Z and Z.Sous then
		y = Z.Sous("braquage", x, y, l, h, Z.RANG.braquage, I.E(8))
		Z.Poser("braquage", x, y, l, h, Z.RANG.braquage)
	end
	E.BarreY = E.BarreY and (E.BarreY + (y - E.BarreY) * math.min(1, FrameTime() * 12)) or y
	y = math.floor(E.BarreY)
	I.Verre(x, y, l, h, I.E(12), 220)
	I.Barre(x + I.E(14), y + h - I.E(9), l - I.E(28), I.E(4), part, C.Alerte)
	draw.SimpleText(texte, "Kaven.Gras", ScrW() / 2, y + (h - I.E(6)) / 2, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

E.DessinerArmurerie = dessinerArmurerie






function E.Poser()
	local n = 0
	local function remplacer(classe, champs)
		local stock = scripted_ents.GetStored(classe)
		if not stock or not stock.t then return end
		for cle, f in pairs(champs) do stock.t[cle] = f end
		n = n + 1
	end
	remplacer("custom_bank", { Draw = dessinerBanque, Think = penser, PrintName = "Coffre fédéral" })
	remplacer("custom_depositbox", { Draw = dessinerCoffres, Think = penser, PrintName = "Coffres de dépôt" })
	remplacer("custom_health_station", { Draw = station("Station de soin", "Health_amount", "HealthStation", Color(255, 80, 80)), PrintName = "Station de soin" })
	remplacer("custom_armor_station", { Draw = station("Station d'armure", "Armor_amount", "ArmorStation", Color(80, 80, 255)), PrintName = "Station d'armure" })


	hook.Remove("HUDPaint", "CS_BANKROBBERY_HOOKPAINT")
	hook.Remove("HUDPaint", "CS_BOXROBBERY_HOOKPAINT")

	return n
end

hook.Add("InitPostEntity", "kaven_essentials", function() E.Poser() end)
hook.Add("OnReloaded", "kaven_essentials", function() E.Poser() end)

