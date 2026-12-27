-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/coins/cl_coins.lua
-- Coins on the client: HUD part (gifts running, announcements, gains), radio, kill sounds, meal effects.
-- The HTML lives in the HUD page (cl_coins_hud_markup.lua, added by hud/cl_hud.lua).
local cvMusic = CreateClientConVar("jb_music_volume", "0.5", true, false, "Volume de la radio de la prison (0 à 1)", 0, 1)
local cvKills = CreateClientConVar("jb_killsounds", "0.8", true, false, "Volume des sons de kill achetés (0 à 1)", 0, 1)

JailBreak.CoinsClient = JailBreak.CoinsClient or { list = {}, queued = 0, at = 0 } -- survives a Lua refresh
local CL = JailBreak.CoinsClient

local function Emit(event, data) if JailBreak.HUDEmit then JailBreak:HUDEmit(event, data) end end

-- Seconds left of a gift now (the server only sends the list when something changes)
local function Left(g) return g.paused and g.left or math.max(0, g.left - (RealTime() - CL.at)) end

function JailBreak:GiftsRunning()
    local out = {}
    for i, g in ipairs(CL.list) do out[i] = { id = g.id, name = g.name, by = g.by, left = Left(g), paused = g.paused, need = g.need, more = g.more, nx = g.nx } end
    return out, CL.queued
end

-- Radio ------------------------------------------------------------------------------------------
local function StopRadio()
    CL.radioFor = nil
    if IsValid(CL.radio) then CL.radio:Stop() end
    CL.radio = nil
end

local function Radio()
    local g
    for _, x in ipairs(CL.list) do if x.id == "radio" then g = x end end
    if not g or Left(g) <= 0 then return StopRadio() end
    local key = g.by .. g.opt
    if CL.radioFor == key then
        if IsValid(CL.radio) then
            -- quieter in the last 4 seconds, and silent while the player listens to an extract
            CL.radio:SetVolume(CL.preview and 0 or cvMusic:GetFloat() * math.Clamp(Left(g) / 4, 0, 1))
        end
        return
    end
    StopRadio()
    CL.radioFor = key
    local song = JailBreak.Coins.SongById[g.opt]
    if not song then return end
    sound.PlayFile("sound/" .. song.file, "noplay noblock", function(ch)
        if not IsValid(ch) then return end
        if CL.radioFor ~= key then ch:Stop() return end
        CL.radio = ch
        ch:SetVolume(cvMusic:GetFloat())
        local at = g.time - Left(g) -- joined in the middle: the song goes on from there
        if at > 2 and at < ch:GetLength() then ch:SetTime(at) end
        ch:Play()
    end)
end
timer.Create("JailBreak:Coins_Radio", 0.25, 0, Radio)

-- 12 second extract from the machine window
function JailBreak:SongPreview(id)
    if IsValid(CL.preview) then CL.preview:Stop() end
    CL.preview = nil
    timer.Remove("JailBreak:Coins_Preview")
    local song = id and self.Coins.SongById[id]
    if not song then return end
    CL.previewId = id
    sound.PlayFile("sound/" .. song.file, "noblock", function(ch)
        if not IsValid(ch) then return end
        if CL.previewId ~= id then ch:Stop() return end
        CL.preview = ch
        ch:SetVolume(cvMusic:GetFloat())
        timer.Create("JailBreak:Coins_Preview", 12, 1, function() JailBreak:SongPreview() end)
    end)
end

-- Kill sounds ----------------------------------------------------------------------------------------
local lastKill = 0
function JailBreak:KillSound(id, preview)
    local it = self.Coins.ById[id]
    if not it or not it.file or cvKills:GetFloat() <= 0 then return end
    if not preview and RealTime() - lastKill < self.Coins.KillSoundGap then return end
    if not preview then lastKill = RealTime() end
    if CL.killSound then CL.killSound:Stop() end
    CL.killSound = CreateSound(LocalPlayer(), it.file)
    CL.killSound:SetSoundLevel(0) -- everywhere at the same volume
    CL.killSound:PlayEx(cvKills:GetFloat(), 100)
end
net.Receive("JailBreak:Coins_KillSound", function() JailBreak:KillSound(net.ReadString()) end)

-- HUD ------------------------------------------------------------------------------------------------
local function PushEvents() Emit("cxev", { list = JailBreak:GiftsRunning() }) end

