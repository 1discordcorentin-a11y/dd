-- oink.industries
-- lua source: Modular Canals
return (function(m)
    local n = m:gsub("models/props_d47_canals/interior_","")
    local r = n:match("%a+"); n = n:gsub("%.mdl",""); return r, n; end)
