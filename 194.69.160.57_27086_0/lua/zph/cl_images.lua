-- oink.industries
-- lua source: lua/zph/cl_images.lua
-- Картинки за посиланням: один кеш для всіх застосунків (Shop, Market, Upgrader, Crypto).
-- Спершу качаємо самі; якщо посилання вже не працює (Discord-посилання живуть ~добу) - беремо копію з сервера.
local DIR = "zph/img_cache"
local MAX_BYTES = 6 * 1024 * 1024
local RETRY = 15 -- сек.: не вийшло -> спробувати ще раз (напр. посилання щойно збережене на сервері)

local state = {}   -- url -> { status = queued/loading/server/ready/failed, path }
local byCrc = {}   -- crc -> url (для відповіді сервера)
local parts = {}   -- crc -> { total, got, [i] = data }
local mats = {}
local jobs = 0

local function Ext(body)
	if not isstring(body) or #body < 8 or #body > MAX_BYTES then return end
	if string.sub(body, 1, 8) == string.char(137, 80, 78, 71, 13, 10, 26, 10) then return ".png" end
	if string.sub(body, 1, 3) == string.char(255, 216, 255) then return ".jpg" end
end

local function Save(url, body, ext)
	file.CreateDir(DIR)
	local name = DIR .. "/" .. util.CRC(url) .. ext
	file.Write(name, body)
	local st = state[url]
	st.status = "ready"
	st.path = "data/" .. name
	mats[st.path] = nil
	hook.Run("ZPH_ImageReady", url)
end

local function AskServer(url)
	local st = state[url]
	st.status = "server"
	byCrc[util.CRC(url)] = url
	net.Start("ZPH_Img")
	net.WriteString(url)
	net.SendToServer()
end

local Pump
Pump = function()
	if jobs >= 2 then return end
	for url, st in pairs(state) do
		if jobs >= 2 then return end
		if st.status == "queued" then
			st.status = "loading"
			jobs = jobs + 1
			local function Next() jobs = math.max(0, jobs - 1) Pump() end
			if not http or not http.Fetch then AskServer(url) Next() return end
			http.Fetch(ZPH.ImageFetchURL(url), function(body, _, _, code)
				local ext = (tonumber(code) or 200) < 400 and Ext(body)
				if ext then Save(url, body, ext) else AskServer(url) end
				Next()
			end, function()
				AskServer(url)
				Next()
			end)
		end
	end
end

-- шлях "data/..." до картинки або nil, поки вона вантажиться / якщо не вийшло
function ZPH.RemoteImage(url)
	if not isstring(url) or not string.match(string.lower(url), "^https?://") then return end
	local st = state[url]
	if not st then
		local crc = util.CRC(url)
		for _, ext in ipairs({ ".png", ".jpg" }) do
			if file.Exists(DIR .. "/" .. crc .. ext, "DATA") then
				st = { status = "ready", path = "data/" .. DIR .. "/" .. crc .. ext }
				break
			end
		end
		state[url] = st or { status = "queued" }
		st = state[url]
		if st.status == "queued" then Pump() end
	elseif st.status == "failed" and RealTime() >= (st.retry or 0) then
		st.status = "queued"
		Pump()
	end
	return st.status == "ready" and st.path or nil
end

-- готовий Material або nil
function ZPH.RemoteMaterial(url)
	local path = ZPH.RemoteImage(url)
	if not path then return end
	if not mats[path] then mats[path] = Material(path, "smooth") end
	local m = mats[path]
	if m and not m:IsError() then return m end
end

-- відповідь сервера: файл частинами (total = 0 - у сервера теж нема)
net.Receive("ZPH_Img", function()
	local crc = net.ReadString()
	local idx = net.ReadUInt(8)
	local total = net.ReadUInt(8)
	local url = byCrc[crc]
	if not url or not state[url] then return end
	if total == 0 then
		state[url].status = "failed"
		state[url].retry = RealTime() + RETRY
		parts[crc] = nil
		return
	end
	local len = net.ReadUInt(16)
	local data = net.ReadData(len)
	local p = parts[crc]
	if not p or p.total ~= total then p = { total = total, got = 0 } parts[crc] = p end
	if not p[idx] then
		p[idx] = data
		p.got = p.got + 1
	end
	if p.got < total then return end
	parts[crc] = nil
	local body = table.concat(p, "", 1, total)
	local ext = Ext(body)
	if ext then Save(url, body, ext) else
		state[url].status = "failed"
		state[url].retry = RealTime() + RETRY
	end
end)

-- ===== Іконки предметів з гри =====
-- Q-меню завжди дає "entities/<class>.png", але старі аддони (напр. seal6-c4) мають лише
-- vgui/entities/<class>.vmt або свій IconOverride - тоді Material() малює рожево-чорну шахівницю.
-- Перебираємо варіанти так само, як це робить сам ContentIcon, і повертаємо робочий шлях (або "").
local iconCache = {}

local function MatOK(path)
	if path == "" then return false end
	local ok, m = pcall(Material, path)
	return ok and m and not m:IsError()
end

function ZPH.GameIconPath(path, class)
	path = string.gsub(string.Trim(tostring(path or "")), "^materials/", "")
	class = tostring(class or "")
	if string.sub(string.lower(path), -4) == ".mdl" then return path end
	local key = path .. "|" .. class
	if iconCache[key] ~= nil then return iconCache[key] end
	local list_ = {}
	local function Add(p)
		if isstring(p) and p ~= "" then list_[#list_ + 1] = (string.gsub(string.Trim(p), "^materials/", "")) end
	end
	Add(path)
	if path ~= "" then Add((string.gsub(string.gsub(path, "^entities/", "vgui/entities/"), "%.png$", ""))) end
	if class ~= "" and not string.find(class, "%.mdl$") then
		local def = weapons and weapons.GetStored and weapons.GetStored(class)
		if istable(def) then Add(def.IconOverride) end
		for _, listName in ipairs({ "Weapon", "SpawnableEntities", "NPC", "Vehicles" }) do
			local entry = (list.Get(listName) or {})[class]
			if istable(entry) then Add(entry.IconOverride) end
		end
		Add("entities/" .. class .. ".png")
		Add("weapons/" .. class .. ".png")
		Add("vgui/entities/" .. class)
	end
	local found = ""
	for _, candidate in ipairs(list_) do
		if MatOK(candidate) then found = candidate break end
	end
	iconCache[key] = found
	return found
end

