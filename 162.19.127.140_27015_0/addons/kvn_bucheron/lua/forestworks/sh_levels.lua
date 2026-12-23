-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_levels.lua





local FW = ForestWorks

FW.UnlockOrder = { "Cart", "Sawmill", "Advanced", "Durability", "Master" }


function FW.XPToNext(level)
	local cfg = FW.Config.Levels
	if level >= cfg.Max then return 0 end

	local n = level - 1

	return math.max(1, math.floor(cfg.XPBase + cfg.XPLinear * n + cfg.XPQuadratic * n * n))
end


function FW.ApplyXP(level, xp, amount)
	local max = FW.Config.Levels.Max
	xp = xp + amount

	while level < max do
		local need = FW.XPToNext(level)
		if xp < need then break end

		xp = xp - need
		level = level + 1
	end

	if level >= max then xp = 0 end

	return level, xp
end




function FW.AxeXPToNext(level)
	local cfg = FW.Config.AxeProgress
	if level >= cfg.Max then return 0 end

	return math.max(1, math.floor(cfg.XPBase + cfg.XPLinear * (level - 1)))
end

function FW.ApplyAxeXP(level, xp, amount)
	local max = FW.Config.AxeProgress.Max
	xp = xp + amount

	while level < max do
		local need = FW.AxeXPToNext(level)
		if xp < need then break end

		xp = xp - need
		level = level + 1
	end

	if level >= max then xp = 0 end

	return level, xp
end


function FW.AxeTier(level)
	local tiers = FW.Config.AxeProgress.Tiers
	local index = 1

	for i, tier in ipairs(tiers) do
		if level >= tier.level then index = i end
	end

	return index, tiers[index]
end

function FW.AxeDamage(level)
	return 1 + math.max(0, level - 1) * FW.Config.AxeProgress.DamagePerLevel
end


function FW.HasChainsaw()
	return false
end

function FW.ChainsawTier(profile)
	return profile.level >= FW.Config.AxeProgress.MasterChainsawLevel and 2 or 1
end




function FW.SawXPToNext(level)
	local cfg = FW.Config.SawProgress
	if level >= cfg.Max then return 0 end

	return math.max(1, math.floor(cfg.XPBase + cfg.XPLinear * (level - 1)))
end

function FW.ApplySawXP(level, xp, amount)
	local max = FW.Config.SawProgress.Max
	xp = xp + amount

	while level < max do
		local need = FW.SawXPToNext(level)
		if xp < need then break end

		xp = xp - need
		level = level + 1
	end

	if level >= max then xp = 0 end

	return level, xp
end

function FW.SawDamage(level)
	return 1 + math.max(0, (level or 1) - 1) * FW.Config.SawProgress.DamagePerLevel
end

