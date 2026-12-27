-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_ctf_tool/cl_init.lua
include("shared.lua")
local createMenuOpener = include("cl_menu.lua")

local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI
local CTF = ParadoxMRP.CapturePoints
local Config = CTF.Config

local STAGE_IDLE = 0
local STAGE_BOX_CORNER1 = 1
local STAGE_BOX_CORNER2 = 2
local STAGE_FLAG_PLACE = 3

local RADIUS_MIN = CTF.ToolRadiusMin or 120
local RADIUS_MAX = CTF.ToolRadiusMax or 2500
local RADIUS_STEP = CTF.ToolRadiusStep or 25
local NET_DEBOUNCE = 0.3
local BOX_Z_BELOW = 24
local BOX_Z_ABOVE = 180
local FLAG_AIM_RADIUS_SQR = 56 * 56

local RENDER_HOOK_ID = "ParadoxMRP:CTFToolRender3D"
local BIND_HOOK_ID = "ParadoxMRP:CTFToolWheel"
local KEY_HOOK_ID = "ParadoxMRP:CTFToolKeys"

-- Couleurs et vecteurs pré-alloués (zéro allocation dans les hooks de rendu).
local colHudBg = Color(14, 20, 27, 236)
local colHudBorder = Color(54, 68, 82, 240)
local colHudText = Color(242, 246, 249, 255)
local colHudMuted = Color(172, 188, 202, 255)
local colHudGold = Color(222, 197, 139, 255)
local colHudGreen = Color(87, 220, 171, 255)
local colHudCyan = Color(102, 210, 255, 255)
local colLabelBg = Color(12, 17, 23, 222)
local colExistingFill = Color(85, 173, 255, 28)
local colDraftFill = Color(87, 220, 171, 42)
local colDraftLine = Color(87, 220, 171, 240)
local colPreviewLine = Color(102, 210, 255, 190)
local colGhostFlag = Color(87, 220, 171, 165)
local colAimHighlight = Color(222, 197, 139, 255)

local tmpMin = Vector(0, 0, 0)
local tmpMax = Vector(0, 0, 0)
local tmpBeamTop = Vector(0, 0, 0)
local tmpLabelPos = Vector(0, 0, 0)
local tmpGhostPos = Vector(0, 0, 0)
local tmpGhostAng = Angle(0, 0, 0)
local tmpAimFilter = {}
local tmpAimSpec = {
    start = Vector(0, 0, 0),
    endpos = Vector(0, 0, 0),
    filter = tmpAimFilter,
}

local toolState = {
    stage = STAGE_IDLE,
    shape = "sphere",
    radius = 300,
    spherePos = nil,
    corner1 = nil,
    corner2 = nil,
    minPos = nil,
    maxPos = nil,
    flagPos = nil,
    editZoneID = nil,
    draftName = "",
    draftCaptureTime = Config.defaultCaptureTime or 20,
    draftDefaultFaction = "",
    draftUseToStart = false,
    lastSendAt = 0,
    hooksActive = false,
}

local ghostModel = nil
local activeMenu = nil
local menuRefreshFn = nil
local lastReloadAt = 0

local function syncToolPalette()
    local colors = UI and UI.Theme and UI.Theme.colors
    if not istable(colors) then return end

    if colors.window then
        colHudBg.r, colHudBg.g, colHudBg.b = colors.window.r, colors.window.g, colors.window.b
    end

    if colors.border then
        colHudBorder.r, colHudBorder.g, colHudBorder.b = colors.border.r, colors.border.g, colors.border.b
    end

    if colors.gold then
        colHudGold.r, colHudGold.g, colHudGold.b = colors.gold.r, colors.gold.g, colors.gold.b
        colAimHighlight.r, colAimHighlight.g, colAimHighlight.b = colors.gold.r, colors.gold.g, colors.gold.b
    end
end

syncToolPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:CTFToolPalette", syncToolPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:CTFToolTheme", syncToolPalette)

local function showToolFeedback(ok, message)
    if not isstring(message) or message == "" then return end

    if ParadoxMRP.Toast then
        ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Outil CTF", "ctf_tool")

        return
    end

    chat.AddText(ok and colHudGreen or colHudGold, "[CTF] ", colHudText, message)
end

