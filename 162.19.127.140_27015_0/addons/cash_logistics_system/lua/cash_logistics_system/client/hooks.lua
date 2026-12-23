-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/hooks.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang

local UBS = {}

--| Vector to HUD

function UBS:VectorToHUD(vector, name, icon, hookstring, delay)
    hook.Add("HUDPaint", hookstring, function()
        local h = (h || ScrH())
        local p = vector:ToScreen()
        local dist = math.Round(LocalPlayer():GetPos():Distance(vector))

        if icon then
            surface.SetDrawColor(CONFIG.Colors[1])
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(p.x, p.y - (h*.016), (h*.0335), (h*.0335))

            surface.DrawLine(p.x-(h*.016), p.y - (h*.016), p.x-(h*.016), p.y + (h*.016))
        end
        
        draw.SimpleText(math.ceil(dist/60).."m", "UBS.Big", p.x - (h*.03), p.y + (h*.018), CONFIG.Colors[1], 2, 4)

        if name then draw.SimpleText(name, "UBS.Small", p.x - (h*.03), p.y, CONFIG.Colors[1], 2, 4) end
        if (dist<200) then hook.Remove("HUDPaint", hookstring) end
    end)

    if (delay && isnumber(delay)) then
        timer.Simple(delay, function()
            hook.Remove("HUDPaint", hookstring)
        end)
    end
end

--| _G

function UBS_GLOBAL:VectorToHUD(vector, name, material, hookstring, delay)
    if (!vector || !isvector(vector)) then return end
    UBS:VectorToHUD(vector, name, material, hookstring, (delay || nil))
end
