-- oink.industries
-- lua source: addons/map_props_remover/lua/weapons/gmod_tool/stools/map_props_remover.lua
TOOL.Category   = "Construction"
TOOL.Name       = "Map Props Remover+"
TOOL.ConfigName = ""

hook.Add("CanTool", "MPR_AllowMapProps", function(ply, tr, toolname)
    if toolname ~= "map_props_remover" then return end
    return true
end)

if CLIENT then
    local C_ACCENT  = Color(155, 95, 220)
    local C_ACCENT_S = Color(155, 95, 220, 60)
    local C_BG      = Color(13, 11, 20, 220)
    local C_SUB     = Color(120, 112, 150)

    surface.CreateFont("MPR_HUD_ID",  { font = "Segoe UI Semibold", size = 16, weight = 600 })
    surface.CreateFont("MPR_HUD_Sub", { font = "Segoe UI",          size = 13, weight = 400 })
    surface.CreateFont("MPR_HUD_Tip", { font = "Segoe UI",          size = 13, weight = 400 })

    function TOOL:DrawHUD()
        if not MPR or not MPR.T then return end
        local trace = LocalPlayer():GetEyeTrace()
        local ent   = trace and trace.Entity
        if IsValid(ent) and not ent:IsWorld() and not ent:IsPlayer() then
            local mapID = ent:MapCreationID()
            if mapID >= 0 then
                local scr = ent:GetPos():ToScreen()
                if scr.visible then
                    local W, H = 220, 50
                    local ox, oy = scr.x - W / 2, scr.y - H / 2 - 14
                    draw.RoundedBox(8, ox, oy, W, H, C_BG)
                    surface.SetDrawColor(C_ACCENT_S)
                    surface.DrawOutlinedRect(ox, oy, W, H, 1)
                    for i = 0, 2 do
                        surface.SetDrawColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b, 50 - i * 15)
                        surface.DrawRect(ox, oy + H - 1 + i, W, 1)
                    end
                    draw.SimpleText("ID  " .. mapID, "MPR_HUD_ID",
                        ox + W / 2, oy + 15, C_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText(string.match(ent:GetModel() or "", "([^/]+)$") or "",
                        "MPR_HUD_Sub", ox + W / 2, oy + 34, C_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
        local tip = MPR.T("hud_tip") .. "  |  mpr_remove / mpr_menu"
        surface.SetFont("MPR_HUD_Tip")
        local tw = surface.GetTextSize(tip)
        local tipW, tipH = tw + 28, 26
        local tx, ty = ScrW() / 2 - tipW / 2, ScrH() - 88
        draw.RoundedBox(tipH / 2, tx, ty, tipW, tipH, C_BG)
        draw.SimpleText(tip, "MPR_HUD_Tip",
            ScrW() / 2, ty + tipH / 2, C_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local _clickCooldown  = 0
local _reloadCooldown = 0

function TOOL:LeftClick(trace)
    local now = CurTime()
    if now - _clickCooldown < 0.3 then return true end
    _clickCooldown = now

    local ent = trace.Entity
    if not IsValid(ent) or ent:IsWorld() then return true end
    local mapID = ent:MapCreationID()
    if mapID < 0 then return true end

    if SERVER then
        local pos = ent:GetPos()
        local ang = ent:GetAngles()
        MPR.DoRemove(self:GetOwner(), mapID, ent:GetModel(), ent:GetClass(),
            { x = pos.x, y = pos.y, z = pos.z },
            { p = ang.p, y = ang.y, r = ang.r })
    else
        local pos = ent:GetPos()
        local ang = ent:GetAngles()
        net.Start("MPR_Remove")
        net.WriteTable({
            mapID = mapID,
            model = ent:GetModel(),
            class = ent:GetClass(),
            pos   = { x = pos.x, y = pos.y, z = pos.z },
            ang   = { p = ang.p, y = ang.y, r = ang.r },
        })
        net.SendToServer()
    end
    return true
end

function TOOL:RightClick(trace) return false end

function TOOL:Reload(trace)
    local now = CurTime()
    if now - _reloadCooldown < 0.5 then return true end
    _reloadCooldown = now

    if SERVER then
        MPR.SendTo(self:GetOwner(), true)
    else
        net.Start("MPR_OpenMenu") net.SendToServer()
        if MPR and MPR.OpenMenu then MPR.OpenMenu() end
    end
    return true
end
