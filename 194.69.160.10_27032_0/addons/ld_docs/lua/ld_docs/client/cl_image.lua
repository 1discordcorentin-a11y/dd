-- oink.industries
-- lua source: addons/ld_docs/lua/ld_docs/client/cl_image.lua
-- LD_Docs · remote image cache (URL -> DATA -> Material)
-- Joueur colle une URL https (Imgur / Discord / …) ; PNG/JPEG uniquement.
if not CLIENT then return end

LD_Docs = LD_Docs or {}

local CACHE_DIR = "ld_docs/img"
local MAX_BYTES = 1.5 * 1024 * 1024 -- 1.5 Mo
local cache = {} -- url -> { status, mat, err, path }

--[[
materialOk — Material chargeable.
@param mat IMaterial|nil
@return boolean
]]
local function materialOk(mat)
	return mat and not mat:IsError()
end

--[[
tryMaterial — tente plusieurs flags Material.
@param path string
@return IMaterial|nil
]]
local function tryMaterial(path)
	if not path or path == "" then return nil end
	local mat = Material(path, "smooth noclamp")
	if materialOk(mat) then return mat end
	mat = Material(path, "smooth")
	if materialOk(mat) then return mat end
	mat = Material(path)
	if materialOk(mat) then return mat end
	return nil
end

--[[
urlHash — id fichier stable pour une URL.
@param url string
@return string
]]
local function urlHash(url)
	return util.CRC(url) or tostring(#url)
end

--[[
detectExt — extension depuis magic bytes.
@param body string
@return string|nil "png"|"jpg"
]]
local function detectExt(body)
	if not body or #body < 8 then return nil end
	local b1, b2, b3, b4 = string.byte(body, 1, 4)
	-- PNG
	if b1 == 0x89 and b2 == 0x50 and b3 == 0x4E and b4 == 0x47 then
		return "png"
	end
	-- JPEG
	if b1 == 0xFF and b2 == 0xD8 and b3 == 0xFF then
		return "jpg"
	end
	return nil
end

--[[
ensureDirs — cree le dossier cache DATA.
]]
local function ensureDirs()
	file.CreateDir("ld_docs")
	file.CreateDir(CACHE_DIR)
end

--[[
loadFromDisk — charge un Material deja en DATA.
@param url string
@param entry table
@return boolean
]]
local function loadFromDisk(url, entry)
	local hash = urlHash(url)
	for _, ext in ipairs({ "png", "jpg" }) do
		local rel = CACHE_DIR .. "/" .. hash .. "." .. ext
		if file.Exists(rel, "DATA") then
			local mat = tryMaterial("../data/" .. rel)
			if mat then
				entry.status = "ready"
				entry.mat = mat
				entry.path = rel
				entry.err = nil
				return true
			end
		end
	end
	return false
end

--[[
startFetch — telecharge l'image si absente.
@param url string
@param entry table
]]
local function startFetch(url, entry)
	if entry.status == "loading" or entry.status == "ready" then return end
	entry.status = "loading"
	entry.err = nil

	http.Fetch(url, function(body, _, _, code)
		if code ~= 200 or not body then
			entry.status = "error"
			entry.err = "http_" .. tostring(code or 0)
			entry.failAt = CurTime()
			return
		end
		if #body > MAX_BYTES then
			entry.status = "error"
			entry.err = "too_large"
			entry.failAt = CurTime()
			return
		end
		local ext = detectExt(body)
		if not ext then
			entry.status = "error"
			entry.err = "bad_format"
			entry.failAt = CurTime()
			return
		end
		ensureDirs()
		local rel = CACHE_DIR .. "/" .. urlHash(url) .. "." .. ext
		file.Write(rel, body)
		local mat = tryMaterial("../data/" .. rel)
		if not mat then
			entry.status = "error"
			entry.err = "material"
			entry.failAt = CurTime()
			return
		end
		entry.status = "ready"
		entry.mat = mat
		entry.path = rel
		entry.err = nil
		entry.failAt = nil
		hook.Run("LD_Docs.ImageReady", url)
	end, function()
		entry.status = "error"
		entry.err = "fetch"
		entry.failAt = CurTime()
	end)
end

--[[
LD_Docs.GetImageMaterial — Material cache pour une URL (declenche fetch).
@param url string?
@return IMaterial|nil, string status ("idle"|"loading"|"ready"|"error"|"empty")
]]
function LD_Docs.GetImageMaterial(url)
	url = LD_Docs.SanitizeImageUrl(url)
	if url == "" then return nil, "empty" end

	local entry = cache[url]
	if not entry then
		entry = { status = "idle", mat = nil, err = nil }
		cache[url] = entry
		if loadFromDisk(url, entry) then
			return entry.mat, "ready"
		end
		startFetch(url, entry)
		return nil, entry.status
	end

	if entry.status == "ready" and materialOk(entry.mat) then
		return entry.mat, "ready"
	end
	if entry.status == "loading" then
		return nil, "loading"
	end
	if entry.status == "error" then
		-- retry automatique apres 8s (CDN / rate-limit)
		if (entry.failAt or 0) + 8 < CurTime() then
			if not loadFromDisk(url, entry) then
				startFetch(url, entry)
			end
		end
		return nil, "error"
	end

	-- idle
	if loadFromDisk(url, entry) then
		return entry.mat, "ready"
	end
	startFetch(url, entry)
	return nil, entry.status
end

--[[
LD_Docs.PrefetchImage — demarre le telechargement sans attendre.
@param url string?
]]
function LD_Docs.PrefetchImage(url)
	LD_Docs.GetImageMaterial(url)
end

--[[
LD_Docs.ImageStatusLabel — texte UI pour un status.
@param status string
@return string
]]
function LD_Docs.ImageStatusLabel(status)
	if status == "loading" then return "Chargement…" end
	if status == "error" then return "Image indisponible (lien direct PNG/JPEG)" end
	if status == "empty" then return "Collez une URL https (Imgur, Discord…)" end
	return ""
end

