-- oink.industries
-- lua source: Magnum's Rails
return (function(m)
      local g = m:gsub("models/magtrains1ga/",""):gsub("/","_")
      local r = g:match(".-_"):sub(1, -2); g = g:gsub(r.."_", "")
      local t, n = g:match(".-_"), g:gsub("%.mdl","")
      if(t) then t = t:sub(1, -2); g = g:gsub(r.."_", "")
        if(r:find(t)) then n = n:gsub(t.."_", "") end
      end; if(r:find("switchbase")) then r = "switch" end; return r, n end)
