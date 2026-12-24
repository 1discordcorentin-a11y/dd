-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/shared/sh_config.lua
-- LD Chat · shared config · .cursor/DESIGN.md
LD_Chat = LD_Chat or {}

-- DarkRP phrase keys and the corresponding LD Chat speech modes.
LD_Chat.NativeSpeechModes = { ooc = "hrp", whisper = "whisper", yell = "yell" }

local DEFAULTS = {
	MaxMessageLength = 160, -- hard cap against spam (synced to clients)
	MaxMessageLines = 4, -- newline spam cap (superadmin bypass)
	SendCooldown = 0.25,
	TypingTimeout = 4,
	MaxHistory = 120,
	FadeTime = 12,
	ShowTimestamps = true,
	EnableGIFs = false,
	EnableEmojis = true,
	EnableReply = true,
	EnablePM = true,
	GIFMaxHeight = 96,
	ShellW = 520,
	ShellH = 340,
	ShellMargin = 16,
	HudBottomInset = 168,

	-- DarkRP job categories that use Admin channel instead of Departement
	AdminJobCategories = {
		["Administratif"] = true,
	},

	-- CAMI privilege for Admin chat channel (integrated with SAM)
	AdminPrivilege = "LD_Chat_Admin",

	-- Distances fallback if GM.Config missing
	DistLocal = 250,
	DistWhisper = 90,
	DistYell = 550,

	DefaultTags = {
		["superadmin"] = { tag = "OWNER", r = 194, g = 59, b = 59 },
		["admin"] = { tag = "ADMIN", r = 194, g = 59, b = 59 },
		["moderator"] = { tag = "MOD", r = 59, g = 111, b = 160 },
		["vip"] = { tag = "VIP", r = 196, g = 168, b = 140 },
	},

	Restrictions = {},

	-- Speak modes on General tab
	Modes = {
		{ id = "local", label = "Proximite" },
		{ id = "all", label = "All" },
		{ id = "hrp", label = "HRP" },
		{ id = "yell", label = "Crier" },
		{ id = "whisper", label = "Chuchoter" },
	},
}

-- Merge defaults into existing table (hot-reload / partial Config safe)
LD_Chat.Config = LD_Chat.Config or {}
for k, v in pairs(DEFAULTS) do
	if LD_Chat.Config[k] == nil then
		LD_Chat.Config[k] = istable(v) and table.Copy(v) or v
	end
end
-- Migrate legacy HudClearance → HudBottomInset
if LD_Chat.Config.HudBottomInset == nil and LD_Chat.Config.HudClearance ~= nil then
	LD_Chat.Config.HudBottomInset = LD_Chat.Config.HudClearance
end
LD_Chat.Config.HudClearance = nil
if (LD_Chat.Config.HudBottomInset or 0) <= 118 then
	LD_Chat.Config.HudBottomInset = DEFAULTS.HudBottomInset
end
do
	local modes = LD_Chat.Config.Modes
	if istable(modes) then
		local hasHrp = false
		local allIdx
		for i, m in ipairs(modes) do
			if m.id == "yell" and m.label == "Yell" then
				m.label = "Crier"
			end
			if m.id == "local" and (m.label == "Local" or m.label == nil) then
				m.label = "Proximite"
			end
			if m.id == "hrp" then hasHrp = true end
			if m.id == "all" then allIdx = i end
		end
		if not hasHrp then
			table.insert(modes, (allIdx or 2) + 1, { id = "hrp", label = "HRP" })
		end
	end
end

function LD_Chat.CanUseAdminChat(ply)
	if not IsValid(ply) then return false end
	local priv = LD_Chat.Config.AdminPrivilege or "LD_Chat_Admin"
	if CAMI and CAMI.PlayerHasAccess then
		return CAMI.PlayerHasAccess(ply, priv, nil, nil, { Fallback = "admin" })
	end
	return ply:IsAdmin()
end

function LD_Chat.IsSuperAdminOnly(ply)
	return LD_Chat.CanManage(ply)
end

--- Config tags / titres / options serveur (SAM LD_Chat_Manage).
-- @param ply Player
-- @return boolean
function LD_Chat.CanManage(ply)
	if not IsValid(ply) then return false end
	if ply.HasPermission and ply:HasPermission("LD_Chat_Manage") then return true end
	if CAMI and CAMI.PlayerHasAccess then
		local ok = CAMI.PlayerHasAccess(ply, "LD_Chat_Manage", nil, nil, { Fallback = "superadmin" })
		if ok then return true end
	end
	return ply:IsSuperAdmin()
