-- oink.industries
-- lua source: addons/floridarp_jour_nuit/lua/autorun/floridarp_jour_nuit.lua
-- Florida RP - Heure francaise / Jour & Nuit v1.1.
-- Autonome, aucune modification de DarkRP, VCMod ou de l'inventaire.
local PREFIX = "FloridaRP.JourNuit."
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("floridarp_jour_nuit/sh_clock.lua")
end
local Clock = include("floridarp_jour_nuit/sh_clock.lua")

-- CONFIGURATION SERVEUR. Redemarrer apres modification.
local CONFIG = {
    LATITUDE = 48.8566,       -- Paris : reference publique pour les saisons
    LONGITUDE = 2.3522,
    MAP_LIGHT = true,         -- modulation des lumieres precalculees de la map
    CUSTOM_SKY = true,        -- remplacement visuel du ciel 2D
    HIDE_MAP_SUN = true,      -- evite un deuxieme soleil fixe sur la map
    NIGHT_BRIGHTNESS = 1,     -- nuit profonde (b) ; 2 ou 3 si trop sombre
    NIGHT_SCREEN_DARKEN = 0.035, -- correction visuelle legere de nuit (0 = off)
    DAY_BRIGHTNESS = 12,
    UPDATE_SECONDS = 15
}
local function getInt(name, default) return GetGlobalInt(PREFIX .. name, default) end
local function getFloat(name, default) return GetGlobalFloat(PREFIX .. name, default) end
local function getBool(name, default) return GetGlobalBool(PREFIX .. name, default) end

if SERVER then
    local testMode = "auto"
    local ready = false
    local nightBrightness = CONFIG.NIGHT_BRIGHTNESS
    local lastStyle, revision = nil, 0
    local lastMinute, lastPhase, lastTest
    local function hideOriginalSun()
        if not CONFIG.CUSTOM_SKY or not CONFIG.HIDE_MAP_SUN then return end
        for _, ent in ipairs(ents.FindByClass("env_sun")) do
            if IsValid(ent) then ent:Fire("TurnOff", "", 0) end
        end
    end

    local function publishClock(now, force)
        local localTime = Clock.FrenchTime(now)
        local minute = localTime.hour * 60 + localTime.min
        if force or lastMinute ~= minute then
            SetGlobalInt(PREFIX .. "minute", minute)
            lastMinute = minute
        end
    end

    local function update(force)
        if not ready then return end
        local now = os.time()
        publishClock(now, force)
        local altitude, east, north, up = Clock.Sun(now, CONFIG.LATITUDE, CONFIG.LONGITUDE)
        if testMode == "jour" then
            altitude, east, north, up = 45, 0, -0.707107, 0.707107
        elseif testMode == "nuit" then
            altitude, east, north, up = -35, 0, -0.819152, -0.573576
        end
        local phase = Clock.Phase(altitude, east)
        local dayFraction = Clock.Smooth(-8, 8, altitude)
        SetGlobalBool(PREFIX .. "active", true)
        SetGlobalBool(PREFIX .. "sky", CONFIG.CUSTOM_SKY)
        SetGlobalBool(PREFIX .. "mapLight", CONFIG.MAP_LIGHT)
        if force or lastPhase ~= phase then
            SetGlobalInt(PREFIX .. "phase", phase)
            lastPhase = phase
        end
        if force or lastTest ~= testMode then
            SetGlobalBool(PREFIX .. "test", testMode ~= "auto")
            lastTest = testMode
        end
        SetGlobalFloat(PREFIX .. "altitude", altitude)
        SetGlobalFloat(PREFIX .. "nightScreenDarken", math.Clamp(CONFIG.NIGHT_SCREEN_DARKEN, 0, 0.08))
        SetGlobalVector(PREFIX .. "sun", Vector(east, north, up))

        local night = math.Clamp(nightBrightness, 1, 12)
        local day = math.Clamp(CONFIG.DAY_BRIGHTNESS, night, 25)
        local style = math.floor(night + (day - night) * dayFraction + 0.5)
        if CONFIG.MAP_LIGHT and (force or lastStyle ~= style) then
            engine.LightStyle(0, string.char(97 + style))
            lastStyle = style
            revision = revision + 1
            SetGlobalInt(PREFIX .. "lightRevision", revision)
        end
    end

    local function initialize()
        if ready then return end
        ready = true
        hideOriginalSun()
        update(true)
        timer.Create(PREFIX .. "update", math.max(5, CONFIG.UPDATE_SECONDS), 0, function()
            update(false)
        end)
        timer.Create(PREFIX .. "clock", 1, 0, function()
            publishClock(os.time(), false)
        end)
        print("[Florida RP] Jour/Nuit v1.1 : heure de France, mode " .. testMode .. ".")
    end

    hook.Add("InitPostEntity", PREFIX .. "init", initialize)
    hook.Add("PostCleanupMap", PREFIX .. "cleanup", function()
        if ready then timer.Simple(0.5, function() hideOriginalSun() update(true) end) end
    end)
    -- Convient aussi au rechargement Lua de l'addon sur une map deja chargee.
    timer.Simple(1, function()
        if not ready and #ents.GetAll() > 0 then initialize() end
    end)

    local function reply(ply, text)
        if IsValid(ply) then ply:ChatPrint(text) else print(text) end
    end
    concommand.Add("floridarp_journuit_test", function(ply, _, args)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local mode = string.lower(args[1] or "")
        if mode ~= "auto" and mode ~= "jour" and mode ~= "nuit" then
            reply(ply, "[Florida RP] Usage : floridarp_journuit_test jour|nuit|auto")
            return
        end
        testMode = mode
        update(true)
        reply(ply, "[Florida RP] Mode jour/nuit : " .. mode .. ". L'heure francaise reste reelle.")
    end)
    concommand.Add("floridarp_journuit_luminosite", function(ply, _, args)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local value = tonumber(args[1])
        if not value or value < 1 or value > 12 or value ~= math.floor(value) then
            reply(ply, "[Florida RP] Usage : floridarp_journuit_luminosite 1-12")
            return
        end
        nightBrightness = value
        update(true)
        reply(ply, "[Florida RP] Luminosite nocturne : " .. value .. " (jusqu'au redemarrage).")
    end)
    concommand.Add("floridarp_journuit_info", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local t, offset = Clock.FrenchTime(os.time())
        local altitude = Clock.Sun(os.time(), CONFIG.LATITUDE, CONFIG.LONGITUDE)
        reply(ply, string.format("[Florida RP] France %02d:%02d UTC+%d | soleil reel %.1f deg | mode %s | style %s",
            t.hour, t.min, offset, altitude, testMode, tostring(lastStyle)))
    end)
    return
