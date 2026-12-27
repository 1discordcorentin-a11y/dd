-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/f4/cl_f4.lua
-- F4 menu (validated mockup 2026-12-22): choose the side, prisoner or guard. One window with a 3D stage drawn by Lua
-- (!lib/cl_stage.lua) and one transparent HTML page on top (texts, buttons, confirmation).
-- After it comes the class menu (classes/cl_classes.lua): JailBreak:OpenClassMenu() is called once the player has
-- changed side (both sides have classes), JailBreak:CloseClassMenu() (true = it was open) when F4 is pressed. Without that file nothing changes.
-- Lua: JailBreak:OpenTeamMenu(), JailBreak:CloseTeamMenu().
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)

local window, page, stage, ready, lastJSON
local closeAt, thenClasses -- a moment after a change of side: close, then maybe the class menu

---------------------------------------------------------------------------
-- What the page shows
---------------------------------------------------------------------------
-- Given at every spawn, so losing it means nothing
local STARTING = { weapon_jb_hands = true, weapon_jb_pickaxe = true, weapon_jb_handcuffs = true, weapon_jb_taser = true,
    weapon_physgun = true, weapon_jb_medkit = true }

local function Seats()
    local prisoners, guards = team.NumPlayers(TEAM_PRISONER), team.NumPlayers(TEAM_GUARD)
    return prisoners, guards, math.floor(prisoners / 2) -- same rule as JailBreak:CanJoinTeam (!teams/sv_teamscore.lua)
end

local function GuardsFull()
    local _, guards, max = Seats()
    return LocalPlayer():Team() ~= TEAM_GUARD and guards >= max
end

