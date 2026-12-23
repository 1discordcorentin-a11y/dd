-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/_util.lua
local CONFIG = UBS_GLOBAL.Cfg

function UBS_GLOBAL:AddNPC(t)
    if (!t.name || !t.model || !string.find(t.model, ".mdl")) then return end

    if !CONFIG["NPC"][t.name] then CONFIG["NPC"][t.name] = t.model end
end

function UBS_GLOBAL:AddMission(t)
    if (!t.name || !t.transfer || !t.time || (!t.pos || !isvector(t.pos)) || (!t.ang || !isangle(t.ang))) then return end

    local key = table.Count(CONFIG["Mission"])

    for i = 1, key do
        if table.HasValue(CONFIG["Mission"][i], t.name) then
            return
        end
    end

    if !CONFIG["Mission"][(key+1)] then
        CONFIG["Mission"][(key+1)] = {name = t.name, transfer = t.transfer, time = t.time, pos = t.pos, ang = t.ang}
    end
end
