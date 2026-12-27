-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_ctf_flag/cl_init.lua
include("shared.lua")

local MAX_FLAG_DIST_SQR = 1200 * 1200
local MAX_HUD_DIST_SQR = 600 * 600
local FLAG_HUD_Z_OFFSET = 128
local FLAG_HUD_TOP_CLEARANCE = 18
local FLAG_HUD_INDOOR_Z = 78
local FLAG_HUD_INDOOR_PULL = 9
local FLAG_SLIDE_SPAN = 74
local CARD_WIDTH = 356
local CARD_HALF_W = 178
local CARD_HEIGHT = 96
local CARD_BAR_X = -160
local CARD_BAR_W = 320
local CARD_BAR_Y = -15
local CARD_BAR_H = 4

local FLAG_MODEL_SUFFIX = "mg_ctf/flag.mdl"
local FLAG_BASETEX = "marnal/avant_postes/toju/mg_ctf/mgctf_flag1"

local FLAG_MAT_NAMES = {
    france = "!paradox_mrp_ctf_flag_france_v1",
    russie = "!paradox_mrp_ctf_flag_russie_v1",
    neutral = "!paradox_mrp_ctf_flag_neutral_v1",
}

local FLAG_MAT_TINTS = {
    france = "[0.25 0.56 0.96]",
    russie = "[0.55 0.68 0.38]",
    neutral = "[0.72 0.75 0.78]",
}

local flagMaterialsReady = false

if isfunction(CreateMaterial) then
    for key, tint in pairs(FLAG_MAT_TINTS) do
        CreateMaterial(string.sub(FLAG_MAT_NAMES[key], 2), "VertexLitGeneric", {
            ["$basetexture"] = FLAG_BASETEX,
            ["$color2"] = tint,
            ["$model"] = 1,
            ["$nocull"] = 1,
        })
    end

    flagMaterialsReady = true
end

local colBg = Color(16, 20, 25, 230)
local colTopVeilFR = Color(32, 42, 52, 86)
local colTopVeilRU = Color(36, 45, 33, 86)
local colText = Color(242, 246, 249, 255)
local colMuted = Color(166, 177, 188, 255)
local colContested = Color(222, 197, 139, 255)
local colTrackFR = Color(48, 61, 72, 255)
local colTrackRU = Color(51, 62, 48, 255)

local ACCENT_UPPER = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É",
    ["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
    ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ", ["æ"] = "Æ",
}

local function toUpperFR(value)
    if not isstring(value) or value == "" then return "" end

    return (string.upper(value):gsub("[\195\197][\128-\191]", ACCENT_UPPER))
end

local vecFlagMin = Vector(2, -1, 34)
local vecFlagLocal = Vector(2, -1, 34)
local vecFlagBoneOffset = Vector(0, 0, 0)
local vecCardPos = Vector(0, 0, 0)
local vecTraceStart = Vector(0, 0, 0)
local vecTraceEnd = Vector(0, 0, 0)
local traceSpec = {
    start = vecTraceStart,
    endpos = vecTraceEnd,
    mask = MASK_SOLID_BRUSHONLY,
}
local cardAng = Angle(0, 0, 90)

local colBlue = Color(31, 59, 147)
local colWhite = Color(246, 248, 250)
local colRed = Color(207, 54, 64)
local colNeutA = Color(130, 138, 150)
local colNeutB = Color(165, 172, 184)

local function syncFlagPalette()
    local colors = Paradox and Paradox.UI and Paradox.UI.Theme and Paradox.UI.Theme.colors
    if not istable(colors) then return end

    if colors.canvas then
        colBg.r, colBg.g, colBg.b, colBg.a = colors.canvas.r, colors.canvas.g, colors.canvas.b, 230
    end

    if colors.text then
        colText.r, colText.g, colText.b, colText.a = colors.text.r, colors.text.g, colors.text.b, 255
    end
end

syncFlagPalette()

if hook and hook.Add then
    hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:FlagHUDPalette", syncFlagPalette)
    hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:FlagHUDTheme", syncFlagPalette)
end

local function getFactionPalette(factionID)
    if factionID == "france" then
        return colBlue, colWhite, colRed
    end

    if factionID == "russie" then
        return colWhite, colBlue, colRed
    end

    return colNeutA, colNeutB, colNeutA
end

