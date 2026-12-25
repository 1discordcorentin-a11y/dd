-- oink.industries
-- lua source: Joe's track pack
return (function(m)
    local g = m:gsub("models/joe/jtp/","")
    local r = g:match(".+/"):sub(1, -2)
    local n = g:match("[\\/]([^\\/]+)$"):gsub("%.mdl","")
    local t = r:find("/")
    if(t) then return {r:sub(1, t-1), r:sub(t+1, -1)}, n end; return r, n; end)
