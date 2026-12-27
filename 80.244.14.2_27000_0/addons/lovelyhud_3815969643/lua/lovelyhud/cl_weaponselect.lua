-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_weaponselect.lua
--[[
    lovelyHud – Weapon selection (replaces the default number keys / mouse wheel menu)

    1-6 open a slot (press again to go through it), the mouse wheel goes through all
    weapons, left click takes the selected weapon, right click closes the menu.
]]

local D = LovelyHud.Draw
local S = D.S

local TIMEOUT = 3 -- seconds without input until the menu closes by itself

local cvEnabled = GetConVar("lovelyhud_enabled")
local menu = { open = false, alpha = 0, lastInput = 0 }

local function Active()
    return LovelyHud.Config.WeaponSelector and cvEnabled:GetBool() and LovelyHud.IsSupported()
end

hook.Add("HUDShouldDraw", "LovelyHud_HideWeaponSelection", function(name)
    if name == "CHudWeaponSelection" and Active() then return false end
end)

------------------------------------------------------------------------
-- Weapons
------------------------------------------------------------------------

local function SlotOf(wep)
    return math.Clamp(wep:GetSlot() + 1, 1, 6)
end

-- The player's weapons in six slots, sorted like the default menu
local function GetSlots(ply)
    local slots = { {}, {}, {}, {}, {}, {} }
    for _, wep in ipairs(ply:GetWeapons()) do
        if IsValid(wep) then table.insert(slots[SlotOf(wep)], wep) end
    end

    for _, list in ipairs(slots) do
        table.sort(list, function(a, b)
            if a:GetSlotPos() ~= b:GetSlotPos() then return a:GetSlotPos() < b:GetSlotPos() end
            return a:GetClass() < b:GetClass()
        end)
    end
    return slots
end

-- Like the default menu: weapons that are completely out of ammo can't be picked
local function Selectable(wep)
    return IsValid(wep) and wep:HasAmmo()
end

local function WeaponName(wep)
    return language.GetPhrase((string.gsub(wep:GetPrintName(), "^#", "")))
end

-- "45 / 225", "3", or "" for weapons without ammo
local function AmmoText(ply, wep)
    local primary = wep:GetPrimaryAmmoType()
    local reserve = primary > 0 and ply:GetAmmoCount(primary) or nil
    local clip = wep:Clip1()

    if clip >= 0 and reserve then return clip .. " / " .. reserve end
    if clip >= 0 then return tostring(clip) end
    return reserve and tostring(reserve) or ""
end

------------------------------------------------------------------------
-- Opening, moving, picking
------------------------------------------------------------------------

local function Touch()
    menu.open = true
    menu.lastInput = RealTime()
end

local function Close(sound)
    if menu.open and sound then surface.PlaySound(sound) end
    menu.open = false
end

