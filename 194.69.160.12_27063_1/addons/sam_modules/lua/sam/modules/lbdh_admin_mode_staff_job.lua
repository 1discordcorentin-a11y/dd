-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/lbdh_admin_mode_staff_job.lua
-- LBDH — !admin (mode admin SAM) réservé au job Staff.
--
-- La commande !admin de SAM (cloak + god + noclip, cf. sam/modules/util.lua) est
-- désormais refusée à TOUS les grades sous superadmin, sauf s'ils sont sur le job
-- Staff au moment où ils la tapent. Le grade seul ne suffit plus : Helpeur ->
-- Admin Senior doivent d'abord prendre le job Staff (F4).
--
-- Deux garde-fous :
--   1. blocage à l'exécution (chat !admin, console `sam admin` et menu SAM passent
--      tous par le hook SAM.CanRunCommand) ;
--   2. sortie automatique du mode admin si le joueur quitte le job Staff après
--      l'avoir activé — sinon il suffisait de changer de job pour garder god +
--      noclip + cloak.
--
-- !unadmin n'est volontairement PAS restreint : il faut toujours pouvoir sortir
-- du mode admin, quel que soit le job.
--
-- Ce fichier ne touche pas à sam-169 (écrasé à chaque mise à jour de SAM) : il
-- s'ajoute par-dessus via le loader de modules de SAM.

if not SERVER then return end

-- Grades exemptés : superadmin et au-dessus. Comparaison EXACTE sur
-- ply:GetUserGroup(), surtout PAS ply:IsSuperAdmin() : sur ce serveur le rank
-- « Animateur » hérite de superadmin et renverrait true (même piège que dans
-- lbdh_medailles/sh_catalog.lua et jobs.lua).
local EXEMPT_GROUPS = {
	["superadmin"]  = true,
	["super-admin"] = true, ["super admin"] = true,
	["owner"]       = true,
	["fondateur"]   = true,
}

-- Commandes SAM concernées (nom en minuscules, tel que reçu par run_command).
local RESTRICTED_COMMANDS = {
	["admin"] = true,
}

local function is_exempt(ply)
	return EXEMPT_GROUPS[string.lower(ply:GetUserGroup() or "")] == true
end

-- `team_id` optionnel : OnPlayerChangedTeam nous donne le nouveau job directement.
local function is_staff_job(ply, team_id)
	team_id = team_id or ply:Team()

	if TEAM_STAFF and team_id == TEAM_STAFF then return true end

	-- Filet si TEAM_STAFF n'est pas encore défini (ordre de chargement) : le job
	-- Staff est le seul de jobs.lua marqué isStaff.
	local job = RPExtraTeams and RPExtraTeams[team_id]
	return job ~= nil and job.isStaff == true
end

hook.Add("SAM.CanRunCommand", "LBDH.AdminModeStaffJobOnly", function(ply, cmd_name)
	if not RESTRICTED_COMMANDS[cmd_name] then return end
	if sam.isconsole(ply) or not IsValid(ply) then return end -- console serveur : jamais bloquée
	if is_exempt(ply) then return end
	if is_staff_job(ply) then return end

	sam.player.send_message(ply, "Le mode admin est reserve au job Staff : prends le job Staff (F4) avant d'utiliser !admin.")

	return false -- nil = SAM fait son controle de permission normal, false = bloque
end)

-- Sortie du job Staff = sortie du mode admin (sauf grades exemptés).
hook.Add("OnPlayerChangedTeam", "LBDH.AdminModeStaffJobOnly", function(ply, _, after)
	if not IsValid(ply) then return end
	if is_exempt(ply) then return end
	if is_staff_job(ply, after) then return end
	if not ply:sam_get_nwvar("cloaked") then return end -- pas en mode admin

	ply:sam_uncloak()
	ply:GodDisable()
	if ply:GetMoveType() == MOVETYPE_NOCLIP then
		ply:SetMoveType(MOVETYPE_WALK)
	end

	sam.player.send_message(ply, "Mode admin desactive : tu n'es plus sur le job Staff.")
end)

