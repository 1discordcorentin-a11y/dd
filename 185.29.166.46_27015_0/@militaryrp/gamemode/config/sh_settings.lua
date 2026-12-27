-- oink.industries
-- lua source: @militaryrp/gamemode/config/sh_settings.lua
ParadoxMRP.Settings = {
initialMoney = 5,
schemaMigration = "20261124",
currency = "€",
currencyLeft = false,
defaultCharacterSlots = 2,
maxCharacterSlots = 3,
extraSlotCostPB = 1000,
walkSpeed = 200,
runSpeed = 300,
movement = {
sprintMaxMultiplier = 1.15,
sprintAccelTime = 2.0,
sprintDecelTime = 0.45,
adsThreshold = 0.05,
maxSideRatio = 1.05,
minMoveSpeed = 40,
slowWalkSpeed = 100,
crouchedWalkSpeed = 0.45,
duckSpeed = 0.3,
unDuckSpeed = 0.3,
ladderClimbSpeed = 160,
cuffedWalkSpeed = 95,
cuffedRunSpeed = 110,
weaponHeldWalkMultiplier = 0.95,
weaponHeldSprintMultiplier = 0.90,
},
armory = {
allowWeaponSkins = true,
},
balance = {
enabled = true,
minDiff = 2,
minExcessRatio = 0.35,
fullScaleExcessRatio = 1.5,
bandageMaxMultiplier = 3.0,
bandageHealCapBonusMaxFraction = 0.75,
medicalDurationMinMultiplier = 0.5,
captureMinorityMaxMultiplier = 1.5,
captureMajorityMinMultiplier = 0.7,
xpMaxMultiplier = 1.75,
salaryMaxMultiplier = 1.75,
syncInterval = 5,
},
respawnTime = 1,
spawnProtectionSeconds = 2,
realisticFallDamage = true,
voiceModes = {
{ id = "whisper", label = "Chuchoter", range = Paradox.Voice.Ranges[1] },
{ id = "talk", label = "Parler", range = Paradox.Voice.Ranges[2] },
{ id = "yell", label = "Crier", range = Paradox.Voice.Ranges[3] },
},
}

ParadoxMRP.FactionCurrencies = {
france = "€",
russie = "₽",
}

function ParadoxMRP.GetCurrency(factionOrPly)
local facID = factionOrPly
if not isstring(facID) then
local ply = IsValid(factionOrPly) and factionOrPly or (CLIENT and LocalPlayer and LocalPlayer() or nil)
if IsValid(ply) and ply.GetChar then
local char = ply:GetChar()
facID = char and char.GetFaction and char:GetFaction() or nil
end
end
if isstring(facID) then
local sym = ParadoxMRP.FactionCurrencies[string.lower(facID)]
if sym then return sym end
end
return ParadoxMRP.Settings.currency or "€"
end

function ParadoxMRP.FormatMoney(amount, factionOrPly)
local n = math.floor(tonumber(amount) or 0)
local neg = n < 0
local str = tostring(math.abs(n))
local formatted = str:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
if neg then formatted = "-" .. formatted end
local sym = ParadoxMRP.GetCurrency(factionOrPly)
if ParadoxMRP.Settings.currencyLeft then
return sym .. " " .. formatted
end
return formatted .. " " .. sym
end

ParadoxMRP.ChatChannels = {
say = { label = "Local", range = 250, character = true, color = color_white, format = "%s : %s" },
me = { label = "Action", range = 250, character = true, color = Color(190, 150, 220), format = "%s %s" },
["do"] = { label = "Description", range = 250, character = true, color = Color(190, 150, 220), format = "%s : %s" },
w = { label = "Chuchotement", range = 90, character = true, color = Color(170, 170, 170), format = "%s : %s" },
y = { label = "Cri", range = 550, character = true, color = Color(255, 210, 120), format = "%s : %s" },
radio = { label = "Radio", faction = true, character = true, color = Color(130, 200, 140), format = "[Radio] %s : %s" },
looc = { label = "HRP local", range = 550, color = Color(150, 190, 230), format = "%s : %s" },
ooc = { label = "HRP", color = Color(150, 190, 230), format = "%s : %s" },
}