-- Mouse wheel: next/previous weapon over all slots, skipping empty ones
local function Cycle(ply, dir)
    local list = {}
    for _, slot in ipairs(GetSlots(ply)) do
        for _, wep in ipairs(slot) do list[#list + 1] = wep end
    end
    if #list == 0 then return end

    local current = menu.open and menu.selected or ply:GetActiveWeapon()
    local index = dir > 0 and 0 or #list + 1
    for i, wep in ipairs(list) do
        if wep == current then index = i break end
    end

    for _ = 1, #list do
        index = (index - 1 + dir) % #list + 1
        if Selectable(list[index]) then break end
    end

    menu.selected = list[index]
    Touch()
    surface.PlaySound("common/wpn_moveselect.wav")
end

-- Number keys: open the slot, or go to the next weapon in it when it's already open
local function SelectSlot(ply, slot)
    local list = GetSlots(ply)[slot]
    if #list == 0 then
        surface.PlaySound("common/wpn_denyselect.wav")
        return
    end

    local start = 0
    if menu.open and IsValid(menu.selected) and SlotOf(menu.selected) == slot then
        for i, wep in ipairs(list) do
            if wep == menu.selected then start = i break end
        end
    end

    for step = 1, #list do
        local wep = list[(start + step - 1) % #list + 1]
        if Selectable(wep) then
            menu.selected = wep
            break
        end
    end

    Touch()
    surface.PlaySound("common/wpn_moveselect.wav")
end

local function Confirm(ply)
    local wep = menu.selected
    if Selectable(wep) and wep ~= ply:GetActiveWeapon() then input.SelectWeapon(wep) end
    Close("common/wpn_select.wav")
end

hook.Add("PlayerBindPress", "LovelyHud_WeaponSelect", function(ply, bind, pressed)
    if not pressed or not Active() then return end
    if not ply:Alive() or (ply:InVehicle() and not ply:GetAllowWeaponsInVehicle()) then return end

    -- weapons can block switching, same rule as the default menu
    local active = ply:GetActiveWeapon()
    if IsValid(active) and active.HUDShouldDraw and active:HUDShouldDraw("CHudWeaponSelection") == false then return end

    bind = string.lower(bind)

    if bind == "invnext" or bind == "invprev" then
        if ply:KeyDown(IN_ATTACK) then return end -- e.g. pushing/pulling a prop with the physgun
        Cycle(ply, bind == "invnext" and 1 or -1)
        return true
    end

    local slot = tonumber(string.match(bind, "^slot(%d)$"))
    if slot and slot >= 1 and slot <= 6 then
        local fastswitch = GetConVar("hud_fastswitch")
        if fastswitch and fastswitch:GetBool() then return end -- the game switches right away by itself
        SelectSlot(ply, slot)
        return true
    end

    if menu.open and bind == "+attack" then
        Confirm(ply)
        return true
    end

    if menu.open and bind == "+attack2" then
        Close("common/wpn_hudoff.wav")
        return true
    end
end)

------------------------------------------------------------------------
-- Drawing: a row of slot boxes at the top, the current slot opens into a list
------------------------------------------------------------------------

local soft = Color(0, 0, 0, 45)

-- Weapon icons are twice as wide as tall
local function WideIcon(mat, x, cy, w, color)
    if mat:IsError() then return end
    surface.SetMaterial(mat)
    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.DrawTexturedRectRotated(x + w / 2, cy, w, w / 2, 0)
end

local function DrawRows(ply, list, x, y, w, rowH, pad, c, dt, minimal)
    -- highlight behind the selected weapon, sliding when you move
    for j, wep in ipairs(list) do
        if wep == menu.selected then
            local target = y + (j - 1) * rowH
            menu.highlightY = menu.highlightY and D.Approach(menu.highlightY, target, 25, dt) or target

            soft.r, soft.g, soft.b = c.Accent.r, c.Accent.g, c.Accent.b
            D.Badge(x + pad, menu.highlightY + S(1), w - pad * 2, rowH - S(2), soft, S(8))
            D.Badge(x + pad + S(5), menu.highlightY + S(9), S(3), rowH - S(18), c.Accent, S(2))
        end
    end

    local smallFont = D.Font("LovelyHud_Small", minimal)
    for j, wep in ipairs(list) do
        local cy = y + (j - 1) * rowH + rowH / 2
        local selected = wep == menu.selected
        local font = selected and D.Font("LovelyHud_Value", minimal) or smallFont
        local color = not Selectable(wep) and c.LowAmmo or selected and c.Text or c.TextDim

        local iconX, iconW = x + pad + S(16), S(minimal and 38 or 48)
        WideIcon(LovelyHud.WeaponIcon(wep), iconX, cy, iconW, color)

        local ammo = AmmoText(ply, wep)
        local ammoW = ammo ~= "" and D.TextWidth(ammo, smallFont) + S(12) or 0
        local nameX = iconX + iconW + S(minimal and 8 or 10)
        local name = D.FitText(D.Case(WeaponName(wep)), font, x + w - pad - S(10) - ammoW - nameX)

        D.Text(name, font, nameX, cy, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if ammo ~= "" then
            D.Text(ammo, smallFont, x + w - pad - S(10), cy, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

hook.Add("HUDPaint", "LovelyHud_WeaponSelect", function()
    if menu.open and RealTime() - menu.lastInput > TIMEOUT then Close() end

    local dt = RealFrameTime()
    menu.alpha = D.Approach(menu.alpha, menu.open and 1 or 0, menu.open and 20 or 10, dt)
    local alpha = menu.alpha * LovelyHud.Fade() -- also fades out while the context menu is open
    LovelyHud.WeaponSelectBottom = 0 -- the banners (cl_banners.lua) move below the open menu
    if alpha < 0.01 or not Active() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        Close()
        return
    end

    if not IsValid(menu.selected) then menu.selected = ply:GetActiveWeapon() end
    local openSlot = IsValid(menu.selected) and SlotOf(menu.selected) or 1
    if openSlot ~= menu.highlightSlot then
        menu.highlightSlot, menu.highlightY = openSlot, nil -- jump instead of sliding across slots
    end

    local slots = GetSlots(ply)
    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local c, minimal = theme.Colors, settings.minimal == true

    -- the minimal style uses smaller boxes and rows
    local box, gap, openW, rowH, pad
    if minimal then
        box, gap, openW, rowH, pad = S(36), S(6), S(250), S(30), S(6)
    else
        box, gap, openW, rowH, pad = S(46), S(8), S(310), S(38), S(8)
    end
    local radius = math.min(S(minimal and math.min(theme.Radius, 10) or theme.Radius), box / 2)

    local x = math.Round((ScrW() - (box * 5 + openW + gap * 5)) / 2)
    local y = S(24)
    local tallest = box

    for i, list in ipairs(slots) do
        local open = i == openSlot
        local w = open and openW or box
        local h = open and #list > 0 and box + #list * rowH + pad or box
        tallest = math.max(tallest, h)

        -- empty slots are faded out
        surface.SetAlphaMultiplier(alpha * ((#list == 0 and not open) and 0.45 or 1))
        D.Panel(x, y, w, h, radius, c.Background, open and c.Accent or nil)
        D.Text(tostring(i), D.Font("LovelyHud_Title", minimal), x + box / 2, y + box / 2, open and c.Accent or c.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if open then
            DrawRows(ply, list, x, y + box, w, rowH, pad, c, dt, minimal)
        else
            -- one small dot per weapon in the slot
            local dots, dot = math.min(#list, 4), S(minimal and 3 or 4)
            for d = 1, dots do
                local dx = x + box / 2 + (d - (dots + 1) / 2) * S(minimal and 6 or 7)
                D.Dot(dx - dot / 2, y + box - S(minimal and 8 or 10), dot, c.TextDim)
            end
        end

        x = x + w + gap
    end

    surface.SetAlphaMultiplier(1)
    LovelyHud.WeaponSelectBottom = y + tallest
end)