net.Receive("JailBreak:Coins_Events", function()
    local d = util.JSONToTable(net.ReadString()) or {}
    CL.list, CL.queued, CL.at = d.list or {}, d.queued or 0, RealTime()
    PushEvents()
    if JailBreak.VipPush then JailBreak:VipPush() end
end)
net.Receive("JailBreak:Coins_Announce", function()
    local d = { kicker = net.ReadString(), title = net.ReadString(), sub = net.ReadString() }
    local snd = net.ReadString()
    if JailBreak:OnDuty(LocalPlayer()) then return end -- the chat line is enough for the staff on duty
    Emit("cxann", d)
    if snd ~= "" then surface.PlaySound(snd) end
end)
net.Receive("JailBreak:Coins_Gain", function()
    local n, why = net.ReadInt(16), net.ReadString()
    Emit("cxgain", { n = n, why = why })
    if n >= 5 then surface.PlaySound("jailbreak/coin.wav") end
end)
-- The HUD page was built again (resolution change, Lua refresh): give it the gifts again
local generation
timer.Create("JailBreak:Coins_HUDGeneration", 1, 0, function()
    if JailBreak.HUDGeneration ~= generation then generation = JailBreak.HUDGeneration PushEvents() end
end)

-- Detail of the coins on the end of round board (roundcontroller/cl_round_summary.lua)
net.Receive("JailBreak:Coins_Round", function()
    JailBreak.CoinsRoundResult = util.JSONToTable(net.ReadString())
    if JailBreak.CoinsRoundResult then JailBreak.CoinsRoundResult.at = RealTime() end
    if JailBreak.PushRoundCoins then JailBreak:PushRoundCoins() end
    timer.Simple(1.2, function() surface.PlaySound("jailbreak/coin.wav") end)
end)

-- Meal effects (weapon_jb_tray), on the head of who ate. Look only, close players only.
local emitter
local function Puff(pos, mat, color, size, vel, life, grow)
    local p = emitter:Add(mat, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetDieTime(life) p:SetStartAlpha(190) p:SetEndAlpha(0)
    p:SetStartSize(size) p:SetEndSize(size * grow) p:SetColor(color.r, color.g, color.b) p:SetAirResistance(40)
end
local SMOKE, SPARK = "particle/smokesprites_0001", "effects/yellowflare"
local MEALS = {
    chili = function(head, ang) -- smoke out of the ears
        for _, side in ipairs({ -1, 1 }) do
            Puff(head + ang:Right() * 5 * side, SMOKE, Color(235, 110, 60), 1.5, ang:Right() * 45 * side + Vector(0, 0, 14), 0.8, 4)
        end
    end,
    soda = function(head) Puff(head + VectorRand() * 6, SPARK, Color(120, 210, 255), math.Rand(1, 2), Vector(math.Rand(-6, 6), math.Rand(-6, 6), 34), 1.2, 0.4) end,
    beans = function(_, ang, ply) Puff(ply:GetPos() + Vector(0, 0, 36) - Angle(0, ang.y, 0):Forward() * 9, SMOKE, Color(130, 170, 60), 3, Angle(0, ang.y, 0):Forward() * -30, 1.1, 5) end,
    chef = function(head) -- golden halo
        local a = CurTime() * 5
        for i = 0, 1 do Puff(head + Vector(math.cos(a + i * math.pi) * 7, math.sin(a + i * math.pi) * 7, 11), SPARK, Color(255, 205, 90), 2.2, Vector(0, 0, 2), 0.7, 0.3) end
    end,
}
timer.Create("JailBreak:Coins_Meals", 0.1, 0, function()
    if not IsValid(LocalPlayer()) then return end
    for _, ply in ipairs(player.GetAll()) do
        local fx = MEALS[ply:GetNW2String("jb_meal", "")]
        if fx and ply:GetNW2Float("jb_meal_until", 0) > CurTime() and ply:Alive() and not ply:IsDormant() and not ply:GetNoDraw()
            and EyePos():DistToSqr(ply:GetPos()) < 1000000 and (ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer()) then
            if not IsValid(emitter) then emitter = ParticleEmitter(ply:GetPos()) end
            if IsValid(emitter) then fx(ply:EyePos() + Vector(0, 0, 2), ply:EyeAngles(), ply) end
        end
    end
end)

