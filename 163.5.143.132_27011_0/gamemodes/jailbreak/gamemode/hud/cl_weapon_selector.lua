-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_weapon_selector.lua
-- Weapon selector in HTML, drawn inside the HUD page (markup in cl_weapon_selector_markup.lua).
-- Mouse wheel / number keys open it and move the selection (every weapon stays on screen),
-- left click confirms, right click cancels.
-- It closes by itself after HIDE_AFTER seconds without action.
local HIDE_AFTER = 2.5

JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if name == "CHudWeaponSelection" then return false end
end, "WeaponSelector_HideDefault")

-- Icon of a weapon in the shared icon set (!lib/cl_ui_icons.lua)
local ICONS = {
    weapon_jb_hands = "hands", weapon_fists = "fists", weapon_jb_pickaxe = "pickaxe", weapon_jb_lockpick = "lockpick", weapon_jb_crowbar = "crowbar",
    weapon_jb_cutter = "cutter", weapon_jb_hammer = "hammer", weapon_jb_bomb = "bomb", weapon_jb_keycard = "keycard",
    weapon_jb_taser = "taser", weapon_jb_handcuffs = "cuffs", weapon_jb_repair = "wrench", weapon_jb_painkillers = "painkillers", weapon_jb_medkit = "painkillers",
    weapon_jb_cigarettes = "cigarettes", weapon_crowbar = "crowbar", weapon_jb_tray = "tray",
}
local HOLD_ICONS = {
    pistol = "pistol", revolver = "pistol", duel = "pistol", ar2 = "rifle", smg = "rifle", shotgun = "rifle", crossbow = "rifle",
    rpg = "rifle", physgun = "rifle", knife = "knife", melee = "knife", melee2 = "knife", fist = "fists", normal = "fists",
}

local function Icon(wep)
    local class = JailBreak:ToolClassOf(wep:GetClass()) or wep:GetClass() -- tool copies (_2, _3)
    if ICONS[class] then return ICONS[class] end
    if class:find("knife", 1, true) then return "knife" end
    return HOLD_ICONS[wep:GetHoldType() or ""] or "weapon"
end

-- Same icon from the class alone: the weapon of a player who may be far away (kill feed)
function JailBreak:WeaponClassIcon(class)
    class = self:ToolClassOf(class) or class
    if ICONS[class] then return ICONS[class] end
    if class:find("knife", 1, true) then return "knife" end
    local stored = weapons.GetStored(class)
    return stored and HOLD_ICONS[stored.HoldType or ""] or "weapon"
end

