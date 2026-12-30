-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/sh_property_remove_all_owned.lua
timer.Simple(0, function()
	if CAMI then
		---@diagnostic disable-next-line: missing-fields
		CAMI.RegisterPrivilege({
			Name = "ppp_remove_all_owned",
			---@diagnostic disable-next-line: assign-type-mismatch
			MinAccess = "admin",
			Description = "Разрешение на удаление всех пропов игрока",
		})
	end
end)

properties.Add("ppp_remove_all_owned", {
	MenuLabel = "Удалить все пропы владельца",
	MenuIcon = "icon16/cross.png",
	Order = 10001,

	Filter = function(_, _, ply)
		if ulx then
			return ply:query("ppp_remove_all_owned")
		elseif CAMI then
			---@diagnostic disable-next-line: missing-parameter
			return CAMI.PlayerHasAccess(ply, "ppp_remove_all_owned")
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
			PPP:RemoveOwnerEntities(ent.PPP.OwnerId64)

			hook.Run("PPP_PlayerRemovedOwnerEntities", ply, ent.PPP.OwnerId64)
		end
	end,
})

