-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/ents/_trigger_shared/cl_trigger_shared.lua
---@class (partial) ent_clib_trigger_shared
local ENT = ENT

---@type { [integer]: integer[] }
CLib._ClientTriggerCache = CLib._ClientTriggerCache or {}

--- Called when is fully synced
---@diagnostic disable-next-line: unused
function ENT:OnFullSync()
    -- for override
end

--- Collects entities from cache
---
--- WARN: some entities may be `NULL` due to being not synced to the client (PVS/Dormant)
---
---@return Entity[]
function ENT:CacheCollectEntities()
    local triggerCache = CLib._ClientTriggerCache[self:EntIndex()]

    if not triggerCache then
        return {}
    end

    local entities = {}

    for i, entIdx in ipairs(triggerCache) do
        entities[i] = Entity(entIdx)
    end

    return entities
end

--- Checks if entity is in cache/list
---@param ent integer|Entity # Either entity or entity index
---@return boolean
function ENT:CacheHasEntity(ent)
    local triggerCache = CLib._ClientTriggerCache[self:EntIndex()]

    if not triggerCache then
        return false
    end

    local entIdx

    if type(ent) == "number" then
        entIdx = ent
    else
        entIdx = ent:EntIndex()
    end

    return table.HasValueInSequence(triggerCache, entIdx)
end

----------------------------
-- Private implementation --
----------------------------

--- NOTE: this is STATIC function!
---@protected
---@return "full"|"add"|"remove" syncType
---@return integer triggerEntIdx
---@return integer[] entsIndicesSent
function ENT.ReadSync()
    local syncType

    ---@diagnostic disable-next-line: undefined-global
    local triggerEntIdx = net.ReadUInt(MAX_EDICT_BITS) --[[@as integer]]
    local fullSync = net.ReadBool()

    if fullSync then
        syncType = "full"
    else
        syncType = net.ReadBool() and "add" or "remove"
    end

    ---@diagnostic disable-next-line: undefined-global
    local entsSentCnt = net.ReadUInt(MAX_EDICT_BITS)

    local entsIndicesSent = {}

    for i = 1, entsSentCnt do
        ---@diagnostic disable-next-line: undefined-global
        entsIndicesSent[i] = net.ReadUInt(MAX_EDICT_BITS)
    end

    return syncType, triggerEntIdx, entsIndicesSent
end

net.Receive("ent_clib_trigger_sync", function()
    local syncType, triggerEntIdx, entsIndicesSent = ENT.ReadSync()

    if cvars.Bool("developer") then
        print("ent_clib_trigger_sync", syncType, triggerEntIdx, "| count:", #entsIndicesSent)
    end

    local triggerCache = CLib._ClientTriggerCache[triggerEntIdx]

    if not triggerCache and syncType ~= "full" then
        if cvars.Bool("developer") then
            print("ignore all updates unless there's full one")
        end

        return
    end

    if not triggerCache or syncType == "full" then
        triggerCache = {}

        CLib._ClientTriggerCache[triggerEntIdx] = triggerCache
    end

    local preTriggerCacheLen = #triggerCache

    if syncType == "remove" then
        for _, entIdxToRemove in ipairs(entsIndicesSent) do
            table.RemoveByValueInSequence(triggerCache, entIdxToRemove)
        end
    else --if syncType == "full" or syncType == "add" then
        table.Add(triggerCache, entsIndicesSent)
    end

    local trigger = Entity(triggerEntIdx) --[[@as ent_clib_trigger_shared]]

    ---@diagnostic disable: access-invisible
    if IsValid(trigger) and #entsIndicesSent ~= 0 then
        if preTriggerCacheLen == 0 and syncType == "add" then
            trigger:OnStartTouchAllInternal(Entity(entsIndicesSent[1] --[[@as integer]]))
            trigger:OnStartTouchAll(Entity(entsIndicesSent[1] --[[@as integer]]))
        end

        for _, entIdx in ipairs(entsIndicesSent) do
            if syncType == "add" then
                trigger:OnStartTouchInternal(Entity(entIdx))
                trigger:OnStartTouch(Entity(entIdx))
            elseif syncType == "remove" then
                trigger:OnEndTouchInternal(Entity(entIdx))
                trigger:OnEndTouch(Entity(entIdx))
            end
        end

        if #triggerCache == 0 and syncType == "remove" then
            trigger:OnEndTouchAllInternal(Entity(entsIndicesSent[1] --[[@as integer]]))
            trigger:OnEndTouchAll(Entity(entsIndicesSent[1] --[[@as integer]]))
        end
    end

    trigger:OnFullSync()
    ---@diagnostic enable: access-invisible
end)

hook.Add("InitPostEntity", "CLib_TriggerShared_RequestFullSync", function()
    net.Start("ent_clib_trigger_sync")
    net.SendToServer()
end)

