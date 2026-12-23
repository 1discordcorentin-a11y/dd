-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/sh_armes.lua


















KvnChasseur = KvnChasseur or {}
local C = KvnChasseur.Config
local T = C.Textes



local function champArme(arme, cle)
	local t = arme and arme.GetTable and arme:GetTable()
	if type(t) ~= "table" then return nil end
	return rawget(t, cle)
end

local function chasseur(agent)
	return IsValid(agent) and agent:IsPlayer() and KvnChasseur.EstChasseur(agent)
end




local sourceCibles, ensembleCibles = false, {}
local function ciblesRepli()
	local e = KvnChasseur.DernierEtat
	local l = type(e) == "table" and e.cibles or nil
	if l ~= sourceCibles then
		sourceCibles = l
		ensembleCibles = {}
		for _, i in ipairs(type(l) == "table" and l or {}) do
			local n = tonumber(i)
			if n then ensembleCibles[n] = true end
		end
	end
	return ensembleCibles
end


local function estCible(p)
	if not IsValid(p) or not p:IsPlayer() then return false end
	if SERVER then return KvnChasseur.ParCible ~= nil and KvnChasseur.ParCible[p] ~= nil end
	if KvnChasseur.EstCible then
		local ok, oui = pcall(KvnChasseur.EstCible, p)
		if ok then return oui == true end
	end
	return ciblesRepli()[p:EntIndex()] == true
end


function KvnChasseur.PeutAgirSur(agent, cible)
	if not chasseur(agent) or not IsValid(cible) or not cible:IsPlayer() then return true end
	if estCible(cible) then return true end
	local recherche = cible.getDarkRPVar and cible:getDarkRPVar("wanted")
	return false, recherche and T.PasDePrime or T.PasRecherche
end


function KvnChasseur.CibleDansPropriete(rang)
	if not rang or rang <= 0 then return false end
	if SERVER then
		for p in pairs(KvnChasseur.ParCible or {}) do
			if IsValid(p) and p:Alive() and KvnChasseur.DansPropriete(p:GetPos(), rang) then return true end
		end
		return false
	end
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:IsDormant() and estCible(p) and KvnChasseur.DansPropriete(p:GetPos(), rang) then return true end
	end
	return false
end


local function indiquer(agent, texte)
	if SERVER and KvnChasseur.Indice then KvnChasseur.Indice(agent, texte) end
end



local function viseTaser(agent)
	if agent.LagCompensation then agent:LagCompensation(true) end
	local ok, tr = pcall(util.TraceLine, util.GetPlayerTrace(agent))
	if agent.LagCompensation then agent:LagCompensation(false) end
	return ok and type(tr) == "table" and tr.Entity or nil
end

function KvnChasseur.CorpsTaser(self, ...)
	local agent = self.GetOwner and self:GetOwner()
	if chasseur(agent) and (not self.Clip1 or self:Clip1() > 0) then
		local cible = viseTaser(agent)
		if IsValid(cible) and cible:IsPlayer() then
			local ok, texte = KvnChasseur.PeutAgirSur(agent, cible)
			if not ok then
				if self.SetNextPrimaryFire then self:SetNextPrimaryFire(CurTime() + 0.5) end
				indiquer(agent, texte)
				return
			end
		end
	end
	local f = champArme(self, "KvnChasTaserOrigine") or KvnChasseur.TaserOrigine
	if f and f ~= KvnChasseur.TaserAttaque then return f(self, ...) end
end
KvnChasseur.TaserAttaque = KvnChasseur.TaserAttaque or function(...) return KvnChasseur.CorpsTaser(...) end




function KvnChasseur.BelierPermis(agent)
	if agent.LagCompensation then agent:LagCompensation(true) end
	local ok, tr = pcall(agent.GetEyeTrace, agent)
	if agent.LagCompensation then agent:LagCompensation(false) end
	local porte = ok and type(tr) == "table" and tr.Entity or nil
	if not IsValid(porte) or not porte.isDoor or not porte:isDoor() then return false end
	local PR = KAVEN and KAVEN.Proprietes
	if not PR or not PR.DeLaPorte then return false end
	local ok2, p, rang = pcall(PR.DeLaPorte, porte)
	if not ok2 or not p or not tonumber(rang) then return false end
	return KvnChasseur.CibleDansPropriete(tonumber(rang))
end

function KvnChasseur.CorpsBelier(self, ...)
	local f = champArme(self, "KvnChasBelierOrigine") or KvnChasseur.BelierOrigine
	if not f or f == KvnChasseur.BelierAttaque then return end
	local agent = self.GetOwner and self:GetOwner()
	if not chasseur(agent) then return f(self, ...) end
	if not KvnChasseur.BelierPermis(agent) then
		if self.SetNextPrimaryFire then self:SetNextPrimaryFire(CurTime() + 0.6) end
		indiquer(agent, T.PersonneDedans)
		return
	end

	local cfg = GAMEMODE and GAMEMODE.Config
	local avant = cfg and cfg.doorwarrants
	if cfg then cfg.doorwarrants = false end
	local ok, err = pcall(f, self, ...)
	if cfg then cfg.doorwarrants = avant end
	if not ok then ErrorNoHalt("[Kaven Chasseur] bélier : " .. tostring(err) .. "\n") end
end
KvnChasseur.BelierAttaque = KvnChasseur.BelierAttaque or function(...) return KvnChasseur.CorpsBelier(...) end





local function dejaPose(f, enveloppe)
	local X = KAVEN and KAVEN.CorrectifsAddons
	for _ = 1, 8 do
		if f == enveloppe then return true end
		local dessous = X and isfunction(X.Dessous) and X.Dessous(f)
		if not dessous then
			local cle = X and istable(X.Enveloppes) and table.KeyFromValue(X.Enveloppes, f)
			if not cle then return false end
			dessous = X.Origines[cle]
		end
		f = dessous
	end
	return false
end

local function poser(classe, enveloppe, cleOrigine, cleArme)
	local sw = weapons.GetStored(classe)
	if not sw or type(sw.PrimaryAttack) ~= "function" then return false end
	if not dejaPose(sw.PrimaryAttack, enveloppe) then
		KvnChasseur[cleOrigine] = sw.PrimaryAttack
		sw.PrimaryAttack = enveloppe
	end

	for _, w in ipairs(ents.FindByClass(classe)) do
		local t = IsValid(w) and w.GetTable and w:GetTable()
		if type(t) == "table" and not dejaPose(t.PrimaryAttack, enveloppe) then
			t[cleArme] = t.PrimaryAttack
			t.PrimaryAttack = enveloppe
		end
	end
	return true
end


function KvnChasseur.PoserArmes()
	local n = 0
	if poser("dsr_taser", KvnChasseur.TaserAttaque, "TaserOrigine", "KvnChasTaserOrigine") then n = n + 1 end
	if poser("dsr_battering_ram", KvnChasseur.BelierAttaque, "BelierOrigine", "KvnChasBelierOrigine") then n = n + 1 end
	return n
end


KvnChasseur.Essayer("zones", KvnChasseur.PreparerZones)


hook.Add("InitPostEntity", "KvnChasseur_Armes", function()
	KvnChasseur.PoserArmes()
	timer.Simple(3, function() KvnChasseur.PoserArmes() end)
end)
hook.Add("OnReloaded", "KvnChasseur_Armes", function()
	timer.Simple(1, function() KvnChasseur.PoserArmes() end)
end)


timer.Create("KvnChasseur_ArmesFilet", 10, 6, function() KvnChasseur.PoserArmes() end)

