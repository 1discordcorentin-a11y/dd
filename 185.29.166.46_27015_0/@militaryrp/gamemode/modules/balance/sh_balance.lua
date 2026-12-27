-- oink.industries
-- lua source: @militaryrp/gamemode/modules/balance/sh_balance.lua
ParadoxMRP.Balance = ParadoxMRP.Balance or {}

local Balance = ParadoxMRP.Balance
local cfg = ParadoxMRP.Settings and ParadoxMRP.Settings.balance

assert(istable(cfg), "ParadoxMRP.Settings.balance manquant")
assert(isnumber(cfg.minDiff) and cfg.minDiff >= 1, "balance.minDiff invalide")
assert(isnumber(cfg.minExcessRatio) and cfg.minExcessRatio >= 0, "balance.minExcessRatio invalide")
assert(isnumber(cfg.fullScaleExcessRatio) and cfg.fullScaleExcessRatio > 0, "balance.fullScaleExcessRatio invalide")
assert(isnumber(cfg.bandageMaxMultiplier) and cfg.bandageMaxMultiplier >= 1, "balance.bandageMaxMultiplier invalide")
assert(
isnumber(cfg.bandageHealCapBonusMaxFraction)
and cfg.bandageHealCapBonusMaxFraction >= 0
and cfg.bandageHealCapBonusMaxFraction <= 1,
"balance.bandageHealCapBonusMaxFraction invalide"
)
assert(
isnumber(cfg.medicalDurationMinMultiplier)
and cfg.medicalDurationMinMultiplier > 0
and cfg.medicalDurationMinMultiplier <= 1,
"balance.medicalDurationMinMultiplier invalide"
)
assert(
isnumber(cfg.captureMinorityMaxMultiplier) and cfg.captureMinorityMaxMultiplier >= 1,
"balance.captureMinorityMaxMultiplier invalide"
)
assert(
isnumber(cfg.captureMajorityMinMultiplier)
and cfg.captureMajorityMinMultiplier > 0
and cfg.captureMajorityMinMultiplier <= 1,
"balance.captureMajorityMinMultiplier invalide"
)
assert(isnumber(cfg.xpMaxMultiplier) and cfg.xpMaxMultiplier >= 1, "balance.xpMaxMultiplier invalide")
assert(isnumber(cfg.salaryMaxMultiplier) and cfg.salaryMaxMultiplier >= 1, "balance.salaryMaxMultiplier invalide")

local function formatMult(val)
local rounded = math.floor(val * 100 + 0.5) / 100
local text = string.format("%.2f", rounded)

text = text:gsub("0+$", "")
text = text:gsub("%.$", "")

return text
end

local function makeInactiveState(france, russie)
return {
active = false,
france = france,
russie = russie,
minority = nil,
majority = nil,
diff = 0,
excessRatio = 0,
intensity = 0,
bandageMult = 1,
bandageHealCapBonus = 0,
medicalDurationMult = 1,
captureMinorityMult = 1,
captureMajorityMult = 1,
xpMult = 1,
salaryMult = 1,
menuLabel = "",
hudSummary = "",
}
end

function Balance.Compute(franceCount, russieCount)
local france = math.max(0, math.floor(tonumber(franceCount) or 0))
local russie = math.max(0, math.floor(tonumber(russieCount) or 0))

if not cfg.enabled or france == russie then
return makeInactiveState(france, russie)
end

local minority = france < russie and "france" or "russie"
local majority = france < russie and "russie" or "france"
local minCount = math.min(france, russie)
local maxCount = math.max(france, russie)
local diff = maxCount - minCount
local excessRatio

if minCount == 0 then
if maxCount < cfg.minDiff then
return makeInactiveState(france, russie)
end

excessRatio = math.max(cfg.fullScaleExcessRatio, cfg.bandageMaxMultiplier - 1)
else
excessRatio = diff / minCount

if diff < cfg.minDiff or excessRatio < cfg.minExcessRatio then
return makeInactiveState(france, russie)
end
end

