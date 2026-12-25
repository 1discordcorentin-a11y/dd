-- oink.industries
-- lua source: Modular Dungeons
return (function(m)
    local g = m:gsub("models/coldsaturnight/dungeons/","")
    local r, n = g:gsub("%.mdl",""):lower(), nil
    if(r:find("^combine")) then
      n = r:gsub("^combine", ""); r = "combine"
    else r, n = nil, nil end; return r, n end)