local function isHoldingTool(ply)
    if not IsValid(ply) then return false end

    local wep = ply:GetActiveWeapon()

    return IsValid(wep) and wep:GetClass() == "mrp_ctf_tool"
end

local function destroyGhost()
    if IsValid(ghostModel) then
        ghostModel:Remove()
    end

    ghostModel = nil
end

local function ensureGhost()
    if IsValid(ghostModel) then return ghostModel end

    local mdl = util.IsValidModel(Config.flagModel) and Config.flagModel or Config.flagFallbackModel
    local ent = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
    if not IsValid(ent) then return nil end

    ent:SetMaterial("models/debug/debugwhite")
    ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
    ent:SetColor(colGhostFlag)
    ent:DrawShadow(false)
    ghostModel = ent

    return ent
end

local function computeAimTrace(ply)
    local startPos = ply:EyePos()
    local fwd = ply:EyeAngles():Forward()

    tmpAimSpec.start.x, tmpAimSpec.start.y, tmpAimSpec.start.z = startPos.x, startPos.y, startPos.z
    tmpAimSpec.endpos.x = startPos.x + fwd.x * 4096
    tmpAimSpec.endpos.y = startPos.y + fwd.y * 4096
    tmpAimSpec.endpos.z = startPos.z + fwd.z * 4096
    tmpAimFilter[1] = ply

    return util.TraceLine(tmpAimSpec)
end

local function updateGhostTransform(ply, tr)
    if toolState.stage ~= STAGE_FLAG_PLACE or not tr or not tr.Hit then
        destroyGhost()

        return nil
    end

    local ent = ensureGhost()
    if not IsValid(ent) then return nil end

    local mins = ent:OBBMins()
    local lift = mins and (-mins.z) or 0
    local hitPos = tr.HitPos
    local norm = tr.HitNormal

    tmpGhostPos.x = hitPos.x + norm.x * lift
    tmpGhostPos.y = hitPos.y + norm.y * lift
    tmpGhostPos.z = hitPos.z + norm.z * lift
    tmpGhostAng.p = 0
    tmpGhostAng.y = ply:EyeAngles().y
    tmpGhostAng.r = 0

    ent:SetPos(tmpGhostPos)
    ent:SetAngles(tmpGhostAng)

    return tmpGhostPos
end

local function findAimedZone(tr)
    if not tr then return nil end

    local hitEnt = tr.Entity

    if IsValid(hitEnt) then
        if hitEnt:GetClass() == "mrp_ctf_flag" and hitEnt.GetZoneID then
            return CTF.GetZone(hitEnt:GetZoneID())
        end

        local entIdx = hitEnt:EntIndex()

        for _, zone in pairs(CTF.Zones) do
            if zone.isOutpost and zone.flagEntIndex == entIdx then
                return zone
            end
        end
    end

    if not tr.Hit or not tr.HitPos then return nil end

    local hp = tr.HitPos
    local bestZone, bestSqr

    for _, zone in pairs(CTF.Zones) do
        local zp = zone.pos

        if zp and hp.z >= zp.z - 28 and hp.z <= zp.z + 185 then
            local dx = hp.x - zp.x
            local dy = hp.y - zp.y
            local horizSqr = dx * dx + dy * dy

            if horizSqr <= FLAG_AIM_RADIUS_SQR and (not bestSqr or horizSqr < bestSqr) then
                bestZone = zone
                bestSqr = horizSqr
            end
        end
    end

    return bestZone
end

local function cancelPlacement()
    toolState.stage = STAGE_IDLE
    toolState.spherePos = nil
    toolState.corner1 = nil
    toolState.corner2 = nil
    toolState.minPos = nil
    toolState.maxPos = nil
    toolState.flagPos = nil
    destroyGhost()
end

local function resetDraft()
    cancelPlacement()
    toolState.editZoneID = nil
    toolState.draftName = ""
    toolState.draftCaptureTime = Config.defaultCaptureTime or 20
    toolState.draftDefaultFaction = ""
    toolState.draftUseToStart = false
end

