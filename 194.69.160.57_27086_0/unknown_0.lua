-- oink.industries
-- lua source: XQM Coaster
return (function(m)
    local g = m:gsub("models/xqm/coastertrack/",""):gsub("%.mdl","")
    local r = g:match(".-_"):sub(1,-2)
    local n = g:gsub(r.."_", ""); return r, n; end)
