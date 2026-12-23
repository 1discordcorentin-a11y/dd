-- oink.industries
-- lua source: addons/ld_afk/lua/sam/modules/sh_ld_afk.lua
-- SAM · ld_afk (force / clear AFK)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("ld_afk_manage")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("ld_afk_manage", "LockDown", "admin")
	end
end

if command.get_command and command.get_command("ld_afk_force") then
	return
end

command.set_category("LockDown")

command.new("ld_afk_force")
	:SetPermission("ld_afk_manage", "admin")
	:AddArg("player", { single_target = true })
	:Help("Force le statut AFK d'un joueur")
	:OnExecute(function(ply, targets)
		if not SERVER then return end
		local target = targets and targets[1]
		if not IsValid(target) then return end
		if LD_AFK and LD_AFK.ForceAFK then
			LD_AFK.ForceAFK(target)
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a force AFK sur {T}.", {
				A = ply, T = { target },
			})
		end
	end)
:End()

command.new("ld_afk_clear")
	:Aliases("ld_afk_wake")
	:SetPermission("ld_afk_manage", "admin")
	:AddArg("player", { single_target = true })
	:Help("Retire le statut AFK d'un joueur")
	:OnExecute(function(ply, targets)
		if not SERVER then return end
		local target = targets and targets[1]
		if not IsValid(target) then return end
		if LD_AFK and LD_AFK.MarkActive then
			LD_AFK.MarkActive(target)
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a leve l'AFK de {T}.", {
				A = ply, T = { target },
			})
		end
	end)
:End()

