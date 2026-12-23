-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/kvn_connection_metrics.lua



if SERVER then AddCSLuaFile() end
local ID = "KavenConnectionMetrics"
local NET = "kaven_connection_milestone_v1"
local MAX_SECONDS, PAYLOAD_BITS = 1800, 136
local function finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
local function validDurations(init, hud)
    return finite(init) and finite(hud) and init >= 0 and hud >= init and hud <= MAX_SECONDS
end

if CLIENT then
    local previous = KAVEN_CONNECTION_METRICS
    hook.Remove("InitPostEntity", ID)
    hook.Remove("HUDPaint", ID)
    timer.Remove(ID .. ".ClientTimeout")
    if previous and previous.complete then return end
    local state = previous or { started = SysTime() }
    KAVEN_CONNECTION_METRICS = state
    local function cleanup(reason)
        state.complete, state.reason = true, reason
        hook.Remove("InitPostEntity", ID)
        hook.Remove("HUDPaint", ID)
        timer.Remove(ID .. ".ClientTimeout")
    end

    if not previous and IsValid(LocalPlayer()) then cleanup("late_install"); return end
    local function firstHUD()
        if not IsValid(LocalPlayer()) then return end
        local hud = SysTime() - state.started
        local init = state.init
        cleanup("first_hud")
        if not validDurations(init, hud) then state.reason = "invalid_clock"; return end

        local ok = pcall(function()
            net.Start(NET)
            net.WriteUInt(1, 8)
            net.WriteDouble(init)
            net.WriteDouble(hud)
            net.SendToServer()
        end)
        if not ok then state.reason = "send_failed" end
    end
    local function initialized()
        if state.init == nil then state.init = SysTime() - state.started end
        hook.Remove("InitPostEntity", ID)
        hook.Add("HUDPaint", ID, firstHUD)
    end
    if state.init ~= nil then initialized()
    else hook.Add("InitPostEntity", ID, initialized) end
    timer.Create(ID .. ".ClientTimeout", MAX_SECONDS, 1, function() cleanup("timeout") end)
    return
end
if not SERVER then return end

local state = KAVEN_CONNECTION_METRICS or {
    records = {}, pending = setmetatable({}, { __mode = "k" }), sequence = 0,
}
KAVEN_CONNECTION_METRICS = state
local FLUSH = ID .. ".Flush"
local PATH = "kaven_optimisation/connection_metrics.json"
local LIMITATION = "Client metrics-autorun start and PlayerInitialSpawn only; excludes downloads and client Lua loaded before this file. Server HUD acknowledgement includes network latency. Client timings are diagnostic, not trusted gameplay data."
util.AddNetworkString(NET)

function state.Flush()
    timer.Remove(FLUSH)
    if not state.dirty then return end
    local ok, err = pcall(function()
        local data = util.TableToJSON({ schema = 1, map = game.GetMap(), units = "milliseconds", scope = LIMITATION,
            history = "Current server Lua session only; latest 64 completed connections.", records = state.records }, true)
        if type(data) ~= "string" then error("JSON serialization failed") end
        file.CreateDir("kaven_optimisation")
        file.Write(PATH, data)
    end)
    if ok then state.dirty = false
    else ErrorNoHalt("[KAVEN] Connection metrics write failed; retained in memory.\n") end
end
local function dirty()
    state.dirty = true
    if not timer.Exists(FLUSH) then timer.Create(FLUSH, 5, 1, function() state.Flush() end) end
end
local function append(record)
    state.records[#state.records + 1] = record
    if #state.records > 64 then table.remove(state.records, 1) end
    dirty()
end
local function finish(session, status, init, hud)
    if session.done then return end
    session.done = true
    local elapsed = SysTime() - session.started
    local record = { session = session.sequence, started_unix = session.unix, status = status }
    if finite(elapsed) and elapsed >= 0 then record.server_elapsed_ms = elapsed * 1000 end
    if status == "first_hud" then
        record.server_initial_spawn_to_hud_ack_ms = elapsed * 1000
        record.client_metrics_start_to_init_ms = init * 1000
        record.client_metrics_start_to_first_hud_ms = hud * 1000
        record.client_init_to_first_hud_ms = (hud - init) * 1000
    end
    append(record)
end
local function reject(session)
    if session.attempts >= 3 then finish(session, "invalid_messages") end
end
net.Receive(NET, function(length, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local session = state.pending[ply]
    if not session or session.done then return end
    session.attempts = session.attempts + 1
    if length ~= PAYLOAD_BITS then reject(session); return end
    local version, init, hud = net.ReadUInt(8), net.ReadDouble(), net.ReadDouble()
    if version ~= 1 or not validDurations(init, hud) then reject(session); return end
    local elapsed = SysTime() - session.started
    if not finite(elapsed) or elapsed < 0 or elapsed > MAX_SECONDS then
        finish(session, "expired"); return
    end
    finish(session, "first_hud", init, hud)
end)
hook.Add("PlayerInitialSpawn", ID, function(ply)
    if not IsValid(ply) or not ply:IsPlayer() or ply:IsBot() or state.pending[ply] then return end
    state.sequence = state.sequence + 1
    state.pending[ply] = { started = SysTime(), unix = os.time(), sequence = state.sequence, attempts = 0 }
end)
hook.Add("PlayerDisconnected", ID, function(ply)
    local session = state.pending[ply]
    if session then finish(session, "disconnected_before_first_hud") end
    state.pending[ply] = nil
end)
hook.Add("ShutDown", ID, function()
    for _, session in pairs(state.pending) do finish(session, "server_shutdown_before_first_hud") end
    state.pending = setmetatable({}, { __mode = "k" })
    state.Flush()
end)
concommand.Add("kaven_join_status", function(ply)
    if IsValid(ply) then return end
    print("[KAVEN] Connection milestones: " .. #state.records .. "/64 locally retained; " .. PATH)
end)
concommand.Add("kaven_join_reset", function(ply)
    if IsValid(ply) then return end
    state.records = {}
    dirty()
end)

if state.dirty and not timer.Exists(FLUSH) then dirty() end

