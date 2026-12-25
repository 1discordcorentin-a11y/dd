-- oink.industries
-- lua source: SProps
return (function(m)
    local r = m:gsub("models/sprops/trans/train/",""):gsub("track_",""):sub(1,1)
    if(r == "s") then return "straight" elseif(r == "t") then return "turn"
    elseif(r == "h") then return "ramp" else return nil end end)
