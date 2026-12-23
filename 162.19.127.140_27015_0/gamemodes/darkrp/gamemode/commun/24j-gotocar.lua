-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/24j-gotocar.lua









KAVEN.GotoCar = KAVEN.GotoCar or {}
local GC = KAVEN.GotoCar
GC.Droit = "gotocar"

function GC.Definir()
	if not (sam and sam.command and isfunction(sam.command.new)) then return false end
	sam.command.new("gotocar")
		:SetCategory("Teleport")
		:DisallowConsole()
		:SetPermission(GC.Droit, "admin")
		:AddArg("player", { single_target = true, allow_higher_target = true, cant_target_self = true })
		:Help("Te téléporte à côté de la voiture d'un joueur (celle où il est, sinon celle qu'il a sortie).")
		:OnExecute(function(ply, cibles)
			if isfunction(GC.Executer) then GC.Executer(ply, cibles and cibles[1]) end
		end)
	:End()
	return true
end

GC.Definir()

hook.Add("InitPostEntity", "kaven_gotocar_commande", function()
	if not (sam and sam.command and isfunction(sam.command.get_command) and sam.command.get_command("gotocar")) then
		GC.Definir()
	end
end)

