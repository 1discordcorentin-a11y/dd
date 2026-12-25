-- oink.industries
-- lua source: XQM Ball Rails
return (function(m)
    local g = m:gsub("models/xqm/rails/",""):gsub("/","_")
    local r = g:match(".-_"); if(not r) then return end
    r = r:sub(1, -2); g = g:gsub(r.."_", "")
    local t, n = g:match(".-_"), g:gsub("%.mdl","")
    if(t) then t = t:sub(1, -2); g = g:gsub(r.."_", "")
      if(r:find(t)) then n = n:gsub(t.."_", "")
    end; end; return r, n; end)
