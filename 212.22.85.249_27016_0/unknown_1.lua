-- oink.industries
-- lua source: SF:main
--@name NEURAL IMPLANT: BREAKCORE OS V1.0 // Dynamic HP/DMG Datamosh & Entity Vision
--@author nonic chac PRIME & Gemini
--@shared

-- ============================================================================
-- BREAKCORE NEURAL IMPLANT (Cyber-Eye / Brain Chip)
--   * Clean state (High HP/Armor, no recent damage):
--       - Crisp computer-vision tracking boxes (players, entities, map anchors)
--       - Exact callouts matching your Paint sketch:
--           [Black]   class: player  /  67 units X365 Y28
--           [White]   class entity <name>  /  300 units x005 y 67
--           [Green]   class map  (locked onto real 3D world walls & floor!)
--   * Unstable / Breakcore Schizo state (Low HP/Armor or taking damage):
--       - Real 3D map patches (walls, sky, floor) get hit by neon Datamosh /
--         Pixel-Sort horizontal stretch & chromatic bleed (with live screen RT
--         capture + procedural fallback!)
--       - OpenCV corner-bracket swarms ([ ] x:229 y:240) + dashed spiderweb
--         links connecting glitch nodes like your breakcore edits
--       - Magenta phantom boxes in sky/void:  class ??? / units nill x y
--       - Corrupted coordinates (X nill, ERR, NaN), RGB ghosting, screen tear,
--         and dynamic audio from 6 of your GitHub repos (charon-, zov, arta-,
--         laser-, BUTCHER, sounds- with live Klaxon Beat breakcore chop!)
--
-- Controls:
--   Auto-equips on owner when spawned! (Or press [E] on chip to toggle)
--   Chat (Owner):
--     .imp              : Toggle implant ON / OFF
--     .imp vol <0..2>   : Audio volume (0 = mute)
--     .imp test <0..100>: Force schizo level % to preview (e.g. .imp test 75 | .imp test off)
--     .imp hit <dmg>    : Simulate taking damage (e.g. .imp hit 40)
--     .imp beat         : Toggle Breakcore drum-chopper on high madness
--     .imp rt           : Toggle live screen-capture datamosh vs pure neon mode
-- ============================================================================

local OWNER_STEAMID = "STEAM_0:0:770881277"

local CFG = {
    AUTO_EQUIP       = true,
    AUDIO_VOL        = 0.85,
    ENABLE_DRUM_CHOP = true,  -- Breakcore stutter-chops Klaxon Beat at high madness!
    ENABLE_SCREEN_RT = true,  -- Live screen-capture pixel-sort datamosh on map zones
    SCAN_RADIUS      = 2400,
    MAX_ENT_TRACK    = 12,
    MAX_MAP_NODES    = 9,
}

