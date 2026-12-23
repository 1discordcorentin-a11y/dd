-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/46-portes-banque.lua


















KAVEN.PortesBanque = KAVEN.PortesBanque or {}
local PB = KAVEN.PortesBanque

PB.Carte = "rp_rockford_glife_new_v1b"
PB.NW = "kvn_crochetable"

PB.ClesRepli = { 2010, 2047, 1832, 1835, 2001, 3485, 3561, 3562, 3570, 3572, 3597, 3598, 3599, 3600 }

PB.Bois = { [3003] = "door_bank4", [3008] = "door_bank3" }

if KAVEN.Cartes.EstNouvelle() then
	PB.ClesRepli = KAVEN.Cartes.Liste(PB.ClesRepli)
	local bois = {}
	for id, nom in pairs(PB.Bois) do
		local n = KAVEN.Cartes.Id(id)
		if n then bois[n] = nom end
	end
	PB.Bois = bois
end



local function crochetable(ent)
	return IsValid(ent) and not ent.IsKeypad and ent:GetNW2Bool(PB.NW, false)
end


local function surLaPorte(arme, f, ...)
	local ply = arme:GetOwner()
	local ent = IsValid(ply) and ply:IsPlayer() and ply:GetEyeTrace().Entity
	if not crochetable(ent) then return f(arme, ...) end
	ent.IsKeypad = true
	if SERVER then
		ent.Process = PB.Ouvrir
		ent.KvnCrocheteur = ply
	end
	local ok, a, b = pcall(f, arme, ...)
	ent.IsKeypad = nil
	if SERVER then
		ent.Process = nil
		ent.KvnCrocheteur = nil
	end
	if not ok then error(a, 0) end
	return a, b
end

function PB.PoserCracker()
	local w = weapons.GetStored("keypad_cracker")
	if not (istable(w) and isfunction(w.PrimaryAttack) and isfunction(w.Think) and isfunction(w.Succeed)) then return false end

	if not w.KavenOrigine then
		w.KavenOrigine = { PrimaryAttack = w.PrimaryAttack, Think = w.Think, Succeed = w.Succeed }
	end
	local o = w.KavenOrigine
	w.PrimaryAttack = function(self, ...) return surLaPorte(self, o.PrimaryAttack, ...) end

	w.Think = function(self, ...)
		if not self.IsCracking then return o.Think(self, ...) end
		return surLaPorte(self, o.Think, ...)
	end
	w.Succeed = function(self, ...) return surLaPorte(self, o.Succeed, ...) end
	return true
end

hook.Add("InitPostEntity", "kaven_portes_banque", function() PB.PoserCracker() end)
PB.PoserCracker()



if SERVER then

	function PB.Ouvrir(porte, reussi)
		if not (reussi and IsValid(porte)) then return end
		if porte.keysUnLock then porte:keysUnLock() else porte:Fire("Unlock") end
		porte:Fire("Open", "", 0.1)
		local ply = porte.KvnCrocheteur
		MsgN(string.format("[KAVEN] porte de la banque crochetee (%d, %s) par %s (%s)", porte:MapCreationID(), porte:GetName(),
			IsValid(ply) and ply:Nick() or "?", IsValid(ply) and ply:SteamID64() or "?"))
		hook.Run("KavenPorteBanqueCrochetee", porte, ply)
	end

	local function clesDeLaBanque()
		for _, b in ipairs(KAVEN.Portes and KAVEN.Portes.Batiments or {}) do
			if b.groupe == "Banque" and istable(b.cles) then return b.cles end
		end
		return PB.ClesRepli
	end

	function PB.Poser()
		if not KAVEN.Cartes.EstRockford() then return end
		local crochetables, bois, erreurs = 0, 0, {}
		for _, id in ipairs(clesDeLaBanque()) do
			local ent = ents.GetMapCreatedEntity(id)
			if IsValid(ent) then
				ent:SetNW2Bool(PB.NW, true)
				crochetables = crochetables + 1
			else
				erreurs[#erreurs + 1] = tostring(id)
			end
		end
		for id, nom in pairs(PB.Bois) do
			local ent = ents.GetMapCreatedEntity(id)
			if IsValid(ent) and ent:GetClass() == "func_door_rotating" and ent:GetName() == nom then

				ent:SetKeyValue("spawnflags", tostring(bit.bor(ent:GetSpawnFlags(), 32)))
				ent:SetKeyValue("wait", "-1")
				bois = bois + 1
			else
				erreurs[#erreurs + 1] = nom
			end
		end
		MsgN(string.format("[KAVEN] banque : %d porte(s) au keypad cracker, %d porte(s) en bois qui restent ouvertes%s.",
			crochetables, bois, #erreurs > 0 and (" ; INTROUVABLES : " .. table.concat(erreurs, ", ")) or ""))
	end


	hook.Add("InitPostEntity", "kaven_portes_banque_poser", function() timer.Simple(7, PB.Poser) end)
	hook.Add("PostCleanupMap", "kaven_portes_banque_poser", function() timer.Simple(2, PB.Poser) end)
end