-- Guns: drawing of the weapon + of what is mounted on it. Both come from the "pic" field of the dealer catalogue
-- (dealer/sh_dealer.lua); an attachment without a drawing in cl_weapon_selector_markup.lua is ignored by the page.
local function Gun(wep)
    local byId = JailBreak.Dealer and JailBreak.Dealer.ById or {}
    local item = byId[wep:GetClass()]
    if not item or item.cat ~= "weapons" then return nil end

    local atts = {}
    for i, slot in pairs(wep.Attachments or {}) do
        local att = i ~= "BaseClass" and istable(slot) and slot.Installed and byId[slot.Installed]
        if att and att.pic then atts[#atts + 1] = att.pic end
    end
    table.sort(atts) -- same order every time: the page rebuilds only when something changed
    return { pic = item.pic, atts = atts }
end

local function Ammo(wep)
    local ply = LocalPlayer()
    local clip, maxClip = wep:Clip1(), wep:GetMaxClip1()
    if clip >= 0 then
        if wep.JBCountOnly then return "×" .. clip, clip <= 1 end
        local reserve = JailBreak:HasInfiniteAmmo(wep) and "∞" or ply:GetAmmoCount(wep:GetPrimaryAmmoType())
        return clip .. " / " .. reserve, maxClip > 0 and clip <= maxClip * JailBreak.Theme.lowAmmo
    end
    local ammoType = wep:GetPrimaryAmmoType()
    if ammoType and ammoType >= 0 then
        local n = ply:GetAmmoCount(ammoType)
        return "×" .. n, n <= 1
    end
    return "", false
end

-- slots[1..6] = list of weapons, sorted like the default selector
local function Slots()
    local slots = { {}, {}, {}, {}, {}, {} }
    for _, wep in ipairs(LocalPlayer():GetWeapons()) do
        if IsValid(wep) then
            local s = math.Clamp((wep:GetSlot() or 0) + 1, 1, 6)
            table.insert(slots[s], wep)
        end
    end
    for _, list in ipairs(slots) do
        table.sort(list, function(a, b)
            if a:GetSlotPos() ~= b:GetSlotPos() then return a:GetSlotPos() < b:GetSlotPos() end
            return a:GetClass() < b:GetClass()
        end)
    end
    return slots
end

local open, slot, idx, closeAt = false, 1, 1, 0

local function Push()
    local slots = Slots()
    local data = { open = open, slot = slot, idx = idx, role = JailBreak:TeamThemeKey(LocalPlayer():Team()), slots = {} }
    for s, list in ipairs(slots) do
        data.slots[s] = {}
        for _, wep in ipairs(list) do
            local ammo, low = Ammo(wep)
            -- Tools that last several obstacles: wear as pips (left / max), no ammo text
            local wear = wep.GetUses and (wep.MaxUses or 0) > 1 and { wep:GetUses(), math.max(wep:GetCap(), wep:GetUses()) } or nil
            local doors = wep.GetDoors and JailBreak:LockpickDoors(LocalPlayer()) or 1 -- lockpicker class: two doors per lockpick
            if doors > 1 then wear = { math.max(doors - wep:GetDoors(), 1), doors } end
            local fixes = wep.GetRepairs and JailBreak:RepairObstacles(LocalPlayer()) or 1 -- technician class: several obstacles per repair tool
            if fixes > 1 then wear = { math.max(fixes - wep:GetRepairs(), 1), fixes } end
            data.slots[s][#data.slots[s] + 1] = {
                wear = wear,
                name = language.GetPhrase(((wep:GetPrintName() or wep:GetClass()):gsub("^#", ""))) .. (wep.GetBroken and wep:GetBroken() and " (inutilisables)" or ""),
                icon = Icon(wep),
                gun = Gun(wep),
                ammo = ammo,
                low = low,
            }
        end
    end
    if JailBreak.HUDEmit then JailBreak:HUDEmit("wsel", data) end
end

local function Selected()
    local list = Slots()[slot]
    return list and list[idx]
end

local function Show()
    open = true
    closeAt = RealTime() + HIDE_AFTER
    surface.PlaySound("common/talk.wav")
    Push()
end

local function Close()
    if not open then return end
    open = false
    Push()
end

-- Start from the weapon in hand
local function FromActive()
    local active = LocalPlayer():GetActiveWeapon()
    for s, list in ipairs(Slots()) do
        for i, wep in ipairs(list) do
            if wep == active then slot, idx = s, i return end
        end
    end
end

local function Wheel(dir)
    local flat = {}
    for s, list in ipairs(Slots()) do
        for i = 1, #list do flat[#flat + 1] = { s, i } end
    end
    if #flat == 0 then return end
    if not open then FromActive() end
    local k = 1
    for n, p in ipairs(flat) do if p[1] == slot and p[2] == idx then k = n break end end
    k = (k - 1 + dir) % #flat + 1 -- straight to the next / previous weapon, even on the first turn
    slot, idx = flat[k][1], flat[k][2]
    Show()
end

local function Key(n)
    local list = Slots()[n]
    if not list or #list == 0 then return end
    if open and slot == n then idx = idx % #list + 1 else slot, idx = n, 1 end
    Show()
end

JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if not pressed or not ply:Alive() or ply:InVehicle() then return end
    if ply:GetNW2Bool("jb_editing") then return end -- map edit mode uses the wheel and the number keys
    if self:OnDuty(ply) then return end -- staff duty: no weapons (moderation/cl_duty.lua)
    bind = bind:lower()

    if bind == "invnext" or bind == "invprev" then
        if ply:KeyDown(IN_ATTACK) then return end -- physgun: the wheel moves the prop
        Wheel(bind == "invnext" and 1 or -1)
        return true
    end

    local n = tonumber(bind:match("^slot(%d)$"))
    if n then
        if n >= 1 and n <= 6 then Key(n) end
        return true
    end

    if open and bind:find("+attack2", 1, true) then
        Close()
        return true
    end
    if open and bind:find("+attack", 1, true) then
        local wep = Selected()
        if IsValid(wep) then input.SelectWeapon(wep) end
        surface.PlaySound("common/wpn_hudoff.wav")
        Close()
        return true
    end
end, "WeaponSelector_Binds")

JailBreak.AddHook("Think", function()
    if open and (RealTime() > closeAt or not LocalPlayer():Alive()) then Close() end
end, "WeaponSelector_AutoClose")

