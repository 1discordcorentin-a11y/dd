-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/giveup.lua
durak = durak or {}

local btn
local confirming = false

local function sendGiveUp(tbl)
    net.Start("durak_give_up")
    net.WriteEntity(tbl)
    net.SendToServer()
end

local function confirm(tbl)
    if confirming then return end
    confirming = true

    local frame = Derma_Query(
        "Are you sure you want to give up?",
        "Give up",
        "Yes", function() confirming = false; sendGiveUp(tbl) end,
        "No", function() confirming = false end
    )

    if IsValid(frame) then
        frame.OnClose = function() confirming = false end
    end
end

local function ensure()
    if IsValid(btn) then return end

    btn = vgui.Create("DButton")
    btn:SetText("Give up")
    btn:SetPos(10, 10)
    btn:SetSize(80, 30)

    btn.DoClick = function()
        local tbl = durak.MyTable()
        if IsValid(tbl) then confirm(tbl) end
    end
end

hook.Add("Think", "durak_giveup_ui", function()
    local tbl = durak.MyTable()
    local show = IsValid(tbl) and tbl.state.phase == "playing" and tbl.round ~= nil and tbl.round.sub ~= "roundend"

    ensure()
    btn:SetVisible(show)
end)

