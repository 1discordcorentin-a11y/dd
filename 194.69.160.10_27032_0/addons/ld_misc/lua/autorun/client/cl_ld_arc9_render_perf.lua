-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/client/cl_ld_arc9_render_perf.lua
local enabled = CreateClientConVar("ld_arc9_renderpass_opt", "1", true, false,
    "Skip ARC9 world effects during depth-only and 3D skybox passes", 0, 1)

local renderEvent = "PostDrawTranslucentRenderables"
local arc9Hook = "ARC9_TranslucentDraw"
local refreshID = "LD.ARC9.RenderPassOptimization"
local sourceSuffix = "weapons/arc9_base/cl_wm.lua"

LDArc9RenderPerf = LDArc9RenderPerf or {}
local state = LDArc9RenderPerf
local installedWrapper

-- Preserve ARC9's world-render callback, including on an addon refresh (-> boolean).
local function installRenderFilter()
    local callbacks = hook.GetTable()[renderEvent]
    local callback = callbacks and callbacks[arc9Hook]
    if not isfunction(callback) then return false end
    if callback == installedWrapper then return true end
    if callback == state.wrapper then callback = state.original end
    if not isfunction(callback) then return false end

    -- Only wrap the known ARC9 world-model callback. Other addons and active
    -- profiling wrappers can replace it temporarily.
    local info = debug.getinfo(callback, "S")
    local source = info and string.lower(info.source):gsub("\\", "/")
    if not source or string.sub(source, -#sourceSuffix) ~= sourceSuffix then return false end

    local wrapper = function(drawingDepth, drawingSkybox, drawing3DSkybox, ...)
        -- The generic skybox flag can also be true in the normal 2D-skybox view.
        if enabled:GetBool() and (drawingDepth or drawing3DSkybox) then return end
        return callback(drawingDepth, drawingSkybox, drawing3DSkybox, ...)
    end

    hook.Add(renderEvent, arc9Hook, wrapper)
    state.original, state.wrapper = callback, wrapper
    installedWrapper = wrapper
    return true
end

-- ARC9 may register its hook after client autorun; retry only during startup or reload.
local function scheduleInstall()
    timer.Remove(refreshID)
    if installRenderFilter() then return end
    timer.Create(refreshID, 1, 15, function()
        if installRenderFilter() then timer.Remove(refreshID) end
    end)
end

hook.Add("InitPostEntity", refreshID, scheduleInstall)
hook.Add("OnReloaded", refreshID, function()
    timer.Simple(0, scheduleInstall)
end)
timer.Simple(0, scheduleInstall)

