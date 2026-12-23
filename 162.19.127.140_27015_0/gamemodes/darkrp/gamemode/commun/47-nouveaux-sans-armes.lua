-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/47-nouveaux-sans-armes.lua

















KAVEN.Nouveaux = KAVEN.Nouveaux or {}
local NV = KAVEN.Nouveaux

NV.Duree = 30 * 60
NV.NW = "kvn_nouveau"


function NV.EstUneArme(arme)
	if not IsValid(arme) then return false end
	if arme.ARC9 then return true end
	return (arme.GetMaxClip1 and arme:GetMaxClip1() > 0) or (arme.GetPrimaryAmmoType and arme:GetPrimaryAmmoType() >= 0)
end

hook.Add("StartCommand", "kaven_nouveaux_sans_armes", function(ply, cmd)
	if not ply:GetNW2Bool(NV.NW, false) or not cmd:KeyDown(IN_ATTACK) then return end
	if not NV.EstUneArme(ply:GetActiveWeapon()) or (CLIENT and KAVEN.Columns and (KAVEN.Columns.Pending or KAVEN.Columns.BlockAttack)) then return end
	cmd:RemoveKey(IN_ATTACK)
	if SERVER and (ply.KvnNouveauDit or 0) < CurTime() then
		ply.KvnNouveauDit = CurTime() + 6
		local reste = math.max(1, math.ceil(NV.Reste(ply) / 60))
		DarkRP.notify(ply, 1, 6, "Nouveau en ville : tu pourras tirer dans " .. reste .. " min. Profites-en pour découvrir la ville !")
	end
end)

if SERVER then


	function NV.Reste(ply)
		if not ply.sam_get_play_time then return 0 end
		if not ply:sam_get_nwvar("is_authed") then return NV.Duree end
		return math.max(0, NV.Duree - ply:sam_get_play_time())
	end

	function NV.Mettre(ply)
		if not IsValid(ply) or ply:IsBot() then return end
		local nouveau = NV.Reste(ply) > 0


		if nouveau and ply.sam_get_nwvar and ply:sam_get_nwvar("is_authed") then ply.KvnNouveauVu = true end
		if ply:GetNW2Bool(NV.NW, false) ~= nouveau then
			ply:SetNW2Bool(NV.NW, nouveau)
			if not nouveau and ply.KvnNouveauVu then
				ply.KvnNouveauVu = nil
				DarkRP.notify(ply, 0, 8, "30 minutes de jeu : tes armes sont débloquées. Bon jeu !")
			end
		end
	end

	hook.Add("PlayerInitialSpawn", "kaven_nouveaux_sans_armes", function(ply) NV.Mettre(ply) end)
	hook.Add("SAM.AuthedPlayer", "kaven_nouveaux_sans_armes", function(ply) timer.Simple(0, function() NV.Mettre(ply) end) end)
	timer.Create("kaven_nouveaux_sans_armes", 15, 0, function()
		for _, ply in ipairs(player.GetHumans()) do NV.Mettre(ply) end
	end)


	hook.Add("EntityTakeDamage", "kaven_nouveaux_sans_armes", function(cible, dmg)
		if not (IsValid(cible) and cible:IsPlayer()) then return end
		local auteur = dmg:GetAttacker()
		if IsValid(auteur) and auteur:IsPlayer() and auteur ~= cible and auteur:GetNW2Bool(NV.NW, false)
			and (dmg:IsBulletDamage() or dmg:IsExplosionDamage()) then
			return true
		end
	end)
end

