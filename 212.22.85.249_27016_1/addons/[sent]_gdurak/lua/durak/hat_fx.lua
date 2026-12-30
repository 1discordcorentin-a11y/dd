-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/hat_fx.lua
durak = durak or {}

durak.HatGrow = 0.25
durak.HatHold = 1
durak.HatFly = 0.5
durak.HatAvatarSize = 64
durak.HatLiftIcon = 0.6
durak.HatLiftAvatar = 0.8

local hatMat = Material("avatars/idiot.png", "noclamp smooth")

local anim = {}
local settled = {}
local processed = {}

local function easeOut(t)
    t = math.Clamp(t, 0, 1)
    return 1 - (1 - t) ^ 3
end

local function trigger(tbl, seat)
    local mine = tbl:GetNWEntity("Seat" .. seat, NULL) == LocalPlayer()

    anim[tbl] = {
        seat = seat,
        mine = mine,
        start = CurTime(),
        half = math.min(ScrW(), ScrH()) * 0.5,
    }
    settled[tbl] = nil

    surface.PlaySound("durak/fail.wav")
end

hook.Add("Think", "durak_hat_watch", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) or not tbl.result then return end

    if processed[tbl] == tbl.result.at then return end
    processed[tbl] = tbl.result.at

    if tbl.result.kind ~= "draw" then
        trigger(tbl, tbl.result.seat)
    end
end)

local function target(tbl, seat, mine)
    if mine then
        local x, y, hov = durak.EmoteIconScreen()
        if not x then return nil end
        return x, y - durak.EmoteIconSize * durak.HatLiftIcon, durak.EmoteIconSize, hov
    end

    local x, y = durak.SeatScreen(tbl, seat)
    if not x then return nil end
    return x, y - durak.HatAvatarSize * durak.HatLiftAvatar, durak.HatAvatarSize, false
end

local function drawHat(x, y, size)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(hatMat)
    surface.DrawTexturedRect(x - size / 2, y - size / 2, size, size)
end

durak.HatZPos = 500

local hatPanel

local function paintHat(w, h)
    for tbl, a in pairs(anim) do
        if not IsValid(tbl) then
            anim[tbl] = nil
        else
            local age = CurTime() - a.start
            local cx, cy = ScrW() / 2, ScrH() / 2

            if age < durak.HatGrow then
                drawHat(cx, cy, a.half * easeOut(age / durak.HatGrow))
            elseif age < durak.HatGrow + durak.HatHold then
                drawHat(cx, cy, a.half)
            elseif age < durak.HatGrow + durak.HatHold + durak.HatFly then
                local tx, ty, tsize = target(tbl, a.seat, a.mine)

                if tx then
                    local t = easeOut((age - durak.HatGrow - durak.HatHold) / durak.HatFly)
                    drawHat(Lerp(t, cx, tx), Lerp(t, cy, ty), Lerp(t, a.half, tsize))
                end
            else
                anim[tbl] = nil
                settled[tbl] = { seat = a.seat, mine = a.mine }
            end
        end
    end

    for tbl, s in pairs(settled) do
        if not IsValid(tbl) then
            settled[tbl] = nil
        elseif s.mine and durak.MyTable() ~= tbl then
            settled[tbl] = nil
        elseif not s.mine and not IsValid(tbl:GetNWEntity("Seat" .. s.seat, NULL)) then
            settled[tbl] = nil
        else
            local tx, ty, tsize, hov = target(tbl, s.seat, s.mine)

            if tx then
                if hov then tsize = tsize - durak.EmoteIconShrink end
                drawHat(tx, ty, tsize)
            end
        end
    end
end

local function ensureHatPanel()
    if IsValid(hatPanel) then return end

    hatPanel = vgui.Create("Panel")
    hatPanel:SetZPos(durak.HatZPos)
    hatPanel:SetMouseInputEnabled(false)
    hatPanel:SetKeyboardInputEnabled(false)
    hatPanel.Paint = function(self, w, h) paintHat(w, h) end
end

hook.Add("Think", "durak_hat_fx", function()
    ensureHatPanel()
    hatPanel:SetSize(ScrW(), ScrH())
    hatPanel:SetPos(0, 0)
end)

hook.Add("EntityRemoved", "durak_hat_fx", function(ent)
    anim[ent] = nil
    settled[ent] = nil
    processed[ent] = nil
end)

