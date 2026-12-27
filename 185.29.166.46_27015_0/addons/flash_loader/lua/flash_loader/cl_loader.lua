-- oink.industries
-- lua source: addons/flash_loader/lua/flash_loader/cl_loader.lua
-- flash_loader/lua/flash_loader/cl_loader.lua
-- Standalone Flash v2.1 — client VFS loader, hybrid fallback & fast include().
--
-- Features:
--   • Multi-pack (vendor + app) AND single-pack support via flash_packs / flash_md5.
--   • Server-authenticated SHA-256 verification (blocks poisoned FastDL mirrors).
--   • Hybrid fallback for clients with cl_downloadfilter none / blocked FastDL:
--       1. FastDL disk .bsp (instant, zero HTTP at Lua time)
--       2. Local client cache DATA:flash/<md5>.dat (instant on reconnect)
--       3. Direct http.Fetch(<sv_downloadurl>/data/flash/<md5>.bsp) -> cached
--       4. Server chunked LZMA net fallback (flash_req_pack) -> cached
--   • Compiled chunk cache (Flash.CompiledCache) + GC release (flash_cl_free_source).
--   • Multi-return preserving include(), tail-call-safe caller-relative resolution,
--     and Composed-gamemode support.

local FL = Flash

local cvFreeSource = ConVarExists("flash_cl_free_source")
    and GetConVar("flash_cl_free_source")
    or CreateConVar("flash_cl_free_source", "1", FCVAR_ARCHIVE,
        "1 = release raw VFS source strings after compiling into chunk cache (saves client RAM).")
local cvCacheMax = ConVarExists("flash_cl_cache_max_files")
    and GetConVar("flash_cl_cache_max_files")
    or CreateConVar("flash_cl_cache_max_files", "8", FCVAR_ARCHIVE,
        "Max cached fallback .dat packs kept in garrysmod/data/flash/ (multi-server LRU prune).")

FL.Stats = FL.Stats or {
    parseMs      = 0,
    compileMs    = 0,
    vfsHits      = 0,
    cacheHits    = 0,
    fallbackHits = 0,
    packBytes    = 0,
    fileCount    = 0,
    packsLoaded  = 0,
    packsTotal   = 0,
    tries        = 0,
    deliveryMode = "none", -- "fastdl" | "cache" | "http" | "net" | "miss" | "none"
    sources      = {},
}

local function log(fmt, ...)
    print(string.format("[Flash][CL] " .. fmt, ...))
end

-- ── Locate a pack on disk (FastDL .bsp OR local fallback cache .dat) ──────────
local function locatePack(md5)
    if not FL.IsValidMd5(md5) then return nil end
    local candidates = {
        { "data/flash/" .. md5 .. ".bsp",          "GAME",     "fastdl" },
        { "data/flash/" .. md5 .. ".bsp",          "DOWNLOAD", "fastdl" },
        { "data/flash/" .. md5 .. ".bsp",          "MOD",      "fastdl" },
        { "flash/" .. md5 .. ".bsp",               "DATA",     "fastdl" },
        { "flash/" .. md5 .. ".bsp",               "DOWNLOAD", "fastdl" },
        { "download/data/flash/" .. md5 .. ".bsp", "GAME",     "fastdl" },
        { "flash/" .. md5 .. ".dat",               "DATA",     "cache"  },
    }
    for i = 1, #candidates do
        local c = candidates[i]
        if file.Exists(c[1], c[2]) then
            return c[1], c[2], c[3]
        end
    end
    return nil
end

local function writeLocalCache(md5, data)
    if not FL.IsValidMd5(md5) or not isstring(data) or #data == 0 then return end
    if file.CreateDir then file.CreateDir("flash") end
    file.Write("flash/" .. md5 .. ".dat", data)
end

