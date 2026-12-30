-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/drag.lua
durak = durak or {}

local heldCard
local mx, my = 0, 0
local wasDown = false
local downX, downY = 0, 0
local dragging = false
local dragThreshold = 6

local selected = {}
local selectedCount = 0

local dropRadiusMin, dropRadiusMax = 130, 280
local handClearance = 164 + 30
local cardW, cardH = 132, 184

local function dropRadius()
    local free = ScrH() / 2 - handClearance
    return math.Clamp(free, dropRadiusMin, dropRadiusMax)
end

function durak.CanAttack(tbl, seat)
    if not IsValid(tbl) then return false end
    local r = tbl.round

    if r and r.sub == "postTake" then
        return durak.PostTakeCanThrow(r, seat)
    end

    return durak.RoundCanAttack(r, seat)
end

function durak.CanDefend(tbl, seat)
    local r = tbl.round
    if not r or r.sub ~= "attack" or r.defender ~= seat then return false end

    for _, pair in ipairs(r.table) do
        if not pair.d then return true end
    end

    return false
end

function durak.CanAct(tbl, seat)
    return durak.CanAttack(tbl, seat) or durak.CanDefend(tbl, seat)
end

local canAttack = durak.CanAttack
local canDefend = durak.CanDefend
local canAct = durak.CanAct

local function cardKey(c)
    return c.suit .. c.rank
end

local function countSelected()
    local n = 0
    for _ in pairs(selected) do n = n + 1 end
    return n
end

local function clearSelection()
    selected = {}
    selectedCount = 0
end

function durak.DragCard()
    return dragging and heldCard or nil
end

function durak.IsSelected(card)
    return selected[cardKey(card)] ~= nil
end

local function tableRanks(tbl)
    local set = {}
    for _, pair in ipairs(tbl.round.table) do
        set[pair.a.rank] = true
        if pair.d then set[pair.d.rank] = true end
    end
    return set
end

local function canSelect(tbl, card)
    if selectedCount > 0 then
        for _, c in pairs(selected) do
            return c.rank == card.rank
        end
    end

    local r = tbl.round
    if r and #r.table > 0 then
        return tableRanks(tbl)[card.rank] == true
    end

    return true
end

local function toggleSelect(tbl, card)
    local key = cardKey(card)

    if selected[key] then
        selected[key] = nil
        selectedCount = selectedCount - 1
        return
    end

    if not canSelect(tbl, card) then return end

    selected[key] = card
    selectedCount = selectedCount + 1
end

local function sendAttack(tbl, card)
    local key = cardKey(card)
    local batch = { [key] = card }
    local leftover = {}

    for k, c in pairs(selected) do
        if k ~= key then
            if c.rank == card.rank then
                batch[k] = c
            else
                leftover[k] = c
            end
        end
    end

    local cards = {}
    for _, c in pairs(batch) do cards[#cards + 1] = c end

    net.Start("durak_play_attack")
    net.WriteEntity(tbl)
    net.WriteUInt(#cards, 8)

    for _, c in ipairs(cards) do
        net.WriteString(c.suit)
        net.WriteString(c.rank)
    end

    net.SendToServer()

    selected = leftover
    selectedCount = countSelected()
end

local function sendDefend(tbl, card)
    net.Start("durak_play_defend")
    net.WriteEntity(tbl)
    net.WriteString(card.suit)
    net.WriteString(card.rank)
    net.SendToServer()
end

local lastCanAttack = false

hook.Add("Think", "durak_drag", function()
    local down = input.IsMouseDown(MOUSE_LEFT)
    local tbl = durak.MyTable()
    local seat = durak.MySeat()

    mx, my = gui.MouseX(), gui.MouseY()

    local can = IsValid(tbl) and canAttack(tbl, seat)
    if not can and lastCanAttack then clearSelection() end
    lastCanAttack = can

    if heldCard and (not IsValid(tbl) or not canAct(tbl, seat)) then
        heldCard = nil
        dragging = false
    end

    if down and not wasDown and not heldCard then
        if IsValid(tbl) and canAct(tbl, seat) then
            local rects = durak.HandRects()

            for i = #rects, 1, -1 do
                local rc = rects[i]
                if mx >= rc.x and mx <= rc.x + rc.w and my >= rc.y and my <= rc.y + rc.h then
                    heldCard = rc.card
                    downX, downY = mx, my
                    dragging = false
                    break
                end
            end
        end
    elseif down and heldCard and not dragging then
        if math.abs(mx - downX) > dragThreshold or math.abs(my - downY) > dragThreshold then
            dragging = true
        end
    elseif not down and wasDown and heldCard then
        if dragging then
            if IsValid(tbl) then
                if durak.CanTransfer(tbl, seat) and durak.TransferZoneHit(tbl, mx, my) then
                    durak.SendTransfer(tbl, heldCard)
                else
                    local cx, cy = ScrW() / 2, ScrH() / 2
                    local dist = math.sqrt((mx - cx) ^ 2 + (my - cy) ^ 2)

                    if dist <= dropRadius() then
                        if canDefend(tbl, seat) then
                            sendDefend(tbl, heldCard)
                        elseif canAttack(tbl, seat) then
                            sendAttack(tbl, heldCard)
                        end
                    end
                end
            end
        elseif IsValid(tbl) and canAttack(tbl, seat) then
            toggleSelect(tbl, heldCard)
        end

        heldCard = nil
        dragging = false
    end

    wasDown = down
end)

hook.Add("HUDPaint", "durak_drag_draw", function()
    if not dragging or not heldCard then return end

    local tbl = durak.MyTable()
    local seat = durak.MySeat()

    local onTransfer = IsValid(tbl) and durak.CanTransfer(tbl, seat) and durak.TransferZoneHit(tbl, mx, my)

    local cx, cy = ScrW() / 2, ScrH() / 2
    local dist = math.sqrt((mx - cx) ^ 2 + (my - cy) ^ 2)
    local inZone = onTransfer or dist <= dropRadius()

    local mat = durak.Mat(heldCard.suit, heldCard.rank)
    if not mat or mat:IsError() then return end

    local scale = inZone and 1.1 or 1
    if onTransfer then
        surface.SetDrawColor(255, 255, 120, 255)
    else
        surface.SetDrawColor(255, 255, 255, 255)
    end
    surface.SetMaterial(mat)
    surface.DrawTexturedRectRotated(mx, my, cardW * scale, cardH * scale, 0)
end)

