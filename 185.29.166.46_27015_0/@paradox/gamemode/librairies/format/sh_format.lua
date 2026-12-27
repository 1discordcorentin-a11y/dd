-- oink.industries
-- lua source: @paradox/gamemode/librairies/format/sh_format.lua
function Paradox.Utils.DominantFormat(time)
if time > 3600 then
return math.floor(time / 3600) .. "h"
end
if time > 60 then
return math.floor(time / 60) .. "min"
end
return math.floor(time) .. "s"
end

function Paradox.Utils.DistToMeters(vec1, vec2)
return math.floor(vec1:Distance(vec2) / 52.49)
end


local tbl = {
{
2628000,
"mois"
},

{
604800,
"s"
},

{
86400,
"j"
},

{
3600,
"h"
},

{
60,
"m"
},

{
1,
"s"
}
}

function Paradox.Utils.FormatDate(time, limit, sep)
local t = {}
limit = limit or 2

for k, v in ipairs(tbl) do
if limit <= table.Count(t) then break end
if time < v[1] then continue end

local r = math.floor(time / v[1])
time = time - (r * v[1])

table.insert(t, r .. v[2])
end

return table.concat(t, sep or "", 1, math.min(limit, #t))
end

