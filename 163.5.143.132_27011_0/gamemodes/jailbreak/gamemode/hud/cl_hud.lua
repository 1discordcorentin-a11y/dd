-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hud/cl_hud.lua
-- HUD in HTML (see cl_hud_markup.lua). Lua gathers the game state and pushes it to the page
-- only when something changed, at most PUSH_RATE times per second, to keep the cost of the web panel low.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local PUSH_RATE = 10

-- Default GMod HUD elements replaced by ours
local HIDDEN = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
}

JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if HIDDEN[name] then return false end
end, "HUD_HideDefault")

-- No default name + health text when aiming at a player (user 2026-12-20)
function GM:HUDDrawTargetID() end

local STATE_TEXT = {
    prisoner = "Détenu",
    guard = "En service",
    escaped = "Recherché · en fuite",
}

local function WeaponState(ply)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return nil end

    local clip = wep:Clip1()
    local maxClip = wep:GetMaxClip1()
    local reserve = clip >= 0 and (JailBreak:HasInfiniteAmmo(wep) and "∞" or ply:GetAmmoCount(wep:GetPrimaryAmmoType())) or 0
    if wep.JBCountOnly then reserve = -1 end -- consumables: a single count, no reserve

    return {
        name = language.GetPhrase(((wep:GetPrintName() or ""):gsub("^#", ""))),
        clip = clip, -- -1 = melee / tool, no counter
        reserve = reserve,
        lowAmmo = not wep.JBCountOnly and maxClip > 0 and clip >= 0 and clip <= maxClip * JailBreak.Theme.lowAmmo,
    }
end

function JailBreak:GetHUDState()
    local ply = LocalPlayer()
    local role = self:TeamThemeKey(ply:Team())
    local round = self.Round or {}

    -- Squad stack: own row (name, role tag, squad color) then the squad mates (squad/cl_squad.lua)
    local title = role == "guard" and "Gardien" or role == "escaped" and "Évadé" or "Prisonnier"

    return {
        visible = ply:Alive() and ply:Team() ~= TEAM_SPECTATOR and ply:Team() ~= TEAM_UNASSIGNED,
        role = role,
        title = title,
        name = ply:Nick(),
        dot = self:SquadId(ply) ~= 0 and self:SquadColorKey(ply) or role,
        mates = self.SquadHUDMates and self:SquadHUDMates() or {},
        state = STATE_TEXT[role],
        health = ply:Health(),
        maxHealth = math.max(ply:GetMaxHealth(), 1),
        lowHealth = ply:Health() < self.Theme.lowHealth,
        armor = ply:Armor(),
        helmet = ply:GetNW2Bool("jb_helmet", false), -- gameplay/sv_helmet.lua
        weapon = WeaponState(ply),
        round = {
            active = round.active == true,
            -- rounded to the second: the page counts down by itself
            remaining = round.endsAt and math.max(0, math.floor(round.endsAt - CurTime())) or 0,
        },
        counts = {
            prisoners = team.NumPlayers(TEAM_PRISONER),
            guards = team.NumPlayers(TEAM_GUARD),
            escaped = GetGlobalInt("jb_escape_out", 0), -- without the staff at work (escape/sv_prison_zone.lua)
            need = GetGlobalInt("jb_escape_need", 0), -- mass escape goal (escape/sv_prison_zone.lua)
        },
    }
end


-- Bomb planted by a teammate that we are helping, or could help by holding E (weapon_jb_bomb.lua)
local function HelpableBomb(ply)
    if not ply:Alive() then return nil end
    for _, mate in ipairs(player.GetAll()) do
        if mate ~= ply and mate:Alive() and not mate:IsDormant() then
            local wep = mate:GetActiveWeapon()
            if IsValid(wep) and wep.GetPlantTarget and IsValid(wep:GetPlantTarget()) then
                local helper = wep:GetHelper()
                if helper == ply or (not IsValid(helper) and wep:CanHelp(ply)) then return wep, mate end
            end
        end
    end
end

-- Bar of the bomb. mode: "idle", "run" (planting), "help" (holding E for a teammate), "invite" (could help)
local function BombState(wep, mode, mate)
    local busy = mode ~= "idle"
    local helper = wep:GetHelper()
    return {
        kind = "bomb",
        key = mode .. ":" .. wep:EntIndex() .. ":" .. (busy and wep:GetPlantSince() or 0) .. ":" .. (IsValid(helper) and helper:EntIndex() or 0)
            .. ":" .. wep:GetResult() .. ":" .. wep:GetResultAt(),
        mode = mode,
        progress = busy and wep:PlantProgress() or 0,
        duration = wep:PlantDuration(), -- seconds for the whole bar at the current speed
        mate = mate and mate:Nick() or mode == "run" and IsValid(helper) and helper:Nick() or "",
        result = wep:GetResult(),
        resultAge = CurTime() - wep:GetResultAt(),
    }
