-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/sh_armurerie.lua
-- LockDown Armurerie - shared: config schema, sanitizing, access rules
-- The server re-checks every rule; the client only uses them for display.
LDArmory = LDArmory or {}
LDArmory.Config = LDArmory.Config or {version = 1, settings = {}, armories = {}}

LDArmory.PRIV = "ld_armurerie_edit"
LDArmory.ENT_CLASS = "ld_armurerie"

LDArmory.NET = {
	CONFIG = "ld_armurerie_config",         -- S->C compressed config + canEdit
	REQUEST = "ld_armurerie_request",       -- C->S ask config (on join)
	OPEN = "ld_armurerie_open",             -- S->C open menu
	STATE = "ld_armurerie_state",           -- S->C cooldowns refresh
	ACTION = "ld_armurerie_action",         -- C->S take / return
	REPLACEMENT = "ld_armurerie_replacement", -- S->C replacement confirmation
	SAVE = "ld_armurerie_save",             -- C->S editor save (staff)
	RELOAD = "ld_armurerie_reload",         -- C->S reload JSON from disk (staff)
	ASSIGN = "ld_armurerie_assign",         -- C->S bind a locker to an armory (staff)
	SAVESPAWNS = "ld_armurerie_savespawns", -- C->S persist locker positions (staff)
	EDIT = "ld_armurerie_edit",             -- C->S open editor anywhere (staff)
	NOTIFY = "ld_armurerie_notify",         -- S->C toast
	LOCKPICK_START = "ld_armurerie_lp_start", -- S->C start lockpick minigame
	LOCKPICK_DONE = "ld_armurerie_lp_done",   -- C->S minigame result
	LOCKPICK_CANCEL = "ld_armurerie_lp_cancel", -- S->C abort minigame
}

-- Acces autorise : autorisation d'armement SCP. Sinon crochetage (lockpickrp).
LDArmory.ACCESS_CARD = "weapon_scpkc_armement"
LDArmory.LOCKPICK_CLASS = "lockpickrp"
LDArmory.BREAKIN_KEY = "__breakin"
LDArmory.BREAKIN_COOLDOWN = 600   -- 1 arme gratuite / 10 min apres intrusion
LDArmory.BREAKIN_WINDOW = 90      -- secondes pour fouiller apres crochetage
LDArmory.LOCKPICK_PINS = 4
LDArmory.LOCKPICK_MIN_TIME = 3    -- anti-complete instantanee (secondes)

LDArmory.ACTION_REPLACE = 0 -- confirm a server-proposed replacement
LDArmory.ACTION_TAKE = 1   -- buy / take an item
LDArmory.ACTION_RETURN = 2 -- give it back
LDArmory.ACTION_AMMO = 3   -- buy a magazine refill (item.ammo rounds)

LDArmory.LIMITS = {
	armories = 16,
	categories = 24,
	items = 256,
	jobs = 128,
	groups = 24,
	name = 48,
	description = 160,
	id = 32,
}

-- Accent keys accepted in the config (mapped to LDUI tokens client-side).
LDArmory.DEPTS = {"secu", "recherche", "logistique", "admin", "classd", "fim", "ic", "staff"}

if CAMI and CAMI.RegisterPrivilege then
	CAMI.RegisterPrivilege({
		Name = LDArmory.PRIV,
		MinAccess = "superadmin",
		Description = "Configurer les armureries LockDown",
	})
end

---------------------------------------------------------------------------
-- Sanitizing
---------------------------------------------------------------------------

-- Lowercase id made of [a-z0-9_].
-- @param text string
-- @return string
function LDArmory.Slug(text)
	text = string.lower(tostring(text or ""))
	text = string.gsub(text, "[^a-z0-9_]+", "_")
	text = string.gsub(text, "^_+", "")
	text = string.gsub(text, "_+$", "")
	return string.sub(text, 1, LDArmory.LIMITS.id)
end

local function str(value, maxLen, default)
	if not isstring(value) then return default or "" end
	value = string.Trim(value)
	value = string.gsub(value, "[%c]", "")
	if value == "" then return default or "" end
	return string.sub(value, 1, maxLen)
end

local function num(value, low, high, default)
	value = tonumber(value)
	if not value or value ~= value then return default end
	return math.Clamp(math.floor(value), low, high)
end

