-- oink.industries
-- lua source: Portal 2 High Walkway
return (function(m)
    local g = m:gsub("^.*walkway",""):gsub("%.mdl$", "")
    if(g:find("%d")) then return "straight"
    elseif(g:find("%a+_*")) then local s = g:match("%a+_*")
      if(s:len() <= 2) then return "turns" else return "special" end
    else return nil end end)
