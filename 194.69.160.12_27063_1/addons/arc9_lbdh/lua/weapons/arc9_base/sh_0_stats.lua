-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_base/sh_0_stats.lua
local ENTITY = FindMetaTable("Entity")
SWEP.StatCache = {}
SWEP.HookCache = {}
SWEP.AffectorsCache = nil
SWEP.HasNoAffectors = {}

SWEP.ExcludeFromRawStats = {
    ["PrintName"] = true,
}

SWEP.DynamicConditions = { -- Never cache these conditions because they will always change
    ["Recoil"] = true,
}

local quickmodifiers = {
    ["DamageMin"] = GetConVar("arc9_mod_damage"),
    ["DamageMax"] = GetConVar("arc9_mod_damage"),
    -- ["SweetSpotDamage"] = GetConVar("arc9_mod_damage"),
    ["Spread"] = GetConVar("arc9_mod_spread"),
    ["DispersionSpread"] = GetConVar("arc9_mod_dispersionspread"),
    ["Recoil"] = GetConVar("arc9_mod_recoil"),
    ["VisualRecoil"] = GetConVar("arc9_mod_visualrecoil"),
    ["AimDownSightsTime"] = GetConVar("arc9_mod_adstime"),
    ["SprintToFireTime"] = GetConVar("arc9_mod_sprinttime"),
    ["DamageRand"] = GetConVar("arc9_mod_damagerand"),
    ["PhysBulletMuzzleVelocity"] = GetConVar("arc9_mod_muzzlevelocity"),
    ["RPM"] = GetConVar("arc9_mod_rpm"),
    ["HeadshotDamage"] = GetConVar("arc9_mod_headshotdamage"),
    ["MalfunctionMeanShotsToFail"] = GetConVar("arc9_mod_malfunction")
}

local singleplayer = game.SinglePlayer()
local ARC9HeatCapacityGPVOverflow = false

function SWEP:ClearLongCache()
    local times = self.PV_CacheLongTime

    for k in pairs(times) do times[k] = 0 end
end

SWEP.WantToInvalidateCache = false

function SWEP:InvalidateCache()
    if singleplayer and self:GetOwner():IsPlayer() then
        self:CallOnClient("InvalidateCache")
    end

    self.WantToInvalidateCache = true
end

function SWEP:DoInvalidateCache()
    self.WantToInvalidateCache = false

    self:ClearLongCache()

    -- The short cache used to survive an invalidation until the tick changed.
    self.PV_Cache = {}
    self.PV_CacheTick = {}

    self.StatCache = {}
    self.HookCache = {}
    self.AttPosCache = {}
    self.AdvancedCamoCache = nil
    self.AffectorsCache = nil
    self.ElementsCache = nil
    self.ElementTablesCache = nil
    self.RecoilPatternCache = {}
    self.CachedToggleAttsStatus = nil
    -- self.ScrollLevels = {} -- moved to PostModify
    self.HasNoAffectors = {}
    self.ListOfToggleableAttSlots = nil
    self:SetBaseSettings()
end

function SWEP:GetFinalAttTableFromAddress(address)
    return self:GetFinalAttTable(self:LocateSlotFromAddress(address))
end

local tableCopy = table.Copy
local tableMerge = table.Merge
local ARC9GetAttTable = ARC9.GetAttTable

function SWEP:GetFinalAttTable(slot)
    if !slot then return {} end
    if !slot.Installed then return {} end
    local atttbl = tableCopy(ARC9GetAttTable(slot.Installed) or {})

    if self.AttachmentTableOverrides and self.AttachmentTableOverrides[slot.Installed] then
        atttbl = tableMerge(atttbl, self.AttachmentTableOverrides[slot.Installed])
    end

    if atttbl.ToggleStats then
        local toggletbl = atttbl.ToggleStats[slot.ToggleNum or 1] or {}
        tableMerge(atttbl, toggletbl)
    end

    return atttbl
end

