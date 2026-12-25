-- oink.industries
-- lua source: Ron's Minitrain Props
return (function(m)
    local g = m:gsub("models/ron/minitrains/","")
    local r = g:match(".-/"):sub(1, -2)
    if(r == "elevations") then
      local s = g:gsub(r.."/", ""):gsub("/.+$", "")
      local n = g:match("[\\/]([^/\\]+)$"):gsub("%.mdl","")
      local p = n:match(".-_")
      if(p) then p = p:sub(1, -2)
        if(r:find(p)) then n = n:gsub(p, ""):sub(2,-1) end
      end; return {r, s}, n; end; return r; end)
