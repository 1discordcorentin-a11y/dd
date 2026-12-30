-- oink.industries
-- lua source: addons/ark_sam/lua/sam/modules/remboursement.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

sam.permissions.add("remboursement", "Staff", "admin")

command.set_category("Arkaia")

command.new("remboursement")
	:SetPermission("remboursement", "admin")

	:AddArg("player", {single_target = true})

	:Help("Ouvre le menu de remboursement pour la dernière mort en combat d'un joueur")

	:OnExecute(function(admin, targets)
		local target = targets[1]
		local cid = tonumber(target.ark_char_id) or tonumber(target:GetNWInt("CharacterId", 0)) or 0

		if cid <= 0 then
			admin:ChatPrint("[Remboursement] Ce joueur n'a pas de personnage actif.")
			return
		end

		-- L'ENVOI EST DIFFERE, et il doit l'etre : la recherche descend en base
		-- quand la memoire est vide. La forme du payload ne change pas, donc le
		-- menu client n'a rien a adapter.
		local function Envoyer(log)
			local itemData = {}
			if log and log.items then
				for slot, itemID in pairs(log.items) do
					local cfg = ArkItemConfig and ArkItemConfig[itemID]
					itemData[slot] = {
						id     = itemID,
						name   = cfg and cfg.name or itemID,
						rarity = cfg and cfg.rarity or "commun",
					}
				end
			end

			local data = {
				targetName    = IsValid(target) and target:Nick() or "?",
				targetSteamID = IsValid(target) and target:SteamID64() or "",
				charId        = cid,
				hasLog        = log ~= nil,
				items         = itemData,
				timestamp     = log and log.timestamp or 0,
			}

			if not IsValid(admin) then return end
			net.Start("ARK_SAM_Remboursement_Open")
				net.WriteString(util.TableToJSON(data))
			net.Send(admin)
		end

		-- LA MEMOIRE D'ABORD, LA BASE ENSUITE.
		--
		-- `ArkInventory.DeathLogs` ne survit pas a un redemarrage. Un joueur qui
		-- mourait puis attendait que le staff s'en occupe s'entendait repondre
		-- « aucune mort enregistree » alors que son equipement avait bel et bien
		-- ete detruit — signale le 23/08. `ARK_DEATHLOG.Dernier` regarde la
		-- memoire, puis la trace ecrite en base.
		if ARK_DEATHLOG and ARK_DEATHLOG.Dernier then
			ARK_DEATHLOG.Dernier(cid, Envoyer)
		else
			Envoyer(ArkInventory and ArkInventory.DeathLogs and ArkInventory.DeathLogs[cid])
		end
	end)
:End()

if SERVER then
	util.AddNetworkString("ARK_SAM_Remboursement_Open")
end

if CLIENT then
	net.Receive("ARK_SAM_Remboursement_Open", function()
		local data = util.JSONToTable(net.ReadString()) or {}
		if ARK_OpenRemboursementPanel then
			ARK_OpenRemboursementPanel(data)
		end
	end)
end

