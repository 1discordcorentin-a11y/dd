-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/62-outils-boutique.lua

































KAVEN.OutilsBoutique = KAVEN.OutilsBoutique or {}
local O = KAVEN.OutilsBoutique
local V = KAVEN.VIP

O.Facteur = 0.5
O.Clics = 2
O.Crack = 7
O.CrackNormal = 15

local OUTIL = { crochet = "dsr_lockpick", digicode = "keypad_cracker" }


function O.Rapide(ply, module)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	if V and V.A and V.A(ply, module) then return true end

	local m = RPExtraTeams and RPExtraTeams[ply:Team()]
	return m ~= nil and m.category == "Famille" and istable(m.weapons) and table.HasValue(m.weapons, OUTIL[module]) or false
end



local function poserCrochet()
	local SW = weapons.GetStored("dsr_lockpick")

	if not SW or SW.KvnBoutique or SW.KvnCrochet then return end
	SW.KvnBoutique = true


	local etapes = SW.CreateProgressStages
	SW.CreateProgressStages = function(self, ...)
		if not O.Rapide(self:GetOwner(), "crochet") then return etapes(self, ...) end
		local n = O.Clics
		self.ProgressStages = {}
		local total = 0

		local haut = math.floor(100 / (n + 1))
		for i = 1, n + 1 do
			if i ~= n + 1 then
				local part = math.random(math.floor(haut * 0.9), haut)
				self.ProgressStages[i] = part
				total = total + part
			else
				self.ProgressStages[i] = 100 - total
			end
		end
	end


	local attaque = SW.PrimaryAttack
	SW.PrimaryAttack = function(self, ...)
		local avant = self:GetIsLockpicking()
		local r = attaque(self, ...)
		if not avant and self:GetIsLockpicking() and O.Rapide(self:GetOwner(), "crochet") then
			local base = self:GetLockpickDuration()
			if not base or base <= 0 then base = BES and BES.CONFIG and BES.CONFIG.Lockpick and BES.CONFIG.Lockpick.Time or 10 end
			local d = base * O.Facteur
			self:SetLockpickDuration(d)
			local part = (self.ProgressStages or {})[self:GetStage()] or 0
			self:SetLockpickEndTime(self:GetLockpickStartTime() + (part / 100) * d)
		end
		return r
	end
end




function O.DureeCrack(arme)
	local cv = GetConVar("keypad_crack_time")
	local normal = cv and cv:GetInt() or O.CrackNormal
	if normal <= 0 then normal = O.CrackNormal end
	return O.Rapide(arme:GetOwner(), "digicode") and math.min(O.Crack, normal) or normal
end


function O.PoserCrack(arme)
	if not (SERVER and IsValid(arme) and arme:GetClass() == "keypad_cracker" and arme.SetCrackTime) then return end
	if arme.IsCracking then return end
	local d = O.DureeCrack(arme)
	if arme:GetCrackTime() ~= d then arme:SetCrackTime(d) end
end

local function poserCracker()
	local SW = weapons.GetStored("keypad_cracker")
	if not SW or SW.KvnBoutique then return end
	SW.KvnBoutique = true
	local attaque = SW.PrimaryAttack
	SW.PrimaryAttack = function(self, ...)
		if SERVER and not self.IsCracking then O.PoserCrack(self) end
		return attaque(self, ...)
	end
end



function O.Poser()
	poserCrochet()
	poserCracker()
end
hook.Add("InitPostEntity", "kaven_outils_boutique", function() O.Poser() end)

if GAMEMODE then O.Poser() end

if SERVER then

	hook.Add("WeaponEquip", "kaven_outils_boutique", function(arme)
		timer.Simple(0, function() O.PoserCrack(arme) end)
	end)

	hook.Add("KavenVIPLu", "kaven_outils_boutique", function()
		for _, ply in ipairs(player.GetHumans()) do
			local arme = ply:GetWeapon("keypad_cracker")
			if IsValid(arme) then O.PoserCrack(arme) end
		end
	end)
end



if CLIENT then
	local CH = KAVEN.Charte
	O.Vu = O.Vu or {}


	local function ligne(arme)
		local classe = arme:GetClass()
		if classe == "dsr_lockpick" then
			if not (arme.GetIsLockpicking and arme:GetIsLockpicking()) then return nil end

			if arme.KvnLigneY then return "crochet", "Crochet", arme.KvnLigneY end
			local w, h = ScrW(), ScrH()

			return "crochet", "Crochet", (h / 4) * 3 + (h / 15 + 20) / 2 + 8
		elseif classe == "keypad_cracker" then
			if not arme.IsCracking then return nil end
			return "digicode", "Keypad cracker", ScrH() / 2 + 25 + 8
		end
		return nil
	end

	hook.Add("HUDPaint", "kaven_outils_boutique", function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local arme = ply:GetActiveWeapon()
		if not IsValid(arme) then return end
		local module, nom, y = ligne(arme)
		if not module then return end
		local texte, couleur
		if O.Rapide(ply, module) then
			texte, couleur = nom .. " de la boutique · 2x plus rapide", CH.Etincelle
		else
			texte, couleur = "2x plus rapide avec celui de la boutique · F7", CH.CraieFaible

			local B = KAVEN.Boutique
			if B and B.Retenir and (not B.Derniere or B.Derniere.source ~= "prop:outil_" .. module or CurTime() - B.Derniere.debut > 30) then
				B.Retenir({ module }, "prop:outil_" .. module)
			end
			if not O.Vu[module] and KAVEN.Net then
				O.Vu[module] = true
				KAVEN.Net.Envoyer("kvn.boutique.vue", { source = "prop:outil_" .. module })
			end
		end
		draw.SimpleTextOutlined(texte, "F4.G14", ScrW() / 2, y, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, CH.Encre)
	end)
end

