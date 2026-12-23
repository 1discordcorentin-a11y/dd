-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_scp106_containment_collision.lua
if SERVER then
    AddCSLuaFile()
end

local originalCollision
local containedPlayers = setmetatable({}, { __mode = "k" })
local lastModule, nextHookCheck = nil, 0

-- Preserve GuthSCP's collision policy outside containment (Entity, Entity -> boolean|nil).
local function containmentCollision(first, second)
    if containedPlayers[first] or containedPlayers[second] then return end
    return originalCollision(first, second)
end

-- Réinstalle le wrapper après un rechargement, sans empiler les anciennes versions (booléen).
local function refreshCollisionHook()
    local collisionHooks = hook.GetTable().ShouldCollide
    local current = collisionHooks and collisionHooks["guthscp106:nocollide"]
    if not current or current == containmentCollision then return false end

    local source = debug.getinfo(containmentCollision, "S").source
    while debug.getinfo(current, "S").source == source do
        local index = 1
        local name, value = debug.getupvalue(current, index)
        while name and name ~= "originalCollision" do
            index = index + 1
            name, value = debug.getupvalue(current, index)
        end
        if type(value) ~= "function" or value == current then return false end
        current = value
    end

    originalCollision = current
    hook.Add("ShouldCollide", "guthscp106:nocollide", containmentCollision)
    return true
end

-- Évite la reconstruction de tous les hooks à chaque tick, y compris après lua_refresh.
hook.Add("OnReloaded", "LD.SCP106.ContainmentCollision", function()
    nextHookCheck = 0
end)

-- Vérifie le confinement uniquement pour les porteurs de l'arme SCP-106.
-- CollisionRulesChanged reste exécuté hors de ShouldCollide, à chaque changement d'état.
hook.Add("Think", "LD.SCP106.ContainmentCollision", function()
    local module = guthscp and guthscp.modules and guthscp.modules.guthscp106
    if not module or not module.containment_cell_zone or not module.filter or not module.get_scps_106
        or not module.is_scp_106 or not module.is_in_containment_cell then
        lastModule = nil
        for ply in pairs(containedPlayers) do
            containedPlayers[ply] = nil
            if IsValid(ply) then ply:CollisionRulesChanged() end
        end
        return
    end

    local now = CurTime()
    local hookChanged = false
    if module ~= lastModule or now >= nextHookCheck then
        lastModule, nextHookCheck = module, now + 1
        hookChanged = refreshCollisionHook()
    end

    if module.filter:get_count() > 0 then
        for _, ply in ipairs(module.get_scps_106()) do
            if IsValid(ply) and ply:IsPlayer() then
                local contained = module.is_in_containment_cell(ply) and true or false
                if hookChanged or contained ~= (containedPlayers[ply] or false) then
                    containedPlayers[ply] = contained or nil
                    ply:CollisionRulesChanged()
                end
            end
        end
    end

    -- Un ancien porteur peut quitter le filtre pendant qu'il est dans la cellule.
    for ply in pairs(containedPlayers) do
        if not IsValid(ply) then
            containedPlayers[ply] = nil
        elseif not module.is_scp_106(ply) then
            containedPlayers[ply] = nil
            ply:CollisionRulesChanged()
        end
    end
end)