local function getFlagMaterialName(factionID)
    if factionID == "france" or factionID == "russie" then
        return FLAG_MAT_NAMES[factionID]
    end

    local fac = ParadoxMRP and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)

    if fac and fac.coalition == "west" then
        return FLAG_MAT_NAMES.france
    end

    if fac and fac.coalition == "east" then
        return FLAG_MAT_NAMES.russie
    end

    return FLAG_MAT_NAMES.neutral
end

local function drawFallbackFlagStripes(activeFaction, c1, c2, c3, x0)
    if activeFaction == "france" then
        if x0 == 0 then
            surface.SetDrawColor(c1)
            surface.DrawRect(0, 0, 36, 66)
            surface.SetDrawColor(c2)
            surface.DrawRect(36, 0, 36, 66)
            surface.SetDrawColor(c3)
            surface.DrawRect(72, 0, 36, 66)
        else
            surface.SetDrawColor(c3)
            surface.DrawRect(x0, 0, 36, 66)
            surface.SetDrawColor(c2)
            surface.DrawRect(x0 + 36, 0, 36, 66)
            surface.SetDrawColor(c1)
            surface.DrawRect(x0 + 72, 0, 36, 66)
        end

        return
    end

    surface.SetDrawColor(c1)
    surface.DrawRect(x0, 0, 108, 22)
    surface.SetDrawColor(c2)
    surface.DrawRect(x0, 22, 108, 22)
    surface.SetDrawColor(c3)
    surface.DrawRect(x0, 44, 108, 22)
end

local function resolveHudPlacement(ent, pos)
    if ent._hudZOffset
        and ent._hudPosX == pos.x
        and ent._hudPosY == pos.y
        and ent._hudPosZ == pos.z then
        return ent._hudZOffset, ent._hudPull
    end

    local obbTop = FLAG_HUD_Z_OFFSET

    if ent.OBBMaxs then
        local maxs = ent:OBBMaxs()

        if maxs and maxs.z and maxs.z > 32 then
            obbTop = maxs.z
        end
    end

    local topZ = obbTop + FLAG_HUD_TOP_CLEARANCE
    local zOffset = topZ
    local pull = 0

    if util and isfunction(util.TraceLine) and MASK_SOLID_BRUSHONLY then
        vecTraceStart.x, vecTraceStart.y, vecTraceStart.z = pos.x, pos.y, pos.z + 48
        vecTraceEnd.x, vecTraceEnd.y, vecTraceEnd.z = pos.x, pos.y, pos.z + topZ + 16
        local tr = util.TraceLine(traceSpec)

        if tr and tr.Hit then
            zOffset = math.Clamp(tr.HitPos.z - pos.z - 22, 64, FLAG_HUD_INDOOR_Z)
            pull = FLAG_HUD_INDOOR_PULL
        end
    end

    ent._hudPosX, ent._hudPosY, ent._hudPosZ = pos.x, pos.y, pos.z
    ent._hudZOffset = zOffset
    ent._hudPull = pull

    return zOffset, pull
end

