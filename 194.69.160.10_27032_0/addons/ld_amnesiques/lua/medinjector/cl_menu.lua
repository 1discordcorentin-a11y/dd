-- oink.industries
-- lua source: addons/ld_amnesiques/lua/medinjector/cl_menu.lua
--[[---------------------------------------------------------------------------
    medinjector — Selection menu (CLIENT)

    Opened by the Reload key. Pure VGUI, no dependency.

    Duration setting: SCROLL WHEEL over the hovered card, in steps of 5 s. No
    tiny buttons to aim at — hover, scroll, click to load. Scrolling past the
    maximum: the substance switches to PERMANENT.
-----------------------------------------------------------------------------]]

MedInjector = MedInjector or {}

local C  = MedInjector.Config
local UI = C.UI

local COLS     = 4
local CELL_W   = 232
local CELL_H   = 96
local PAD      = 12
local HEADER_H = 66
local FOOTER_H = 52

surface.CreateFont("MedInjector.Title", { font = "Roboto", size = 22, weight = 600 })
surface.CreateFont("MedInjector.Sub",   { font = "Roboto", size = 14, weight = 400 })
surface.CreateFont("MedInjector.Item",  { font = "Roboto", size = 18, weight = 500 })
surface.CreateFont("MedInjector.Small", { font = "Roboto", size = 13, weight = 400 })
surface.CreateFont("MedInjector.Time",  { font = "Roboto", size = 20, weight = 600 })
surface.CreateFont("MedInjector.Icon",  { font = "Roboto", size = 27, weight = 700 })

MedInjector.ChosenDuration = MedInjector.ChosenDuration or {}

--- Duration currently chosen for a substance.
function MedInjector.GetChosen(sub)
    local v = MedInjector.ChosenDuration[sub.id]
    if v == nil then
        v = sub.duration or 0
        MedInjector.ChosenDuration[sub.id] = v
    end
    return v
end

local frame

function MedInjector.CloseMenu()
    if IsValid(frame) then
        frame:Remove()
        frame = nil
    end
end

--- Smooth interpolation toward a target value (hover animation).
local function approach(cur, target, speed)
    return cur + (target - cur) * math.Clamp(FrameTime() * speed, 0, 1)
end