end

-- Tools bar (taser charge, cuffing, lockpicking, repair and bomb progress), bottom center, only while the tool is held.
-- Pushed as its own "tool" event, only when something changes; the page animates the bar by itself.
local function ToolState(ply)
    -- Pickpocket class: E held behind a guard, whatever is in hand (classes/cl_pickpocket.lua)
    local pocket = JailBreak.Pickpocket
    if pocket and (pocket.running or CurTime() - pocket.resultAt < 1.8) then
        return {
            kind = "pocket",
            key = pocket.start .. ":" .. tostring(pocket.running) .. ":" .. pocket.resultAt,
            running = pocket.running,
            target = pocket.name,
            duration = JailBreak.ClassConfig.pickpocketTime,
            elapsed = math.max(0, CurTime() - pocket.start),
            result = pocket.result,
        }
    end
    local wep = ply:GetActiveWeapon()
    if not (IsValid(wep) and wep.GetPlantTarget and IsValid(wep:GetPlantTarget())) then -- not planting himself
        local bomb, mate = HelpableBomb(ply)
        if bomb then return BombState(bomb, bomb:GetHelper() == ply and "help" or "invite", mate) end
    end
    if not IsValid(wep) then return { kind = "none" } end
    local class = JailBreak:ToolClassOf(wep:GetClass()) or wep:GetClass() -- tool copies (_2, _3)

    if class == "weapon_jb_taser" then
        local nextFire = wep:GetNextPrimaryFire()
        return {
            kind = "taser",
            key = nextFire,
            recharge = JailBreak:TaserRecharge(ply), -- shorter for the electrician class
            remaining = math.max(0, nextFire - CurTime()),
        }
    elseif class == "weapon_jb_handcuffs" and wep.GetCuffTarget then
        local target = wep:GetCuffTarget()
        local cuffing = IsValid(target)
        local left, max, wait = 0, 0, 0 -- jailer class: instant cuffs
        if wep.StreakState then left, max, wait = wep:StreakState(ply) end
        wait = math.ceil(wait)
        local broken = wep.GetBroken and wep:GetBroken() or false -- not a guard: unusable
        return {
            kind = "cuffs",
            key = (cuffing and target:EntIndex() or 0) .. ":" .. wep:GetCuffStart() .. ":" .. wep:GetResult() .. ":" .. wep:GetResultAt() .. ":" .. left .. ":" .. max .. ":" .. wait .. ":" .. tostring(broken),
            broken = broken,
            left = left, max = max, wait = wait,
            cuffing = cuffing,
            target = cuffing and target:Nick() or "",
            duration = JailBreak:CuffTime(ply),
            elapsed = cuffing and math.max(0, CurTime() - wep:GetCuffStart()) or 0,
            result = wep:GetResult(),
            resultAge = CurTime() - wep:GetResultAt(), -- the page only plays results younger than 1 s
        }
    elseif class == "weapon_jb_bomb" and wep.GetPlantTarget then
        return BombState(wep, IsValid(wep:GetPlantTarget()) and "run" or "idle")
    elseif class == "weapon_jb_lockpick" and wep.GetPickDoor then
        local door = wep:GetPickDoor()
        local picking = IsValid(door)
        return {
            kind = "pick",
            key = (picking and door:EntIndex() or 0) .. ":" .. wep:GetPickStart() .. ":" .. wep:GetResult() .. ":" .. wep:GetResultAt(),
            picking = picking,
            duration = JailBreak:LockpickTime(ply), -- shorter for the lockpicker class
            left = JailBreak:LockpickDoors(ply) - wep:GetDoors(), -- doors it can still open
            elapsed = picking and math.max(0, CurTime() - wep:GetPickStart()) or 0,
            result = wep:GetResult(),
            resultAge = CurTime() - wep:GetResultAt(),
        }
    elseif class == "weapon_jb_repair" and wep.GetRepairTarget then
        local target = wep:GetRepairTarget()
        local repairing = IsValid(target)
        local cfg = JailBreak.Breakables[repairing and target:GetNW2String("btype") or ""]
        return {
            kind = "repair",
            key = (repairing and target:EntIndex() or 0) .. ":" .. wep:GetRepairStart() .. ":" .. wep:GetResult() .. ":" .. wep:GetResultAt(),
            repairing = repairing,
            target = cfg and cfg.name or "",
            kit = wep:GetUsingKit(),
            kits = ply:GetNW2Int("jb_repairkits", 0),
            left = wep.GetRepairs and JailBreak:RepairObstacles(ply) - wep:GetRepairs() or 0, -- obstacles it can still rebuild
            duration = JailBreak:RepairTime(ply), -- shorter for the technician class
            elapsed = repairing and math.max(0, CurTime() - wep:GetRepairStart()) or 0,
            result = wep:GetResult(),
            resultAge = CurTime() - wep:GetResultAt(),
            wait = math.max(0, math.ceil(wep:GetReadyAt() - CurTime())),
        }
    end
    return { kind = "none" }