function ENT:Draw()
    local mdl = self.GetModel and self:GetModel() or ""

    if self._cachedModel ~= mdl then
        self._cachedModel = mdl
        local lowerMdl = isstring(mdl) and string.lower(mdl) or ""
        self._isClothFlagModel = string.find(lowerMdl, FLAG_MODEL_SUFFIX, 1, true) ~= nil
        self._appliedFlagMat = nil
        self._hudZOffset = nil
        self._boneFlagRoot = self._isClothFlagModel and self:LookupBone("flag_root") or nil
        self._lastBoneStep = nil
        self._smoothProgress = nil
    end

    local owner = self:GetOwnerFaction()
    local raider = self:GetRaiderFaction()
    local activeFaction = owner ~= "" and owner or raider
    local rawProgress = math.Clamp(self:GetProgress(), 0, 1)

    if self._isClothFlagModel then
        if flagMaterialsReady then
            local matName = getFlagMaterialName(activeFaction)

            if self._appliedFlagMat ~= matName
                or (self.GetSubMaterial and self:GetSubMaterial(2) ~= matName) then
                self._appliedFlagMat = matName
                self:SetSubMaterial(2, matName)
                self:SetSubMaterial(3, matName)
            end
        end

        if self._boneFlagRoot then
            -- La progression n'arrive que tous les tickInterval (0,5 s) : extrapolation à la vitesse
            -- mesurée entre deux réceptions, écart absorbé en douceur, hauteur continue.
            local now = RealTime()
            local ctf = ParadoxMRP and ParadoxMRP.CapturePoints
            local interval = ctf and ctf.Config and ctf.Config.tickInterval or 0.5
            local state = self._smoothProgress

            if not istable(state) then
                state = {value = rawProgress, time = now, rate = 0, shown = rawProgress}
                self._smoothProgress = state
            end

            if rawProgress ~= state.value then
                local inst = (rawProgress - state.value) / math.max(now - state.time, interval * 0.5)
                if state.rate == 0 or (inst > 0) ~= (state.rate > 0) then
                    state.rate = inst
                else
                    state.rate = Lerp(0.5, state.rate, inst)
                end
                state.value, state.time = rawProgress, now
            elseif now - state.time > interval * 2.5 then
                state.rate = 0
            end

            local predicted = math.Clamp(state.value + state.rate * math.min(now - state.time, interval * 1.2), 0, 1)
            state.shown = state.shown + (predicted - state.shown) * math.min(1, math.min(FrameTime(), 0.1) * 10)

            local boneStep = (1 - state.shown) * -90

            if self._lastBoneStep == nil or math.abs(self._lastBoneStep - boneStep) > 0.01 then
                vecFlagBoneOffset.y = boneStep
                self:ManipulateBonePosition(self._boneFlagRoot, vecFlagBoneOffset, false)
                self._lastBoneStep = boneStep
            end
        end
    end

    self:DrawModel()

    local viewer = LocalPlayer()
    if not IsValid(viewer) then return end

    local pos = self:GetPos()
    local distSqr = viewer:GetPos():DistToSqr(pos)
    if distSqr > MAX_FLAG_DIST_SQR then return end

    local progress = rawProgress

    -- Drapeau 3D2D de repli (signpole001.mdl uniquement ; flag.mdl possède déjà son tissu 3D animé).
    if not self._isClothFlagModel then
        vecFlagLocal.x = vecFlagMin.x
        vecFlagLocal.y = vecFlagMin.y
        vecFlagLocal.z = vecFlagMin.z + FLAG_SLIDE_SPAN * progress
        local flagPos = self:LocalToWorld(vecFlagLocal)
        local flagAng = self:GetAngles()

        if flagAng.Forward then
            flagAng:RotateAroundAxis(flagAng:Forward(), 90)
        elseif flagAng.r ~= nil then
            flagAng.r = flagAng.r + 90
        end

        local c1, c2, c3 = getFactionPalette(activeFaction)

        cam.Start3D2D(flagPos, flagAng, 0.25)
            drawFallbackFlagStripes(activeFaction, c1, c2, c3, 0)
        cam.End3D2D()

        if flagAng.Right then
            flagAng:RotateAroundAxis(flagAng:Right(), 180)
        end

        cam.Start3D2D(flagPos, flagAng, 0.25)
            drawFallbackFlagStripes(activeFaction, c1, c2, c3, -108)
        cam.End3D2D()
    end

    if distSqr > MAX_HUD_DIST_SQR then return end

    local hudZOffset, hudPull = resolveHudPlacement(self, pos)
    vecCardPos.x = pos.x
    vecCardPos.y = pos.y
    vecCardPos.z = pos.z + hudZOffset

    local eyeAng = EyeAngles()

    if isfunction(EyePos) then
        local eyePos = EyePos()
        local dx = vecCardPos.x - eyePos.x
        local dy = vecCardPos.y - eyePos.y
        local dz = vecCardPos.z - eyePos.z

        if isfunction(eyeAng.Forward) then
            local fwd = eyeAng:Forward()

            if dx * fwd.x + dy * fwd.y + dz * fwd.z <= 0 then return end
        end

        local horizSqr = dx * dx + dy * dy
        cardAng.p = 0
        cardAng.y = (horizSqr >= 1)
            and (math.deg(math.atan2(-dy, -dx)) + 90)
            or ((eyeAng.y or 0) - 90)
        cardAng.r = 90

        if hudPull > 0 and horizSqr > 256 then
            local invDist = hudPull / math.sqrt(horizSqr)
            vecCardPos.x = vecCardPos.x - dx * invDist
            vecCardPos.y = vecCardPos.y - dy * invDist
        end
    else
        cardAng.p = 0
        cardAng.y = (eyeAng.y or 0) - 90
        cardAng.r = 90
    end

    local ctf = ParadoxMRP.CapturePoints
    local contested = self:GetContested()
    local useToStart = self:GetUseToStart()
    local stashed = self:GetStashedMoney()
    local viewerChar = viewer.GetChar and viewer:GetChar() or nil
    local viewerFaction = viewerChar and viewerChar.GetFaction and viewerChar:GetFaction() or ""
    local pct = math.floor(progress * 100)
    local canCollect = owner ~= "" and viewerFaction == owner and not contested
        and raider == "" and progress >= 1 and stashed > 0

    local rawName = self:GetZoneName()

    if self._cacheRawName ~= rawName then
        self._cacheRawName = rawName
        self._cachedTitle = toUpperFR(rawName)
    end

    if self._cacheOwner ~= owner
        or self._cacheRaider ~= raider
        or self._cachedPct ~= pct
        or self._cacheContested ~= contested
        or self._cacheUseToStart ~= useToStart
        or self._cacheStashed ~= stashed
        or self._cacheViewerFaction ~= viewerFaction
        or self._cacheCanCollect ~= canCollect then
        self._cacheOwner = owner
        self._cacheRaider = raider
        self._cachedPct = pct
        self._cacheContested = contested
        self._cacheUseToStart = useToStart
        self._cacheStashed = stashed
        self._cacheViewerFaction = viewerFaction
        self._cacheCanCollect = canCollect

        local ownerFac = ParadoxMRP.GetFaction(owner)

        if contested then
            self._cachedStatus = "CONTESTÉ   " .. pct .. " %"
        elseif canCollect and ownerFac then
            self._cachedStatus = toUpperFR(ownerFac.country or owner) .. "   100 %    [E]  COLLECTER"
        elseif ownerFac then
            self._cachedStatus = toUpperFR(ownerFac.country or owner) .. "   " .. pct .. " %"
        elseif raider ~= "" then
            local rFac = ParadoxMRP.GetFaction(raider)
            self._cachedStatus = "CAPTURE " .. toUpperFR(rFac and rFac.country or raider) .. "   " .. pct .. " %"
        else
            self._cachedStatus = useToStart and "LIBRE   [E]  ENGAGER" or "SECTEUR LIBRE   0 %"
        end
    end

    local accent = contested and colContested or (ctf and ctf.GetFactionColor(activeFaction) or colMuted)
    local hud = ParadoxMRP and ParadoxMRP.HUD
    local hudFonts = hud and hud._cl and hud._cl.hudFonts
    local theme = hud and hud.GetTheme and hud.GetTheme(viewer) or nil
    local isRU = theme and theme.id == "russie"
    local ui = Paradox and Paradox.UI
    local fontTitle = (hudFonts and hudFonts.sectorLg) or (ui and ui.GetFont("title")) or "DermaLarge"
    local fontMeta = (hudFonts and hudFonts.opMeta) or (ui and ui.GetFont("label14")) or "DermaDefaultBold"

    if theme and theme.canvas then
        colBg.r, colBg.g, colBg.b = theme.canvas.r, theme.canvas.g, theme.canvas.b
    end

    cam.Start3D2D(vecCardPos, cardAng, 0.1)
        surface.SetDrawColor(colBg)
        surface.DrawRect(-CARD_HALF_W, -CARD_HEIGHT, CARD_WIDTH, CARD_HEIGHT)

        surface.SetDrawColor(isRU and colTopVeilRU or colTopVeilFR)
        surface.DrawRect(-CARD_HALF_W, -CARD_HEIGHT, CARD_WIDTH, 42)

        draw.SimpleText(self._cachedTitle, fontTitle, 0, -CARD_HEIGHT + 13,
            colText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(self._cachedStatus, fontMeta, 0, -CARD_HEIGHT + 51,
            accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        surface.SetDrawColor(isRU and colTrackRU or colTrackFR)
        surface.DrawRect(CARD_BAR_X, CARD_BAR_Y, CARD_BAR_W, CARD_BAR_H)

        if progress > 0 then
            local fillW = math.floor(CARD_BAR_W * progress + 0.5)

            if fillW > 0 then
                surface.SetDrawColor(accent)
                surface.DrawRect(CARD_BAR_X, CARD_BAR_Y, fillW, CARD_BAR_H)
            end
        end
    cam.End3D2D()
end