do
    local entityGetTable = ENTITY.GetTable
    -- local swepGetCurrentFiremodeTable = SWEP.GetCurrentFiremodeTable
    local swepGetElements = SWEP.GetElements
    local swepGetFinalAttTable = SWEP.GetFinalAttTable
    local cvarArcModifiers = GetConVar("arc9_modifiers")
    local cvarGetString = FindMetaTable("ConVar").GetString

    function SWEP:GetAllAffectors()
        if self.AffectorsCache then return self.AffectorsCache end

        local aff = {tableCopy(entityGetTable(self))}

        local affLength = 1

        if not ARC9.OverrunSights then
            ARC9.OverrunSights = true
            local originalSightTable = self:GetSight().OriginalSightTable

            if originalSightTable then
                affLength = affLength + 1
                aff[affLength] = originalSightTable
            end

            ARC9.OverrunSights = false
        end

        local subSlotList = self:GetSubSlotList()
        local subSlotListLength = #subSlotList

        for i = 1, subSlotListLength do
            local atttbl = swepGetFinalAttTable(self, subSlotList[i])

            if atttbl then
                affLength = affLength + 1
                aff[affLength] = atttbl
            end
        end

        local config = string.Split(cvarGetString(cvarArcModifiers), "\\n")
        local configLength = #config
        local c4 = {}

        for i = 1, configLength do
            local swig = string.Split(config[i], "\\t")
            local swig1, swig2 = swig[1], swig[2]
            -- local c2 = c4[swig[1]]
            local swig2Num = tonumber(swig2)

            if swig2Num then
                c4[swig1] = swig2Num
            elseif swig2 == "true" or swig2 == "false" then
                c4[swig1] = swig2 == "true"
            else
                c4[swig1] = swig2
            end
        end

        affLength = affLength + 1
        aff[affLength] = c4

        if not ARC9.OverrunFiremodes then
            ARC9.OverrunFiremodes = true
            affLength = affLength + 1
            aff[affLength] = self:GetCurrentFiremodeTable()
            ARC9.OverrunFiremodes = false
        end

        if not ARC9.OverrunAttElements then
            ARC9.OverrunAttElements = true

            local eles = self:GetAttachmentElements()

            for _, eletable in ipairs(eles) do
                if eletable then
                    affLength = affLength + 1
                    aff[affLength] = eletable
                end
            end

            ARC9.OverrunAttElements = false
        end

        self.AffectorsCache = aff

        return aff
    end
end

do
    -- local CURRENT_AFFECTOR
    -- local CURRENT_DATA
    -- local CURRENT_SWEP
    local swepGetAllAffectors = SWEP.GetAllAffectors

    -- local function affectorCall()
    --     return CURRENT_AFFECTOR(CURRENT_SWEP, CURRENT_DATA)
    -- end

    -- "ARC9_" .. val, built once per hook name and shared by every weapon. RunHook is called at
    -- least once per GetValue, so this concat was one of the most repeated in the whole base.
    local arc9HookNames = setmetatable({}, {
        __index = function(t, val)
            local name = "ARC9_" .. val
            t[val] = name
            return name
        end
    })

    function SWEP:RunHook(val, data)
        local any = false
        local hookCache = self.HookCache[val]

        if hookCache then
            for i = 1, #hookCache do
                local d = hookCache[i](self, data)

                if d ~= nil then
                    data = d
                end

                any = true
            end

            local data2 = hook.Run(arc9HookNames[val], self, data)
            if data2 ~= nil then
                data = data2
            end

            return data, any
        end

        -- CURRENT_SWEP = self

        local cacheLen = 0
        local newCache = {}
        local affectors = swepGetAllAffectors(self)
        local affectorsCount = #affectors

        for i = 1, affectorsCount do
            local tbl = affectors[i]
            local tblVal = tbl[val]
            if tblVal and isfunction(tblVal) then
                cacheLen = cacheLen + 1
                newCache[cacheLen] = tblVal

                -- CURRENT_AFFECTOR = tblVal
                -- CURRENT_DATA = data
                -- local succ, returnedData = CURRENT_AFFECTOR(CURRENT_SWEP, CURRENT_DATA) pcall(affectorCall)
                local d = tblVal(self, data)
                if d ~= nil then
                    data = d
                end
                -- if succ then
                --     data = returnedData ~= nil and returnedData or data
                --     any = true
                -- else
                --     print("!!! ARC9 ERROR - \"" .. (tbl["PrintName"] or "Unknown") .. "\" TRIED TO RUN INVALID HOOK ON " .. val .. "!")
                --     print(returnedData, '\n')
                -- end
            end
        end

        self.HookCache[val] = newCache

        local data2 = hook.Run(arc9HookNames[val], self, data)
        if data2 ~= nil then
            data = data2
        end

        return data, any
    end
