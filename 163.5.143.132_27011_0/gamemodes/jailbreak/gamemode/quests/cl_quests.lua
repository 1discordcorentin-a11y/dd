-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/quests/cl_quests.lua
-- Quests, client side: receives the state from the server, feeds the HUD tracker (page of hud/cl_hud.lua),
-- the toasts, the journal (F1) and the 3D marker of the tutorial. Markup: cl_quests_markup.lua.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local state = nil
local hudGen, lastHUDJSON = -1, nil

local function PinnedId()
    return cookie.GetString("jb_quest_pin", "")
end

-- The quest shown under the contracts: the pinned one, or the first unfinished daily of the player's side
local function Pinned(s)
    local pin, fallback = PinnedId(), nil
    for _, list in ipairs({ { s.daily, "Quotidienne" }, { s.weekly, "Hebdomadaire" } }) do
        for _, q in ipairs(list[1]) do
            if q.side == s.side then
                if q.id == pin then return q, list[2] end
                if not fallback and not q.done and not q.paused and list[2] == "Quotidienne" then fallback = { q, list[2] } end
            end
        end
    end
    if fallback then return fallback[1], fallback[2] end
end

local function HUDVisible()
    local ply = LocalPlayer()
    return IsValid(ply) and ply:Alive() and ply:Team() ~= TEAM_SPECTATOR and ply:Team() ~= TEAM_UNASSIGNED
end

local function PushHUD(force)
    if not state or not JailBreak.HUDEmit then return end
    local q, kind = Pinned(state)
    local data = {
        visible = HUDVisible(), side = state.side, active = state.active, reason = state.reason,
        tut = state.tut, contracts = state.contracts,
        pinned = q and { name = q.name, p = q.p, t = q.t, done = q.done, kind = kind } or nil,
    }
    local json = util.TableToJSON(data) -- compared without the timer, which changes every push
    if not force and json == lastHUDJSON then return end
    lastHUDJSON = json
    -- seconds until half time (the page counts down by itself)
    data.midIn = state.roundDuration / 2 - state.roundElapsed - (CurTime() - (state.receivedAt or CurTime()))
    JailBreak:HUDEmit("quests", data)
end

-- Journal -------------------------------------------------------------------------------------
local journal, journalReady = nil, false

local function PushJournal()
    if not state or not journalReady or not IsValid(journal) then return end
    local data = table.Copy(state)
    data.pin = PinnedId()
    JailBreak.UI:Push(journal, "journal", data)
end

local function Action(name, arg)
    net.Start("JailBreak:QuestAction")
    net.WriteString(tostring(name or ""))
    net.WriteString(tostring(arg or ""))
    net.SendToServer()
end

function JailBreak:CloseQuestJournal()
    if IsValid(journal) then journal:Remove() end
    journal, journalReady = nil, false
end

function JailBreak:OpenQuestJournal()
    self:CloseQuestJournal()
    journal = vgui.Create("DHTML")
    JailBreak.UI:Track("journal", journal, function() JailBreak:CloseQuestJournal() end)
    journal:SetPos(0, 0)
    journal:SetSize(ScrW(), ScrH())
    journal:SetAllowLua(false)
    journal:MakePopup()
    journal.OnDocumentReady = function(s)
        s:AddFunction("jb", "action", function(name, arg) Action(name, arg) end)
        s:AddFunction("jb", "pin", function(id)
            id = tostring(id or "")
            cookie.Set("jb_quest_pin", PinnedId() == id and "" or id) -- click again = unpin
            PushJournal()
            PushHUD(true)
        end)
        s:AddFunction("jb", "close", function() JailBreak:CloseQuestJournal() end)
        journalReady = true
        PushJournal()
    end
    local m = self.QuestJournalMarkup
    journal:SetHTML(self.UI:Document(m.body, m.css, m.js))
    Action("state")
end

if IsValid(LocalPlayer()) then Action("state") end -- Lua refresh: the tracker needs its state again

net.Receive("JailBreak:QuestJournal", function()
    if IsValid(journal) then JailBreak:CloseQuestJournal() else JailBreak:OpenQuestJournal() end
end)

-- Escape closes the journal instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(journal) then
        self:CloseQuestJournal()
        return false
    end
end, "Quest_Escape")

-- State and toasts from the server --------------------------------------------------------------
net.Receive("JailBreak:QuestState", function()
    local len = net.ReadUInt(32)
    local raw = util.Decompress(net.ReadData(len) or "")
    local s = raw and util.JSONToTable(raw)
    if not s then return end
    s.receivedAt = CurTime()
    state = s
    PushHUD(true)
    PushJournal()
end)

