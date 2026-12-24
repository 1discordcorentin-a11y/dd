-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/shared/sh_config.lua
--[[ LD Homecoming · shared config
	Formulas, title tiers, donor brackets, UI copy.
]]
LD_Homecoming = LD_Homecoming or {}
LD_Homecoming.Config = LD_Homecoming.Config or {}

local C = LD_Homecoming.Config

C.SessionTimeout = 1800 -- seconds
C.OpenCooldown = 3
C.ClaimCooldown = 5
C.MinTopPctToShow = 50 -- show TOP only if pct <= this

-- Level -> chat title (single word)
C.TitleTiers = {
	{ max = 9, title = "Ancien" },
	{ max = 24, title = "Initie" }, -- ASCII-safe for nets; UI can stylize
	{ max = 49, title = "Veteran" },
	{ max = 999, title = "Legende" },
}

-- Jetons from Vrondakis level
C.JetonsPerLevel = 20
C.JetonsCap = 1800

-- Free points: 1 level = 1 free
C.FreePerLevel = 1

-- Jobranks (guard XP)
C.JobranksXpPerPoint = 5000
C.JobranksPtsCap = 5

-- Chess
C.ChessFreeBonus = 1

-- Donor euros brackets (ascending; last matching wins)
C.DonorTiers = {
	{ min = 0.01, free = 3, jetons = 60 },
	{ min = 25, free = 5, jetons = 100 },
	{ min = 50, free = 8, jetons = 160 },
	{ min = 100, free = 12, jetons = 240 },
	{ min = 200, free = 15, jetons = 320 },
}
C.DonorFallbackFree = 5
C.DonorFallbackJetons = 60

C.ScLvlKeys = {
	"Sc_LVL_Bio", "Sc_LVL_Soc", "Sc_LVL_Phy", "Sc_LVL_Ing", "Sc_LVL_Num", "Sc_LVL_Chimie",
}

C.ScLvlLabels = {
	Sc_LVL_Bio = "Biologie",
	Sc_LVL_Soc = "Social",
	Sc_LVL_Phy = "Physique",
	Sc_LVL_Ing = "Ingénierie",
	Sc_LVL_Num = "Numérique",
	Sc_LVL_Chimie = "Chimie",
}

--[[ Resolve chat title from legacy level.
	@param level number
	@return string
]]
function LD_Homecoming.TitleFromLevel(level)
	level = math.floor(tonumber(level) or 0)
	if level < 1 then return "" end
	for _, t in ipairs(C.TitleTiers) do
		if level <= t.max then return t.title end
	end
	return "Legende"
end

--[[ Donor grant from euros spent.
	@param euros number
	@return free number, jetons number
]]
function LD_Homecoming.DonorGrantFromEuros(euros)
	euros = tonumber(euros) or 0
	local free, jetons = 0, 0
	for _, t in ipairs(C.DonorTiers) do
		if euros >= t.min then
			free, jetons = t.free, t.jetons
		end
	end
	return free, jetons
end

--[[ Jetons from level.
	@param level number
	@return number
]]
function LD_Homecoming.JetonsFromLevel(level)
	level = math.floor(tonumber(level) or 0)
	return math.min(C.JetonsCap, math.max(0, level * C.JetonsPerLevel))
end

