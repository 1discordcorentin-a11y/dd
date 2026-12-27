-- oink.industries
-- lua source: addons/flash_loader/lua/flash_loader/sh_core.lua
-- flash_loader/lua/flash_loader/sh_core.lua
-- Standalone Flash v2.1 — shared core:
--   • FLSH v1/v2 binary parser with headersOnly mode (zero source alloc on server)
--     and server-authenticated SHA-256 verification.
--   • GMod-accurate path normalization (incl. composed gamemodes like Paradox/ParadoxRP).
--   • Engine-managed entrypoint protection (autorun, SWEPs, ENT, effects, gamemode roots).
--   • Single-pack & multi-pack (vendor + app) wire codec.

Flash = Flash or {}
local FL = Flash

FL.VERSION = "2.2.1"

FL.VFS               = FL.VFS               or {} -- normalized path -> Lua source string (or true once compiled & released)
FL.VFSSizes          = FL.VFSSizes          or {} -- normalized path -> original byte length
FL.CompiledCache     = FL.CompiledCache     or {} -- normalized path -> compiled Lua chunk function
FL.LoadedFromVFS     = FL.LoadedFromVFS     or {} -- normalized path -> byte size
FL.LoadedFromInclude = FL.LoadedFromInclude or {} -- raw/normalized path -> true (engine fallback)
FL.Enabled           = FL.Enabled           or false

-- ── Replicated convars ────────────────────────────────────────────────────────
-- FCVAR_REPLICATED only (never FCVAR_PROTECTED, which blocks replication to clients).
local function rcvar(name, default, help)
    if not ConVarExists(name) then
        return CreateConVar(name, default, FCVAR_REPLICATED, help)
    end
    return GetConVar(name)
end

FL.ConVars = FL.ConVars or {}
FL.ConVars.md5     = rcvar("flash_md5",      "",  "Current Flash pack md5 (replicated; single-pack / primary).")
FL.ConVars.sha256  = rcvar("flash_sha256",   "",  "Expected Flash pack sha256 for client authentication (replicated).")
FL.ConVars.rawSize = rcvar("flash_raw_size", "0", "Uncompressed Flash pack size in bytes (replicated).")
FL.ConVars.bz2Size = rcvar("flash_bz2_size", "0", "bz2-compressed Flash pack size in bytes (replicated).")
FL.ConVars.packs   = rcvar("flash_packs",    "",  "Active Flash pack descriptors slot 1 (replicated, <=220B).")
FL.ConVars.packs2  = rcvar("flash_packs_2",  "",  "Active Flash pack descriptors slot 2 (replicated, <=220B).")
FL.ConVars.packs3  = rcvar("flash_packs_3",  "",  "Active Flash pack descriptors slot 3 (replicated, <=220B).")
FL.ConVars.packs4  = rcvar("flash_packs_4",  "",  "Active Flash pack descriptors slot 4 (replicated, <=220B).")
FL.ConVars.packSlots = { FL.ConVars.packs, FL.ConVars.packs2, FL.ConVars.packs3, FL.ConVars.packs4 }

-- ── Validation helpers ────────────────────────────────────────────────────────
local strByte = string.byte
local strSub  = string.sub

function FL.IsValidMd5(md5)
    return isstring(md5) and #md5 == 32 and md5:match("^%x+$") ~= nil
end

function FL.IsValidHex(s, minLen, maxLen)
    return isstring(s) and #s >= minLen and #s <= maxLen and s:match("^%x+$") ~= nil
end

-- ── Protected & engine-managed entrypoints ────────────────────────────────────
-- Files the engine loads directly (without _G.include) or Flash's own bootstrap.
-- Suppressing AddCSLuaFile on these would break SWEPs, ENT, effects, autorun, or Flash.
local PROTECTED_EXACT = {
    ["autorun/00_flash_loader.lua"] = true,
    ["flash_loader/sh_core.lua"]    = true,
    ["flash_loader/cl_loader.lua"]  = true,
    ["flash_loader/sv_loader.lua"]  = true,
    ["cl_init.lua"]                 = true,
    ["shared.lua"]                  = true,
    ["init.lua"]                    = true,
}

function FL.IsProtectedPath(normPath)
    if not isstring(normPath) or normPath == "" then return true end
    if PROTECTED_EXACT[normPath] then return true end
    if normPath:match("^autorun/") then return true end
    if normPath:match("^weapons/[^/]+/cl_init%.lua$") then return true end
    if normPath:match("^weapons/[^/]+/shared%.lua$") then return true end
    if normPath:match("^weapons/[^/]+/init%.lua$") then return true end
    if normPath:match("^entities/[^/]+/cl_init%.lua$") then return true end
    if normPath:match("^entities/[^/]+/shared%.lua$") then return true end
    if normPath:match("^entities/[^/]+/init%.lua$") then return true end
    if normPath:match("^effects/[^/]+/init%.lua$") then return true end
    return false
end