end

function LD_Chat.GetJobCategory(ply)
	if not IsValid(ply) then return nil end
	local jt = ply.getJobTable and ply:getJobTable()
	if jt and isstring(jt.category) and jt.category ~= "" then
		return jt.category
	end
	return nil
end

function LD_Chat.IsAdminJobCategory(cat)
	if not cat then return false end
	local map = LD_Chat.Config and LD_Chat.Config.AdminJobCategories
	if not istable(map) then return false end
	return map[cat] == true
end

--- Département de chat accessible au joueur, ou nil si le métier en est exclu.
-- @param ply Player
-- @return string|nil
function LD_Chat.GetDepartmentCategory(ply)
	local cat = LD_Chat.GetJobCategory(ply)
	if not cat or LD_Chat.IsAdminJobCategory(cat) then return nil end
	local job = ply:getJobTable()
	if job.command == "classed" or job.command == "classedc" then return nil end
	return cat
end

function LD_Chat.GetMaxMessageLength()
	local n = LD_Chat.ServerCfg and LD_Chat.ServerCfg.MaxMessageLength
	if n == nil then
		n = LD_Chat.Config and LD_Chat.Config.MaxMessageLength
	end
	return math.Clamp(tonumber(n) or 160, 32, 300)
end

function LD_Chat.GetMaxMessageLines()
	local n = LD_Chat.ServerCfg and LD_Chat.ServerCfg.MaxMessageLines
	if n == nil then
		n = LD_Chat.Config and LD_Chat.Config.MaxMessageLines
	end
	return math.Clamp(tonumber(n) or 4, 1, 20)
end

function LD_Chat.CanBypassLineLimit(ply)
	return LD_Chat.CanManage(ply)
end

function LD_Chat.CountMessageLines(text)
	text = tostring(text or "")
	if text == "" then return 1 end
	local n = 1
	for _ in string.gmatch(text, "\n") do
		n = n + 1
	end
	return n
end

-- Keep at most maxLines lines (drops overflow).
function LD_Chat.ClampMessageLines(text, maxLines)
	text = tostring(text or "")
	maxLines = math.max(1, tonumber(maxLines) or LD_Chat.GetMaxMessageLines())
	if LD_Chat.CountMessageLines(text) <= maxLines then
		return text
	end
	local out, count = {}, 0
	for line in string.gmatch(text .. "\n", "(.-)\n") do
		count = count + 1
		out[#out + 1] = line
		if count >= maxLines then break end
	end
	return table.concat(out, "\n")
end

function LD_Chat.TruncateText(text, maxLen)
	maxLen = maxLen or LD_Chat.GetMaxMessageLength()
	if not text then return "" end
	text = string.Trim(tostring(text))
	if #text > maxLen then
		return string.sub(text, 1, maxLen)
	end
	return text
end

function LD_Chat.IsAllowedGifUrl(url)
	if not isstring(url) or url == "" then return false end
	url = string.lower(url)
	if not string.StartWith(url, "https://") then return false end
	local host = string.match(url, "^https://([^/]+)")
	if not host then return false end
	return string.EndsWith(host, ".tenor.com")
end

function LD_Chat.NewMessageId()
	return string.format("m%x%x", os.time() % 0xFFFFF, math.random(0, 0xFFFFF))
end

function LD_Chat.ModeLabel(mode)
	for _, m in ipairs(LD_Chat.Config.Modes or {}) do
		if m.id == mode then return m.label end
	end
	return mode or "Proximite"
end

-- Register CAMI after defining the shared API (registration calls external hooks).
hook.Add("InitPostEntity", "LD_Chat_CAMI", function()
	if CAMI and CAMI.RegisterPrivilege then
		CAMI.RegisterPrivilege({
			Name = LD_Chat.Config.AdminPrivilege or "LD_Chat_Admin",
			MinAccess = "admin",
			Description = "Canal Admin ld_chat",
		})
	end
end)

if CAMI and CAMI.RegisterPrivilege then
	CAMI.RegisterPrivilege({
		Name = "LD_Chat_Admin",
		MinAccess = "admin",
		Description = "Canal Admin ld_chat",
	})
end

