-- oink.industries
-- lua source: Transrapid
return (function(m)
      local g = m:gsub("models/ron/maglev/",""):gsub("/","_")
            g = g:gsub("[\\/]([^\\/]+)$",""):gsub("%.mdl","")
      local r = g:match(".-_"):sub(1, -2)
      if(r == "track") then g = g:gsub(r.."_", "")
        r = g:match(".-_"):sub(1, -2) else return nil end
      local t, n = g:match(".-_"), g:gsub(r.."_", "")
      if(t) then t = t:sub(1, -2); g = g:gsub(t.."_", "")
        if(r:find(t)) then n = n:gsub(t.."_", "") end
      end; return r, n; end)