end

local Lerp = function(a, v1, v2)
    local d = v2 - v1

    return v1 + (a * d)
end

-- local pvtick = 0
-- local pv_move = 0
-- local pv_shooting = 0
-- local pv_melee = 0
SWEP.PV_Move = 0
SWEP.PV_Shooting = 0
SWEP.PV_Melee = 0

-- Caches for GetProcessedValue, all keyed directly by the stat name.
-- PV_Cache holds this tick's value, PV_CacheTick the tick it stops being valid on.
-- PV_CacheLongValue holds a mostly-static value, PV_CacheLongTime when it needs recomputing.
SWEP.PV_Cache = {}
SWEP.PV_CacheTick = {}
SWEP.PV_CacheLongValue = {}
SWEP.PV_CacheLongTime = {}

do
    local swepRunHook = SWEP.RunHook
    local swepGetAllAffectors = SWEP.GetAllAffectors

    -- Maybe we need to make a thug version of this function? with getmetatable fuckery
    local type = type

    -- `val .. "Hook" .. condition`, built once per pair and shared by every weapon.
    local hookNames = setmetatable({}, {
        __index = function(t, val)
            local sub = setmetatable({}, {
                __index = function(t2, condition)
                    local name = val .. "Hook" .. condition
                    t2[condition] = name
                    return name
                end
            })

            t[val] = sub
            return sub
        end
    })

    -- Unique keys, so they can never collide with a stat value used as a cache key.
    local nilBaseKey = {}
    local nanBaseKey = {}
    local entryCountKey = {}

    function SWEP:GetValue(val, base, condition, amount)
        condition = condition or ""
        amount = amount or 1
        local stat = base

        if stat == nil then
            stat = self:GetTable()[val]
        end

        -- HasNoAffectors is nested (stat name -> condition). The "nothing on this weapon touches
        -- this stat" early out is by far the most common outcome, and it now costs two plain
        -- table lookups instead of building a `val .. condition` string first. This function runs
        -- ~24 times per GetProcessedValue miss, so that string was being built for nothing.
        local hasNoAffectors = self.HasNoAffectors[val]

        if hasNoAffectors then
            if hasNoAffectors[condition] == true then
                return stat
            end
        else
            hasNoAffectors = {}
            self.HasNoAffectors[val] = hasNoAffectors
        end

        local valContCondition = val .. condition
        local unaffected = true

        if type(stat) == "table" then
            stat.BaseClass = nil
        end

        -- StatCache is nested (val .. condition -> base value) instead of being keyed by
        -- `tostring(base) .. val .. condition`. That tostring ran on the chained stat value, so for
        -- a number it meant formatting a double to decimal and then hashing a ~40 char string, for
        -- every affected stat, on every call.
        local statCacheAll = self.StatCache
        local statCache = statCacheAll[valContCondition]

        if not statCache then
            statCache = {}
            statCacheAll[valContCondition] = statCache
        end

        local basekey = base

        if base == nil then
            basekey = nilBaseKey
        else
            -- Careful: GMod overrides type() in lua/includes/util.lua, so a Vector reports
            -- "Vector" and an Angle "Angle" - never "userdata". Hence the whitelist: only what is
            -- safe as a raw table key stays raw, everything else goes through tostring exactly
            -- like the original code did (Vectors and Angles keyed by value, tables by identity).
            local btype = type(base)

            if btype ~= "number" and btype ~= "string" and btype ~= "boolean" then
                basekey = tostring(base)
            elseif btype == "number" and base ~= base then
                basekey = nanBaseKey -- NaN is not usable as a table key
            end
        end

        local cacheAvailable = statCache[basekey]

        if cacheAvailable ~= nil then
            stat = cacheAvailable
            local oldstat = stat
            stat = swepRunHook(self, hookNames[val][condition], stat)

            if stat == nil then
                stat = oldstat
            end
            -- if istable(stat) then
            --     stat.BaseClass = nil
            -- end

            if quickmodifiers[val] and isnumber(stat) then
                local convarvalue = quickmodifiers[val]:GetFloat()

                if val == "MalfunctionMeanShotsToFail" then -- dont kill me for this pls
                    stat = stat / math.max(0.00000001, convarvalue)
                else
                    stat = stat * convarvalue
                end
            end

            return stat
        end

        local priority = 0
        local allAffectors = swepGetAllAffectors(self)
        local affectorsCount = #allAffectors

        -- These key names don't depend on the affector, so they are built once instead of once per
        -- attachment per loop (the Override one was even being built twice per iteration).
        if not self.ExcludeFromRawStats[val] then
            local priorityKey = valContCondition .. "_Priority"

            for i = 1, affectorsCount do
                local tbl = allAffectors[i]
                if !tbl then continue end

                local att_priority = tbl[priorityKey] or 1

                if att_priority >= priority and tbl[valContCondition] ~= nil then
                    stat = tbl[valContCondition]
                    priority = att_priority
                    unaffected = false
                end
            end
        end

        local overrideKey = val .. "Override" .. condition
        local overridePriorityKey = overrideKey .. "_Priority"

        for i = 1, affectorsCount do
            local tbl = allAffectors[i]
            local att_priority = tbl[overridePriorityKey] or 1

            if att_priority >= priority and tbl[overrideKey] ~= nil then
                stat = tbl[overrideKey]
                priority = att_priority
                unaffected = false
            end
        end

        if type(stat) == "number" then
            local keyName = val .. "Add" .. condition

            for i = 1, affectorsCount do
                local tbl = allAffectors[i]

                if tbl[keyName] ~= nil then
                    -- if !pcall(function() stat = stat + (tbl[val .. "Add" .. condition] * amount) end) then
                    --     print("!!! ARC9 ERROR - \"" .. (tbl["PrintName"] or "Unknown") .. "\" TRIED TO ADD INVALID VALUE: (" .. tbl[val .. "Add" .. condition] .. ") TO " .. val .. "!")
                    -- end
                    if type(tbl[keyName]) == type(stat) then
                        stat = stat + (tbl[keyName] * amount)
                    end

                    unaffected = false
                end
            end

            keyName = val .. "Mult" .. condition

            for i = 1, affectorsCount do
                local tbl = allAffectors[i]

                if tbl[keyName] ~= nil then
                    -- if !pcall(function() stat = stat * math.pow(tbl[val .. "Mult" .. condition], amount) end) then
                    --     print("!!! ARC9 ERROR - \"" .. (tbl["PrintName"] or "Unknown") .. "\" TRIED TO MULTIPLY INVALID VALUE: (" .. tbl[val .. "Add" .. condition] .. ") TO " .. val .. "!")
                    -- end
                    if type(tbl[keyName]) == type(stat) then
                        if amount > 1 then
                            stat = stat * math.pow(tbl[keyName], amount)
                        else
                            stat = stat * tbl[keyName]
                        end
                    end

                    unaffected = false
                end
            end
        end

        if not self.DynamicConditions[condition] then
            -- A base that changes continuously (an ADS lerp feeding the next affector, for
            -- instance) used to grow the cache forever while never hitting once. Cap it.
            local count = (statCache[entryCountKey] or 0) + 1

            if count > 64 then
                statCache = {}
                statCacheAll[valContCondition] = statCache
                count = 1
            end

            statCache[entryCountKey] = count
            statCache[basekey] = stat
        end

        local newstat, any = swepRunHook(self, hookNames[val][condition], stat)
        stat = newstat or stat

        if quickmodifiers[val] and isnumber(val) then
            local convarvalue = quickmodifiers[val]:GetFloat()

            if val == "MalfunctionMeanShotsToFail" then  -- dont kill me for this pls
                stat = stat / math.max(0.00000001, convarvalue)
            else
                stat = stat * convarvalue
            end

            unaffected = false
        end

        if any then
            unaffected = false
        end

        if not self.DynamicConditions[condition] then
            hasNoAffectors[condition] = unaffected
        end

        -- if statType == 'table' then
        if type(stat) == 'table' then
            stat.BaseClass = nil
        end

        return stat
    end