function MedInjector.OpenMenu()
    if IsValid(frame) then
        MedInjector.CloseMenu()
        return
    end

    local count = #MedInjector.Order
    local rows  = math.ceil(count / COLS)
    local w = COLS * CELL_W + (COLS + 1) * PAD
    local h = HEADER_H + rows * CELL_H + (rows + 1) * PAD + FOOTER_H

    frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(false)

    local hovered = nil

    frame.Paint = function(pnl, pw, ph)
        -- Background and frame.
        surface.SetDrawColor(UI.bg)
        surface.DrawRect(0, 0, pw, ph)
        surface.SetDrawColor(UI.border)
        surface.DrawOutlinedRect(0, 0, pw, ph, 1)

        -- Title bar, slightly lighter.
        surface.SetDrawColor(UI.panel.r, UI.panel.g, UI.panel.b, 140)
        surface.DrawRect(1, 1, pw - 2, HEADER_H - 12)

        surface.SetFont("MedInjector.Title")
        surface.SetTextColor(UI.text)
        surface.SetTextPos(PAD + 6, 14)
        surface.DrawText("Syringe")

        local tw = surface.GetTextSize("Syringe")
        surface.SetFont("MedInjector.Sub")
        surface.SetTextColor(UI.textMuted)
        surface.SetTextPos(PAD + 12 + tw, 19)
        surface.DrawText("substance selection")

        -- Controls reminder, right-aligned.
        local hint = "scroll: duration (5 s)   ·   click: load   ·   right click: close"
        surface.SetFont("MedInjector.Small")
        local hw = surface.GetTextSize(hint)
        surface.SetTextColor(UI.textMuted)
        surface.SetTextPos(pw - PAD - 6 - hw, 22)
        surface.DrawText(hint)

        surface.SetDrawColor(UI.border)
        surface.DrawRect(PAD, HEADER_H - 12, pw - PAD * 2, 1)

        -- Footer: description of the hovered substance, preceded by its dot.
        if hovered then
            surface.SetDrawColor(hovered.color)
            surface.DrawRect(PAD + 6, ph - FOOTER_H + 17, 3, 14)
        end
        local desc = hovered and hovered.desc
                     or "Hover a substance to see its description."
        surface.SetFont("MedInjector.Small")
        surface.SetTextColor(hovered and UI.text or UI.textMuted)
        surface.SetTextPos(PAD + (hovered and 18 or 6), ph - FOOTER_H + 16)
        surface.DrawText(desc)
    end

    for i, id in ipairs(MedInjector.Order) do
        local sub = MedInjector.Substances[id]
        if not sub then continue end

        local col = (i - 1) % COLS
        local row = math.floor((i - 1) / COLS)

        local allowed = MedInjector.CanUse(LocalPlayer(), sub)
        local tunable = (sub.duration or 0) ~= 0

        local card = vgui.Create("DButton", frame)
        card:SetText("")
        card:SetSize(CELL_W, CELL_H)
        card:SetPos(PAD + col * (CELL_W + PAD),
                    HEADER_H + PAD + row * (CELL_H + PAD))

        card.glow = 0   -- hover animation

        card.Paint = function(pnl, pw, ph)
            local hov = pnl:IsHovered()
            if hov then hovered = sub end

            pnl.glow = approach(pnl.glow, hov and 1 or 0, 12)
            local g = pnl.glow

            -- Background: brightens on hover.
            local bg = UI.panel
            surface.SetDrawColor(bg.r + 15 * g, bg.g + 15 * g, bg.b + 18 * g, 255)
            surface.DrawRect(0, 0, pw, ph)

            -- Colour edge on the left, thickening on hover.
            surface.SetDrawColor(sub.color.r, sub.color.g, sub.color.b,
                                 allowed and (150 + 105 * g) or 60)
            surface.DrawRect(0, 0, 3 + 2 * g, ph)

            -- Outline.
            surface.SetDrawColor(
                Lerp(g, UI.border.r, sub.color.r),
                Lerp(g, UI.border.g, sub.color.g),
                Lerp(g, UI.border.b, sub.color.b), 255)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)

            -- Icon in a dark dot.
            surface.SetDrawColor(0, 0, 0, 60)
            surface.DrawRect(14, 14, 34, 34)
            surface.SetFont("MedInjector.Icon")
            local iw, ih = surface.GetTextSize(sub.icon or "?")
            surface.SetTextColor(sub.color.r, sub.color.g, sub.color.b, allowed and 255 or 70)
            surface.SetTextPos(14 + (34 - iw) * 0.5, 14 + (34 - ih) * 0.5)
            surface.DrawText(sub.icon or "?")

            -- Name.
            surface.SetFont("MedInjector.Item")
            surface.SetTextColor(allowed and UI.text or UI.textMuted)
            surface.SetTextPos(58, 17)
            surface.DrawText(sub.name)

            if not allowed then
                surface.SetFont("MedInjector.Small")
                surface.SetTextColor(UI.textMuted)
                surface.SetTextPos(58, 42)
                surface.DrawText("Restricted")
                return
            end

            if not tunable then
                surface.SetFont("MedInjector.Small")
                surface.SetTextColor(UI.textMuted)
                surface.SetTextPos(58, 42)
                surface.DrawText("instant")
                return
            end

            -- Duration: readable value + fill gauge.
            local d    = MedInjector.GetChosen(sub)
            local perm = d < 0
            local label = perm and "permanent" or (math.Round(d) .. " s")

            surface.SetFont("MedInjector.Time")
            surface.SetTextColor(perm and sub.color or UI.text)
            surface.SetTextPos(58, 40)
            surface.DrawText(label)

            -- Gauge at the bottom of the card: fraction of the maximum duration.
            local gx, gy, gw2, gh = 58, ph - 20, pw - 58 - 16, 4
            surface.SetDrawColor(0, 0, 0, 90)
            surface.DrawRect(gx, gy, gw2, gh)

            local frac = perm and 1
                or math.Clamp((d - C.DurationMin) / (C.DurationMax - C.DurationMin), 0, 1)
            surface.SetDrawColor(sub.color.r, sub.color.g, sub.color.b, perm and 255 or 190)
            surface.DrawRect(gx, gy, gw2 * frac, gh)
        end

        -- Scroll wheel: duration setting, 5 s steps.
        card.OnMouseWheeled = function(pnl, delta)
            if not allowed or not tunable then return end

            local step = 5
            local d = MedInjector.GetChosen(sub)

            if d < 0 then
                -- We leave permanent from the top of the scale.
                if delta < 0 then
                    MedInjector.ChosenDuration[sub.id] = C.DurationMax
                end
            else
                local nd = d + delta * step
                if nd > C.DurationMax then
                    -- Past the maximum: permanent, except for substances that
                    -- forbid it (the lethal injection ends in death, it cannot
                    -- last indefinitely).
                    MedInjector.ChosenDuration[sub.id] =
                        sub.noPermanent and C.DurationMax or -1
                else
                    MedInjector.ChosenDuration[sub.id] =
                        math.Clamp(nd, C.DurationMin, C.DurationMax)
                end
            end
            surface.PlaySound("ui/buttonrollover.wav")
        end

        card.DoClick = function()
            if not allowed then
                surface.PlaySound(C.SoundDeny)
                return
            end
            surface.PlaySound(C.SoundSelect)

            net.Start("MedInjector.Select")
                net.WriteUInt(i, 8)
                net.WriteFloat(tunable and MedInjector.GetChosen(sub) or (sub.duration or 0))
            net.SendToServer()

            MedInjector.CloseMenu()
        end
    end

    frame.OnMouseReleased = function(_, code)
        if code == MOUSE_RIGHT then MedInjector.CloseMenu() end
    end
end

-- Safety: if the player dies or drops the weapon, the menu must not stay.
hook.Add("Think", "MedInjector.MenuGuard", function()
    if not IsValid(frame) then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        MedInjector.CloseMenu()
        return
    end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "medinjector" then
        MedInjector.CloseMenu()
    end
end)

