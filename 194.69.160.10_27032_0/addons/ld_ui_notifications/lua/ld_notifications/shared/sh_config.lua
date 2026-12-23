-- oink.industries
-- lua source: addons/ld_ui_notifications/lua/ld_notifications/shared/sh_config.lua
-- LD Notifications · config partagée · .cursor/DESIGN.md
LD_Notifications = LD_Notifications or {}

LD_Notifications.ICON_LIST = {
	"list", "alert", "warn", "cross", "clock", "search", "box", "gear",
	"user", "shield", "lock", "file", "radio", "chat", "home",
	"map", "power", "sector", "grid",
}

LD_Notifications.COLOR_PRESETS = {
	{ id = "info",   label = "INFO",   rgb = { 59, 111, 160 } },
	{ id = "err",    label = "ROUGE",  rgb = { 194, 59, 59 } },
	{ id = "warn",   label = "AMBRE",  rgb = { 212, 160, 23 } },
	{ id = "ok",     label = "VERT",   rgb = { 63, 158, 110 } },
	{ id = "gold",   label = "GOLD",   rgb = { 196, 168, 140 } },
	{ id = "teal",   label = "TEAL",   rgb = { 63, 168, 160 } },
	{ id = "orange", label = "ORANGE", rgb = { 210, 110, 36 } },
	{ id = "silver", label = "SILVER", rgb = { 176, 176, 184 } },
}

LD_Notifications.TYPE_KEYS = {
	"generic", "error", "undo", "hint", "cleanup", "progress",
}

-- Noms alignés usage DarkRP (notify 0–4) + GMod.
-- Type 4 = DarkRP payday ET cleanup GMod → label générique SYSTÈME.
LD_Notifications.TYPE_META = {
	generic  = { title = "INFO (0)",       notify = 0,  defaultLabel = "INFO" },
	error    = { title = "ERREUR (1)",     notify = 1,  defaultLabel = "ERREUR", pulse = true },
	undo     = { title = "AVIS (2)",       notify = 2,  defaultLabel = "AVIS" },
	hint     = { title = "ASTUCE (3)",     notify = 3,  defaultLabel = "ASTUCE" },
	cleanup  = { title = "SYSTÈME (4)",    notify = 4,  defaultLabel = "SYSTÈME" },
	progress = { title = "PROGRESSION",    notify = -1, defaultLabel = "PROGRESSION" },
}

-- Anciens labels défaut → migrés automatiquement si non personnalisés
local LEGACY_DEFAULT_LABELS = {
	generic  = { "INFO" },
	error    = { "ALERTE", "ERREUR" },
	undo     = { "ANNULER", "AVIS" },
	hint     = { "ASTUCE" },
	cleanup  = { "NETTOYAGE", "PAIEMENT", "CLEANUP", "SYSTÈME" },
	progress = { "PROGRESSION" },
}

local function defaultTypes()
	return {
		generic  = { icon = "list",   color = { 59, 111, 160 },  label = "INFO" },
		error    = { icon = "alert",  color = { 194, 59, 59 },   label = "ERREUR", pulse = true },
		undo     = { icon = "clock",  color = { 196, 168, 140 }, label = "AVIS" },
		hint     = { icon = "search", color = { 212, 160, 23 },  label = "ASTUCE" },
		-- Type 4 partagé payday DarkRP / cleanup GMod → terme neutre
		cleanup  = { icon = "gear",   color = { 63, 158, 110 },  label = "SYSTÈME" },
		progress = { icon = "gear",   color = { 63, 158, 110 },  label = "PROGRESSION" },
	}
end

LD_Notifications.Defaults = {
	FixedMode = true,
	FixedSeconds = 5,
	DurationScale = 1,
	DurationMin = 5,
	DurationMax = 5,
	Types = defaultTypes(),
}

-- Sanitize au boot pour eviter references partagees avec Defaults.Types
if not LD_Notifications.Config or not LD_Notifications.Config.Types then
	LD_Notifications.Config = nil
end

local Clamp = math.Clamp

local ICON_SET = {}
for _, name in ipairs(LD_Notifications.ICON_LIST) do
	ICON_SET[name] = true
end

local function sanitizeRGB(rgb, fallback)
	fallback = fallback or { 59, 111, 160 }
	if not istable(rgb) then return { fallback[1], fallback[2], fallback[3] } end
	return {
		Clamp(math.floor(tonumber(rgb[1] or rgb.r) or fallback[1]), 0, 255),
		Clamp(math.floor(tonumber(rgb[2] or rgb.g) or fallback[2]), 0, 255),
		Clamp(math.floor(tonumber(rgb[3] or rgb.b) or fallback[3]), 0, 255),
	}
end

local function sanitizeIcon(icon, fallback)
	icon = tostring(icon or fallback or "list")
	if ICON_SET[icon] then return icon end
	return fallback or "list"
end

local function isLegacyLabel(key, label)
	if not label or label == "" then return true end
	label = string.upper(tostring(label))
	local legacy = LEGACY_DEFAULT_LABELS[key]
	if not legacy then return false end
	for _, old in ipairs(legacy) do
		if label == old then return true end
	end
	return false
end

