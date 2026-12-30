-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/turn_sound.lua
durak = durak or {}

durak.TurnWarnTime = 4

local warnedFor
local snd

local function stopSnd()
    if snd then snd:Stop() end
end

hook.Add("Think", "durak_turn_sound", function()
    local tbl = durak.MyTable()
    local r = IsValid(tbl) and tbl.state.phase == "playing" and tbl.round
    local current = r and durak.CurrentSeat(r)
    local myTurn = r and r.sub == "attack" and current and tbl:GetNWEntity("Seat" .. current, NULL) == LocalPlayer()

    if not myTurn then
        stopSnd()
        warnedFor = nil
        return
    end

    local left = (r.deadline or 0) - CurTime()
    if left <= 0 or left > durak.TurnWarnTime then return end
    if warnedFor == r.deadline then return end

    warnedFor = r.deadline
    stopSnd()
    snd = CreateSound(LocalPlayer(), "durak/time.wav")
    snd:Play()
end)