-- What the change of side really deletes (JailBreak:RespawnInTeam)
local function Losses()
    local ply, out = LocalPlayer(), {}
    local names = {}
    for _, wep in ipairs(ply:GetWeapons()) do
        if not STARTING[wep:GetClass()] then
            names[#names + 1] = language.GetPhrase(wep:GetPrintName() or wep:GetClass())
        end
    end
    table.sort(names)
    if #names > 0 then
        local text = table.concat(names, ", ", 1, math.min(3, #names))
        if #names > 3 then text = text .. " et " .. (#names - 3) .. " de plus" end
        out[#out + 1] = { "Armes et outils", text }
    end
    local mats = 0
    for _, n in pairs(JailBreak.Inventory or {}) do mats = mats + (tonumber(n) or 0) end
    if mats > 0 then out[#out + 1] = { "Matériaux", tostring(mats) } end
    local money = ply:GetNW2Int("jb_money", 0)
    if money > 0 then out[#out + 1] = { "Argent", string.Comma(money, " ") .. " $" } end
    if ply:Armor() > 0 then out[#out + 1] = { "Kevlar", tostring(ply:Armor()) } end
    local kits = ply:GetNW2Int("jb_repairkits", 0)
    if kits > 0 then out[#out + 1] = { "Kits de réparation", tostring(kits) } end
    return out
end

local function TeamModel(id)
    local model = team.GetModels(id)
    return istable(model) and model[1] or model
end

local function Actors()
    local poses = JailBreak.Stage.Poses
    return {
        { id = "prisoner", model = TeamModel(TEAM_PRISONER), color = JailBreak:ThemeColor("prisoner"), x = -31, word = "DÉTENU",
          rest = poses.pickaxeLow, ready = poses.pickaxeShoulder, held = { model = "models/weapons/w_mgs_pickaxe.mdl" },
          bodygroups = JailBreak:BodygroupLook(TeamModel(TEAM_PRISONER), {}) },
        -- The guard is whatever model the team has (!teams/sh_teams.lua): a new guard skin shows up here by itself
        { id = "guard", model = TeamModel(TEAM_GUARD), color = JailBreak:ThemeColor("guard"), x = 31, word = "GARDIEN",
          rest = poses.taserLow, ready = poses.taserUp, held = { model = "models/weapons/cg_ocrp2/w_taser.mdl" },
          -- as he spawns: with his helmet and his Kevlar (gameplay/sh_playermodels.lua, sh_gameplay_config.lua)
          bodygroups = JailBreak:BodygroupLook(TeamModel(TEAM_GUARD), JailBreak:SpawnLook(TEAM_GUARD)) },
    }
end

local function Push(force)
    if not ready or not IsValid(page) then return end
    local prisoners, guards, max = Seats()
    local myteam = LocalPlayer():Team()
    local data = {
        team = JailBreak:TeamThemeKey(myteam), playing = myteam ~= TEAM_SPECTATOR, prisoners = prisoners, guards = guards,
        max = max, full = GuardsFull(), lose = Losses(), classes = JailBreak.OpenClassMenu ~= nil,
    }
    local json = util.TableToJSON(data)
    if json == lastJSON and not force then return end
    lastJSON = json
    JailBreak.UI:Push(page, "f4", data)
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
function JailBreak:CloseTeamMenu()
    if stage then stage:Remove() end
    if IsValid(page) then page:Remove() end
    if IsValid(window) then window:Remove() end
    window, page, stage, ready, lastJSON, closeAt, thenClasses = nil, nil, nil, nil, nil, nil, nil
end

-- To the class menu, under the dark veil of the stage. This window stays until the other one is open (it closes this one,
-- classes/cl_classes.lua), so the map never shows and the mouse is never given back to the game in between.
local function ToClasses()
    closeAt, thenClasses = nil, nil
    JailBreak.Stage.Cover()
    if not JailBreak:OpenClassMenu() then
        JailBreak:CloseTeamMenu()
        JailBreak.Stage.Uncover()
    end
end

-- Functions called by the page: one frame later, never while its JavaScript is still running
local ACTIONS = {
    join = function(id)
        local newteam = id == "guard" and TEAM_GUARD or id == "prisoner" and TEAM_PRISONER
        if newteam then JailBreak:ChangeTeam(newteam) end
    end,
    classes = function() if JailBreak.OpenClassMenu then ToClasses() end end,
    close = function() JailBreak:CloseTeamMenu() end,
}

function JailBreak:OpenTeamMenu()
    if IsValid(window) or LocalPlayer():GetNW2Bool("jb_editing") or (self.Intro and self.Intro.Active) then return end

    stage = self.Stage:New()
    stage:SetActors(Actors())
    stage:SetOff("guard", GuardsFull())

    window = vgui.Create("EditablePanel")
    self.UI:Track("f4", window, function() JailBreak:CloseTeamMenu() end)
    window:SetPos(0, 0)
    window:SetSize(ScrW(), ScrH())
    window:MakePopup()                    -- mouse on the menu
    window:SetKeyboardInputEnabled(false) -- keys stay in game: F4 closes, the chat still opens
    window.Paint = function(_, w, h) if stage then stage:Paint(w, h) end end

    page = vgui.Create("DHTML", window)
    self.UI:Track("f4_page", page)
    page:Dock(FILL)
    page:SetAllowLua(false)
    page.OnDocumentReady = function(s)
        s:AddFunction("jb", "focus", function(id) if stage then stage:Focus((id == "prisoner" or id == "guard") and id or nil) end end)
        for name, fn in pairs(ACTIONS) do
            s:AddFunction("jb", name, function(id) timer.Simple(0, function() if IsValid(window) then fn(id) end end) end)
        end
        ready = true
        Push(true)
        JailBreak.Stage.Uncover(.15) -- when coming back from the class menu
    end
    local m = self.F4Markup
    page:SetHTML(self.UI:Document(m.body, m.css, m.js))
end

function GM:PlayerButtonDown(ply, btn)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    local bind = input.LookupBinding("gm_showspare2") -- F4 by default, nil when the player removed it
    if not bind or btn ~= input.GetKeyCode(bind) then return end
    if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    if JailBreak.CloseClassMenu and JailBreak:CloseClassMenu() then return end
    if IsValid(window) then JailBreak:CloseTeamMenu() else JailBreak:OpenTeamMenu() end
end

-- Escape closes the menu instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(window) then
        self:CloseTeamMenu()
        return false
    end
end, "F4_Escape")

JailBreak.AddHook("OnScreenSizeChanged", function(self) self:CloseTeamMenu() end, "F4_Resize")

-- Places, team and inventory change while the menu is open
timer.Create("JailBreak:F4_Refresh", 0.1, 0, function()
    if not IsValid(window) then return end
    if closeAt and RealTime() > closeAt then
        if thenClasses and JailBreak.OpenClassMenu then ToClasses() else JailBreak:CloseTeamMenu() end
        return
    end
    stage:SetOff("guard", GuardsFull())
    Push()
end)

-- Answer of the server (f4/sv_f4.lua): "" = done, else the reason of the refusal
net.Receive("JailBreak:F4", function()
    local newteam, reason = net.ReadUInt(7), net.ReadString()
    local done = reason == ""
    surface.PlaySound(done and "buttons/button14.wav" or "buttons/button10.wav")
    if not IsValid(window) then
        if not done then notification.AddLegacy(reason, NOTIFY_ERROR, 4) end
        return
    end
    if not done then return JailBreak.UI:Push(page, "refused", { text = reason }) end
    local id = newteam == TEAM_GUARD and "guard" or "prisoner"
    stage:Flash(id)
    Push(true)
    JailBreak.UI:Push(page, "joined", { id = id })
    closeAt, thenClasses = RealTime() + 1.1, true
end)