local function strList(value, maxCount, maxLen)
	local out, seen = {}, {}
	if isstring(value) then value = string.Explode(",", value) end
	if not istable(value) then return out end
	for _, entry in ipairs(value) do
		local s = str(entry, maxLen)
		local key = string.lower(s)
		if s ~= "" and not seen[key] then
			seen[key] = true
			out[#out + 1] = s
			if #out >= maxCount then break end
		end
	end
	return out
end

-- Unique id inside `used`; falls back to `fallback` when empty.
local function uniqueId(raw, fallback, used)
	local base = LDArmory.Slug(raw)
	if base == "" then base = LDArmory.Slug(fallback) end
	if base == "" then base = "entree" end
	local id, n = base, 2
	while used[id] do
		id = string.sub(base, 1, LDArmory.LIMITS.id - 3) .. "_" .. n
		n = n + 1
	end
	used[id] = true
	return id
end

local function validDept(key)
	for _, d in ipairs(LDArmory.DEPTS) do
		if d == key then return key end
	end
	return "secu"
end

-- Normalize any decoded JSON table into a safe config.
-- Unknown fields are dropped, values are clamped, ids made unique.
-- @param raw table
-- @return table config
function LDArmory.Sanitize(raw)
	local L = LDArmory.LIMITS
	raw = istable(raw) and raw or {}
	local rs = istable(raw.settings) and raw.settings or {}
	local cfg = {
		version = 2,
		settings = {
			useDistance = num(rs.useDistance, 60, 300, 120),
			returnResetsCooldown = rs.returnResetsCooldown ~= false,
			logToConsole = rs.logToConsole ~= false,
		},
		armories = {},
	}

	local armoryIds = {}
	for _, ra in ipairs(istable(raw.armories) and raw.armories or {}) do
		if #cfg.armories >= L.armories then break end
		if istable(ra) then
			local name = str(ra.name, L.name, "Armurerie")
			local armory = {
				id = uniqueId(ra.id, name, armoryIds),
				name = name,
				dept = validDept(ra.dept),
				jobs = strList(ra.jobs, L.jobs, 64),
				groups = strList(ra.groups, L.groups, 32),
				categories = {},
				items = {},
			}

			local catIds = {}
			for _, rc in ipairs(istable(ra.categories) and ra.categories or {}) do
				if #armory.categories >= L.categories then break end
				if istable(rc) then
					local cname = str(rc.name, L.name, "Categorie")
					armory.categories[#armory.categories + 1] = {id = uniqueId(rc.id, cname, catIds), name = cname}
				end
			end
			if #armory.categories == 0 then
				armory.categories[1] = {id = uniqueId("general", "general", catIds), name = "General"}
			end

			local itemIds = {}
			for _, ri in ipairs(istable(ra.items) and ra.items or {}) do
				if #armory.items >= L.items then break end
				local isArmor = istable(ri) and ri.type == "armor"
				local class = istable(ri) and str(ri.class, 64) or ""
				if isArmor or (class ~= "" and string.match(class, "^[%w_%.%-]+$")) then
					local iname = str(ri.name, L.name, isArmor and "Armure" or class)
					local category = LDArmory.Slug(ri.category)
					if not catIds[category] then category = armory.categories[1].id end
					local model = str(ri.model, 128)
					if model ~= "" and not string.match(model, "^[%w_/%.%-]+%.mdl$") then model = "" end
					armory.items[#armory.items + 1] = {
						id = uniqueId(ri.id, iname, itemIds),
						name = iname,
						class = isArmor and "" or class,
						type = isArmor and "armor" or nil,
						armorAmount = isArmor and num(ri.armorAmount, 1, 255, 25) or nil,
						category = category,
						ammoType = isArmor and "" or str(ri.ammoType, 32),
						ammo = isArmor and 0 or num(ri.ammo, 0, 9999, 0),
						price = num(ri.price, 0, 100000000, 0),
						ammoPrice = isArmor and 0 or num(ri.ammoPrice, 0, 1000000, 0),
						cooldown = num(ri.cooldown, 0, 86400, 0),
						description = str(ri.description, L.description),
						model = isArmor and "" or model,
						jobs = strList(ri.jobs, L.jobs, 64),
						groups = strList(ri.groups, L.groups, 32),
					}
				end
			end

			-- Migration du catalogue existant, une seule fois (avant sauvegarde en v2).
			if (tonumber(raw.version) or 1) < 2 and #cfg.armories == 0 and #armory.items < L.items then
				local hasArmor = false
				for _, item in ipairs(armory.items) do
					if item.type == "armor" then hasArmor = true break end
				end
				if not hasArmor then
					local category = "armure"
					if not catIds[category] then
						if #armory.categories < L.categories then
							armory.categories[#armory.categories + 1] = {id = category, name = "Armure"}
						else
							category = armory.categories[1].id
						end
					end
					armory.items[#armory.items + 1] = {
						id = uniqueId("armure_25", "armure", itemIds), name = "Recharge d'armure",
						type = "armor", class = "", category = category, armorAmount = 25,
						price = 1, cooldown = 0, ammo = 0, ammoType = "", ammoPrice = 0, model = "",
						description = "Recharge les points d'armure.", jobs = {}, groups = {},
					}
				end
			end
			cfg.armories[#cfg.armories + 1] = armory
		end
	end
	if SERVER then hook.Run("LDArmoryLoadCatalogue", cfg) end
	return cfg
end

---------------------------------------------------------------------------
-- Lookups / access
---------------------------------------------------------------------------

-- @return table|nil armory
function LDArmory.FindArmory(id, cfg)
	for _, armory in ipairs((cfg or LDArmory.Config).armories) do
		if armory.id == id then return armory end
	end
end

-- Configuration commune a tous les points, y compris ceux restaures par PermaProps.
-- Les anciens ArmoryId sont ignores pour ne pas imposer de liaison par entite.
-- @return table|nil armory premiere armurerie configuree
function LDArmory.GetPointArmory()
	return LDArmory.Config.armories[1]
end

-- @return table|nil item
function LDArmory.FindItem(armory, id)
	if not armory then return nil end
	for _, item in ipairs(armory.items) do
		if item.id == id then return item end
	end
end

-- Job identifiers of a player (DarkRP command + names), lowercase.
-- @param ply Player
-- @return table set
function LDArmory.JobKeys(ply)
	local keys = {}
	local t = ply:Team()
	local job = RPExtraTeams and RPExtraTeams[t]
	if job then
		if job.command then keys[string.lower(job.command)] = true end
		if job.name then keys[string.lower(job.name)] = true end
	end
	keys[string.lower(team.GetName(t) or "")] = true
	return keys
end

-- Rule check: empty jobs and groups = everyone; otherwise job OR usergroup must match.
-- @param ply Player
-- @param rule table {jobs, groups}
-- @return boolean
function LDArmory.MatchRule(ply, rule)
	local jobs, groups = rule.jobs or {}, rule.groups or {}
	if #jobs == 0 and #groups == 0 then return true end
	local keys = LDArmory.JobKeys(ply)
	for _, job in ipairs(jobs) do
		if keys[string.lower(job)] then return true end
	end
	local group = string.lower(ply:GetUserGroup() or "")
	for _, g in ipairs(groups) do
		if string.lower(g) == group then return true end
	end
	return false
end

-- @return boolean
function LDArmory.CanUse(ply, armory, item)
	if not IsValid(ply) or not armory then return false end
	if not LDArmory.MatchRule(ply, armory) then return false end
	if item and item.type == "armor" and not LDArmory.HasAccessCard(ply) then return false end
	if item and LDAmnesiques and LDAmnesiques.Classes[item.class] then
		if not LDAmnesiques.ArmoryAccess(ply, armory, item) then return false end
	elseif item and LDArmory.HasProtocolAccess(ply) and not LDArmory.HasAccessCard(ply) then
		return false
	end
	return item == nil or LDArmory.MatchRule(ply, item)
end

-- Points d'armure pouvant être ajoutés sans dépasser le maximum du joueur.
-- @param ply Player @param item table @return number
function LDArmory.ArmorGain(ply, item)
	return math.max(0, math.min(item.armorAmount or 0, ply:GetMaxArmor() - ply:Armor()))
end

-- Accès professionnel aux seuls appareils du catalogue amnésique (Player -> boolean).
function LDArmory.HasProtocolAccess(ply)
	return LDAmnesiques and LDAmnesiques.ArmoryAccess(ply, LDArmory.GetPointArmory()) or false
end

-- Autorisation d'armement SCP (weapon_scpkc_armement) dans l'inventaire.
-- @param ply Player
-- @return boolean
function LDArmory.HasAccessCard(ply)
	return IsValid(ply) and ply:HasWeapon(LDArmory.ACCESS_CARD)
end

-- Outil de crochetage DarkRP.
-- @param ply Player
-- @return boolean
function LDArmory.HasLockpick(ply)
	return IsValid(ply) and ply:HasWeapon(LDArmory.LOCKPICK_CLASS)
end

-- Token label (economy: ~1-10 jetons / 20 min).
-- @param amount number
-- @return string
function LDArmory.FormatMoney(amount)
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 1 then return amount .. " jeton" end
	return amount .. " jetons"
end

-- Cooldown key shared by server storage and client display.
function LDArmory.Key(armoryId, itemId)
	return armoryId .. "/" .. itemId
end

-- Weapon given by an armory (networked marker on the weapon).
-- @return Weapon|nil
function LDArmory.GetIssuedWeapon(ply, item)
	local wep = ply:GetWeapon(item.class)
	if IsValid(wep) and wep:GetNWString("ld_armory_item", "") ~= "" then return wep end
end