end

do
    local PLAYER = FindMetaTable("Player")
    local playerCrouching = PLAYER.Crouching
    local playerGetWalkSpeed = PLAYER.GetWalkSpeed
    local playerSprinting = PLAYER.IsSprinting
    local entityOwner = ENTITY.GetOwner
    local entityOnGround = ENTITY.OnGround
    local entityIsValid = ENTITY.IsValid
    local entityGetMoveType = ENTITY.GetMoveType
    local entityIsPlayer = ENTITY.IsPlayer
    -- local entityIsNPC = ENTITY.IsNPC
    local entityGetAbsVelocity = ENTITY.GetAbsVelocity
    local WEAPON = FindMetaTable("Weapon")
    local weaponClip1 = WEAPON.Clip1
    local weaponClip2 = WEAPON.Clip2
    local weaponGetNextPrimaryFire = WEAPON.GetNextPrimaryFire
    local arcGetValue = SWEP.GetValue
    local cvarArc9Truenames = GetConVar("arc9_truenames")
    local cvarGetBool = FindMetaTable("ConVar").GetBool
    local vectorLength2D = FindMetaTable("Vector").Length2D
    local engineTickInterval = engine.TickInterval
    local engineTickCount = engine.TickCount
    local CurTime = CurTime
    local UnPredictedCurTime = UnPredictedCurTime

    -- Read-only stand-in, in case a stat somehow reaches the checks below without GetValue having
    -- created its subtable first. Never written to.
    local noAffectorsFallback = {}

    local getmetatable = getmetatable
    local numberMeta = getmetatable(1)

    -- This should NOT break anything
    -- There are a few addons (such as SAM) that do the same
    if not numberMeta then
        numberMeta = {MetaName = "number"}
        debug.setmetatable(1, numberMeta)
    end

    local function isnumber(val)
        return getmetatable(val) == numberMeta
    end

    function SWEP:GetProcessedValue(val, cachedelay, base, cmd)
        local swepDt = self.dt
        -- From now on, we will not call `self:GetJammed()`, `self:GetHeatLockout()`
        -- and similar functions, because all they do is just return `self.dt[thing]`
        -- We can (and should, if we want "PERFORMANCE :tm:") do this manually
        if swepDt.Jammed and val == "Malfunction" then return true end
        if swepDt.HeatLockout and val == "Overheat" then return true end

        -- Both caches are keyed by `val` alone. They used to be keyed by
        -- `tostring(val) .. tostring(base)`, which meant formatting and hashing a string on EVERY
        -- call just to look the cache up - and this function runs hundreds of times per frame.
        -- `base` is only ever passed by a handful of call sites, and one of them ("Damage")
        -- passes a freshly computed float for every bullet, which would make the cache grow
        -- forever. So those calls skip the cache entirely and are computed on the spot.
        local usecache = base == nil
        local ticks = engineTickCount()

        if usecache then
            -- One entry per stat, each stamped with the tick it stops being valid on. Nothing to
            -- wipe when the tick changes, so no table is reallocated every tick anymore.
            local cached = self.PV_Cache[val]

            if cached ~= nil and self.PV_CacheTick[val] >= ticks then
                return cached
            end

            -- mega cool thing to not calculate mostly static values

            if cachedelay then
                local upct = UnPredictedCurTime()
                local cachetime = self.PV_CacheLongTime[val]

                if cachetime then
                    if upct > cachetime then
                        -- print("Renewing cache for - ", val)

                        -- idk whats number here should be
                        self.PV_CacheLongTime[val] = self.DynamicConditions[val] and upct or (upct + 600)
                        self.PV_CacheLongValue[val] = self:GetProcessedValue(val, false, nil, cmd)
                    end
                else
                    -- print("Didn't found cache for - ", val, ", generating!")
                    self.PV_CacheLongTime[val] = upct
                    self.PV_CacheLongValue[val] = self:GetProcessedValue(val, false, nil, cmd)
                end

                return self.PV_CacheLongValue[val]
            end
        end

        local ct = CurTime()
        local stat = arcGetValue(self, val, base)
        local ubgl = swepDt.UBGL
        local owner = entityOwner(self)
        -- if true then return stat end
        local ownerIsNPC = owner:IsNPC()
        -- local ownerIsNPC = entityIsNPC(owner)

        if ownerIsNPC then
            stat = arcGetValue(self, val, stat, "NPC")
        end

        if cvarGetBool(cvarArc9Truenames) then
            stat = arcGetValue(self, val, stat, "True")
        end

        if not ownerIsNPC and entityIsValid(owner) then
            local ownerOnGround = entityOnGround(owner)

            if not ownerOnGround or entityGetMoveType(owner) == MOVETYPE_NOCLIP then
                stat = arcGetValue(self, val, stat, "MidAir")
            end

            if ownerOnGround and playerCrouching(owner) then
                stat = arcGetValue(self, val, stat, "Crouch")
            end

            if ownerOnGround and playerSprinting(owner) and !self:StillWaiting() then
                stat = arcGetValue(self, val, stat, "Sprint")
            end
        end

        if swepDt.Reloading then
            stat = arcGetValue(self, val, stat, "Reload")
        end

        if swepDt.BurstCount == 0 then
            stat = arcGetValue(self, val, stat, "FirstShot")
        end

        if swepDt.GrenadeTossing then
            stat = arcGetValue(self, val, stat, "Toss")
        end

        if weaponClip1(self) == 0 then
            stat = arcGetValue(self, val, stat, "Empty")
        end

        if not ubgl and arcGetValue(self, "Silencer") then
            stat = arcGetValue(self, val, stat, "Silenced")
        end

        if ubgl then
            stat = arcGetValue(self, val, stat, "UBGL")

            if weaponClip2(self) == 0 then
                stat = arcGetValue(self, val, stat, "EmptyUBGL")
            end
        end

        if swepDt.NthShot % 2 == 0 then
            stat = arcGetValue(self, val, stat, "EvenShot")
        else
            stat = arcGetValue(self, val, stat, "OddShot")
        end

        if swepDt.NthReload % 2 == 0 then
            stat = arcGetValue(self, val, stat, "EvenReload")
        else
            stat = arcGetValue(self, val, stat, "OddReload")
        end

        -- if self:GetBlindFire() then
        --     stat = arcGetValue(self, val, stat, "BlindFire")
        -- end
        if swepDt.Bipod then
            stat = arcGetValue(self, val, stat, "Bipod")
        end

        -- Nested now, so every condition below is a constant-string lookup instead of a
        -- `val .. "Sights"` built on the spot. GetValue above guarantees the subtable exists.
        local hasNoAffectors = self.HasNoAffectors[val] or noAffectorsFallback

        if not hasNoAffectors.Sights or not hasNoAffectors.HipFire or not hasNoAffectors.Sighted then
            local sightAmount = swepDt.SightAmount

            if isnumber(stat) then
                local hipfire = arcGetValue(self, val, stat, "HipFire")
                local sights = arcGetValue(self, val, stat, "Sights")
                local sighted = arcGetValue(self, val, stat, "Sighted")

                if sightAmount >= 1 and not hasNoAffectors.Sighted then
                    stat = sighted
                elseif isnumber(hipfire) and isnumber(sights) then
                    stat = Lerp(sightAmount, hipfire, sights)
                end
            else
                if sightAmount >= 1 then
                    if hasNoAffectors.Sighted then
                        stat = arcGetValue(self, val, stat, "Sights")
                    else
                        stat = arcGetValue(self, val, stat, "Sighted")
                    end
                else
                    stat = arcGetValue(self, val, stat, "HipFire")
                end
            end
        end

        if not ARC9HeatCapacityGPVOverflow then
            local heatAmount = swepDt.HeatAmount
            local hasHeat = heatAmount > 0

            if hasHeat and base ~= "HeatCapacity" and (not hasNoAffectors.Hot or not hasNoAffectors.Heated) then

                ARC9HeatCapacityGPVOverflow = true
                local cap = self:GetProcessedValue("HeatCapacity")
                ARC9HeatCapacityGPVOverflow = false

                if isnumber(stat) then
                    local hot = arcGetValue(self, val, stat, "Hot")

                    if not hasNoAffectors.Heated and heatAmount >= cap then
                        stat = arcGetValue(self, val, stat, "Heated")
                    elseif isnumber(hot) then
                        ARC9HeatCapacityGPVOverflow = true
                        stat = Lerp(heatAmount / cap, stat, hot)
                        ARC9HeatCapacityGPVOverflow = false
                    end
                else
                    if not hasNoAffectors.Heated and heatAmount >= cap then
                        stat = arcGetValue(self, val, stat, "Heated")
                    elseif hasHeat then
                        stat = arcGetValue(self, val, stat, "Hot")
                    end
                end
            end
        end

        local getlastmeleetime = swepDt.LastMeleeTime

        if not hasNoAffectors.Melee and getlastmeleetime < ct then
            local pft = ct - getlastmeleetime
            local d = pft / (arcGetValue(self, "PreBashTime") + arcGetValue(self, "PostBashTime"))
            d = 1 - math.Clamp(d, 0, 1)

            if isnumber(stat) then
                stat = Lerp(d, stat, arcGetValue(self, val, stat, "Melee"))
            else
                if d > 0 then
                    stat = arcGetValue(self, val, stat, "Melee")
                end
            end
        end

        if not hasNoAffectors.Shooting then
            local nextPrimaryFire = weaponGetNextPrimaryFire(self)

            if nextPrimaryFire + 0.1 > ct then
                local pft = (nextPrimaryFire + 0.1) - ct
                local d = math.Clamp(pft / 0.1, 0, 1)

                if isnumber(stat) then
                    stat = Lerp(d, stat, arcGetValue(self, val, stat, "Shooting"))
                else
                    if d > 0 then
                        stat = arcGetValue(self, val, stat, "Shooting")
                    end
                end
            end
        end

        if val ~= "RecoilModifierCap" and not hasNoAffectors.Recoil then
            local recoilAmount = math.min(self:GetProcessedValue("RecoilModifierCap"), swepDt.RecoilAmount)

            if recoilAmount > 0 then
                stat = arcGetValue(self, val, stat, "Recoil", recoilAmount)
            end
        end

        if not hasNoAffectors.Move and IsValid(owner) then
            local spd = self.PV_Move
            local maxspd = entityIsPlayer(owner) and playerGetWalkSpeed(owner) or 250

            --if singleplayer or CLIENT or self.PV_Tick ~= upct then
                spd = math.min(vectorLength2D(entityGetAbsVelocity(owner)), maxspd) / maxspd
                self.PV_Move = spd
            --end

            if isnumber(stat) then
                stat = Lerp(spd, stat, arcGetValue(self, val, stat, "Move"))
            else
                if spd > 0 then
                    stat = arcGetValue(self, val, stat, "Move")
                end
            end
        end

        if usecache then
            -- NPCs keep their stats for 16 ticks instead of one.
            self.PV_Cache[val] = stat
            self.PV_CacheTick[val] = ticks + (ownerIsNPC and 16 or 0)
        end

        return stat
    end
end

