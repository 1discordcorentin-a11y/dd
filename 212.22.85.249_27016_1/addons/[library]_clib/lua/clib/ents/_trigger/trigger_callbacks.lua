-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/ents/_trigger/trigger_callbacks.lua
---@class (partial) ent_clib_trigger
local ENT = ENT

--- Called when entity is start touching.
---@param ent Entity
---@diagnostic disable-next-line: unused
function ENT:OnStartTouch(ent)
    -- for override
end

--- Called when entity is stop touching.
---@param ent Entity
---@diagnostic disable-next-line: unused
function ENT:OnEndTouch(ent)
    -- for override
end

--- Called when some entity start touching.
---@param ent Entity # First touched
---@diagnostic disable-next-line: unused
function ENT:OnStartTouchAll(ent)
    -- for override
end

--- Called when ALL entities is stop touching.
---@param ent Entity # Last touched
---@diagnostic disable-next-line: unused
function ENT:OnEndTouchAll(ent)
    -- for override
end

--- Called when entity is start touching.
---@protected
---@param ent Entity
---@diagnostic disable-next-line: unused
function ENT:OnStartTouchInternal(ent)
    -- for override
end

--- Called when entity is stop touching.
---@protected
---@param ent Entity
---@diagnostic disable-next-line: unused
function ENT:OnEndTouchInternal(ent)
    -- for override
end

--- Called when some entity start touching.
---@protected
---@param ent Entity # First touched
---@diagnostic disable-next-line: unused
function ENT:OnStartTouchAllInternal(ent)
    -- for override
end

--- Called when ALL entities is stop touching.
---@protected
---@param ent Entity # Last touched
---@diagnostic disable-next-line: unused
function ENT:OnEndTouchAllInternal(ent)
    -- for override
end

