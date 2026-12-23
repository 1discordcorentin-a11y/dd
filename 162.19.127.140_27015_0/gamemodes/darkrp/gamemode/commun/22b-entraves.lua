-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/22b-entraves.lua


















KAVEN.Entraves = KAVEN.Entraves or {}
local EN = KAVEN.Entraves





EN.Vendues = {}
EN.Cachees = {
	weapon_cuff_elastic = true,
	weapon_cuff_rope = true,
	weapon_cuff_standard = true, weapon_cuff_police = true, weapon_cuff_plastic = true,
	weapon_cuff_shackles = true, weapon_cuff_tactical = true,
	weapon_leash_rope = true, weapon_leash_elastic = true,
}



EN.Reglages = {
	weapon_cuff_rope    = { CuffTime = 2, CuffStrength = 1.5, CuffStrengthVariance = 0.1, CuffRegen = 0.8, CuffRegenVariance = 0.1 },
	weapon_cuff_elastic = { CuffReusable = true, CuffTime = 2, CuffStrength = 1.5, CuffStrengthVariance = 0.1, CuffRegen = 1.0, CuffRegenVariance = 0.1 },
}
EN.Modele = "models/props_lab/box01a.mdl"
EN.DelaiClic = 0.12
EN.Duree = 300


if CUFFS_RESTRAINTS and CUFFS_RESTRAINTS.Binds and CUFFS_RESTRAINTS.Strings then
	local B, S = CUFFS_RESTRAINTS.Binds, CUFFS_RESTRAINTS.Strings
	B.Gag.FallbackBindString, B.Gag.ActionString, B.Gag.ActionStringAlt = "[CLIC GAUCHE]", "%s : bâillonner", "%s : retirer le bâillon"
	B.Blind.FallbackBindString, B.Blind.ActionString, B.Blind.ActionStringAlt = "[CLIC DROIT]", "%s : bander les yeux", "%s : retirer le bandeau"
	B.Release.FallbackBindString, B.Release.ActionString = "[UTILISER]", "%s : libérer"
	B.Drag.FallbackBindString, B.Drag.ActionString, B.Drag.ActionStringAlt = "[RECHARGER]", "%s : tirer par le lien", "%s : lâcher le lien"
	B.Tie.FallbackBindString, B.Tie.ActionString, B.Tie.ActionStringAlt = "[UTILISER]", "%s + %s : attacher l'otage", "%s + %s : confier l'otage"
	B.Breakout.FallbackBindString, B.Breakout.ActionString = "[CLIC GAUCHE]", "%s : se débattre"
	S.Kidnapper.WeaponRecharging, S.Kidnapper.KidnapInProgress, S.Kidnapper.ReleaseInProgress = "Recharge", "Ligotage...", "Libération..."
	S.KidnapInProgress = "Ligotage..."
	local H = S.Handcuffed
	H.BoundStandard, H.BoundStrong, H.BoundWeak = "Tu as les mains liées%s", "Tes liens sont très serrés%s", "Tes liens sont lâches%s"
	H.BoundMaterialSturdy, H.BoundMaterialFlimsy = " (lien solide)", " (lien fragile)"
	H.Blind, H.Gagged, H.ChangeWeapon, H.WeaponName = "On t'a bandé les yeux", "On t'a bâillonné", "Prends « %s » pour te débattre", "Mains liées"
	S.DarkRP.WarrantBlocked = "Pas de mandat les mains liées."
	S.DarkRP.JobBlocked = "Pas de changement de métier les mains liées."
	S.DarkRP.NameBlocked = "Pas de changement de nom les mains liées."

	S.Logs.PlayerHandcuffedBy = ""
end

function EN.Appliquer()
	local liste = list.GetForEdit("Weapon")

	for classe in pairs(EN.Cachees) do liste[classe] = nil end






	for classe in pairs(EN.Vendues) do
		local e = liste[classe]
		if e then e.Spawnable, e.AdminOnly = true, true end
	end
	for classe in pairs(EN.Cachees) do
		local sw = weapons.GetStored(classe)
		if sw then sw.Spawnable, sw.AdminOnly = false, true end
	end
	for classe, r in pairs(EN.Reglages) do
		local sw = weapons.GetStored(classe)
		if sw then
			for k, v in pairs(r) do sw[k] = v end
			sw.WorldModel = EN.Modele
		end
	end

	local lien = weapons.GetStored("weapon_handcuffed")
	if lien and not lien.KvnDebattre then
		local origine = lien.PrimaryAttack
		lien.KvnDebattre = true
		lien.PrimaryAttack = function(self, ...)
			self:SetNextPrimaryFire(CurTime() + EN.DelaiClic)
			return origine(self, ...)
		end
	end


	local m = weapons.GetStored("kvn_menottes")
	if m then m.IsDarkRPArrestStick = true end

	local c = GAMEMODE and GAMEMODE.Config
	if c then
		c.DisallowDrop = c.DisallowDrop or {}
		c.DisallowDrop.weapon_handcuffed = true
		c.noStripWeapons = c.noStripWeapons or {}
		c.noStripWeapons.weapon_handcuffed = true
	end
