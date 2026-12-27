-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/aradio/cl_init.lua
include("shared.lua")

-- Mesures du PRC-163 relatives au modèle, indépendantes de l’animation du poignet.
local width, height, scale = 136, 78, 0.015
local origin = Vector(16.1, -1.96, 1.39)
local face = Angle()
face:RotateAroundAxis(face:Right(), -157)
face:RotateAroundAxis(face:Up(), -73.3)
face:RotateAroundAxis(face:Forward(), -110.9)
local center = origin + (face:Forward() * width + face:Right() * height) * (scale * 0.5)
local basis = Matrix()
basis:SetAngles(face)
local inverse = basis:GetInverse()
local zeroPos, zeroAng = Vector(), Angle()
local canvasW, canvasH = 640, 384
local REST_DEPTH = 8
local DEFAULT_FOCUS_DEPTH = 3.5
local MIN_FOCUS_DEPTH = 0.7
local MAX_FOCUS_DEPTH = 8
local REST_SIDE_OFFSET = 1.8
local REST_DROP_OFFSET = 2.3
local REST_PITCH_TILT = 0
local REST_YAW_TILT = 0
local REST_ROLL_TILT = 0
local FOCUS_ANIM_SPEED = 14
local FOCUS_SNAP_EPS = 0.002
local FOCUS_SETTLE_THRESHOLD = 0.99
local FOCUS_DEPTH_REFINE = 0.25
local SCREEN_WORLD_W = width * scale
-- Zoom modéré : largeur visée de l’écran de la radio, en pixels.
local FOCUS_GOAL_MAX, FOCUS_GOAL_W, FOCUS_GOAL_H = 360, 0.3, 0.4

local function focusGoal(sw, sh)
    return math.min(FOCUS_GOAL_MAX, sw * FOCUS_GOAL_W, sh * FOCUS_GOAL_H)
end
local target, material
local viewing, panel, character
local Radio

local function estimateFocusDepth(fov, sw, sh)
    local safeW = math.max(1, sw or 1920)
    local safeH = math.max(1, sh or 1080)
    local safeFov = math.Clamp(tonumber(fov) or 75, 30, 130)
    local goal = focusGoal(safeW, safeH)
    local tanHalfH = math.tan(math.rad(safeFov) * 0.5) * (safeW / safeH) * 0.75

    if tanHalfH <= 0.001 or goal <= 1 then return DEFAULT_FOCUS_DEPTH end

    return math.Clamp((SCREEN_WORLD_W * safeW) / (2 * goal * tanHalfH), MIN_FOCUS_DEPTH, MAX_FOCUS_DEPTH)
end

local function updateZoomFrac(device)
    local targetFrac = device.radioZoom and 1 or 0
    local cur = device.radioZoomFrac

    if cur == nil then
        cur = targetFrac
    end

    local now = SysTime and SysTime() or CurTime()
    local reducedMotion = Paradox and Paradox.UI and Paradox.UI.Options
        and Paradox.UI.Options.reducedMotion == true

    if reducedMotion then
        device.radioZoomFrac = targetFrac
        device.radioZoomAt = now

        return targetFrac
    end

    local dt = device.radioZoomAt and math.Clamp(now - device.radioZoomAt, 0, 0.05) or 0
    device.radioZoomAt = now

    if dt > 0 and cur ~= targetFrac then
        local factor = 1 - math.exp(-FOCUS_ANIM_SPEED * dt)
        cur = cur + (targetFrac - cur) * factor

        if math.abs(targetFrac - cur) < FOCUS_SNAP_EPS then
            cur = targetFrac
        end
    end

    device.radioZoomFrac = cur

    return cur
end

local function closeScreen()
    if Radio then Radio.Interacting = false end
    if IsValid(viewing) then viewing.radioZoom = false end
    local old = panel
    panel, viewing, character = nil, nil, nil
    if IsValid(old) then old:Remove() end
end

-- La classe peut être enregistrée avant le chargement du gamemode.
local function bindRadio()
    if not ParadoxMRP or not ParadoxMRP.Radio then return end
    Radio = ParadoxMRP.Radio
    if Radio.CloseRadioScreen == closeScreen then return end
    if Radio.CloseRadioScreen then Radio.CloseRadioScreen() end
    Radio.CloseRadioScreen = closeScreen
    Radio.Interacting = false
end

