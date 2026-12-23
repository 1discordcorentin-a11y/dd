-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/client/cl_ld_thirdperson_sit.lua
-- Detect both Sit Anywhere modes (Player -> boolean).
local function isSitting(ply)
    if ply:GetNWBool("SitAnyG_", false) then return true end

    local seat = ply:GetVehicle()
    return IsValid(seat) and seat.IsSitAnywhereSeat ~= nil and seat:IsSitAnywhereSeat()
end

local sitHotkey = GetConVar("sitting_hotkey")
local sitUseWalk = GetConVar("sitting_use_walk")
local sitForceLeftAlt = GetConVar("sitting_force_left_alt")
local sitServerNoWalk = GetConVar("sitting_force_no_walk")

-- Whether the hotkey needs a modifier (-> boolean).
local function needsSitModifier()
    return sitHotkey ~= nil and sitHotkey:GetBool()
        and sitUseWalk ~= nil and sitUseWalk:GetBool()
        and (not sitServerNoWalk or not sitServerNoWalk:GetBool())
end

-- Recognize physical left Alt even when it does not produce IN_WALK (Player -> true or nil).
hook.Add("ShouldSit", "LD.SitAnywhere.LeftAlt", function(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
    if needsSitModifier() and input.IsKeyDown(KEY_LALT) then return true end
end)

local nextPreviewCheck = 0
local previewActive = false
local lastUseDown

-- SAM rebuilds every event table in hook.GetTable. Cache only the preview flag
-- and refresh immediately when the Use key changes (Player -> boolean).
local function isSeatPreviewActive(ply)
    local now = RealTime()
    local useDown = ply:KeyDown(IN_USE)
    if now >= nextPreviewCheck or useDown ~= lastUseDown then
        nextPreviewCheck = now + 0.1
        lastUseDown = useDown
        local renderHooks = hook.GetTable().PostDrawOpaqueRenderables
        previewActive = renderHooks ~= nil and renderHooks.SitAny_PostDrawOpaqueRenderables ~= nil
    end

    return previewActive
end

-- Restore eye-level aiming before Use and through the seat orientation preview (Player -> boolean).
local function shouldUseSitView(ply)
    if not IsValid(ply) then return false end
    if isSitting(ply) then return true end
    if not ply:Alive() or ply:InVehicle() then return false end

    if isSeatPreviewActive(ply) then return true end

    if not needsSitModifier() then return false end
    if input.IsKeyDown(KEY_LALT) then return true end
    if sitForceLeftAlt and sitForceLeftAlt:GetBool() then return false end

    return ply:KeyDown(IN_WALK)
end

-- Client autorun follows the shared autorun that registers Simple Third Person.
local thirdPersonHooks = {
    CalcView = "SimpleTP.Camera.View",
    ShouldDrawLocalPlayer = "SimpleTP.ShouldDraw",
    HUDShouldDraw = "SimpleTP.HUDShouldDraw",
    HUDPaint = "SimpleTP.HUDPaint",
}

-- Recover the original callback on Lua refresh, including wrappers from older
-- versions of this file (function -> function or nil).
local function unwrapThirdPersonHook(callback)
    local source = debug.getinfo(unwrapThirdPersonHook, "S").source
    while debug.getinfo(callback, "S").source == source do
        local index = 1
        local name, original = debug.getupvalue(callback, index)
        while name and name ~= "original" do
            index = index + 1
            name, original = debug.getupvalue(callback, index)
        end
        if type(original) ~= "function" or original == callback then return end
        callback = original
    end
    return callback
end

local hooks = hook.GetTable()
for event, name in pairs(thirdPersonHooks) do
    local callbacks = hooks[event]
    local original = callbacks and callbacks[name] and unwrapThirdPersonHook(callbacks[name])
    if original then
        local isHUD = event == "HUDShouldDraw" or event == "HUDPaint"
        local isHUDShouldDraw = event == "HUDShouldDraw"
        local isHUDPaint = event == "HUDPaint"
        local isCalcView = event == "CalcView"
        -- Yield during sitting and avoid drawing the custom crosshair over the Escape menu (any, ... -> any).
        hook.Add(event, name, function(first, ...)
            if isHUDPaint or (isCalcView and not POST_HOOK_RETURN) then
                local escape = _G.LD_3DEscape
                local menu = escape and escape.Menu
                if menu then
                    if isHUDPaint and menu:IsOpen() then return end
                    if isCalcView and menu.IsCameraActive and menu:IsCameraActive() then return end
                end
            end
            if not isHUDShouldDraw or first == "CHudCrosshair" then
                local ply = isHUD and LocalPlayer() or first
                if shouldUseSitView(ply) then return end
            end
            return original(first, ...)
        end)
    end
end

