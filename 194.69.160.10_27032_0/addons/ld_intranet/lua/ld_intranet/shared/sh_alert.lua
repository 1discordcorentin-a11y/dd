-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_alert.lua
-- LD Intranet · statut alerte site (shared) · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

LD_Intranet.ALERT_NET = "ld_intranet_alert"
LD_Intranet.ALERT_AUDIO_NET = "ld_intranet_alert_audio"

-- Couleurs nommees (FR + alias legacy SAM / presets)
LD_Intranet.AlertColors = {
	rouge  = Color(210, 70, 70),
	orange = Color(230, 130, 50),
	jaune  = Color(220, 170, 50),
	vert   = Color(63, 158, 110),
	bleu   = Color(80, 140, 200),
	cyan   = Color(70, 160, 160),
	violet = Color(140, 100, 180),
	blanc  = Color(230, 236, 242),
	gris   = Color(140, 148, 158),
	-- alias (presets / SAM)
	teal   = Color(70, 160, 160),
	info   = Color(80, 140, 200),
	warn   = Color(220, 170, 50),
	danger = Color(210, 70, 70),
	white  = Color(230, 236, 242),
}

-- Choix UI tablette (cle = AlertColors, label FR)
LD_Intranet.AlertColorChoices = {
	{ "rouge", "Rouge" },
	{ "orange", "Orange" },
	{ "jaune", "Jaune" },
	{ "vert", "Vert" },
	{ "bleu", "Bleu" },
	{ "cyan", "Cyan" },
	{ "violet", "Violet" },
	{ "blanc", "Blanc" },
	{ "gris", "Gris" },
}

-- Fallback par gravite 0..3 si couleur absente
LD_Intranet.AlertSeverityColor = {
	[0] = LD_Intranet.AlertColors.info,
	[1] = LD_Intranet.AlertColors.teal,
	[2] = LD_Intranet.AlertColors.warn,
	[3] = LD_Intranet.AlertColors.danger,
}

--[[
Resolve une couleur (nom preset ou "r,g,b" / "r g b").
@param key string?
@param severity number?
@return Color
]]
function LD_Intranet.ResolveAlertColor(key, severity)
	severity = math.Clamp(tonumber(severity) or 0, 0, 3)
	if IsColor(key) then
		return Color(key.r, key.g, key.b)
	end
	if isstring(key) and key ~= "" then
		local named = LD_Intranet.AlertColors[string.lower(key)]
		if named then return Color(named.r, named.g, named.b) end
		local rh, gh, bh = string.match(key, "^#?(%x%x)(%x%x)(%x%x)$")
		if rh then
			return Color(tonumber(rh, 16), tonumber(gh, 16), tonumber(bh, 16))
		end
		local r, g, b = string.match(key, "(%d+)%s*[, ]%s*(%d+)%s*[, ]%s*(%d+)")
		if r then
			return Color(
				math.Clamp(tonumber(r) or 255, 0, 255),
				math.Clamp(tonumber(g) or 255, 0, 255),
				math.Clamp(tonumber(b) or 255, 0, 255)
			)
		end
	end
	local c = LD_Intranet.AlertSeverityColor[severity] or LD_Intranet.AlertColors.warn
	return Color(c.r, c.g, c.b)
end

