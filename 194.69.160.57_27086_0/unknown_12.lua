-- oink.industries
-- lua source: Battleship's abandoned rails
return (function(m)
    local g = m:gsub("models/craptrax/","")
    local r = g:match(".+/"):sub(1, -2)
    local n = g:match("[\\/]([^\\/]+)$"):gsub("%.mdl","")
    if(r:find("straight")) then r = "straight"
    elseif(r:find("curve")) then r = "curve"
    elseif(r:find("switch")) then r = "switch" end
    local t = n:match(r.."_")
    if(t) then n = n:gsub(t,"") end; return r, n; end)