end

-- CLIENT : horloge discrete, ciel et rafraichissement de l'eclairage.
-- Ces cvars ne changent que l'affichage local de l'horloge.
local hudEnabled = CreateClientConVar("floridarp_horloge", "1", true, false, "Afficher l'horloge Florida RP", 0, 1)
local hudX = CreateClientConVar("floridarp_horloge_x", "0.5", true, false, "Centre horizontal de l'horloge (0 a 1)", 0, 1)
local hudY = CreateClientConVar("floridarp_horloge_y", "0.025", true, false, "Position verticale de l'horloge (0 a 1)", 0, 1)
surface.CreateFont("FloridaRP.JN.Hour", {font = "Roboto", size = 25, weight = 800, antialias = true})
surface.CreateFont("FloridaRP.JN.Phase", {font = "Roboto", size = 11, weight = 650, antialias = true})
local phases = {[0] = "NUIT", [1] = "AUBE", [2] = "JOUR", [3] = "CRÉPUSCULE"}
local colors = {
    [0] = Color(135, 174, 245), [1] = Color(255, 195, 139),
    [2] = Color(251, 220, 137), [3] = Color(250, 159, 119)
}
local bg = Color(13, 20, 33, 225)
local white = Color(243, 246, 250)
hook.Add("HUDPaint", PREFIX .. "clock", function()
    if not getBool("active", false) or not hudEnabled:GetBool() then return end
    local minute = getInt("minute", -1)
    if minute < 0 then return end
    local phase = getInt("phase", 0)
    local w, h = 146, 52
    local x = math.floor(math.Clamp(ScrW() * hudX:GetFloat() - w / 2, 0, math.max(0, ScrW() - w)))
    local y = math.floor(math.Clamp(ScrH() * hudY:GetFloat(), 0, math.max(0, ScrH() - h)))
    draw.RoundedBox(8, x, y, w, h, bg)
    local accent = colors[phase] or colors[0]
    draw.RoundedBox(1, x + 12, y + 9, 3, h - 18, accent)
    draw.SimpleText(string.format("%02d:%02d", math.floor(minute / 60), minute % 60),
        "FloridaRP.JN.Hour", x + w / 2 + 3, y + 16, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local label = phases[phase] or phases[0]
    if getBool("test", false) then label = "TEST · " .. label end
    draw.SimpleText(label, "FloridaRP.JN.Phase", x + w / 2 + 3, y + 37, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Regenerer les lightmaps uniquement si le serveur a change de style.
-- Pas de recalcul sur chaque image.
local lastRevision = -1
local nextCheck = 0
hook.Add("Think", PREFIX .. "lightmaps", function()
    if RealTime() < nextCheck then return end
    nextCheck = RealTime() + 1
    if not getBool("active", false) or not getBool("mapLight", false) then return end
    local rev = getInt("lightRevision", 0)
    if rev <= 0 or rev == lastRevision then return end
    lastRevision = rev
    timer.Create(PREFIX .. "refresh", 0.65, 1, function()
        if render.RedownloadAllLightmaps then render.RedownloadAllLightmaps() end
    end)
end)

-- Le ciel utilise le shader natif de GMod, sans changer sv_skyname,
-- sans texture externe et sans supprimer la geometrie de skybox 3D.
local skyMaterial = CreateMaterial("floridarp_dynamic_sky_v11", "g_Sky", {
    ["$topcolor"] = "[0.18 0.39 0.77]", ["$bottomcolor"] = "[0.66 0.82 0.95]",
    ["$fadebias"] = "0.8", ["$hdrscale"] = "0.75",
    ["$sunnormal"] = "[0 0 1]", ["$duskcolor"] = "[0.95 0.39 0.20]",
    ["$duskscale"] = "1.1", ["$duskintensity"] = "0",
    ["$suncolor"] = "[1 0.94 0.76]", ["$sunsize"] = "0.13",
    ["$startexture"] = "skybox/starfield", ["$starfade"] = "0",
    ["$starscale"] = "1", ["$starpos"] = "0", ["$starlayers"] = "1"
})
local nightTop, nightBottom = Vector(0.004, 0.008, 0.019), Vector(0.018, 0.030, 0.055)
local dayTop, dayBottom = Vector(0.20, 0.43, 0.83), Vector(0.70, 0.84, 0.96)
local twilight = Vector(0.58, 0.25, 0.28)
local dawnColor = Vector(1, 0.46, 0.23)
local daySun = Vector(1.0, 0.96, 0.81)
local zero = Vector(0, 0, 0)
local huge = Vector(1500, 1500, 1500)
local negative = Vector(-1500, -1500, -1500)
local zeroAngle = Angle(0, 0, 0)
local lastAltitude, lastDirection, nextSky = nil, nil, 0

hook.Add("PostDraw2DSkyBox", PREFIX .. "sky", function()
    if not getBool("active", false) or not getBool("sky", false) then return end
    if not skyMaterial or skyMaterial:IsError() then return end
    if RealTime() >= nextSky then
        nextSky = RealTime() + 0.5
        local altitude = getFloat("altitude", 15)
        local direction = GetGlobalVector(PREFIX .. "sun", Vector(0, 0, 1))
        if lastAltitude ~= altitude or lastDirection ~= direction then
            lastAltitude, lastDirection = altitude, direction
            local day = Clock.Smooth(-9, 12, altitude)
            local glow = Clock.Smooth(-10, -1, altitude) * (1 - Clock.Smooth(1, 13, altitude))
            local top = LerpVector(day, nightTop, dayTop)
            local bottom = LerpVector(day, nightBottom, dayBottom)
            bottom = LerpVector(glow * 0.52, bottom, twilight)
            skyMaterial:SetVector("$topcolor", top)
            skyMaterial:SetVector("$bottomcolor", bottom)
            skyMaterial:SetVector("$duskcolor", dawnColor)
            skyMaterial:SetFloat("$duskintensity", glow * 0.65)
            skyMaterial:SetFloat("$starfade", 1 - Clock.Smooth(-12, -3, altitude))
            skyMaterial:SetVector("$sunnormal", direction)
            skyMaterial:SetVector("$suncolor", LerpVector(Clock.Smooth(-1, 11, altitude), dawnColor, daySun))
            skyMaterial:SetFloat("$sunsize", 0.13 * Clock.Smooth(-5, 0, altitude))
        end
    end
    -- Cube dessine vers l'interieur derriere le decor de la skybox.
    render.OverrideDepthEnable(true, false)
    cam.Start3D(zero, EyeAngles())
    render.SetMaterial(skyMaterial)
    render.DrawBox(zero, zeroAngle, huge, negative, white)
    cam.End3D()
    render.OverrideDepthEnable(false, false)
end)

-- Assombrissement modere de l'image 3D, uniquement de nuit.
-- Ne modifie ni les lampes de la carte, ni le HUD. Progression avec le soleil.
local nightColor = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0
}
hook.Add("RenderScreenspaceEffects", PREFIX .. "nightDarken", function()
    if not getBool("active", false) then return end
    local strength = getFloat("nightScreenDarken", 0)
    if strength <= 0 then return end
    local night = 1 - Clock.Smooth(-10, -2, getFloat("altitude", 15))
    if night <= 0 then return end
    nightColor["$pp_colour_brightness"] = -strength * night
    DrawColorModify(nightColor)
end)

