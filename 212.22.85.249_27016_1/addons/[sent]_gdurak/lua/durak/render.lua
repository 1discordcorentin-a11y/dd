-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/render.lua
durak = durak or {}

local mats = {}
local backMat

function durak.RowOf(tbl, y)
    return math.Round(y / tbl.RowStep)
end

function durak.RowShiftState(tbl)
    local maxRow = 0
    for _, c in ipairs(tbl.state.cards) do
        maxRow = math.max(maxRow, durak.RowOf(tbl, c.y))
    end

    local target = maxRow > 0 and tbl.RowShift or 0

    if tbl.rowShiftTarget ~= target then
        tbl.rowShiftFrom = tbl.rowShiftCur or 0
        tbl.rowShiftTarget = target
        tbl.rowShiftStart = CurTime()
    end

    local frac = math.Clamp((CurTime() - (tbl.rowShiftStart or 0)) / tbl.RowShiftDur, 0, 1)
    tbl.rowShiftCur = Lerp(math.ease.OutSine(frac), tbl.rowShiftFrom or 0, tbl.rowShiftTarget)

    return tbl.rowShiftCur, maxRow
end

function durak.ShiftedY(tbl, y)
    local shift, maxRow = durak.RowShiftState(tbl)
    if durak.RowOf(tbl, y) < maxRow then return y - shift end
    return y
end

function durak.Mat(suit, rank)
    local key = suit .. rank
    if not mats[key] then
        mats[key] = Material(durak.Path(suit, rank), "noclamp smooth")
    end
    return mats[key]
end

function durak.Back()
    backMat = backMat or Material(durak.BackPath(), "noclamp smooth")
    return backMat
end

local function drawMat(mat, pos, ang, w, h)
    if not mat or mat:IsError() then return end

    cam.Start3D2D(pos, ang, 0.1)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(-w * 5, -h * 5, w * 10, h * 10)
    cam.End3D2D()
end

function durak.Draw(pos, ang, suit, rank, w, h)
    drawMat(durak.Mat(suit, rank), pos, ang, w, h)
end

function durak.DrawBack(pos, ang, w, h)
    drawMat(durak.Back(), pos, ang, w, h)
end

function durak.DrawFlights(tbl, pos, ang, top)
    for _, f in ipairs(durak.Flights()) do
        if f.tbl == tbl then
            local frac = math.Clamp((CurTime() - f.start) / f.dur, 0, 1)
            local eased = math.ease.OutSine(frac)

            local from = tbl:DeckPos(pos, ang, top)
            local to, toAng = tbl:HandPos(pos, ang, top, f.seat)

            local point = LerpVector(eased, from, to)
            point = point + ang:Up() * (math.sin(frac * math.pi) * tbl.FlightArc)

            local rot = LerpAngle(eased, Angle(0, ang.y, 0), toAng)

            durak.DrawBack(point, rot, tbl.CardW, tbl.CardH)
        end
    end
end

function durak.DrawThrows(tbl, pos, ang, top)
    for _, t in ipairs(durak.Throws()) do
        if t.tbl == tbl then
            local frac = math.Clamp((CurTime() - t.start) / t.dur, 0, 1)
            local eased = math.ease.OutSine(frac)

            local from = tbl:HandPos(pos, ang, top, t.seat)
            local to = pos + ang:Forward() * t.x + ang:Right() * durak.ShiftedY(tbl, t.y) + ang:Up() * (top + tbl.Lift + tbl.Step)

            local point = LerpVector(eased, from, to)
            point = point + ang:Up() * (math.sin(frac * math.pi) * tbl.ThrowArc)

            local rot = Lerp(eased, 0, t.rot)

            durak.Draw(point, Angle(0, ang.y + rot, 0), t.suit, t.rank, tbl.CardW, tbl.CardH)
        end
    end
end

function durak.DrawTakes(tbl, pos, ang, top)
    for _, t in ipairs(durak.Takes()) do
        if t.tbl == tbl then
            local frac = math.Clamp((CurTime() - t.start) / t.dur, 0, 1)
            local eased = math.ease.InSine(frac)

            local from = pos + ang:Forward() * t.x + ang:Right() * durak.ShiftedY(tbl, t.y) + ang:Up() * (top + tbl.Lift + tbl.Step)
            local to = tbl:HandPos(pos, ang, top, t.seat)

            local point = LerpVector(eased, from, to)
            point = point + ang:Up() * (math.sin(frac * math.pi) * tbl.TakeArc)

            local yaw = durak.SeatAngle(ang, t.seat)

            durak.DrawBack(point, Angle(0, yaw + 180, 0), tbl.CardW, tbl.CardH)
        end
    end
end

function durak.DrawBito(tbl, pos, ang, top)
    for _, b in ipairs(durak.Bitos()) do
        if b.tbl == tbl then
            local frac = math.Clamp((CurTime() - b.start) / b.dur, 0, 1)
            local stackFrac = math.Clamp(frac / tbl.BitoStackFrac, 0, 1)
            local slideFrac = math.Clamp((frac - tbl.BitoStackFrac) / (1 - tbl.BitoStackFrac), 0, 1)

            local z = ang:Up() * (top + tbl.Lift + tbl.Step)
            local from = pos + ang:Forward() * b.x + ang:Right() * durak.ShiftedY(tbl, b.y) + z
            local stack = pos + ang:Right() * b.jx + ang:Forward() * b.jy + z
            local corner = tbl:DiscardPos(pos, ang, top)

            local point

            if frac < tbl.BitoStackFrac then
                point = LerpVector(math.ease.OutQuad(stackFrac), from, stack)
            else
                point = LerpVector(math.ease.InQuad(slideFrac), stack, corner)
            end

            local rot = Lerp(math.ease.OutQuad(stackFrac), b.rot, b.rot + b.jrot)

            durak.Draw(point, Angle(0, ang.y + rot, 0), b.suit, b.rank, tbl.CardW, tbl.CardH)
        end
    end
end

function durak.DrawDeck(pos, w, h, left)
    local mat = durak.Back()
    if not mat or mat:IsError() then return end

    local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 0)

    cam.Start3D2D(pos, ang, 0.1)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(-w * 5, -h * 5, w * 10, h * 10)
        surface.SetFont("DermaLarge")
        local tw, th = surface.GetTextSize(tostring(left))
        surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawRect(-tw / 2 - 6, -th / 2 - 4, tw + 12, th + 8)
        draw.SimpleText(tostring(left), "DermaLarge", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

