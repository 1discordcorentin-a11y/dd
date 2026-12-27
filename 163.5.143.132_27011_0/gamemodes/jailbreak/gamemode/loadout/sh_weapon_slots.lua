-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/loadout/sh_weapon_slots.lua
-- What a player can carry at most: change the two numbers below, everything else follows
-- (pickup, craft, dealer). Only one heavy weapon is drawn on the back, whatever the limit.
-- Tools, hands and melee are not counted.

JailBreak.WeaponLimits = { heavy = 2, pistol = 2 }

-- Classes that are not ArcCW weapons need to be listed here.
JailBreak.WeaponKinds = {
    weapon_pistol = "pistol", weapon_357 = "pistol",
    weapon_smg1 = "heavy", weapon_ar2 = "heavy", weapon_shotgun = "heavy", weapon_crossbow = "heavy",
}

-- "Déjà une arme lourde" / "Déjà 2 armes lourdes": shown when the limit is reached
function JailBreak:WeaponLimitText(kind)
    local n = self.WeaponLimits[kind]
    if kind == "heavy" then return n > 1 and ("Déjà " .. n .. " armes lourdes") or "Déjà une arme lourde" end
    return n > 1 and ("Déjà " .. n .. " pistolets") or "Déjà un pistolet"
end

-- "heavy", "pistol" or nil
function JailBreak:WeaponKind(class)
    local kind = self.WeaponKinds[class]
    if kind then return kind end
    if not string.StartWith(class, "arccw_") then return nil end
    local swep = weapons.GetStored(class)
    if not swep or not swep.Slot then return nil end
    return swep.Slot <= 1 and "pistol" or "heavy"
end

-- Infinite reserve for every gun (user 2026-12-26): only the magazine counts, it is still reloaded by hand.
-- ArcCW does it with its own setting, turned on in arccw/sv_attachment_loot.lua.
function JailBreak:HasInfiniteAmmo(wep)
    return IsValid(wep) and wep.ArcCW == true and wep.HasInfiniteAmmo ~= nil and wep:HasInfiniteAmmo()
end

function JailBreak:CountWeaponKind(ply, kind)
    local n = 0
    for _, wep in ipairs(ply:GetWeapons()) do
        if self:WeaponKind(wep:GetClass()) == kind then n = n + 1 end
    end
    return n
end

-- Escape tools (user rule 2026-12-15): 3 at most on you. A lockpick opens one door and breaks (two for the lockpicker class),
-- the other tools break after 3 obstacles (their clip).
-- GMod gives a player one weapon per class, so each tool also exists as numbered copies
-- (weapon_jb_crowbar_2, weapon_jb_crowbar_3) that inherit everything from it. Two crowbars are then two
-- separate weapons in the selector, each with its own durability (user request 2026-12-15).
JailBreak.ToolClasses = {
    weapon_jb_lockpick = true, weapon_jb_crowbar = true, weapon_jb_cutter = true, weapon_jb_hammer = true, weapon_jb_bomb = true,
}
JailBreak.MaxTools = 3
JailBreak.ToolVariants = {} -- base class -> { base, base_2, base_3 }
JailBreak.ToolBase = {}     -- any variant -> base class

for base in pairs(JailBreak.ToolClasses) do
    local list = { base }
    JailBreak.ToolBase[base] = base
    for i = 2, JailBreak.MaxTools do
        local name = base .. "_" .. i
        -- Inheritance is resolved when the weapon is created, so the base file may load after this one
        weapons.Register({ Base = base, JBToolClass = base, Spawnable = false, AdminOnly = true }, name)
        list[#list + 1] = name
        JailBreak.ToolBase[name] = base
    end
    JailBreak.ToolVariants[base] = list
end

-- Base class of a tool ("weapon_jb_crowbar_2" -> "weapon_jb_crowbar"), nil when it is not a tool
function JailBreak:ToolClassOf(class)
    return self.ToolBase[class]
end

function JailBreak:IsTool(class)
    return self.ToolBase[class] ~= nil
end

function JailBreak:ToolCount(ply)
    local n = 0
    for _, wep in ipairs(ply:GetWeapons()) do
        if self.ToolBase[wep:GetClass()] then n = n + 1 end
    end
    return n
end

-- First copy of that tool the player does not have yet, nil when all are taken
function JailBreak:FreeToolVariant(ply, class)
    local list = self.ToolVariants[self.ToolBase[class] or class]
    if not list then return nil end
    for _, name in ipairs(list) do
        if not ply:HasWeapon(name) then return name end
    end
end

-- ok, reason (reason is shown to the player)
function JailBreak:CanCarryWeapon(ply, class)
    if self.ToolBase[class] then
        if self:ToolCount(ply) >= self.MaxTools then return false, "3 outils maximum sur toi" end
        return true
    end
    local kind = self:WeaponKind(class)
    if not kind then return true end
    if ply:HasWeapon(class) then return false, "Tu as déjà cette arme" end
    if self:CountWeaponKind(ply, kind) >= self.WeaponLimits[kind] then
        return false, self:WeaponLimitText(kind)
    end
    return true
end

-- Gives a weapon or a tool; a second crowbar is given as the next free copy (server)
function JailBreak:GiveTool(ply, class)
    if self.ToolBase[class] then
        local free = self:FreeToolVariant(ply, class)
        return free and ply:Give(free) or nil
    end
    return ply:Give(class)
end

