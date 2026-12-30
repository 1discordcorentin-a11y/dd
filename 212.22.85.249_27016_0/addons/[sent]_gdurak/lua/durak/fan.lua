-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/fan.lua
local rankOrder = {}
for i, r in ipairs(durak.RANKS) do rankOrder[r] = i end

local function bySuitRank(a, b)
    if a.suit ~= b.suit then return a.suit < b.suit end
    return rankOrder[a.rank] < rankOrder[b.rank]
end

local function sortHand(hand, trump)
    local plain, trumps = {}, {}

    for _, c in ipairs(hand) do
        if c.suit == trump then
            trumps[#trumps + 1] = c
        else
            plain[#plain + 1] = c
        end
    end

    table.sort(plain, bySuitRank)
    table.sort(trumps, bySuitRank)

    local out = {}
    for _, c in ipairs(plain) do out[#out + 1] = c end
    for _, c in ipairs(trumps) do out[#out + 1] = c end

    return out, #plain
end

local cardW, cardH = 132, 184
local overlap = 68
local trumpGap = 58
local liftMax = 26
local angleStep = 3
local offscreen = 46

local rects = {}
local turnShift = 0
local turnShiftUp = -22
local turnShiftDown = 20
local turnShiftSpeed = 8

function durak.HandRects()
    return rects
end

hook.Add("HUDPaint", "durak_fan", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) or tbl.state.phase ~= "playing" then
        rects = {}
        return
    end

    local hand = durak.MyHand()
    local n = #hand
    rects = {}
    if n == 0 then return end

    local seat = durak.MySeat()
    local active = tbl.round and seat and durak.CanAct(tbl, seat)
    local target = active and turnShiftUp or turnShiftDown
    turnShift = Lerp(FrameTime() * turnShiftSpeed, turnShift, target)

    local sorted, plainCount = sortHand(hand, tbl.state.trumpSuit)
    local hasGap = plainCount > 0 and plainCount < n

    local width = (n - 1) * overlap + (hasGap and trumpGap or 0)
    local x = ScrW() / 2 - width / 2
    local baseY = ScrH() - cardH / 2 + offscreen + turnShift
    local mid = (n + 1) / 2

    for i, c in ipairs(sorted) do
        if hasGap and i == plainCount + 1 then x = x + trumpGap end

        local off = i - mid
        local ang = off * angleStep
        local lift = liftMax - math.abs(off) * (liftMax / mid)
        local dragged = durak.DragCard()
        local isSel = durak.IsSelected(c)

        if isSel then lift = lift + 22 end

        if not (dragged and durak.SameCard(dragged, c)) then
            local mat = durak.Mat(c.suit, c.rank)
            if mat and not mat:IsError() then
                if active then
                    surface.SetDrawColor(255, 255, 255, 255)
                else
                    surface.SetDrawColor(205, 205, 205, 255)
                end
                surface.SetMaterial(mat)
                surface.DrawTexturedRectRotated(x, baseY - lift, cardW, cardH, ang)

                if isSel then
                    surface.SetDrawColor(255, 220, 90, 220)
                    surface.DrawOutlinedRect(x - cardW / 2, (baseY - lift) - cardH / 2, cardW, cardH, 3)
                end
            end

            rects[#rects + 1] = {
                x = x - cardW / 2,
                y = (baseY - lift) - cardH / 2,
                w = cardW,
                h = cardH,
                card = c,
            }
        end

        x = x + overlap
    end
end)

