-- oink.industries
-- lua source: AlexCookie's 2ft track pack
return (function(m)
    local g = m:gsub("models/alexcookie/2ft/","")
    local r = g:match(".+/"):sub(1, -2)
    local n = g:match("[\\/]([^\\/]+)$"):gsub("%.mdl","")
    local t = n:match(r.."_"); if(t) then n = n:gsub(t,"") end; return r, n; end)
