-- oink.industries
-- lua source: Mr.Train's M-Gauge
return (function(m)
    local r = m:gsub("models/props/m_gauge/track/m_gauge_","")
    local n = r:gsub("%.mdl", ""); r = r:gsub("%W.+$","")
    if(tonumber(r:sub(1,1))) then r = "straight" else n = n:gsub(r.."_", "") end; return r, n; end)
