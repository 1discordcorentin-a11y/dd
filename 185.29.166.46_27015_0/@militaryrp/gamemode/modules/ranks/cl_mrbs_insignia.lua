-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_mrbs_insignia.lua

local Ranks = ParadoxMRP.Ranks
local root = "paradox_mrp/mrbs/galons/"

local function loadSeries(prefix, first, last)
local series = {}
for i = first, last do
series[i] = Material(root .. prefix .. i .. ".png", "smooth mips")
end
return series
end

local france = loadSeries("fr", 1, 22)
local russia = loadSeries("ru", 1, 22)
local silver = loadSeries("silver", 6, 18)
local medical = loadSeries("rcm", 12, 18)
local alpine = loadSeries("bca", 2, 5)
local infantry = loadSeries("ri", 2, 5)
local regiment = {
fr_24ri = infantry,
fr_rcm = infantry,
fr_501rcc = loadSeries("rcc", 2, 5),
fr_2rep = loadSeries("rep", 2, 5),
fr_7bca = alpine,
fr_gcm = alpine,
}

local common = loadSeries("gn", 1, 3)
for i, mat in pairs(loadSeries("gn", 16, 19)) do common[i] = mat end
local departmental = loadSeries("gd", 4, 15)
local mobile = loadSeries("gm", 4, 15)



local originalIndex = {}
for groupID, group in pairs(Ranks.BuildDefaultGroups()) do
local keys = {}
for i, rank in ipairs(group.ranks) do
keys[rank.short] = i
keys[rank.name] = i
end
originalIndex[groupID] = keys
end

local function materialFor(groupID, rank, unitKey)
if rank.icon and rank.icon ~= "" then
local custom = Ranks.GetRankIcon(rank.icon)
if custom then return custom end
end

local keys = originalIndex[groupID]
local index = keys and (keys[rank.short] or keys[rank.name])
if not index then return end
if groupID == "russie" then return russia[index] end
if groupID == "fr_gendarmerie" then
return common[index] or (unitKey == "fr_gign" and mobile or departmental)[index]
end
if groupID ~= "france" then return end
local specific = regiment[unitKey]
if specific and specific[index] then return specific[index] end
if unitKey == "fr_501rcc" or unitKey == "fr_7bca" or unitKey == "fr_gcm" then
return silver[index] or france[index]
end
if unitKey == "fr_rcm" then return medical[index] or france[index] end
return france[index]
end


function Ranks.DrawInsignia(groupID, rankIndex, unitKey, x, y, size)
local rank = rankIndex
if isnumber(rankIndex) then
local group = Ranks.GetGroup(groupID)
rank = group and group.ranks[rankIndex]
end
if not istable(rank) then return false end
local mat = materialFor(groupID, rank, unitKey)
if not mat or mat:IsError() then return false end
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(mat)
surface.DrawTexturedRect(x, y, size, size)
return true
end