net.Receive("JailBreak:QuestToast", function()
    local t = { kind = net.ReadString(), title = net.ReadString(), xp = net.ReadUInt(16), extra = net.ReadString() }
    if JailBreak.HUDEmit then JailBreak:HUDEmit("qtoast", t) end
    surface.PlaySound((t.kind == "level" or t.kind == "class" or t.kind == "rebirth") and "garrysmod/save_load1.wav" or "buttons/button9.wav")
end)

-- XP gain: the HUD page animates the level bar (and starts it again from zero on a level up)
net.Receive("JailBreak:QuestXP", function()
    local old, new = net.ReadUInt(32), net.ReadUInt(32)
    local l1, in1, need1 = JailBreak:QuestLevel(old)
    local l2, in2, need2 = JailBreak:QuestLevel(new)
    if JailBreak.HUDEmit then
        JailBreak:HUDEmit("qxp", { gain = new - old, fromLevel = l1, fromPct = in1 / need1 * 100, toLevel = l2, toPct = in2 / need2 * 100, inLevel = in2, need = need2 })
    end
    if l2 > l1 then surface.PlaySound("garrysmod/save_load1.wav") end
end)

-- HUD: push again when the HUD page was rebuilt, follow the visibility, fade the tracker in a fight
local nextCheck, fighting, lastHealth, lastShot = 0, false, nil, 0
JailBreak.AddHook("EntityFireBullets", function(self, ent)
    if ent == LocalPlayer() then lastShot = CurTime() end
end, "Quest_FightShot")

JailBreak.AddHook("Think", function(self)
    if RealTime() < nextCheck then return end
    nextCheck = RealTime() + 0.25
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if (self.HUDGeneration or 0) ~= hudGen then
        hudGen = self.HUDGeneration or 0
        PushHUD(true)
        fighting = nil
    else
        PushHUD(false) -- only sends if the visibility changed
    end

    -- Fight = hurt or shooting in the last 3 seconds
    local hp = ply:Health()
    if lastHealth and hp < lastHealth then lastShot = CurTime() end
    lastHealth = hp
    local fight = CurTime() - lastShot < 3
    if fight ~= fighting then
        fighting = fight
        self:HUDEmit("qfight", { on = fight })
    end
end, "Quest_HUD")

-- 3D marker of the tutorial: the server picks the target (sv_quests.lua: legal workbenches only,
-- rocks that are there...) and sends its position in NW2Vector "jb_qmarker".
JailBreak.AddHook("HUDPaint", function(self)
    local ply = LocalPlayer()
    if not IsValid(ply) or not HUDVisible() then return end
    local label = ply:GetNW2String("jb_qmarker_label", "")
    if label == "" then return end
    local pos = ply:GetNW2Vector("jb_qmarker", vector_origin)
    local sc = pos:ToScreen()
    if not sc.visible then return end
    local x, y = math.Clamp(sc.x, 40, ScrW() - 40), math.Clamp(sc.y, 40, ScrH() - 40)
    local s = math.max(7, ScrH() * 0.009)
    local col = self:ThemeColor("warning")
    local shadow = Color(0, 0, 0, 160)

    -- diamond outline (two passes: shadow then color)
    for pass = 1, 2 do
        local c, o = pass == 1 and shadow or col, pass == 1 and 1 or 0
        surface.SetDrawColor(c)
        for w = 0, 2 do
            local r = s - w
            surface.DrawLine(x + o, y - r + o, x + r + o, y + o)
            surface.DrawLine(x + r + o, y + o, x + o, y + r + o)
            surface.DrawLine(x + o, y + r + o, x - r + o, y + o)
            surface.DrawLine(x - r + o, y + o, x + o, y - r + o)
        end
    end
    local dist = math.floor(pos:Distance(ply:GetPos()) * 0.019) -- units to meters
    draw.SimpleTextOutlined(label .. " · " .. dist .. " m", "JailBreak:QuestMarker", x, y + s + 4, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, shadow)
end, "Quest_Marker")

surface.CreateFont("JailBreak:QuestMarker", { font = "Barlow Condensed", size = math.max(16, math.floor(ScrH() * 0.019)), weight = 700, extended = true })

-- Reload by hand: jb_quests_reload (journal) — the tracker comes back with jb_hud_reload
concommand.Add("jb_quests_reload", function()
    if IsValid(journal) then JailBreak:OpenQuestJournal() end
    PushHUD(true)
end)

