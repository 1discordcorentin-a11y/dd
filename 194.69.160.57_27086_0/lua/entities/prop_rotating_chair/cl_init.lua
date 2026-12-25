-- oink.industries
-- lua source: lua/entities/prop_rotating_chair/cl_init.lua
include("shared.lua")

ENT.RenderGroup = 8
ENT.DrawTranslucent = (FindMetaTable("Entity") or {}).DrawModel

function ENT:Initialize()
    ---@diagnostic disable-next-line: undefined-field
    util.PrecacheModel(self:GetBaseModel())
    ---@diagnostic disable-next-line: undefined-field
    util.PrecacheModel(self:GetSeatModel())
end

local addon_name = "Unknown Developer & DenDi85: prop_rotating_chair"

hook.Add("PostGamemodeLoaded", addon_name, function()
    if not GAMEMODE.IsSandboxDerived then return end

    local spawnmenu = _G.spawnmenu
    if spawnmenu == nil then return end

    local icon_creation_fn = spawnmenu.GetContentType("vehicle")
    if icon_creation_fn == nil then return end

    spawnmenu.AddContentType("vehicle", function(container, obj)
        ---@type Panel | nil
        local icon_pnl = icon_creation_fn(container, obj)

        if icon_pnl ~= nil and icon_pnl:IsValid() and obj ~= nil and obj.spawnname == addon_name then
            ---@diagnostic disable-next-line: undefined-field
            icon_pnl:SetMaterial("entities/prop_rotating_chair")
        end

        ---@diagnostic disable-next-line: return-type-mismatch
        return icon_pnl
    end)
end)

