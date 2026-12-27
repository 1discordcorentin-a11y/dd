-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/roundcontroller/cl_round_summary.lua
-- End of round board (HTML, see cl_round_summary_markup.lua). Shown full screen for a few seconds
-- when the server sends JailBreak:RoundSummary, removed when the next round starts.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready
local preview = false -- opened by jb_fireworks_test, in the middle of a round

local function Close()
    if IsValid(panel) then panel:Remove() end
    panel, ready, preview = nil, false, false
    if JailBreak.Fireworks then JailBreak.Fireworks:Stop() end
end

-- Coins earned this round (coins/cl_coins.lua). They can arrive before or after the board.
function JailBreak:PushRoundCoins()
    local r = self.CoinsRoundResult
    if ready and IsValid(panel) and r and RealTime() - r.at < 20 then self.UI:Push(panel, "coins", r) end
end

local function Open(data)
    Close()
    data.me = LocalPlayer():UserID()
    preview = data.preview == true

    -- Fireworks in the sky (cl_fireworks.lua). data.solo: seconds before the board covers the view
    local fireworks = data.fireworks
    data.fireworks = nil -- the page does not need the rockets
    if fireworks and JailBreak.Fireworks and JailBreak.Fireworks:Enabled() then
        data.solo = fireworks.solo
        JailBreak.Fireworks:Start(fireworks)
    end

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("summary", panel, Close)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:ParentToHUD()
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel:SetAllowLua(false)
    local p = panel
    panel.OnDocumentReady = function()
        JailBreak.UI:Push(p, "summary", data)
        ready = true
        JailBreak:PushRoundCoins()
    end

    local m = JailBreak.RoundSummaryMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))

    timer.Create("JailBreak:RoundSummary", (data.showFor or 10) + 0.5, 1, Close)
end

net.Receive("JailBreak:RoundSummary", function()
    local data = util.JSONToTable(net.ReadString())
    if data then Open(data) end
end)

-- Next round started: the board goes away even if its timer is not over
JailBreak.AddHook("Think", function()
    if IsValid(panel) and not preview and JailBreak.Round and JailBreak.Round.active then Close() end
end, "RoundSummary_CloseOnStart")

concommand.Add("jb_summary_close", Close)

