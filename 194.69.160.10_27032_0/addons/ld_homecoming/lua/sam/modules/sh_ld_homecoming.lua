-- oink.industries
-- lua source: addons/ld_homecoming/lua/sam/modules/sh_ld_homecoming.lua
-- SAM · ld_homecoming (migration / reset)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Homecoming_Admin")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Homecoming_Admin", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_homecoming_status") then
	return
end

command.set_category("LockDown")

local function reply(ply, msg)
	if IsValid(ply) then
		ply:ChatPrint("[ld_homecoming] " .. msg)
	else
		print("[ld_homecoming] " .. msg)
	end
end

command.new("ld_homecoming_status")
	:SetPermission("LD_Homecoming_Admin", "superadmin")
	:AddArg("player", { single_target = true, optional = true })
	:Help("Affiche le statut migration homecoming d'un joueur")
	:OnExecute(function(ply, targets)
		if not SERVER then return end
		local target = targets and targets[1]
		if not IsValid(target) then
			target = ply
		end
		if not IsValid(target) then
			return reply(ply, "Usage: !ld_homecoming_status <joueur>")
		end
		local fn = concommand.GetTable()["ld_homecoming_status"]
		if fn then
			fn(ply, "ld_homecoming_status", { target:SteamID64() })
		else
			reply(ply, "Commande console indisponible.")
		end
	end)
:End()

command.new("ld_homecoming_force")
	:SetPermission("LD_Homecoming_Admin", "superadmin")
	:AddArg("player", { single_target = true, optional = true })
	:Help("Force le reset + ouverture du menu homecoming")
	:OnExecute(function(ply, targets)
		if not SERVER then return end
		local target = (targets and targets[1]) or ply
		if not IsValid(target) then
			return reply(ply, "Usage: !ld_homecoming_force <joueur>")
		end
		if LD_Homecoming and LD_Homecoming.ForceReset and LD_Homecoming.OpenFor then
			LD_Homecoming.ForceReset(target, ply)
			LD_Homecoming.OpenFor(target, "force_sa")
			reply(ply, "Force reset + open pour " .. target:Nick())
			if IsValid(ply) then
				ply:sam_send_message("{A} a force le homecoming de {T}.", {
					A = ply, T = { target },
				})
			end
		else
			reply(ply, "Module homecoming indisponible.")
		end
	end)
:End()

command.new("ld_homecoming_rebuild_ranks")
	:SetPermission("LD_Homecoming_Admin", "superadmin")
	:Help("Reconstruit le cache des grades homecoming")
	:OnExecute(function(ply)
		if not SERVER then return end
		if LD_Homecoming and LD_Homecoming.RebuildRankCache then
			LD_Homecoming.RebuildRankCache()
			reply(ply, "Cache grades reconstruit.")
		else
			reply(ply, "Module homecoming indisponible.")
		end
	end)
:End()