bindRadio()
hook.Add("InitPostEntity", "ParadoxMRP:RadioScreen", bindRadio)

function SWEP:BeginRadioView()
    if self:GetOwner() ~= LocalPlayer() then return end
    bindRadio()
    closeScreen()
    self.radioDrawAt = CurTime()
    self.radioZoom, self.radioDepth, self.projection = false, nil, nil
    self.radioZoomFrac = 0
    self.radioZoomAt = SysTime and SysTime() or CurTime()
    self.radioDepthFov, self.radioDepthW, self.radioDepthH = nil, nil, nil
end

local function inHand(device)
    local ply = LocalPlayer()
    return IsValid(device) and IsValid(ply) and ply:Alive() and ply:InChar()
        and device:GetOwner() == ply and ply:GetActiveWeapon() == device
end

-- Le repère projeté suit la rotation de l’écran. Un clic hors des quatre bords est ignoré.
local function currentProjection(device)
    return device.projection and FrameNumber() - device.projection.frame <= 2
end

-- Curseur dans le repère de l'écran, même en dehors : la touche + / - du pavé est sous l'écran.
local function cursor(device)
    if not currentProjection(device) or LocalPlayer():GetChar() ~= character then return end
    local p = device.projection
    local x, y = gui.MousePos()
    x, y = x - p.x, y - p.y
    local u = (x * p.vy - y * p.vx) / p.det
    local v = (y * p.ux - x * p.uy) / p.det
    return math.floor(u * canvasW), math.floor(v * canvasH)
end

local function coordinates(device)
    local x, y = cursor(device)
    if x and x >= 0 and x < canvasW and y >= 0 and y < canvasH then return x, y end
end

-- + ou - sous le curseur : colonne de l'écran ou touche du boîtier.
local function volumeStep(device)
    if not Radio or not Radio.VolumeAt then return end
    return Radio.VolumeAt(cursor(device))
end

-- Appui maintenu : première répétition après 0,4 s, puis toutes les 0,12 s, tant que le curseur reste dessus.
local HOLD_DELAY, HOLD_REPEAT = 0.4, 0.12
local holdStep, holdAt

local function canFocus()
    if not system.HasFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() or input.IsKeyDown(KEY_ESCAPE) then return false end
    local focus = vgui.GetKeyboardFocus()
    return not IsValid(focus) or focus == panel
end

function SWEP:OpenRadioControls()
    if panel then return closeScreen() end
    if not inHand(self) or not canFocus() or not currentProjection(self) or not Radio or not Radio.Client or not Radio.Client.available
        or not Radio.ScreenClick or not Radio.ScreenScroll or not Radio.PaintScreen then return end
    viewing, character = self, LocalPlayer():GetChar()
    self.radioZoom, Radio.Interacting = true, true

    -- MakePopup gère le curseur de ce seul panneau, sans modifier le clic global des autres menus.
    panel = vgui.Create("EditablePanel")
    panel.openedFrame = FrameNumber()
    panel:SetSize(ScrW(), ScrH())
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel:SetCursor("arrow")
    panel.OnMousePressed = function(_, button)
        if button == MOUSE_RIGHT then return closeScreen() end
        if button ~= MOUSE_LEFT or not inHand(self) or not canFocus() then return end
        local step = volumeStep(self)
        if step then
            holdStep, holdAt = step, RealTime() + HOLD_DELAY
            Radio.ChangeVolume(step)
            return
        end
        local x, y = coordinates(self)
        if x then Radio.ScreenClick(x, y) end
    end
    panel.OnMouseWheeled = function(_, delta)
        if delta == 0 or not inHand(self) or not canFocus() or not coordinates(self) then return end
        Radio.ScreenScroll(delta > 0 and 1 or -1)
        return true
    end
    panel.Think = function(self_)
        local step = volumeStep(self)
        if self_.volumeHand ~= (step ~= nil) then
            self_.volumeHand = step ~= nil
            self_:SetCursor(step and "hand" or "arrow")
        end
        if not holdStep then return end
        if step ~= holdStep or not input.IsMouseDown(MOUSE_LEFT) then holdStep = nil return end
        local now = RealTime()
        if now < holdAt then return end
        holdAt = now + HOLD_REPEAT
        if not Radio.ChangeVolume(step) then holdStep = nil end
    end
    panel.OnRemove = function(removed)
        if panel ~= removed then return end
        panel = nil
        closeScreen()
    end
