-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/57b-armes-par-metier.lua











































KAVEN.ArmesMetier = KAVEN.ArmesMetier or {}
local AM = KAVEN.ArmesMetier


AM.Niveaux = { aucune = 0, metier = 0, blanche = 1, poing = 2, toutes = 3 }
AM.Poids = { blanche = 1, poing = 2, feu = 3 }



AM.Metiers = {
	medecin = "aucune", staff = "aucune",
	citoyen = "blanche", casino = "blanche", depanneur = "blanche", journaliste = "blanche", organisateur = "blanche",
	cuisinier = "blanche", afk = "blanche", mineur = "blanche", foreur = "blanche",
	tresor = "blanche", smoothie = "blanche", bitcoin = "blanche", entrepreneur = "blanche", vigneron = "blanche",
	bus = "blanche", eboueur = "blanche",

	pompier = "blanche",
	vendeurarmes = "poing", urssaf = "poing", maire = "poing", garde = "poing",

	banquier = "poing",
	gendarme = "metier", commissaire = "metier", raid = "metier", bac = "metier",
	chasseur = "toutes", securite = "toutes", brinks = "toutes",
}
AM.Categories = {
	["Criminels"] = "toutes", ["Farm illégal"] = "toutes", ["Famille"] = "toutes",
	["Police"] = "metier", ["Staff"] = "aucune",
}

AM.Phrases = {
	aucune  = "aucune arme, seulement les outils de ton métier",
	metier  = "seulement les armes de ton métier",
	blanche = "seulement les armes blanches",
	poing   = "seulement les armes de poing et les armes blanches",
}




local POING = {
	weapon_pistol = true, weapon_357 = true, weapon_deagle2 = true, weapon_glock2 = true, weapon_fiveseven2 = true,
	weapon_p2282 = true,
}
local FEU = {
	weapon_smg1 = true, weapon_ar2 = true, weapon_shotgun = true, weapon_crossbow = true, weapon_rpg = true,
	weapon_frag = true, weapon_slam = true, weapon_m42 = true, weapon_mp52 = true, weapon_pumpshotgun2 = true,
	weapon_mac102 = true, weapon_ak47custom = true, weapon_ak472 = true, ls_sniper = true, weapon_flechettegun = true,

}
local BLANCHE = { weapon_crowbar = true }

local BASES_BLANCHES = {
	csgo_baseknife = true, rust_throwable_melee_base = true, tfa_knife_base = true, tfa_sword_advanced_base = true,
	tfa_melee_base = true, tfa_bash_base = true,
}

local MOTS_BLANCHES = { "knife", "couteau", "karambit", "machete", "katana", "sword" }
local TENUES_POING = { pistol = true, revolver = true, duel = true }

local OUTILS = { zfs_knife = true }

local function contientMot(classe)
	for _, m in ipairs(MOTS_BLANCHES) do
		if string.find(classe, m, 1, true) then return true end
	end
	return false
end

local function calculer(classe)
	if OUTILS[classe] then return nil end
	if POING[classe] then return "poing" end
	if FEU[classe] then return "feu" end
	if BLANCHE[classe] then return "blanche" end
	local st = weapons.Get(classe)
	if not istable(st) then return nil end
	if st.ARC9 or string.StartWith(classe, "arc9_") then
		if contientMot(classe) then return "blanche" end
		local P = KAVEN.Armes and KAVEN.Armes.Precision
		local fam = P and P.Familles and P.Familles[classe]
		if fam then return fam == "pistolet" and "poing" or "feu" end
		return TENUES_POING[string.lower(tostring(st.HoldType or ""))] and "poing" or "feu"
	end
	local base, n = st.Base, 0
	while isstring(base) and n < 10 do
		if BASES_BLANCHES[base] then return "blanche" end
		local b = weapons.GetStored(base)
		base, n = b and b.Base, n + 1
	end
	if contientMot(classe) then return "blanche" end
	return nil
end

local genres = {}


function AM.Genre(arme)
	local classe = isstring(arme) and arme or (IsValid(arme) and arme:GetClass())
	if not classe then return nil end
	local g = genres[classe]
	if g == nil then
		g = calculer(classe) or false
		genres[classe] = g
	end
	return g or nil
end






AM.GradesLibres = { sadmin = true }


function AM.Libre(ply)
	if ply:IsBot() then return true end
	local ST = KAVEN.Staff
	local rang = ST and ST.Rang and ST.Rang(ply) or string.lower(ply:GetUserGroup() or "user")
	local hauts = ST and ST.HautsGrades or { gerant = true, responsable = true, fondateur = true, superadmin = true }
	if hauts[rang] or AM.GradesLibres[rang] then return true end
	local PU = KvnPurge
	if PU ~= nil and PU.EnPurge ~= nil and PU.EnPurge() == true then return true end

	local WF = KvnWildfire
	return WF ~= nil and WF.Phase ~= nil and WF.Phase() >= 2 and WF.Phase() <= 5
end


