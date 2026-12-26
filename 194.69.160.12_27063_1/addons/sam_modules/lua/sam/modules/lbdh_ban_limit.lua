-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/lbdh_ban_limit.lua
-- LBDH — limite de ban des grades staff portée à 1 an.
--
-- Le "ban limit" d'un grade n'est PAS dans un fichier lua : il est stocké en base
-- (table `sam_ranks`, colonne `ban_limit`, en MINUTES) et se règle normalement à la
-- main via `sam changerankbanlimit <grade> 1y`. Ce module applique le réglage
-- automatiquement au chargement des grades, pour tous les grades qui ont la
-- permission "ban" (héritage compris) — pas besoin de connaître leurs noms exacts.
--
-- Règles de sûreté :
--   * on ne fait que MONTER une limite, jamais la descendre ;
--   * un grade à 0 = ban illimité → on n'y touche pas (0 n'est pas "zéro minute") ;
--   * superadmin est ignoré par SAM lui-même (change_ban_limit sort tôt) ;
--   * les grades de lbdh_staff_ranks (LBDH_StaffRanks.Managed) sont sautés :
--     leur ban_limit est déclaré dans RANKS et synchronisé au démarrage. Sans
--     cette exception, le plafond 24h du helpeur repassait à un an à chaque
--     boot, la règle « on ne fait que monter » jouant contre lui.
--
-- Le réglage est persistant en base : une fois le serveur redémarré une fois avec
-- ce fichier, on peut le supprimer si on veut pouvoir rebaisser une limite à la
-- main (sinon elle serait remise à 1 an au prochain boot).

if not SERVER then return end

local ONE_YEAR = 525600 -- minutes (SAM : 1y = 525600 min, max autorisé 31536000)

local function apply_ban_limits()
	if not sam.ranks.ranks_loaded() then return end

	local changed = 0

	for name, rank in pairs(sam.ranks.get_ranks()) do
		local managed = LBDH_StaffRanks and LBDH_StaffRanks.Managed
		          and LBDH_StaffRanks.Managed[name]

		if name ~= "superadmin" and not managed
		   and sam.ranks.has_permission(name, "ban") then
			local limit = tonumber(rank.ban_limit) or 0

			-- 0 = illimité, et on ne redescend jamais une limite déjà >= 1 an
			if limit ~= 0 and limit < ONE_YEAR then
				sam.ranks.change_ban_limit(name, ONE_YEAR)
				changed = changed + 1

				MsgN(("[LBDH] Ban limit de '%s' : %s -> 1y"):format(
					name, sam.reverse_parse_length(limit)
				))
			end
		end
	end

	if changed > 0 then
		MsgN(("[LBDH] Ban limit : %d grade(s) passé(s) à 1 an."):format(changed))
	end
end

hook.Add("SAM.LoadedRanks", "LBDH.BanLimitOneYear", function()
	timer.Simple(1, apply_ban_limits)
end)

-- Filet si les grades étaient déjà chargés au moment où ce fichier est lu
-- (rechargement lua à chaud : le hook SAM.LoadedRanks ne repassera pas).
if sam.ranks.ranks_loaded and sam.ranks.ranks_loaded() then
	timer.Simple(1, apply_ban_limits)
end