end

function SWEP:ToggleRadioZoom()
    if viewing == self then return closeScreen() end
    if not inHand(self) or not canFocus() then return end
    viewing, character = self, LocalPlayer():GetChar()
    self.radioZoom = true
end

hook.Add("Think", "ParadoxMRP:RadioScreen", function()
    if not viewing then return end
    if not inHand(viewing) or not canFocus() or LocalPlayer():GetChar() ~= character then return closeScreen() end
    if panel then
        local hovered = vgui.GetHoveredPanel()
        if not IsValid(panel) or not currentProjection(viewing) or not Radio.Client.available
            or (FrameNumber() > panel.openedFrame and IsValid(hovered) and hovered ~= panel) then closeScreen() end
    end
end)

for _, event in ipairs({"StartChat", "OnSpawnMenuOpen", "OnContextMenuOpen", "OnScreenSizeChanged"}) do
    hook.Add(event, "ParadoxMRP:RadioScreen", closeScreen)
end

function SWEP:EndRadioView()
    if viewing == self then closeScreen() end
    self.projection = nil
    self.radioZoomFrac = 0
    self.radioZoomAt = nil
end
SWEP.OnRemove = SWEP.EndRadioView
SWEP.OwnerChanged = SWEP.EndRadioView

function SWEP:CalcViewModelView(_, _, _, pos, ang)
    local ply = LocalPlayer()
    local fov = IsValid(ply) and ply.GetFOV and ply:GetFOV() or 75
    local sw, sh = ScrW(), ScrH()

    if not self.radioDepth or self.radioDepthFov ~= fov or self.radioDepthW ~= sw or self.radioDepthH ~= sh then
        self.radioDepth = estimateFocusDepth(fov, sw, sh)
        self.radioDepthFov, self.radioDepthW, self.radioDepthH = fov, sw, sh
    end

    local zoom = updateZoomFrac(self)
    local rest = 1 - zoom
    local right = ang:Right()
    local screenAng = right:AngleEx(-ang:Forward())

    if rest > FOCUS_SNAP_EPS then
        screenAng:RotateAroundAxis(screenAng:Right(), REST_YAW_TILT * rest)
        screenAng:RotateAroundAxis(screenAng:Forward(), REST_PITCH_TILT * rest)
        screenAng:RotateAroundAxis(screenAng:Up(), REST_ROLL_TILT * rest)
    end

    basis:SetAngles(screenAng)
    local rotation = (basis * inverse):GetAngles()
    local offset = LocalToWorld(center, zeroAng, zeroPos, rotation)
    local t = math.Clamp((CurTime() - (self.radioDrawAt or 0)) / 0.8, 0, 1)
    local lift = 18 * (1 - t * t * (3 - 2 * t))
    local depth = REST_DEPTH + (self.radioDepth - REST_DEPTH) * zoom
    local aim = pos + ang:Forward() * depth - ang:Up() * (lift + REST_DROP_OFFSET * rest)
        + right * (REST_SIDE_OFFSET * rest)

    return aim - offset, rotation
end

local function paintRadio(x, y)
    if not target then
        target = GetRenderTargetEx("paradoxmrp_prc163", canvasW, canvasH, RT_SIZE_LITERAL,
            MATERIAL_RT_DEPTH_NONE, bit.bor(2, 4, 8, 256), 0, IMAGE_FORMAT_RGB888)
        material = CreateMaterial("paradoxmrp_prc163", "UnlitGeneric", {["$basetexture"] = target:GetName()})
    end
    render.PushRenderTarget(target)
    render.Clear(0, 0, 0, 255, false, false)
    cam.Start2D()
    local ok, err = pcall(Radio.PaintScreen, x, y)
    cam.End2D()
    render.PopRenderTarget()
    if not ok then
        closeScreen()
        error(err)
    end
end