local function loadZoneIntoDraft(zone)
    cancelPlacement()

    if not zone then
        resetDraft()

        return
    end

    toolState.editZoneID = zone.id
    toolState.draftName = zone.name or zone.id
    toolState.shape = zone.shape == "box" and "box" or "sphere"
    toolState.radius = math.Clamp(math.floor(zone.radius or 300), RADIUS_MIN, RADIUS_MAX)
    toolState.draftCaptureTime = math.Clamp(math.floor(zone.captureTime or 20), 5, 300)
    toolState.draftDefaultFaction = zone.defaultFaction or ""
    toolState.draftUseToStart = zone.useToStart == true
    toolState.flagPos = Vector(zone.pos.x, zone.pos.y, zone.pos.z)
    toolState.spherePos = Vector(zone.pos.x, zone.pos.y, zone.pos.z)

    if zone.shape == "box" and zone.minPos and zone.maxPos then
        toolState.minPos = Vector(zone.minPos.x, zone.minPos.y, zone.minPos.z)
        toolState.maxPos = Vector(zone.maxPos.x, zone.maxPos.y, zone.maxPos.z)
    end
end

local function beginReposition3D()
    toolState.corner1 = nil
    toolState.corner2 = nil

    if toolState.shape == "box" then
        toolState.stage = STAGE_BOX_CORNER1
        showToolFeedback(true, "Placement AABB : clic gauche pour poser le 1er coin.")

        return
    end

    local ply = LocalPlayer()

    if IsValid(ply) then
        toolState.spherePos = ply:GetPos()
    end

    toolState.stage = STAGE_FLAG_PLACE
    showToolFeedback(true, "Placement Sphère : molette/+/- pour le rayon, clic gauche pour poser le mât.")
end

local function adjustRadius(delta)
    local nextVal = math.Clamp(toolState.radius + delta, RADIUS_MIN, RADIUS_MAX)
    if nextVal == toolState.radius then return end

    toolState.radius = nextVal
    surface.PlaySound("buttons/lightswitch2.wav")
end

local function canSendAction()
    local now = CurTime()
    if now < toolState.lastSendAt then return false end

    toolState.lastSendAt = now + NET_DEBOUNCE

    return true
end

local function sendSaveAction(payload)
    if not canSendAction() then
        showToolFeedback(false, "Patientez un instant avant de réessayer.")

        return false
    end

    local hasID = isstring(payload.zoneID) and payload.zoneID ~= ""
    local isBox = payload.shape == "box" and isvector(payload.minPos) and isvector(payload.maxPos)
    local hasFaction = isstring(payload.defaultFaction) and payload.defaultFaction ~= ""

    net.Start("ParadoxMRP:CTFToolAction")
    net.WriteUInt(CTF.ToolAction.SAVE, CTF.ToolActionBits)
    net.WriteBool(hasID)

    if hasID then
        net.WriteString(payload.zoneID)
    end

    net.WriteString(payload.name)
    net.WriteFloat(payload.pos.x)
    net.WriteFloat(payload.pos.y)
    net.WriteFloat(payload.pos.z)
    net.WriteBool(isBox)
    net.WriteUInt(math.Clamp(math.floor(payload.radius or 300), 64, 4096), 13)

    if isBox then
        net.WriteFloat(payload.minPos.x)
        net.WriteFloat(payload.minPos.y)
        net.WriteFloat(payload.minPos.z)
        net.WriteFloat(payload.maxPos.x)
        net.WriteFloat(payload.maxPos.y)
        net.WriteFloat(payload.maxPos.z)
    end

    net.WriteUInt(math.Clamp(math.floor(payload.captureTime or 20), 5, 300), 9)
    net.WriteBool(hasFaction)

    if hasFaction then
        net.WriteString(payload.defaultFaction)
    end

    net.WriteBool(payload.useToStart == true)
    net.SendToServer()

    return true
end

local function sendSimpleZoneAction(actionCode, zoneID)
    if not isstring(zoneID) or zoneID == "" then return false end

    if not canSendAction() then
        showToolFeedback(false, "Patientez un instant avant de réessayer.")

        return false
    end

    net.Start("ParadoxMRP:CTFToolAction")
    net.WriteUInt(actionCode, CTF.ToolActionBits)
    net.WriteString(zoneID)
    net.SendToServer()

    return true
end

