-- oink.industries
-- lua source: Modular City Street
return (function(m) local o = {}
function setBranch(v, p, b, q)
  if(v:find(p)) then
    local e = v:gsub("%W*"..p.."%W*", "_")
    if(b and o.M) then return e end
    if(b and not o.M) then o.M = true end
    table.insert(o, (q or p)); return e
  end; return v
end
local r = m:gsub("models/propper/dingles_modular_streets/",""):gsub("%.mdl$","");
r = setBranch(r, "highway", true, nil)
r = setBranch(r, "street", true, nil)
r = setBranch(r, "endcap", false, nil)
r = setBranch(r, "turn", false, nil)
r = setBranch(r, "ramp", false, nil)
r = setBranch(r, "connector", false, nil)
r = setBranch(r, "tjunction", false, nil)
r = setBranch(r, "intersection", false, nil)
r = setBranch(r, "elevated", false, nil)
o.M = nil; return o, r:gsub("^_+", ""):gsub("_+$", ""):gsub("_+", "_") end)