function LD_Notifications.SanitizeTypes(types)
	local defaults = defaultTypes()
	types = istable(types) and types or {}
	local out = {}

	for _, key in ipairs(LD_Notifications.TYPE_KEYS) do
		local src = istable(types[key]) and types[key] or {}
		local def = defaults[key]
		local meta = LD_Notifications.TYPE_META[key]

		-- Si label absent ou ancien défaut → nouveau nom (ex: NETTOYAGE → PAIEMENT)
		local label
		if isLegacyLabel(key, src.label) then
			label = def.label
		else
			label = tostring(src.label):upper():sub(1, 16)
		end

		-- Icône : migrer anciens défauts cleanup (box/file → gear)
		local icon = src.icon
		if key == "cleanup" and (icon == nil or icon == "box" or icon == "file") then
			icon = def.icon
		end

		out[key] = {
			icon = sanitizeIcon(icon, def.icon),
			color = sanitizeRGB(src.color, def.color),
			label = label or def.label or meta.defaultLabel or key,
			pulse = (src.pulse ~= nil) and (src.pulse and true or false) or (def.pulse and true or false),
		}
	end

	return out
end

function LD_Notifications.SanitizeConfig(cfg)
	cfg = cfg or {}
	local d = LD_Notifications.Defaults

	local fixed = cfg.FixedMode
	if fixed == nil then fixed = d.FixedMode end

	local out = {
		FixedMode = fixed and true or false,
		FixedSeconds = Clamp(math.floor(tonumber(cfg.FixedSeconds) or d.FixedSeconds), 1, 20),
		DurationScale = Clamp(tonumber(cfg.DurationScale) or d.DurationScale, 0.25, 2),
		DurationMin = Clamp(tonumber(cfg.DurationMin) or d.DurationMin, 0.5, 20),
		DurationMax = Clamp(tonumber(cfg.DurationMax) or d.DurationMax, 0.5, 20),
		Types = LD_Notifications.SanitizeTypes(cfg.Types or d.Types),
	}

	if out.DurationMin > out.DurationMax then
		out.DurationMin, out.DurationMax = out.DurationMax, out.DurationMin
	end

	if out.FixedMode then
		out.DurationScale = 1
		out.DurationMin = out.FixedSeconds
		out.DurationMax = out.FixedSeconds
	end

	return out
end

function LD_Notifications.ApplyConfig(cfg)
	LD_Notifications.Config = LD_Notifications.SanitizeConfig(cfg or LD_Notifications.Defaults)
	if CLIENT and LD_Notifications.RebuildStyles then
		LD_Notifications.RebuildStyles()
	end
	return LD_Notifications.Config
end

-- Init apres SanitizeConfig
if not LD_Notifications.Config then
	LD_Notifications.ApplyConfig(LD_Notifications.Defaults)
end

function LD_Notifications.ScaleDuration(length)
	length = tonumber(length) or 3
	if length <= 0 then return length end

	local cfg = LD_Notifications.Config or LD_Notifications.Defaults
	if cfg.FixedMode then
		return Clamp(cfg.FixedSeconds or 5, 1, 20)
	end

	return Clamp(
		length * (cfg.DurationScale or 1),
		cfg.DurationMin or 5,
		cfg.DurationMax or 5
	)
end

function LD_Notifications.GetTypeConfig(key)
	local cfg = LD_Notifications.Config or LD_Notifications.Defaults
	local types = cfg.Types or LD_Notifications.Defaults.Types
	return types[key] or LD_Notifications.Defaults.Types[key]
end

function LD_Notifications.PresetIndexForRGB(rgb)
	rgb = sanitizeRGB(rgb)
	for i, p in ipairs(LD_Notifications.COLOR_PRESETS) do
		if p.rgb[1] == rgb[1] and p.rgb[2] == rgb[2] and p.rgb[3] == rgb[3] then
			return i
		end
	end
	return 1
end

function LD_Notifications.IconIndex(icon)
	for i, name in ipairs(LD_Notifications.ICON_LIST) do
		if name == icon then return i end
	end
	return 1
end

function LD_Notifications.WriteConfigNet(cfg)
	cfg = cfg or LD_Notifications.Config
	net.WriteBool(cfg.FixedMode and true or false)
	net.WriteUInt(cfg.FixedSeconds or 5, 5)
	net.WriteFloat(cfg.DurationScale or 1)
	net.WriteFloat(cfg.DurationMin or 5)
	net.WriteFloat(cfg.DurationMax or 5)
	net.WriteString(util.TableToJSON(cfg.Types or {}) or "{}")
end

function LD_Notifications.ReadConfigNet()
	return {
		FixedMode = net.ReadBool(),
		FixedSeconds = net.ReadUInt(5),
		DurationScale = net.ReadFloat(),
		DurationMin = net.ReadFloat(),
		DurationMax = net.ReadFloat(),
		Types = util.JSONToTable(net.ReadString() or "") or {},
	}
end

-- Privilege SAM: LD_Notify_Admin (categorie SCP via addon sam_scp_permissions)
function LD_Notifications.CanEdit(ply)
	if not IsValid(ply) then return false end
	if CAMI and CAMI.PlayerHasAccess then
		return CAMI.PlayerHasAccess(ply, "LD_Notify_Admin", nil, nil, { Fallback = "superadmin" })
	end
	return ply:IsSuperAdmin()
end

