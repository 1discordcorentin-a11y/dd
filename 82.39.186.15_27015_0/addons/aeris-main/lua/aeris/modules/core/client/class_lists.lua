-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/class_lists.lua
local lists = {}

function Aeris.GetByClass(class)
	lists[class] = lists[class] or ents.FindByClass(class)

	return lists[class]
end

hook.Add("OnEntityCreated", "aeris/core/track-classes", function(ent)
	lists[ent:GetClass()] = nil
end)

hook.Add("EntityRemoved", "aeris/core/track-classes", function(ent, isFullUpdate)
	local class = ent:GetClass()
	if isFullUpdate then lists[class] = nil end
	if lists[class] then table.RemoveByValue(lists[class], ent) end
end)