-- Multi-server friendly LRU cache pruning for garrysmod/data/flash/<md5>.dat.
-- Always preserves currently active server packs and keeps up to flash_cl_cache_max_files newest.
function FL.PruneLocalCache(activeSet)
    if not (file.Find and file.Delete) then return 0 end
    local maxFiles = cvCacheMax and (tonumber(cvCacheMax:GetString()) or 8) or 8
    if maxFiles < 1 then maxFiles = 1 end

    local files = file.Find("flash/*.dat", "DATA") or {}
    if #files <= maxFiles then return 0 end

    local entries = {}
    for i = 1, #files do
        local name = files[i]
        local base = name:gsub("%.dat$", ""):lower()
        if FL.IsValidMd5(base) then
            local mtime = file.Time and (file.Time("flash/" .. name, "DATA") or 0) or 0
            entries[#entries + 1] = { name = name, md5 = base, mtime = mtime }
        end
    end
    if #entries <= maxFiles then return 0 end

    table.sort(entries, function(a, b)
        local aAct = activeSet and activeSet[a.md5] == true
        local bAct = activeSet and activeSet[b.md5] == true
        if aAct ~= bAct then return aAct end
        return a.mtime > b.mtime
    end)
    local kept, removed = 0, 0
    for i = 1, #entries do
        local e = entries[i]
        local isActive = activeSet and activeSet[e.md5] == true
        if isActive or kept < maxFiles then
            kept = kept + 1
        else
            file.Delete("flash/" .. e.name)
            removed = removed + 1
        end
    end
    return removed
end

-- ── Global include() & CompileFile() overrides (additive whitelist, chunk-cached) ─
local origInclude     = FL._OrigInclude     or _G.include
local origCompileFile = FL._OrigCompileFile or _G.CompileFile
FL._OrigInclude       = origInclude
FL._OrigCompileFile   = origCompileFile

local resolving    = {}
local includeStack = {}
local dbgGetInfo   = debug and debug.getinfo
local sysTime      = SysTime

local function onIncludeRuntimeError(err)
    if ErrorNoHaltWithStack then
        ErrorNoHaltWithStack(err)
    else
        ErrorNoHalt(debug.traceback(tostring(err), 2) .. "\n")
    end
    return err
end

local function finishInclude(key, ok, ...)
    resolving[key] = nil
    includeStack[#includeStack] = nil
    if not ok then return end
    return ...
end

local function getCallerSource()
    -- Prefer explicit VFS call stack so tail calls (`return include("sub.lua")`)
    -- preserve the caller's directory even after LuaJIT pops the stack frame.
    local callerSrc = includeStack[#includeStack]
    if not callerSrc and dbgGetInfo then
        local info = dbgGetInfo(4, "S")
        callerSrc = info and info.source or nil
    end
    return callerSrc
end

local function resolveVfsKey(rawPath)
    local vfs = FL.VFS
    local c1, c2, c3 = FL.ResolveCallerCandidates(rawPath, getCallerSource())
    if c1 and vfs[c1] ~= nil and not resolving[c1] then return c1 end
    if c2 and vfs[c2] ~= nil and not resolving[c2] then return c2 end
    if c3 and vfs[c3] ~= nil and not resolving[c3] then return c3 end
    if vfs[rawPath] ~= nil and not resolving[rawPath] then return rawPath end
    return nil
end

local function resolveEngineFallback(rawPath)
    local callerSrc = includeStack[#includeStack]
    if not callerSrc then return rawPath end
    local exists = FL._OrigFileExists or (file and file.Exists)
    if not isfunction(exists) then return rawPath end
    local c1, c2, c3 = FL.ResolveCallerCandidates(rawPath, callerSrc)
    if c1 and exists(c1, "LUA") then return c1 end
    if c2 and exists(c2, "LUA") then return c2 end
    if c3 and exists(c3, "LUA") then return c3 end
    return rawPath
end

local function compileVfsEntry(key)
    local compiled = FL.CompiledCache[key]
    if compiled then
        FL.Stats.cacheHits = FL.Stats.cacheHits + 1
        return compiled
    end

    local src = FL.VFS[key]
    if not isstring(src) then return nil end

    local t0 = sysTime()
    -- In GMod, CompileString(..., false) returns a function on success or an error STRING on failure.
    local res = CompileString(src, "@" .. key, false)
    FL.Stats.compileMs = FL.Stats.compileMs + (sysTime() - t0) * 1000

    if not isfunction(res) then
        log("CompileString failed for %s: %s — falling back to engine", key, tostring(res))
        return nil
    end

    FL.CompiledCache[key] = res
    if cvFreeSource and cvFreeSource:GetBool() then
        FL.VFS[key] = true -- release raw source string to GC; keep membership marker
    end
    return res
end

function _G.include(path)
    if not isstring(path) or not FL.Enabled then
        if isstring(path) then
            FL.LoadedFromInclude[path] = true
            FL.Stats.fallbackHits = FL.Stats.fallbackHits + 1
        end
        return origInclude(path)
    end

    local key = resolveVfsKey(path)
    if not key then
        local target = resolveEngineFallback(path)
        FL.LoadedFromInclude[target] = true
        FL.Stats.fallbackHits = FL.Stats.fallbackHits + 1
        return origInclude(target)
    end

    local compiled = compileVfsEntry(key)
    if not compiled then
        FL.LoadedFromInclude[path] = true
        FL.Stats.fallbackHits = FL.Stats.fallbackHits + 1
        return origInclude(path)
    end

    FL.LoadedFromVFS[key] = FL.VFSSizes[key] or 0
    FL.Stats.vfsHits = FL.Stats.vfsHits + 1
    resolving[key] = true
    includeStack[#includeStack + 1] = key
    return finishInclude(key, xpcall(compiled, onIncludeRuntimeError))
end

-- Also intercept CompileFile(path) used by custom loaders (Helix, Derma/UI frameworks, etc.).
if isfunction(origCompileFile) then
    function _G.CompileFile(path)
        if isstring(path) and FL.Enabled then
            local key = resolveVfsKey(path)
            if key then
                local compiled = compileVfsEntry(key)
                if compiled then
                    FL.LoadedFromVFS[key] = FL.VFSSizes[key] or 0
                    FL.Stats.vfsHits = FL.Stats.vfsHits + 1
                    return compiled
                end
            end
        end
        return origCompileFile(isstring(path) and resolveEngineFallback(path) or path)
    end
end


-- ── Global file.Find / file.Exists / file.IsDir VFS merger for "LUA" / "lcl" ─
-- Required for dynamic loaders (DarkRP, DarkRPModification, AShop, TBFY, ULX, etc.)
-- that discover client/shared scripts via file.Find(..., "LUA") when AddCSLuaFile is suppressed.
FL.VFSDirFiles = FL.VFSDirFiles or {} -- dir ("a/b/" or "") -> { [filename] = true }
FL.VFSDirSubs  = FL.VFSDirSubs  or {} -- dir ("a/b/" or "") -> { [subdirname] = true }

local function indexVfsPath(normPath)
    if not isstring(normPath) or normPath == "" then return end
    local dir, fname = normPath:match("^(.-)([^/]+)$")
    if not fname or fname == "" then return end
    dir = dir or ""

    local fBucket = FL.VFSDirFiles[dir]
    if not fBucket then
        fBucket = {}
        FL.VFSDirFiles[dir] = fBucket
    end
    fBucket[fname] = true

    -- Register every parent -> child directory edge
    local cur = dir
    while cur ~= "" do
        local stripped = cur:sub(1, -2) -- drop trailing "/"
        local parent, sub = stripped:match("^(.-)([^/]+)$")
        if not sub or sub == "" then break end
        parent = parent or ""
        local dBucket = FL.VFSDirSubs[parent]
        if not dBucket then
            dBucket = {}
            FL.VFSDirSubs[parent] = dBucket
        end
        dBucket[sub] = true
        cur = parent
    end
end

local function isLuaPathId(pathId)
    if not isstring(pathId) then return false end
    local up = string.upper(pathId)
    return up == "LUA" or up == "LCL" or up == "GAME"
end

local function globToLuaPattern(glob)
    local escaped = glob:gsub("([%^%$%(%)%%%.%[%]%+%-%?%*])", function(ch)
        if ch == "*" then return ".*" end
        if ch == "?" then return "." end
        return "%" .. ch
    end)
    return "^" .. string.lower(escaped) .. "$"
end

if file then
    local origFileFind   = FL._OrigFileFind   or file.Find
    local origFileExists = FL._OrigFileExists or file.Exists
    local origFileIsDir  = FL._OrigFileIsDir  or file.IsDir
    FL._OrigFileFind     = origFileFind
    FL._OrigFileExists   = origFileExists
    FL._OrigFileIsDir    = origFileIsDir

    function file.Find(pattern, pathId, sorting)
        local files, dirs = origFileFind(pattern, pathId, sorting)
        if not FL.Enabled or not isstring(pattern) or not isLuaPathId(pathId) then
            return files, dirs
        end

        local up = string.upper(pathId)
        if up == "GAME" then
            return files, dirs
        end

        local norm = pattern:gsub("\\", "/"):gsub("/+", "/"):gsub("^/", "")
        local dir, glob = norm:match("^(.-)([^/]*)$")
        dir = dir or ""
        glob = (glob and glob ~= "") and glob or "*"

        local fBucket = FL.VFSDirFiles[dir]
        local dBucket = FL.VFSDirSubs[dir]
        if not fBucket and not dBucket then
            return files, dirs
        end

        files = files or {}
        dirs  = dirs  or {}

        local luaPat = globToLuaPattern(glob)
        local seenF, seenD = {}, {}
        for i = 1, #files do seenF[string.lower(files[i])] = true end
        for i = 1, #dirs  do seenD[string.lower(dirs[i])]  = true end

        local addedF, addedD = false, false
        if fBucket then
            for fname in pairs(fBucket) do
                local low = string.lower(fname)
                if not seenF[low] and low:match(luaPat) then
                    files[#files + 1] = fname
                    seenF[low] = true
                    addedF = true
                end
            end
        end
        if dBucket then
            for sub in pairs(dBucket) do
                local low = string.lower(sub)
                if not seenD[low] and low:match(luaPat) then
                    dirs[#dirs + 1] = sub
                    seenD[low] = true
                    addedD = true
                end
            end
        end

        if addedF or addedD then
            if sorting == "namedesc" then
                if addedF then table.sort(files, function(a, b) return a > b end) end
                if addedD then table.sort(dirs,  function(a, b) return a > b end) end
            elseif sorting == nil or sorting == "nameasc" then
                if addedF then table.sort(files) end
                if addedD then table.sort(dirs)  end
            end
        end

        return files, dirs
    end

    function file.Exists(name, pathId)
        if origFileExists(name, pathId) then return true end
        if not FL.Enabled or not isstring(name) or not isstring(pathId) then return false end
        local up = string.upper(pathId)
        if up ~= "LUA" and up ~= "LCL" then return false end
        local norm = FL.NormalizePath(name)
        if not norm then return false end
        if FL.VFS[norm] ~= nil then return true end
        local dirKey = norm:sub(-1) == "/" and norm or (norm .. "/")
        return FL.VFSDirFiles[dirKey] ~= nil or FL.VFSDirSubs[dirKey] ~= nil
    end

    function file.IsDir(name, pathId)
        if origFileIsDir(name, pathId) then return true end
        if not FL.Enabled or not isstring(name) or not isstring(pathId) then return false end
        local up = string.upper(pathId)
        if up ~= "LUA" and up ~= "LCL" then return false end
        local norm = FL.NormalizePath(name)
        if not norm then return false end
        local dirKey = norm:sub(-1) == "/" and norm or (norm .. "/")
        return FL.VFSDirFiles[dirKey] ~= nil or FL.VFSDirSubs[dirKey] ~= nil
    end
end

-- ── Pack mounting & client delivery telemetry ─────────────────────────────────
local loadedPacks   = {} -- md5 -> true
local pendingFallbk = {} -- md5 -> true (in-flight http/net fallback)
local queuedNetReqs = {} -- array of desc waiting for InitPostEntity before net.SendToServer
local clNetReady    = false
local reportedMode  = nil
local pendingReport = nil

local function sendDeliveryReport(mode)
    if net and net.Start and util and util.NetworkStringToID and util.NetworkStringToID("flash_client_report") ~= 0 then
        net.Start("flash_client_report")
        net.WriteString(mode)
        net.SendToServer()
    end
end

local function reportDelivery(mode)
    if reportedMode == mode then return end
    reportedMode = mode
    FL.Stats.deliveryMode = mode
    if clNetReady then
        sendDeliveryReport(mode)
    else
        pendingReport = mode
    end
end

local function getTargetPacks()
    local wire = FL.GetReplicatedPackList and FL.GetReplicatedPackList() or (FL.ConVars.packs and FL.ConVars.packs:GetString() or "")
    if wire ~= "" then
        local list = FL.ParsePackList(wire)
        if #list > 0 then return list end
    end
    local md5 = FL.ConVars.md5 and FL.ConVars.md5:GetString() or ""
    if FL.IsValidMd5(md5) then
        local sha = FL.ConVars.sha256 and FL.ConVars.sha256:GetString() or ""
        local raw = FL.ConVars.rawSize and tonumber(FL.ConVars.rawSize:GetString()) or 0
        return {
            {
                name    = "default",
                md5     = md5:lower(),
                sha256  = (sha ~= "" and FL.IsValidHex(sha, 16, 64)) and sha:lower() or nil,
                rawSize = raw,
            },
        }
    end
    return {}
end

local function mountPackData(desc, data, sourceLabel, deliveryMode, persistCache)
    local t0 = sysTime()
    local vfs, count, sizes = FL.ParsePack(data, { expectedSha256 = desc.sha256 })
    local parseMs = (sysTime() - t0) * 1000
    if not vfs then
        return false, count
    end

    if persistCache then
        writeLocalCache(desc.md5, data)
    end

    for p, src in pairs(vfs) do
        FL.VFS[p]           = src
        FL.VFSSizes[p]      = sizes[p]
        FL.CompiledCache[p] = nil
        indexVfsPath(p)
    end

    if not loadedPacks[desc.md5] then
        loadedPacks[desc.md5] = true
        FL.Stats.packsLoaded  = FL.Stats.packsLoaded + 1
        FL.Stats.packBytes    = FL.Stats.packBytes + #data
    end

    local totalFiles = 0
    for _ in pairs(FL.VFSSizes) do totalFiles = totalFiles + 1 end
    FL.Stats.fileCount = totalFiles
    FL.Stats.parseMs   = FL.Stats.parseMs + parseMs
    FL.Stats.sources[desc.name] = sourceLabel
    FL.Hash    = desc.md5
    FL.Enabled = true

    log("VFS mounted pack '%s' — %d files (%s B) in %.2f ms via %s (%s).",
        desc.name, count, string.Comma(#data), parseMs, deliveryMode, sourceLabel)
    return true
end

-- ── Hybrid fallback: 1) direct http.Fetch  2) chunked LZMA net stream ─────────
local netBuffers = {} -- md5 -> { chunks = {}, received = 0, total = 0, desc = ... }

local function requestNetFallback(desc)
    if not (net and net.Start and util and util.NetworkStringToID) then return false end
    if util.NetworkStringToID("flash_req_pack") == 0 then return false end
    if not clNetReady then
        queuedNetReqs[#queuedNetReqs + 1] = desc
        return true
    end
    log("requesting pack '%s' (%s) via server net fallback…", desc.name, desc.md5:sub(1, 12))
    netBuffers[desc.md5] = { chunks = {}, received = 0, total = 0, desc = desc }
    net.Start("flash_req_pack")
    net.WriteString(desc.md5)
    net.SendToServer()
    return true
end

if net and net.Receive then
    net.Receive("flash_pack_chunk", function()
        local md5    = net.ReadString()
        local idx    = net.ReadUInt(16)
        local total  = net.ReadUInt(16)
        local len    = net.ReadUInt(16)
        local bytes  = len > 0 and net.ReadData(len) or ""

        local state = netBuffers[md5]
        if not state or total == 0 or idx < 1 or idx > total then return end
        state.total = total
        if not state.chunks[idx] then
            state.chunks[idx] = bytes
            state.received = state.received + 1
        end

        if state.received == state.total then
            netBuffers[md5] = nil
            pendingFallbk[md5] = nil
            local compressed = table.concat(state.chunks)
            local raw = util and util.Decompress and util.Decompress(compressed) or nil
            if not raw then
                log("net fallback decompress failed for pack '%s'", state.desc.name)
                return
            end
            local ok, err = mountPackData(state.desc, raw, "net-fallback", "net", true)
            if ok then
                reportDelivery("net")
            else
                log("net fallback pack '%s' rejected: %s", state.desc.name, tostring(err))
            end
        end
    end)
end

local function triggerHybridFallback(desc)
    if loadedPacks[desc.md5] or pendingFallbk[desc.md5] then return end
    pendingFallbk[desc.md5] = true

    local dlCv = GetConVar("sv_downloadurl")
    local baseUrl = dlCv and dlCv:GetString() or ""
    if http and http.Fetch and baseUrl:match("^https?://") then
        local cleanBase = baseUrl:gsub("/+$", "")
        local url = cleanBase .. "/data/flash/" .. desc.md5 .. ".bsp"
        http.Fetch(url, function(body, _, _, code)
            if code == 200 and isstring(body) and #body >= 12 then
                pendingFallbk[desc.md5] = nil
                local ok, err = mountPackData(desc, body, url, "http", true)
                if ok then
                    reportDelivery("http")
                    return
                end
                log("http fallback pack '%s' rejected (%s) — trying net fallback.", desc.name, tostring(err))
            end
            if not requestNetFallback(desc) then
                pendingFallbk[desc.md5] = nil
            end
        end, function()
            if not requestNetFallback(desc) then
                pendingFallbk[desc.md5] = nil
            end
        end)
        return
    end

    if not requestNetFallback(desc) then
        pendingFallbk[desc.md5] = nil
    end
end

-- ── Boot probe loop ───────────────────────────────────────────────────────────
local RETRY_INTERVAL   = 0.5
local FALLBACK_AFTER   = 4   -- ~2 s before triggering http/net fallback for missing packs
local MAX_TRIES        = 24  -- 12 s total budget
local TIMER_ID         = "flash.cl.bootretry"
local tries, done      = 0, false

local function attempt()
    if done then return end
    tries = tries + 1
    FL.Stats.tries = tries

    local targets = getTargetPacks()
    if #targets == 0 then
        if tries >= MAX_TRIES then
            done, FL.Enabled = true, false
            log("no Flash packs advertised after %d checks (~%.0fs) — using normal include().",
                tries, MAX_TRIES * RETRY_INTERVAL)
        end
        return
    end

    FL.Stats.packsTotal = #targets
    local allLoaded = true
    local bestDelivery = nil

    for i = 1, #targets do
        local desc = targets[i]
        if not loadedPacks[desc.md5] then
            local p, ptype, mode = locatePack(desc.md5)
            if p then
                local data = file.Read(p, ptype)
                if data and (desc.rawSize <= 0 or #data == desc.rawSize or tries >= MAX_TRIES) then
                    local ok, err = mountPackData(desc, data, p .. " [" .. ptype .. "]", mode, false)
                    if ok then
                        bestDelivery = bestDelivery or mode
                    elseif tries >= MAX_TRIES then
                        log("pack '%s' parse/auth failed: %s", desc.name, tostring(err))
                    end
                end
            end

            if not loadedPacks[desc.md5] then
                allLoaded = false
                if tries == FALLBACK_AFTER then
                    triggerHybridFallback(desc)
                end
            end
        end
    end

    if allLoaded then
        done = true
        FL.PruneLocalCache(loadedPacks)
        reportDelivery(bestDelivery or "fastdl")
        return
    end

    if tries >= MAX_TRIES then
        done = true
        if FL.Stats.packsLoaded == 0 then
            FL.Enabled = false
            reportDelivery("miss")
            log("pack(s) NOT loaded after %d tries (~%.0fs) — FastDL miss. Verify sv_downloadurl or enable flash_net_fallback.",
                tries, MAX_TRIES * RETRY_INTERVAL)
        else
            reportDelivery(bestDelivery or "fastdl")
        end
    end
end

attempt()
if not done then
    timer.Create(TIMER_ID, RETRY_INTERVAL, 0, function()
        attempt()
        if done then timer.Remove(TIMER_ID) end
    end)
end

hook.Add("InitPostEntity", "flash.cl.ready", function()
    clNetReady = true
    if not done then attempt() end
    if pendingReport then
        local m = pendingReport
        pendingReport = nil
        sendDeliveryReport(m)
    end
    if #queuedNetReqs > 0 then
        local reqs = queuedNetReqs
        queuedNetReqs = {}
        for i = 1, #reqs do
            if not loadedPacks[reqs[i].md5] then
                requestNetFallback(reqs[i])
            end
        end
    end
    hook.Remove("InitPostEntity", "flash.cl.ready")
end)

-- ── Diagnostics ───────────────────────────────────────────────────────────────
concommand.Add("flash_debug", function(_, _, args)
    local verbose = args and args[1] == "verbose"
    local function p(fmt, ...) print(string.format("[Flash-debug] " .. fmt, ...)) end

    p("==== Standalone Flash v%s — client state ====", FL.VERSION)
    p("Enabled:  %s (delivery=%s, packs=%d/%d)",
        tostring(FL.Enabled), tostring(FL.Stats.deliveryMode), FL.Stats.packsLoaded, FL.Stats.packsTotal)
    p("md5:      %s", FL.ConVars.md5 and FL.ConVars.md5:GetString() or "<unset>")
    p("sha256:   %s", FL.ConVars.sha256 and FL.ConVars.sha256:GetString() ~= "" and FL.ConVars.sha256:GetString():sub(1, 16) .. "…" or "<per-pack/none>")

    local count, bytes, paths = 0, 0, {}
    for path, sz in pairs(FL.VFSSizes) do
        count = count + 1
        bytes = bytes + sz
        paths[#paths + 1] = { path = path, size = sz }
    end
    table.sort(paths, function(a, b) return a.path < b.path end)
    p("VFS:      %d files, %s B uncompressed", count, string.Comma(bytes))
    p("Timing:   parse=%.2f ms | compile=%.2f ms | tries=%d",
        FL.Stats.parseMs, FL.Stats.compileMs, FL.Stats.tries)

    local fromVfs, fromInc = 0, 0
    for _ in pairs(FL.LoadedFromVFS) do fromVfs = fromVfs + 1 end
    for _ in pairs(FL.LoadedFromInclude) do fromInc = fromInc + 1 end
    p("Served:   %d unique from VFS (%d hits, %d chunk-cache hits) | %d from engine fallback",
        fromVfs, FL.Stats.vfsHits, FL.Stats.cacheHits, fromInc)

    local raw = FL.ConVars.rawSize and tonumber(FL.ConVars.rawSize:GetString()) or 0
    local bz2 = FL.ConVars.bz2Size and tonumber(FL.ConVars.bz2Size:GetString()) or 0
    if raw > 0 and bz2 > 0 then
        p("Wire:     %s B raw -> %s B bz2 (%.1f%% saved)", string.Comma(raw), string.Comma(bz2), (1 - bz2 / raw) * 100)
    end

    if verbose then
        p("--- VFS files ---")
        for i = 1, #paths do
            local e = paths[i]
            local mark = FL.LoadedFromVFS[e.path] and "Y" or " "
            p("  [%s] %7d B  %s", mark, e.size, e.path)
        end
    else
        p("(Run 'flash_debug verbose' to list all %d packed files, or 'flash_misses' for engine fallbacks.)", count)
    end
    p("==== end ====")
end)

concommand.Add("flash_misses", function()
    local list = {}
    for p in pairs(FL.LoadedFromInclude) do list[#list + 1] = p end
    table.sort(list)
    print(string.format("[Flash] Engine fallback includes (%d unique):", #list))
    for i = 1, #list do
        print("  " .. list[i])
    end
end)

concommand.Add("flash_bench", function()
    local files = FL.Stats.fileCount or 0
    local bytes = FL.Stats.packBytes or 0
    local parseMs = FL.Stats.parseMs or 0
    local compileMs = FL.Stats.compileMs or 0
    local mbps = parseMs > 0 and ((bytes / 1048576) / (parseMs / 1000)) or 0
    local savedRoundtrips = math.max(0, files - (FL.Stats.packsLoaded or 1))
    print(string.format("[Flash-bench] v%s | delivery=%s | packs=%d | files=%d (%s B)",
        FL.VERSION, tostring(FL.Stats.deliveryMode), FL.Stats.packsLoaded, files, string.Comma(bytes)))
    print(string.format("[Flash-bench] parse=%.2f ms (%.1f MB/s) | compile=%.2f ms | total=%.2f ms",
        parseMs, mbps, compileMs, parseMs + compileMs))
    print(string.format("[Flash-bench] HTTP roundtrips eliminated: %d (at ~25 ms/file = ~%.1f s connect saved)",
        savedRoundtrips, (savedRoundtrips * 25) / 1000))
end)

concommand.Add("flash_status", function()
    local vfs, bytes = 0, 0
    for _, sz in pairs(FL.VFSSizes) do vfs = vfs + 1; bytes = bytes + sz end
    local fromVfs = 0; for _ in pairs(FL.LoadedFromVFS) do fromVfs = fromVfs + 1 end
    local fromInc = 0; for _ in pairs(FL.LoadedFromInclude) do fromInc = fromInc + 1 end
    print("flash.realm=client")
    print("flash.version=" .. FL.VERSION)
    print("flash.enabled=" .. tostring(FL.Enabled == true))
    print("flash.delivery=" .. tostring(FL.Stats.deliveryMode))
    print("flash.packs=" .. FL.Stats.packsLoaded .. "/" .. FL.Stats.packsTotal)
    print("flash.md5=" .. (FL.ConVars.md5 and FL.ConVars.md5:GetString() or ""))
    print("flash.vfs_files=" .. vfs)
    print("flash.vfs_bytes=" .. bytes)
    print("flash.loaded_from_vfs=" .. fromVfs)
    print("flash.loaded_from_fallback=" .. fromInc)
    print("flash.vfs_hits=" .. tostring(FL.Stats.vfsHits))
    print("flash.cache_hits=" .. tostring(FL.Stats.cacheHits))
    print("flash.parse_ms=" .. string.format("%.2f", FL.Stats.parseMs))
    print("flash.compile_ms=" .. string.format("%.2f", FL.Stats.compileMs))
    print("flash.raw_size=" .. (FL.ConVars.rawSize and FL.ConVars.rawSize:GetString() or "0"))
    print("flash.bz2_size=" .. (FL.ConVars.bz2Size and FL.ConVars.bz2Size:GetString() or "0"))
end)

