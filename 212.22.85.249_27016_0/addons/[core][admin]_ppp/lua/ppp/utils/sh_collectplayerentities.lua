-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/utils/sh_collectplayerentities.lua
---@param ply Player
---@return Entity[]
function PPP:CollectPlayerEntities(ply)
	local entities = {}

	for _, ent in ents.Iterator() do
		---@cast ent Entity

        if self:IsOwner(ply, ent) then
			table.insert(entities, ent)
		end
	end

	return entities
end

