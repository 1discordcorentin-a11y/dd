-- oink.industries
-- lua source: Trackmania United Props
return (function(m)
    local g = m:gsub("models/nokillnando/trackmania/ground/", "")
    local r = g:match(".+/"):sub(1,-2); return r; end)