--------------------------------------------------------------------------------
-- SHARED HELPERS (STRICTLY THIS CHIP'S OWN QUOTA)
--------------------------------------------------------------------------------
local mAbs, mMin, mMax, mFloor, mCeil = math.abs, math.min, math.max, math.floor, math.ceil
local mSin, mCos, mRand, mRandom = math.sin, math.cos, math.rand, math.random
local fNow     = timer.systime or timer.realtime or timer.curtime
local fCpuUsed = cpuUsed    or quotaUsed    or function() return 0 end
local fCpuAvg  = cpuAverage or quotaAverage or fCpuUsed
local fCpuMax  = cpuMax     or quotaMax     or function() return 0.002 end

local function hasQ(r)
    local mx = fCpuMax()
    if mx <= 0 then return true end
    local lim = mx * (r or 0.58)
    return fCpuUsed() < lim and fCpuAvg() < (lim * 1.15)
end

local function okE(e) return e ~= nil and isValid(e) end
local function clamp(v, a, b) return (v < a and a) or (v > b and b) or v end
local function lerp(a, b, t) return a + (b - a) * t end

local function isAuth(p)
    if not okE(p) or not p:isPlayer() then return false end
    local ok, sid = pcall(p.getSteamID, p)
    if ok and sid == OWNER_STEAMID then return true end
    local o = owner()
    return okE(o) and o:isPlayer() and p:entIndex() == o:entIndex()
end

--------------------------------------------------------------------------------
-- SERVER: DAMAGE HOOK, HUD TOGGLE & CHAT COMMANDS (NEAR-ZERO CPU)
--------------------------------------------------------------------------------
if SERVER then
    local S = {
        ply      = nil,
        active   = false,
        audVol   = CFG.AUDIO_VOL,
        testMad  = -1, -- -1 = real HP/Armor, 0..1 = forced test schizo
        drumChop = CFG.ENABLE_DRUM_CHOP,
        useRT    = CFG.ENABLE_SCREEN_RT,
        lastUse  = 0,
    }

    local function syncState(ply)
        if not okE(ply) then return end
        pcall(function()
            net.start("BCI_State")
            net.writeBool(S.active)
            net.writeFloat(S.audVol)
            net.writeFloat(S.testMad)
            net.writeBool(S.drumChop)
            net.writeBool(S.useRT)
            net.send(ply)
        end)
    end

    local function setActive(ply, on)
        if not okE(ply) then return end
        S.ply    = ply
        S.active = on == true
        pcall(enableHud, ply, S.active)
        syncState(ply)
    end

    local function pushDmg(ply, dmg, dmgType, hitPos)
        if not S.active or not okE(ply) then return end
        pcall(function()
            net.start("BCI_Dmg")
            net.writeFloat(clamp(dmg or 0, 0, 5000))
            net.writeUInt(clamp(dmgType or 0, 0, 65535), 16)
            net.writeVector(hitPos or ply:getPos())
            net.send(ply, true)
        end)
    end

    hook.add("EntityTakeDamage", "BCI_SrvDmg", function(target, attacker, inflictor, amount, dmgType, dmgPos)
        if not S.active or not okE(S.ply) or target ~= S.ply then return end
        local amt = (type(amount) == "number" and amount > 0) and amount or 0
        if amt <= 0 then return end
        local pos = (dmgPos and dmgPos.x) and dmgPos or (okE(attacker) and attacker:getPos() or target:getPos())
        pushDmg(S.ply, amt, type(dmgType) == "number" and (dmgType % 65536) or 0, pos)
    end)

    hook.add("PlayerUse", "BCI_Use", function(ply, ent)
        if ent ~= chip() or not isAuth(ply) then return end
        local now = fNow()
        if (now - S.lastUse) < 0.45 then return end
        S.lastUse = now
        setActive(ply, not S.active)
    end)

    hook.add("PlayerSay", "BCI_Chat", function(ply, txt)
        if not isAuth(ply) or type(txt) ~= "string" then return end
        local low = string.lower(txt)
        local cmd, rest = string.match(low, "^([./][a-z]+)%s*(.*)$")
        if cmd ~= ".imp" and cmd ~= "/imp" and cmd ~= ".implant" and cmd ~= "/implant" and cmd ~= ".bc" then return end

        local sub, arg = string.match(rest or "", "^(%S*)%s*(%S*)")
        if sub == "" then
            setActive(ply, not S.active)
            pcall(ply.chatPrint, ply, "[BREAKCORE IMPLANT] " .. (S.active and "ONLINE" or "OFFLINE"))
        elseif sub == "vol" then
            S.audVol = clamp(tonumber(arg) or 0.85, 0, 2.0)
            syncState(ply)
            pcall(ply.chatPrint, ply, string.format("[BREAKCORE IMPLANT] Volume = %.0f%%", S.audVol * 100))
        elseif sub == "mute" then
            S.audVol = (S.audVol > 0.01) and 0 or CFG.AUDIO_VOL
            syncState(ply)
            pcall(ply.chatPrint, ply, "[BREAKCORE IMPLANT] Audio = " .. (S.audVol > 0 and "ON" or "MUTED"))
        elseif sub == "test" then
            if arg == "off" or arg == "" then
                S.testMad = -1
                pcall(ply.chatPrint, ply, "[BREAKCORE IMPLANT] Test mode OFF (live HP/Armor tracking)")
            else
                local pct = clamp(tonumber(arg) or 50, 0, 100)
                S.testMad = pct / 100
                if not S.active then setActive(ply, true) else syncState(ply) end
                pcall(ply.chatPrint, ply, string.format("[BREAKCORE IMPLANT] Forced schizo = %.0f%% (.imp test off to reset)", pct))
            end
            syncState(ply)
        elseif sub == "hit" then
            local d = clamp(tonumber(arg) or 35, 1, 200)
            if not S.active then setActive(ply, true) end
            pushDmg(ply, d, 1, ply:getEyePos() + ply:getEyeAngles():getForward() * 80)
        elseif sub == "beat" then
            S.drumChop = not S.drumChop
            syncState(ply)
            pcall(ply.chatPrint, ply, "[BREAKCORE IMPLANT] Drum-Chopper = " .. (S.drumChop and "ON" or "OFF"))
        elseif sub == "rt" then
            S.useRT = not S.useRT
            syncState(ply)
            pcall(ply.chatPrint, ply, "[BREAKCORE IMPLANT] Live Screen Datamosh RT = " .. (S.useRT and "ON" or "OFF"))
        end
        return ""
    end)

    net.receive("BCI_Req", function(_, ply)
        if isAuth(ply) then syncState(ply) end
    end)

    local function cleanSrv()
        if okE(S.ply) then pcall(enableHud, S.ply, false) end
    end
    hook.add("removed",      "BCI_SrvRem", cleanSrv)
    hook.add("deinitialize", "BCI_SrvDe",  cleanSrv)

    timer.simple(0.25, function()
        local o = owner()
        if okE(o) then
            if CFG.AUTO_EQUIP then setActive(o, true) end
            pcall(o.chatPrint, o, "[BREAKCORE IMPLANT V1.0] Ready! Chat: .imp | .imp test 0..100 | .imp hit 35 | .imp beat | .imp vol 0.8")
        end
    end)
    return
end

--------------------------------------------------------------------------------
-- CLIENT: NEURAL VISION + 3D MAP DATAMOSH + OPENCV WEB + MULTI-REPO AUDIO
--------------------------------------------------------------------------------
local Ply = player()
if not isAuth(Ply) then return end

pcall(function()
    local req = { "bass.loadURL", "render.screenshake", "enablehud" }
    local vp = {}
    for _, p in ipairs(req) do if pcall(hasPermission, p) then vp[#vp + 1] = p end end
    if #vp > 0 then setupPermissionRequest(vp, "Breakcore Neural Implant V1.0", true) end
end)

-- Curated sound palette pulled from 6 of YOUR verified GitHub repos!
local REPOS = {
    charon  = { "https://raw.githubusercontent.com/t79828757-droid/charon-/refs/heads/main/",  "https://cdn.jsdelivr.net/gh/t79828757-droid/charon-@main/" },
    zov     = { "https://raw.githubusercontent.com/t79828757-droid/zov/refs/heads/main/",      "https://cdn.jsdelivr.net/gh/t79828757-droid/zov@main/" },
    arta    = { "https://raw.githubusercontent.com/t79828757-droid/arta-/refs/heads/main/",    "https://cdn.jsdelivr.net/gh/t79828757-droid/arta-@main/" },
    laser   = { "https://raw.githubusercontent.com/t79828757-droid/laser-/refs/heads/main/",   "https://cdn.jsdelivr.net/gh/t79828757-droid/laser-@main/" },
    butcher = { "https://raw.githubusercontent.com/t79828757-droid/BUTCHER/refs/heads/main/",  "https://cdn.jsdelivr.net/gh/t79828757-droid/BUTCHER@main/" },
    sounds  = { "https://raw.githubusercontent.com/t79828757-droid/sounds-/refs/heads/main/",  "https://cdn.jsdelivr.net/gh/t79828757-droid/sounds-@main/" },
}

local SND_SPECS = {
    -- Loops
    { k="hum",     r="charon",  f="charon_perk_idle.mp3",                                 loop=true },
    { k="saw",     r="butcher", f="butcher_saw_work.mp3",                                 loop=true },
    { k="beat",    r="sounds",  f="half-life_03%20-%20Kelly%20Bailey%20-%20Klaxon%20Beat.mp3", loop=true },
    -- One-shots (Glitch / EMP / Stun / Optics / Alarm)
    { k="jam",     r="charon",  f="charon_radar_jam.mp3" },
    { k="act",     r="charon",  f="charon_perk_act.mp3" },
    { k="deact",   r="charon",  f="charon_perk_deact.mp3" },
    { k="ping1",   r="charon",  f="charon_beacon_ping.mp3" },
    { k="ping2",   r="zov",     f="OracleSentinel_ping.mp3" },
    { k="alarm",   r="zov",     f="missile_alarm_beep.mp3" },
    { k="clkAlrm", r="butcher", f="cloak_alarm.mp3" },
    { k="stun1",   r="arta",    f="arty_stun1.mp3" },
    { k="stun2",   r="arta",    f="arty_stun2.mp3" },
    { k="stunVib", r="arta",    f="arty_stun_vib.mp3" },
    { k="lasSt",   r="laser",   f="LaserStart.mp3" },
    { k="lasEnd",  r="laser",   f="LaserEnd.mp3" },
    { k="sgtOn",   r="zov",     f="sight_on_p.mp3" },
    { k="sgtOff",  r="zov",     f="sight_off_p.mp3" },
    { k="click",   r="zov",     f="turret_railgun_legend_start_stop1.mp3" },
}

-- Pre-allocated Color Palette (ZERO Color() allocations inside drawhud!)
local P = {
    blk      = Color(10, 12, 15, 240),
    blkBg    = Color(8, 10, 14, 175),
    wht      = Color(244, 248, 252, 245),
    whtDim   = Color(230, 236, 244, 170),
    grn      = Color(44, 218, 86, 235),
    grnDim   = Color(32, 180, 72, 145),
    mag      = Color(196, 56, 206, 240),
    red      = Color(255, 38, 52, 235),
    cyn      = Color(42, 235, 255, 225),
    yel      = Color(250, 235, 42, 225),
    purp     = Color(156, 62, 255, 225),
    blu      = Color(32, 74, 255, 225),
}

-- Breakcore Datamosh Neon Tints (matches video_1.mp4 & video_2.mp4!)
local NEON = {
    Color(178,  82, 255, 210), -- Electric Lavender / Purple
    Color( 46, 248, 255, 205), -- Acid Cyan
    Color( 48, 255, 112, 200), -- Toxic Green
    Color(255,  36, 198, 215), -- Hot Magenta
    Color(255, 238,  44, 205), -- Acid Yellow
    Color( 38,  72, 255, 215), -- Cobalt Blue
    Color(255,  34,  48, 215), -- Crimson Red
    Color(240, 248, 255, 195), -- White-Hot Overexposure
}
local NEON_SOFT = {
    Color(156,  64, 245, 110),
    Color( 32, 215, 235, 105),
    Color( 42, 220,  96, 105),
    Color(235,  36, 180, 115),
    Color(240, 220,  40, 105),
    Color( 30,  64, 240, 115),
    Color(235,  34,  48, 115),
    Color(210, 230, 255, 95),
}

local fLbl   = render.createFont("Courier New", 15, 800, true)
local fCoord = render.createFont("Consolas",    13, 700, true)
local fMicro = render.createFont("Consolas",    11, 600, true)

-- Optional Live Screen-Capture RT for true Pixel-Sort / Datamosh UV stretching!
local RT_NAME = "BCI_ScreenFB"
local rtReady = false
pcall(function()
    if render and render.createRenderTarget then
        render.createRenderTarget(RT_NAME)
        rtReady = true
    end
end)

local IGN_CLS = {
    worldspawn=true, predicted_viewmodel=true, gmod_hands=true, physgun_beam=true,
    beam=true, keyframe_rope=true, move_rope=true, light=true, shadow_control=true,
    env_sprite=true, func_brush=true, starfall_hud=true,
}

local C = {
    active        = false,
    audVol        = CFG.AUDIO_VOL,
    testMad       = -1,
    drumChop      = CFG.ENABLE_DRUM_CHOP,
    useRT         = CFG.ENABLE_SCREEN_RT,

    -- Vitals & Madness state
    hp            = 100,
    maxHp         = 100,
    armor         = 0,
    prevHp        = 100,
    prevArmor     = 0,
    madness       = 0.0, -- Smooth total schizo (0.0 clean .. 1.0 full breakcore)
    dmgShock      = 0.0, -- Instant spike on damage intake
    tearUntil     = 0,
    flashUntil    = 0,
    flashColIdx   = 1,
    nextGlitchSnd = 0,
    nextAlarmSnd  = 0,
    nextChopT     = 0,
    chopActiveTo  = 0,
    chopPitch     = 1.45,
    beatPhase     = 0,

    -- Tracked real entities & real 3D map anchor patches
    ents          = {},
    mapNodes      = {},
    phantoms      = {},
    nextEntScanT  = 0,
    nextMapScanT  = 0,
    nextPhantT    = 0,
    rtCaptured    = false,
    rtFrame       = 0,

    -- Audio
    snd           = {},
    sndIdx        = 1,
    lThinkT       = fNow(),
}

--------------------------------------------------------------------------------
-- AUDIO ENGINE (MULTI-REPO BASS + HL2 INSTANT FALLBACK + BREAKCORE CHOPPER)
--------------------------------------------------------------------------------
local function loadSnd(sp, att)
    if not (bass and bass.loadURL) then return end
    att = att or 1
    local pair = REPOS[sp.r]
    local base = pair and pair[att] or nil
    if not base then return end
    pcall(bass.loadURL, base .. sp.f, "noblock noplay", function(s)
        if okE(s) then
            C.snd[sp.k] = s
            pcall(s.setLooping, s, sp.loop == true)
            pcall(s.setVolume, s, 0)
            if sp.loop then pcall(s.play, s) else pcall(s.pause, s) end
        elseif att < 2 then
            loadSnd(sp, att + 1)
        end
    end)
end

timer.create("BCI_AudLoad", 0.16, 0, function()
    if not hasQ(0.45) then return end
    if C.sndIdx <= #SND_SPECS then
        loadSnd(SND_SPECS[C.sndIdx], 1); C.sndIdx = C.sndIdx + 1
    else
        timer.remove("BCI_AudLoad")
    end
end)

local function setPitch(s, p)
    p = clamp(p or 1.0, 0.45, 2.2)
    if s.setPitch then pcall(s.setPitch, s, p)
    elseif s.setPlaybackRate then pcall(s.setPlaybackRate, s, p) end
end

local function playOne(k, vol, pitch, fallbackHL2)
    if C.audVol <= 0.01 then return end
    local s = C.snd[k]
    if okE(s) then
        pcall(s.pause, s); pcall(s.setTime, s, 0)
        pcall(s.setVolume, s, clamp((vol or 0.8) * C.audVol, 0, 2.0))
        if pitch then setPitch(s, pitch) end
        pcall(s.play, s)
    elseif fallbackHL2 and okE(Ply) and Ply.emitSound then
        pcall(Ply.emitSound, Ply, fallbackHL2, 60, clamp(mFloor((pitch or 1) * 100), 50, 220), clamp((vol or 0.5) * C.audVol, 0, 1))
    end
end

local function setLoop(k, vol, pitch)
    local s = C.snd[k]; if not okE(s) then return end
    local v = clamp((vol or 0) * C.audVol, 0, 2.0)
    pcall(s.setVolume, s, v)
    if v > 0.01 and pitch then setPitch(s, pitch) end
end

local function silenceAll()
    setLoop("hum", 0); setLoop("saw", 0); setLoop("beat", 0)
end

local function onDamageIntake(dmg)
    local now = fNow()
    local sev = clamp(dmg / 45.0, 0.16, 1.0)
    C.dmgShock    = clamp(C.dmgShock + sev * 0.85, 0, 1.25)
    C.tearUntil   = mMax(C.tearUntil, now + 0.14 + sev * 0.34)
    C.flashUntil  = mMax(C.flashUntil, now + 0.06 + sev * 0.14)
    C.flashColIdx = mRandom(1, #NEON)

    if sev >= 0.45 then
        playOne("jam", 0.72, mRand(0.92, 1.25), "ambient/energy/zap" .. mRandom(1, 3) .. ".wav")
        playOne(mRandom(1, 2) == 1 and "stun1" or "stun2", 0.58, mRand(0.95, 1.15))
        playOne("stunVib", 0.65, 1.0)
        pcall(render.screenShake, 2.5 + sev * 5.0, 28, 0.16 + sev * 0.18)
    else
        playOne(mRandom(1, 2) == 1 and "jam" or "lasSt", 0.45 + sev * 0.35, mRand(1.05, 1.48), "buttons/combine_button_locked.wav")
        pcall(render.screenShake, 1.2 + sev * 2.5, 22, 0.10)
    end

    -- Trigger instant Breakcore drum-chop burst on hit!
    if C.drumChop and okE(C.snd.beat) then
        local b = C.snd.beat
        pcall(b.setTime, b, mRand(12.0, 52.0))
        C.chopActiveTo = now + 0.22 + sev * 0.55
        C.chopPitch    = mRand(1.32, 1.72)
    end
end

--------------------------------------------------------------------------------
-- NETWORKING
--------------------------------------------------------------------------------
net.receive("BCI_State", function()
    local wasOn = C.active
    C.active   = net.readBool()
    C.audVol   = net.readFloat()
    C.testMad  = net.readFloat()
    C.drumChop = net.readBool()
    C.useRT    = net.readBool()

    if C.active and not wasOn then
        pcall(enableHud, Ply, true)
        C.prevHp    = okE(Ply) and Ply:getHealth() or 100
        C.prevArmor = okE(Ply) and Ply:getArmor()  or 0
        playOne("sgtOn", 0.75, 1.05, "items/nvg_on.wav")
        timer.simple(0.18, function() playOne("ping1", 0.65, 1.12) end)
    elseif wasOn and not C.active then
        silenceAll()
        playOne("sgtOff", 0.70, 0.95, "items/nvg_off.wav")
    end
end)

net.receive("BCI_Dmg", function()
    local dmg = net.readFloat()
    net.readUInt(16)
    net.readVector()
    if C.active and dmg > 0 then onDamageIntake(dmg) end
end)

timer.simple(0.45, function() pcall(function() net.start("BCI_Req"); net.send() end) end)

--------------------------------------------------------------------------------
-- SCANNING REAL ENTITIES & REAL 3D MAP GEOMETRY ANCHORS
--------------------------------------------------------------------------------
local function shortEntLabel(e)
    if e:isPlayer() then return "class: player", 1 end
    local cls = e.getClass and (e:getClass() or "entity") or "entity"
    local low = string.lower(cls)
    if string.sub(low, 1, 4) == "npc_" then
        return "class entity " .. string.sub(cls, 5, 16), 2
    elseif low == "prop_physics" or low == "prop_physics_multiplayer" then
        local mdl = e.getModel and (e:getModel() or "") or ""
        local name = string.match(mdl, "([^/\\]+)%.mdl$") or "prop"
        return "class entity " .. string.sub(name, 1, 14), 2
    end
    return "class entity " .. string.sub(cls, 1, 16), 2
end

local function scanEntities(eyeP)
    local out = {}
    local okF, list = pcall(find.inSphere, eyeP, CFG.SCAN_RADIUS)
    if not okF or type(list) ~= "table" then return end

    local cands = {}
    for i = 1, #list do
        local e = list[i]
        if okE(e) and e ~= Ply and e ~= chip() then
            local cls = e.getClass and (e:getClass() or "") or ""
            local low = string.lower(cls)
            local skip = IGN_CLS[low] or string.sub(low, 1, 7) == "weapon_" or string.sub(low, 1, 4) == "env_" or string.sub(low, 1, 5) == "info_" or string.sub(low, 1, 8) == "trigger_"
            if not skip then
                local isP = e:isPlayer()
                if (not isP) or e:isAlive() then
                    local okP, ep = pcall(e.obbCenterW, e)
                    ep = (okP and ep) or e:getPos()
                    local d = eyeP:getDistance(ep)
                    if d > 28 and d < CFG.SCAN_RADIUS then
                        cands[#cands + 1] = { e = e, d = d, prio = isP and 0 or 1 }
                    end
                end
            end
        end
    end

    table.sort(cands, function(a, b)
        if a.prio ~= b.prio then return a.prio < b.prio end
        return a.d < b.d
    end)

    for i = 1, mMin(#cands, CFG.MAX_ENT_TRACK) do
        local e = cands[i].e
        local lbl, kind = shortEntLabel(e)
        local okMn, mn = pcall(e.obbMins, e)
        local okMx, mx = pcall(e.obbMaxs, e)
        out[#out + 1] = {
            e = e, lbl = lbl, kind = kind,
            mn = (okMn and mn) or Vector(-16, -16, 0),
            mx = (okMx and mx) or Vector(16, 16, 48),
            seed = (e:entIndex() * 73) % 997,
        }
    end
    C.ents = out
end

-- Scans REAL 3D map geometry (walls, floor, sky) so Datamosh patches & green "class map"
-- boxes actually STICK to specific parts of the map as you turn your head!
local function scanMapAnchors(now, eyeP, eyeA)
    local fwd, rgt, up = eyeA:getForward(), eyeA:getRight(), eyeA:getUp()

    -- Prune expired or too-far map nodes
    for i = #C.mapNodes, 1, -1 do
        local m = C.mapNodes[i]
        if now >= m.dieT or eyeP:getDistance(m.pos) > 3600 then
            table.remove(C.mapNodes, i)
        end
    end

    local wantN = clamp(3 + mFloor(C.madness * 6), 3, CFG.MAX_MAP_NODES)
    if #C.mapNodes >= wantN then return end

    local rays = (C.madness > 0.35) and 3 or 2
    for _ = 1, rays do
        if #C.mapNodes >= wantN then break end
        local rx = mRand(-0.62, 0.62)
        local ry = mRand(-0.34, 0.38)
        local dir = (fwd + rgt * rx + up * ry):getNormalized()
        local tr  = trace.line(eyeP, eyeP + dir * 2400, { Ply, chip() })

        local pos, isSky = nil, false
        if tr and tr.Hit then
            if tr.HitSky then
                pos, isSky = eyeP + dir * 1800, true
            elseif (not okE(tr.Entity)) or (tr.Entity.getClass and tr.Entity:getClass() == "worldspawn") then
                pos, isSky = tr.HitPos + tr.HitNormal * 4, false
            end
        else
            pos, isSky = eyeP + dir * 1800, true
        end

        if pos then
            local tooClose = false
            for j = 1, #C.mapNodes do
                if C.mapNodes[j].pos:getDistance(pos) < 160 then tooClose = true; break end
            end
            if not tooClose then
                local life = isSky and mRand(1.6, 3.8) or mRand(3.2, 6.8)
                C.mapNodes[#C.mapNodes + 1] = {
                    pos     = pos,
                    isSky   = isSky,
                    born    = now,
                    dieT    = now + life,
                    colIdx  = mRandom(1, #NEON),
                    colIdx2 = mRandom(1, #NEON),
                    sizeW   = mRand(75, 195),
                    sizeH   = mRand(52, 138),
                    seed    = mRandom(1, 9999),
                    slices  = mRandom(5, 11),
                }
            end
        end
    end
end

--------------------------------------------------------------------------------
-- CLIENT THINK: VITALS -> MADNESS CURVE + BREAKCORE AUDIO STUTTER ENGINE
--------------------------------------------------------------------------------
hook.add("think", "BCI_Think", function()
    local now = fNow()
    local dt  = clamp(now - C.lThinkT, 0.004, 0.06)
    C.lThinkT = now

    if not C.active or not okE(Ply) then
        silenceAll()
        return
    end

    -- 1. Read HP & Armor + Fallback client-side damage detection
    local hp  = Ply:isAlive() and mMax(0, Ply:getHealth()) or 0
    local mx  = (Ply.getMaxHealth and Ply:getMaxHealth() > 0) and Ply:getMaxHealth() or 100
    local ar  = Ply:isAlive() and mMax(0, Ply:getArmor()) or 0
    C.hp, C.maxHp, C.armor = hp, mx, ar

    local dHp = C.prevHp - hp
    local dAr = C.prevArmor - ar
    if (dHp > 0.5 or dAr > 0.5) and (now > C.tearUntil + 0.05) then
        onDamageIntake(mMax(0, dHp) + mMax(0, dAr) * 0.65)
    end
    C.prevHp, C.prevArmor = hp, ar

    -- 2. Madness Computation:
    --    High HP & Armor => clean tracking (madness ~ 0)
    --    Low HP / Broken Armor / Recent Damage => rising Breakcore Schizo (0..1)
    C.dmgShock = mMax(0, C.dmgShock - dt * (0.48 + C.dmgShock * 0.35))
    local targetMad
    if C.testMad >= 0 then
        targetMad = clamp(C.testMad + C.dmgShock * 0.55, 0, 1)
    else
        local hpLoss = clamp(1.0 - (hp / mMax(mx, 1)), 0, 1)
        local arStab = clamp(ar / 100.0, 0, 1) * 0.24
        local baseM  = clamp((hpLoss ^ 1.15) * (1.10 - arStab), 0, 1)
        if hp <= 0 then baseM = 1.0 end
        targetMad = clamp(baseM + C.dmgShock * 0.85, 0, 1)
    end
    C.madness = lerp(C.madness, targetMad, clamp(dt * (targetMad > C.madness and 12 or 3.2), 0, 1))

    -- 3. Scan Real Entities & Real 3D Map Anchors (quota-friendly)
    if hasQ(0.55) then
        local eyeP, eyeA = Ply:getEyePos(), Ply:getEyeAngles()
        if now >= C.nextEntScanT then
            C.nextEntScanT = now + 0.22
            scanEntities(eyeP)
        end
        if now >= C.nextMapScanT then
            C.nextMapScanT = now + (C.madness > 0.45 and 0.14 or 0.28)
            scanMapAnchors(now, eyeP, eyeA)
        end
    end

    -- 4. Dynamic Breakcore Soundscape (scales smoothly with madness!)
    local m = C.madness
    -- Subtle neural hum kicks in above 20% madness
    setLoop("hum", (m > 0.20) and clamp((m - 0.20) * 0.55, 0, 0.48) or 0, 0.85 + m * 0.45)
    -- Mechanical grind whisper only at extreme schizo (>68%)
    setLoop("saw", (m > 0.68) and clamp((m - 0.68) * 0.65, 0, 0.22) or 0, 1.10 + m * 0.55)

    -- Breakcore Drum-Chopper using your Klaxon Beat from sounds- repo!
    if C.drumChop and okE(C.snd.beat) then
        if m > 0.48 or now < C.chopActiveTo then
            if now >= C.nextChopT then
                local step = (m > 0.78) and mRand(0.07, 0.18) or mRand(0.14, 0.34)
                C.nextChopT = now + step
                if mRandom() < (0.35 + m * 0.55) or now < C.chopActiveTo then
                    local b = C.snd.beat
                    -- Micro-stutter loop or jump to snare/amen-like transient!
                    if mRandom() < 0.45 then
                        local curT = b.getTime and b:getTime() or 18
                        pcall(b.setTime, b, clamp(curT - mRand(0.06, 0.14), 8, 70))
                    else
                        pcall(b.setTime, b, mRand(10.0, 62.0))
                    end
                    C.chopPitch = mRand(1.22, 1.68)
                end
            end
            local bVol = (now < C.chopActiveTo) and 0.46 or clamp((m - 0.46) * 0.72, 0, 0.42)
            setLoop("beat", bVol, C.chopPitch)
        else
            setLoop("beat", 0)
        end
    else
        setLoop("beat", 0)
    end

    -- Random glitch chirps / optical clicks / low-HP alarm
    if m > 0.30 and now >= C.nextGlitchSnd then
        C.nextGlitchSnd = now + lerp(3.4, 0.42, clamp((m - 0.30) / 0.70, 0, 1))
        local r = mRandom(1, 5)
        if r == 1 then playOne("jam",   0.25 + m * 0.30, mRand(1.0, 1.55))
        elseif r == 2 then playOne("click", 0.28 + m * 0.25, mRand(0.85, 1.45))
        elseif r == 3 then playOne("ping2", 0.22 + m * 0.22, mRand(1.1, 1.65))
        elseif r == 4 then playOne("lasEnd",0.22 + m * 0.24, mRand(1.1, 1.7))
        else playOne("ping1", 0.24 + m * 0.20, mRand(0.85, 1.35)) end
    end

    if m > 0.74 and now >= C.nextAlarmSnd then
        C.nextAlarmSnd = now + lerp(2.2, 0.75, clamp((m - 0.74) / 0.26, 0, 1))
        playOne(mRandom(1, 2) == 1 and "alarm" or "clkAlrm", 0.32, mRand(0.95, 1.25))
    end
end)

--------------------------------------------------------------------------------
-- DRAWING PRIMITIVES (ZERO GC ALLOCATIONS)
--------------------------------------------------------------------------------
local rCol, rRect, rOut, rLine, rFont, rTxt = render.setColor, render.drawRectFast, render.drawRectOutline, render.drawLine, render.setFont, render.drawSimpleText

local function drawCornerBox(x, y, w, h, arm, thick)
    arm = mMin(arm, mFloor(w * 0.38), mFloor(h * 0.38))
    local t = thick or 2
    -- Top-Left
    rRect(x, y, arm, t); rRect(x, y, t, arm)
    -- Top-Right
    rRect(x + w - arm, y, arm, t); rRect(x + w - t, y, t, arm)
    -- Bottom-Left
    rRect(x, y + h - t, arm, t); rRect(x, y + h - arm, t, arm)
    -- Bottom-Right
    rRect(x + w - arm, y + h - t, arm, t); rRect(x + w - t, y + h - arm, t, arm)
end

local function drawDashedLine(x1, y1, x2, y2, dashLen)
    local dx, dy = x2 - x1, y2 - y1
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < 8 then return end
    local step = dashLen or 10
    local n = mMin(mFloor(dist / step), 42)
    local ux, uy = dx / dist, dy / dist
    for i = 0, n, 2 do
        local a = i * step
        local b = mMin((i + 1) * step, dist)
        rLine(x1 + ux * a, y1 + uy * a, x1 + ux * b, y1 + uy * b)
    end
end

local function projectOBB(e, mn, mx)
    local minX, minY, maxX, maxY = 99999, 99999, -99999, -99999
    local vis = 0
    for c = 0, 7 do
        local lx = (c % 2 == 0) and mn.x or mx.x
        local ly = (mFloor(c / 2) % 2 == 0) and mn.y or mx.y
        local lz = (c >= 4) and mx.z or mn.z
        local sc = e:localToWorld(Vector(lx, ly, lz)):toScreen()
        if sc and sc.visible then
            vis = vis + 1
            if sc.x < minX then minX = sc.x end
            if sc.y < minY then minY = sc.y end
            if sc.x > maxX then maxX = sc.x end
            if sc.y > maxY then maxY = sc.y end
        end
    end
    if vis < 2 then return nil end
    return minX, minY, maxX - minX, maxY - minY
end

local function glitchText(base, mad, seed)
    if mad < 0.25 then return base end
    local r = ((seed + mFloor(fNow() * (6 + mad * 18))) % 100) / 100
    if r < mad * 0.28 then return "nill"
    elseif r < mad * 0.42 then return "???"
    elseif r < mad * 0.52 then return string.format("0x%02X", (seed * 13 + mFloor(fNow() * 90)) % 256) end
    return base
end

-- Draws a Breakcore Datamosh / Pixel-Sort glitch patch LOCKED to a real 3D map region!
local function drawMapDatamoshPatch(sx, sy, pw, ph, mad, nd, sw, sh, now)
    local tick = mFloor(now * (10 + mad * 22))
    local c1 = NEON[((nd.colIdx + tick) % #NEON) + 1]
    local c2 = NEON[((nd.colIdx2 + mFloor(tick * 0.7)) % #NEON) + 1]
    local cS = NEON_SOFT[((nd.colIdx + tick) % #NEON_SOFT) + 1]

    local x0 = sx - pw * 0.5
    local y0 = sy - ph * 0.5
    local nSl = clamp(mFloor(nd.slices * (0.45 + mad * 0.95)), 3, 12)
    local slH = mMax(4, mFloor(ph / nSl))

    -- 1. Live Screen-Capture UV Pixel-Sorting (if RT is active!)
    if C.useRT and rtReady and C.rtCaptured and render.setRenderTargetTexture and render.drawTexturedRectUV then
        pcall(function()
            render.setRenderTargetTexture(RT_NAME)
            for s = 0, nSl - 1 do
                local hSeed = (nd.seed + s * 37 + tick * 19) % 1000
                local stretch = ((hSeed % 17) - 8) * (6 + mad * 26)
                local syS = y0 + s * slH
                local sxS = x0 + stretch
                local swS = pw + mAbs(stretch) * 1.4
                local u1  = clamp(sxS / sw, 0.01, 0.96)
                local v1  = clamp(syS / sh, 0.01, 0.98)
                -- Single-row horizontal pixel smear (real pixel-sorting look!)
                local u2  = clamp(u1 + 0.015 + (hSeed % 9) * 0.004, u1 + 0.005, 0.99)
                local v2  = clamp(v1 + (slH / sh) * 0.35, v1 + 0.002, 0.99)
                rCol((s % 2 == 0) and c1 or c2)
                render.drawTexturedRectUV(sxS, syS, swS, slH, u1, v1, u2, v2)
            end
            if render.setTexture then render.setTexture() end
        end)
    else
        -- 2. Pure Procedural Breakcore Neon Pixel-Stretch (works on 100% of servers!)
        rCol(cS); rRect(x0, y0, pw, ph)
        for s = 0, nSl - 1 do
            local hSeed = (nd.seed + s * 41 + tick * 23) % 1000
            local offX = ((hSeed % 19) - 9) * (5 + mad * 24)
            local slW  = pw * (0.55 + (hSeed % 10) * 0.14)
            local syS  = y0 + s * slH
            rCol((s % 3 == 0) and c1 or ((s % 3 == 1) and c2 or P.blkBg))
            rRect(x0 + offX, syS, slW, mMax(2, slH - 1))
            if (hSeed % 5) == 0 then
                rCol(P.wht); rRect(x0 + offX * 1.3, syS, slW * 0.6, 2)
            end
        end
    end

    -- 3. Chromatic horizontal streak flares shooting out of the corrupted map zone!
    if mad > 0.38 then
        local streaks = clamp(mFloor(mad * 5), 1, 5)
        for k = 1, streaks do
            local hSeed = (nd.seed + k * 71 + tick * 13) % 500
            local ly = y0 + (hSeed % mMax(1, mFloor(ph)))
            local lx = x0 - (25 + (hSeed % 110)) * mad
            local lw = pw + (60 + (hSeed % 220)) * mad
            rCol(NEON[((nd.colIdx + k + tick) % #NEON) + 1])
            rRect(lx, ly, lw, 2 + (hSeed % 4))
        end
    end
end

--------------------------------------------------------------------------------
-- MAIN HUD RENDERER (CLEAN SKETCH VISION -> FULL BREAKCORE SCHIZO!)
--------------------------------------------------------------------------------
hook.add("drawhud", "BCI_HUD", function()
    if not C.active or not okE(Ply) then return end
    if not hasQ(0.75) then return end

    local sw, sh = render.getResolution()
    local now    = fNow()
    local mad    = C.madness
    local eyeP   = Ply:getEyePos()

    -- Optional live screen capture every 3 frames when madness is active (for real UV Datamosh!)
    if C.useRT and rtReady and mad > 0.14 and hasQ(0.45) then
        C.rtFrame = (C.rtFrame + 1) % 3
        if C.rtFrame == 0 then
            local okCap = pcall(function()
                render.selectRenderTarget(RT_NAME)
                render.captureScreen()
                render.selectRenderTarget()
            end)
            if okCap then C.rtCaptured = true end
        end
    end

    -- Collect OpenCV anchor screen points so we can connect them with dashed white web lines!
    local webPts = {}

    ----------------------------------------------------------------------------
    -- LAYER 1: REAL 3D MAP ZONES ("class map" -> NEON DATAMOSH PATCHES!)
    ----------------------------------------------------------------------------
    for i = 1, #C.mapNodes do
        local nd = C.mapNodes[i]
        local sc = nd.pos:toScreen()
        if sc and sc.visible and sc.x > -240 and sc.x < sw + 240 and sc.y > -240 and sc.y < sh + 240 then
            local dist = mMax(80, eyeP:getDistance(nd.pos))
            local dScale = clamp(420 / dist, 0.42, 1.85)
            local bxW = mFloor(nd.sizeW * dScale * (0.65 + mad * 0.85))
            local bxH = mFloor(nd.sizeH * dScale * (0.65 + mad * 0.85))
            local jitterX = (mad > 0.25) and mRand(-mad * 10, mad * 10) or 0
            local jitterY = (mad > 0.25) and mRand(-mad * 8,  mad * 8)  or 0
            local sx, sy  = mFloor(sc.x + jitterX), mFloor(sc.y + jitterY)

            if nd.isSky then
                -- Sky / Void glitch -> Magenta "class ??? / units nill x y" (from your Paint sketch!)
                if mad > 0.16 then
                    if mad > 0.30 then
                        drawMapDatamoshPatch(sx, sy, bxW * 1.45, bxH * 1.25, mad, nd, sw, sh, now)
                    end
                    local rx, ry = sx - mFloor(bxW * 0.4), sy - mFloor(bxH * 0.4)
                    local rw, rh = mFloor(bxW * 0.8), mFloor(bxH * 0.8)
                    rCol(P.mag); rOut(rx, ry, rw, rh, 2)
                    rLine(rx, ry + mFloor(rh * 0.45), rx - 95, ry + mFloor(rh * 0.45))
                    rFont(fLbl)
                    rTxt(rx - 95, ry + mFloor(rh * 0.45) - 18, "class ???", 0)
                    rFont(fCoord)
                    rTxt(rx - 95, ry + mFloor(rh * 0.45) + 3,  "units nill x y", 0)
                    webPts[#webPts + 1] = { x = sx, y = sy, w = rw, h = rh }
                end
            else
                -- Real map wall/floor anchor!
                if mad > 0.22 then
                    drawMapDatamoshPatch(sx, sy, bxW * 1.25, bxH * 1.15, mad, nd, sw, sh, now)
                end

                local rx, ry = sx - mFloor(bxW * 0.42), sy - mFloor(bxH * 0.42)
                local rw, rh = mFloor(bxW * 0.84), mFloor(bxH * 0.84)

                -- Clean/Low-damage green "class map" frame (exact match to your Paint sketch!)
                if mad < 0.72 or (i % 2 == 0) then
                    rCol(P.grn); rOut(rx, ry, rw, rh, 2)
                    local callLeft = (sx > sw * 0.45)
                    local lx1 = callLeft and rx or (rx + rw)
                    local lx2 = callLeft and (rx - 86) or (rx + rw + 86)
                    local ly  = ry + mFloor(rh * 0.45)
                    rLine(lx1, ly, lx2, ly)
                    rFont(fLbl)
                    local mLbl = (mad > 0.55 and ((nd.seed + mFloor(now * 8)) % 4 == 0)) and "class m@p_ERR" or "class map"
                    rTxt(callLeft and lx2 or (lx1 + 6), ly - 17, mLbl, 0)
                end

                -- Breakcore white OpenCV corner brackets on corrupted map zones!
                if mad > 0.28 then
                    rCol(P.wht)
                    drawCornerBox(rx - 6, ry - 6, rw + 12, rh + 12, 14, 2)
                    rFont(fCoord)
                    rTxt(rx - 4, ry - 20, string.format("x:%d y:%d", mFloor(sx), mFloor(sy)), 0)
                    webPts[#webPts + 1] = { x = sx, y = sy, w = rw, h = rh }
                end
            end
        end
    end

    ----------------------------------------------------------------------------
    -- LAYER 2: REAL ENTITY TRACKING (PLAYERS + ENTITIES, PAINT SKETCH STYLE!)
    ----------------------------------------------------------------------------
    for i = 1, #C.ents do
        local it = C.ents[i]
        local e  = it.e
        if okE(e) then
            local bx, by, bw, bh = projectOBB(e, it.mn, it.mx)
            if bx and bw > 8 and bh > 8 and bw < sw * 0.9 and bh < sh * 0.9 then
                local distU = mFloor(eyeP:getDistance(e:getPos()))
                local jx = (mad > 0.20) and mRand(-mad * 14, mad * 14) or 0
                local jy = (mad > 0.20) and mRand(-mad * 10, mad * 10) or 0
                bx, by = mFloor(bx + jx), mFloor(by + jy)
                bw, bh = mFloor(bw), mFloor(bh)

                local isPly = (it.kind == 1)
                local colMain = isPly and P.blk or P.wht
                local colText = isPly and P.blk or P.wht

                -- Chromatic RGB ghost frame on high madness!
                if mad > 0.30 then
                    local off = mFloor(2 + mad * 10)
                    rCol(P.cyn); rOut(bx - off, by, bw, bh, 1)
                    rCol(P.mag); rOut(bx + off, by, bw, bh, 1)
                end

                -- Main bounding box (exact Paint sketch look: bold black for players, white for entities!)
                if isPly then
                    rCol(P.whtDim); rOut(bx - 1, by - 1, bw + 2, bh + 2, 1)
                end
                rCol(colMain); rOut(bx, by, bw, bh, 2)

                -- Callout horizontal line + class & coordinates!
                local cxBox = bx + mFloor(bw * 0.5)
                local cyBox = by + mFloor(bh * 0.5)
                local goLeft = (cxBox > sw * 0.62)
                local lx1 = goLeft and bx or (bx + bw)
                local lx2 = goLeft and (bx - 135) or (bx + bw + 135)
                local ly  = by + mFloor(bh * 0.38)
                rLine(lx1, ly, lx2, ly)

                -- Corrupted coordinates appear progressively as HP drops!
                local sDist = glitchText(tostring(distU), mad * 0.65, it.seed + 1)
                local sX    = glitchText(string.format("%03d", clamp(mFloor(cxBox), 0, 9999)), mad, it.seed + 2)
                local sY    = glitchText(string.format("%d",   clamp(mFloor(cyBox), 0, 9999)), mad, it.seed + 3)
                local lTop  = (mad > 0.68 and ((it.seed + mFloor(now * 10)) % 5 == 0)) and "class ???" or it.lbl
                local lBot  = isPly and (sDist .. " units X" .. sX .. " Y" .. sY) or (sDist .. " units x" .. sX .. " y " .. sY)

                local tx = goLeft and lx2 or (lx1 + 6)
                -- Crisp readability backing only when needed, keeping the clean raw aesthetic
                if isPly then
                    rCol(P.whtDim); rRect(tx - 2, ly - 17, 138, 16)
                    rCol(P.whtDim); rRect(tx - 2, ly + 2,  148, 15)
                else
                    rCol(P.blkBg);  rRect(tx - 2, ly - 17, 156, 16)
                    rCol(P.blkBg);  rRect(tx - 2, ly + 2,  156, 15)
                end

                rCol(colText)
                rFont(fLbl);   rTxt(tx, ly - 17, lTop, 0)
                rFont(fCoord); rTxt(tx, ly + 3,  lBot, 0)

                if mad > 0.25 then
                    rCol(P.wht)
                    drawCornerBox(bx - 5, by - 5, bw + 10, bh + 10, 12, 2)
                    webPts[#webPts + 1] = { x = cxBox, y = cyBox, w = bw, h = bh }
                end
            end
        end
    end

    ----------------------------------------------------------------------------
    -- LAYER 3: BREAKCORE OPENCV CORNER SWARM + DASHED WHITE WEB (VIDEO 1 & 2!)
    ----------------------------------------------------------------------------
    if mad > 0.22 then
        local swarmN = clamp(mFloor((mad - 0.18) * 11), 1, 9)
        local tick   = mFloor(now * (7 + mad * 16))
        rFont(fCoord)
        for k = 1, swarmN do
            local h1 = (k * 197 + tick * 53) % 1000
            local h2 = (k * 313 + tick * 71) % 1000
            local px = mFloor((h1 / 1000) * (sw - 140) + 70)
            local py = mFloor((h2 / 1000) * (sh - 120) + 60)
            local pw = 36 + (h1 % 88)
            local ph = 32 + (h2 % 76)

            rCol(P.wht)
            drawCornerBox(px - mFloor(pw * 0.5), py - mFloor(ph * 0.5), pw, ph, 11, 2)
            rTxt(px - mFloor(pw * 0.5) + 4, py - 6, string.format("x:%d y:%d", px, py), 0)
            webPts[#webPts + 1] = { x = px, y = py, w = pw, h = ph }
        end

        -- Connect tracking nodes with dashed white lines!
        rCol(P.wht)
        for i = 1, mMin(#webPts - 1, 14) do
            local a, b = webPts[i], webPts[i + 1]
            if a and b then drawDashedLine(a.x, a.y, b.x, b.y, 10) end
        end
    end

    ----------------------------------------------------------------------------
    -- LAYER 4: DAMAGE INTAKE SCREEN TEARS & NEON OVERDRIVE FLASH
    ----------------------------------------------------------------------------
    if now < C.tearUntil or mad > 0.62 then
        local tearN = (now < C.tearUntil) and clamp(mFloor(4 + C.dmgShock * 12), 4, 14) or clamp(mFloor((mad - 0.60) * 14), 1, 6)
        local tick  = mFloor(now * 32)
        for t = 1, tearN do
            local hs = (t * 251 + tick * 89) % 1000
            local ty = mFloor((hs / 1000) * sh)
            local th = 2 + (hs % (now < C.tearUntil and 26 or 12))
            local tx = ((hs % 13) - 6) * 28
            if C.useRT and rtReady and C.rtCaptured and render.setRenderTargetTexture and render.drawTexturedRectUV and (t % 2 == 0) then
                pcall(function()
                    render.setRenderTargetTexture(RT_NAME)
                    rCol(NEON[((hs + tick) % #NEON) + 1])
                    local v1 = clamp(ty / sh, 0.0, 0.98)
                    local v2 = clamp((ty + th) / sh, v1 + 0.002, 1.0)
                    render.drawTexturedRectUV(tx, ty, sw, th, 0, v1, 1, v2)
                    if render.setTexture then render.setTexture() end
                end)
            else
                rCol(NEON_SOFT[((hs + tick) % #NEON_SOFT) + 1])
                rRect(0, ty, sw, th)
            end
        end
    end

    if now < C.flashUntil then
        rCol(NEON_SOFT[C.flashColIdx] or NEON_SOFT[1])
        rRect(0, 0, sw, sh)
    end

    ----------------------------------------------------------------------------
    -- LAYER 5: MINIMAL NEURAL IMPLANT TELEMETRY TAG (TOP-LEFT, TINY & CLEAN)
    ----------------------------------------------------------------------------
    local bx, by = 18, 18
    rCol(P.blkBg); rRect(bx, by, 212, 46)
    rCol(mad > 0.60 and P.mag or (mad > 0.25 and P.cyn or P.grn))
    rOut(bx, by, 212, 46, 1)
    rRect(bx, by, 3, 46)

    rFont(fMicro)
    local stTxt = (mad > 0.72) and "NEURAL_LINK // CRITICAL_DESYNC" or ((mad > 0.28) and "NEURAL_LINK // UNSTABLE" or "NEURAL_LINK // SYNC_OK")
    rTxt(bx + 10, by + 6, stTxt, 0)
    rCol(P.wht)
    rTxt(bx + 10, by + 22, string.format("HP:%d  AR:%d  SHZ:%d%%  ENT:%d", C.hp, C.armor, mFloor(mad * 100), #C.ents), 0)
    -- Madness bar
    rCol(P.blk); rRect(bx + 10, by + 38, 192, 4)
    rCol(mad > 0.60 and P.mag or (mad > 0.25 and P.cyn or P.grn))
    rRect(bx + 10, by + 38, mFloor(192 * clamp(mad, 0, 1)), 4)
end)

local function cleanCli()
    if timer.exists and timer.exists("BCI_AudLoad") then pcall(timer.remove, "BCI_AudLoad") end
    for _, s in pairs(C.snd) do if okE(s) then pcall(s.setVolume, s, 0); pcall(s.stop, s) end end
end
hook.add("deinitialize", "BCI_CliDe",  cleanCli)
hook.add("removed",      "BCI_CliRem", cleanCli)