end
local function appliquer() EN.Appliquer() end
hook.Add("PostGamemodeLoaded", "kaven_entraves", appliquer)
hook.Add("InitPostEntity", "kaven_entraves", appliquer)
hook.Add("OnReloaded", "kaven_entraves", appliquer)


function EN.Ligote(ply)
	return IsValid(ply) and ply.IsHandcuffed ~= nil and ply:IsHandcuffed() == true
end

if CLIENT then return end


function EN.Refus(auteur, cible)
	if not (IsValid(cible) and cible:IsPlayer()) then return nil end
	if (TEAM_STAFF and cible:Team() == TEAM_STAFF) or (IsValid(auteur) and TEAM_STAFF and auteur:Team() == TEAM_STAFF) then
		return "Pas le staff en service."
	end
	local Z = KAVEN.ZoneSure
	if Z and Z.Dedans and (Z.Dedans(cible:GetPos()) or (IsValid(auteur) and Z.Dedans(auteur:GetPos()))) then
		return "Pas dans la zone sûre."
	end
	if KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(cible) then return "Il a déjà les menottes." end
	if (cible.isArrested and cible:isArrested()) or cible.KvnPolEcrou then return "Il est en prison." end
	if cible:InVehicle() then return "Pas dans un véhicule." end
	if KvnCombat and isfunction(KvnCombat.DansUnCombat) and (KvnCombat.DansUnCombat(cible) or (IsValid(auteur) and KvnCombat.DansUnCombat(auteur))) then
		return "Pas sur le Ring."
	end
	return nil
end


hook.Add("CuffsCanHandcuff", "kaven_entraves", function(auteur, cible)
	local refus = EN.Refus(auteur, cible)
	if not refus then return end
	if IsValid(auteur) and (auteur.KvnEntraveDit or 0) < CurTime() then
		auteur.KvnEntraveDit = CurTime() + 3
		DarkRP.notify(auteur, 1, 4, refus)
	end
	return false
end)


hook.Add("CanKnockoutPlayer", "kaven_entraves", function(cible)
	if EN.Ligote(cible) then return false end
end)


hook.Add("PlayerCanPickupWeapon", "kaven_entraves", function(ply, arme)
	if not IsValid(arme) or not EN.Cachees[arme:GetClass()] then return end

	if arme:GetClass() == "weapon_cuff_elastic" and KvnSerflex and isfunction(KvnSerflex.Echanger) then KvnSerflex.Echanger(ply) end
	return false
end)




hook.Add("OnHandcuffed", "kaven_entraves", function(auteur, cible, lien)
	if not IsValid(lien) then return end
	lien.KvnPose = true
	timer.Simple(EN.Duree, function()
		if IsValid(lien) and IsValid(lien.Owner) and lien.Uncuff then lien:Uncuff() end
	end)
end)


hook.Add("WeaponEquip", "kaven_entraves", function(arme)
	if not IsValid(arme) then return end
	local classe = arme:GetClass()
	if EN.Cachees[classe] then
		timer.Simple(0, function() if IsValid(arme) then arme:Remove() end end)
		return
	end
	if classe ~= "weapon_handcuffed" then return end
	timer.Simple(0, function()
		if IsValid(arme) and not arme.KvnPose and arme.Uncuff then arme:Uncuff() end
	end)
end)


hook.Add("OnHandcuffTied", "kaven_entraves", function(auteur, cible, lien, crochet)
	if not (IsValid(crochet) and IsValid(crochet:GetParent())) then return end
	timer.Simple(0, function()
		if IsValid(lien) and lien.GetKidnapper and lien:GetKidnapper() == crochet then
			lien:SetKidnapper(IsValid(auteur) and auteur or NULL)
		end
		if IsValid(crochet) then crochet:Remove() end
	end)
	if IsValid(auteur) then DarkRP.notify(auteur, 1, 4, "Attache-le à un mur ou au sol, pas à un objet ni à un véhicule.") end
end)


local function lacher(ply)
	for _, lien in ipairs(ents.FindByClass("weapon_handcuffed")) do
		if lien.GetKidnapper and lien:GetKidnapper() == ply then lien:SetKidnapper(NULL) end
	end
end
hook.Add("PlayerEnteredVehicle", "kaven_entraves", function(ply) lacher(ply) end)
hook.Add("OnHandcuffStartDragging", "kaven_entraves", function(ply)
	if IsValid(ply) and ply:InVehicle() then lacher(ply) end
end)

