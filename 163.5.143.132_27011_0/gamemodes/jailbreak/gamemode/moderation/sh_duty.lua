-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/sh_duty.lua
-- Staff duty mode ("modération en service"), shared part: settings and the rules both sides must agree on.
-- An admin on duty is OUT of the game (user 2026-12-21): spectator team, invisible, invincible, no weapon use,
-- not counted for the win. Noclip can be switched off (V), and he can take a physgun (2) that grabs players. He keeps his body and his items: leaving the duty puts him back where he was.
-- Open with !service (SAM), /service in the chat or jb_service in the console.
JailBreak.DutyConfig = {
    combatLock = 10,        -- seconds without damage before going on duty (no escape from a fight)
    farRate = 0.25,         -- seconds between two position updates of the players the engine does not send (dormant)
    fullEvery = 4,          -- every N updates the whole list is sent, not only the dormant ones
    chamsDistance = 3000,   -- units: colored bodies through walls only this close, labels have no limit
    chamsMax = 16,          -- closest players drawn as chams at most
    beamHide = true,        -- the other players never see the physgun beam of an invisible admin
    alertLife = 8,          -- seconds the team kill line stays on screen
    killWindow = 120,       -- seconds: kills this recent are written on a new ticket

    -- Admin room, one entry per map: where the admin and the summoned players are teleported.
    -- Two ways to set it: write the vectors here, or stand in the room and use the superadmin command
    -- jb_adminroom admin / jb_adminroom joueur (saved in data/jailbreak/adminroom/<map>.json, wins over this table).
    rooms = {
        -- ["jb_ma_map"] = { admin = Vector(0, 0, 0), spots = { Vector(100, 0, 0), Vector(100, 60, 0) } },
    },
    maxSpots = 4,

    kickReasons = { "AFK", "Micro ou chat abusif", "Gêne volontaire", "Refus d'obéir au staff" },
    banReasons = { "Cheat", "Freekill de masse", "Insultes graves", "Exploit de bug" },
    banMinutes = { 60, 1440, 10080, 43200, 0 }, -- 0 = permanent. Only these lengths are accepted.

    -- Tickets
    ticketReasons = { "Cheat", "Kill sans raison", "Insultes", "Anti-jeu", "Exploit de bug", "Autre" },
    ticketTextMax = 140,
    ticketCooldown = 60,    -- seconds between two tickets of one player
    ticketOrphan = 600,     -- a ticket whose players all left is dropped after this many seconds
}

function JailBreak:DutyDuration(minutes)
    if minutes == 0 then return "Permanent" end
    return self:WarnDuration(minutes)
end

-- Is this player on duty? Clients only know it about themselves: nothing about it is networked to the others.
function JailBreak:OnDuty(ply)
    if SERVER then return ply.JBDuty ~= nil end
    return ply == LocalPlayer() and self.DutyC ~= nil and self.DutyC.on == true
end

-- The two things an admin on duty may hold: empty hands (left click = menu) or the physgun (left click = grab)
JailBreak.DutyWeapons = { weapon_jb_hands = true, weapon_physgun = true }

function JailBreak:DutyPhysgun(ply)
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == "weapon_physgun"
end

local function Watching(ply)
    if SERVER then return IsValid(ply.JBWatch) end
    return JailBreak.DutyC ~= nil and JailBreak.DutyC.watch ~= nil
end

-- Frozen by the staff: he can look around and talk, nothing else
JailBreak.AddHook("StartCommand", function(self, ply, cmd)
    if ply:GetNW2Bool("jb_locked") then
        cmd:ClearMovement()
        cmd:ClearButtons()
        cmd:SetImpulse(0)
        return
    end
    if not self:OnDuty(ply) then return end
    if CLIENT and ply:GetNW2Bool("jb_editing") then return end
    if not self:DutyPhysgun(ply) then
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
    end
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_USE)
    cmd:SetImpulse(0) -- flashlight, spray
    -- Watching a player, or the mouse on the menus: the camera must not drift
    if Watching(ply) or (CLIENT and self.DutyC.cursor) then
        cmd:ClearMovement()
        cmd:ClearButtons()
    end
end, "Duty_Command")

-- On duty the V key goes through sv_duty.lua (JailBreak:DutyFly), not through the engine command
JailBreak.AddHook("PlayerNoClip", function(self, ply)
    if self:OnDuty(ply) or ply:GetNW2Bool("jb_locked") then return false end
end, "Duty_NoClip")

JailBreak.AddHook("PlayerSwitchWeapon", function(self, ply, _, new)
    if ply:GetNW2Bool("jb_locked") then return true end -- true = blocked
    if self:OnDuty(ply) and not (IsValid(new) and self.DutyWeapons[new:GetClass()]) then return true end
end, "Duty_NoSwitch")

