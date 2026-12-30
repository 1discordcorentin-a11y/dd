-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/ents/_trigger/cl_trigger.lua
---@class (partial) ent_clib_trigger
local ENT = ENT

-- make sure it's not rendering
---@diagnostic disable-next-line: unused
function ENT:Draw() end

function ENT:Think()
    --- HACK: very dirty fix for render bounds
    self:SetRenderBounds(self:GetCollisionBounds())

    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

