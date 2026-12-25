-- oink.industries
-- lua source: CAP Walkway
return (function(m)
    local g = m:gsub("models/boba_fett/catwalk_build/", "")
    local p = g:match("%w+_"); return (p and p:sub(1,-2) or "other") end)