local intensity = math.Clamp(excessRatio / cfg.fullScaleExcessRatio, 0, 1)
local bandageMult = math.Clamp(1 + excessRatio, 1, cfg.bandageMaxMultiplier)
local bandageHealCapBonus = cfg.bandageHealCapBonusMaxFraction * intensity
local medicalDurationMult = 1 - (1 - cfg.medicalDurationMinMultiplier) * intensity
local captureMinorityMult = 1 + (cfg.captureMinorityMaxMultiplier - 1) * intensity
local captureMajorityMult = 1 - (1 - cfg.captureMajorityMinMultiplier) * intensity
local xpMult = 1 + (cfg.xpMaxMultiplier - 1) * intensity
local salaryMult = 1 + (cfg.salaryMaxMultiplier - 1) * intensity
local capPct = math.floor((captureMinorityMult - 1) * 100 + 0.5)
local medPct = math.floor((1 - medicalDurationMult) * 100 + 0.5)
local medCfg = ParadoxMRP.Medical and ParadoxMRP.Medical.Config
local baseCap = (medCfg and medCfg.SoldierHealCap) or 50
local bandageCapPreview = baseCap + math.floor(math.max(0, 100 - baseCap) * bandageHealCapBonus + 0.5)
local xpText = formatMult(xpMult)
local salText = formatMult(salaryMult)
local bandageText = formatMult(bandageMult)
local multLabel = xpText == salText
and ("XP/SOLDE ×" .. xpText)
or ("XP ×" .. xpText .. " · SOLDE ×" .. salText)
local menuLabel = "RENFORTS · ×" .. xpText
local hudSummary = string.format(
"RENFORTS · CAPT. +%d%% · SOINS -%d%% · BAND. ×%s (%d PV) · %s",
capPct, medPct, bandageText, bandageCapPreview, multLabel
)

return {
active = true,
france = france,
russie = russie,
minority = minority,
majority = majority,
diff = diff,
excessRatio = excessRatio,
intensity = intensity,
bandageMult = bandageMult,
bandageHealCapBonus = bandageHealCapBonus,
medicalDurationMult = medicalDurationMult,
captureMinorityMult = captureMinorityMult,
captureMajorityMult = captureMajorityMult,
xpMult = xpMult,
salaryMult = salaryMult,
menuLabel = menuLabel,
hudSummary = hudSummary,

hudValues = CLIENT and {
xp = "×" .. xpText:gsub("%.", ","),
salary = "×" .. salText:gsub("%.", ","),
capture = "+" .. capPct .. " %",
medical = "−" .. medPct .. " %",
bandage = "×" .. bandageText:gsub("%.", ","),
cap = "jusqu’à " .. bandageCapPreview .. " PV",
} or nil,
}
end

local currentState = makeInactiveState(0, 0)

function Balance.ApplyCounts(franceCount, russieCount)
currentState = Balance.Compute(franceCount, russieCount)

return currentState
end

local function resolveFaction(plyOrFaction)
if isstring(plyOrFaction) then return plyOrFaction end
if not IsValid(plyOrFaction) or not plyOrFaction.GetChar then return nil end

local char = plyOrFaction:GetChar()

return char and char.GetFaction and char:GetFaction() or nil
end

function Balance.GetState()
return currentState
end

function Balance.IsActive()
return currentState.active == true
end

function Balance.GetMinorityFaction()
return currentState.minority
end

function Balance.GetMajorityFaction()
return currentState.majority
end

function Balance.GetFactionBonus(factionID)
if currentState.active and currentState.minority == factionID then
return currentState
end

return nil
end

function Balance.GetCaptureMultiplier(factionID)
if not currentState.active then return 1 end
if factionID == currentState.minority then return currentState.captureMinorityMult end
if factionID == currentState.majority then return currentState.captureMajorityMult end

return 1
end

function Balance.GetBandageMultiplier(plyOrFaction)
if not currentState.active then return 1 end
if resolveFaction(plyOrFaction) == currentState.minority then return currentState.bandageMult end

return 1
end

function Balance.GetBandageHealCapBonus(plyOrFaction)
if not currentState.active then return 0 end
if resolveFaction(plyOrFaction) == currentState.minority then return currentState.bandageHealCapBonus end

return 0
end

function Balance.GetMedicalDurationMultiplier(plyOrFaction)
if not currentState.active then return 1 end
if resolveFaction(plyOrFaction) == currentState.minority then return currentState.medicalDurationMult end

return 1
end

function Balance.GetXPMultiplier(plyOrFaction)
if not currentState.active then return 1 end
if resolveFaction(plyOrFaction) == currentState.minority then return currentState.xpMult end

return 1
end

function Balance.GetSalaryMultiplier(plyOrFaction)
if not currentState.active then return 1 end
if resolveFaction(plyOrFaction) == currentState.minority then return currentState.salaryMult end

return 1
end

