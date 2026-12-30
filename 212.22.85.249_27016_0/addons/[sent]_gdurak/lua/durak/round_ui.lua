-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/round_ui.lua
durak = durak or {}

surface.CreateFont("DurakBigBtn", { font = "Roboto", size = 30, weight = 900 })
surface.CreateFont("DurakResult", { font = "Roboto", size = 46, weight = 900 })

local btn
local pending = false

local function ensure()
    if IsValid(btn) then return end

    btn = vgui.Create("DButton")
    btn:SetSize(240, 74)
    btn:SetFont("DurakBigBtn")

    btn.DoClick = function()
        local tbl = durak.MyTable()
        if not IsValid(tbl) then return end

        net.Start(pending and "durak_take" or "durak_pass")
        net.WriteEntity(tbl)
        net.SendToServer()
    end
end

hook.Add("Think", "durak_round_ui", function()
    local tbl = durak.MyTable()
    local seat = durak.MySeat()

    if not IsValid(tbl) or not tbl.round or tbl.state.phase ~= "playing" then
        if IsValid(btn) then btn:SetVisible(false) end
        return
    end

    local r = tbl.round
    local action = durak.SeatAction(r, seat)
    local show = action ~= nil
    pending = action == "take"

    ensure()
    btn:SetVisible(show)

    if show then
        local diff = (r.deadline or 0) - CurTime()
        local left = diff > 0 and math.ceil(diff) or 0
        btn:SetText((pending and "Take" or "Pass") .. " (" .. left .. ")")
        btn:SetPos(24, ScrH() - durak.BarH - 96)
    end
end)

local function seatName(tbl, seat)
    local ply = tbl:GetNWEntity("Seat" .. seat, NULL)
    return IsValid(ply) and ply:Nick() or ("Seat " .. seat)
end

hook.Add("HUDPaint", "durak_round_status", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) then return end

    if tbl.result and CurTime() - tbl.result.at < durak.RoundEndDelay then
        local text

        if tbl.result.kind == "draw" then
            text = "Draw"
        else
            text = seatName(tbl, tbl.result.seat) .. " is the Fool"
        end

        draw.SimpleTextOutlined(text, "DurakResult", ScrW() / 2, ScrH() / 2 - 120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black)
    end
end)