local openToolMenu = createMenuOpener({
    state = toolState,
    radiusMin = RADIUS_MIN,
    radiusMax = RADIUS_MAX,
    boxZBelow = BOX_Z_BELOW,
    boxZAbove = BOX_Z_ABOVE,
    getMenu = function() return activeMenu end,
    setMenu = function(panel) activeMenu = panel end,
    getMenuRefresh = function() return menuRefreshFn end,
    setMenuRefresh = function(fn) menuRefreshFn = fn end,
    loadZoneIntoDraft = loadZoneIntoDraft,
    resetDraft = resetDraft,
    beginReposition3D = beginReposition3D,
    sendSaveAction = sendSaveAction,
    sendSimpleZoneAction = sendSimpleZoneAction,
})

local function cleanupToolHooks()
    destroyGhost()

    if not toolState.hooksActive then return end

    toolState.hooksActive = false
    hook.Remove("PostDrawTranslucentRenderables", RENDER_HOOK_ID)
    hook.Remove("PlayerBindPress", BIND_HOOK_ID)
    hook.Remove("PlayerButtonDown", KEY_HOOK_ID)
end

local function drawZoneWireframe(zone, isHighlighted)
    local col = isHighlighted and colAimHighlight or CTF.GetFactionColor(zone.ownerFaction)

    if zone.shape == "box" and zone.minPos and zone.maxPos then
        colExistingFill.r, colExistingFill.g, colExistingFill.b = col.r, col.g, col.b
        colExistingFill.a = isHighlighted and 46 or 24
        render.DrawBox(vector_origin, angle_zero, zone.minPos, zone.maxPos, colExistingFill)
        render.DrawWireframeBox(vector_origin, angle_zero, zone.minPos, zone.maxPos, col, true)
    else
        render.DrawWireframeSphere(zone.pos, zone.radius or 260, 20, 20, col, true)
    end

    tmpBeamTop.x, tmpBeamTop.y, tmpBeamTop.z = zone.pos.x, zone.pos.y, zone.pos.z + 130
    render.DrawLine(zone.pos, tmpBeamTop, col, true)
    render.DrawWireframeSphere(zone.pos, 10, 8, 8, col, true)
end

local function drawDraftPreview(ply, tr, aimedZone)
    if not tr or not tr.Hit then return end

    if toolState.stage == STAGE_IDLE then
        if toolState.shape == "sphere" and not aimedZone and not IsValid(activeMenu) then
            render.DrawWireframeSphere(tr.HitPos, toolState.radius, 20, 20, colPreviewLine, true)
            render.DrawWireframeSphere(tr.HitPos, 8, 8, 8, colPreviewLine, true)
        end

        return
    end

    if toolState.stage == STAGE_BOX_CORNER1 then
        render.DrawWireframeSphere(tr.HitPos, 12, 8, 8, colDraftLine, true)

        return
    end

    if toolState.stage == STAGE_BOX_CORNER2 and toolState.corner1 then
        local c1 = toolState.corner1
        local c2 = tr.HitPos

        tmpMin.x = math.min(c1.x, c2.x)
        tmpMin.y = math.min(c1.y, c2.y)
        tmpMin.z = math.min(c1.z, c2.z) - BOX_Z_BELOW
        tmpMax.x = math.max(c1.x, c2.x)
        tmpMax.y = math.max(c1.y, c2.y)
        tmpMax.z = math.max(c1.z, c2.z) + BOX_Z_ABOVE

        render.DrawBox(vector_origin, angle_zero, tmpMin, tmpMax, colDraftFill)
        render.DrawWireframeBox(vector_origin, angle_zero, tmpMin, tmpMax, colDraftLine, true)
        render.DrawWireframeSphere(c1, 10, 8, 8, colAimHighlight, true)
        render.DrawWireframeSphere(c2, 10, 8, 8, colDraftLine, true)

        return
    end

    if toolState.stage == STAGE_FLAG_PLACE then
        local ghostPos = updateGhostTransform(ply, tr)

        if toolState.shape == "box" and toolState.minPos and toolState.maxPos then
            render.DrawBox(vector_origin, angle_zero, toolState.minPos, toolState.maxPos, colDraftFill)
            render.DrawWireframeBox(vector_origin, angle_zero, toolState.minPos, toolState.maxPos, colDraftLine, true)
        elseif ghostPos then
            render.DrawWireframeSphere(ghostPos, toolState.radius, 22, 22, colDraftLine, true)
        end

        if ghostPos then
            tmpBeamTop.x, tmpBeamTop.y, tmpBeamTop.z = ghostPos.x, ghostPos.y, ghostPos.z + 135
            render.DrawLine(ghostPos, tmpBeamTop, colDraftLine, true)
        end
    end
