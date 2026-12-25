-- oink.industries
-- lua source: Mr.Train's G-Gauge
return (function(m)
    local r = m:gsub("models/props/g_gauge/track/g_gauge_track_","")
    local n = r:gsub("%.mdl",""); r = r:gsub("%W.+$","")
    n = n:gsub(r.."_", ""); if(r == "s") then r = "curves" end; return r, n end)