-- ── Path normalization & GMod-accurate caller-relative resolution ─────────────
function FL.NormalizePath(raw)
    if not isstring(raw) or raw == "" then return nil end
    local s = raw:gsub("\\", "/"):gsub("/+", "/")
    s = s:gsub("^/", "")
    local parts = {}
    for seg in s:gmatch("[^/]+") do
        if seg == ".." then
            if #parts > 0 then
                parts[#parts] = nil
            end
        elseif seg ~= "." then
            parts[#parts + 1] = seg
        end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, "/")
end

-- Normalize a debug.getinfo(lvl, "S").source string to its include-relative path.
function FL.NormalizeSource(src)
    if not isstring(src) or src == "" then return nil end
    local s = src:gsub("^@", ""):gsub("\\", "/"):gsub("/+", "/")
    local rel = s:match("^gamemodes/[^/]+/gamemode/(.+)$")
        or s:match("^gamemodes/[^/]+/entities/(.+)$")
        or s:match("^addons/[^/]+/lua/(.+)$")
        or s:match("^lua/(.+)$")
        or s
    return FL.NormalizePath(rel)
end

-- Composed-gamemode source normalization (e.g. "@gamemodes/paradox/gamemode/load.lua" -> "paradox/gamemode/load.lua").
function FL.NormalizeGamemodeRelative(src)
    if not isstring(src) or src == "" then return nil end
    local s = src:gsub("^@", ""):gsub("\\", "/"):gsub("/+", "/")
    local gmRel = s:match("^gamemodes/(.+)$")
    if not gmRel then return nil end
    return FL.NormalizePath(gmRel)
end

function FL.Dirname(p)
    if not isstring(p) then return nil end
    return p:match("^(.+)/[^/]+$")
end

-- Return up to 3 deduped candidates matching Garry's Mod's include()/AddCSLuaFile()
-- resolution order: caller-relative, composed-gamemode-relative, then root-relative.
function FL.ResolveCallerCandidates(rawPath, callerSource)
    if not isstring(rawPath) or rawPath == "" then return nil, nil, nil end
    local rootCand = FL.NormalizePath(rawPath)
    if not rootCand then return nil, nil, nil end

    local firstByte = strByte(rawPath, 1)
    if firstByte == 47 or firstByte == 92 then -- explicit leading '/' or '\'
        return rootCand, nil, nil
    end

    local c1, c2, c3
    local function push(cand)
        if not cand then return end
        if cand == c1 or cand == c2 or cand == c3 then return end
        if not c1 then c1 = cand
        elseif not c2 then c2 = cand
        elseif not c3 then c3 = cand end
    end

    if callerSource then
        local normSrc = FL.NormalizeSource(callerSource)
        local dir = normSrc and FL.Dirname(normSrc) or nil
        if dir and dir ~= "" then
            push(FL.NormalizePath(dir .. "/" .. rawPath))
        end
        local gmSrc = FL.NormalizeGamemodeRelative(callerSource)
        local gmDir = gmSrc and FL.Dirname(gmSrc) or nil
        if gmDir and gmDir ~= "" then
            push(FL.NormalizePath(gmDir .. "/" .. rawPath))
        end
    end
    push(rootCand)
    return c1, c2, c3
end

-- ── Multi-pack wire descriptor codec (fits inside GMod's 255-byte replicated ConVar) ──
-- Format: "name:md5:sha256prefix32:rawSize;..."
local MAX_CONVAR_SLOT_BYTES = 220

local function encodeOnePack(p, idx)
    local name = tostring(p.name or ("pack" .. idx)):gsub("[^%w_%-]", "")
    local shaPrefix = isstring(p.sha256) and strSub(p.sha256, 1, 16) or ""
    return string.format("%s:%s:%s:%d", name, tostring(p.md5 or ""), shaPrefix, tonumber(p.rawSize) or 0)
end

function FL.EncodePackList(packs)
    if not packs or #packs == 0 then return "" end
    local parts = {}
    for i = 1, #packs do
        parts[#parts + 1] = encodeOnePack(packs[i], i)
    end
    return table.concat(parts, ";")
end

-- Shard pack descriptors across flash_packs..flash_packs_4 so every replicated ConVar
-- stays strictly under Source Engine's 255-byte NET_SetConVar truncation ceiling.
function FL.SetReplicatedPackList(packs)
    local slots = FL.ConVars.packSlots
    if not slots then return end
    local buckets = {}
    for i = 1, #slots do buckets[i] = "" end

    if packs and #packs > 0 then
        local cur = 1
        for i = 1, #packs do
            local entry = encodeOnePack(packs[i], i)
            local existing = buckets[cur]
            local candidate = existing == "" and entry or (existing .. ";" .. entry)
            if #candidate > MAX_CONVAR_SLOT_BYTES and cur < #slots then
                cur = cur + 1
                buckets[cur] = entry
            else
                buckets[cur] = candidate
            end
        end
    end

    for i = 1, #slots do
        if slots[i] then
            slots[i]:SetString(buckets[i])
        end
    end
end

function FL.GetReplicatedPackList()
    local slots = FL.ConVars.packSlots
    if not slots then
        return FL.ConVars.packs and FL.ConVars.packs:GetString() or ""
    end
    local parts = {}
    for i = 1, #slots do
        local v = slots[i] and slots[i]:GetString() or ""
        if v ~= "" then
            parts[#parts + 1] = v
        end
    end
    return table.concat(parts, ";")
end

function FL.ParsePackList(wire)
    if not isstring(wire) or wire == "" then return {} end
    local out = {}
    for entry in wire:gmatch("[^;]+") do
        local name, md5, sha, raw = entry:match("^([^:]+):([^:]+):([^:]*):(%d+)$")
        if name and FL.IsValidMd5(md5) then
            out[#out + 1] = {
                name    = name,
                md5     = md5:lower(),
                sha256  = (sha ~= "" and FL.IsValidHex(sha, 16, 64)) and sha:lower() or nil,
                rawSize = tonumber(raw) or 0,
            }
        end
    end
    return out
end

-- ── Binary pack reader (FLSH v1 & v2 — byte-identical to packer/lib.mjs) ──────
local function readU16(s, o)
    local b1, b2 = strByte(s, o, o + 1)
    return b1 + b2 * 256
end

local function readU32(s, o)
    local b1, b2, b3, b4 = strByte(s, o, o + 3)
    return b1 + b2 * 256 + b3 * 65536 + b4 * 16777216
end

local UTF8_BOM = "\239\187\191"

-- Parse a FLSH binary pack.
-- opts (optional): boolean headersOnly OR { headersOnly = bool, expectedSha256 = hexString }
-- Returns (vfs, count, sizes, sha256) on success, or (nil, err) on failure.
function FL.ParsePack(data, opts)
    if not isstring(data) or #data < 12 then
        return nil, "pack too small (" .. tostring(isstring(data) and #data or 0) .. " B)"
    end
    local headersOnly = false
    local expectedSha = nil
    if opts == true then
        headersOnly = true
    elseif type(opts) == "table" then
        headersOnly = opts.headersOnly == true
        expectedSha = isstring(opts.expectedSha256) and opts.expectedSha256 ~= "" and opts.expectedSha256:lower() or nil
    end

    local totalLen = #data
    if strSub(data, 1, 4) ~= "FLSH" then
        return nil, "bad magic '" .. strSub(data, 1, 4) .. "'"
    end
    local version = readU32(data, 5)
    if version ~= 1 and version ~= 2 then
        return nil, "unsupported version " .. tostring(version)
    end
    local count = readU32(data, 9)

    -- Fail-fast integrity & server authentication BEFORE allocating any VFS entries!
    local packSha256 = nil
    local bodyEnd = totalLen
    if version >= 2 then
        if totalLen < 76 then return nil, "missing integrity footer" end
        local footerSha = strSub(data, totalLen - 63, totalLen):lower()
        if not FL.IsValidHex(footerSha, 64, 64) then
            return nil, "malformed sha256 footer"
        end
        if expectedSha and strSub(footerSha, 1, #expectedSha) ~= expectedSha then
            return nil, "pack authentication failed (sha256 != server)"
        end
        bodyEnd = totalLen - 64
        if util and util.SHA256 then
            local actual = util.SHA256(strSub(data, 1, bodyEnd)):lower()
            if actual ~= footerSha then
                return nil, "pack corrupted (sha256 mismatch)"
            end
            packSha256 = actual
        else
            packSha256 = footerSha
        end
    elseif expectedSha then
        return nil, "pack authentication failed (v1 pack has no sha256)"
    end

    local vfs, sizes = {}, {}
    local off = 13
    for i = 1, count do
        if off + 1 > bodyEnd then return nil, "truncated header at entry " .. i end
        local pathLen = readU16(data, off)
        off = off + 2
        if pathLen == 0 then return nil, "empty path at entry " .. i end
        if off + pathLen - 1 > bodyEnd then return nil, "truncated path at entry " .. i end
        local rawPath = strSub(data, off, off + pathLen - 1)
        off = off + pathLen

        if off + 3 > bodyEnd then return nil, "truncated length at entry " .. i end
        local contentLen = readU32(data, off)
        off = off + 4
        if contentLen > 0 and off + contentLen - 1 > bodyEnd then
            return nil, "truncated content at entry " .. i
        end

        local normPath = FL.NormalizePath(rawPath) or rawPath
        if headersOnly then
            vfs[normPath]   = true
            sizes[normPath] = contentLen
        else
            local content = contentLen > 0 and strSub(data, off, off + contentLen - 1) or ""
            if #content >= 3 and strSub(content, 1, 3) == UTF8_BOM then
                content = strSub(content, 4)
            end
            vfs[normPath]   = content
            sizes[normPath] = #content
        end
        off = off + contentLen
    end

    if off - 1 ~= bodyEnd then
        return nil, "unexpected trailing bytes (" .. tostring(bodyEnd - (off - 1)) .. " B)"
    end

    return vfs, count, sizes, packSha256
end