end

local function installToolHooks()
    if toolState.hooksActive then return end

    toolState.hooksActive = true

    hook.Add("PostDrawTranslucentRenderables", RENDER_HOOK_ID, function(isDepth, isSkybox)
        if isDepth or isSkybox then return end

        local ply = LocalPlayer()

        if not isHoldingTool(ply) or not ply:Alive() then
            cleanupToolHooks()

            return
        end

        local tr = computeAimTrace(ply)
        local aimedZone = toolState.stage == STAGE_IDLE and findAimedZone(tr) or nil

        render.SetColorMaterial()

        for _, zone in pairs(CTF.Zones) do
            local highlight = (aimedZone == zone) or (toolState.editZoneID == zone.id)
            drawZoneWireframe(zone, highlight)
        end

        drawDraftPreview(ply, tr, aimedZone)
    end)

    hook.Add("PlayerBindPress", BIND_HOOK_ID, function(ply, bind, pressed)
        if not pressed or vgui.CursorVisible() then return end
        if not isHoldingTool(ply) or toolState.shape ~= "sphere" then return end
        if bind ~= "invprev" and bind ~= "invnext" then return end

        local activePlacement = toolState.stage == STAGE_FLAG_PLACE
        local shiftHeld = ply:KeyDown(IN_SPEED)
        if not activePlacement and not shiftHeld then return end

        local step = shiftHeld and activePlacement and (RADIUS_STEP * 4) or RADIUS_STEP
        adjustRadius(bind == "invprev" and step or -step)

        return true
    end, HOOK_HIGH)

    hook.Add("PlayerButtonDown", KEY_HOOK_ID, function(ply, button)
        if not IsFirstTimePredicted() or vgui.CursorVisible() then return end
        if not isHoldingTool(ply) or toolState.shape ~= "sphere" then return end

        local isPlus = button == KEY_PAD_PLUS or button == KEY_EQUAL
        local isMinus = button == KEY_PAD_MINUS or button == KEY_MINUS
        if not isPlus and not isMinus then return end

        local step = ply:KeyDown(IN_SPEED) and (RADIUS_STEP * 4) or RADIUS_STEP
        adjustRadius(isPlus and step or -step)
    end)
end

net.Receive("ParadoxMRP:CTFToolResult", function()
    local ok = net.ReadBool()
    local action = net.ReadUInt(CTF.ToolActionBits)
    local message = net.ReadString()
    local hasZoneID = net.ReadBool()
    local zoneID = hasZoneID and net.ReadString() or nil

    showToolFeedback(ok, message)

    if ok and action == CTF.ToolAction.SAVE then
        if zoneID then
            toolState.editZoneID = zoneID
        end

        cancelPlacement()
    elseif ok and action == CTF.ToolAction.DELETE and not hasZoneID then
        resetDraft()
    end

    if IsValid(activeMenu) and menuRefreshFn then
        menuRefreshFn()
    end
end)

