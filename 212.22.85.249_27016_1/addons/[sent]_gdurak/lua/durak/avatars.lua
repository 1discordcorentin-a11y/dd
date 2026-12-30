-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/avatars.lua
local cache = {}
local fetched = {}
local shown = {}

local function panel(ply)
    if IsValid(cache[ply]) then return cache[ply] end

    local holder = vgui.Create("DPanel")
    holder:SetSize(64, 64)
    holder:SetVisible(false)
    holder.Paint = function() end

    local avatar = vgui.Create("AvatarImage", holder)
    avatar:SetSize(64, 64)
    avatar:SetPos(0, 0)
    avatar:SetMouseInputEnabled(false)

    holder.Avatar = avatar
    cache[ply] = holder

    return holder
end

local function fetch(ply)
    if not IsValid(ply) or fetched[ply] then return end
    fetched[ply] = true

    local holder = panel(ply)
    if IsValid(holder.Avatar) then holder.Avatar:SetPlayer(ply, 64) end
end

hook.Add("EntityRemoved", "durak_avatars", function(ent)
    if not ent:IsPlayer() then return end

    if IsValid(cache[ent]) then cache[ent]:Remove() end
    cache[ent] = nil
    fetched[ent] = nil
    shown[ent] = nil
end)

net.Receive("durak_avatar_precache", function()
    local tbl = net.ReadEntity()
    local count = net.ReadUInt(8)

    for _ = 1, count do
        fetch(net.ReadEntity())
    end

    timer.Simple(durak.AvatarPrecacheDelay, function()
        if not IsValid(tbl) then return end
        net.Start("durak_avatar_ready")
        net.WriteEntity(tbl)
        net.SendToServer()
    end)
end)

net.Receive("durak_avatar_incoming", function()
    fetch(net.ReadEntity())
end)

local function anchor(tbl, i)
    return durak.SeatScreen(tbl, i)
end

local function hide(seated)
    if IsValid(cache[seated]) then cache[seated]:SetVisible(false) end
    shown[seated] = nil
end

local kindColor = {
    defend = Color(40, 200, 90, 255),
    attack = Color(220, 40, 40, 255),
}

local barW, barH = 56, 5
local barFrom = Color(90, 190, 255)
local barTo = Color(220, 40, 40)
local barState = {}

local function timerFrac(tbl, deadline)
    local st = barState[tbl]

    if not st or st.deadline ~= deadline then
        st = { deadline = deadline, start = CurTime() }
        barState[tbl] = st
    end

    local span = st.deadline - st.start
    if span <= 0 then return 1 end

    return math.Clamp((CurTime() - st.start) / span, 0, 1)
end

local function drawTimerBar(tbl, x, y, deadline)
    local frac = timerFrac(tbl, deadline)
    local by = y + 40

    surface.SetDrawColor(0, 0, 0, 160)
    surface.DrawRect(x - barW / 2, by, barW, barH)

    local col = Color(
        Lerp(frac, barFrom.r, barTo.r),
        Lerp(frac, barFrom.g, barTo.g),
        Lerp(frac, barFrom.b, barTo.b)
    )

    surface.SetDrawColor(col)
    surface.DrawRect(x - barW / 2, by, barW * (1 - frac), barH)
end

hook.Add("EntityRemoved", "durak_avatars_timer", function(ent)
    barState[ent] = nil
end)

hook.Add("Think", "durak_avatars", function()
    local ply = LocalPlayer()
    local tbl = durak.MyTable()
    local visible = {}

    if IsValid(tbl) then
        for i = 1, durak.Seats do
            local seated = tbl:GetNWEntity("Seat" .. i, NULL)

            if IsValid(seated) and seated ~= ply then
                local x, y = anchor(tbl, i)

                if x then
                    fetch(seated)
                    local img = panel(seated)
                    img:SetPos(x - 32, y - 32)
                    img:SetVisible(true)
                    shown[seated] = true
                    visible[seated] = true
                end
            end
        end
    end

    for seated in pairs(shown) do
        if not visible[seated] then hide(seated) end
    end
end)

hook.Add("HUDPaint", "durak_avatars", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) then return end

    local r = tbl.state.phase == "playing" and tbl.round
    if not r or (r.sub ~= "attack" and r.sub ~= "postTake") then return end

    for seat, kind in pairs(durak.ActingSeats(r)) do
        local seated = tbl:GetNWEntity("Seat" .. seat, NULL)
        if IsValid(seated) and shown[seated] then
            local x, y = anchor(tbl, seat)
            if x then
                surface.SetDrawColor(kindColor[kind])
                surface.DrawRect(x - 36, y - 36, 72, 72)
            end
        end
    end
end)

hook.Add("PostRenderVGUI", "durak_avatars", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) then return end

    local r = tbl.state.phase == "playing" and tbl.round
    if not r or (r.sub ~= "attack" and r.sub ~= "postTake") then return end

    local current = durak.CurrentSeat(r)

    for i = 1, durak.Seats do
        local seated = tbl:GetNWEntity("Seat" .. i, NULL)
        if IsValid(seated) and shown[seated] and i == current then
            local x, y = anchor(tbl, i)
            if x then
                drawTimerBar(tbl, x, y, r.deadline)
            end
        end
    end
end)