function AM.Niveau(ply)
	local job = ply.getJobTable and ply:getJobTable()

	if SERVER and ply.KvnPolService then return "metier", job end
	if not istable(job) then return "toutes" end
	return AM.Metiers[job.command] or AM.Categories[job.category] or "blanche", job
end

local function dotation(job, classe)
	for _, c in ipairs(istable(job) and istable(job.weapons) and job.weapons or {}) do
		if c == classe then return true end
	end
	return false
end


function AM.Permise(ply, arme)
	if not IsValid(arme) then return true end
	local g = AM.Genre(arme)
	if not g or AM.Libre(ply) then return true end
	local niveau, job = AM.Niveau(ply)
	if AM.Poids[g] <= (AM.Niveaux[niveau] or 3) then return true end
	if dotation(job, arme:GetClass()) then return true end

	if arme:GetNW2Entity("KvnPolice") == ply or arme:GetNW2Entity("kvn_arme_de") == ply
		or arme:GetNW2Bool("kvn_arme_event", false) then
		return true
	end
	if SERVER and (arme.KvnPolice == ply or arme.KvnMairieGarde == ply) then

		arme:SetNW2Entity("kvn_arme_de", ply)
		return true
	end
	return false, niveau, job
end



local dernier = {}
local function prevenir(ply, niveau, job)
	if not SERVER or (dernier[ply] or 0) > CurTime() then return end
	dernier[ply] = CurTime() + 3
	local nom = ply.KvnPolService and "Policier" or (istable(job) and job.name) or "Ton métier"
	local texte = nom .. " : " .. (AM.Phrases[niveau] or AM.Phrases.blanche) .. ". Cette arme reste rangée."
	if DarkRP and DarkRP.notify then DarkRP.notify(ply, 1, 5, texte) else ply:ChatPrint(texte) end
end


hook.Add("PlayerSwitchWeapon", "kaven_armes_metier", function(ply, ancienne, neuve)
	if not IsValid(neuve) then return end
	local ok, niveau, job = AM.Permise(ply, neuve)
	if ok then return end
	prevenir(ply, niveau, job)
	return true
end)

if SERVER then

	function AM.Ranger(ply)
		for _, c in ipairs({ "kvn_mains", "keys", "weapon_fists" }) do
			if ply:HasWeapon(c) then ply:SelectWeapon(c) return true end
		end
		return false
	end



	timer.Create("kaven_armes_metier", 1, 0, function()
		for _, ply in player.Iterator() do
			if ply:Alive() then
				local w = ply:GetActiveWeapon()
				if IsValid(w) then
					local ok, niveau, job = AM.Permise(ply, w)
					if not ok and AM.Ranger(ply) then prevenir(ply, niveau, job) end
				end
			end
		end
	end)



	hook.Add("WeaponEquip", "kaven_armes_metier", function(arme, ply)
		if not (IsValid(arme) and IsValid(ply) and ply:IsPlayer()) or not AM.Genre(arme) then return end
		local classe = arme:GetClass()
		for _, e in ipairs(ents.FindByClass("kvn_mallette")) do
			local d = e.KavenCaisseEvent and e.KvnPrise and e.Donnees and e:Donnees()
			if istable(d) and d.classe == classe and e:GetPos():DistToSqr(ply:GetPos()) < 90000 then
				arme.kvnArmeEvent = true
				arme:SetNW2Bool("kvn_arme_event", true)
				return
			end
		end
	end)

	hook.Add("PlayerDisconnected", "kaven_armes_metier", function(ply) dernier[ply] = nil end)

	concommand.Add("kaven_armes_metier", function(ply, _, args)
		if IsValid(ply) and not ply:IsSuperAdmin() then return end
		local function dire(s) if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, s) else MsgN(s) end end
		local q = string.lower(table.concat(args, " "))
		if q ~= "" then
			for _, p in ipairs(player.GetHumans()) do
				if string.find(string.lower(p:Nick()), q, 1, true) then
					local niveau, job = AM.Niveau(p)
					dire(string.format("[KAVEN] %s (%s, %s%s) :", p:Nick(), istable(job) and job.name or "?", niveau,
						AM.Libre(p) and ", jamais bloque" or ""))
					for _, w in ipairs(p:GetWeapons()) do
						local g = AM.Genre(w)
						if g then dire(string.format("    %-28s %-8s %s", w:GetClass(), g, AM.Permise(p, w) and "permise" or "RANGEE")) end
					end
				end
			end
			return
		end
		local joueurs, armes, rangees = 0, 0, 0
		for _, p in ipairs(player.GetHumans()) do
			joueurs = joueurs + 1
			for _, w in ipairs(p:GetWeapons()) do
				if AM.Genre(w) then
					armes = armes + 1
					if not AM.Permise(p, w) then rangees = rangees + 1 end
				end
			end
		end
		dire(string.format("[KAVEN] armes par metier : %d joueurs, %d armes portees, %d qui restent rangees", joueurs, armes, rangees))
	end)
end