-- Actions SWEP côté client (prédiction multi + support SinglePlayer via CallOnClient).
function SWEP:OnToolPrimary()
    local ply = self:GetOwner()
    if not IsValid(ply) or ply ~= LocalPlayer() then return end

    if not CTF.CanManageZones(ply) then
        showToolFeedback(false, "Permission paradoxmrp.ctf_manage requise.")

        return
    end

    local tr = computeAimTrace(ply)
    if not tr or not tr.Hit then return end

    if toolState.stage == STAGE_IDLE then
        local aimed = findAimedZone(tr)

        if aimed then
            surface.PlaySound("ui/buttonclick.wav")
            openToolMenu(aimed.id)

            return
        end

        if toolState.shape == "sphere" then
            toolState.spherePos = Vector(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
            toolState.stage = STAGE_FLAG_PLACE
            surface.PlaySound("ui/buttonclick.wav")

            return
        end

        toolState.corner1 = Vector(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
        toolState.corner2 = nil
        toolState.stage = STAGE_BOX_CORNER2
        surface.PlaySound("ui/buttonclick.wav")

        return
    end

    if toolState.stage == STAGE_BOX_CORNER1 then
        toolState.corner1 = Vector(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
        toolState.corner2 = nil
        toolState.stage = STAGE_BOX_CORNER2
        surface.PlaySound("ui/buttonclick.wav")

        return
    end

    if toolState.stage == STAGE_BOX_CORNER2 and toolState.corner1 then
        local c1 = toolState.corner1
        local c2 = tr.HitPos

        toolState.corner2 = Vector(c2.x, c2.y, c2.z)
        toolState.minPos = Vector(
            math.min(c1.x, c2.x),
            math.min(c1.y, c2.y),
            math.min(c1.z, c2.z) - BOX_Z_BELOW
        )
        toolState.maxPos = Vector(
            math.max(c1.x, c2.x),
            math.max(c1.y, c2.y),
            math.max(c1.z, c2.z) + BOX_Z_ABOVE
        )
        toolState.stage = STAGE_FLAG_PLACE
        surface.PlaySound("ui/buttonclick.wav")

        return
    end

    if toolState.stage == STAGE_FLAG_PLACE then
        local ghostPos = updateGhostTransform(ply, tr) or tr.HitPos
        toolState.flagPos = Vector(ghostPos.x, ghostPos.y, ghostPos.z)

        if toolState.shape == "sphere" then
            toolState.spherePos = Vector(ghostPos.x, ghostPos.y, ghostPos.z)
        end

        if toolState.draftName == "" then
            toolState.draftName = "Secteur " .. (table.Count(CTF.Zones) + 1)
        end

        toolState.stage = STAGE_IDLE
        destroyGhost()
        surface.PlaySound("buttons/button14.wav")
        openToolMenu(nil)
    end
end

function SWEP:OnToolSecondary()
    local ply = self:GetOwner()
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    if not CTF.CanManageZones(ply) then return end

    if toolState.stage ~= STAGE_IDLE then
        cancelPlacement()
        surface.PlaySound("ui/buttonclickrelease.wav")
        showToolFeedback(true, "Placement en cours annulé.")

        return
    end

    toolState.shape = toolState.shape == "sphere" and "box" or "sphere"
    surface.PlaySound("ui/buttonclick.wav")
end

function SWEP:OnToolReload()
    local ply = self:GetOwner()
    if not IsValid(ply) or ply ~= LocalPlayer() then return end

    local now = CurTime()
    if now < lastReloadAt then return end

    lastReloadAt = now + 0.35

    if not CTF.CanManageZones(ply) then
        showToolFeedback(false, "Permission paradoxmrp.ctf_manage requise.")

        return
    end

    local tr = computeAimTrace(ply)
    local aimed = findAimedZone(tr)
    surface.PlaySound("ui/buttonclick.wav")
    openToolMenu(aimed and aimed.id or nil)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.2)
    if not IsFirstTimePredicted() or game.SinglePlayer() then return end

    self:OnToolPrimary()
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.2)
    if not IsFirstTimePredicted() or game.SinglePlayer() then return end

    self:OnToolSecondary()
end

function SWEP:Reload()
    if not IsFirstTimePredicted() or game.SinglePlayer() then return end

    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end

    self:OnToolReload()
end

function SWEP:Deploy()
    if self:GetOwner() == LocalPlayer() then
        installToolHooks()

        if CTF.RequestSync then
            CTF.RequestSync(false)
        end
    end

    return true
end

function SWEP:Holster()
    cleanupToolHooks()

    return true
end

function SWEP:OnRemove()
    cleanupToolHooks()
end

hook.Add("ShutDown", "ParadoxMRP:CTFToolCleanup", cleanupToolHooks)

local function ensureZoneLabelCache(zone, fontMeta)
    local ver = CTF._zonesVersion or 0
    if zone._toolLabelVer == ver and zone._toolTag then return end

    zone._toolLabelVer = ver
    zone._toolTag = zone.isOutpost and ("[AP] " .. zone.name) or zone.name
    zone._toolInfo = (zone.shape == "box" and "Boîte AABB" or ("Sphère " .. zone.radius .. " u"))
        .. " · " .. (zone.captureTime or 20) .. " s"
    surface.SetFont(fontMeta)
    zone._toolW = math.max(surface.GetTextSize(zone._toolTag), 120) + 18
end

local function buildStepText(aimedZone)
    if toolState.stage == STAGE_IDLE then
        if aimedZone then
            return "Drapeau visé : " .. aimedZone.name .. " · Clic G : Éditer · R : Menu"
        end

        if toolState.shape == "sphere" then
            return "Clic G : Placer la zone · Clic D : Boîte AABB · Shift+Molette / +/- : Rayon"
        end

        return "Clic G : Poser le 1er coin AABB · Clic D : Passer en Sphère"
    end

    if toolState.stage == STAGE_BOX_CORNER1 then
        return "Étape 1/3 : Clic G pour poser le 1er coin AABB · Clic D : Annuler"
    end

    if toolState.stage == STAGE_BOX_CORNER2 then
        return "Étape 2/3 : Clic G pour poser le 2e coin AABB · Clic D : Annuler"
    end

    if toolState.shape == "box" then
        return "Étape 3/3 : Clic G pour placer le mât du drapeau · Clic D : Annuler"
    end

    return "Étape 2/2 : Clic G pour poser le mât · Molette / +/- : Rayon ("
        .. toolState.radius .. " u) · Clic D : Annuler"
end

-- HUD d'aide compact + étiquettes 2D des zones en monde réel.
function SWEP:DrawHUD()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    installToolHooks()

    local tr = computeAimTrace(ply)
    local aimedZone = toolState.stage == STAGE_IDLE and findAimedZone(tr) or nil
    local fontTitle = MRPUI.Font("action")
    local fontMeta = MRPUI.Font("meta")
    local fontSmall = MRPUI.Font("meta12")
    local sw, sh = ScrW(), ScrH()

    for _, zone in pairs(CTF.Zones) do
        local zp = zone.pos

        if zp then
            tmpLabelPos.x, tmpLabelPos.y, tmpLabelPos.z = zp.x, zp.y, zp.z + 104
            local screen = tmpLabelPos:ToScreen()

            if screen.visible and screen.x > -80 and screen.x < sw + 80
                and screen.y > -40 and screen.y < sh + 40 then
                ensureZoneLabelCache(zone, fontMeta)

                local isAimed = aimedZone == zone
                local col = isAimed and colAimHighlight or CTF.GetFactionColor(zone.ownerFaction)
                local tw = zone._toolW
                local lx = math.floor(screen.x - tw * 0.5)
                local ly = math.floor(screen.y - 38)

                R.Rect(lx, ly, tw, 34, 0, colLabelBg)
                R.Outline(lx, ly, tw, 34, 0, col, isAimed and 2 or 1)
                draw.SimpleText(zone._toolTag, fontMeta, screen.x, ly + 10,
                    colHudText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(zone._toolInfo, fontSmall, screen.x, ly + 24,
                    col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    if IsValid(activeMenu) then return end

    local u = UI.Scale
    local bw = u(540)
    local bh = u(92)
    local bx = math.floor((sw - bw) * 0.5)
    local by = sh - bh - u(104)

    R.Rect(bx, by, bw, bh, 0, colHudBg)
    R.Outline(bx, by, bw, bh, 0, colHudBorder, 1)
    R.Rect(bx, by, u(4), bh, 0, toolState.stage == STAGE_IDLE and colHudGold or colHudGreen)

    local modeBadge = toolState.shape == "box"
        and "BOÎTE AABB"
        or ("SPHÈRE · " .. toolState.radius .. " u")
    local headerText = "OUTIL CTF · CRÉATION"

    if toolState.editZoneID then
        local editLabel = toolState.draftName ~= "" and toolState.draftName or toolState.editZoneID
        headerText = "OUTIL CTF · ÉDITION (" .. editLabel .. ")"
    end

    draw.SimpleText(headerText, fontTitle, bx + u(16), by + u(12), colHudText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(modeBadge, fontMeta, bx + bw - u(14), by + u(14),
        toolState.shape == "box" and colHudCyan or colHudGold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(buildStepText(aimedZone), fontMeta, bx + u(16), by + u(42),
        colHudGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("[R] Ouvrir le menu de configuration & la liste des secteurs",
        fontSmall, bx + u(16), by + u(66), colHudMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

