-- oink.industries
-- lua source: @militaryrp/gamemode/modules/boutique_points/sh_pb.lua
ParadoxMRP.BoutiquePoints = ParadoxMRP.BoutiquePoints or {}

local PB = ParadoxMRP.BoutiquePoints


function PB.EscapeCSVCell(value)
local str = tostring(value or "")
local first = string.sub(str, 1, 1)
if first == "=" or first == "+" or first == "-" or first == "@" or first == "\t" or first == "\r" then
str = "\'" .. str
end
str = string.gsub(str, "\"", "\"\"")
return "\"" .. str .. "\""
end






ParadoxMRP.Settings = ParadoxMRP.Settings or {}
if ParadoxMRP.Settings.boutiqueOuverte == nil then
ParadoxMRP.Settings.boutiqueOuverte = false
end

PB.MessageFermee = "Boutique en cours de développement, fermée temporairement."

function PB.EstOuverte()
return ParadoxMRP.Settings.boutiqueOuverte == true
end