end

local panel, ready, lastJSON, nextPush = nil, false, nil, 0
local lastToolKey = nil

local function CreateHUD()
    if IsValid(panel) then panel:Remove() end
    ready, lastJSON, lastToolKey = false, nil, nil

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("hud", panel, nil, true)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:ParentToHUD()
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel:SetAllowLua(false)
    panel.OnDocumentReady = function()
        ready = true
        JailBreak.HUDGeneration = (JailBreak.HUDGeneration or 0) + 1 -- parts living in this page push their state again
    end

    -- The weapon selector and the quest tracker live in the same page: one web panel less to render
    -- (and the "E  Ramasser" hint of loadout/cl_weapon_drop.lua)
    -- (and the warehouse crate hint / card / toast of warehouse/cl_warehouse_markup.lua)
    local m, w, q, p = JailBreak.HUDMarkup, JailBreak.WeaponSelectorMarkup or {}, JailBreak.QuestHUDMarkup or {}, JailBreak.PickupHintMarkup or {}
    -- (and the coins part of coins/cl_coins_hud_markup.lua: gifts, announcements)
    -- (and the kill feed of cl_killfeed_markup.lua)
    local c, x, k = JailBreak.CrateHUDMarkup or {}, JailBreak.CoinsHUDMarkup or {}, JailBreak.KillFeedMarkup or {}
    panel:SetHTML(JailBreak.UI:Document(m.body .. (w.body or "") .. (q.body or "") .. (p.body or "") .. (c.body or "") .. (x.body or "") .. (k.body or ""),
        m.css .. (w.css or "") .. (q.css or "") .. (p.css or "") .. (c.css or "") .. (x.css or "") .. (k.css or ""), m.js .. (w.js or "") .. (q.js or "") .. (p.js or "") .. (c.js or "") .. (x.js or "") .. (k.js or "")))
end

-- Lets other HUD parts (weapon selector) send an event to the HUD page
function JailBreak:HUDEmit(event, data)
    if not ready or not IsValid(panel) then return end
    JailBreak.UI:Push(panel, event, data)
end

JailBreak.AddHook("InitPostEntity", CreateHUD, "HUD_Create")
JailBreak.AddHook("OnScreenSizeChanged", CreateHUD, "HUD_Resize")
JailBreak.UI:Rebuild("hud", CreateHUD) -- Lua refresh

JailBreak.AddHook("Think", function(self)
    if not ready or not IsValid(panel) then return end

    -- Map edit mode: the game HUD would sit under the edit panels
    -- (and the join intro camera, intro/cl_intro.lua)
    -- (and staff duty: he is out of the game, moderation/cl_duty.lua has its own screen)
    local editing = LocalPlayer():GetNW2Bool("jb_editing") or (JailBreak.Intro ~= nil and JailBreak.Intro.Active == true)
        or self:OnDuty(LocalPlayer())
    if panel:IsVisible() == editing then panel:SetVisible(not editing) end

    -- Tool bar: checked every frame so the taser shot effect starts right away
    local tool = ToolState(LocalPlayer())
    local toolKey = tool.kind .. "|" .. tostring(tool.key)
    if toolKey ~= lastToolKey then
        lastToolKey = toolKey
        tool.key = nil
        panel:QueueJavascript("JB.emit('tool'," .. util.TableToJSON(tool) .. ")")
    end

    if RealTime() < nextPush then return end
    nextPush = RealTime() + 1 / PUSH_RATE

    local state = self:GetHUDState()
    local json = util.TableToJSON(state)
    if json == lastJSON then return end
    lastJSON = json

    panel:QueueJavascript("JB.emit('hud'," .. json .. ")")
end, "HUD_Push")

-- Reload the HUD by hand: jb_hud_reload
concommand.Add("jb_hud_reload", CreateHUD)

