-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/property_freeze_all_owned/sh_prop.lua
timer.Simple(0, function()
	if CAMI then
		---@diagnostic disable-next-line: missing-fields
		CAMI.RegisterPrivilege({
			Name = "ppp_freeze_all_owned",
			---@diagnostic disable-next-line: assign-type-mismatch
			MinAccess = "admin",
			Description = "Разрешение на заморозку всех пропов игрока",
		})
	end
end)

properties.Add("ppp_freeze_all_owned", {
	MenuLabel = "Заморозить все пропы владельца",
	MenuIcon = "icon16/link.png",
	PrependSpacer = true,
	Order = 10000,

	Filter = function(_, _, ply)
		if ulx then
			return ply:query("ppp_freeze_all_owned")
		elseif CAMI then
			---@diagnostic disable-next-line: missing-parameter
			return CAMI.PlayerHasAccess(ply, "ppp_freeze_all_owned")
		else
			return ply:IsAdmin()
		end
	end,

	---@param prop PropertyAdd
	---@param ent Entity
	Action = function(self, ent)
		self:MsgStart()
		net.WriteEntity(ent)
		self:MsgEnd()
	end,

	---@param prop PropertyAdd
	---@param ply Player
	Receive = function(self, _, ply)
		local ent = net.ReadEntity()

		if not self:Filter(ent, ply) then
			return
		end

		if ent.PPP then
			PPP:FreezeOwnerEntities(ent.PPP.OwnerId64)

			if IsValid(ent.PPP.Player) then
				ent.PPP.Player._PPP_LastEntitiesFrozeTime = CurTime()
			end

			hook.Run("PPP_PlayerFreezedOwnerEntities", ply, ent.PPP.OwnerId64)
		end
	end,
})