function FW.UpgradeRank(profile, id)
	local def = FW.Config.Upgrades[id]
	if not def or not profile or not profile.upgrades then return 0 end

	return math.Clamp(math.floor(tonumber(profile.upgrades[id]) or 0), 0, #def.costs)
end


function FW.ToolBonus(profile, tool, stat)
	local total = 0


	for id, def in pairs(FW.Config.Upgrades) do
		if def.tool == tool and def.stat == stat then total = total + FW.UpgradeRank(profile, id) * def.per end
	end

	return total
end


function FW.NextUpgrade(profile, id)
	local def = FW.Config.Upgrades[id]
	if not def then return end

	local rank = FW.UpgradeRank(profile, id) + 1
	if rank > #def.costs then return end

	return { rank = rank, cost = def.costs[rank], level = def.levels[rank] or 1 }
end

function FW.UpgradeUnlocked(profile, id)
	local def, nextRank = FW.Config.Upgrades[id], FW.NextUpgrade(profile, id)
	if not def or not nextRank then return false end
	if def.tool == "saw" then return FW.HasChainsaw(profile) and (profile.sawLevel or 1) >= nextRank.level end

	return (profile.axeLevel or 1) >= nextRank.level
end





function FW.ContractRank(level, cfg)
	local ranks = (cfg or FW.Config.Contracts).Ranks
	local index = 1

	for i, rank in ipairs(ranks) do
		if level >= rank.level then index = i end
	end

	return index, ranks[index]
end


function FW.ContractScale(level, cfg)
	local n = math.max(0, level - 1)
	cfg = cfg or FW.Config.Contracts

	return 1 + cfg.AmountPerLevel * n, cfg.BonusBase + cfg.BonusPerLevel * n, cfg.DurationBase + cfg.DurationPerLevel * n
end


function FW.LineStageTime(rank, stage)
	local up = FW.Config.MachineUpgrades.level
	local line = FW.Config.SawLine
	local speed = math.max(up.MinSpeed or 0.4, 1 - math.Clamp(rank or 0, 0, up.Ranks) * up.PerRank)

	if stage == "plane" then return math.max(1, (line.PlaneTime or 60) * speed - (line.PlaneCut or 0)) end


	local fixed = line.SawTimes and line.SawTimes[math.Clamp(math.floor(rank or 0), 0, up.Ranks) + 1]
	if fixed then
		local mill = FW.Config.Sawmill

		return stage == "quality" and fixed * (mill.QualityTime or mill.Time) / mill.Time or fixed
	end

	local base = stage == "quality" and FW.Config.Sawmill.QualityTime or FW.Config.Sawmill.Time

	return math.max(1, base * speed - (line.SawCut or 0))
end





function FW.LineRefinedPerMinute(lineLevel, species, jobLevel)
	local def = FW.SpeciesData(species) or FW.SpeciesData("pine")
	local up = FW.Config.MachineUpgrades.level
	local rank = math.Clamp((lineLevel or 1) - 1, 0, up.Ranks)
	local speed = math.max(up.MinSpeed or 0.4, 1 - rank * up.PerRank)
	local line = FW.Config.SawLine
	local cycle = math.max(FW.LineStageTime(rank, "saw") + (line.Travel or 3) * speed, FW.LineStageTime(rank, "plane"))

	local planks = def.Planks * (1 + rank * (up.YieldPerRank or 0))
	if FW.HasUnlock(jobLevel or 1, "Sawmill") then planks = planks * (1 + FW.Config.Levels.SawmillBonus) end

	local refiner = FW.Config.Refiner

	return 60 / cycle * planks * refiner.Output / refiner.Input
end


function FW.ChainSharpness(state)
	local saw = FW.Config.Tools.Chainsaw
	local below = saw.DullBelow or 0
	if below <= 0 or (state or 100) >= below then return 1 end

	local min = saw.DullMin or 0.6

	return min + (1 - min) * math.max(0, state) / below
end





function FW.ContractBaseReward(level, pay)
	local paliers = pay and pay.Paliers
	if not istable(paliers) or not istable(paliers[1]) then return end

	local maxLevel = pay.MaxLevel or 30
	local lvl = math.Clamp(level or 1, 1, maxLevel)
	local palier, suivant = paliers[1], nil

	for i, p in ipairs(paliers) do
		if lvl < p[1] then break end
		palier, suivant = p, paliers[i + 1]
	end

	if palier[3] and not suivant then
		return palier[2] + (palier[3] - palier[2]) * (lvl - palier[1]) / math.max(1, maxLevel - palier[1])
	end

	return palier[2]
end


function FW.ContractPayPreview(level, lineLevel)
	local pay = FW.Config.Contracts.Pay
	local lvl = math.Clamp(level, 1, pay.MaxLevel)
	local minutes = pay.MinutesBase + lvl * pay.MinutesPerLevel
	local perMinute = pay.PerMinuteMin * (pay.PerMinuteMax / pay.PerMinuteMin) ^ ((lvl - 1) / math.max(1, pay.MaxLevel - 1))
	local line = 1 + math.max(0, (lineLevel or 1) - 1) * (pay.LineBonus or 0)

	return (FW.ContractBaseReward(lvl, pay) or minutes * perMinute) * line, minutes, math.max(pay.MinDuration, minutes * pay.TimeFactor * 60)
end




function FW.HasUnlock(level, name)
	local required = FW.Config.Levels.Unlocks[name]

	return required ~= nil and level >= required
end

function FW.SkillRank(profile, id)
	local def = FW.Config.Skills[id]
	if not def or not profile or not profile.skills then return 0 end

	return math.Clamp(math.floor(tonumber(profile.skills[id]) or 0), 0, def.Max)
end

function FW.SkillValue(profile, id)
	local perk = FW.Config.Levels.Perks and FW.Config.Levels.Perks[id]
	if not perk or not profile then return 0 end

	return (profile.level or 1) >= perk.level and perk.value or 0
end

function FW.SkillPoints(profile)
	if #FW.Config.SkillOrder == 0 then return 0 end
	local points = math.floor(profile.level / math.max(1, FW.Config.Levels.PointEvery))

	for _, id in ipairs(FW.Config.SkillOrder) do
		points = points - FW.SkillRank(profile, id)
	end

	return math.max(0, points)
end

function FW.CartCapacity(profile)
	local cfg = FW.Config.Cart
	local upgraded = FW.HasUnlock(profile.level, "Cart")
	local bonus = 1 + FW.SkillValue(profile, "transport")

	local count = math.floor((upgraded and cfg.UpgradeCount or cfg.BaseCount) * bonus)
	local weight = math.floor((upgraded and cfg.UpgradeWeight or cfg.BaseWeight) * bonus)

	return count, weight, upgraded
end

function FW.WearMultiplier(profile)
	return FW.HasUnlock(profile.level, "Durability") and FW.Config.Levels.DurabilityMultiplier or 1
end





function FW.SawmillYield(profile, log, premium)
	local cfg = FW.Config.Sawmill
	local species = FW.SpeciesData(log.species)
	if not species then return 0, 0 end
	if premium and log.quality < cfg.QualityMinimum then return 0, 0 end

	local count = species.Planks * (1 + (log.quality - 80) / 100) * (log.factor or 1)
	if FW.HasUnlock(profile.level, "Sawmill") then count = count * (1 + FW.Config.Levels.SawmillBonus) end

	local quality = log.quality + FW.SkillValue(profile, "quality")

	if premium then
		count = count * cfg.QualityYield
		quality = quality + cfg.QualityBonus
	end

	return math.max(1, math.floor(count + 0.5)), math.Clamp(math.floor(quality), 0, 100)
end

