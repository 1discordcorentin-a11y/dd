-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/vote/cl_vote.lua
-- Vote window: our frame (HTML, cl_vote_markup.lua) with the page of Top-Serveurs inside, untouched.
-- The coins are given by the server only, after it asked the site (sv_vote.lua).
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)

local ACT_CLOSE, ACT_CLAIM, ACT_AUTO = 0, 1, 2 -- same numbers in sv_vote.lua
local AUTO_MAX = 3 -- checks sent by themselves per opening, when their page changes after a vote
local window, frame, ready, state

local function Send(act)
    net.Start("JailBreak:Vote_Act")
    net.WriteUInt(act, 2)
    net.SendToServer()
end

local function Push()
    if not ready or not IsValid(frame) or not state then return end
    JailBreak.UI:Push(frame, "vote", state)
end

function JailBreak:CloseVote()
    if IsValid(window) then
        window:Remove()
        Send(ACT_CLOSE)
    end
    window, frame, ready, state = nil, nil, false, nil
end

local function Open()
    JailBreak:CloseVote()
    local V = JailBreak.Vote
    local w, h = math.floor(ScrW() * .88), math.floor(ScrH() * .88)

    window = vgui.Create("EditablePanel")
    JailBreak.UI:Track("vote", window, function() JailBreak:CloseVote() end)
    window:SetSize(w, h)
    window:Center()
    window:MakePopup() -- keyboard too: the vote form has a text field

    frame = vgui.Create("DHTML", window)
    frame:Dock(FILL)
    frame:SetAllowLua(false)
    frame.OnDocumentReady = function(s)
        s:AddFunction("jb", "close", function() timer.Simple(0, function() JailBreak:CloseVote() end) end)
        s:AddFunction("jb", "claim", function() Send(ACT_CLAIM) end)
        s:AddFunction("jb", "copy", function() SetClipboardText(LocalPlayer():SteamID64() or "") end)
        s:AddFunction("jb", "steam", function() gui.OpenURL(V:UrlOf(LocalPlayer():SteamID64())) end)
        ready = true
        Push()
    end
    local m = JailBreak.VoteMarkup
    frame:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))

    -- Their page is a CHILD of our frame, never its neighbour: two neighbours swap places when one is clicked, and our
    -- frame then covered the site (bug seen by the user 2026-12-24). A child is always drawn over its parent.
    -- Same rectangle as #site in the CSS. It gets no Lua function and nothing is written in it.
    local site = vgui.Create("DHTML", frame)
    site:SetPos(math.floor(w * .27), math.floor(h * .10))
    site:SetSize(math.floor(w * .72), math.floor(h * .88))
    site:SetAllowLua(false)
    local loads = 0
    site.OnDocumentReady = function()
        loads = loads + 1
        if loads == 1 or loads > AUTO_MAX + 1 then return end
        timer.Create("JailBreak:Vote_Auto", 2, 1, function() if IsValid(site) then Send(ACT_AUTO) end end)
    end
    site:OpenURL(V:UrlOf(LocalPlayer():SteamID64()))
end

net.Receive("JailBreak:Vote_Open", function()
    net.ReadEntity()
    Open()
end)

net.Receive("JailBreak:Vote_State", function()
    local s = util.JSONToTable(net.ReadString())
    if not s or not IsValid(window) then return end
    s.reward = JailBreak.Vote.Reward
    s.sid = LocalPlayer():SteamID64() or ""
    state = s
    Push()
    state.msg, state.ok = nil, nil -- an answer is shown once
    if s.ok == false then surface.PlaySound("buttons/button10.wav") end
end)

-- Escape closes the window instead of opening the game menu. E does not close it: the player types in the form.
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(window) then self:CloseVote() return false end
end, "Vote_Escape")
JailBreak.AddHook("OnScreenSizeChanged", function(self) self:CloseVote() end, "Vote_Resize")

-- Hit or dead: close, the player must see what happens
local last = 0
timer.Create("JailBreak:Vote_Safety", 0.2, 0, function()
    if not IsValid(window) then last = 0 return end
    local ply = LocalPlayer()
    local total = ply:Health() + ply:Armor()
    if total < last then JailBreak:CloseVote() end
    last = total
end)

