-- oink.industries
-- lua source: addons/ld_intranet/lua/sam/modules/sh_ld_intranet_budget.lua
-- SAM · budget intranet A.R.O.S. (ld_intranet)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Intranet_Budget")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Intranet_Budget", "LockDown", "admin")
	end
end

if command.get_command and command.get_command("ld_budget_clear_cd") then
	return
end

command.set_category("LockDown")

command.new("ld_budget_clear_cd")
	:Aliases("aros_budget_cd", "ld_budget_cd")
	:SetPermission("LD_Intranet_Budget", "admin")
	:Help("Intranet budget : reset le cooldown de changement de repartition")
	:OnExecute(function(ply)
		if not SERVER then return end
		if not LD_Intranet or not LD_Intranet.BudgetClearCooldown then
			if IsValid(ply) then ply:ChatPrint("[ld_intranet] module budget indisponible") end
			return
		end
		LD_Intranet.BudgetClearCooldown(ply)
		if IsValid(ply) then
			ply:sam_send_message("{A} a reset le cooldown budget A.R.O.S.", { A = ply })
		end
	end)
:End()

command.new("ld_budget_reset")
	:Aliases("aros_budget_reset")
	:SetPermission("LD_Intranet_Budget", "admin")
	:Help("Intranet budget : remet 10/35/35/20 et clear le cooldown")
	:OnExecute(function(ply)
		if not SERVER then return end
		if not LD_Intranet or not LD_Intranet.BudgetForceDefaults then
			if IsValid(ply) then ply:ChatPrint("[ld_intranet] module budget indisponible") end
			return
		end
		LD_Intranet.BudgetForceDefaults(ply)
		if IsValid(ply) then
			ply:sam_send_message("{A} a reset le budget A.R.O.S. (defauts).", { A = ply })
		end
	end)
:End()