function SWEP:PostDrawViewModel(vm)
    if not inHand(self) or not Radio or not Radio.PaintScreen then return end
    self.ViewModelFOV = LocalPlayer():GetFOV()
    local pos, ang = LocalToWorld(origin, face, vm:GetPos(), vm:GetAngles())
    local corner = pos:ToScreen()
    local right = (pos + ang:Forward() * (width * scale)):ToScreen()
    local bottom = (pos + ang:Right() * (height * scale)):ToScreen()
    local p = self.projection or {}
    p.x, p.y = corner.x, corner.y
    p.ux, p.uy = right.x - p.x, right.y - p.y
    p.vx, p.vy = bottom.x - p.x, bottom.y - p.y
    p.det = p.ux * p.vy - p.uy * p.vx
    if p.det <= 0 then self.projection = nil return end
    p.frame, self.projection = FrameNumber(), p
    if self.radioZoom and (self.radioZoomFrac or 0) >= FOCUS_SETTLE_THRESHOLD then
        local goal = focusGoal(ScrW(), ScrH())
        local span = math.sqrt(p.ux * p.ux + p.uy * p.uy)

        if span > 1 then
            local curDepth = self.radioDepth or DEFAULT_FOCUS_DEPTH
            local measured = math.Clamp(curDepth * span / goal, MIN_FOCUS_DEPTH, MAX_FOCUS_DEPTH)
            self.radioDepth = curDepth + (measured - curDepth) * FOCUS_DEPTH_REFINE
        end
    end
    local far = (pos + ang:Forward() * (width * scale) + ang:Right() * (height * scale)):ToScreen()
    p.corners = p.corners or {{u = 0, v = 0}, {u = 1, v = 0}, {u = 1, v = 1}, {u = 0, v = 1}}
    local corners = p.corners
    corners[1].x, corners[1].y = corner.x, corner.y
    corners[2].x, corners[2].y = right.x, right.y
    corners[3].x, corners[3].y = far.x, far.y
    corners[4].x, corners[4].y = bottom.x, bottom.y
end

-- Survol de la touche + / - du pavé : contour fin et voile à peine visible, pour que le signe reste net.
local keyShape = {{}, {}, {}, {}, {}, {}}
local function drawKey(p, step)
    local left, top, right, bottom = Radio.VolumeKey(step)
    local cut = 14
    local function put(i, x, y)
        local u, v = x / canvasW, y / canvasH
        keyShape[i].x, keyShape[i].y = p.x + u * p.ux + v * p.vx, p.y + u * p.uy + v * p.vy
    end
    if step > 0 then
        put(1, left + cut, top) put(2, right - cut, top) put(3, right, top + cut)
        put(4, right, bottom) put(5, left, bottom) put(6, left, top + cut)
    else
        put(1, left, top) put(2, right, top) put(3, right, bottom - cut)
        put(4, right - cut, bottom) put(5, left + cut, bottom) put(6, left, bottom - cut)
    end
    draw.NoTexture()
    local down = input.IsMouseDown(MOUSE_LEFT)
    surface.SetDrawColor(255, 255, 255, down and 3 or 7)
    surface.DrawPoly(keyShape)
    surface.SetDrawColor(255, 255, 255, down and 60 or 120)
    for i = 1, 6 do
        local a, b = keyShape[i], keyShape[i % 6 + 1]
        surface.DrawLine(a.x, a.y, b.x, b.y)
    end
end

-- Composite only the current projection after world HDR and bloom. No screen when the
-- viewmodel is hidden or the view changes. Coordinates still come from the physical display.
function SWEP:DrawHUD()
    local p = self.projection
    if not p or p.frame ~= FrameNumber() or not inHand(self) then return end
    local x, y
    if viewing == self and Radio.Interacting then x, y = coordinates(self) end
    local step = x == nil and viewing == self and Radio.Interacting and volumeStep(self) or nil
    paintRadio(x, y)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(material)
    surface.DrawPoly(p.corners)
    if step then drawKey(p, step) end
end

-- Pause du rendu extérieur et de la pose de lecture. Conserver les commandes de la radio.
hook.Remove("PostPlayerDraw", "ParadoxMRP:RadioInHand")
hook.Remove("UpdateAnimation", "ParadoxMRP:RadioPose")
hook.Remove("EntityRemoved", "ParadoxMRP:RadioPose")
function SWEP:DrawWorldModel()
    if not IsValid(self:GetOwner()) then return self:DrawModel() end
end

local function cleanup()
    closeScreen()
end

hook.Add("PreCleanupMap", "ParadoxMRP:RadioScreen", cleanup)
hook.Add("ShutDown", "ParadoxMRP:RadioScreen", cleanup)
hook.Add("OnReloaded", "ParadoxMRP:RadioScreen", function()
    cleanup()
    bindRadio()
end)

