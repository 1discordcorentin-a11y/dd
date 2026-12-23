-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_wellness.lua
-- LD Intranet · "developpement personnel" (minijeux + classements)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_WELLNESS = "ld_intranet_wellness"

-- Titre volontairement pompeux / sarcastique
LD_Intranet.WellnessTitle = "Atelier d'excellence intérieure"
LD_Intranet.WellnessSubtitle = "Synergie cognitive · growth mindset · devenir la meilleure version de soi (v2.4)"

--[[
Catalogue des epreuves.
lowerIsBetter = true → score = temps ms (meilleur = plus bas)
]]
LD_Intranet.WellnessGames = {
	{
		id = "reflex",
		label = "Micro-méditation réactive",
		shortLabel = "Méditation",
		icon = "scp-eye",
		blurb = "Dès que l'opportunité se présente, saisis-la. Hésiter, c'est déjà perdre.",
		lowerIsBetter = true,
		unit = "ms",
		-- Bornes anti-triche grossieres
		minScore = 90,
		maxScore = 5000,
	},
	{
		id = "focus",
		label = "Sprint d'attention soutenue",
		shortLabel = "Attention",
		icon = "view",
		blurb = "20 cibles d'alignement. La médiocrité n'est pas une option RH.",
		lowerIsBetter = false,
		unit = "pts",
		minScore = 0,
		maxScore = 50000,
		targetCount = 20,
	},
	{
		id = "flappy",
		label = "Protocole de lévitation Class-D",
		shortLabel = "Lévitation",
		icon = "lock",
		blurb = "Traverse les sas de confinement. Échouer, c'est une donnée RH aussi.",
		lowerIsBetter = false,
		unit = "sas",
		minScore = 0,
		maxScore = 500,
	},
}

--[[
@param id string
@return table|nil
]]
function LD_Intranet.GetWellnessGame(id)
	id = tostring(id or "")
	for _, g in ipairs(LD_Intranet.WellnessGames or {}) do
		if g.id == id then return g end
	end
	return nil
end

function LD_Intranet.FormatWellnessScore(gameId, score)
	local g = LD_Intranet.GetWellnessGame(gameId)
	score = math.floor(tonumber(score) or 0)
	if not g then return tostring(score) end
	if g.lowerIsBetter then
		return tostring(score) .. " " .. (g.unit or "ms")
	end
	return tostring(score) .. " " .. (g.unit or "pts")
end

