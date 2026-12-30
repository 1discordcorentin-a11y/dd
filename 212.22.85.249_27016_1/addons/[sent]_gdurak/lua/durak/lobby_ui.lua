-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/lobby_ui.lua
local btn
local shown = false

local function label(tbl)
    return "Start " .. tbl.state.votes .. "/" .. tbl.state.needed
end

local function ensure()
    if IsValid(btn) then return end

    btn = vgui.Create("DButton")
    btn:SetSize(160, 36)

    btn.DoClick = function()
        local tbl = durak.MyTable()
        if not IsValid(tbl) then return end

        net.Start("durak_vote_start")
        net.WriteEntity(tbl)
        net.SendToServer()
    end
end

local function reposition()
    local x, y, w, h = durak.Bar()
    btn:SetPos(x + w / 2 - btn:GetWide() / 2, y + h / 2 - btn:GetTall() / 2)
end

local function setBtn(state)
    if state == shown then return end
    shown = state

    if state then
        ensure()
        btn:SetVisible(true)
    elseif IsValid(btn) then
        btn:SetVisible(false)
    end
end

hook.Add("Think", "durak_lobby_ui", function()
    local tbl = durak.MyTable()
    local active = IsValid(tbl) and tbl.state.phase ~= "playing" and tbl.state.needed > 0

    setBtn(active)
    if not active then return end

    btn:SetText(label(tbl))
    reposition()
end)

hook.Add("HUDPaint", "durak_lobby_ui", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) or tbl.state.phase ~= "countdown" then return end

    local left = math.ceil(tbl.state.countdownEnd - CurTime())
    if left < 1 then return end

    draw.SimpleTextOutlined(left, "DurakCounter", ScrW() / 2, ScrH() / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black)
end)

