-- oink.industries
-- lua source: StevenTechno's Buildings 2.0
return (function(m)
    local g = m:gsub("models/","")
    local r = g:match(".+/"):sub(1, -2)
    local n = g:match("[\\/]([^\\/]+)$"):gsub("%.mdl","")
    local t = r:find("/")
    if(t) then r, g = r:sub(1, t-1), r:sub(t+1, -1)
      if(r:find("road")) then r = "roads"
      elseif(r:find("building")) then r = "buildings" end
      return {r, g}, n end; return r, n; end)
